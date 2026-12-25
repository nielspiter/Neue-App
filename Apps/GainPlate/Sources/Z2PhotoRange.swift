import Foundation

/// GP-0022 (D197, Stufe 2, Nr. 9): Unter der großen Zahl des Foto-Ergebnisses eine ehrliche Spanne und die Herkunft.
/// Nur Anzeige: die Grenzen kommen unverändert aus `MealEstimate.plateSpan` (Estimate.swift bleibt unberührt).
/// Nur sichtbar, wenn der Schalter `surfaceStage2` an ist (ab Werk aus); sonst sieht das Ergebnis aus wie bisher.
enum Z2PhotoRange {
    /// Schalter wie in `SurfaceStyle.current(defaults:)`.
    static func isOn(defaults: UserDefaults = .standard) -> Bool {
        SurfaceStyle.isStage2(defaults: defaults)
    }

    /// Grenzen als ganze Zahlen, oder nil, wenn eine Spanne nichts sagen würde (keine Breite, keine Zahl, Unsinn).
    static func bounds(low: Double, high: Double) -> (low: Int, high: Int)? {
        guard low.isFinite, high.isFinite, low > 0 else { return nil }
        let lo = Int(low.rounded()), hi = Int(high.rounded())
        return hi > lo ? (lo, hi) : nil
    }

    /// „Meist zwischen 520 und 640 kcal · geschätzt aus deinem Foto“, eine Zeile ohne zweites „ca.“.
    /// Leer (nil), wenn der Schalter aus ist oder keine brauchbare Spanne da ist.
    static func line(low: Double, high: Double, enabled: Bool, showsOrigin: Bool = true) -> String? {
        guard enabled, let b = bounds(low: low, high: high) else { return nil }
        // GP-0348b: beide Zahlen einmal in die gewählte Einheit (vorher wurde mit kJ nur die zweite umgerechnet).
        let range = Z2Units.sentence("z2.range.line", Z2Units.energyNumber(Double(b.low)), Z2Units.energyNumber(Double(b.high)))
        guard showsOrigin else { return range }
        return T("z2.range.joined", range, T("z2.range.origin"))
    }
}
