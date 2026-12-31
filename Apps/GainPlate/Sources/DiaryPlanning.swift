import Foundation
import SwiftData
import PhotoCore

// Tagebuch, Welle 3 (Abgleich Nr. 109, 110, 112, 113): Kopieren und Einfügen, Vorplanen, Tagesnotiz, „Heute wieder“.
// Reine Regeln ohne Ansicht, damit Tests sie festhalten. Alles liegt nur auf dem iPhone.
//
// Grundsatz Vorplanen: Ein geplanter Eintrag ist KEINE Mahlzeit. Er liegt in einem eigenen Speicher (`PlannedMeal`),
// den keine Summe, kein Verbrauch, keine Serie, kein Wochen-Abgleich, kein Widget und kein Apple-Health-Abgleich liest.
// Erst wenn der Nutzer an seinem Tag (oder danach) „Gegessen“ bestätigt, wird daraus eine echte Mahlzeit.

/// Alle Werte eines Eintrags ohne SwiftData-Objekt: für die Zwischenablage, geplante Einträge und „Heute wieder“.
/// Herkunft, Spanne und Bestätigung wandern mit: eine kopierte Schätzung bleibt eine Schätzung (Messlatte Nr. 38).
struct MealValues: Equatable {
    var name: String
    var kcal: Double
    var protein: Double
    var carbs: Double
    var fat: Double
    var confidence: String
    var photo: Data?
    var itemsData: Data?
    var source: String
    var kcalLow: Double
    var kcalHigh: Double
    var proteinLow: Double
    var proteinHigh: Double
    var confirmed: Bool
    var microsData: Data?
    /// Menge, Einheit und Anteil von serviert (V1, G-25); wandern mit, damit eine Kopie ihre Geschichte behält.
    var amount: Double = 0
    var unit: String = ""
    var servedShare: Double = 0

    init(_ meal: Meal) {
        name = meal.name
        kcal = meal.kcal
        protein = meal.protein
        carbs = meal.carbs
        fat = meal.fat
        confidence = meal.confidence
        photo = meal.photo
        itemsData = meal.itemsData
        source = meal.source
        kcalLow = meal.kcalLow
        kcalHigh = meal.kcalHigh
        proteinLow = meal.proteinLow
        proteinHigh = meal.proteinHigh
        confirmed = meal.confirmed
        microsData = meal.microsData
        amount = meal.amount
        unit = meal.unit
        servedShare = meal.servedShare
    }

    init(_ planned: PlannedMeal) {
        name = planned.name
        kcal = planned.kcal
        protein = planned.protein
        carbs = planned.carbs
        fat = planned.fat
        confidence = planned.confidence
        photo = planned.photo
        itemsData = planned.itemsData
        source = planned.source
        kcalLow = planned.kcalLow
        kcalHigh = planned.kcalHigh
        proteinLow = planned.proteinLow
        proteinHigh = planned.proteinHigh
        confirmed = planned.confirmed
        microsData = planned.microsData
        amount = planned.amount
        unit = planned.unit
    }

    /// Eine neue Mahlzeit mit diesen Werten (nicht gespeichert).
    func makeMeal(at date: Date) -> Meal {
        let meal = Meal(date: date, name: name, kcal: kcal, protein: protein, carbs: carbs, fat: fat,
                        confidence: confidence, photo: photo, origin: Meal.Origin(rawValue: source),
                        kcalLow: kcalLow, kcalHigh: kcalHigh, proteinLow: proteinLow, proteinHigh: proteinHigh)
        meal.source = source
        meal.itemsData = itemsData
        meal.confirmed = confirmed
        meal.microsData = microsData
        meal.amount = amount
        meal.unit = unit
        meal.servedShare = servedShare
        return meal
    }

    /// Dieselben Werte mal `factor` (Menge ändern bei „Heute wieder“): alle Zahlen, beide Spannen, Posten und
    /// weitere Nährwerte. Herkunft und Bestätigung bleiben.
    func scaled(by factor: Double) -> MealValues {
        guard factor > 0, factor.isFinite, factor != 1 else { return self }
        var out = self
        out.kcal *= factor
        out.protein *= factor
        out.carbs *= factor
        out.fat *= factor
        out.kcalLow *= factor
        out.kcalHigh *= factor
        out.proteinLow *= factor
        out.proteinHigh *= factor
        out.amount *= factor
        if let itemsData, let items = try? JSONDecoder().decode([MealItem].self, from: itemsData) {
            out.itemsData = try? JSONEncoder().encode(EatenShare.scale(items, by: factor))
        }
        if microsData != nil {
            out.microsData = NutrientStorage.encode(NutrientStorage.scale(NutrientStorage.decode(microsData), factor))
        }
        return out
    }
}

/// Ein vorab eingetragener Eintrag für einen späteren Tag. Zählt nirgends mit, bis der Nutzer ihn bestätigt.
@Model
final class PlannedMeal {
    var id: UUID = UUID()
    /// Geplanter Zeitpunkt (Tag und Uhrzeit).
    var date: Date = Date()
    var created: Date = Date()
    var name: String = ""
    var kcal: Double = 0
    var protein: Double = 0
    var carbs: Double = 0
    var fat: Double = 0
    var confidence: String = "manual"
    @Attribute(.externalStorage) var photo: Data?
    var itemsData: Data?
    var source: String = ""
    var kcalLow: Double = 0
    var kcalHigh: Double = 0
    var proteinLow: Double = 0
    var proteinHigh: Double = 0
    var confirmed: Bool = false
    var microsData: Data? = nil
    /// Mahlzeitenplatz (`MealSlots`); leer = aus der Uhrzeit.
    var slotID: String = ""
    /// Planposition nur mit Namen („Restaurant“), ohne Werte (V2): zählt nie, zeigt keine Zahl.
    var hasValues: Bool = true
    /// Einmal (false) oder jede Woche am selben Wochentag (true).
    var repeatsWeekly: Bool = false
    /// „Ganze Reihe beenden“: ab diesem Tag (einschließlich) keine Vorkommen mehr. nil = offen.
    var seriesEnd: Date? = nil
    /// Stand je Vorkommen als JSON (`[Tag: PlanOccurrenceMark]`): erledigt (mit Eintrag), entfällt, nur dieses Mal gelöscht.
    var occurrenceData: Data? = nil
    /// Menge und Einheit des Inhalts (wie `Meal.amount`), 0 = nicht bekannt.
    var amount: Double = 0
    var unit: String = ""

    init(values: MealValues, date: Date) {
        self.date = date
        self.name = values.name
        self.kcal = values.kcal
        self.protein = values.protein
        self.carbs = values.carbs
        self.fat = values.fat
        self.confidence = values.confidence
        self.photo = values.photo
        self.itemsData = values.itemsData
        self.source = values.source
        self.kcalLow = values.kcalLow
        self.kcalHigh = values.kcalHigh
        self.proteinLow = values.proteinLow
        self.proteinHigh = values.proteinHigh
        self.confirmed = values.confirmed
        self.microsData = values.microsData
        self.amount = values.amount
        self.unit = values.unit
    }

    var values: MealValues { MealValues(self) }

    /// Nur zum Anzeigen (Spanne, Herkunft): eine nicht gespeicherte Mahlzeit mit denselben Werten.
    func preview() -> Meal { values.makeMeal(at: date) }
}

/// Regeln fürs Vorplanen (Abgleich Nr. 112).
enum DiaryPlanning {
    /// So weit voraus lässt sich planen (Tage ab heute).
    static let horizonDays = 90

    /// Liegt der Tag nach heute? Nur solche Einträge werden geplant; alles bis heute ist eine echte Mahlzeit.
    static func isFutureDay(_ date: Date, now: Date = .now, calendar: Calendar = .app) -> Bool {
        calendar.startOfDay(for: date) > calendar.startOfDay(for: now)
    }

    /// Letzter Tag, den Kalender und Wochenleiste anbieten.
    static func lastDay(now: Date = .now, calendar: Calendar = .app) -> Date {
        let today = calendar.startOfDay(for: now)
        return calendar.date(byAdding: .day, value: horizonDays, to: today) ?? today
    }

    /// Für Datumsauswahl mit Zeit: bis zum Ende des letzten planbaren Tags.
    static func lastMoment(now: Date = .now, calendar: Calendar = .app) -> Date {
        lastDay(now: now, calendar: calendar).addingTimeInterval(86_399)
    }

    /// Stand eines geplanten Eintrags: noch nicht dran, heute dran oder ein früherer Tag ohne Bestätigung.
    enum State: Equatable { case upcoming, due, overdue }

    static func state(of planned: Date, now: Date = .now, calendar: Calendar = .app) -> State {
        let day = calendar.startOfDay(for: planned)
        let today = calendar.startOfDay(for: now)
        if day > today { return .upcoming }
        return day == today ? .due : .overdue
    }

    /// „Gegessen“ geht erst an seinem Tag oder danach.
    static func canConfirm(_ planned: Date, now: Date = .now, calendar: Calendar = .app) -> Bool {
        state(of: planned, now: now, calendar: calendar) != .upcoming
    }

    /// Zeitpunkt der echten Mahlzeit beim Bestätigen: die geplante Uhrzeit, aber nie in der Zukunft.
    static func confirmedDate(planned: Date, now: Date = .now) -> Date { min(planned, now) }

    /// Geplanten Eintrag als gegessen bestätigen (V2): echte Mahlzeit anlegen, das Vorkommen gilt als erledigt; die
    /// Planposition bleibt (wöchentliche Reihen laufen weiter). Wird der Eintrag gelöscht, ist sie wieder „offen“.
    /// Hat der Tag schon eine Tagessumme, passiert nichts (nie doppelt zählen); die Ansicht fragt vorher (`DayAsk`).
    /// Vor dem Tag gesperrt; Planpositionen ohne Werte gehen über „Gegessen eintragen“ → Eintragen.
    @discardableResult
    static func confirm(_ planned: PlannedMeal, day: Date? = nil, factor: Double = 1, now: Date = .now,
                        in context: ModelContext, calendar: Calendar = .app) -> Meal? {
        let occurrence = calendar.startOfDay(for: day ?? planned.date)
        guard let meal = eaten(planned, day: occurrence, factor: factor, now: now, in: context, calendar: calendar),
              DayConflict.clear(meal.date, resolution: .none, in: context, calendar: calendar) != nil else { return nil }
        BookingAmount.fill(meal)
        context.insert(meal)
        markDone(planned, day: occurrence, mealID: meal.id, calendar: calendar)
        SaveTrouble.save(context)
        return meal
    }

    /// Die Mahlzeit zu einem geplanten Eintrag, noch nicht gespeichert. `nil`: noch nicht dran, schon erledigt oder ohne Werte.
    static func eaten(_ planned: PlannedMeal, day: Date, factor: Double = 1, now: Date = .now,
                      in context: ModelContext, calendar: Calendar = .app) -> Meal? {
        let occurrence = calendar.startOfDay(for: day)
        let planTime = planned.time(on: occurrence, calendar: calendar)
        guard planned.hasValues, planned.occurs(on: occurrence, calendar: calendar),
              canConfirm(planTime, now: now, calendar: calendar) else { return nil }
        // Schon erledigt (Eintrag gibt es noch): kein zweiter Eintrag aus demselben Vorkommen.
        let existingIDs = Set(((try? context.fetch(FetchDescriptor<Meal>())) ?? []).map(\.id))
        if planned.state(on: occurrence, mealIDs: existingIDs, now: now, calendar: calendar) == .done { return nil }
        let meal = planned.values.scaled(by: factor).makeMeal(at: confirmedDate(planned: planTime, now: now))
        meal.slotID = planned.slotID
        return meal
    }

    /// Ein frisch angelegter Eintrag für einen späteren Tag wird zur Planung (aus dem Blatt „Eintragen“ im Vorplan-Modus).
    static func plan(_ meal: Meal, in context: ModelContext) {
        let item = PlannedMeal(values: MealValues(meal), date: meal.date)
        item.slotID = meal.slotID
        context.insert(item)
        SaveTrouble.save(context)
    }
}

extension Protection {
    /// Summe der geplanten Einträge eines Tags („geplant ≈ 1.800 kcal“, nie gegen das Ziel). In jedem Schutzfall nicht:
    /// Vorplanen soll keinen Kalorien-Druck aufbauen. Die einzelnen Einträge bleiben sichtbar.
    static func showsPlannedSums(plan: GainPlan?) -> Bool { !Protection(plan: plan).isActive }
}

/// Kopieren und Einfügen (Abgleich Nr. 109, 110): ein Eintrag, mehrere ausgewählte, eine Stunde oder ein ganzer Tag
/// auf einen oder mehrere andere Tage. Tagessummen („Tag als Summe“, Fastentag) werden nicht kopiert: sie beschreiben
/// genau einen Tag.
enum DiaryCopy {
    /// Uhrzeiten beim Einfügen: wie im Original, oder ab einer gewählten Uhrzeit mit denselben Abständen.
    enum TimeMode: String, CaseIterable, Identifiable {
        case keep, start
        var id: String { rawValue }
    }

    /// Was kopiert werden darf: keine Tagessummen.
    static func copyable(_ meals: [Meal]) -> [Meal] {
        meals.filter { !$0.isDaySummary }.sorted { $0.date < $1.date }
    }

    /// Einträge einer Stunde an einem Tag.
    static func hour(_ hour: Int, on day: Date, in meals: [Meal], calendar: Calendar = .app) -> [Meal] {
        copyable(meals.on(day, calendar: calendar).filter { calendar.component(.hour, from: $0.date) == hour })
    }

    /// Alle Einträge eines Tags (ohne Tagessummen).
    static func day(_ day: Date, in meals: [Meal], calendar: Calendar = .app) -> [Meal] {
        copyable(meals.on(day, calendar: calendar))
    }

    /// Zielzeitpunkte auf `day` für Einträge mit den Zeiten `sources` (gleiche Reihenfolge).
    /// - `keep`: gleiche Uhrzeit wie im Original.
    /// - `start`: der früheste Eintrag kommt auf die Uhrzeit von `start`, die anderen behalten ihren Abstand.
    /// Nichts rutscht über Mitternacht in den nächsten Tag: spätestens 23:59 auf `day`.
    static func targets(for sources: [Date], onto day: Date, mode: TimeMode, start: Date,
                        calendar: Calendar = .app) -> [Date] {
        guard !sources.isEmpty else { return [] }
        let dayStart = calendar.startOfDay(for: day)
        // Über den Kalender gesetzt (nicht Sekunden ab Mitternacht), damit Tage mit Zeitumstellung stimmen.
        func onDay(_ date: Date) -> Date {
            let c = calendar.dateComponents([.hour, .minute], from: date)
            return calendar.date(bySettingHour: c.hour ?? 0, minute: c.minute ?? 0, second: 0, of: dayStart) ?? dayStart
        }
        let latest = calendar.date(bySettingHour: 23, minute: 59, second: 0, of: dayStart) ?? dayStart
        switch mode {
        case .keep:
            return sources.map { min(onDay($0), latest) }
        case .start:
            let first = sources.min() ?? sources[0]
            let anchor = onDay(start)
            return sources.map { min(anchor.addingTimeInterval($0.timeIntervalSince(first)), latest) }
        }
    }

    /// Ergebnis eines Einfügens: wie viele Einträge echt eingetragen und wie viele vorgeplant wurden.
    struct Outcome: Equatable {
        var logged = 0
        var planned = 0
        /// Tage mit Tagessumme, die ausgelassen wurden.
        var skippedDays = 0
    }

    /// Dazu, was „Rückgängig“ braucht.
    struct Inserted {
        var outcome = Outcome()
        var meals: [Meal] = []
        var plans: [PlannedMeal] = []
        var change = DayChange()
        var isSaved = true
    }

    /// Einfügen auf einen oder mehrere Tage. Tage nach heute werden geplant (zählen nicht), alles bis heute wird
    /// eine echte Mahlzeit. Das Original bleibt unverändert. Tage mit Tagessumme werden ausgelassen.
    @discardableResult
    static func paste(_ items: [DiaryClipboard.Item], onto days: [Date], mode: TimeMode, start: Date,
                      now: Date = .now, calendar: Calendar = .app, in context: ModelContext) -> Outcome {
        insert(items, onto: days, mode: mode, start: start, now: now, calendar: calendar, in: context).outcome
    }

    /// Der eine Weg fürs Einfügen und fürs Kopieren auf andere Tage. Ein Tag mit Tagessumme bleibt aus, außer sie wird
    /// ersetzt (`.replaceSummary`). Wie im Original eingefügt, behält ein Eintrag seinen festen Mahlzeitenplatz; mit neuer
    /// Uhrzeit gilt der Platz dieser Uhrzeit. Misslingt das Speichern, bleibt alles, wie es war (`isSaved`).
    static func insert(_ items: [DiaryClipboard.Item], onto days: [Date], mode: TimeMode, start: Date,
                       resolution: Booking.Resolution = .none, now: Date = .now, defaults: UserDefaults = .standard,
                       calendar: Calendar = .app, in context: ModelContext) -> Inserted {
        var result = Inserted()
        let sorted = items.sorted { $0.date < $1.date }
        guard !sorted.isEmpty else { return result }
        for day in days {
            guard let change = DayConflict.clear(day, resolution: resolution, in: context, defaults: defaults,
                                                 calendar: calendar) else {
                result.outcome.skippedDays += 1
                continue
            }
            result.change.add(change)
            let dates = targets(for: sorted.map(\.date), onto: day, mode: mode, start: start, calendar: calendar)
            for (item, date) in zip(sorted, dates) {
                let slotID: String = mode == .keep ? item.slotID : ""
                if DiaryPlanning.isFutureDay(date, now: now, calendar: calendar) {
                    let plan = PlannedMeal(values: item.values, date: date)
                    plan.slotID = slotID
                    context.insert(plan)
                    result.plans.append(plan)
                } else {
                    let meal: Meal = item.values.makeMeal(at: date)
                    meal.slotID = slotID
                    context.insert(meal)
                    result.meals.append(meal)
                }
            }
        }
        guard Z2SaveGuard.attempt({ try context.save() }, cleanUp: { context.rollback() }) == .saved else {
            result.change.restoreMarks(defaults: defaults)
            var failed = Inserted()
            failed.isSaved = false
            return failed
        }
        result.outcome.logged = result.meals.count
        result.outcome.planned = result.plans.count
        return result
    }
}

/// Zwischenablage des Tagebuchs: nur im Arbeitsspeicher, nichts wird gespeichert oder gesendet.
@Observable
final class DiaryClipboard {
    static let shared = DiaryClipboard()

    struct Item: Equatable {
        let values: MealValues
        let date: Date
        /// Fester Mahlzeitenplatz des Originals (`MealSlots`); leer = aus der Uhrzeit.
        var slotID: String = ""

        init(values: MealValues, date: Date, slotID: String = "") {
            self.values = values
            self.date = date
            self.slotID = slotID
        }

        init(_ meal: Meal) {
            self.init(values: MealValues(meal), date: meal.date, slotID: meal.slotID)
        }
    }

    var items: [Item] = []
    /// Kurz, was kopiert ist („3 Einträge“, „Di, 2. Dez.“).
    var label = ""

    var isEmpty: Bool { items.isEmpty }

    func copy(_ meals: [Meal], label: String) {
        items = DiaryCopy.copyable(meals).map { Item($0) }
        self.label = label
    }

    func clear() {
        items = []
        label = ""
    }
}

/// „Heute wieder“ (Abgleich Nr. 109, „Wie zuletzt gegessen“): aus einem beliebigen Eintrag eine Kopie für heute,
/// Menge vor dem Speichern änderbar. Das Original bleibt, wie es ist.
enum RepeatToday {
    /// Stufen der Menge, bezogen auf den Original-Eintrag.
    static let factors: [Double] = [0.5, 0.75, 1, 1.25, 1.5, 2]

    /// Uhrzeit der Kopie: heute; eine gewählte Zeit in der Zukunft wird auf jetzt gesetzt (heute Gegessenes, nicht geplant).
    static func date(_ chosen: Date, now: Date = .now, calendar: Calendar = .app) -> Date {
        guard calendar.isDate(chosen, inSameDayAs: now) else { return now }
        return min(chosen, now)
    }

    static func make(from meal: Meal, factor: Double, at date: Date, now: Date = .now) -> Meal {
        MealValues(meal).scaled(by: factor).makeMeal(at: RepeatToday.date(date, now: now))
    }
}

/// Tagesnotiz (Abgleich Nr. 113): ein kurzer Text je Tag, z. B. „Geburtstag“, „krank“, „unterwegs“. Nur auf dem iPhone,
/// geht nie an die KI und in keine Rechnung ein. Gespeichert als JSON-Text, damit Ansichten über `@AppStorage` mitlaufen.
enum DayNotes {
    static let storageKey = "gain.dayNotes"
    static let maxLength = 500

    static func decode(_ raw: String) -> [String: String] {
        guard let data = raw.data(using: .utf8),
              let dict = try? JSONDecoder().decode([String: String].self, from: data) else { return [:] }
        return dict
    }

    static func encode(_ notes: [String: String]) -> String {
        guard let data = try? JSONEncoder().encode(notes) else { return "" }
        return String(data: data, encoding: .utf8) ?? ""
    }

    static func note(for day: Date, in raw: String, calendar: Calendar = .app) -> String? {
        let text = decode(raw)[DayCompleteness.dayKey(day, calendar: calendar)] ?? ""
        return text.isEmpty ? nil : text
    }

    /// Neuer Stand: Text gekürzt und ohne Leerzeichen am Rand; leer löscht die Notiz.
    static func setting(_ text: String, for day: Date, in raw: String, calendar: Calendar = .app) -> String {
        var notes = decode(raw)
        let clean = String(text.trimmingCharacters(in: .whitespacesAndNewlines).prefix(maxLength))
        let key = DayCompleteness.dayKey(day, calendar: calendar)
        if clean.isEmpty { notes[key] = nil } else { notes[key] = clean }
        return encode(notes)
    }
}

/// Hinweise, die einmal erscheinen und weggetippt werden. „Einführung erneut zeigen“ (Hilfe) setzt sie zurück.
enum HelpTips {
    static let diaryTipKey = "gain.help.diaryTip"
    /// Hinweis zum Vorplanen auf einem späteren Tag.
    static let planTipKey = "gain.help.planTip"

    /// Gleich wie `HealthOfferCard.dismissedKey` (hier als Text, damit diese Regel ohne Ansicht auskommt; ein Test prüft
    /// die Gleichheit) und die einmalige Frage nach Erinnerungen im Ergebnis.
    static let healthOfferKey = "gain.health.offerDismissed"
    static let reminderAskedKey = "gain.reminders.asked"

    static var resettableKeys: [String] {
        [diaryTipKey, planTipKey, healthOfferKey, reminderAskedKey]
    }

    static func reset(defaults: UserDefaults = .standard) {
        resettableKeys.forEach { defaults.removeObject(forKey: $0) }
    }
}

/// Darstellung des Tagebuchs (Abgleich Nr. 101, 104, 106, 107). Nur auf dem iPhone (`@AppStorage`).
extension DiaryPrefs {
    /// Leiste oben: ganze Woche oder nur ein Tag mit Pfeilen.
    static let stripKey = "gain.diary.strip"
    static let stripWeek = "week"
    static let stripDay = "day"
    /// Bedienseite: Knöpfe der Zeitleiste rechts (Standard) oder links.
    static let handKey = "gain.diary.hand"
    static let handRight = "right"
    static let handLeft = "left"
    /// Was jede Zeile zeigt: Vorschaubild, Herkunft, Eiweiß.
    static let showThumbsKey = "gain.diary.showThumbs"
    static let showOriginKey = "gain.diary.showOrigin"
    static let showProteinKey = "gain.diary.showProtein"

    static var allLayoutKeys: [String] { [stripKey, handKey, showThumbsKey, showOriginKey, showProteinKey] }
}
