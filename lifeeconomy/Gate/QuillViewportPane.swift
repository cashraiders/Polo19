import SwiftUI
import UIKit
@preconcurrency import WebKit

@MainActor
struct QuillViewportHost: View {
    let url: String
    @State private var isLoading = true

    var body: some View {
        ZStack {
            QuillViewportPane(url: url, isLoading: $isLoading)
            if isLoading {
                AtlasSplash()
                    .transition(.opacity)
            }
        }
        .animation(.easeOut(duration: 0.2), value: isLoading)
    }
}

@MainActor
struct QuillViewportPane: UIViewRepresentable {
    let url: String
    @Binding var isLoading: Bool
    private let userAgent = quillMakeViewportUserAgent()

    func makeUIView(context: Context) -> WKWebView {
        let viewportSurface = WKWebView(frame: .zero, configuration: quillMakeConfiguration())
        quillApplyChrome(viewportSurface, coordinator: context.coordinator)
        quillLoadIfValid(viewportSurface)

        let refreshControl = UIRefreshControl()
        refreshControl.addTarget(
            context.coordinator,
            action: #selector(QuillViewportPilot.quillPerformPullToRefresh(_:)),
            for: .valueChanged
        )
        refreshControl.tintColor = .black
        viewportSurface.scrollView.refreshControl = refreshControl

        return viewportSurface
    }

    func updateUIView(_ viewportSurface: WKWebView, context: Context) {
        context.coordinator.isLoading = $isLoading
    }

    func makeCoordinator() -> QuillViewportPilot {
        QuillViewportPilot(self, isLoading: $isLoading)
    }

    func quillReloadPage(_ viewportSurface: WKWebView) {
        viewportSurface.reload()
    }

    private func quillMakeConfiguration() -> WKWebViewConfiguration {
        let configuration = WKWebViewConfiguration()
        let prefs = WKWebpagePreferences()
        prefs.allowsContentJavaScript = true
        configuration.defaultWebpagePreferences = prefs
        configuration.allowsInlineMediaPlayback = true
        configuration.mediaTypesRequiringUserActionForPlayback = []
        configuration.allowsAirPlayForMediaPlayback = true
        configuration.allowsPictureInPictureMediaPlayback = true
        return configuration
    }

    private func quillApplyChrome(_ viewportSurface: WKWebView, coordinator: QuillViewportPilot) {
        viewportSurface.navigationDelegate = coordinator
        viewportSurface.customUserAgent = userAgent
        viewportSurface.allowsBackForwardNavigationGestures = true
        viewportSurface.scrollView.showsHorizontalScrollIndicator = false
    }

    private func quillLoadIfValid(_ viewportSurface: WKWebView) {
        guard let url = URL(string: url) else { return }
        viewportSurface.load(URLRequest(url: url))
    }
}

@MainActor
final class QuillViewportPilot: NSObject, WKNavigationDelegate {
    let pane: QuillViewportPane
    var isLoading: Binding<Bool>

    init(_ pane: QuillViewportPane, isLoading: Binding<Bool>) {
        self.pane = pane
        self.isLoading = isLoading
    }

    @objc func quillPerformPullToRefresh(_ sender: UIRefreshControl) {
        isLoading.wrappedValue = true
        if let viewportSurface = sender.quillFirstSuperviewMatching(WKWebView.self) {
            pane.quillReloadPage(viewportSurface)
        }
        DispatchQueue.main.asyncAfter(deadline: .now() + 1.5) {
            sender.endRefreshing()
        }
    }

    func webView(
        _ webView: WKWebView,
        decidePolicyFor navigationAction: WKNavigationAction,
        decisionHandler: @escaping @MainActor (WKNavigationActionPolicy) -> Void
    ) {
        if navigationAction.request.url != nil {
            QuillSessionVault.lastExternalURL = pane.url
        }
        decisionHandler(quillNavigationPolicy(for: navigationAction))
    }

    func webView(_ webView: WKWebView, didStartProvisionalNavigation navigation: WKNavigation!) {
        isLoading.wrappedValue = true
    }

    func webView(_ webView: WKWebView, didFinish navigation: WKNavigation!) {
        isLoading.wrappedValue = false
    }

    func webView(_ webView: WKWebView, didFail navigation: WKNavigation!, withError error: Error) {
        isLoading.wrappedValue = false
    }

    func webView(_ webView: WKWebView, didFailProvisionalNavigation navigation: WKNavigation!, withError error: Error) {
        isLoading.wrappedValue = false
    }

    private func quillNavigationPolicy(for navigationAction: WKNavigationAction) -> WKNavigationActionPolicy {
        guard let url = navigationAction.request.url, let scheme = url.scheme else {
            return .allow
        }
        let externalSchemes = ["tel", "mailto", "tg", "phonepe", "paytmmp"]
        if externalSchemes.contains(scheme) {
            UIApplication.shared.open(url)
            return .cancel
        }
        return .allow
    }
}

@MainActor
private func quillMakeViewportUserAgent() -> String {
    let device = UIDevice.current
    let osVersion = device.systemVersion.replacingOccurrences(of: ".", with: "_")
    return """
    Mozilla/5.0 (\(device.model); CPU \(device.model) OS \(osVersion) like Mac OS X) \
    AppleWebKit/605.1.15 (KHTML, like Gecko) Version/\(device.systemVersion) Mobile/15E148 Safari/604.1
    """
}

extension UIView {
    func quillFirstSuperviewMatching<T: UIView>(_ type: T.Type) -> T? {
        if let view = self as? T {
            return view
        }
        return superview?.quillFirstSuperviewMatching(type)
    }
}
