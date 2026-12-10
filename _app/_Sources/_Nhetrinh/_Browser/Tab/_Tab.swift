import AppKit
import NhetrinhCore
import WebKit

/// One tab. The web view is created on first use and dropped when the tab is unloaded.
/// The URL and the title stay, so the sidebar row remains and one click loads the page again.
/// The web view's `interactionState` stays too, so back / forward history and scroll come back.
final class Tab {
    var url: URL?
    var title: String
    /// The user's own name (Rename Tab…, NT-FEAT-065); nil shows the page's title.
    var alias: String?
    /// The site's icon (P2), 16 pt; nil until the page has finished and its icon was found.
    var icon: NSImage?
    var webView: WKWebView?
    var lastActive = Date()
    var observers: [NSKeyValueObservation] = []
    /// `WKWebView.interactionState` at unload; given back at the next load, then dropped.
    var savedState: Any?

    init(url: URL?, title: String = "New Tab") {
        self.url = url
        self.title = title
    }

    /// A saved tab back as a row (session, Reopen Closed Tab), its own name kept.
    convenience init(saved: SessionTab) {
        self.init(url: saved.url, title: saved.title)
        alias = saved.alias
    }

    var isLoaded: Bool { webView != nil }

    /// What the sidebar and the window show: the user's name, else the page's title.
    var shownTitle: String { alias ?? title }

    /// The tab as it is saved; nil for a new tab with no address yet.
    var saved: SessionTab? { url.map { SessionTab(url: $0, title: title, alias: alias) } }

    func unload() {
        guard let webView else { return }
        url = webView.url ?? url
        savedState = webView.interactionState
        observers.removeAll()
        webView.stopLoading()
        webView.removeFromSuperview()
        self.webView = nil
    }
}
