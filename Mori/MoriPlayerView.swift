import SwiftUI
import WebKit

struct MoriPlayerView: View {
    @Environment(\.dismiss) private var dismiss
    let url: URL
    let title: String

    var body: some View {
        ZStack(alignment: .top) {
            Color.black.ignoresSafeArea()
            EmbeddedPlayer(url: url).ignoresSafeArea()
            HStack {
                Button { dismiss() } label: {
                    Image(systemName: "chevron.down").font(.system(size: 15, weight: .bold))
                        .foregroundStyle(.white).frame(width: 42, height: 42)
                        .background(.black.opacity(0.55), in: Circle())
                }
                Spacer()
                Text(title).font(.system(size: 13, weight: .semibold)).lineLimit(1)
                Spacer()
                Color.clear.frame(width: 42, height: 42)
            }.padding(.horizontal, 16).padding(.top, 12)
        }
        .statusBarHidden()
    }
}

private struct EmbeddedPlayer: UIViewRepresentable {
    let url: URL

    func makeUIView(context: Context) -> WKWebView {
        let configuration = WKWebViewConfiguration()
        configuration.allowsInlineMediaPlayback = true
        configuration.mediaTypesRequiringUserActionForPlayback = []
        let webView = WKWebView(frame: .zero, configuration: configuration)
        webView.isOpaque = false
        webView.backgroundColor = .black
        webView.scrollView.isScrollEnabled = false
        let html = """
        <!doctype html><html><head><meta name="viewport" content="width=device-width,initial-scale=1,maximum-scale=1,user-scalable=no"><style>html,body{margin:0;width:100%;height:100%;background:#000;overflow:hidden}iframe{position:absolute;inset:0;width:100%;height:100%;border:0}</style></head><body><iframe src="\(url.absoluteString)" allow="autoplay; fullscreen; picture-in-picture" allowfullscreen></iframe></body></html>
        """
        webView.loadHTMLString(html, baseURL: URL(string: "https://yummyani.me/"))
        return webView
    }

    func updateUIView(_ uiView: WKWebView, context: Context) { }
}
