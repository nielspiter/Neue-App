import Foundation

/// Tagesübersicht (D220, Stufe-2-Nr. 16): reine Regel „erreicht“ oder „noch offen“ je Wert, ohne Punktzahl und ohne
/// Wertung. Die Regel ist dieselbe wie bisher in `NewDaySheet` (Stufe 1 rechnet unverändert); neu ist nur, dass sie
/// testbar ist und Stufe 2 zusätzlich einen Haken zeigt, damit man keine Farbe deuten muss.
enum NewDayStatus {
    /// Ab diesem Anteil des Ziels gilt ein Wert als erreicht.
    static let reachedShare: Double = 0.95

    /// Ziel größer 0 und gegessen mindestens 95 % davon. Ohne Ziel nie „erreicht“.
    static func reached(eaten: Double, target: Double) -> Bool {
        target > 0 && eaten >= target * reachedShare
    }

    /// Zeichen vor dem Satz: Haken oder leerer Kreis. Nur Stufe 2; sonst `nil` (Stufe 1 bleibt unverändert).
    static func symbol(reached: Bool, stage2: Bool) -> String? {
        guard stage2 else { return nil }
        return reached ? "checkmark.circle.fill" : "circle"
    }

    /// Die Tagesübersicht nennt Ziele; im Schutzfall und bei „wenige Zahlen“ wird sie gar nicht angeboten.
    static func isAvailable(showsNumbers: Bool) -> Bool { showsNumbers }

    /// Stufe 2 nur über die gemeinsame Abfrage, nie über den Schlüssel selbst.
    static func isStage2(defaults: UserDefaults = .standard) -> Bool {
        SurfaceStyle.current(defaults: defaults) == SurfaceStyle.stage2
    }
}
