import SwiftUI
import SwiftData
import PhotoCore

/// GP-0374: Beispielbestand der Bildschirmfotos „Dein Tag auf einem Teller“. Nur mit `-seedDemo YES -shotPlateDay …`, im
/// normalen Betrieb ohne Wirkung. Jeder Start ersetzt den vorigen Bestand ganz, damit die Reihenfolge der Bilder egal ist.
///
/// Werte: Haferbrei 530, Brot mit zwei Spiegeleiern 370, Tofu-Pfanne ca. 600, Kichererbsen-Curry 350, zusammen 1.850 kcal und 91 g Eiweiß; geplant
/// Lachs mit Reis ca. 940 (dann 2.790 kcal, 137 g Eiweiß); Gewicht 64,6 auf 67,8 kg, Ziel 74 kg bei 0,2 kg je Woche; daraus Bedarf
/// 2.610 und Zielbereich 2.740 bis 3.000 kcal. An einem Freitag stehen in den drei Kalenderwochen 18 ganze Tage: 13 im Bereich,
/// 2 darüber, 3 darunter.
/// GP-0386: Vormittag und Tofu-Pfanne ergeben glatt 1.500, danach fehlen 1.240; mit dem Curry (350) fehlen auf „Heute“ 890.
extension ScreenshotSupport {
    enum PlateDay: String {
        /// Vor dem Mittag (Haferbrei und Eier), nach dem Mittag, mit geplantem Abendessen, im Zielbereich, darüber.
        case beforeLunch, day, planned, inside, over
        /// Plan steht, noch nichts eingetragen.
        case first
        /// Nur die Tofu-Pfanne von heute, sonst noch nichts.
        case few
    }

    nonisolated static var plateDay: PlateDay? {
        PlateDay(rawValue: UserDefaults.standard.string(forKey: "shotPlateDay") ?? "")
    }

    /// `-shotMealsNow lunch`: Reiter „Mahlzeiten“ (neue Gestaltung) mit dieser Tageszeit offen, unabhängig von der Uhr.
    nonisolated static var mealsKind: TodayTimeGroups.Kind? {
        TodayTimeGroups.Kind(rawValue: UserDefaults.standard.string(forKey: "shotMealsNow") ?? "")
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

    /// GP-0385: Zu jedem Gericht gehört ein Beispielbild genau von oben, ganz mit Essen gefüllt (kein Tellerrand, kein Tisch);
    /// Name und Nährwerte nennen nur, was darauf zu sehen ist (eine Scheibe Brot mit zwei Eiern, Curry mit Reis).
    nonisolated static let plateDishes: [String: PlateDish] = [
        "oats": PlateDish(nameKey: "gp374.shot.oats", photo: "essen-oats", kcal: 530, protein: 19, carbs: 87, fat: 12),
        "eggs": PlateDish(nameKey: "gp374.shot.toast", photo: "essen-eggs", kcal: 370, protein: 20, carbs: 29, fat: 19),
        "tofu": PlateDish(nameKey: "gp374.shot.tofu", photo: "essen-tofu", kcal: 600, protein: 38, carbs: 30, fat: 35, estimated: true),
        "chickpeas": PlateDish(nameKey: "gp376.shot.chickpeas", photo: "essen-curry", kcal: 350, protein: 14, carbs: 51, fat: 10),
        "salmon": PlateDish(nameKey: "gp385.shot.salmon", photo: "essen-salmon", kcal: 940, protein: 46, carbs: 100, fat: 39, estimated: true),
        "avocado": PlateDish(nameKey: "gp385.shot.avocado", photo: "essen-avocado", kcal: 340, protein: 7, carbs: 28, fat: 22),
        "curry": PlateDish(nameKey: "gp374.shot.curry", photo: "essen-curry", kcal: 720, protein: 28, carbs: 108, fat: 20, estimated: true),
        "chicken": PlateDish(nameKey: "gp375.shot.chicken", photo: "essen-chicken", kcal: 600, protein: 52, carbs: 45, fat: 23)
    ]

    /// Summe je Tag, der älteste zuerst; die letzten vier sind Montag bis Donnerstag der laufenden Woche.
    nonisolated static let platePastSums: [Double] = [
        2_810, 2_640, 2_830, 2_685, 2_790, 2_935, 2_850, 2_610, 2_875, 2_815,
        2_780, 3_120, 2_965, 2_895, 2_835, 2_905, 2_590, 2_790, 3_060, 2_775, 2_855
    ]

    /// Die 21 Tage vor heute, bis zu vier Gerichte je Tag. Die Mengen sind auf die Tagessumme gestreckt (auf 5 kcal, der Rest
    /// beim letzten Gericht), damit die Punkte im Fortschritt nicht nur auf wenigen Höhen liegen.
    nonisolated static let platePast: [[(String, Double)]] = zip(platePastNames, platePastSums).map { names, sum in
        let whole: Double = names.reduce(0) { $0 + (plateDishes[$1]?.kcal ?? 0) }
        var rest: Double = sum
        return names.enumerated().map { index, name in
            let share: Double = (plateDishes[name]?.kcal ?? 0) / max(whole, 1) * sum
            let kcal: Double = index == names.count - 1 ? rest : (share / 5).rounded() * 5
            rest -= kcal
            return (name, kcal)
        }
    }

    private nonisolated static let platePastNames: [[String]] = [
        ["oats", "curry", "salmon", "avocado"],
        ["oats", "chicken", "curry", "tofu"],
        ["oats", "tofu", "salmon", "chicken"],
        ["eggs", "chicken", "salmon", "curry"],
        ["oats", "curry", "salmon", "eggs"],
        ["oats", "tofu", "salmon", "curry"],
        ["avocado", "chicken", "salmon", "curry"],
        ["oats", "chicken", "curry", "tofu"],
        ["oats", "chicken", "salmon", "curry"],
        ["eggs", "tofu", "salmon", "curry"],
        ["oats", "chicken", "curry", "tofu"],
        ["oats", "tofu", "salmon", "curry"],
        ["oats", "curry", "salmon", "chicken"],
        ["oats", "curry", "salmon", "eggs"],
        ["avocado", "tofu", "salmon", "curry"],
        ["oats", "chicken", "salmon", "tofu"],
        ["oats", "tofu", "curry", "chicken"],
        ["eggs", "tofu", "salmon", "curry"],
        ["oats", "curry", "salmon", "tofu"],
        ["eggs", "chicken", "salmon", "curry"],
        ["oats", "chicken", "salmon", "curry"]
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
        let calendar = Calendar.app
        let isFirst: Bool = kind == .first || kind == .few
        let span: Int = isFirst ? 0 : plateWeeks * 7
        let start: Date = calendar.date(byAdding: .day, value: -span, to: now) ?? now
        planStore.plan = platePlan(startKg: isFirst ? plateNowKg : plateStartKg, start: start, calendar: calendar)
        if !isFirst {
            for (index, kg) in plateWeights.enumerated() {
                let day: Date = calendar.date(byAdding: .day, value: index * 7 - span, to: now) ?? now
                // Vor 7 Uhr läge die heutige Wiegung sonst in der Zukunft: Die Kurve ließe sie weg, der Satz darüber zählte sie mit.
                context.insert(WeightEntry(date: min(calendar.date(bySettingHour: 7, minute: 0, second: 0, of: day) ?? day, now), kg: kg))
            }
            seedPlatePast(context: context, now: now, calendar: calendar)
            seedPlateToday(kind, context: context, now: now, calendar: calendar)
        }
        if kind == .few, let tofu = plateDishes["tofu"] {
            context.insert(plateMeal(tofu, at: (13, 15), day: now, photo: platePhoto(tofu.photo), calendar: calendar))
        }
        HeldMeals.clear(defaults)
        if defaults.bool(forKey: "shotHeld") { seedHeld(context: context, now: now, calendar: calendar) }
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
        // So schnell steigt das Beispielgewicht wirklich; mit den 0,3 aus dem Fragebogen läge der Zielmonat zu früh.
        plan.weeklyGainKg = 0.2
        // Richtwerte des Entwurfs (119 g, 393 g, 88 g ergeben 2.840 kcal).
        plan.kcalTarget = 2_840
        plan.proteinTarget = 119
        plan.carbsTarget = 393
        plan.fatTarget = 88
        return plan
    }

    /// `-shotHeld YES`: gestern steht als Summe da, und von der Uhr wartet noch ein Lachs vom Abend (Karte auf „Heute“).
    private static func seedHeld(context: ModelContext, now: Date, calendar: Calendar) {
        guard let yesterday = calendar.date(byAdding: .day, value: -1, to: now), let salmon = plateDishes["salmon"] else { return }
        for meal in DayConflict.meals(on: yesterday, in: context, calendar: calendar) { context.delete(meal) }
        context.insert(DaySummaryEntry(day: yesterday, kcal: 2_850).makeMeal(calendar: calendar))
        let late: Meal = plateMeal(salmon, at: (21, 0), day: yesterday, photo: nil, calendar: calendar)
        if let id = HeldMeals.holdIfNeeded(late, in: context, calendar: calendar) { HeldMeals.remember([id]) }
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
                  let oats = plateDishes["oats"], let chicken = plateDishes["chicken"], let salmon = plateDishes["salmon"] else { continue }
            let parts: [PlateDish] = [oats.scaled(to: 700), chicken.scaled(to: 800), salmon.scaled(to: total - 1_500)]
            for (slot, dish) in parts.enumerated() {
                context.insert(plateMeal(dish, at: hours[slot], day: day, photo: nil, calendar: calendar))
            }
        }
    }

    private static func seedPlateToday(_ kind: PlateDay, context: ModelContext, now: Date, calendar: Calendar) {
        var today: [(String, (Int, Int))] = [("oats", (8, 10)), ("eggs", (10, 45))]
        if kind != .beforeLunch { today += [("tofu", (13, 15)), ("chickpeas", (14, 5))] }
        if kind == .inside || kind == .over { today.append(("salmon", (19, 20))) }
        for (name, time) in today {
            guard let dish = plateDishes[name] else { continue }
            context.insert(plateMeal(dish, at: time, day: now, photo: platePhoto(dish.photo), calendar: calendar))
        }
        // Darüber: noch ein Hähnchen am Abend, zusammen ca. 3.400 kcal (400 über dem Zielbereich).
        if kind == .over, let chicken = plateDishes["chicken"] {
            context.insert(plateMeal(chicken, at: (21, 0), day: now, photo: platePhoto(chicken.photo), calendar: calendar))
        }
        if kind == .planned, let salmon = plateDishes["salmon"] {
            let meal: Meal = plateMeal(salmon, at: (19, 20), day: now, photo: platePhoto(salmon.photo), calendar: calendar)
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
        let keys: [String] = ["gp374.demo.tofu", "gp374.demo.sauce", "gp374.demo.broccoli", "gp374.demo.cauliflower",
                              "gp376.demo.mushrooms", "gp376.demo.pepper", "gp374.demo.zucchini", "gp376.demo.onions"]
        guard meal.items.count == keys.count else { return data }
        meal.mealName = T("gp374.shot.tofu")
        for (index, key) in keys.enumerated() { meal.items[index].name = T(key) }
        meal.gainTip = T("gp374.demo.tip")
        meal.confidenceReason = T("gp374.demo.reason")
        return (try? JSONEncoder().encode(meal)) ?? data
    }
}
