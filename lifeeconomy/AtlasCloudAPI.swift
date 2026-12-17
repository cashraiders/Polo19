import CryptoKit
import Foundation
import Security

nonisolated struct AtlasRemoteVersion: Sendable {
    let revision: String
    let updatedAt: Date
}

nonisolated struct AtlasRemotePlan: Sendable {
    let version: AtlasRemoteVersion
    let data: Data
}

nonisolated enum AtlasCloudError: LocalizedError {
    case invalidServer, invalidKey, keychain, missing, deleted, conflict, tooLarge
    case unreadable, invalidResponse, rateLimited, unavailable

    var errorDescription: String? {
        switch self {
        case .invalidServer: "Enter the server’s HTTPS address without a path, query or login."
        case .invalidKey: "Enter all 43 characters of your recovery key. Capitalization matters."
        case .keychain: "Couldn’t access the recovery key. Unlock this device and try again."
        case .missing: "No cloud plan was found. Check the original server address and recovery key."
        case .deleted: "This cloud plan was deleted. Your local plan is still available."
        case .conflict: "The cloud plan changed. Review the latest version before replacing either copy."
        case .tooLarge: "This plan exceeds the 2 MB sync limit. Your local plan is still available."
        case .unreadable: "Couldn’t verify the encrypted plan. No local data was replaced."
        case .invalidResponse: "Check that the server address points to a running Life Economy backend."
        case .rateLimited: "Too many sync requests. Try again in a minute."
        case .unavailable: "The sync server is temporarily unavailable. Try again later."
        }
    }
}

nonisolated enum AtlasKeychain {
    private static func query(_ account: String) -> [String: Any] {
        [
            kSecClass as String: kSecClassGenericPassword,
            kSecAttrService as String: "marginAtlas.sync.v1",
            kSecAttrAccount as String: account
        ]
    }

    static func save(_ recoveryKey: String, account: String) throws {
        let attributes: [String: Any] = [
            kSecAttrAccessible as String: kSecAttrAccessibleWhenUnlockedThisDeviceOnly,
            kSecValueData as String: Data(recoveryKey.utf8)
        ]
        let match = query(account)
        let item = match.merging(attributes) { _, value in value }
        var status = SecItemAdd(item as CFDictionary, nil)
        if status == errSecDuplicateItem {
            status = SecItemUpdate(match as CFDictionary, attributes as CFDictionary)
        }
        guard status == errSecSuccess else { throw AtlasCloudError.keychain }
    }

    static func read(account: String) throws -> String {
        var match = query(account)
        match[kSecReturnData as String] = true
        match[kSecMatchLimit as String] = kSecMatchLimitOne
        var result: CFTypeRef?
        guard SecItemCopyMatching(match as CFDictionary, &result) == errSecSuccess,
              let data = result as? Data, let key = String(data: data, encoding: .utf8) else {
            throw AtlasCloudError.keychain
        }
        return key
    }

    static func remove(account: String) throws {
        let status = SecItemDelete(query(account) as CFDictionary)
        guard status == errSecSuccess || status == errSecItemNotFound else { throw AtlasCloudError.keychain }
    }
}

nonisolated struct AtlasCloudAPI: Sendable {
    static let defaultServer = "https://economy.lifeeconomy.app"

    let server: String
    let recoveryKey: String
    private let origin: URL
    private let token: String
    private let encryptionKey: SymmetricKey
    private static let context = Data("margin-atlas/plan/v1".utf8)
    private static let payloadLimit = 2_097_152

    init(server: String, recoveryKey: String) throws {
        let root = try Self.canonicalOrigin(server)
        let key = recoveryKey.trimmingCharacters(in: .whitespacesAndNewlines)
        let base64 = key.replacingOccurrences(of: "-", with: "+").replacingOccurrences(of: "_", with: "/")
        guard key.utf8.count == 43, let raw = Data(base64Encoded: base64 + "="),
              raw.count == 32, Self.base64URL(raw) == key else { throw AtlasCloudError.invalidKey }
        self.origin = root
        self.server = root.absoluteString
        self.recoveryKey = key

        let master = SymmetricKey(data: raw)
        func derive(_ role: String) -> SymmetricKey {
            HKDF<SHA256>.deriveKey(inputKeyMaterial: master, salt: Self.context,
                                   info: Data(role.utf8), outputByteCount: 32)
        }
        token = derive("bearer:\(root.absoluteString)").withUnsafeBytes { Self.base64URL(Data($0)) }
        encryptionKey = derive("aes-gcm")
    }

    static func makeRecoveryKey() -> String {
        SymmetricKey(size: .bits256).withUnsafeBytes { base64URL(Data($0)) }
    }

    private static func base64URL(_ data: Data) -> String {
        data.base64EncodedString().replacingOccurrences(of: "+", with: "-")
            .replacingOccurrences(of: "/", with: "_").replacingOccurrences(of: "=", with: "")
    }

    private static func canonicalOrigin(_ address: String) throws -> URL {
        let input = address.trimmingCharacters(in: .whitespacesAndNewlines)
        guard var parts = URLComponents(string: input, encodingInvalidCharacters: false),
              let scheme = parts.scheme?.lowercased(), let host = parts.host?.lowercased(),
              !host.isEmpty, parts.user == nil, parts.password == nil, parts.query == nil,
              parts.fragment == nil, parts.percentEncodedPath.isEmpty || parts.percentEncodedPath == "/",
              !input.contains("%"), !host.hasPrefix("."), !host.contains(".."),
              parts.port != nil || input.lowercased() == "\(scheme)://\(host)\(parts.path)",
              (1...65535).contains(parts.port ?? 443) else { throw AtlasCloudError.invalidServer }
        var allowed = scheme == "https"
        #if DEBUG
        if scheme == "http" && ["127.0.0.1", "localhost", "[::1]"].contains(host) { allowed = true }
        #endif
        guard allowed else { throw AtlasCloudError.invalidServer }
        parts.scheme = scheme
        parts.host = host.hasSuffix(".") ? String(host.dropLast()) : host
        parts.path = ""
        parts.port = parts.port == (scheme == "https" ? 443 : 80) ? nil : parts.port
        guard let url = parts.url else { throw AtlasCloudError.invalidServer }
        return url
    }

    @concurrent
    func checkHealth() async throws {
        struct Health: Decodable { let service: String, version: Int }
        let body = try await request("GET", health: true)
        guard let info = try? JSONDecoder().decode(Health.self, from: body),
              info.service == "margin-atlas", info.version == 1 else { throw AtlasCloudError.invalidResponse }
    }

    @concurrent
    func fetch(ifUnchanged: String?) async throws -> AtlasRemotePlan? {
        let body = try await request("GET", revision: ifUnchanged)
        guard !body.isEmpty else { return nil }
        let response = try Self.decode(body)
        guard let payload = response.payload, (29...Self.payloadLimit).contains(payload.count),
              let box = try? AES.GCM.SealedBox(combined: payload),
              let data = try? AES.GCM.open(box, using: encryptionKey, authenticating: Self.context) else {
            throw AtlasCloudError.unreadable
        }
        return AtlasRemotePlan(version: response.version, data: data)
    }

    @concurrent
    func upload(_ data: Data, baseRevision: String?) async throws -> AtlasRemoteVersion {
        struct Upload: Encodable { let baseRevision: String?, payload: Data }
        guard data.count <= Self.payloadLimit - 28 else { throw AtlasCloudError.tooLarge }
        guard !data.isEmpty,
              let sealed = try AES.GCM.seal(data, using: encryptionKey, authenticating: Self.context).combined else {
            throw AtlasCloudError.unreadable
        }
        let encoder = JSONEncoder()
        encoder.outputFormatting = .withoutEscapingSlashes
        let upload = try encoder.encode(Upload(baseRevision: baseRevision, payload: sealed))
        let body = try await request("PUT", body: upload)
        return try Self.decode(body).version
    }

    @concurrent
    func delete(baseRevision: String) async throws {
        let body = try JSONEncoder().encode(["baseRevision": baseRevision])
        _ = try await request("DELETE", body: body)
    }

    private static func decode(_ body: Data) throws -> (version: AtlasRemoteVersion, payload: Data?) {
        struct Receipt: Decodable { let revision: String, updatedAt: String, payload: Data? }
        guard let receipt = try? JSONDecoder().decode(Receipt.self, from: body),
              UUID(uuidString: receipt.revision) != nil,
              let date = try? Date.ISO8601FormatStyle(includingFractionalSeconds: true).parse(receipt.updatedAt)
        else { throw AtlasCloudError.invalidResponse }
        return (AtlasRemoteVersion(revision: receipt.revision, updatedAt: date), receipt.payload)
    }

    private final class NoRedirects: NSObject, URLSessionTaskDelegate {
        func urlSession(_ session: URLSession, task: URLSessionTask,
                        willPerformHTTPRedirection response: HTTPURLResponse,
                        newRequest request: URLRequest, completionHandler: @escaping @Sendable (URLRequest?) -> Void) {
            completionHandler(nil)
        }
    }

    private static let session: URLSession = {
        let configuration = URLSessionConfiguration.ephemeral
        configuration.urlCache = nil
        configuration.httpCookieStorage = nil
        configuration.urlCredentialStorage = nil
        configuration.timeoutIntervalForRequest = 20
        configuration.timeoutIntervalForResource = 60
        return URLSession(configuration: configuration, delegate: NoRedirects(), delegateQueue: nil)
    }()

    private func request(_ method: String, health: Bool = false,
                         revision: String? = nil, body: Data? = nil) async throws -> Data {
        var request = URLRequest(url: origin.appending(path: health ? "api/v1/health" : "api/v1/plan"))
        request.httpMethod = method
        request.setValue("application/json", forHTTPHeaderField: "Accept")
        if !health { request.setValue("Bearer \(token)", forHTTPHeaderField: "Authorization") }
        if let revision {
            guard UUID(uuidString: revision) != nil else { throw AtlasCloudError.invalidResponse }
            request.setValue(revision, forHTTPHeaderField: "X-Atlas-Revision")
        }
        if let body {
            request.setValue("application/json", forHTTPHeaderField: "Content-Type")
            request.httpBody = body
        }

        let (bytes, response) = try await Self.session.bytes(for: request)
        defer { bytes.task.cancel() }
        guard let http = response as? HTTPURLResponse else { throw AtlasCloudError.invalidResponse }
        switch http.statusCode {
        case 204 where method == "DELETE", 304 where revision != nil: return Data()
        case 413: throw AtlasCloudError.tooLarge
        case 429: throw AtlasCloudError.rateLimited
        case 500...599: throw AtlasCloudError.unavailable
        case 200 where method != "DELETE", 201 where method == "PUT": break
        case 404, 409, 410: guard !health else { throw AtlasCloudError.invalidResponse }
        default: throw AtlasCloudError.invalidResponse
        }

        let isDownload = method == "GET" && !health && http.statusCode == 200
        let limit = isDownload ? (Self.payloadLimit + 2) / 3 * 4 + 4096 : 4096
        guard http.mimeType == "application/json" else { throw AtlasCloudError.invalidResponse }
        guard http.expectedContentLength <= limit else { throw AtlasCloudError.tooLarge }
        var result = Data()
        if http.expectedContentLength > 0 { result.reserveCapacity(Int(http.expectedContentLength)) }
        for try await byte in bytes {
            guard result.count < limit else { throw AtlasCloudError.tooLarge }
            result.append(byte)
        }
        guard !result.isEmpty else { throw AtlasCloudError.invalidResponse }
        if http.statusCode >= 400 {
            struct Failure: Decodable { let error: String }
            let code = try? JSONDecoder().decode(Failure.self, from: result).error
            switch (http.statusCode, code) {
            case (404, "not_found"): throw AtlasCloudError.missing
            case (409, "conflict"): throw AtlasCloudError.conflict
            case (410, "deleted"): throw AtlasCloudError.deleted
            default: throw AtlasCloudError.invalidResponse
            }
        }
        return result
    }
}
