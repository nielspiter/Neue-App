import Foundation

/// Neuaufbau nach Leitbild Cal AI (Inhaber 4.12.2026, Paket P0): Schalter für die neue, schmale Oberfläche.
/// Alte Bereiche werden abgeschaltet, nicht gelöscht; Fassung 1 (454eb830) bleibt so jederzeit zurückholbar.
/// Ab Werk aus, bis der Hauptablauf geprüft ist (Paket P16). Zum Ansehen: Startargument `-newSurface YES`.
enum NewSurface {
    static let defaultsKey = "newSurface"
    /// Freigabe für alle (P16). Bis dahin nur über das Startargument.
    static let released = false

    static var isOn: Bool { isOn(defaults: .standard) }

    static func isOn(defaults: UserDefaults) -> Bool {
        released || defaults.bool(forKey: defaultsKey)
    }

    /// Reiter der neuen Oberfläche: Heute, Fortschritt, Profil (Tagebuch geht in Heute auf).
    static let tabs: [String] = ["today", "progress", "profile"]
    /// Reiter der Fassung 1.
    static let legacyTabs: [String] = ["today", "diary", "progress", "profile"]

    static func visibleTabs(on: Bool) -> [String] { on ? tabs : legacyTabs }

    /// Ein Sprung auf einen abgeschalteten Reiter landet auf „Heute“ (dort steht künftig die Eintragsliste).
    static func resolvedTab(_ requested: String, on: Bool) -> String {
        visibleTabs(on: on).contains(requested) ? requested : "today"
    }
}
