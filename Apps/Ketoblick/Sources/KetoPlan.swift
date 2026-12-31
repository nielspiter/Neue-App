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
    /// Freiwillige Angaben zum Körper; `nil` = nicht angegeben. Es wird nie ein Wert angenommen.
    var sex: Sex?
    var age: Int
    var heightCm: Double?
    var weightKg: Double?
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
    /// Anderes Mittel gegen Diabetes ohne bekanntes Unterzucker-Risiko, z. B. Metformin: nur ein allgemeiner Hinweis.
    var otherDiabetes: Bool? = nil
    /// Tagesgrenze, die die Person mit ihrer Praxis vereinbart und selbst eingetragen hat. Die App schlägt keine vor.
    var practiceLimit: Double? = nil
    /// Nierenkrankheit: kein Richtwert für Eiweiß.
    var kidney: Bool? = nil
    /// Selbst eingestellte Werte bleiben beim erneuten Ausfüllen des Fragebogens stehen.
    var ownBudget: Bool? = nil
    var ownProtein: Bool? = nil
    var ownFat: Bool? = nil
    /// Aktivität: `low`, `medium` oder `high`.
    var activity: String? = nil
    /// Ob alle Angaben für die Richtwerte da waren. `nil` = Plan aus einer alten Fassung, die immer nach allem gefragt hat.
    var bodyKnown: Bool? = nil

    /// Größe, Gewicht, Geschlecht, Aktivität und Jahrgang sind bekannt. Sonst gibt es weder Richtwerte noch ein Defizit.
    var knowsBody: Bool { bodyKnown ?? true }
    /// Ohne Größe und Gewicht lässt sich Untergewicht nicht ausschließen: Dann gilt die vorsichtige Fassung.
    var knowsBMI: Bool { heightCm != nil && weightKg != nil }

    var sglt2Caution: Bool { sglt2 ?? false }
    var kidneyCaution: Bool { kidney ?? false }
    var insulinCaution: Bool { insulin ?? false }
    var pressureCaution: Bool { pressure ?? false }
    var otherDiabetesCaution: Bool { otherDiabetes ?? false }
    /// Fotowerte sind geschätzt, „netto“ zieht mehrwertige Alkohole ab: Daraus darf niemand eine Insulin-Dosis berechnen.
    var showsDoseWarning: Bool { insulinCaution || needsMedsAnswers }
    /// Angaben aus der alten Sammelfrage oder gar keine: neu fragen, bis dahin gilt die strengste Fassung.
    var needsMedsAnswers: Bool { sglt2 == nil || medsCaution && (insulin == nil || pressure == nil) }
    var hasCaution: Bool {
        needsMedsAnswers || sglt2Caution || insulinCaution || pressureCaution || otherDiabetesCaution || pregnancyCaution || edCaution || lowBMI || kidneyCaution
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
    /// Rat, etwas wegzulassen oder nur die Hälfte zu essen, gibt es nur ohne Schutz-Hinweis und nur, wenn Untergewicht ausgeschlossen ist.
    var allowsLess: Bool { !hasCaution && knowsBMI }
    /// Mittel, bei denen wenig Kohlenhydrate gefährlich werden können. Blutdruckmittel allein gehören nicht dazu.
    var needsDoctorFirst: Bool { sglt2Caution || insulinCaution || needsMedsAnswers }
    /// Serien, Etappen, Abzeichen und „x von y Tagen passten“: nicht bei Essstörung, nicht ohne Grenze, nicht vor dem Arztgespräch.
    var showsRewards: Bool { !edCaution && !pregnancyCaution && !needsDoctorFirst }
    /// Eigene Richtwerte der App gibt es nicht ohne Grenze und nicht mit Insulin.
    var allowsTargets: Bool { limit != nil && !insulinCaution }
    /// Dazu müssen alle Angaben zum Körper da sein.
    var showsTargets: Bool { allowsTargets && knowsBody }
    /// Hinweis, dass Angaben fehlen; nicht bei Essstörung, dort lädt die App nicht zum Eintragen des Gewichts ein.
    var showsBodyHint: Bool { allowsTargets && !knowsBody && !edCaution }
    /// Der Rat bei Untergewicht, solange Größe oder Gewicht fehlen: für jedes Ziel, mit und ohne Grenze. Bei Essstörung steht der eigene Hinweis da.
    var showsLowWeightNote: Bool { !knowsBMI && !edCaution }
    /// Richtwert für Eiweiß; auch bei Nierenkrankheit keiner. Ein selbst eingestellter Wert bleibt auch ohne Angaben zum Körper.
    var shownProtein: Double? { kidneyCaution || !allowsTargets || !(knowsBody || ownProtein == true) ? nil : proteinTarget }
    var shownFat: Double? { allowsTargets && (knowsBody || ownFat == true) ? fatTarget : nil }
    /// Kalorien werden nur gezeigt, wenn kein Hinweis auf eine Essstörung vorliegt.
    var showsCalories: Bool { !edCaution }
    /// Ob die Kalorien ein Abnehm-Defizit enthalten (gleiche Bedingung wie in `make`).
    var hasDeficit: Bool {
        guard knowsBody, let heightCm, let weightKg else { return false }
        return goal == .lose && !lowBMI && !edCaution && !pregnancyCaution && !needsDoctorFirst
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

    /// - Parameter previous: der bisherige Plan beim erneuten Ausfüllen. Startdatum, eigene Werte und Angaben zum Körper bleiben erhalten.
    static func make(from answers: OnboardingAnswers, now: Date = .now, keeping previous: KetoPlan? = nil) -> KetoPlan {
        var style = Style(rawValue: answers["style"] ?? "") ?? .standard
        let goal = Goal(rawValue: answers["goal"] ?? "") ?? .explore
        let sex = Sex(rawValue: answers["sex"] ?? "") ?? previous?.sex
        let birthYear = answers.int("birthYear")
        let age = max(18, AgeGate.age(birthYear: birthYear ?? TextLanguage.calendar.component(.year, from: now) - 35, now: now))
        // Fehlt eine Angabe, bleibt sie leer. Der Fragebogen fragt Größe und Gewicht nur beim Ziel „Abnehmen“, alles andere steht unter „Ich“.
        let height = answers.double("height") ?? previous?.heightCm
        let weight = answers.double("weight") ?? previous?.weightKg
        let activity = answers["activity"] ?? previous?.activity

        // „Weiß nicht“ zählt wie „Ja“. Wer die alte Sammelfrage mit „Nein“ beantwortet hat, nimmt weder Insulin noch Blutdruckmittel.
        func takes(_ id: String) -> Bool? { answers[id].map { $0 != "no" && $0 != "other" } ?? (id != "sglt2" && answers["meds"] == "no" ? false : nil) }
        let sglt2 = takes("sglt2")
        let insulin = takes("insulin")
        let pressure = takes("pressure")
        let kidney = answers["kidney"] == "yes" || answers["kidney"] == "unsure"
        // Die Frage geht an alle: Ein „Ja“ gilt immer, egal welches Geschlecht gespeichert ist.
        let pregnant = answers["pregnant"] == "yes"
        let ed = answers["edHistory"] == "yes" || answers["edHistory"] == "skip"
        var startBMI: Double?
        if let height, let weight { startBMI = KetoPlan.bmi(weight: weight, heightCm: height) }
        let lowBMI = startBMI.map { $0 < 18.5 } ?? false

        // In Schwangerschaft und Stillzeit keine Keto-Stufe; die App zeigt dann gar keine Grenze (`limit`).
        if pregnant { style = .lowcarb }

        let carbs = style.budget
        // Ohne alle Angaben gibt es keine Richtwerte: Sie bleiben 0 und werden nirgends gezeigt (`knowsBody`).
        var kcal = 0.0, protein = 0.0, fat = 0.0
        var bodyKnown = false
        if let height, let weight, let sex, let activity, let startBMI, birthYear != nil {
            bodyKnown = true
            let factor: Double
            switch activity {
            case "low": factor = 1.35
            case "high": factor = 1.7
            default: factor = 1.5
            }
            let maintenance = KetoPlan.bmr(sex: sex, weight: weight, heightCm: height, age: age) * factor
            let allowsDeficit = goal == .lose && !lowBMI && !ed && !pregnant
                && sglt2 == false && insulin == false && pressure != nil && startBMI >= 20
            let deficit: Double = allowsDeficit ? 400 : 0
            let minimumKcal: Double = sex == .male ? 1600 : 1400
            kcal = (max(maintenance - deficit, minimumKcal) / 10).rounded() * 10

            // Eiweiß 1,5 g je kg, bei Übergewicht bezogen auf das Gewicht bei BMI 25.
            let referenceWeight = min(weight, 25 * pow(height / 100, 2))
            protein = (referenceWeight * 1.5).rounded()
            fat = max(((kcal - protein * 4 - carbs * 4) / 9).rounded(), 40)
        }

        var plan = KetoPlan(
            style: style, goal: goal, sex: sex, age: age, heightCm: height, weightKg: weight,
            netCarbBudget: carbs, proteinTarget: protein, fatTarget: fat, kcalTarget: kcal, startDate: now,
            medsCaution: insulin ?? true || pressure ?? true, pregnancyCaution: pregnant, edCaution: ed, lowBMI: lowBMI,
            sglt2: sglt2, insulin: insulin, pressure: pressure, otherDiabetes: answers["insulin"] == "other",
            kidney: kidney, activity: activity, bodyKnown: bodyKnown
        )
        if let previous { plan.keepOwnValues(of: previous) }
        return plan
    }
}

extension KetoPlan {
    static let medsQuestions = ["sglt2", "insulin", "pressure"]

    static func medsOptions(_ question: String) -> [String] {
        question == "insulin" ? ["no", "other", "yes", "unsure"] : ["no", "yes", "unsure"]
    }

    /// Was zu den drei Fragen schon bekannt ist; fehlt eine Antwort, bleibt sie offen. Zuerst zählt, was gespeichert ist.
    func medsAnswers(stored: OnboardingAnswers) -> [String: String] {
        let known: [String: Bool?] = ["sglt2": sglt2, "insulin": insulin, "pressure": pressure]
        var result: [String: String] = [:]
        for id in Self.medsQuestions {
            guard let takes = known[id] ?? nil else { continue }
            if let answer = stored[id], ["yes", "unsure"].contains(answer) == takes, answer != "other" || otherDiabetesCaution {
                result[id] = answer
            } else {
                result[id] = takes ? "yes" : id == "insulin" && otherDiabetesCaution ? "other" : "no"
            }
        }
        return result
    }

    /// Neuer Plan mit den Antworten auf die drei Fragen; alles andere bleibt, wie es war.
    func answering(_ meds: [String: String], stored: OnboardingAnswers, now: Date = .now) -> KetoPlan {
        var answers = complete(stored, now: now)
        for (id, value) in meds { answers[id] = value }
        return KetoPlan.make(from: answers, now: now, keeping: self)
    }

    /// Neuer Plan mit den freiwilligen Angaben zum Körper. Was im Blatt leer ist, gilt danach als nicht angegeben.
    func settingBody(_ body: [String: String], stored: OnboardingAnswers, now: Date = .now) -> KetoPlan {
        var answers = complete(stored, now: now)
        for id in Self.bodyQuestions { answers[id] = body[id] }
        for (id, value) in medsAnswers(stored: stored) { answers[id] = value }
        var base = self
        base.heightCm = nil
        base.weightKg = nil
        base.sex = nil
        base.activity = nil
        return KetoPlan.make(from: answers, now: now, keeping: base)
    }

    static let bodyQuestions = ["height", "weight", "sex", "activity"]

    /// Gespeicherte Antworten; ist der Fragebogen nicht mehr da, aus dem Plan zurückgerechnet. Das Geburtsjahr fragt er immer.
    private func complete(_ stored: OnboardingAnswers, now: Date) -> OnboardingAnswers {
        guard stored["birthYear"] == nil else {
            // Für einen fertigen Plan zählt, was er sagt: Früher blieb „Ja“ gespeichert, wenn die Frage nach „Männlich“ verschwand.
            var known = stored
            known["pregnant"] = pregnancyCaution ? "yes" : "no"
            return known
        }
        let year = TextLanguage.calendar.component(.year, from: now) - age
        var answers = OnboardingAnswers(values: [
            "goal": goal.rawValue, "style": style.rawValue, "birthYear": String(year), "kidney": kidneyCaution ? "yes" : "no",
            "pregnant": pregnancyCaution ? "yes" : "no", "edHistory": edCaution ? "yes" : "no"
        ])
        answers["sex"] = sex?.rawValue
        answers["height"] = heightCm.map { String($0) }
        answers["weight"] = weightKg.map { String($0) }
        // Alte Pläne haben die Aktivität nicht gespeichert, aber immer danach gefragt.
        answers["activity"] = activity ?? (knowsBody ? "medium" : nil)
        return answers
    }

    /// Eingetippte Grenze der Praxis; `nil`, wenn es keine Zahl von 20 bis 400 ist.
    static func practiceValue(_ text: String) -> Double? {
        GramText.parse(text).flatMap { (20...400).contains($0) ? $0.rounded() : nil }
    }

    /// Was mit der eingetippten Grenze geschieht. Unter 50 g ist sie so streng wie Keto: Dann fragt die App noch einmal nach.
    enum PracticeEntry: Equatable {
        case invalid
        case confirm(Double)
        case accepted(Double)
    }

    static func practiceEntry(_ text: String) -> PracticeEntry {
        guard let value = practiceValue(text) else { return .invalid }
        return value < 50 ? .confirm(value) : .accepted(value)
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

/// Hinweise für die ersten Tage mit weniger Kohlenhydraten, als Textschlüssel je Absatz. Der Rat, bei Übelkeit, Erbrechen oder schnellem
/// Atmen ärztliche Hilfe zu holen, steht bei jedem Plan mit Tagesgrenze. Ohne Grenze gibt es kein Keto; dort warnen die Schutz-Hinweise.
enum FirstDays {
    static let warning = "first.warning"

    static func plan(_ plan: KetoPlan) -> [[String]] {
        guard plan.limit != nil else { return [] }
        guard plan.hasCaution else { return [["plan.first.1"] + reassurance("plan.first.common", plan) + [warning], ["plan.first.2"], ["plan.first.3"]] }
        // Wie viel man trinken soll, klärt bei Nieren und Blutdruck die Praxis; bei Essstörung raten wir es nicht.
        let drinks = !plan.kidneyCaution && !plan.pressureCaution && !plan.edCaution
        return [(drinks ? ["plan.first.1"] : []) + [warning]]
    }

    /// Unter „Etappen“, nach Tagen seit dem Start; der erste Schlüssel ist der Titel.
    static func tip(_ plan: KetoPlan?, day: Int) -> [String] {
        if let plan, plan.hasCaution { return plan.limit != nil && day <= 3 ? ["tip.start.title", warning] : [] }
        switch day {
        case ...3: return ["tip.start.title", "tip.start"] + reassurance("tip.start.common", plan) + [warning]
        case 4...10: return ["tip.adapt.title", "tip.adapt"]
        case 11...30: return ["tip.routine.title", "tip.routine"]
        default: return ["tip.long.title", "tip.long"]
        }
    }

    /// „Müdigkeit oder Kopfweh sind häufig“ beruhigt: nur, wenn Untergewicht ausgeschlossen ist.
    private static func reassurance(_ key: String, _ plan: KetoPlan?) -> [String] { plan?.knowsBMI ?? true ? [key] : [] }
}

/// Das Blatt „Angaben zum Körper“ unter „Ich“: alles freiwillig, jedes Feld darf leer bleiben.
struct BodyEntry: Equatable {
    static let heights: ClosedRange<Double> = 140...215
    static let weights: ClosedRange<Double> = 40...220
    static let sexes = ["female", "male", "other"]
    static let activities = ["low", "medium", "high"]

    var height = ""
    var weight = ""
    var sex: String?
    var activity: String?

    init() {}

    init(plan: KetoPlan, stored: OnboardingAnswers) {
        height = plan.heightCm.map { GramText.text($0) } ?? ""
        weight = plan.weightKg.map { GramText.text($0) } ?? ""
        sex = plan.sex?.rawValue
        activity = plan.activity ?? stored["activity"]
    }

    /// Antworten wie aus dem Fragebogen, ohne leere Felder; `nil`, wenn eine Zahl nicht stimmen kann.
    var answers: [String: String]? {
        var result: [String: String] = [:]
        for (id, text, range) in [("height", height, Self.heights), ("weight", weight, Self.weights)] {
            if text.trimmingCharacters(in: .whitespaces).isEmpty { continue }
            guard let value = GramText.parse(text), range.contains(value) else { return nil }
            result[id] = String(value)
        }
        result["sex"] = sex
        result["activity"] = activity
        return result
    }
}

/// Übliche Handelsnamen im Land des iPhones, damit man das Mittel an der Packung erkennt; Kombi-Mittel eigens, weil dort viele nur an
/// Metformin denken. Quellen (nur Suchauszug, 28.12.2026): US dailymed.nlm.nih.gov, diatribe.org, Wikipedia; CA canada.ca, canjhealthtechnol.ca;
/// GB nice.org.uk, medicines.org.uk; FR ansm.sante.fr; IT aifa.gov.it; ES euskadi.eus; DE akdae.de; NL asz.nl; EU-weit ema.europa.eu;
/// CH swissmedic.ch, compendium.ch, ch.oddb.org; PL mp.pl, doz.pl, polpharma.pl. Insulin mit GLP-1: EU ema.europa.eu, US ajmc.com, CA pdf.hres.ca.
enum MedNames {
    static func sglt2(region: String) -> String {
        switch region.uppercased() {
        case "US": return "Farxiga, Jardiance, Invokana"
        case "CA", "GB", "FR": return "Forxiga, Jardiance, Invokana"
        case "ES", "IT": return "Forxiga, Edistride, Jardiance"
        default: return "Forxiga, Jardiance"
        }
    }

    static func combined(region: String) -> String {
        switch region.uppercased() {
        case "US": return "Xigduo XR, Synjardy, Invokamet, Trijardy XR"
        case "CA": return "Xigduo, Synjardy, Invokamet"
        case "ES", "IT": return "Xigduo, Ebymect, Synjardy"
        case "CH": return "Xigduo, Jardiance Met"
        case "PL": return "Xigduo, Synjardy, Diaflix Combo"
        default: return "Xigduo, Synjardy"
        }
    }

    /// Spritzen mit Insulin und GLP-1 zugleich: Sie zählen als Insulin, auch wenn man sie für eine reine GLP-1-Spritze hält.
    static func insulinCombined(region: String) -> String {
        ["US", "CA"].contains(region.uppercased()) ? "Soliqua, Xultophy" : "Suliqua, Xultophy"
    }
}

/// Texte der Bezahlseite, passend zum Plan. Wer keine Tausche bekommt (SGLT2-Hemmer, Insulin, Schwangerschaft, offene Fragen), sieht
/// auch kein Versprechen dazu und kein „passt es“.
struct PaywallText: Equatable {
    let title: String
    let what: String
    /// Beispiel vor und nach dem Tausch; sonst nur ein Gericht mit seinem Wert.
    let showsSwapExample: Bool

    init(plan: KetoPlan?) {
        let isFull = plan?.allowsSwaps ?? true
        title = isFull ? "paywall.title" : "paywall.title.diary"
        what = isFull ? "paywall.what" : "paywall.what.diary"
        showsSwapExample = isFull
    }

    var example: [String] {
        showsSwapExample ? ["paywall.example.dish", "paywall.example.fits", "paywall.example.less", "paywall.example.a11y"] : ["paywall.example.dish"]
    }

    /// Jeder eigene Satz der Seite, auch Preise und Kleingedrucktes.
    var all: [String] {
        [title, what, "paywall.free"] + example + ["paywall.year", "paywall.month", "paywall.trial", "paywall.noTrial", "paywall.perYear",
            "paywall.perMonth", "paywall.inMonth", "paywall.cta.trial", "paywall.cta.start", "paywall.terms", "paywall.terms.trial",
            "paywall.terms.today", "paywall.renews.year", "paywall.renews.month", "paywall.reminder", "paywall.reminder.ask"]
    }
}

/// Schritte, die beim Auswerten zu lesen sind; nach Tauschen sucht die App nur, wenn sie welche zeigt.
enum ScanSteps {
    static func keys(plan: KetoPlan?) -> [String] {
        ["scan.step.1", "scan.step.2", "scan.step.3"] + (plan?.allowsSwaps ?? true ? ["scan.step.4"] : [])
    }
}

/// Unterseiten im Verlauf.
enum HistoryPage: Hashable {
    case journey, month

    /// „Etappen“ gibt es nur mit Belohnungen. Ändert sich die Antwort unter „Ich“, schließt sich die offene Seite.
    static func open(_ pages: [HistoryPage], showsRewards: Bool) -> [HistoryPage] {
        pages.filter { $0 != .journey || showsRewards }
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
            // Unlesbar: nicht als „kein Plan“ zuweisen, das löschte den gespeicherten Plan und die Grenzen des Verlaufs.
            if let saved = try? JSONDecoder().decode(KetoPlan.self, from: data) { plan = saved }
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
    var showsDoseWarning: Bool { plan?.showsDoseWarning ?? false }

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
        guard let plan else {
            UserDefaults.standard.removeObject(forKey: Self.key)
            return
        }
        if let data = try? JSONEncoder().encode(plan) { UserDefaults.standard.set(data, forKey: Self.key) }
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
