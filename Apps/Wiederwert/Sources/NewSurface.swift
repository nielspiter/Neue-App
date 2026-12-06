import Foundation

/// Paket WW-0002 (Bauplan WW-1): Schalter für die nahe Fassung der Oberfläche (Stufe 1).
/// Ab Werk AUS, nur für interne Tester. Solange er aus ist, bleibt die bisherige Oberfläche unverändert.
/// Einschalten in Entwicklungs-Läufen: Startargument `-newSurface YES`.
enum NewSurface {
    static let defaultsKey = "newSurface"
    /// Freigabe für alle. Erst nach Niels' Ja zur nahen Fassung (Bauplan, Offene Punkte Nr. 1).
    static let released = false

    static var isOn: Bool { isOn(defaults: .standard) }

    static func isOn(defaults: UserDefaults, fallback: Bool = false) -> Bool {
        // Startargument `-newSurface YES` kommt als Text „YES“ an, nicht als Wahrheitswert: darum `bool(forKey:)`,
        // das beides versteht (Lehre vom 5.12.: `as? Bool` liefert bei Text nil, die neue Oberfläche blieb aus).
        // Nur wenn nichts gespeichert ist, gilt der Ab-Werk-Wert.
        released || (defaults.object(forKey: defaultsKey) == nil ? fallback : defaults.bool(forKey: defaultsKey))
    }
}
