import AppKit
import Network
import Testing
@testable import Nhetrinh

@MainActor
@Test func httpsToPlainHTTPShowsAnErrorPageAndEndsLoading() async throws {
    let listener = try NWListener(using: .tcp, on: .any)
    let queue = DispatchQueue(label: "tls-failure-test")
    listener.newConnectionHandler = { connection in
        connection.start(queue: queue)
        connection.receive(minimumIncompleteLength: 1, maximumLength: 4096) { _, _, _, _ in
            let reply = Data("HTTP/1.1 200 OK\r\nContent-Length: 2\r\n\r\nOK".utf8)
            connection.send(content: reply, completion: .contentProcessed { _ in connection.cancel() })
        }
    }
    listener.start(queue: queue)
    defer { listener.cancel() }
    for _ in 0..<50 where listener.port == nil { try await Task.sleep(nanoseconds: 100_000_000) }
    let port = try #require(listener.port)
    _ = NSApplication.shared
    let browser = BrowserWindowController()
    let url = try #require(URL(string: "https://127.0.0.1:\(port.rawValue)/"))
    browser.tabs = [Tab(url: url)]
    browser.select(0)
    defer { browser.tabs.forEach { $0.unload() } }
    let webView = try #require(browser.current)
    for _ in 0..<100 where webView.title != "This page could not be loaded" {
        try await Task.sleep(nanoseconds: 100_000_000)
    }
    #expect(webView.title == "This page could not be loaded")
    #expect(!webView.isLoading)
    #expect(browser.toolbar.reloadLabel == "Reload")
    #expect(try await webView.evaluateJavaScript("document.getElementById('retry') != null") as? Bool == true)
}
