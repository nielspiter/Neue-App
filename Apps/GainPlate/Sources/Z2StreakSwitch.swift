import Foundation

/// GP-0175 (SOLL „Serie und Abzeichen: Serie abschaltbar … Ausschalten fehlt“): Der Serien-Zähler auf „Heute“
/// der Stufe 2 (GP-0117) lässt sich ausblenden. Ab Werk sichtbar (wie bisher); ausblenden ändert keine Einträge,
/// keine Abzeichen und nichts am Schutz. Der Schutz geht immer vor: im Schutzfall und in der Pause bleibt die Serie
/// aus, egal wie der Schalter steht (`Z2Streak.shows`). Der Schalter steht im Serien-Blatt und unter
/// Profil › Einstellungen › „Heute anpassen“ (dort auch zum Wiedereinschalten).
enum Z2StreakSwitch {
    /// Gespeichert wird „ausgeblendet“, damit ab Werk (kein Wert) alles wie bisher bleibt.
    static let hiddenKey = "gp175.streak.hidden"

    /// Nur neue Oberfläche und Stufe 2; Stufe 2 nur über `SurfaceStyle.isStage2(defaults:)`, nie den Schlüssel roh.
    static func isOn(defaults: UserDefaults = .standard) -> Bool {
        NewSurface.isOn(defaults: defaults) && SurfaceStyle.isStage2(defaults: defaults)
    }

    /// Serie zeigen: die Regel der Serie (Stufe 2, Schutz, Pause) und der Schalter.
    static func shows(streakAllowed: Bool, hidden: Bool) -> Bool { streakAllowed && !hidden }

    static func isHidden(defaults: UserDefaults = .standard) -> Bool { defaults.bool(forKey: hiddenKey) }

    static let keys: [String] = ["gp175.toggle", "gp175.toggle.d"]
}
