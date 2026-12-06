import Foundation

/// GP-0025 (D200, Nr. 11 und 13): Wortwahl der Stufe 2. Mit dem Schalter `surfaceStage2` stehen im Blatt „Eintragen“
/// Tätigkeitswörter („Foto machen“, „Strichcode scannen“ …) und überall „Merken/Gemerkt“ statt „Speichern/Gespeichert“.
/// Reine Zuordnung von Schlüsseln, ohne SwiftUI. Die Stufe-1-Schlüssel bleiben unverändert; die Stufe-2-Fassung heißt
/// `s2.<Schlüssel>`. Die feste Reihenfolge der sechs Wege (D115) ändert sich nicht.
enum Stage2Wording {
    /// Schlüssel, für die es in Stufe 2 eine eigene Fassung `s2.<Schlüssel>` gibt.
    static let switched: [String] = {
        var keys: [String] = NewEntryChoice.allCases.flatMap { ["np45.choice.\($0.rawValue)", "np45.choice.\($0.rawValue).d"] }
        keys += ["ns.search.saved", "ns.search.tab.saved", "ns.search.emptyIdle", "ns.search.offline", "ns.search.save",
                 "ns.search.unsave", "ns.detail.save", "ns.detail.unsave", "ns.search.saved.empty", "ns.saved.removed",
                 "ns.help.ownFoods.where", "ns.help.ownFoods.extra",
                 "ns.help3.map.body", "ns.help3.logging.where", "ns.help3.logging.body",
                 "ns.help3.diary.title", "ns.help3.diary.body"]
        return keys
    }()

    /// Ist Stufe 2 an? (Ab Werk aus.)
    static var isOn: Bool { UserDefaults.standard.bool(forKey: SurfaceStyle.stage2DefaultsKey) }

    /// Schlüssel für diese Fassung: mit Stufe 2 die `s2.`-Fassung (falls es sie gibt), sonst unverändert.
    static func key(_ base: String, on: Bool = Stage2Wording.isOn) -> String {
        on && switched.contains(base) ? "s2." + base : base
    }
}
