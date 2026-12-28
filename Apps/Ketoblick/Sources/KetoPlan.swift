import Foundation
import Observation
import PhotoCore

/// Persönlicher Keto-Plan aus dem Fragebogen. Wird nur auf dem iPhone gespeichert.
struct KetoPlan: Codable, Equatable {
    enum Style: String, Codable, CaseIterable {
        /// Strenges Keto: 20 g Netto-Kohlenhydrate.
        case strict
        /// Keto: 30 g.
        case standard
        /// Sanftes Keto: 50 g.
        case moderate
        /// Low-Carb: 100 g.
        case lowcarb

        var budget: Double {
            switch self {
            case .strict: return 20
            case .standard: return 30
            case .moderate: return 50
            case .lowcarb: return 100
            }
        }
    }

    enum Goal: String, Codable {
        case lose, energy, bloodSugar, explore

        /// Ziele in der Reihenfolge der Auswahl.
        static let offered: [Goal] = [.lose, .energy, .bloodSugar, .explore]
    }
    enum Sex: String, Codable { case male, female, other }

    var style: Style
    var goal: Goal
    var sex: Sex
    var age: Int
    var heightCm: Double
    var weightKg: Double
    var netCarbBudget: Double
    var proteinTarget: Double
    var fatTarget: Double
    var kcalTarget: Double
    var startDate: Date
    /// Nimmt Medikamente gegen Diabetes (Insulin, Tabletten): vor dem Start ärztlich besprechen.
    var medsCaution: Bool
    /// Schwanger oder stillend: kein strenges Keto.
    var pregnancyCaution: Bool
    /// Essstörung (jetzt/früher) oder keine Angabe: keine Kalorien zeigen, kein Defizit, Hilfe-Adressen.
    var edCaution: Bool
    /// Niedriger BMI beim Start: kein Defizit.
    var lowBMI: Bool
    /// Nimmt SGLT2-Hemmer („…gliflozin“), egal wofür, oder weiß es nicht: Gefahr einer Übersäuerung.
    var sglt2: Bool? = nil
    /// Nierenkrankheit: kein Richtwert für Eiweiß.
    var kidney: Bool? = nil
    /// Selbst eingestellte Werte bleiben beim erneuten Ausfüllen des Fragebogens stehen.
    var ownBudget: Bool? = nil
    var ownProtein: Bool? = nil
    var ownFat: Bool? = nil

    var sglt2Caution: Bool { sglt2 ?? false }
    var kidneyCaution: Bool { kidney ?? false }
    var hasCaution: Bool { medsCaution || pregnancyCaution || edCaution || lowBMI || sglt2Caution || kidneyCaution }
    /// Tagesgrenze. In Schwangerschaft und Stillzeit gibt es keine: nur Tagebuch, kein Urteil.
    var limit: Double? { pregnancyCaution ? nil : netCarbBudget }
    /// Rat, etwas wegzulassen oder nur die Hälfte zu essen, gibt es nur ohne Schutz-Hinweis.
    var allowsLess: Bool { !hasCaution }
    /// Mittel, bei denen wenig Kohlenhydrate gefährlich werden können. Die Frage nennt Diabetes und Blutdruck zusammen, deshalb gilt beides.
    var needsDoctorFirst: Bool { medsCaution || sglt2Caution }
    /// Serien, Etappen, Abzeichen und „x von y Tagen passten“: nicht bei Essstörung, nicht ohne Grenze, nicht vor dem Arztgespräch.
    var showsRewards: Bool { !edCaution && !pregnancyCaution && !needsDoctorFirst }
    /// Richtwert für Eiweiß; bei Nierenkrankheit und ohne Grenze keiner.
    var shownProtein: Double? { kidneyCaution || pregnancyCaution ? nil : proteinTarget }
    var shownFat: Double? { pregnancyCaution ? nil : fatTarget }
    /// Kalorien werden nur gezeigt, wenn kein Hinweis auf eine Essstörung vorliegt.
    var showsCalories: Bool { !edCaution }
    /// Ob die Kalorien ein Abnehm-Defizit enthalten (gleiche Bedingung wie in `make`).
    var hasDeficit: Bool {
        goal == .lose && !lowBMI && !edCaution && !pregnancyCaution && !needsDoctorFirst
            && KetoPlan.bmi(weight: weightKg, heightCm: heightCm) >= 20
    }

    static func bmi(weight: Double, heightCm: Double) -> Double {
        let m = heightCm / 100
        return m > 0 ? weight / (m * m) : 0
    }

    /// Grundumsatz nach Mifflin-St Jeor.
    static func bmr(sex: Sex, weight: Double, heightCm: Double, age: Int) -> Double {
        let base = 10 * weight + 6.25 * heightCm - 5 * Double(age)
        switch sex {
        case .male: return base + 5
        case .female: return base - 161
        case .other: return base - 78
        }
    }

    /// - Parameter previous: der bisherige Plan beim erneuten Ausfüllen. Startdatum und eigene Werte bleiben erhalten.
    static func make(from answers: OnboardingAnswers, now: Date = .now, keeping previous: KetoPlan? = nil) -> KetoPlan {
        var style = Style(rawValue: answers["style"] ?? "") ?? .standard
        let goal = Goal(rawValue: answers["goal"] ?? "") ?? .explore
        let sex = Sex(rawValue: answers["sex"] ?? "") ?? .other
        let year = answers.int("birthYear") ?? Calendar.current.component(.year, from: now) - 35
        let age = max(18, AgeGate.age(birthYear: year, now: now))
        let height = answers.double("height") ?? 172
        let weight = answers.double("weight") ?? 78

        let meds = answers["meds"] == "yes" || answers["meds"] == "unsure"
        let sglt2 = answers["sglt2"] == "yes" || answers["sglt2"] == "unsure"
        let kidney = answers["kidney"] == "yes" || answers["kidney"] == "unsure"
        // Wer die Frage beantwortet und danach „Männlich“ wählt, sieht sie nicht mehr: Dann gilt die alte Antwort nicht.
        let pregnant = answers["pregnant"] == "yes" && sex != .male
        let ed = answers["edHistory"] == "yes" || answers["edHistory"] == "skip"
        let startBMI = KetoPlan.bmi(weight: weight, heightCm: height)
        let lowBMI = startBMI < 18.5

        // In Schwangerschaft und Stillzeit keine Keto-Stufe; die App zeigt dann gar keine Grenze (`limit`).
        if pregnant { style = .lowcarb }

        let activity: Double
        switch answers["activity"] {
        case "low": activity = 1.35
        case "high": activity = 1.7
        default: activity = 1.5
        }
        let maintenance = KetoPlan.bmr(sex: sex, weight: weight, heightCm: height, age: age) * activity
        let allowsDeficit = goal == .lose && !lowBMI && !ed && !pregnant && !meds && !sglt2 && startBMI >= 20
        let deficit: Double = allowsDeficit ? 400 : 0
        let minimumKcal: Double = sex == .male ? 1600 : 1400
        let kcal = (max(maintenance - deficit, minimumKcal) / 10).rounded() * 10

        // Eiweiß 1,5 g je kg, bei Übergewicht bezogen auf das Gewicht bei BMI 25.
        let referenceWeight = min(weight, 25 * pow(height / 100, 2))
        let protein = (referenceWeight * 1.5).rounded()
        let carbs = style.budget
        let fat = max(((kcal - protein * 4 - carbs * 4) / 9).rounded(), 40)

        var plan = KetoPlan(
            style: style, goal: goal, sex: sex, age: age, heightCm: height, weightKg: weight,
            netCarbBudget: carbs, proteinTarget: protein, fatTarget: fat, kcalTarget: kcal, startDate: now,
            medsCaution: meds, pregnancyCaution: pregnant, edCaution: ed, lowBMI: lowBMI,
            sglt2: sglt2, kidney: kidney
        )
        if let previous { plan.keepOwnValues(of: previous) }
        return plan
    }
}

extension KetoPlan {
    /// Das eigene Budget gehört zur gewählten Stufe: Wer eine andere wählt, bekommt deren Wert.
    mutating func keepOwnValues(of previous: KetoPlan) {
        startDate = previous.startDate
        if previous.ownBudget == true, previous.style == style, !pregnancyCaution {
            netCarbBudget = previous.netCarbBudget
            ownBudget = true
        }
        if previous.ownProtein == true, !kidneyCaution {
            proteinTarget = previous.proteinTarget
            ownProtein = true
        }
        if previous.ownFat == true {
            fatTarget = previous.fatTarget
            ownFat = true
        }
    }
}

/// Lädt und speichert den Plan.
@MainActor
@Observable
final class PlanStore {
    private static let key = "keto.plan"
    private static let limitsKey = "keto.limits"
    var plan: KetoPlan? {
        didSet {
            save()
            remember()
        }
    }
    /// Welche Grenze ab welchem Tag galt.
    private(set) var limits = BudgetHistory()

    init() {
        if let data = UserDefaults.standard.data(forKey: Self.limitsKey) {
            limits = (try? JSONDecoder().decode(BudgetHistory.self, from: data)) ?? BudgetHistory()
        }
        if let data = UserDefaults.standard.data(forKey: Self.key) {
            plan = try? JSONDecoder().decode(KetoPlan.self, from: data)
        }
        if limits.entries.isEmpty { remember() }
    }

    /// Tagesgrenze Netto-Kohlenhydrate (ohne Plan 30 g); `nil` = Tagebuch ohne Grenze.
    var limit: Double? { plan == nil ? 30 : plan?.limit }
    var allowsLess: Bool { plan?.allowsLess ?? true }
    var showsRewards: Bool { plan?.showsRewards ?? true }

    private func remember() {
        guard plan != nil else {
            limits = BudgetHistory()
            UserDefaults.standard.removeObject(forKey: Self.limitsKey)
            return
        }
        limits.set(limit, from: DayKey.key(.now))
        if let data = try? JSONEncoder().encode(limits) { UserDefaults.standard.set(data, forKey: Self.limitsKey) }
    }

    private func save() {
        if let plan, let data = try? JSONEncoder().encode(plan) {
            UserDefaults.standard.set(data, forKey: Self.key)
        } else {
            UserDefaults.standard.removeObject(forKey: Self.key)
        }
    }
}

/// Etappen: Anzahl der Tage im Budget, zusammengezählt (nicht am Stück).
enum Journey {
    static let milestones = [1, 3, 7, 14, 30]

    /// Index der aktuellen Etappe (erste nicht erreichte) oder `nil`, wenn alle erreicht sind.
    static func currentIndex(greenDays: Int) -> Int? {
        milestones.firstIndex { greenDays < $0 }
    }
}
