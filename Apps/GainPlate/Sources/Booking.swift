import Foundation
import SwiftData
import AVFoundation
import PhotoCore

// Navigationskarte Fassung 4.1, Schritt F6 (Buchungsvertrag V1) und F7 (Tag und Planung V2).
// Reine Regeln ohne Ansicht, damit Tests sie festhalten. Alles liegt nur auf dem iPhone.

// MARK: - Mahlzeitenplätze (E-38)

/// Ein Mahlzeitenplatz im Tagebuch („Frühstück“, „Mittag“ …) mit dem Beginn seines Zeitfensters.
/// Eingebaute Plätze lassen sich umbenennen und verschieben, eigene dazu anlegen und wieder entfernen.
struct MealSlotDef: Codable, Equatable, Identifiable, Hashable {
    var id: String
    /// Eigener Name; leer = Standardname der App.
    var name: String
    /// Ab dieser Stunde (0–23) gilt der Platz, bis der nächste beginnt.
    var startHour: Int
}

enum MealSlots {
    static let storageKey = "gain.diary.slots"
    static let builtInIDs = ["breakfast", "lunch", "afternoon", "dinner", "late"]
    static let maxCount = 10
    static let maxNameLength = 30

    static let standard: [MealSlotDef] = [
        MealSlotDef(id: "breakfast", name: "", startHour: 4),
        MealSlotDef(id: "lunch", name: "", startHour: 11),
        MealSlotDef(id: "afternoon", name: "", startHour: 15),
        MealSlotDef(id: "dinner", name: "", startHour: 18),
        MealSlotDef(id: "late", name: "", startHour: 22)
    ]

    static func sorted(_ slots: [MealSlotDef]) -> [MealSlotDef] {
        slots.sorted { a, b in a.startHour != b.startHour ? a.startHour < b.startHour : a.id < b.id }
    }

    static func decode(_ raw: String) -> [MealSlotDef] {
        guard let data = raw.data(using: .utf8),
              let list = try? JSONDecoder().decode([MealSlotDef].self, from: data), !list.isEmpty else { return standard }
        return sorted(list)
    }

    static func encode(_ slots: [MealSlotDef]) -> String {
        guard let data = try? JSONEncoder().encode(sorted(slots)) else { return "" }
        return String(data: data, encoding: .utf8) ?? ""
    }

    static func load(defaults: UserDefaults = .standard) -> [MealSlotDef] {
        decode(defaults.string(forKey: storageKey) ?? "")
    }

    static func save(_ slots: [MealSlotDef], defaults: UserDefaults = .standard) {
        defaults.set(encode(slots), forKey: storageKey)
    }

    static func isBuiltIn(_ id: String) -> Bool { builtInIDs.contains(id) }

    static func title(_ slot: MealSlotDef) -> String {
        let own = slot.name.trimmingCharacters(in: .whitespacesAndNewlines)
        if !own.isEmpty { return own }
        return isBuiltIn(slot.id) ? T("slot.\(slot.id)") : T("book4.slot.unnamed")
    }

    static func slot(id: String, in slots: [MealSlotDef]) -> MealSlotDef? { slots.first { $0.id == id } }

    static func title(forID id: String, in slots: [MealSlotDef]) -> String {
        guard let slot = MealSlots.slot(id: id, in: slots) else { return "" }
        return title(slot)
    }

    /// Platz zu einer Stunde: der letzte, der bis dahin begonnen hat; vor dem ersten der letzte des Vortags.
    static func slot(forHour hour: Int, in slots: [MealSlotDef]) -> MealSlotDef {
        let list = sorted(slots.isEmpty ? standard : slots)
        let started = list.filter { $0.startHour <= hour }
        return started.last ?? list[list.count - 1]
    }

    static func slot(for date: Date, in slots: [MealSlotDef], calendar: Calendar = .app) -> MealSlotDef {
        slot(forHour: calendar.component(.hour, from: date), in: slots)
    }

    /// Gespeicherter Platz eines Eintrags; fehlt er (ältere Einträge, gelöschter Platz), gilt die Uhrzeit.
    static func resolvedID(slotID: String, date: Date, in slots: [MealSlotDef], calendar: Calendar = .app) -> String {
        if !slotID.isEmpty, slot(id: slotID, in: slots) != nil { return slotID }
        return slot(for: date, in: slots, calendar: calendar).id
    }

    /// Uhrzeit für einen Eintrag an `day` in `slot`: jetzt, wenn der Platz heute gerade dran ist; sonst eine halbe Stunde
    /// nach Beginn des Platzes, aber heute nie später als jetzt.
    static func time(on day: Date, slot: MealSlotDef, in slots: [MealSlotDef] = [], now: Date = .now,
                     calendar: Calendar = .app) -> Date {
        let start = calendar.startOfDay(for: day)
        let isToday = calendar.isDate(start, inSameDayAs: now)
        if isToday {
            let current = self.slot(for: now, in: slots.isEmpty ? [slot] : slots, calendar: calendar)
            if current.id == slot.id { return now }
        }
        let hour = min(max(slot.startHour, 0), 23)
        let candidate = calendar.date(bySettingHour: hour, minute: 30, second: 0, of: start) ?? start
        if isToday && candidate > now { return now }
        return candidate
    }

    // MARK: Bearbeiten (Tagebuch-Darstellung #Plätze)

    static func adding(name: String, startHour: Int, to slots: [MealSlotDef]) -> [MealSlotDef] {
        let clean = String(name.trimmingCharacters(in: .whitespacesAndNewlines).prefix(maxNameLength))
        guard !clean.isEmpty, slots.count < maxCount else { return slots }
        let id = "own-" + String(UUID().uuidString.prefix(8)).lowercased()
        return sorted(slots + [MealSlotDef(id: id, name: clean, startHour: min(max(startHour, 0), 23))])
    }

    static func renaming(_ id: String, to name: String, in slots: [MealSlotDef]) -> [MealSlotDef] {
        let clean = String(name.trimmingCharacters(in: .whitespacesAndNewlines).prefix(maxNameLength))
        // Eigene Plätze brauchen einen Namen; eingebaute fallen ohne Namen auf den Standardnamen zurück.
        if clean.isEmpty && !isBuiltIn(id) { return slots }
        return slots.map { slot in
            guard slot.id == id else { return slot }
            var copy = slot
            copy.name = clean
            return copy
        }
    }

    static func moving(_ id: String, toHour hour: Int, in slots: [MealSlotDef]) -> [MealSlotDef] {
        let h = min(max(hour, 0), 23)
        return sorted(slots.map { slot in
            guard slot.id == id else { return slot }
            var copy = slot
            copy.startHour = h
            return copy
        })
    }

    /// Nur eigene Plätze lassen sich entfernen; Einträge darin fallen auf den Platz nach Uhrzeit zurück.
    static func removing(_ id: String, in slots: [MealSlotDef]) -> [MealSlotDef] {
        guard !isBuiltIn(id), slots.count > 1 else { return slots }
        return slots.filter { $0.id != id }
    }
}

// MARK: - Buchungs-Entwurf (V1: Zieltag, Platz, Uhrzeit, Modus, Planposition)

/// Wofür das Blatt „Eintragen“ gerade da ist: eintragen (bucht) oder für eine Planung auswählen (bucht nie).
enum BookingMode: Equatable {
    case log
    case pick
}

/// Entwurf einer Buchung. Der Kopf „Für: Heute · Mittag ▾“ ändert nur diesen Entwurf; ein gespeicherter Eintrag wird
/// nur in `TB-EIN` verschoben. Im Modus *eintragen* ist kein künftiger Tag wählbar; im Modus *für Planung auswählen*
/// und bei einer Planposition gelten Tag und Platz der Planposition (fest).
@Observable
final class BookingDraft {
    let mode: BookingMode
    /// Planposition, die mit dieser Buchung erledigt wird (Kennung wird durch `EI` bis `EI-POR` gereicht).
    let planItemID: UUID?
    /// Tag des Vorkommens der Planposition.
    let planDay: Date?
    private(set) var day: Date
    private(set) var slotID: String
    private(set) var time: Date
    /// Uhrzeit bewusst gewählt (Stunden-„+“, Rettungsweg, Zeit-Knopf): bleibt beim Platzwechsel.
    private(set) var timeChosen: Bool
    /// Anderer Aufnahmetag (Mediathek): nur angeboten, nie still gesetzt.
    var offeredDay: Date?
    /// Nachprüfung 28.12. (N2): Uhrzeit im Kopf mit nennen (das Foto ist nicht von eben).
    var showsTime = false
    /// Nachprüfung 28.12. (K13): Foto aus der Mediathek, Zeitpunkt unbekannt: vor dem Eintragen fragen. Wer Tag, Mahlzeit oder
    /// Uhrzeit selbst wählt, hat die Frage beantwortet.
    var asksWhen = false

    init(day: Date? = nil, slotID: String? = nil, time: Date? = nil, mode: BookingMode = .log, planItemID: UUID? = nil,
         planDay: Date? = nil, now: Date = .now, slots: [MealSlotDef] = MealSlots.load(), calendar: Calendar = .app) {
        self.mode = mode
        self.planItemID = planItemID
        self.planDay = planDay.map { calendar.startOfDay(for: $0) }
        var start = calendar.startOfDay(for: day ?? time ?? now)
        let today = calendar.startOfDay(for: now)
        if mode == .log && planItemID == nil && start > today { start = today }
        self.day = start
        let resolvedSlot: MealSlotDef
        if let slotID, let found = MealSlots.slot(id: slotID, in: slots) {
            resolvedSlot = found
        } else if let time {
            resolvedSlot = MealSlots.slot(for: time, in: slots, calendar: calendar)
        } else {
            resolvedSlot = MealSlots.slot(for: now, in: slots, calendar: calendar)
        }
        self.slotID = resolvedSlot.id
        if let time {
            self.time = BookingDraft.combine(day: start, timeOf: time, calendar: calendar)
            self.timeChosen = true
        } else {
            self.time = MealSlots.time(on: start, slot: resolvedSlot, in: slots, now: now, calendar: calendar)
            self.timeChosen = false
        }
        if mode == .log && self.time > now && calendar.isDate(start, inSameDayAs: now) { self.time = now }
    }

    /// Kopf ist fest (Planung, Planposition): Tag und Platz kommen von dort.
    var isFixed: Bool { mode == .pick || planItemID != nil }

    /// Zeitpunkt der Buchung.
    var date: Date { time }

    /// Darf dieser Tag im Kopf gewählt werden? Im Modus eintragen nie ein künftiger Tag.
    static func allows(day: Date, mode: BookingMode, now: Date = .now, calendar: Calendar = .app) -> Bool {
        guard mode == .log else { return true }
        return calendar.startOfDay(for: day) <= calendar.startOfDay(for: now)
    }

    @discardableResult
    func setDay(_ newDay: Date, now: Date = .now, slots: [MealSlotDef] = MealSlots.load(), calendar: Calendar = .app) -> Bool {
        guard !isFixed, BookingDraft.allows(day: newDay, mode: mode, now: now, calendar: calendar) else { return false }
        day = calendar.startOfDay(for: newDay)
        offeredDay = nil
        asksWhen = false
        retime(now: now, slots: slots, calendar: calendar)
        return true
    }

    func setSlot(_ id: String, now: Date = .now, slots: [MealSlotDef] = MealSlots.load(), calendar: Calendar = .app) {
        guard !isFixed, MealSlots.slot(id: id, in: slots) != nil else { return }
        slotID = id
        asksWhen = false
        retime(now: now, slots: slots, calendar: calendar)
    }

    /// Uhrzeit im Kopf gewählt: bleibt am gewählten Tag, heute nie später als jetzt.
    func setTime(_ newTime: Date, now: Date = .now, calendar: Calendar = .app) {
        var combined = BookingDraft.combine(day: day, timeOf: newTime, calendar: calendar)
        if mode == .log && combined > now { combined = now }
        time = combined
        timeChosen = true
        asksWhen = false
    }

    private func retime(now: Date, slots: [MealSlotDef], calendar: Calendar) {
        if timeChosen {
            var combined = BookingDraft.combine(day: day, timeOf: time, calendar: calendar)
            if mode == .log && combined > now { combined = now }
            time = combined
        } else if let slot = MealSlots.slot(id: slotID, in: slots) {
            time = MealSlots.time(on: day, slot: slot, in: slots, now: now, calendar: calendar)
        }
    }

    static func combine(day: Date, timeOf source: Date, calendar: Calendar = .app) -> Date {
        let c = calendar.dateComponents([.hour, .minute], from: source)
        let start = calendar.startOfDay(for: day)
        return calendar.date(bySettingHour: c.hour ?? 12, minute: c.minute ?? 0, second: 0, of: start) ?? start
    }

    /// „Heute“, „Gestern“, „Morgen“ oder „Mi 30.11.“.
    static func dayText(_ day: Date, now: Date = .now, calendar: Calendar = .app) -> String {
        if calendar.isDate(day, inSameDayAs: now) { return T("book4.today") }
        let today = calendar.startOfDay(for: now)
        if let y = calendar.date(byAdding: .day, value: -1, to: today), calendar.isDate(day, inSameDayAs: y) { return T("book4.yesterday") }
        if let t = calendar.date(byAdding: .day, value: 1, to: today), calendar.isDate(day, inSameDayAs: t) { return T("book4.tomorrow") }
        return day.shown(.dateTime.weekday(.abbreviated).day().month(.twoDigits))
    }

    /// „, 19:30“, wenn das Foto nicht von eben ist; sonst leer.
    var timeSuffix: String { showsTime ? ", " + time.shown(date: .omitted, time: .shortened) : "" }

    /// Kopf „Für: Heute · Mittag“.
    func headerText(now: Date = .now, slots: [MealSlotDef] = MealSlots.load()) -> String {
        T("book4.for", BookingDraft.dayText(day, now: now), MealSlots.title(forID: slotID, in: slots)) + timeSuffix
    }
}

/// Anderer Aufnahmetag aus der Mediathek (V1): wird nur angeboten, wenn er vor heute liegt und vom Entwurf abweicht.
enum CaptureDayOffer {
    static func offer(captureDate: Date?, bookingDay: Date, now: Date = .now, calendar: Calendar = .app) -> Date? {
        guard let captureDate else { return nil }
        let captured = calendar.startOfDay(for: captureDate)
        guard captured < calendar.startOfDay(for: now), !calendar.isDate(captured, inSameDayAs: bookingDay) else { return nil }
        return captured
    }
}

// MARK: - Erfassungsstand (V2, `TB-STAND`)

/// Wie vollständig ein Tag eingetragen ist. Automatisch: „nicht erfasst“, „teilweise“. Von Hand: „vollständig“,
/// „unvollständig“, „nichts gegessen“ (nur rückblickend). „Geplant“ ist kein Erfassungsstand.
enum DayStatus: String, CaseIterable, Identifiable {
    case notRecorded, partial, complete, incomplete, nothingEaten

    var id: String { rawValue }
    var title: String { T("book4.status.\(rawValue)") }

    /// Zeichen, damit der Stand nicht nur an der Farbe hängt.
    var symbol: String {
        switch self {
        case .notRecorded: return "circle.dotted"
        case .partial: return "circle.lefthalf.filled"
        case .complete: return "checkmark.circle.fill"
        case .incomplete: return "exclamationmark.circle"
        case .nothingEaten: return "minus.circle"
        }
    }

    /// Zählt der Tag im Wochen-Abgleich als bekannt? (126): vollständig, nichts gegessen; Tagessummen setzen „vollständig“.
    var isKnown: Bool { self == .complete || self == .nothingEaten }
}

enum DayStatusRules {
    /// „Nichts gegessen“ ist eine Tagessumme mit 0 kcal und Kennzeichen (früher „Fastentag“ mit 0 kcal).
    static func isNothingMarker(_ meal: Meal) -> Bool { meal.isDaySummary && meal.isFastingDay && meal.kcal <= 0 }

    /// Einträge, die als Zeile erscheinen (ohne die Markierung „nichts gegessen“).
    static func visible(_ meals: [Meal]) -> [Meal] { meals.filter { !isNothingMarker($0) } }

    static func status(dayMeals: [Meal], mark: Bool?) -> DayStatus {
        if dayMeals.contains(where: isNothingMarker) { return .nothingEaten }
        if mark == true { return .complete }
        if mark == false { return .incomplete }
        if dayMeals.contains(where: \.isDaySummary) { return .complete }
        return dayMeals.isEmpty ? .notRecorded : .partial
    }

    /// Auf einen Tag „nichts gegessen“ kommt doch ein Eintrag (eingefügt oder geplant und gegessen): Markierung und Angabe
    /// zurücknehmen, wie `Booking.commit`. Speichert nicht; ohne Markierung passiert nichts.
    static func clearNothing(on day: Date, context: ModelContext, defaults: UserDefaults = .standard, calendar: Calendar = .app) {
        let all: [Meal] = (try? context.fetch(FetchDescriptor<Meal>())) ?? []
        let markers: [Meal] = all.on(day, calendar: calendar).filter { isNothingMarker($0) }
        guard !markers.isEmpty else { return }
        for marker in markers { context.delete(marker) }
        DayCompleteness.set(day, nil, defaults: defaults, calendar: calendar)
    }

    enum NothingCheck: Equatable { case allowed, hasEntries, notPast, protected }

    /// „Nichts gegessen“ gibt es nur rückblickend, nie für heute oder die Zukunft und nicht an Tagen mit Einträgen.
    /// Im Schutzfall (Essstörung in der Vorgeschichte) wird es nicht angeboten (G-14).
    static func nothingCheck(day: Date, dayMeals: [Meal], protected: Bool, now: Date = .now,
                             calendar: Calendar = .app) -> NothingCheck {
        if protected { return .protected }
        guard calendar.startOfDay(for: day) < calendar.startOfDay(for: now) else { return .notPast }
        if visible(dayMeals).contains(where: { !$0.isDaySummary || $0.kcal > 0 }) { return .hasEntries }
        return .allowed
    }

    /// Markierung „nichts gegessen“: Mittag des Tages, 0 kcal, eigener Wert.
    static func nothingMeal(day: Date, calendar: Calendar = .app) -> Meal {
        let noon = calendar.date(bySettingHour: 12, minute: 0, second: 0, of: calendar.startOfDay(for: day)) ?? day
        let meal = Meal(date: noon, name: T("book4.nothing.name"), kcal: 0, protein: 0, origin: .own)
        meal.isDaySummary = true
        meal.isFastingDay = true
        return meal
    }

    /// Lücke an einem vergangenen Tag: „Nachtragen“ und „Unvollständig lassen“ anbieten.
    static func hasGap(status: DayStatus, day: Date, now: Date = .now, calendar: Calendar = .app) -> Bool {
        guard calendar.startOfDay(for: day) < calendar.startOfDay(for: now) else { return false }
        return status == .notRecorded || status == .partial
    }

    /// Stand von Hand setzen. `.notRecorded`/`.partial` heißt „Angabe zurücknehmen“ (dann gilt der automatische Stand).
    /// Gibt die vorherige Angabe zurück (für „Rückgängig“).
    @discardableResult
    static func apply(_ choice: DayStatus, day: Date, dayMeals: [Meal], context: ModelContext,
                      defaults: UserDefaults = .standard, calendar: Calendar = .app) -> Bool? {
        let previous = DayCompleteness.mark(for: day, defaults: defaults, calendar: calendar)
        for meal in dayMeals where isNothingMarker(meal) { context.delete(meal) }
        switch choice {
        case .complete:
            DayCompleteness.set(day, true, defaults: defaults, calendar: calendar)
        case .incomplete:
            DayCompleteness.set(day, false, defaults: defaults, calendar: calendar)
        case .nothingEaten:
            context.insert(nothingMeal(day: day, calendar: calendar))
            DayCompleteness.set(day, true, defaults: defaults, calendar: calendar)
        case .notRecorded, .partial:
            DayCompleteness.set(day, nil, defaults: defaults, calendar: calendar)
        }
        try? context.save()
        return previous
    }
}

/// Konfliktfälle beim Buchen an einen Tag (V2).
enum DayConflict: Equatable {
    case none
    /// Der Tag ist „nichts gegessen“: vor dem Buchen Hinweis, danach wird der Stand „teilweise“ (mit Rückgängig).
    case nothingEaten
    /// Der Tag hat eine Tagessumme: nie addieren; Wahl „Summe anpassen“ oder „Summe durch einzelne Einträge ersetzen“.
    case daySummary

    static func check(dayMeals: [Meal]) -> DayConflict {
        if dayMeals.contains(where: DayStatusRules.isNothingMarker) { return .nothingEaten }
        if dayMeals.contains(where: \.isDaySummary) { return .daySummary }
        return .none
    }
}

// MARK: - Tagessumme ersetzt Einträge (V2, `TB-SUM`)

/// Ein Eintrag, den eine Tagessumme ersetzt hat. Zählt nirgends mit (eigener Speicher wie `PlannedMeal`), bleibt aber in
/// der Sicherung und lässt sich zurückholen („Einzelne Einträge zurückholen“).
@Model
final class ReplacedMeal {
    var id: UUID = UUID()
    var date: Date = Date()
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
    var amount: Double = 0
    var unit: String = ""
    var servedShare: Double = 0
    var slotID: String = ""
    var plateID: String = ""
    /// Tagessumme, die diesen Eintrag ersetzt.
    var summaryID: UUID? = nil
    var replacedAt: Date = Date()
    /// Eigene Eiweiß-Stufe wie bei `Meal.proteinConfidence`.
    var proteinConfidence: String = ""

    init(meal: Meal, summaryID: UUID?, at now: Date = .now) {
        self.id = meal.id
        self.date = meal.date
        self.name = meal.name
        self.kcal = meal.kcal
        self.protein = meal.protein
        self.carbs = meal.carbs
        self.fat = meal.fat
        self.confidence = meal.confidence
        self.photo = meal.photo
        self.itemsData = meal.itemsData
        self.source = meal.source
        self.kcalLow = meal.kcalLow
        self.kcalHigh = meal.kcalHigh
        self.proteinLow = meal.proteinLow
        self.proteinHigh = meal.proteinHigh
        self.confirmed = meal.confirmed
        self.microsData = meal.microsData
        self.amount = meal.amount
        self.unit = meal.unit
        self.servedShare = meal.servedShare
        self.slotID = meal.slotID
        self.plateID = meal.plateID
        self.summaryID = summaryID
        self.replacedAt = now
        self.proteinConfidence = meal.proteinConfidence
    }

    /// Derselbe Eintrag wieder als Mahlzeit (gleiche Kennung).
    func makeMeal() -> Meal {
        let meal = Meal(date: date, name: name, kcal: kcal, protein: protein, carbs: carbs, fat: fat,
                        confidence: confidence, photo: photo, origin: Meal.Origin(rawValue: source),
                        kcalLow: kcalLow, kcalHigh: kcalHigh, proteinLow: proteinLow, proteinHigh: proteinHigh)
        meal.id = id
        meal.source = source
        meal.itemsData = itemsData
        meal.confirmed = confirmed
        meal.microsData = microsData
        meal.amount = amount
        meal.unit = unit
        meal.servedShare = servedShare
        meal.slotID = slotID
        meal.plateID = plateID
        meal.proteinConfidence = proteinConfidence
        return meal
    }
}

enum DaySummaryRules {
    /// Einträge, die eine neue Tagessumme ersetzen würde („Ersetzt 5 Einträge“).
    static func replaceable(_ dayMeals: [Meal]) -> [Meal] { dayMeals.filter { !$0.isDaySummary } }

    struct Outcome {
        let summary: Meal
        let removed: [MealSnapshot]
        let replacedIDs: [UUID]
        let previousMark: Bool?
    }

    /// Tagessumme speichern: nie addieren. Einzelne Einträge und eine frühere Summe des Tags werden ersetzt; die
    /// Einträge bleiben im Speicher `ReplacedMeal` (Sicherung) und im „Rückgängig“. Stand danach „vollständig“.
    @discardableResult
    static func save(_ entry: DaySummaryEntry, dayMeals: [Meal], context: ModelContext, defaults: UserDefaults = .standard,
                     now: Date = .now, calendar: Calendar = .app) -> Outcome {
        let previous = DayCompleteness.mark(for: entry.day, defaults: defaults, calendar: calendar)
        let summary = entry.makeMeal(calendar: calendar)
        var removed: [MealSnapshot] = []
        var replacedIDs: [UUID] = []
        for meal in dayMeals {
            removed.append(MealSnapshot(meal))
            if !meal.isDaySummary {
                let stored = ReplacedMeal(meal: meal, summaryID: summary.id, at: now)
                context.insert(stored)
                replacedIDs.append(stored.id)
            }
            context.delete(meal)
        }
        context.insert(summary)
        DayCompleteness.set(entry.day, entry.incomplete ? false : true, defaults: defaults, calendar: calendar)
        try? context.save()
        return Outcome(summary: summary, removed: removed, replacedIDs: replacedIDs, previousMark: previous)
    }

    /// Ersetzte Einträge eines Tags.
    static func replaced(on day: Date, in stored: [ReplacedMeal], calendar: Calendar = .app) -> [ReplacedMeal] {
        stored.filter { calendar.isDate($0.date, inSameDayAs: day) }
    }

    /// „Einzelne Einträge zurückholen“: Summe des Tags entfernen, ersetzte Einträge wieder anlegen, Stand „teilweise“.
    static func restoreEntries(on day: Date, dayMeals: [Meal], stored: [ReplacedMeal], context: ModelContext,
                               defaults: UserDefaults = .standard, calendar: Calendar = .app) {
        for meal in dayMeals where meal.isDaySummary { context.delete(meal) }
        for item in replaced(on: day, in: stored, calendar: calendar) {
            context.insert(item.makeMeal())
            context.delete(item)
        }
        DayCompleteness.set(day, nil, defaults: defaults, calendar: calendar)
        try? context.save()
    }
}

// MARK: - Planpositionen (V2, `PL-PLAN`)

/// Stand eines Vorkommens einer Planposition (an einem Tag).
struct PlanOccurrenceMark: Codable, Equatable {
    static let done = "done"
    static let skipped = "skipped"
    static let cancelled = "cancelled"

    var state: String
    /// Eintrag, der die Planposition erledigt hat. Gibt es ihn nicht mehr, ist das Vorkommen wieder „offen“.
    var mealID: String?
}

/// Was eine Planzeile an einem Tag zeigt. Geplant zählt nie als gegessen.
enum PlanItemState: Equatable {
    /// Tag kommt noch.
    case upcoming
    /// Heute: „Gegessen eintragen“ · „Entfällt“.
    case due
    /// Tag vorbei, nichts eingetragen: grau „geplant, nicht eingetragen“, ändert weder Summe noch Stand.
    case missed
    /// Erledigt: der Eintrag ersetzt die Planzeile.
    case done
    /// „Entfällt“ (nur dieses Vorkommen).
    case skipped
}

extension PlannedMeal {
    var occurrenceMarks: [String: PlanOccurrenceMark] {
        guard let occurrenceData,
              let marks = try? JSONDecoder().decode([String: PlanOccurrenceMark].self, from: occurrenceData) else { return [:] }
        return marks
    }

    func setMark(_ mark: PlanOccurrenceMark?, dayKey: String) {
        var marks = occurrenceMarks
        marks[dayKey] = mark
        occurrenceData = marks.isEmpty ? nil : (try? JSONEncoder().encode(marks))
    }

    func clearMark(dayKey: String) { setMark(nil, dayKey: dayKey) }

    /// Gibt es an `day` ein Vorkommen? Einmal: am geplanten Tag. Wöchentlich: am selben Wochentag ab dem ersten Tag bis
    /// vor das Ende der Reihe. „Nur dieses Mal“ gelöschte Vorkommen zählen nicht.
    func occurs(on day: Date, calendar: Calendar = .app) -> Bool {
        let target = calendar.startOfDay(for: day)
        let first = calendar.startOfDay(for: date)
        if occurrenceMarks[DayCompleteness.dayKey(target, calendar: calendar)]?.state == PlanOccurrenceMark.cancelled { return false }
        guard repeatsWeekly else { return target == first }
        guard target >= first else { return false }
        if let seriesEnd, target >= calendar.startOfDay(for: seriesEnd) { return false }
        return calendar.component(.weekday, from: target) == calendar.component(.weekday, from: first)
    }

    func state(on day: Date, mealIDs: Set<UUID>, now: Date = .now, calendar: Calendar = .app) -> PlanItemState {
        let key = DayCompleteness.dayKey(day, calendar: calendar)
        if let mark = occurrenceMarks[key] {
            if mark.state == PlanOccurrenceMark.done, let raw = mark.mealID, let id = UUID(uuidString: raw), mealIDs.contains(id) {
                return .done
            }
            if mark.state == PlanOccurrenceMark.skipped { return .skipped }
        }
        let target = calendar.startOfDay(for: day)
        let today = calendar.startOfDay(for: now)
        if target > today { return .upcoming }
        return target == today ? .due : .missed
    }

    /// Zeitpunkt des Vorkommens an `day` (Uhrzeit der Planung).
    func time(on day: Date, calendar: Calendar = .app) -> Date {
        BookingDraft.combine(day: day, timeOf: date, calendar: calendar)
    }
}

/// Ein Vorkommen einer Planposition an einem Tag.
struct PlanOccurrence: Identifiable {
    let item: PlannedMeal
    let day: Date
    let state: PlanItemState

    var id: String { item.id.uuidString + "|" + DayCompleteness.dayKey(day) }
    var time: Date { item.time(on: day) }
}

extension DiaryPlanning {
    /// Vorkommen an `day`, ohne erledigte (dort steht der Eintrag). Nach Uhrzeit sortiert.
    static func occurrences(on day: Date, items: [PlannedMeal], mealIDs: Set<UUID>, now: Date = .now,
                            calendar: Calendar = .app) -> [PlanOccurrence] {
        var out: [PlanOccurrence] = []
        for item in items where item.occurs(on: day, calendar: calendar) {
            let state = item.state(on: day, mealIDs: mealIDs, now: now, calendar: calendar)
            if state != .done { out.append(PlanOccurrence(item: item, day: calendar.startOfDay(for: day), state: state)) }
        }
        return out.sorted { $0.item.time(on: day, calendar: calendar) < $1.item.time(on: day, calendar: calendar) }
    }

    /// Plan-Punkt im Kalender: ein offenes Vorkommen (kommt noch oder ist heute dran).
    static func hasOpenPlan(on day: Date, items: [PlannedMeal], mealIDs: Set<UUID>, now: Date = .now,
                            calendar: Calendar = .app) -> Bool {
        occurrences(on: day, items: items, mealIDs: mealIDs, now: now, calendar: calendar)
            .contains { $0.state == .upcoming || $0.state == .due }
    }

    /// Kommende Vorkommen ab heute (Feste Mahlzeiten: „Liste aller kommenden Planpositionen“).
    static func upcoming(items: [PlannedMeal], mealIDs: Set<UUID>, days: Int = 28, now: Date = .now,
                         calendar: Calendar = .app) -> [PlanOccurrence] {
        let today = calendar.startOfDay(for: now)
        var out: [PlanOccurrence] = []
        for offset in 0..<max(days, 1) {
            guard let day = calendar.date(byAdding: .day, value: offset, to: today) else { continue }
            let list = occurrences(on: day, items: items, mealIDs: mealIDs, now: now, calendar: calendar)
            out.append(contentsOf: list.filter { $0.state == .upcoming || $0.state == .due })
        }
        return out
    }

    static func markDone(_ item: PlannedMeal, day: Date, mealID: UUID, calendar: Calendar = .app) {
        item.setMark(PlanOccurrenceMark(state: PlanOccurrenceMark.done, mealID: mealID.uuidString),
                     dayKey: DayCompleteness.dayKey(day, calendar: calendar))
    }

    /// „Entfällt“: nur dieses Vorkommen, nichts gebucht. Gibt zurück, was „Rückgängig“ wieder öffnet.
    @discardableResult
    static func skip(_ item: PlannedMeal, day: Date, context: ModelContext, calendar: Calendar = .app) -> MealUndo.PlanReopen {
        let key = DayCompleteness.dayKey(day, calendar: calendar)
        item.setMark(PlanOccurrenceMark(state: PlanOccurrenceMark.skipped, mealID: nil), dayKey: key)
        try? context.save()
        return MealUndo.PlanReopen(planID: item.id, dayKey: key)
    }

    static func reopen(_ item: PlannedMeal, day: Date, context: ModelContext, calendar: Calendar = .app) {
        item.clearMark(dayKey: DayCompleteness.dayKey(day, calendar: calendar))
        try? context.save()
    }

    /// „Löschen“ in `PL-PLAN` vor dem Tag. Einmal: weg. Wöchentlich mit `wholeSeries == false`: „Nur dieses Mal“.
    static func cancel(_ item: PlannedMeal, day: Date, wholeSeries: Bool, context: ModelContext, calendar: Calendar = .app) {
        if !item.repeatsWeekly {
            context.delete(item)
        } else if wholeSeries {
            endSeries(item, from: day, context: context, calendar: calendar)
            return
        } else {
            item.setMark(PlanOccurrenceMark(state: PlanOccurrenceMark.cancelled, mealID: nil),
                         dayKey: DayCompleteness.dayKey(day, calendar: calendar))
        }
        try? context.save()
    }

    /// „Ganze Reihe beenden“: ab `day` keine Vorkommen mehr; erledigte frühere Vorkommen bleiben, wie sie sind.
    static func endSeries(_ item: PlannedMeal, from day: Date, context: ModelContext, calendar: Calendar = .app) {
        let end = calendar.startOfDay(for: day)
        if end <= calendar.startOfDay(for: item.date) {
            context.delete(item)
        } else {
            item.seriesEnd = end
        }
        try? context.save()
    }

    /// Neue Planposition (aus `PL-PLAN`): mit Werten oder nur mit Namen.
    static func makeItem(name: String, values: MealValues?, day: Date, slot: MealSlotDef, weekly: Bool,
                         calendar: Calendar = .app) -> PlannedMeal {
        let start = calendar.startOfDay(for: day)
        let hour = min(max(slot.startHour, 0), 23)
        let when = calendar.date(bySettingHour: hour, minute: 30, second: 0, of: start) ?? start
        let base: MealValues = values ?? MealValues(Meal(date: when, name: name, kcal: 0, protein: 0, origin: .own))
        let item = PlannedMeal(values: base, date: when)
        let clean = name.trimmingCharacters(in: .whitespacesAndNewlines)
        if !clean.isEmpty { item.name = clean }
        item.hasValues = values != nil
        item.slotID = slot.id
        item.repeatsWeekly = weekly
        return item
    }
}

/// Vorschau beim Einplanen („Was das für den Rest bedeutet“). Kein rechnerischer Ausgleich, vorher oder danach.
enum PlanPreview {
    /// `plannedValue`: Schätzwert des Geplanten (ohne Angabe die Mitte der Spanne). Mit Schätzung steht eine Zahl mit
    /// „ca.“ da statt einer Spanne (Entscheidung Niels 2.12.2026).
    static func text(hasValues: Bool, planned: (low: Double, high: Double), target: Double, counted: Double,
                     otherPlanned: Double, showsNumbers: Bool, plannedValue: Double? = nil) -> String {
        guard hasValues else { return T("book4.preview.noValues") }
        guard showsNumbers, target > 0 else { return T("book4.preview.calm") }
        let base = target - counted - otherPlanned
        let low = max(base - planned.high, 0)
        let high = max(base - planned.low, 0)
        guard high > 0 else { return T("book4.preview.full") }
        if abs(high - low) < 1 { return T("book4.preview.restOne", high.whole) }
        let middle: Double = (planned.low + planned.high) / 2
        let value: Double = plannedValue ?? middle
        let rest: Double = max(ApproxDisplay.kcal(base - value), ApproxDisplay.kcalFineStep)
        return T("one.preview.rest", rest.whole)
    }
}

// MARK: - Buchen (V1)

/// Menge, Einheit und Anteil von serviert je Eintrag (G-25): beim Buchen ergänzt, wo die Quelle sie nicht gesetzt hat.
enum BookingAmount {
    static func fill(_ meal: Meal) {
        guard !meal.isDaySummary else { return }
        if meal.amount <= 0 {
            if let grams = meal.amountGrams {
                meal.amount = grams
                meal.unit = meal.name.contains(" ml)") ? "ml" : "g"
            } else {
                meal.amount = 1
                meal.unit = "portion"
            }
        }
        if meal.servedShare <= 0 { meal.servedShare = 1 }
    }

    /// „150 g“, „1 Portion“; leer, wenn nichts gespeichert ist.
    static func text(_ meal: Meal) -> String {
        guard meal.amount > 0 else { return "" }
        if meal.unit == "portion" { return T("book4.amount.portions", meal.amount.oneDecimal) }
        return "\(meal.amount.whole) \(meal.unit.isEmpty ? "g" : meal.unit)"
    }
}

/// Anteil von serviert in `TB-EIN`: Alles, Dreiviertel, Hälfte, Viertel. Ein Wechsel rechnet die Werte im Verhältnis
/// zum bisherigen Anteil um (von „Hälfte“ auf „Alles“ = mal 2).
enum ServedShare {
    static let choices: [Double] = [1, 0.75, 0.5, 0.25]

    static func nearest(_ share: Double) -> Double {
        let current = share > 0 ? share : 1
        var best = 1.0
        var distance = Double.greatestFiniteMagnitude
        for value in choices where abs(value - current) < distance {
            best = value
            distance = abs(value - current)
        }
        return best
    }

    static func title(_ value: Double) -> String {
        if value >= 0.99 { return T("book4.share.all") }
        if value >= 0.74 { return T("book4.share.threeQuarters") }
        if value >= 0.49 { return T("book4.share.half") }
        return T("book4.share.quarter")
    }

    /// Faktor für die Werte beim Wechsel von `old` auf `new`.
    static func factor(from old: Double, to new: Double) -> Double {
        let base = old > 0 ? old : 1
        guard new > 0 else { return 1 }
        return new / base
    }

    static func apply(_ share: Double, to meal: Meal) {
        let change: Double = ServedShare.factor(from: meal.servedShare, to: share)
        if abs(change - 1) > 0.0001 { meal.scaleAmount(by: change) }
        meal.servedShare = share
    }
}

@MainActor
enum Booking {
    /// Wie mit einer Tagessumme am Zieltag umgegangen wird (Konfliktfall V2).
    enum Resolution: Equatable {
        case none
        /// „Summe durch einzelne Einträge ersetzen“: Summe wird entfernt, Eintrag gebucht, Stand „teilweise“.
        case replaceSummary
    }

    /// Bucht `meals` genau einmal nach dem Buchungsvertrag: Tag, Platz und Uhrzeit aus dem Entwurf, Teller als eine
    /// Mahlzeit gruppiert, erledigt eine Planposition, löst die Konfliktfälle und legt ein „Rückgängig“ für alles an.
    @discardableResult
    static func commit(_ meals: [Meal], day: Date, slotID: String, date: Date, planItemID: UUID? = nil, planDay: Date? = nil,
                       asPlate: Bool = false, resolution: Resolution = .none, context: ModelContext,
                       slots: [MealSlotDef] = MealSlots.load(), defaults: UserDefaults = .standard,
                       calendar: Calendar = .app, registerUndo: Bool = true) -> [Meal] {
        guard !meals.isEmpty else { return [] }
        let all = (try? context.fetch(FetchDescriptor<Meal>())) ?? []
        let dayMeals = all.on(day, calendar: calendar)
        let key = DayCompleteness.dayKey(day, calendar: calendar)
        let previous = DayCompleteness.load(defaults: defaults)[key]
        var removed: [MealSnapshot] = []
        var marks: [String: Bool?] = [:]
        switch DayConflict.check(dayMeals: dayMeals) {
        case .nothingEaten:
            for meal in dayMeals where DayStatusRules.isNothingMarker(meal) {
                removed.append(MealSnapshot(meal))
                context.delete(meal)
            }
            marks.updateValue(previous, forKey: key)
            DayCompleteness.set(key: key, nil, defaults: defaults)
        case .daySummary:
            if resolution == .replaceSummary {
                for meal in dayMeals where meal.isDaySummary {
                    removed.append(MealSnapshot(meal))
                    context.delete(meal)
                }
                marks.updateValue(previous, forKey: key)
                DayCompleteness.set(key: key, nil, defaults: defaults)
            }
        case .none:
            break
        }
        let plateKey = asPlate && meals.count > 1 ? UUID().uuidString : ""
        for meal in meals {
            meal.date = date
            meal.slotID = slotID
            if !plateKey.isEmpty { meal.plateID = plateKey }
            BookingAmount.fill(meal)
            context.insert(meal)
        }
        var reopen: [MealUndo.PlanReopen] = []
        if let planItemID, let first = meals.first {
            let plans = (try? context.fetch(FetchDescriptor<PlannedMeal>())) ?? []
            if let item = plans.first(where: { $0.id == planItemID }) {
                let occurrence = calendar.startOfDay(for: planDay ?? day)
                DiaryPlanning.markDone(item, day: occurrence, mealID: first.id, calendar: calendar)
                reopen.append(MealUndo.PlanReopen(planID: item.id, dayKey: DayCompleteness.dayKey(occurrence, calendar: calendar)))
            }
        }
        try? context.save()
        if registerUndo {
            MealUndo.shared.registerBooking(meals, slotName: MealSlots.title(forID: slotID, in: slots), removed: removed,
                                            marks: marks, reopen: reopen)
        }
        DiaryFocus.shared.noteBooked(meals)
        return meals
    }
}

// MARK: - Teller (gemeinsamer Entwurf, Zeile 56)

/// Der eine Teller-Entwurf für das Blatt „Eintragen“ und „Zum Teller“ im Foto-Ergebnis. Sammelt, bucht nicht.
/// Tag und Platz werden einmal am Teller festgelegt und gelten für alle Teile. Nur im Arbeitsspeicher.
@MainActor
@Observable
final class PlateDraft {
    static let shared = PlateDraft()

    var items: [PlateItem] = []
    var collecting = false
    var day: Date?
    var slotID: String?
    /// Nach „Zum Teller“ im Foto-Ergebnis: Blatt „Eintragen“ mit offenem Teller zeigen.
    var openRequested = false

    func add(_ meal: Meal, day: Date?, slotID: String?) {
        if items.isEmpty {
            self.day = day
            self.slotID = slotID
        }
        items.append(PlateItem(meal: meal))
        collecting = true
    }

    func clear() {
        items = []
        collecting = false
        day = nil
        slotID = nil
    }
}

// MARK: - Tagebuch-Sprungziel

/// „Ansehen“ in der Leiste und „Speichern“ in `TB-EIN`: Tagebuch an diesem Tag, Eintrag hervorgehoben bzw. geöffnet.
@MainActor
@Observable
final class DiaryFocus {
    static let shared = DiaryFocus()

    /// Zuletzt gebuchte oder gespeicherte Einträge (werden einige Sekunden hervorgehoben).
    var highlighted: Set<UUID> = []
    /// Tag, auf den das Tagebuch springen soll (einmal gelesen).
    var requestedDay: Date?
    /// Eintrag, der im Tagebuch geöffnet werden soll (`TB-EIN`).
    var openEntryID: UUID?

    func noteBooked(_ meals: [Meal]) {
        highlighted = Set(meals.map(\.id))
    }

    func show(day: Date, highlight ids: [UUID]) {
        requestedDay = Calendar.app.startOfDay(for: day)
        highlighted = Set(ids)
    }

    func open(entry id: UUID, day: Date) {
        requestedDay = Calendar.app.startOfDay(for: day)
        openEntryID = id
        TabRouter.shared.requestedTab = TabRouter.diaryTab
    }
}

// MARK: - Sonderzustände (V1)

/// Ob die Kamera erlaubt ist. Abgelehnt: eigener Zustand mit „In Einstellungen erlauben“ und dem Weg zur Suche.
enum CameraGate {
    enum Access: Equatable { case allowed, notDetermined, denied }

    static var access: Access {
        #if DEBUG
        // GP-0263: Mit `-qaShutter YES` (Kern, nur Debug) braucht der Foto-Ablauf keine echte Kamera; im CI-Simulator ist
        // die Kamera sonst „abgelehnt“ und der UI-Test käme nie zum Auslöser.
        if UserDefaults.standard.bool(forKey: "qaShutter") { return .allowed }
        #endif
        switch AVCaptureDevice.authorizationStatus(for: .video) {
        case .authorized: return .allowed
        case .notDetermined: return .notDetermined
        default: return .denied
        }
    }

    /// Was beim Tipp auf den Foto-Knopf passiert.
    enum PhotoStart: Equatable {
        case open
        /// „Kamera ist aus“: In Einstellungen erlauben, Ohne Foto eintragen, Mediathek.
        case cameraOff
        /// K: Foto-Schätzungen für diesen Zeitraum genutzt; weiter von Hand. Kein Zähler, kein Modell fest verdrahtet.
        case limitReached
    }

    static func photoStart(access: Access, canEstimate: Bool) -> PhotoStart {
        if !canEstimate { return .limitReached }
        return access == .denied ? .cameraOff : .open
    }

    /// Kaufhinweis im Zustand K nur ohne Schutzfall (V1, V3).
    static func showsPurchaseHint(plan: GainPlan?) -> Bool { !Protection(plan: plan).isActive }
}

// MARK: - Als eigenes Gericht sichern (Zeile 81)

/// Teile eines Tages als Vorlage für ein eigenes Gericht. Ungeprüfte Schätzungen bleiben weg (ein Gericht soll
/// verlässliche Werte haben); „Nichts gegessen“ und Tagessummen ebenso.
enum DishFromMeals {
    static func items(_ meals: [Meal]) -> [MealItem] {
        let usable = meals.filter { !$0.isEstimate && !$0.isDaySummary }
        let ordered = usable.sorted { $0.date < $1.date }
        var out: [MealItem] = []
        for meal in ordered {
            let parts: [MealItem] = meal.items
            if parts.isEmpty {
                let grams: Double = meal.amountGrams ?? 0
                out.append(MealItem(name: meal.name, grams: grams, kcal: meal.kcal, protein: meal.protein,
                                    carbs: meal.carbs, fat: meal.fat))
            } else {
                out.append(contentsOf: parts)
            }
        }
        return out
    }
}

// MARK: - Schutz für Planzahlen

/// Kalorien von Planpositionen und die Rest-Vorschau mit Zahlen. In jedem Schutzfall nur Namen und ruhige Worte
/// (gleiche Regel wie die Summe geplanter Einträge, `Protection.showsPlannedSums`).
enum BookingProtection {
    static func showsNumbers(plan: GainPlan?) -> Bool { Protection.showsPlannedSums(plan: plan) }
}

extension Plate {
    /// Teile des Tellers als Zutaten für „Als Gericht merken“ (wie `Plate.dish`, ohne ein Gericht anzulegen).
    static func dishItems(_ items: [PlateItem]) -> [MealItem] {
        var out: [MealItem] = []
        for item in items {
            let scaled: [MealItem] = item.items.map { $0.scaled(by: item.factor) }
            if scaled.isEmpty {
                let n = item.nutrients
                out.append(MealItem(name: item.name, grams: 0, kcal: n.kcal, protein: n.protein, carbs: n.carbs, fat: n.fat))
            } else {
                out.append(contentsOf: scaled)
            }
        }
        return out
    }
}

/// Tag und Platz, mit denen das Foto-Ergebnis (`FO-ERG`) startet, wenn die Kamera aus dem Blatt „Eintragen“ oder
/// aus einem Platz im Tagebuch geöffnet wurde. Ohne Angabe gilt: heute, Platz nach der Uhrzeit (V1).
@MainActor
enum PhotoTarget {
    static var day: Date?
    static var slotID: String?
    /// Nachprüfung 28.12. (N2): Zeitpunkt der Aufnahme, wenn das Ergebnis aus einer Karte geöffnet wird; sonst gilt jetzt.
    static var captured: Date?

    static func set(day: Date?, slotID: String?, captured: Date? = nil) {
        self.captured = captured
        self.day = day
        self.slotID = slotID
    }

    /// Einmal lesen, dann leeren (der nächste Mittel-Knopf startet wieder bei heute).
    static func take() -> (day: Date?, slotID: String?) {
        let out: (day: Date?, slotID: String?) = (day, slotID)
        day = nil
        slotID = nil
        captured = nil
        return out
    }
}

/// Wort auf dem Knopf, der bucht (V1): „Auswählen“ beim Planen (bucht nie), „Ins Tagebuch eintragen“ mit Entwurf.
enum BookingLabel {
    static func confirm(_ draft: BookingDraft?, fallback: String) -> String {
        guard let draft else { return fallback }
        return draft.mode == .pick ? T("book4.pick") : T("book4.log")
    }
}
