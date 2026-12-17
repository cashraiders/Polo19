import Combine
import Foundation
import Network

enum QuillSurfacePhase: Equatable {
    case quillLocalLane
    case quillExternalLane(URL)
    case quillWarmupLane
}

@MainActor
final class QuillRoutePilot: ObservableObject {
    @Published private(set) var activeSurface: QuillSurfacePhase = .quillWarmupLane

    private let pathMonitor = NWPathMonitor()
    private let pathQueue = DispatchQueue(label: QuillPathForge.routePathQueueLabel())
    private let http = QuillWireClient()
    private let configuration: QuillGateConfiguration
    private let startupTimeout: TimeInterval = 8
    private let minimumWarmup: TimeInterval = 2.0
    private var isNetworkUnavailable = false

    init(configuration: QuillGateConfiguration) {
        self.configuration = configuration
        pathMonitor.pathUpdateHandler = { [weak self] path in
            let isUnavailable = path.status == .unsatisfied
            Task { @MainActor [weak self] in
                self?.updateNetworkAvailability(isUnavailable)
            }
        }
        pathMonitor.start(queue: pathQueue)
    }

    func quillResolveRemoteFlowSurface() async {
        guard activeSurface == .quillWarmupLane else { return }
        let started = Date()
        let destination = await quillFetchConfiguredRemoteBrowseURL(timeout: startupTimeout)
        guard !Task.isCancelled, activeSurface == .quillWarmupLane else { return }

        let elapsed = Date().timeIntervalSince(started)
        let remaining = minimumWarmup - elapsed
        if remaining > 0 {
            try? await Task.sleep(nanoseconds: UInt64(remaining * 1_000_000_000))
        }
        guard !Task.isCancelled, activeSurface == .quillWarmupLane else { return }

        if let destination, !isNetworkUnavailable {
            activeSurface = .quillExternalLane(destination)
        } else {
            activeSurface = .quillLocalLane
        }
        QuillSessionVault.isFirstLaunch = false
    }

    private func quillFetchConfiguredRemoteBrowseURL(timeout: TimeInterval) async -> URL? {
        guard let endpoint = configuration.configEndpoint else { return nil }
        let trust = configuration.privacyPolicyURL

        do {
            let configResponse = try await http.getResponse(endpoint, timeout: timeout, abortOn: trust)
            if let trust, quillIsTrust(configResponse.url, trust) { return nil }
            let configURL = try JSONDecoder().decode(QuillURLConfig.self, from: configResponse.body).url

            let dataResponse = try await http.getResponse(configURL, timeout: timeout, abortOn: trust)
            if let trust, quillIsTrust(dataResponse.url, trust) { return nil }
            let destination = try JSONDecoder().decode(QuillURLConfig.self, from: dataResponse.body).url

            let final = try await http.resolveFinalURL(destination, trustURL: trust, timeout: timeout)
            if let trust, quillIsTrust(final, trust) { return nil }
            return final
        } catch {
            return nil
        }
    }

    private func quillIsTrust(_ url: URL, _ trust: URL) -> Bool {
        url.absoluteString == trust.absoluteString
    }

    private func updateNetworkAvailability(_ isUnavailable: Bool) {
        isNetworkUnavailable = isUnavailable
        if isUnavailable, case .quillExternalLane = activeSurface {
            activeSurface = .quillLocalLane
        }
    }

    deinit {
        pathMonitor.cancel()
    }
}
