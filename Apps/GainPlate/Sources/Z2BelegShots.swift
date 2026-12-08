import Foundation

/// GP-0199 (MESSLATTE „Belegfotos“ 1–8 für die neue Oberfläche): Startargumente nur für Bildschirmfotos.
/// `-npRow subscription` öffnet im Profil der neuen Oberfläche gleich die Zeile „Abo“ (Belegfoto 5: Profil mit
/// „Abo verwalten oder kündigen“). Wirkt nur zusammen mit `-shotStage` (also nie im Store-Betrieb).
enum Z2BelegShots {
    static let rowKey = "npRow"

    /// Die Profil-Zeile, die gleich geöffnet wird; nil ohne Fotolauf oder ohne gültigen Wert.
    static func profileRow(defaults: UserDefaults = .standard) -> NewProfileRows.Row? {
        guard defaults.string(forKey: "shotStage") != nil,
              let raw = defaults.string(forKey: rowKey) else { return nil }
        return NewProfileRows.Row(rawValue: raw)
    }

    /// GP-0206: Korrektur-Blatt gleich offen? Nur, wenn der Kern-Schalter `-shotCorrect YES` greift und ein Fotolauf
    /// (`-shotStage`) läuft. So kann ein vergessenes Startargument im Store-Betrieb nie ein Blatt öffnen.
    static func opensCorrection(_ coreSwitch: Bool, defaults: UserDefaults = .standard) -> Bool {
        coreSwitch && defaults.string(forKey: "shotStage") != nil
    }

    /// GP-0207: Belegfotos 1 bis 6 noch einmal dunkel und in größter Schrift (Namensanfänge in `screenshots.txt`).
    static let darkPrefix = "privat-s2-beleg-dunkel-"
    static let xxlPrefix = "privat-s2-beleg-xxl-"
    static let alsoDarkAndXXL = [1, 2, 3, 4, 5, 6]

    /// Welche Fotos der Liste welches Pflicht-Belegfoto zeigen (Namensanfänge in `screenshots.txt`).
    static let pflichtfotos: [(nummer: Int, name: String, fotos: [String])] = [
        (1, "Zustimmung vor dem ersten Foto", ["privat-s2-beleg-1-zustimmung"]),
        (2, "Kamera mit Datenschutz-Satz", ["privat-s2-beleg-2-kamera"]),
        (3, "ganzes Ergebnis bis zum Ende", ["privat-s2-foto-ergebnis-s2-hell"]),
        (4, "Ergebnis korrigieren", ["privat-s2-beleg-4-korrigieren"]),
        (5, "Profil mit „Abo kündigen“", ["privat-s2-beleg-5-abo"]),
        (6, "Bezahlseite mit sichtbarem Preis", ["privat-s2-beleg-6-bezahlseite"]),
        (7, "dunkle Darstellung", ["privat-s2-foto-ergebnis-s2-dunkel", darkPrefix]),
        (8, "größte Schrift", ["privat-s2-xxl-", xxlPrefix])
    ]
}
