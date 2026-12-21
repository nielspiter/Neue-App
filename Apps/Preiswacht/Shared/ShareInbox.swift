import Foundation

/// Briefkasten zwischen der Teilen-Erweiterung und der App (App-Gruppe): Die Erweiterung legt nur den Link hinein,
/// die App holt ihn beim nächsten Öffnen heraus und legt die Wache an.
struct ShareInbox {
    static let group = "group.com.nielspiter.preiswacht"
    static let shared = ShareInbox(defaults: UserDefaults(suiteName: group))
    private static let key = "preis.shared"

    let defaults: UserDefaults?

    /// Link ablegen. Derselbe Link kommt nur einmal hinein.
    @discardableResult
    func add(_ text: String) -> Bool {
        guard let defaults, let link = Self.link(in: text) else { return false }
        var list = defaults.stringArray(forKey: Self.key) ?? []
        if !list.contains(link) { list.append(link) }
        defaults.set(list, forKey: Self.key)
        return true
    }

    /// Alles herausholen und den Briefkasten leeren.
    func drain() -> [String] {
        guard let defaults, let list = defaults.stringArray(forKey: Self.key), !list.isEmpty else { return [] }
        defaults.removeObject(forKey: Self.key)
        return list
    }

    /// Erster Web-Link in einem geteilten Text („Schau mal: https://…“).
    static func link(in text: String) -> String? {
        guard let detector = try? NSDataDetector(types: NSTextCheckingResult.CheckingType.link.rawValue) else { return nil }
        let matches = detector.matches(in: text, range: NSRange(text.startIndex..., in: text))
        return matches.compactMap(\.url).first { ["http", "https"].contains($0.scheme?.lowercased() ?? "") }?.absoluteString
    }
}
