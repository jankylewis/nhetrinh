import Foundation

/// The probe's fields of the sidebar footer's downloads (P5), the address bar's dropdown (P11-HISTORY, R54), the
/// rows' tooltips and the address's line count (NT-READBACK-1), as the wire carries them.
extension ProbeState {
    var barsObject: [String: Any] {
        var object: [String: Any] = ["downloads": downloads, "downloadStates": downloadStates, "revealed": revealed,
                                     "suggestions": suggestions, "rowTips": rowTips, "addressLines": addressLines]
        if let suggestionChosen { object["suggestionChosen"] = suggestionChosen }
        return object
    }

    /// A field that is missing or of another type keeps its default.
    mutating func readBars(_ object: [String: Any]) {
        downloads = object["downloads"] as? [String] ?? []
        downloadStates = object["downloadStates"] as? [String] ?? []
        revealed = object["revealed"] as? [String] ?? []
        suggestions = object["suggestions"] as? [String] ?? []
        suggestionChosen = object["suggestionChosen"] as? Int
        rowTips = object["rowTips"] as? [String] ?? []
        addressLines = object["addressLines"] as? Int ?? 0
    }
}
