import SwiftUI
import WebKit

@main
struct MuseBrowserApp: App {
    var body: some Scene {
        WindowGroup { ContentView() }
    }
}

struct ContentView: View {
    @StateObject private var model = WebModel()
    var body: some View {
        ZStack(alignment: .top) {
            WebView(model: model)
                .ignoresSafeArea(edges: .top)
            if model.progress > 0 && model.progress < 1 {
                GeometryReader { geo in
                    Rectangle().fill(Color.purple)
                        .frame(width: geo.size.width * model.progress, height: 3)
                }.frame(height: 3)
            }
        }
        .safeAreaInset(edge: .bottom) {
            HStack(spacing: 44) {
                Button { model.webView?.goBack() } label: {
                    Image(systemName: "chevron.left").font(.system(size: 20, weight: .semibold))
                }.disabled(!model.canGoBack).opacity(model.canGoBack ? 1 : 0.3)
                Button { model.webView?.goForward() } label: {
                    Image(systemName: "chevron.right").font(.system(size: 20, weight: .semibold))
                }.disabled(!model.canGoForward).opacity(model.canGoForward ? 1 : 0.3)
                Button { model.webView?.reload() } label: {
                    Image(systemName: "arrow.clockwise").font(.system(size: 19, weight: .semibold))
                }
                Button { model.loadHome() } label: {
                    Image(systemName: "house").font(.system(size: 19, weight: .semibold))
                }
            }
            .foregroundColor(.primary)
            .padding(.vertical, 10)
            .frame(maxWidth: .infinity)
            .background(.ultraThinMaterial)
        }
    }
}

final class WebModel: NSObject, ObservableObject, WKNavigationDelegate, WKUIDelegate {
    @Published var progress: Double = 0
    @Published var canGoBack = false
    @Published var canGoForward = false
    var webView: WKWebView?
    private var progressObs: NSKeyValueObservation?
    let homeURL = URL(string: "https://muse.ai")!

    func loadHome() { webView?.load(URLRequest(url: homeURL)) }

    func makeWebView() -> WKWebView {
        let config = WKWebViewConfiguration()
        config.websiteDataStore = .default() // cookie/session persisten, login ga hilang
        config.allowsInlineMediaPlayback = true
        config.mediaTypesRequiringUserActionForPlayback = []
        let wv = WKWebView(frame: .zero, configuration: config)
        wv.navigationDelegate = self
        wv.uiDelegate = self
        wv.allowsBackForwardNavigationGestures = true // swipe back/forward
        // User agent Safari iOS
        wv.customUserAgent = "Mozilla/5.0 (iPhone; CPU iPhone OS 17_0 like Mac OS X) AppleWebKit/605.1.15 (KHTML, like Gecko) Version/17.0 Mobile/15E148 Safari/604.1"
        // Pull to refresh
        let refresh = UIRefreshControl()
        refresh.addTarget(self, action: #selector(pullRefresh), for: .valueChanged)
        wv.scrollView.refreshControl = refresh
        progressObs = wv.observe(\.estimatedProgress, options: [.new]) { [weak self] wv, _ in
            DispatchQueue.main.async {
                self?.progress = wv.estimatedProgress
                self?.canGoBack = wv.canGoBack
                self?.canGoForward = wv.canGoForward
            }
        }
        webView = wv
        wv.load(URLRequest(url: homeURL))
        return wv
    }

    @objc private func pullRefresh() {
        webView?.reload()
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.8) {
            self.webView?.scrollView.refreshControl?.endRefreshing()
        }
    }

    // Link target=_blank / window.open tetap di dalam app
    func webView(_ webView: WKWebView, createWebViewWith configuration: WKWebViewConfiguration,
                 for navigationAction: WKNavigationAction, windowFeatures: WKWindowFeatures) -> WKWebView? {
        if navigationAction.targetFrame == nil, let url = navigationAction.request.url {
            webView.load(URLRequest(url: url))
        }
        return nil
    }

    func webView(_ webView: WKWebView, didFinish navigation: WKNavigation!) {
        canGoBack = webView.canGoBack
        canGoForward = webView.canGoForward
        webView.scrollView.refreshControl?.endRefreshing()
    }

    func webView(_ webView: WKWebView, didFail navigation: WKNavigation!, withError error: Error) {
        webView.scrollView.refreshControl?.endRefreshing()
    }
}

struct WebView: UIViewRepresentable {
    let model: WebModel
    func makeUIView(context: Context) -> WKWebView { model.makeWebView() }
    func updateUIView(_ uiView: WKWebView, context: Context) {}
}
