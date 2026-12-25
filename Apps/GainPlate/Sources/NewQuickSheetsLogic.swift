import Foundation

/// Paket P14: Rechenlogik der schlanken Blätter „Training“ und „Gewicht“ der neuen Oberfläche, ohne Oberfläche.
/// Nutzt vorhandene Regeln weiter: `ExerciseMET` (kcal), `ExerciseRules.showsKcal`, `Units` (kg/lb).
enum NewQuickSheetsLogic {
    // MARK: Training

    /// Kurze Auswahl aus den vorhandenen Arten (`ExerciseKind`).
    static let trainingKinds: [ExerciseKind] = [.walking, .running, .cycling, .swimming, .strength, .workout, .other]

    static let minMinutes = 5
    static let maxMinutes = Int(ExerciseMET.maxMinutes)
    static let minutesStep = 5
    static let defaultMinutes = 30
    /// D52: Obergrenze für selbst eingetragene Trainings-kcal (Stufe-2-Punkt 10: keine tausenden kcal).
    static let maxManualKcal = 1500

    /// D52: eigener Wert, auf 0 bis `maxManualKcal` begrenzt; ohne eigenen Wert der Richtwert.
    static func savedKcal(estimate: Double, manual: Int?) -> Double {
        guard let manual else { return estimate }
        return Double(min(max(manual, 0), maxManualKcal))
    }

    /// Dauer in den erlaubten Grenzen, auf 5 Minuten gerundet.
    static func clampedMinutes(_ value: Int) -> Int {
        let stepped = Int((Double(value) / Double(minutesStep)).rounded()) * minutesStep
        return min(max(stepped, minMinutes), maxMinutes)
    }

    /// Geschätzte kcal nur, wenn die Regel Zahlen zeigt (`ExerciseRules.showsKcal`); sonst `nil`.
    static func shownKcal(kind: ExerciseKind, intensity: ExerciseIntensity, minutes: Int, weightKg: Double,
                          showsKcal: Bool) -> Int? {
        guard showsKcal else { return nil }
        return Int(storedKcal(kind: kind, intensity: intensity, minutes: minutes, weightKg: weightKg).rounded())
    }

    /// Wert, der gespeichert wird (wie im vorhandenen Blatt: immer die MET-Schätzung, nur Information).
    static func storedKcal(kind: ExerciseKind, intensity: ExerciseIntensity, minutes: Int, weightKg: Double) -> Double {
        ExerciseMET.kcal(kind: kind, intensity: intensity, minutes: Double(minutes), weightKg: weightKg)
    }

    // MARK: Gewicht

    static let minKg = 35.0
    static let maxKg = 200.0

    /// Startwert in kg: auf 0,5 gerundet, in den Grenzen.
    static func initialKg(_ kg: Double) -> Double {
        guard kg.isFinite else { return 70 }
        return min(max((kg * 2).rounded() / 2, minKg), maxKg)
    }

    /// Grenzen in der gewählten Einheit.
    static func displayRange(_ unit: Units.Mass) -> ClosedRange<Double> {
        Units.displayMass(minKg, unit)...Units.displayMass(maxKg, unit)
    }

    /// Anzeigewert in den Grenzen der Einheit, auf 0,1 gerundet.
    static func clampedDisplay(_ value: Double, _ unit: Units.Mass) -> Double {
        let range = displayRange(unit)
        guard value.isFinite else { return range.lowerBound }
        return min(max((value * 10).rounded() / 10, range.lowerBound), range.upperBound)
    }

    /// Zu speichernde kg aus dem Anzeigewert (gleiche Rundung wie `Units.storedKg`), in den Grenzen.
    static func kgToStore(display value: Double, _ unit: Units.Mass) -> Double {
        let kg = Units.storedKg(fromDisplay: value, unit)
        return min(max(kg, minKg), maxKg)
    }

    /// Datum nie in der Zukunft.
    static func clampedDate(_ date: Date, now: Date = .now) -> Date { min(date, now) }

    /// Gewicht anbieten: nicht bei Essstörungs-Vorsicht (dieselbe Regel wie die Schnellaktion).
    static func offersWeight(plan: GainPlan?) -> Bool { Protection.offersWeightQuickAction(plan: plan) }
}
