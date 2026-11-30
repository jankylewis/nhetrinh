import Foundation
import Network

/// Address bar input -> URL. Anything that does not look like a URL becomes a search.
public enum AddressParser {
    public static let searchTemplate = SearchEngine.google.template

    /// `engine`: where words are searched (P4, the Settings Hub); an address ignores it.
    public static func url(from raw: String, engine: SearchEngine = .google) -> URL? {
        let text = raw.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !text.isEmpty else { return nil }
        if text.contains("://"), let u = URL(string: text) { return u }
        let looksLikeHost = !text.contains(" ")
            && (text.contains(".") || text.hasPrefix("localhost") || text.hasPrefix("["))
        if looksLikeHost, let plain = URL(string: "http://" + text), let host = plain.host {
            let name = host.trimmingCharacters(in: CharacterSet(charactersIn: "[]"))
            let local = name == "localhost" || IPv4Address(name) != nil || IPv6Address(name) != nil
            return local ? plain : URL(string: "https://" + text)
        }
        let q = text.addingPercentEncoding(withAllowedCharacters: queryValueAllowed) ?? text
        return URL(string: engine.template + q)
    }

    /// Characters safe inside one query value: '&', '+', '=', '?', '#' must be escaped.
    static let queryValueAllowed: CharacterSet = {
        var set = CharacterSet.urlQueryAllowed
        set.remove(charactersIn: "&+=?#")
        return set
    }()
}
