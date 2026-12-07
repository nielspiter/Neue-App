import Foundation
import PhotoCore

/// GP-0171: Karte „Körper“ auf „Fortschritt“ der Stufe 2. Körperfett und Körpermaße (gebaut 29.11.) hatten in der neuen
/// Oberfläche keinen Weg mehr; die Karte zeigt die letzte Taille (mit Veränderung seit der ersten Messung) und das letzte
/// Körperfett mit Messweg. „Alle Körperwerte“ öffnet den vorhandenen Bereich „Körper“ (`ProgressArea.body`), dort
/// stehen Eintragen, Verlauf, alle Maße, Fotos und Zyklus wie bisher. Reine Entscheidungen, keine Oberfläche.
///
/// Schutz (Empfehlung Fortschritt/Körperfett, Abschnitt 5.4): im Schutzfall und in der zahlenarmen Ansicht keine
/// Taillen- oder Körperfettzahl und keine Veränderung, nur der ruhige Weg zum Bereich. Außerhalb des Schutzes gilt für
/// die Veränderung dieselbe Regel wie auf der alten Seite (`Protection.showsMeasureProgress`).
/// Körperfett wird nie geschätzt; es zählen nur eingetragene oder aus Apple Health übernommene Werte.
enum Z2BodyValues {
    /// Nur neue Oberfläche und Stufe 2; Stufe 2 nur über `SurfaceStyle.isStage2(defaults:)`, nie den Schlüssel roh.
    static func isOn(defaults: UserDefaults = .standard) -> Bool {
        NewSurface.isOn(defaults: defaults) && SurfaceStyle.isStage2(defaults: defaults)
    }

    struct Fat: Equatable {
        let percent: Double
        /// „health“ = aus Apple Health, sonst `BodyFatMethod.rawValue`.
        let method: String
        let fromHealth: Bool
    }

    struct Model: Equatable {
        /// Zahlen erlaubt (kein Schutzfall, nicht zahlenarm).
        let showsNumbers: Bool
        let waistCm: Double?
        /// Veränderung der Taille seit der ersten Messung in cm, auf 0,1 gerundet; nur mit zwei Messungen.
        let waistChangeCm: Double?
        let fat: Fat?
        /// GP-0176: Taille geteilt durch Körpergröße (zwei Nachkommastellen), nur mit Taille und gültiger Größe.
        var waistToHeight: Double? = nil
        /// Noch nichts eingetragen: ruhiger Satz statt Zahlen.
        var isEmpty: Bool { waistCm == nil && fat == nil }
    }

    /// - Parameters:
    ///   - waists: Taillen-Messungen (Datum, cm); 0 heißt „nicht gemessen“ und zählt nicht.
    ///   - fats: Körperfett-Werte (Datum, Prozent, Messweg, Herkunft).
    ///   - gate: Schutz-Zustand; `numberFree` blendet alle Zahlen aus.
    ///   - showsChanges: Regel der alten Seite (`Protection.showsMeasureProgress`).
    static func model(waists: [(date: Date, cm: Double)], fats: [(date: Date, percent: Double, method: String, source: String)],
                      gate: GateState, showsChanges: Bool, heightCm: Double? = nil) -> Model {
        guard !gate.numberFree else {
            return Model(showsNumbers: false, waistCm: nil, waistChangeCm: nil, fat: nil)
        }
        let series: [(date: Date, cm: Double)] = BodyMath.series(waists)
        let lastWaist: Double? = series.last?.cm
        var change: Double? = nil
        if showsChanges, series.count >= 2, let first = series.first?.cm, let last = lastWaist {
            change = ((last - first) * 10).rounded() / 10
        }
        let validFats = fats.filter { BodyMath.bodyFatRange.contains($0.percent) }.sorted { $0.date < $1.date }
        let fat: Fat? = validFats.last.map { Fat(percent: $0.percent, method: $0.method, fromHealth: $0.source == "health") }
        return Model(showsNumbers: true, waistCm: lastWaist, waistChangeCm: change, fat: fat,
                     waistToHeight: waistToHeight(waistCm: lastWaist, heightCm: heightCm))
    }

    // MARK: Taille zu Größe (GP-0176)

    /// Sinnvolle Körpergröße für die Rechnung (cm); außerhalb keine Zahl.
    static let heightRange: ClosedRange<Double> = 100...250

    /// GP-0176 (Empfehlung Fortschritt/Körperfett 5.2 „Mittel“: Taille-zu-Größe): Taille geteilt durch Körpergröße,
    /// auf zwei Nachkommastellen gerundet. Nur eine Zahl mit Erklärung, keine Grenzwerte, keine Wertung, keine Diagnose.
    static func waistToHeight(waistCm: Double?, heightCm: Double?) -> Double? {
        guard let waistCm, waistCm > 0, let heightCm, heightRange.contains(heightCm) else { return nil }
        return (waistCm / heightCm * 100).rounded() / 100
    }

    static func ratioText(_ ratio: Double) -> String { Units.number(ratio, decimals: 2, signed: false) }

    // MARK: Texte

    static func fatText(_ percent: Double) -> String {
        T("bodyx.fat.value", Units.number(percent, decimals: 1, signed: false))
    }

    static func methodText(_ fat: Fat) -> String {
        fat.fromHealth ? T("bodyx.fromHealth") : (BodyFatMethod(rawValue: fat.method) ?? .other).title
    }

    static func changeText(_ cm: Double) -> String {
        T("gp171.since", Units.lengthText(cm, signed: true))
    }

    /// Alle Schlüssel dieses Pakets (für Tests).
    static let keys: [String] = ["gp171.title", "gp171.waist", "gp171.fat", "gp171.since", "gp171.empty", "gp171.quiet",
                                 "gp171.all", "gp171.all.hint", "gp176.ratio", "gp176.ratio.d"]
}
