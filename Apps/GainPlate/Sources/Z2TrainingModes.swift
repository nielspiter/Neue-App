import SwiftUI

/// GP-0131 (Inventar Nr. 51, 52, 53, Stufe 2): Blatt „Training“ wie im Vorbild, mit eigenen Texten.
/// - Nr. 51: Art des Eintrags wählen: „Mit Dauer und Stärke“ (Richtwert aus `ExerciseMET`) oder „Kalorien selbst
///   eintragen“ (eigene Zahl). „Beschreiben“ (Text, KI schätzt) gibt es nicht: der Vermittler hat dafür keinen Weg
///   (Rezept `gainplate.ts` schätzt nur Essen); er wird hier nicht vorgetäuscht.
/// - Nr. 52: Stärke per Schieber mit drei Stufen und Beispielsatz, Dauer per Schnellwahl und Zahlfeld.
/// - Nr. 53: Nach dem Speichern lässt sich die kcal-Zahl mit dem Stift ändern; gespeichert wird am selben Eintrag.
/// Kein neuer Speicher, keine neue Rechnung: Grenzen und Richtwert kommen aus `NewQuickSheetsLogic`.
/// Schutzfall: ohne kcal-Zahlen (`ExerciseRules.showsKcal`) gibt es weder „Kalorien selbst eintragen“ noch den Stift.
/// Stufe 2 nur über `SurfaceStyle.isStage2(defaults:)`, nie über den rohen Schlüssel.
enum Z2TrainingModes {
    static func isOn(defaults: UserDefaults = .standard, fallback: Bool = SurfaceStyle.stage2Default) -> Bool {
        NewSurface.isOn(defaults: defaults) && SurfaceStyle.isStage2(defaults: defaults, fallback: fallback)
    }

    /// Kleinste Tippfläche (pt).
    static let minTap: CGFloat = 44

    /// Die zwei Wege, ein Training einzutragen.
    enum Mode: String, CaseIterable, Identifiable {
        /// Art, Dauer und Stärke; kcal als Richtwert.
        case timed
        /// Art, Dauer und die verbrannten kcal als eigene Zahl.
        case manual

        var id: String { rawValue }
        var titleKey: String { "gp131.training.mode." + rawValue }
        var detailKey: String { "gp131.training.mode." + rawValue + ".d" }
        var symbol: String {
            switch self {
            case .timed: return "timer"
            case .manual: return "pencil"
            }
        }
    }

    /// Angebotene Wege: die eigene kcal-Zahl nur, wo kcal überhaupt gezeigt werden (nicht im Schutzfall, nicht zahlenarm).
    static func modes(showsKcal: Bool) -> [Mode] {
        showsKcal ? [.timed, .manual] : [.timed]
    }

    // MARK: Stärke (Nr. 52)

    /// Stufen des Schiebers von links nach rechts.
    static let intensities: [ExerciseIntensity] = [.light, .moderate, .vigorous]

    /// Schieberwert (0 bis 2) zur Stufe; gerundet und begrenzt.
    static func intensity(slider value: Double) -> ExerciseIntensity {
        guard value.isFinite else { return .moderate }
        let index = min(max(Int(value.rounded()), 0), intensities.count - 1)
        return intensities[index]
    }

    /// Stufe zum Schieberwert.
    static func slider(_ intensity: ExerciseIntensity) -> Double {
        Double(intensities.firstIndex(of: intensity) ?? 1)
    }

    /// Beispielsatz unter dem Schieber (eigene Worte, ohne Zahlen).
    static func exampleKey(_ intensity: ExerciseIntensity) -> String { "gp131.training.intensity." + intensity.rawValue }

    // MARK: Dauer (Nr. 52)

    /// Eingetippte Minuten: in den erlaubten Grenzen auf 5 gerundet; leer oder 0 ändert nichts (nil).
    static func minutes(field value: Int?) -> Int? {
        guard let value, value > 0 else { return nil }
        return NewQuickSheetsLogic.clampedMinutes(value)
    }

    // MARK: Eigene kcal (Nr. 51 „Manuell“, Nr. 53 Stift)

    /// Eigene kcal: 1 bis `NewQuickSheetsLogic.maxManualKcal`; leer oder 0 heißt „noch keine Zahl“ (nil).
    static func manualKcal(_ value: Int?) -> Double? {
        guard let value, value > 0 else { return nil }
        return NewQuickSheetsLogic.savedKcal(estimate: 0, manual: value)
    }

    /// Speichern im Weg „Kalorien selbst eintragen“ erst mit einer Zahl.
    static func canSave(mode: Mode, manual: Int?) -> Bool {
        mode == .timed || manualKcal(manual) != nil
    }

    /// Der Wert, der gespeichert wird: Richtwert (Dauer und Stärke) oder die eigene Zahl.
    static func savedKcal(mode: Mode, estimate: Double, manual: Int?) -> Double {
        switch mode {
        case .timed: return estimate
        case .manual: return manualKcal(manual) ?? estimate
        }
    }

    /// Nach dem Speichern mit dem Stift geändert: neue Zahl (begrenzt) oder nil, wenn leer, 0 oder unverändert.
    static func editedKcal(_ entered: Int?, current: Double) -> Double? {
        guard let value = manualKcal(entered) else { return nil }
        return abs(value - current.rounded()) < 0.5 ? nil : value
    }

    /// Alle neuen Texte (Test: in DE und EN vorhanden).
    static let keys: [String] = Mode.allCases.flatMap { [$0.titleKey, $0.detailKey] }
        + intensities.map(exampleKey)
        + ["gp131.training.mode", "gp131.training.manual.field", "gp131.training.manual.missing",
           "gp131.training.minutes.field", "gp131.training.result", "gp131.training.edit", "gp131.training.edit.a11y",
           "gp131.training.edit.save", "gp131.training.intensity.a11y"]
}
