import SwiftUI
import WebKit

private let productionURL = URL(string: "https://deutsche.1215270770.workers.dev/")!

struct ContentView: View {
    @State private var webView: WKWebView?
    @State private var isLoading = true
    @State private var loadError = false
    @State private var canGoBack = false
    @State private var canGoForward = false

    var body: some View {
        NavigationStack {
            ZStack {
                NativeLearningWebView(
                    url: productionURL,
                    webView: $webView,
                    isLoading: $isLoading,
                    loadError: $loadError,
                    canGoBack: $canGoBack,
                    canGoForward: $canGoForward
                )
                .ignoresSafeArea(edges: .bottom)

                if isLoading {
                    VStack(spacing: 12) {
                        ProgressView()
                        Text("正在打开德语学习工作台…")
                            .font(.footnote)
                            .foregroundStyle(.secondary)
                    }
                    .padding(20)
                    .background(.regularMaterial, in: RoundedRectangle(cornerRadius: 16))
                }

                if loadError {
                    ContentUnavailableView {
                        Label("网页暂时无法加载", systemImage: "wifi.exclamationmark")
                    } description: {
                        Text("请检查网络连接，然后重新加载。")
                    } actions: {
                        Button("重新加载") {
                            loadError = false
                            isLoading = true
                            webView?.load(URLRequest(url: productionURL))
                        }
                        .buttonStyle(.borderedProminent)
                    }
                    .padding()
                }
            }
            .navigationTitle("DeutschLern")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItemGroup(placement: .topBarLeading) {
                    Button {
                        webView?.goBack()
                    } label: {
                        Image(systemName: "chevron.left")
                    }
                    .disabled(!canGoBack)
                    .accessibilityLabel("返回")

                    Button {
                        webView?.goForward()
                    } label: {
                        Image(systemName: "chevron.right")
                    }
                    .disabled(!canGoForward)
                    .accessibilityLabel("前进")
                }

                ToolbarItemGroup(placement: .topBarTrailing) {
                    Button {
                        loadError = false
                        isLoading = true
                        webView?.reload()
                    } label: {
                        Image(systemName: "arrow.clockwise")
                    }
                    .accessibilityLabel("重新加载")
                }
            }
        }
        .tint(.blue)
    }
}

private struct NativeLearningWebView: UIViewRepresentable {
    let url: URL
    @Binding var webView: WKWebView?
    @Binding var isLoading: Bool
    @Binding var loadError: Bool
    @Binding var canGoBack: Bool
    @Binding var canGoForward: Bool

    func makeCoordinator() -> Coordinator {
        Coordinator(parent: self)
    }

    func makeUIView(context: Context) -> WKWebView {
        let configuration = WKWebViewConfiguration()
        configuration.websiteDataStore = .default()
        configuration.preferences.javaScriptCanOpenWindowsAutomatically = false

        let view = WKWebView(frame: .zero, configuration: configuration)
        view.navigationDelegate = context.coordinator
        view.allowsBackForwardNavigationGestures = true
        view.scrollView.contentInsetAdjustmentBehavior = .never
        view.isOpaque = false
        view.backgroundColor = .systemBackground
        view.scrollView.backgroundColor = .systemBackground

        DispatchQueue.main.async {
            self.webView = view
        }

        view.load(URLRequest(url: url, cachePolicy: .reloadRevalidatingCacheData, timeoutInterval: 30))
        return view
    }

    func updateUIView(_ uiView: WKWebView, context: Context) {
        context.coordinator.parent = self
    }

    final class Coordinator: NSObject, WKNavigationDelegate {
        var parent: NativeLearningWebView

        init(parent: NativeLearningWebView) {
            self.parent = parent
        }

        func webView(_ webView: WKWebView, didStartProvisionalNavigation navigation: WKNavigation!) {
            DispatchQueue.main.async {
                self.parent.isLoading = true
                self.parent.loadError = false
                self.updateNavigationState(webView)
            }
        }

        func webView(_ webView: WKWebView, didFinish navigation: WKNavigation!) {
            DispatchQueue.main.async {
                self.parent.isLoading = false
                self.parent.loadError = false
                self.updateNavigationState(webView)
            }
        }

        func webView(_ webView: WKWebView, didFail navigation: WKNavigation!, withError error: Error) {
            showLoadError(webView)
        }

        func webView(_ webView: WKWebView, didFailProvisionalNavigation navigation: WKNavigation!, withError error: Error) {
            showLoadError(webView)
        }

        private func showLoadError(_ webView: WKWebView) {
            DispatchQueue.main.async {
                self.parent.isLoading = false
                self.parent.loadError = true
                self.updateNavigationState(webView)
            }
        }

        private func updateNavigationState(_ webView: WKWebView) {
            self.parent.canGoBack = webView.canGoBack
            self.parent.canGoForward = webView.canGoForward
        }
    }
}
