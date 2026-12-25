import SwiftUI
import SwiftData
import PhotoCore

// Bildschirmfotos zu den fünf Aufgaben (Urteil Aufgaben-1, 2.12.2026, Abschnitt 5): je Aufgabe eine Folge mit
// demselben Datenbestand, vom Einstieg bis zum Rücksprung. Die Szenen heißen 18a–22d (`screenshots.txt`), gewählt mit
// `-taskShot <Szene>`. Jede Szene bringt die Daten erst in den Zustand „vor dem Tipp“ bzw. „nach dem Tipp“, damit
// die Folge auch bei wiederholten Aufnahmen auf demselben Simulator gleich bleibt. Im normalen Betrieb ohne Wirkung.

// MARK: - Startargumente

extension ScreenshotSupport {
    /// `-taskShot a-plus|a-portion|a-booked|a-detail|b-draft|b-book|b-bar|b-edit|b-saved|b-detail|c-edit|c-saved|
    /// c-basis|d-editor|d-planned|d-day|d-skip|d-eat|e-empty|e-today|e-diary`.
    nonisolated static var taskShot: String? { UserDefaults.standard.string(forKey: "taskShot") }
    /// `-shotFat none|little|lot`: Fettfrage im Foto-Ergebnis schon beantwortet.
    nonisolated static var fatShot: HiddenFat? { HiddenFat(rawValue: UserDefaults.standard.string(forKey: "shotFat") ?? "") }
    /// `-shotBook YES`: im Foto-Ergebnis „Ins Tagebuch eintragen“ wie getippt (echte Buchung).
    nonisolated static var booksResult: Bool { UserDefaults.standard.bool(forKey: "shotBook") }
    /// `-holdBars YES`: „Eingetragen in …“, die Leiste mit „Rückgängig“ und die Hervorhebung bleiben stehen.
    nonisolated static var holdsBars: Bool { UserDefaults.standard.bool(forKey: "holdBars") }
    /// `-shotSlot lunch`: Foto-Ablauf mit diesem Platz von heute (wie aus „+“ an Mittag).
    nonisolated static var slotShot: String? { UserDefaults.standard.string(forKey: "shotSlot") }
    /// `-shotDetail share`: Einzelansicht gleich beim Anteil „Davon gegessen“.
    nonisolated static var detailAnchor: String? { UserDefaults.standard.string(forKey: "shotDetail") }
    /// `-shotShare 0.75`: Anteil in der Einzelansicht wie nach einem Tipp berichtigt.
    nonisolated static var shareShot: Double? {
        let value: Double = UserDefaults.standard.double(forKey: "shotShare")
        return value > 0 ? value : nil
    }
    /// `-shotFat unknown`: im Foto-Ergebnis „Weiß ich nicht“ gewählt (Annahme in Worten, Bild 24g).
    nonisolated static var fatUnknownShot: Bool { UserDefaults.standard.string(forKey: "shotFat") == "unknown" }
    /// Aufgabe e: zweites, leeres iPhone.
    nonisolated static var emptiesDevice: Bool { taskShot == "e-empty" }
    /// `-myWeekDaysBack 5`: „Meine Woche“ mit einem früheren Tag gewählt (Bild 23a, Woche mit Schätzungen).
    nonisolated static var myWeekDaysBack: Int { max(UserDefaults.standard.integer(forKey: "myWeekDaysBack"), 0) }
}

// MARK: - Tage (reine Regeln, getestet)

/// Tage für die Folgen und für den Wiege-Editor: nächster und letzter Samstag, „vorgestern“ in Worten.
enum TaskDays {
    /// Samstag im gregorianischen Kalender (`Calendar.component(.weekday)`).
    static let saturday = 7

    /// Erster Samstag nach heute (1 bis 7 Tage voraus).
    static func nextSaturday(after now: Date, calendar: Calendar = .current) -> Date {
        let today: Date = calendar.startOfDay(for: now)
        for offset in 1...7 {
            guard let day = calendar.date(byAdding: .day, value: offset, to: today) else { continue }
            if calendar.component(.weekday, from: day) == saturday { return day }
        }
        return today
    }

    /// Letzter Samstag vor heute (1 bis 7 Tage zurück).
    static func lastSaturday(before now: Date, calendar: Calendar = .current) -> Date {
        let today: Date = calendar.startOfDay(for: now)
        for offset in 1...7 {
            guard let day = calendar.date(byAdding: .day, value: -offset, to: today) else { continue }
            if calendar.component(.weekday, from: day) == saturday { return day }
        }
        return today
    }

    /// Tag der Restaurant-Folge (Aufgabe d): EIN Tag für alle Bilder, vom Einplanen bis „Gegessen eintragen“
    /// (Prüfer 2.12.2026: vorher 5.12. und 28.11.). Das ist heute: Der Planungs-Editor erlaubt keinen früheren Tag, und
    /// an einem künftigen Tag lässt sich noch nichts als gegessen eintragen. Mittags einplanen, abends abhaken.
    static func restaurantDay(now: Date, calendar: Calendar = .current) -> Date {
        calendar.startOfDay(for: now)
    }

    /// Tag der Planungs-Folge (G-44, Bilder 24c–24f): morgen, damit „+“ den Planungs-Editor öffnet.
    static func planDay(now: Date, calendar: Calendar = .current) -> Date {
        let today: Date = calendar.startOfDay(for: now)
        return calendar.date(byAdding: .day, value: 1, to: today) ?? today
    }

    /// Wiegung außerhalb des Prüfzeitraums (Bild 24i): einige Tage vor dem Fenster des Abgleichs.
    static func outsideWeighDay(now: Date, calendar: Calendar = .current) -> Date {
        let today: Date = calendar.startOfDay(for: now)
        let back: Int = WeeklyCheck.window + 5
        let day: Date = calendar.date(byAdding: .day, value: -back, to: today) ?? today
        return calendar.date(bySettingHour: 7, minute: 30, second: 0, of: day) ?? day
    }

    /// Ganze Tage zwischen `date` und heute (0 = heute, 2 = vorgestern; künftige Tage negativ).
    static func daysAgo(_ date: Date, now: Date, calendar: Calendar = .current) -> Int {
        let from: Date = calendar.startOfDay(for: date)
        let to: Date = calendar.startOfDay(for: now)
        return calendar.dateComponents([.day], from: from, to: to).day ?? 0
    }

    /// „heute“, „gestern“, „vorgestern“, sonst „vor 5 Tagen“ (Wochentag und Datum stehen daneben).
    static func relativeWords(_ date: Date, now: Date = .now, calendar: Calendar = .current) -> String {
        let days: Int = daysAgo(date, now: now, calendar: calendar)
        switch days {
        case 0: return T("astra1.day.today")
        case 1: return T("astra1.day.yesterday")
        case 2: return T("astra1.day.dayBefore")
        default: return days > 2 ? T("astra1.day.ago", days) : ""
        }
    }

    /// „Montag, 30. November · vorgestern“: Wochentag direkt am Datum.
    static func chosenText(_ date: Date, now: Date = .now, calendar: Calendar = .current) -> String {
        let day: String = date.formatted(.dateTime.weekday(.wide).day().month(.wide))
        let words: String = relativeWords(date, now: now, calendar: calendar)
        return words.isEmpty ? day : T("astra1.day.chosen", day, words)
    }
}

/// Welche Reste einer früheren Aufnahme stehen bleiben dürfen (reine Regeln, getestet).
enum TaskLeftovers {
    /// Das Band „Eingelesen: …“ gehört nur zu Aufgabe e (`e-…`) und zu den Bildern der Sicherung (`-shotRestore`).
    static func keepsRestoreNotice(taskShot: String?, restoreShot: String?) -> Bool {
        if restoreShot != nil { return true }
        guard let taskShot else { return false }
        return taskShot.hasPrefix("e-")
    }

    /// Das eingeplante „Restaurant“ von heute gehört nur zu Aufgabe d (`d-…`).
    static func keepsRestaurant(taskShot: String?) -> Bool {
        guard let taskShot else { return false }
        return taskShot.hasPrefix("d-")
    }

    /// Das „Restaurant“ von morgen gehört nur zur Planungs-Folge G-44 (`g-…`).
    static func keepsPlannedTomorrow(taskShot: String?) -> Bool {
        guard let taskShot else { return false }
        return taskShot.hasPrefix("g-")
    }

    /// Der gegessene Restaurant-Eintrag gehört nur zu Bild 24j (`d-booked`).
    static func keepsRestaurantMeal(taskShot: String?) -> Bool { taskShot == "d-booked" }
}

// MARK: - Daten je Folge

@MainActor
enum TaskShots {
    // Aufgabe a: Strichcode am Mittag.

    /// Beispiel-Packung ohne echte Marke; der Code ist eine gültige Beispielnummer.
    nonisolated static let scanCode = "4006381333931"
    nonisolated static let scanGrams: Double = 400

    nonisolated static var scanProduct: FoodProduct {
        FoodProduct(id: scanCode, name: T("astra1.shot.a.product"), brand: T("astra1.shot.a.brand"),
                    kcal100: 110, protein100: 8, carbs100: 9, fat100: 4, servingGrams: scanGrams)
    }

    nonisolated static var scanEntryName: String { scanProduct.diaryMeal(amount: scanGrams).name }

    // Aufgabe b: der halbe Teller vom Foto (Name aus `DemoMeal.json`).
    nonisolated static let photoName = "Gegrillte Hähnchenschenkel"

    // Aufgabe c: Wiegung von vorgestern.
    nonisolated static let weighKg: Double = 67.9

    nonisolated static var weighDate: Date {
        let calendar = Calendar.current
        let today: Date = calendar.startOfDay(for: .now)
        let day: Date = calendar.date(byAdding: .day, value: -2, to: today) ?? today
        return calendar.date(bySettingHour: 7, minute: 30, second: 0, of: day) ?? day
    }

    nonisolated static var today: Date { Calendar.current.startOfDay(for: .now) }

    nonisolated static var lunchTime: Date {
        Calendar.current.date(bySettingHour: 12, minute: 30, second: 0, of: today) ?? today
    }

    private static func all(_ context: ModelContext) -> [Meal] {
        (try? context.fetch(FetchDescriptor<Meal>())) ?? []
    }

    nonisolated static func entryA(in meals: [Meal]) -> Meal? {
        let name: String = scanEntryName
        return meals.first { Calendar.current.isDateInToday($0.date) && $0.name == name }
    }

    nonisolated static func entryB(in meals: [Meal]) -> Meal? {
        meals.first { Calendar.current.isDateInToday($0.date) && $0.name == photoName && $0.origin == .photo }
    }

    // Aufgabe d: „Restaurant“ am Samstagabend, einmal geplant, nur ein Name.
    nonisolated static var restaurantName: String { T("book4.shot.restaurant") }

    /// Was im Restaurant gegessen wurde (Bild 24j): eigener Eintrag mit eigener Zahl.
    nonisolated static var restaurantMealName: String { T("astra2.shot.d.meal") }

    static func restaurantMeals(in context: ModelContext) -> [Meal] {
        let name: String = restaurantMealName
        return all(context).filter { $0.name == name }
    }

    static var dinnerSlot: MealSlotDef {
        MealSlots.slot(id: "dinner", in: MealSlots.load()) ?? MealSlots.standard[3]
    }

    static func restaurant(on day: Date, in context: ModelContext) -> PlannedMeal? {
        let items: [PlannedMeal] = (try? context.fetch(FetchDescriptor<PlannedMeal>())) ?? []
        let name: String = restaurantName
        return items.first { !$0.repeatsWeekly && $0.name == name && Calendar.current.isDate($0.date, inSameDayAs: day) }
    }

    @discardableResult
    static func ensureRestaurant(on day: Date, in context: ModelContext) -> PlannedMeal {
        if let existing = restaurant(on: day, in: context) { return existing }
        let item: PlannedMeal = DiaryPlanning.makeItem(name: restaurantName, values: nil, day: day, slot: dinnerSlot,
                                                       weekly: false)
        context.insert(item)
        try? context.save()
        return item
    }

    /// Reste früherer Aufnahmen auf demselben Simulator entfernen (nur Bildschirmfotos): das Band „Eingelesen: …“ aus
    /// Aufgabe e (stand in 19c, Prüfer 2.12.2026) und das heute eingeplante „Restaurant“ aus Aufgabe d.
    static func clearLeftovers(context: ModelContext) {
        let shot: String? = ScreenshotSupport.taskShot
        let defaults = UserDefaults.standard
        let isShotRun: Bool = shot != nil || defaults.bool(forKey: "seedDemo")
        guard isShotRun else { return }
        if !TaskLeftovers.keepsRestoreNotice(taskShot: shot, restoreShot: ScreenshotSupport.restoreShot) {
            RestoreNotice.clear()
        }
        if !TaskLeftovers.keepsRestaurant(taskShot: shot) {
            let day: Date = TaskDays.restaurantDay(now: .now)
            if let item = restaurant(on: day, in: context) {
                context.delete(item)
                try? context.save()
            }
        }
        if !TaskLeftovers.keepsPlannedTomorrow(taskShot: shot) {
            let day: Date = TaskDays.planDay(now: .now)
            if let item = restaurant(on: day, in: context) {
                context.delete(item)
                try? context.save()
            }
        }
        if !TaskLeftovers.keepsRestaurantMeal(taskShot: shot) {
            for meal in restaurantMeals(in: context) { context.delete(meal) }
            try? context.save()
        }
        if shot != "c-outside" {
            // Die Wiegung außerhalb des Zeitraums gehört nur zu Bild 24i.
            let outside: Date = TaskDays.outsideWeighDay(now: .now)
            let weights: [WeightEntry] = (try? context.fetch(FetchDescriptor<WeightEntry>())) ?? []
            for entry in weights where abs(entry.date.timeIntervalSince(outside)) < 1 { context.delete(entry) }
            try? context.save()
        }
    }

    /// Daten der Szene vorbereiten (nach dem Füllen mit Beispieldaten, vor der Anzeige).
    static func prepare(context: ModelContext, planStore: PlanStore) {
        guard let shot = ScreenshotSupport.taskShot else { return }
        let calendar = Calendar.current
        switch shot {
        case "a-plus", "a-portion":
            // Vor dem Scan: noch kein Eintrag aus dieser Packung.
            for meal in all(context) where entryA(in: [meal]) != nil { context.delete(meal) }
            try? context.save()
        case "a-booked":
            let meal: Meal = ensureEntryA(context: context, registerUndo: true)
            DiaryFocus.shared.show(day: meal.date, highlight: [meal.id])
        case "a-detail":
            ensureEntryA(context: context, registerUndo: false)
        case "b-draft", "b-book":
            // Vor dem Buchen: kein Eintrag dieses Fotos von heute, damit „Eintragen“ genau einen anlegt.
            for meal in all(context) where entryB(in: [meal]) != nil { context.delete(meal) }
            try? context.save()
        case "b-bar":
            if let meal = entryB(in: all(context)) {
                let slot: String = MealSlots.title(forID: meal.slotID, in: MealSlots.load())
                MealUndo.shared.registerBooking([meal], slotName: slot)
            }
        case "b-saved":
            // Wie „Speichern“ in der Einzelansicht: zum Tag, Eintrag hervorgehoben.
            if let meal = entryB(in: all(context)) { DiaryFocus.shared.show(day: meal.date, highlight: [meal.id]) }
        case "d-editor":
            // Vor dem Einplanen: an diesem Tag noch kein „Restaurant“.
            let day: Date = TaskDays.restaurantDay(now: .now, calendar: calendar)
            if let item = restaurant(on: day, in: context) {
                context.delete(item)
                try? context.save()
            }
        case "d-planned", "d-day", "d-eat":
            // Nach „Einplanen“: dieselbe Abendzeile am selben Tag, offen (weder gegessen noch entfallen).
            let day: Date = TaskDays.restaurantDay(now: .now, calendar: calendar)
            let item: PlannedMeal = ensureRestaurant(on: day, in: context)
            DiaryPlanning.reopen(item, day: day, context: context)
        case "d-skip":
            // „Entfällt“ wie getippt, mit „Rückgängig“ (aus demselben offenen Ausgangszustand).
            let day: Date = TaskDays.restaurantDay(now: .now, calendar: calendar)
            let item: PlannedMeal = ensureRestaurant(on: day, in: context)
            DiaryPlanning.reopen(item, day: day, context: context)
            let reopen: MealUndo.PlanReopen = DiaryPlanning.skip(item, day: day, context: context)
            MealUndo.shared.registerSkipped(item.name, reopen: reopen)
        case "d-booked":
            // Bild 24j: „Gegessen eintragen“ an derselben Abendzeile bis zu EINEM gebuchten Eintrag, Planzeile erledigt.
            let day: Date = TaskDays.restaurantDay(now: .now, calendar: calendar)
            let item: PlannedMeal = ensureRestaurant(on: day, in: context)
            for meal in restaurantMeals(in: context) { context.delete(meal) }
            DiaryPlanning.reopen(item, day: day, context: context)
            let when: Date = MealSlots.time(on: day, slot: dinnerSlot, in: MealSlots.load())
            let meal = Meal(date: when, name: restaurantMealName, kcal: 950, protein: 38, origin: .own)
            let booked: [Meal] = Booking.commit([meal], day: day, slotID: dinnerSlot.id, date: when, planItemID: item.id,
                                                planDay: day, context: context)
            DiaryFocus.shared.show(day: day, highlight: booked.map(\.id))
        case "d-undone":
            // Bild 24k: „Entfällt“ getippt und „Rückgängig“ ausgeführt: dieselbe Abendzeile ist wieder offen.
            let day: Date = TaskDays.restaurantDay(now: .now, calendar: calendar)
            let item: PlannedMeal = ensureRestaurant(on: day, in: context)
            DiaryPlanning.reopen(item, day: day, context: context)
            let reopen: MealUndo.PlanReopen = DiaryPlanning.skip(item, day: day, context: context)
            MealUndo.shared.registerSkipped(item.name, reopen: reopen)
            MealUndo.shared.undo(in: context)
        case "g-diary-editor":
            // G-44 vor dem Einplanen: morgen noch kein „Restaurant“.
            let day: Date = TaskDays.planDay(now: .now, calendar: calendar)
            if let item = restaurant(on: day, in: context) {
                context.delete(item)
                try? context.save()
            }
        case "g-diary-saved", "g-fest-editor", "g-fest-saved":
            // G-44 nach „Einplanen“: dieselbe Planposition morgen Abend.
            ensureRestaurant(on: TaskDays.planDay(now: .now, calendar: calendar), in: context)
        case "e-today", "e-diary":
            restoreSample(context: context, planStore: planStore)
        default:
            break
        }
    }

    @discardableResult
    private static func ensureEntryA(context: ModelContext, registerUndo: Bool) -> Meal {
        if let existing = entryA(in: all(context)) {
            if registerUndo {
                let slot: String = MealSlots.title(forID: existing.slotID, in: MealSlots.load())
                MealUndo.shared.registerBooking([existing], slotName: slot)
            }
            return existing
        }
        let meal: Meal = scanProduct.diaryMeal(amount: scanGrams, date: lunchTime)
        let booked: [Meal] = Booking.commit([meal], day: today, slotID: "lunch", date: lunchTime, context: context,
                                            registerUndo: registerUndo)
        return booked.first ?? meal
    }

    // MARK: Aufgabe e

    /// Zweites, leeres iPhone: nichts im Tagebuch, kein Plan, keine Meldung.
    static func emptyDevice(context: ModelContext, planStore: PlanStore) {
        GainPlateStore.deleteAll(in: context)
        planStore.plan = nil
        RestoreNotice.clear()
    }

    /// Wie „Wiederherstellen“ im Import: dieselbe Sicherung wie in der Vorschau, danach Meldung auf Heute.
    static func restoreSample(context: ModelContext, planStore: PlanStore) {
        let payload: BackupPayload = samplePayload()
        let preview: BackupPreview = BackupPreview.make(payload, current: GateState())
        do {
            try BackupArchive.restore(payload, into: context)
        } catch {
            return
        }
        RestoreNotice.save(lastDay: preview.lastDay)
        planStore.reloadFromStorage()
        UserDefaults.standard.set(true, forKey: FirstStart.chosenKey)
        UserDefaults.standard.set(FirstStart.coreStageDone, forKey: FirstStart.coreStageKey)
    }

    /// Tag mit einem bekannten früheren Eintrag (Aufgabe e, letzter Schritt).
    nonisolated static var historicalDay: Date {
        Calendar.current.date(byAdding: .day, value: -5, to: today) ?? today
    }

    /// Eine Sicherung mit drei Wochen Tagebuch (drei Mahlzeiten am Tag, heute das Frühstück), Wiegungen, eigenen
    /// Gerichten und dem Plan. Gleiche Daten in Vorschau (14j, 22b) und nach dem Einlesen (22c, 22d).
    nonisolated static func samplePayload(now: Date = .now) -> BackupPayload {
        let calendar = Calendar.current
        var p = BackupPayload()
        p.created = now.addingTimeInterval(-600)
        let start: Date = calendar.startOfDay(for: now)
        let meals: [(Int, Int, String, Double, Double, String)] = [
            (7, 45, T("astra1.shot.e.breakfast"), 610, 24, "breakfast"),
            (12, 30, T("astra1.shot.e.lunch"), 720, 48, "lunch"),
            (16, 0, T("astra1.shot.e.snack"), 260, 24, "afternoon")
        ]
        for offset in 0...21 {
            guard let day = calendar.date(byAdding: .day, value: -offset, to: start) else { continue }
            for sample in meals {
                // Heute nur das Frühstück, und nie später als jetzt.
                if offset == 0 && sample.5 != "breakfast" { continue }
                var date: Date = calendar.date(bySettingHour: sample.0, minute: sample.1, second: 0, of: day) ?? day
                if offset == 0 { date = max(start.addingTimeInterval(60), min(date, now.addingTimeInterval(-900))) }
                let factor: Double = 0.9 + Double((offset * 7 + sample.0) % 5) * 0.05
                var record = MealRecord()
                record.date = date
                record.name = sample.2
                record.kcal = (sample.3 * factor / 10).rounded() * 10
                record.protein = (sample.4 * factor).rounded()
                record.carbs = (sample.3 * factor * 0.12).rounded()
                record.fat = (sample.3 * factor * 0.03).rounded()
                record.confidence = "manual"
                record.source = Meal.Origin.own.rawValue
                record.slotID = sample.5
                p.meals.append(record)
            }
            if offset % 3 == 1 {
                var weight = WeightRecord()
                weight.date = calendar.date(bySettingHour: 7, minute: 15, second: 0, of: day) ?? day
                weight.kg = 66 + Double(21 - offset) * 0.06
                p.weights.append(weight)
            }
        }
        let dishes: [String] = [T("astra1.shot.e.dish1"), T("astra1.shot.e.dish2"), T("astra1.shot.e.dish3"),
                                T("astra1.shot.e.dish4")]
        for (index, name) in dishes.enumerated() {
            var dish = OwnDishRecord()
            dish.name = name
            dish.portions = 2
            dish.created = calendar.date(byAdding: .day, value: -20 + index, to: start)
            p.ownDishes.append(dish)
        }
        p.settings = sampleSettings(now: now)
        return p
    }

    /// Plan und Fragebogen-Stand wie bei einem eingerichteten iPhone (Ablage `gain.plan`, `core.stage`).
    nonisolated private static func sampleSettings(now: Date) -> Data {
        let year: Int = Calendar.current.component(.year, from: now) - 27
        let start: Date = Calendar.current.date(byAdding: .day, value: -30, to: now) ?? now
        let plan: GainPlan = GainPlan.make(
            from: OnboardingAnswers(values: [
                "goal": "both", "sex": "male", "birthYear": String(year), "height": "182",
                "weight": "66", "target": "74", "activity": "medium", "trainingDays": "4", "edHistory": "no"
            ]),
            now: start
        )
        var values: [String: Any] = [FirstStart.coreStageKey: FirstStart.coreStageDone]
        if let data = try? JSONEncoder().encode(plan) { values["gain.plan"] = data }
        return (try? PropertyListSerialization.data(fromPropertyList: values, format: .binary, options: 0)) ?? Data()
    }
}
