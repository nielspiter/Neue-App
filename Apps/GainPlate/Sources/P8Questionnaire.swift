import Foundation
import PhotoCore

/// Paket P8 (Nr. 43): Feinheiten im Fragebogen, nur mit den Fragearten des Kerns (`.choice`).
/// - Aktivität: Schrittzahlen als grobe Hilfe in den Untertiteln (Einteilung nach Tudor-Locke und Bassett 2004);
///   die Faktoren bleiben wie bisher.
/// - Trainingsart (`trainingType`, nur bei Training): Ausdauer plant 25 statt 28 % der Kalorien als Fett, der Rest
///   geht in die Kohlenhydrate. Kraft und gemischt ändern nichts.
/// - Eiweiß-Vorliebe (`proteinPreference`): eher mehr oder eher weniger ändert das Eiweiß um 0,2 g je kg, innerhalb
///   der Grenzen des Programms (1,2 bis 2,5 g je kg). Die Kalorien bleiben gleich; die Kohlenhydrate gleichen aus.
/// Beide Fragen lassen sich überspringen; ohne Antwort bleibt der Plan wie bisher. Die Antworten speichert der Kern
/// mit dem Fragebogen nur auf dem iPhone.
enum P8Questionnaire {
    static let trainingTypeID = "trainingType"
    static let proteinPreferenceID = "proteinPreference"

    enum TrainingType: String, CaseIterable {
        case strength, endurance, mixed
    }

    enum ProteinPreference: String, CaseIterable {
        case standard, more, less

        /// Änderung in g je kg Körpergewicht.
        var deltaPerKg: Double {
            switch self {
            case .standard: return 0
            case .more: return P8Questionnaire.proteinStepPerKg
            case .less: return -P8Questionnaire.proteinStepPerKg
            }
        }
    }

    /// Fettanteil an den Kalorien ab Werk (wie `GainPlan.make`) und bei vor allem Ausdauer.
    /// Quelle (Messlatte Nr. 38, `NumberSources.fat`): EFSA NDA Panel. Scientific Opinion on Dietary Reference Values for
    /// fats. EFSA Journal 2010;8(3):1461. doi:10.2903/j.efsa.2010.1461: „fats should range between 20 to 35% of the total
    /// energy intake“. DGE-Position: Richtwerte für die Energiezufuhr aus Kohlenhydraten und Fett (2011): „30 EN %, bei
    /// körperlich aktiven Personen 35 EN %“. 28 % und 25 % liegen im EFSA-Bereich, knapp unter dem DGE-Richtwert; der
    /// genaue Wert ist eine eigene Festlegung (mehr Raum für Kohlenhydrate rund ums Training).
    static let defaultFatShare = 0.28
    static let enduranceFatShare = 0.25
    static let proteinStepPerKg = 0.2

    /// Eiweiß in g, um die Vorliebe (g je kg) verschoben, in den Grenzen des Programms.
    static func shiftedProtein(_ protein: Double, delta: Double, referenceKg: Double) -> Double {
        (ProgramRules.clampProtein(protein / referenceKg + delta) * referenceKg).rounded()
    }

    /// Gewicht, auf das sich „g je kg“ im Plan bezieht (wie `GainPlan.make`: beim Abnehmen höchstens bis BMI 25, sonst bis BMI 30).
    static func proteinReferenceKg(_ plan: GainPlan) -> Double {
        let weight: Double = max(plan.startWeight, 1)
        return max(GainPlan.proteinReferenceKg(weight: weight, heightCm: plan.heightCm, losing: plan.goal == .lose), 1)
    }

    /// Plan aus dem Fragebogen mit den beiden neuen Antworten. Ohne Antworten unverändert.
    static func adjust(_ plan: GainPlan, answers: OnboardingAnswers) -> GainPlan {
        let type: TrainingType? = TrainingType(rawValue: answers[trainingTypeID] ?? "")
        let preference: ProteinPreference? = ProteinPreference(rawValue: answers[proteinPreferenceID] ?? "")
        let endurance: Bool = type == .endurance && answers["trainingDays"] != "0"
        let delta: Double = preference?.deltaPerKg ?? 0
        guard endurance || delta != 0 else { return plan }
        var p = plan
        if endurance {
            p.fatTarget = (p.kcalTarget * enduranceFatShare / 9).rounded()
        }
        if delta != 0 {
            let reference: Double = proteinReferenceKg(p)
            func shifted(_ protein: Double) -> Double { shiftedProtein(protein, delta: delta, referenceKg: reference) }
            p.proteinTarget = shifted(p.proteinTarget)
            p.proteinFormula = p.proteinFormula.map(shifted)
            p.proteinBeforeRaise = p.proteinBeforeRaise.map(shifted)
            p.proteinRaised = p.proteinRaised.map(shifted)
        }
        p.carbsTarget = max(((p.kcalTarget - p.proteinTarget * 4 - p.fatTarget * 9) / 4).rounded(), 0)
        return p
    }
}
