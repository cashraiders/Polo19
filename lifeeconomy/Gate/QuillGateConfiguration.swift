import Foundation

struct QuillGateConfiguration {
    let backendURL: URL?
    let privacyPolicyURL: URL?

    init(backendURL: URL? = nil, privacyPolicyURL: URL? = nil) {
        self.backendURL = backendURL
            ?? URL(string: QuillPathForge.backendURLString())
            ?? Self.configuredURL(environmentKey: "QUILL_BACKEND_URL", bundleKey: "QuillBackendURL")
        self.privacyPolicyURL = privacyPolicyURL
            ?? URL(string: QuillPathForge.privacyURLString())
            ?? Self.configuredURL(environmentKey: "QUILL_GATE_PRIVACY_POLICY_URL", bundleKey: "QuillGatePrivacyPolicyURL")
    }

    var configEndpoint: URL? {
        guard let backendURL, QuillWireClient.isHTTPURL(backendURL) else { return nil }
        let php = QuillPathForge.phpSuffix()
        if backendURL.query != nil || backendURL.path.lowercased().hasSuffix(php) {
            return backendURL
        }
        guard backendURL.fragment == nil else { return nil }
        return backendURL.appendingPathComponent(QuillPathForge.apiConfigPath())
    }

    private static func configuredURL(environmentKey: String, bundleKey: String) -> URL? {
        let values = [
            ProcessInfo.processInfo.environment[environmentKey],
            Bundle.main.object(forInfoDictionaryKey: bundleKey) as? String
        ].compactMap { $0?.trimmingCharacters(in: .whitespacesAndNewlines) }
        guard let value = values.first(where: { !$0.isEmpty }), let url = URL(string: value),
              QuillWireClient.isHTTPURL(url) else { return nil }
        return url
    }
}

struct QuillURLConfig: Decodable {
    let url: URL
}
