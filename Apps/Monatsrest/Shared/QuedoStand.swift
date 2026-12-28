import Foundation

/// Was App und Widget teilen: der Betrag je Tag für die nächsten Tage, fertig geschrieben. Liegt als kleine Datei in der App-Gruppe
/// auf diesem iPhone und wird nirgends hin gesendet. Diese Datei gehört zu beiden Zielen (App und Widget).
struct QuedoStand: Codable, Equatable {
    struct Day: Codable, Equatable {
        /// Beginn des Tages, ab dem diese Zeile gilt.
        var start: Date
        /// „Noch pro Tag“, „Im Minus“
        var label: String
        /// „22,03 €“, leer ohne Einnahmen.
        var amount: String
        /// „noch 8 Tage“
        var note: String
        var isMinus = false
    }

    /// Leer, solange App-Sperre oder „Beträge verbergen“ an ist: Dann steht kein Betrag in der Datei.
    var days: [Day]
    /// Gesetzt statt der Tage: „Beträge verborgen“.
    var hidden: String?
    /// Beschriftung der Taste, in der Sprache der App.
    var button: String
    /// Ab dann gilt keine Zeile mehr.
    var end: Date

    /// Die Zeile für diesen Zeitpunkt; `nil`, wenn die App zu lange nicht offen war.
    func day(at date: Date) -> Day? {
        guard date < end else { return nil }
        return days.last { $0.start <= date }
    }

    // MARK: Ablage

    static let appGroup = "group.com.nielspiter.monatsrest"
    static let kind = "QuedoStand"

    static var file: URL? {
        FileManager.default.containerURL(forSecurityApplicationGroupIdentifier: appGroup)?.appendingPathComponent("stand.json")
    }

    /// `nil`: noch nicht eingerichtet oder alles gelöscht.
    static func read(_ url: URL? = file) -> QuedoStand? {
        guard let url, let raw = try? Data(contentsOf: url) else { return nil }
        return try? JSONDecoder().decode(QuedoStand.self, from: raw)
    }

    func write(_ url: URL? = file) {
        guard let url, let raw = try? JSONEncoder().encode(self) else { return }
        try? raw.write(to: url, options: [.atomic, .completeFileProtectionUntilFirstUserAuthentication])
    }

    static func clear(_ url: URL? = file) {
        guard let url else { return }
        try? FileManager.default.removeItem(at: url)
    }
}

/// Weg vom Widget in die App.
enum QuedoLink {
    static let pad = URL(string: "quedo://ausgabe")!

    static func opensPad(_ url: URL) -> Bool { url.scheme?.lowercased() == "quedo" && url.host?.lowercased() == "ausgabe" }
}
