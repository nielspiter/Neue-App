import Foundation

/// GP-0084 (D254, Stufe 2): Ring je Tag im Wochenstreifen auf Heute. Reine Entscheidung, was gezeichnet wird; die
/// Ansicht rechnet beim Zeichnen nichts Neues (Fortschritt kommt fertig aus `NewTodayWeek.stripInfo`).
/// Ohne Serie, ohne Wertung: der Ring ist nur ein Anteil des Tagesziels (nie über voll, keine Farbe für „zu viel“).
/// Im Schutzfall (keine Zahlen) gibt es keinen Ziel-Ring, weder Füllung noch Spur.
enum Z2WeekRings {
    /// Stufe 2 der neuen Oberfläche, nur über `NewSurface.isOn` und `SurfaceStyle.isStage2` (nie den Schlüssel roh).
    static func isStage2(defaults: UserDefaults = .standard) -> Bool {
        NewSurface.isOn(defaults: defaults) && SurfaceStyle.isStage2(defaults: defaults)
    }

    struct Ring: Equatable {
        /// Blasse Spur um den ganzen Kreis (Stufe 2: auch an Tagen ohne Eintrag, damit jeder Tag einen Ring hat).
        let showsTrack: Bool
        /// Gefüllter Anteil 0…1; nil = keine Füllung.
        let fill: Double?
    }

    /// Was an einem Tag gezeichnet wird; nil = gar kein Ziel-Ring (Schutzfall oder ohne Zahlen).
    /// Stufe 1 bleibt wie bisher: Füllung nur bei Tagen mit Einträgen, keine Spur.
    static func ring(stage2: Bool, showsNumbers: Bool, has: Bool, progress: Double) -> Ring? {
        guard showsNumbers else { return nil }
        let fill: Double? = has ? min(max(progress, 0), 1) : nil
        if stage2 { return Ring(showsTrack: true, fill: fill) }
        return fill == nil ? nil : Ring(showsTrack: false, fill: fill)
    }
}
