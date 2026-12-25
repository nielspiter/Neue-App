import Foundation

/// GP-0154 (D306, Inventar Nr. 102): Profil › Einstellungen › Widgets in der neuen Oberfläche, Stufe 2. Zeigt die
/// vorhandenen Widgets als Vorschau (ohne Serie: ein Serien-Widget gibt es nicht) und „Wie hinzufügen?“ in vier kurzen
/// Schritten. Keine neue Logik: die Vorschau zeichnet die Widgets aus `Widget/` nach, mit Beispielzahlen.
/// Nur neue Oberfläche und Stufe 2 (`SurfaceStyle.isStage2(defaults:)`, nie der Schlüssel roh); Stufe 1 bleibt die alte Seite.
enum Z2WidgetsPage {
    /// Die Widgets, die es gibt (`GainPlateWidgetBundle`, `ActionsWidget`). Kein Serien-Widget.
    enum Kind: String, CaseIterable, Identifiable {
        case day, photo, quick

        var id: String { rawValue }
        var nameKey: String { "gp154." + rawValue + ".name" }
        var descriptionKey: String { "gp154." + rawValue + ".d" }

        var symbol: String {
            switch self {
            case .day: return "fork.knife"
            case .photo: return "camera"
            case .quick: return "plus.circle"
            }
        }
    }

    /// Vier kurze Schritte; Schlüssel in Reihenfolge.
    static let stepKeys: [String] = (1...4).map { "gp154.step.\($0)" }

    /// Beispielwerte der Vorschau, dieselben wie in `WidgetShowcase` (Widget-Galerie).
    static let sample = GainWidgetValues(target: 3100, eaten: 2100, low: 1800, high: 2400, hasEstimates: true,
                                         protein: 110, proteinTarget: 150, proteinLow: 85, proteinHigh: 135)

    /// Nur neue Oberfläche und Stufe 2.
    static func isOn(defaults: UserDefaults = .standard) -> Bool {
        NewSurface.isOn(defaults: defaults) && SurfaceStyle.isStage2(defaults: defaults)
    }

    /// Zahlen in der Vorschau nur, wo Zahlen gezeigt werden (nicht im Schutzfall, nicht zahlenarm): dort steht „Eintragen“,
    /// wie im echten Widget.
    static func showsNumbers(gate: GateState) -> Bool { !gate.numberFree }

    /// Spanne des offenen Rests als Text der Vorschau, z. B. „700“ bis „1.300“. Eine Spanne statt einer Einzelzahl, weil
    /// die Beispielwerte Schätzungen enthalten.
    static func remainingSpanTexts(_ values: GainWidgetValues = sample) -> (low: String, high: String) {
        let span = values.remainingSpan
        return (span.low.whole, span.high.whole)
    }

    /// Alle Schlüssel der Seite (für Tests: DE und EN müssen sie haben).
    static var allKeys: [String] {
        var keys: [String] = ["gp154.preview.title", "gp154.preview.sample", "gp154.how.title", "gp154.note",
                              "gp154.step.a11y", "gp154.photo.cta", "gp154.quick.repeat", "gp154.quick.water"]
        for kind in Kind.allCases { keys += [kind.nameKey, kind.descriptionKey] }
        return keys + stepKeys
    }
}
