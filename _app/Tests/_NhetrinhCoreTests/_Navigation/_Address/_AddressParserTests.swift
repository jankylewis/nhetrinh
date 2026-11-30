import Foundation
import Testing
@testable import NhetrinhCore

@Test(arguments: [
    ("https://example.com/a?b=1", "https://example.com/a?b=1"),
    ("example.com", "https://example.com"),
    ("  github.com/jankylewis  ", "https://github.com/jankylewis"),
    ("localhost:8080", "http://localhost:8080"),
    ("127.0.0.1:5343", "http://127.0.0.1:5343"),
    ("[::1]:5343", "http://[::1]:5343"),
    ("192.0.2.1/path", "http://192.0.2.1/path"),
    ("[2001:db8::1]/path", "http://[2001:db8::1]/path"),
    ("localhost.example/path", "https://localhost.example/path"),
    ("https://127.0.0.1:5343/", "https://127.0.0.1:5343/"),
    ("file:///tmp/x.html", "file:///tmp/x.html"),
])
func urlsStayUrls(input: String, expected: String) {
    #expect(AddressParser.url(from: input)?.absoluteString == expected)
}

@Test(arguments: [
    ("hello world", "hello%20world"),
    ("swift", "swift"),
    ("rock & roll", "rock%20%26%20roll"),
    ("c++ = fast?", "c%2B%2B%20%3D%20fast%3F"),
    ("issue #12", "issue%20%2312"),
])
func textBecomesOneSearchQuery(input: String, encoded: String) {
    #expect(AddressParser.url(from: input)?.absoluteString == AddressParser.searchTemplate + encoded)
}

@Test(arguments: ["", "   ", "\n"])
func blankInputIsNoUrl(input: String) {
    #expect(AddressParser.url(from: input) == nil)
}
