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
    /// Alte Sammelfrage „Diabetes oder Bluthochdruck“. Heute: Insulin oder Blutdruckmittel. Zählt nur noch, solange die zwei neuen Antworten fehlen.
    var medsCaution: Bool
    /// Schwanger oder stillend: kein strenges Keto.
    var pregnancyCaution: Bool
    /// Essstörung (jetzt/früher) oder keine Angabe: keine Kalorien zeigen, kein Defizit, Hilfe-Adressen.
    var edCaution: Bool
    /// Niedriger BMI beim Start: kein Defizit.
    var lowBMI: Bool
    /// Nimmt SGLT2-Hemmer („…gliflozin“), egal wofür, oder weiß es nicht: Gefahr einer Übersäuerung.
    var sglt2: Bool? = nil
    /// Insulin oder andere Mittel, die Unterzucker auslösen können, oder „weiß nicht“. `nil` = noch nicht einzeln gefragt.
    var insulin: Bool? = nil
    /// Mittel gegen Bluthochdruck oder „weiß nicht“. `nil` = noch nicht einzeln gefragt.
    var pressure: Bool? = nil
    /// Tagesgrenze, die die Person mit ihrer Praxis vereinbart und selbst eingetragen hat. Die App schlägt keine vor.
    var practiceLimit: Double? = nil
    /// Nierenkrankheit: kein Richtwert für Eiweiß.
    var kidney: Bool? = nil
    /// Selbst eingestellte Werte bleiben beim erneuten Ausfüllen des Fragebogens stehen.
    var ownBudget: Bool? = nil
    var ownProtein: Bool? = nil
    var ownFat: Bool? = nil

    var sglt2Caution: Bool { sglt2 ?? false }
    var kidneyCaution: Bool { kidney ?? false }
    var insulinCaution: Bool { insulin ?? false }
    var pressureCaution: Bool { pressure ?? false }
    /// Angaben aus der alten Sammelfrage oder gar keine: neu fragen, bis dahin gilt die strengste Fassung.
    var needsMedsAnswers: Bool { sglt2 == nil || medsCaution && (insulin == nil || pressure == nil) }
    var hasCaution: Bool {
        needsMedsAnswers || sglt2Caution || insulinCaution || pressureCaution || pregnancyCaution || edCaution || lowBMI || kidneyCaution
    }
    /// Tagesgrenze; `nil` = nur Tagebuch, kein Urteil. So ist es in Schwangerschaft und Stillzeit, mit SGLT2-Hemmern und solange
    /// die Fragen zu Medikamenten offen sind. Mit Insulin gilt nur ein Wert, den die Person mit ihrer Praxis vereinbart hat.
    var limit: Double? {
        if !allowsLimit { return nil }
        return insulinCaution ? practiceLimit : netCarbBudget
    }
    var allowsLimit: Bool { !pregnancyCaution && !sglt2Caution && !needsMedsAnswers }
    /// Tausche senken die Kohlenhydrate: nicht ohne Grenze und nicht mit Insulin.
    var allowsSwaps: Bool { limit != nil && !insulinCaution }
    /// Rat, etwas wegzulassen oder nur die Hälfte zu essen, gibt es nur ohne Schutz-Hinweis.
    var allowsLess: Bool { !hasCaution }
    /// Mittel, bei denen wenig Kohlenhydrate gefährlich werden können. Blutdruckmittel allein gehören nicht dazu.
    var needsDoctorFirst: Bool { sglt2Caution || insulinCaution || needsMedsAnswers }
    /// Serien, Etappen, Abzeichen und „x von y Tagen passten“: nicht bei Essstörung, nicht ohne Grenze, nicht vor dem Arztgespräch.
    var showsRewards: Bool { !edCaution && !pregnancyCaution && !needsDoctorFirst }
    /// Eigene Richtwerte der App gibt es nicht ohne Grenze und nicht mit Insulin.
    var showsTargets: Bool { limit != nil && !insulinCaution }
    /// Richtwert für Eiweiß; auch bei Nierenkrankheit keiner.
    var shownProtein: Double? { kidneyCaution || !showsTargets ? nil : proteinTarget }
    var shownFat: Double? { showsTargets ? fatTarget : nil }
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

        // „Weiß nicht“ zählt wie „Ja“. Wer die alte Sammelfrage mit „Nein“ beantwortet hat, nimmt weder Insulin noch Blutdruckmittel.
        func takes(_ id: String) -> Bool? { answers[id].map { $0 != "no" } ?? (id != "sglt2" && answers["meds"] == "no" ? false : nil) }
        let sglt2 = takes("sglt2")
        let insulin = takes("insulin")
        let pressure = takes("pressure")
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
        let allowsDeficit = goal == .lose && !lowBMI && !ed && !pregnant 
            && sglt2 == false && insulin == false && pressure != nil && startBMI >= 20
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
            medsCaution: insulin ?? true || pressure ?? true, pregnancyCaution: pregnant, edCaution: ed, lowBMI: lowBMI,
            sglt2: sglt2, insulin: insulin, pressure: pressure, kidney: kidney
        )
        if let previous { plan.keepOwnValues(of: previous) }
        return plan
    }
}

extension KetoPlan {
    static let medsQuestions = ["sglt2", "insulin", "pressure"]

    /// Führen diese Antworten zu einem Tagebuch ohne Tagesgrenze? Für die letzte Seite des Fragebogens.
    static func isDiary(_ answers: OnboardingAnswers) -> Bool {
        func takes(_ id: String) -> Bool { ["yes", "unsure"].contains(answers[id] ?? "") }
        return takes("sglt2") || takes("insulin") || takes("meds") && answers["insulin"] == nil
            || answers["pregnant"] == "yes" && answers["sex"] != "male"
    }

    /// Neuer Plan mit den Antworten auf die drei Fragen; alles andere bleibt, wie es war.
    func answering(_ meds: [String: String], stored: OnboardingAnswers, now: Date = .now) -> KetoPlan {
        var answers = stored
        if answers["weight"] == nil {
            // Fragebogen nicht mehr da: aus dem Plan zurückrechnen.
            let year = Calendar.current.component(.year, from: now) - age
            answers = OnboardingAnswers(values: [
                "goal": goal.rawValue, "style": style.rawValue, "sex": sex.rawValue, "birthYear": String(year), "height": String(heightCm),
                "weight": String(weightKg), "kidney": kidneyCaution ? "yes" : "no", "pregnant": pregnancyCaution ? "yes" : "no",
                "edHistory": edCaution ? "yes" : "no"
            ])
        }
        for (id, value) in meds { answers[id] = value }
        return KetoPlan.make(from: answers, now: now, keeping: self)
    }

    /// Eingetippte Grenze der Praxis; `nil`, wenn es keine Zahl von 20 bis 400 ist.
    static func practiceValue(_ text: String) -> Double? {
        GramText.parse(text).flatMap { (20...400).contains($0) ? $0.rounded() : nil }
    }

    /// Was zur Auswertung mitgeht: ohne Grenze weder Rest noch Stil, mit einem Wert der Praxis nur der Rest.
    static func requestContext(plan: KetoPlan?, remaining: Double) -> [String: String] {
        guard plan == nil || plan?.limit != nil else { return [:] }
        var context = ["remaining_net_carbs": String(Int(max(remaining, 0).rounded()))]
        guard plan?.insulinCaution != true else { return context }
        switch plan?.style {
        case .strict: context["style"] = "strict"
        case .lowcarb: context["style"] = "lowcarb"
        default: context["style"] = "keto"
        }
        return context
    }

    /// Das eigene Budget gehört zur gewählten Stufe: Wer eine andere wählt, bekommt deren Wert.
    mutating func keepOwnValues(of previous: KetoPlan) {
        startDate = previous.startDate
        if previous.ownBudget == true, previous.style == style, !pregnancyCaution {
            netCarbBudget = previous.netCarbBudget
            ownBudget = true
        }
        if insulinCaution { practiceLimit = previous.practiceLimit }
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

/// Übliche Handelsnamen im Land des iPhones, damit man das Mittel an der Packung erkennt. Quellen (nur Suchauszug, 28.12.2026):
/// fda.gov, canada.ca, nice.org.uk, amboss.com; Edistride und Ebymect: PMC7368210.
enum MedNames {
    static func sglt2(region: String) -> String {
        switch region.uppercased() {
        case "US": return "Farxiga, Jardiance, Invokana"
        case "CA", "GB": return "Forxiga, Jardiance, Invokana"
        case "ES": return "Forxiga, Jardiance, Edistride, Ebymect"
        default: return "Forxiga, Jardiance, Xigduo"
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
        // Auch ein gespeicherter Plan kann heute eine andere Grenze haben als gestern (neue Regeln zu Medikamenten).
        if limits.entries.isEmpty || plan != nil { remember() }
    }

    /// Tagesgrenze Netto-Kohlenhydrate (ohne Plan 30 g); `nil` = Tagebuch ohne Grenze.
    var limit: Double? { plan == nil ? 30 : plan?.limit }
    /// Grenzen für den Verlauf. Führt der Plan nur ein Tagebuch, beurteilt die App auch frühere Tage nicht.
    var shownLimits: BudgetHistory { limit == nil ? BudgetHistory(always: nil) : limits }
    var allowsLess: Bool { plan?.allowsLess ?? true }
    var allowsSwaps: Bool { plan?.allowsSwaps ?? true }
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
