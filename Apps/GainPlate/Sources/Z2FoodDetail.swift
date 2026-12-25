import Foundation

/// GP-0098 (D268, Inventar Nr. 61, Stufe 2): Lebensmittel-Detail aus der Suche. Oben der Kopf wie im Foto-Ergebnis
/// (`NewMealSummaryHeader`), als zweite wischbare Karte Ballaststoffe, Zucker und Natrium als drei kleine Ringe
/// (`Z2MicroRings`). Reine Rechnung, keine Oberfläche. Werte nur aus den vorhandenen Lebensmitteldaten für die
/// gewählte Menge; was dort fehlt, heißt „–“ und wird nie als 0 erfunden. Im Schutzfall ohne Richtwerte.
enum Z2FoodDetail {
    /// Nur neue Oberfläche und Stufe 2; Stufe 2 nur über `SurfaceStyle.isStage2(defaults:)`, nie über den rohen Schlüssel.
    static func isOn(defaults: UserDefaults = .standard) -> Bool {
        NewSurface.isOn(defaults: defaults) && SurfaceStyle.isStage2(defaults: defaults)
    }

    /// Die drei Werte für die gewählte Menge aus den weiteren Nährwerten des Lebensmittels (`FoodProduct.micros(amount:)`).
    /// Ohne gültige Menge oder ohne den Wert in den Daten: nil, also „nicht bekannt“.
    static func micros(from values: [String: Double], grams: Double?) -> NewTodayMicros {
        let valid: Bool = (grams ?? 0) > 0 && (grams ?? 0).isFinite
        return NewTodayMicros(values: NewTodayMicros.keys.map { spec in
            let amount: Double? = valid ? values[spec.key] : nil
            return NewTodayMicros.Value(key: spec.key, titleKey: spec.titleKey, amount: amount, unit: spec.unit,
                                        missing: amount == nil ? 1 : 0)
        })
    }

    /// Die drei Ringe; ohne Richtwerte und Füllstand, wenn der Schutz Nährwert-Ziele nicht zeigt.
    static func rings(from values: [String: Double], grams: Double?, showsTargets: Bool) -> [Z2MicroRings.Ring] {
        Z2MicroRings.rings(from: micros(from: values, grams: grams), showsTargets: showsTargets)
    }

    /// Zahl der Karten (Kopf, Ringe) für die Punkte und den Vorlesetext „Karte 1 von 2“.
    static let pageCount = 2

    /// Hinweis unter den Ringen: der Satz zum Ring (Richtwert) nur, wo es Richtwerte gibt.
    static func noteKeys(showsTargets: Bool) -> [String] {
        showsTargets ? ["ns.micro.note", "ns.micro.ring.note"] : ["ns.micro.note"]
    }
}
