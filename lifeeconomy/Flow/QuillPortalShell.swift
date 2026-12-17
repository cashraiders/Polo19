import Foundation
import SwiftUI

@MainActor
public struct QuillPortalShell<Content: View, Loader: View>: View {
    private let loader: Loader
    private let content: Content
    @StateObject private var routePilot: QuillRoutePilot

    public init(
        loader: Loader,
        backendURL: URL? = nil,
        privacyPolicyURL: URL? = nil,
        @ViewBuilder content: () -> Content
    ) {
        self.loader = loader
        self.content = content()
        _routePilot = StateObject(wrappedValue: QuillRoutePilot(configuration: QuillGateConfiguration(
            backendURL: backendURL,
            privacyPolicyURL: privacyPolicyURL
        )))
    }

    public var body: some View {
        ZStack {
            switch routePilot.activeSurface {
            case .quillLocalLane:
                content
            case .quillExternalLane(let url):
                QuillViewportHost(url: url.absoluteString)
            case .quillWarmupLane:
                loader
            }
        }
        .task { await routePilot.quillResolveRemoteFlowSurface() }
    }
}
