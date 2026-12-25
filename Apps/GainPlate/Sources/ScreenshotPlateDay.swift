import SwiftUI
import SwiftData
import PhotoCore

/// GP-0374: Beispielbestand der Bildschirmfotos „Dein Tag auf einem Teller“. Nur mit `-seedDemo YES -shotPlateDay …`, im
/// normalen Betrieb ohne Wirkung. Jeder Start ersetzt den vorigen Bestand ganz, damit die Reihenfolge der Bilder egal ist.
///
/// Werte: Haferbrei 640, Toast 410, Tofu-Pfanne ca. 600, Skyr 200 (ohne Foto), zusammen 1.850 wie gezeigt; geplant
/// Bolognese ca. 940; Gewicht 64,6 auf 67,8 kg, Ziel 74 kg; daraus Bedarf 2.610 und Zielbereich 2.740 bis 3.000 kcal.
/// Die 21 Tage davor: 15 im Bereich, 4 darunter, 2 darüber.
extension ScreenshotSupport {
    enum PlateDay: String {
        /// Vor dem Mittag (Haferbrei und Toast), nach dem Mittag, mit geplantem Abendessen, im Zielbereich, darüber.
        case beforeLunch, day, planned, inside, over
        /// Plan steht, noch nichts eingetragen.
        case first
    }

    nonisolated static var plateDay: PlateDay? {
        PlateDay(rawValue: UserDefaults.standard.string(forKey: "shotPlateDay") ?? "")
    }

    /// Merker: Der Bestand auf dem Gerät stammt aus `seedPlateDay`.
    private static let plateDaySeededKey = "shot.plateDaySeeded"

    /// Ein Gericht des Beispiels. `photo` leer = Eintrag ohne Foto.
    struct PlateDish {
        var nameKey: String
        var photo: String
        var kcal: Double
        var protein: Double
        var carbs: Double
        var fat: Double
        var estimated: Bool = false

        /// Gleiches Gericht mit anderer Menge; Nährwerte gehen mit.
        func scaled(to other: Double) -> PlateDish {
            var copy = self
            let factor: Double = other / kcal
            copy.kcal = other
            copy.protein = (protein * factor).rounded()
            copy.carbs = (carbs * factor).rounded()
            copy.fat = (fat * factor).rounded()
            return copy
        }
    }

    nonisolated static let plateDishes: [String: PlateDish] = [
        "oats": PlateDish(nameKey: "gp374.shot.oats", photo: "demo-oats", kcal: 640, protein: 24, carbs: 92, fat: 18),
        "toast": PlateDish(nameKey: "gp374.shot.toast", photo: "demo-toast", kcal: 410, protein: 18, carbs: 29, fat: 24),
        "tofu": PlateDish(nameKey: "gp374.shot.tofu", photo: "demo-tofu", kcal: 600, protein: 38, carbs: 30, fat: 35, estimated: true),
        "skyr": PlateDish(nameKey: "gp374.shot.skyr", photo: "", kcal: 200, protein: 24, carbs: 22, fat: 2),
        "pasta": PlateDish(nameKey: "gp374.shot.pasta", photo: "demo-pasta", kcal: 940, protein: 46, carbs: 108, fat: 36, estimated: true),
        "salad": PlateDish(nameKey: "gp374.shot.salad", photo: "demo-salad", kcal: 765, protein: 30, carbs: 58, fat: 45, estimated: true),
        "bowl": PlateDish(nameKey: "gp374.shot.bowl", photo: "demo-bowl", kcal: 905, protein: 40, carbs: 112, fat: 32, estimated: true),
        "curry": PlateDish(nameKey: "gp374.shot.curry", photo: "demo-curry", kcal: 980, protein: 42, carbs: 118, fat: 36, estimated: true),
        "chicken": PlateDish(nameKey: "gp375.shot.chicken", photo: "demo-chicken", kcal: 600, protein: 45, carbs: 33, fat: 32)
    ]

    /// Die 21 Tage vor heute, der älteste zuerst, bis zu vier Gerichte je Tag. Jedes Gericht hat überall dieselben kcal, damit
    /// Vorschläge, Listen und Tage einander nicht widersprechen.
    nonisolated static let platePast: [[(String, Double)]] = platePastNames.map { day in
        day.map { name in (name, plateDishes[name]?.kcal ?? 0) }
    }

    private nonisolated static let platePastNames: [[String]] = [
        ["oats", "toast", "salad", "pasta"],
        ["oats", "chicken", "pasta", "skyr"],
        ["oats", "chicken", "tofu", "curry"],
        ["oats", "toast", "salad", "bowl"],
        ["toast", "chicken", "salad", "curry"],
        ["oats", "chicken", "salad", "pasta"],
        ["oats", "toast", "salad", "curry"],
        ["oats", "toast", "tofu", "curry"],
        ["toast", "salad", "tofu", "curry"],
        ["oats", "curry", "pasta", "skyr"],
        ["oats", "chicken", "bowl", "tofu"],
        ["oats", "tofu", "curry", "pasta"],
        ["oats", "chicken", "salad", "pasta"],
        ["oats", "toast", "curry", "pasta"],
        ["oats", "curry", "pasta", "skyr"],
        ["oats", "chicken", "bowl", "tofu"],
        ["oats", "chicken", "salad", "tofu"],
        ["toast", "salad", "tofu", "curry"],
        ["oats", "bowl", "tofu", "pasta"],
        ["toast", "chicken", "salad", "curry"],
        ["toast", "chicken", "bowl", "curry"]
    ]

    /// Beginn des Beispiels: 112 Tage (16 Wochen) vor heute, erste Wiegung 64,6 kg.
    nonisolated static let plateWeeks = 16
    nonisolated static let plateStartKg: Double = 64.6
    nonisolated static let plateNowKg: Double = 67.8

    /// Wiegungen, jede Woche eine: steigt ruhig und leicht ungleichmäßig von 64,6 auf 67,8 kg.
    nonisolated static let plateWeights: [Double] = [
        64.6, 64.7, 65.0, 65.1, 65.3, 65.6, 65.7, 65.9, 66.2, 66.3, 66.4, 66.7, 66.9, 67.1, 67.3, 67.6, 67.8
    ]

    /// Ältere Tage (vor den 21): Summe je Tag, damit Jahr und Verlauf nicht leer sind. Einzelne Tage ohne Eintrag.
    nonisolated static func plateOlderKcal(daysAgo: Int) -> Double? {
        if daysAgo % 23 == 0 { return nil }
        if daysAgo % 22 == 5 { return 3_180 }
        if daysAgo % 8 == 3 { return 2_480 }
        return [2_800, 2_860, 2_920, 2_780][daysAgo % 4]
    }

    /// Füllt den Bestand; `false` ohne Startargument.
    static func seedPlateDay(context: ModelContext, planStore: PlanStore, now: Date = .now) -> Bool {
        guard let kind = plateDay else { return false }
        let defaults = UserDefaults.standard
        GainPlateStore.deleteAll(in: context)
        for key in [Z2TargetRange.referenceKgKey, Z2TargetRange.referenceDateKey, loseSeededKey, LoseEndedNotice.storageKey,
                    FastLossRaiseNote.storageKey, SafetyNotice.storageKey, SafetyNotice.belowCurrentShownKey] {
            defaults.removeObject(forKey: key)
        }
        Z2TargetRange.saveCustom(nil, for: .gain, defaults: defaults)
        defaults.set(true, forKey: plateDaySeededKey)
        let calendar = Calendar.current
        let isFirst: Bool = kind == .first
        let span: Int = isFirst ? 0 : plateWeeks * 7
        let start: Date = calendar.date(byAdding: .day, value: -span, to: now) ?? now
        planStore.plan = platePlan(startKg: isFirst ? plateNowKg : plateStartKg, start: start, calendar: calendar)
        if !isFirst {
            for (index, kg) in plateWeights.enumerated() {
                let day: Date = calendar.date(byAdding: .day, value: index * 7 - span, to: now) ?? now
                context.insert(WeightEntry(date: calendar.date(bySettingHour: 7, minute: 0, second: 0, of: day) ?? day, kg: kg))
            }
            seedPlatePast(context: context, now: now, calendar: calendar)
            seedPlateToday(kind, context: context, now: now, calendar: calendar)
        }
        try? context.save()
        return true
    }

    /// Nach einem Bild mit `-shotPlateDay` beginnt der übliche Beispielbestand wieder von vorn.
    static func clearPlateDay(context: ModelContext, planStore: PlanStore) {
        let defaults = UserDefaults.standard
        guard defaults.bool(forKey: plateDaySeededKey) else { return }
        defaults.removeObject(forKey: plateDaySeededKey)
        GainPlateStore.deleteAll(in: context)
        planStore.plan = nil
    }

    private static func platePlan(startKg: Double, start: Date, calendar: Calendar) -> GainPlan {
        let year: Int = calendar.component(.year, from: .now) - 27
        var plan = GainPlan.make(
            from: OnboardingAnswers(values: [
                "goal": "both", "sex": "male", "birthYear": String(year), "height": "182",
                "weight": String(startKg), "target": "74", "activity": "medium", "trainingDays": "4", "edHistory": "no"
            ]),
            now: start
        )
        // Richtwerte des Entwurfs (119 g, 393 g, 88 g ergeben 2.840 kcal).
        plan.kcalTarget = 2_840
        plan.proteinTarget = 119
        plan.carbsTarget = 393
        plan.fatTarget = 88
        return plan
    }

    private static func seedPlatePast(context: ModelContext, now: Date, calendar: Calendar) {
        let hours: [(Int, Int)] = [(8, 10), (13, 5), (19, 20), (16, 0)]
        var photos: [String: Data] = [:]
        for dish in plateDishes.values where !dish.photo.isEmpty { photos[dish.photo] = platePhoto(dish.photo) }
        for (index, parts) in platePast.enumerated() {
            guard let day = calendar.date(byAdding: .day, value: index - platePast.count, to: now) else { continue }
            for (slot, part) in parts.enumerated() {
                guard let dish = plateDishes[part.0] else { continue }
                context.insert(plateMeal(dish.scaled(to: part.1), at: hours[slot], day: day, photo: photos[dish.photo], calendar: calendar))
            }
        }
        for daysAgo in (platePast.count + 1)...(plateWeeks * 7) {
            guard let total = plateOlderKcal(daysAgo: daysAgo),
                  let day = calendar.date(byAdding: .day, value: -daysAgo, to: now),
                  let oats = plateDishes["oats"], let chicken = plateDishes["chicken"], let toast = plateDishes["toast"] else { continue }
            let parts: [PlateDish] = [oats.scaled(to: 700), chicken.scaled(to: 1_000), toast.scaled(to: total - 1_700)]
            for (slot, dish) in parts.enumerated() {
                context.insert(plateMeal(dish, at: hours[slot], day: day, photo: nil, calendar: calendar))
            }
        }
    }

    private static func seedPlateToday(_ kind: PlateDay, context: ModelContext, now: Date, calendar: Calendar) {
        var today: [(String, (Int, Int))] = [("oats", (8, 10)), ("toast", (10, 45))]
        if kind != .beforeLunch { today += [("tofu", (13, 15)), ("skyr", (14, 5))] }
        if kind == .inside || kind == .over { today.append(("pasta", (19, 20))) }
        for (name, time) in today {
            guard let dish = plateDishes[name] else { continue }
            context.insert(plateMeal(dish, at: time, day: now, photo: platePhoto(dish.photo), calendar: calendar))
        }
        // Darüber: noch ein Hähnchen am Abend, zusammen ca. 3.400 kcal (400 über dem Zielbereich).
        if kind == .over, let chicken = plateDishes["chicken"] {
            context.insert(plateMeal(chicken, at: (21, 0), day: now, photo: platePhoto(chicken.photo), calendar: calendar))
        }
        if kind == .planned, let pasta = plateDishes["pasta"] {
            let meal: Meal = plateMeal(pasta, at: (19, 20), day: now, photo: platePhoto(pasta.photo), calendar: calendar)
            context.insert(PlannedMeal(values: MealValues(meal), date: meal.date))
        }
    }

    private static func plateMeal(_ dish: PlateDish, at time: (Int, Int), day: Date, photo: Data?, calendar: Calendar) -> Meal {
        let date: Date = calendar.date(bySettingHour: time.0, minute: time.1, second: 0, of: day) ?? day
        let range: (low: Double, high: Double) = dish.estimated
            ? MealEstimate.range(kcal: dish.kcal, confidence: .medium, mixedDish: false) : (low: 0, high: 0)
        let proteinRange: (low: Double, high: Double) = dish.estimated
            ? MealEstimate.proteinRange(protein: dish.protein, confidence: .medium, mixedDish: false) : (low: 0, high: 0)
        return Meal(date: date, name: T(dish.nameKey), kcal: dish.kcal, protein: dish.protein, carbs: dish.carbs, fat: dish.fat,
                    confidence: dish.estimated ? "medium" : "manual", photo: photo, origin: dish.estimated ? .photo : .own,
                    kcalLow: range.low, kcalHigh: range.high, proteinLow: proteinRange.low, proteinHigh: proteinRange.high)
    }

    private static func platePhoto(_ name: String) -> Data? {
        guard !name.isEmpty, let url = Bundle.main.url(forResource: name, withExtension: "jpg") else { return nil }
        return try? Data(contentsOf: url)
    }
}

extension MealAnalysis {
    /// Beispiel-Ergebnis (`DemoMeal.json`, deutsch) in der gewählten Sprache; Zahlen bleiben. Lässt sich die Datei nicht
    /// lesen, bleibt sie, wie sie ist.
    static func localizedDemo(_ data: Data) -> Data {
        guard var meal = try? JSONDecoder().decode(MealAnalysis.self, from: data) else { return data }
        let keys: [String] = ["gp374.demo.tofu", "gp374.demo.broccoli", "gp374.demo.cauliflower", "gp374.demo.zucchini", "gp374.demo.sauce"]
        guard meal.items.count == keys.count else { return data }
        meal.mealName = T("gp374.shot.tofu")
        for (index, key) in keys.enumerated() { meal.items[index].name = T(key) }
        meal.gainTip = T("gp374.demo.tip")
        meal.confidenceReason = T("gp374.demo.reason")
        return (try? JSONEncoder().encode(meal)) ?? data
    }
}
