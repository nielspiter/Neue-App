import CoreTransferable
import Foundation
import PhotoCore
import SwiftData
import UniformTypeIdentifiers

/// Putz-Protokoll morgens und abends (nur auf dem iPhone, UserDefaults).
enum BrushLog {
    enum Slot: String, CaseIterable, Identifiable {
        case morning, evening
        var id: String { rawValue }
        var title: String { T("brush.\(rawValue)") }
        var symbol: String { self == .morning ? "sun.max.fill" : "moon.stars.fill" }
        var reminderHour: Int { self == .morning ? 7 : 21 }
    }

    static let storageKey = "laechelcheck.brush"
    static let remindersKey = "laechelcheck.brush.reminders"
    static let reminderIDs = ["laechelcheck.brush.morning", "laechelcheck.brush.evening"]

    private static func key(_ slot: Slot, _ date: Date, calendar: Calendar = TextLanguage.calendar) -> String {
        let parts = calendar.dateComponents([.year, .month, .day], from: date)
        return String(format: "%04d-%02d-%02d-%@", parts.year ?? 0, parts.month ?? 0, parts.day ?? 0, slot.rawValue)
    }

    static var entries: Set<String> {
        Set(UserDefaults.standard.stringArray(forKey: storageKey) ?? [])
    }

    static func isDone(_ slot: Slot, on date: Date = .now) -> Bool {
        entries.contains(key(slot, date))
    }

    static func toggle(_ slot: Slot, on date: Date = .now) {
        var all = entries
        let k = key(slot, date)
        if all.contains(k) { all.remove(k) } else { all.insert(k) }
        // nur die letzten 400 Einträge behalten
        UserDefaults.standard.set(Array(all.sorted().suffix(400)), forKey: storageKey)
    }

    /// Tage, an denen morgens und abends geputzt wurde.
    static func fullDays(calendar: Calendar = TextLanguage.calendar, now: Date = .now) -> [Date] {
        (0..<120).compactMap { offset -> Date? in
            guard let day = calendar.date(byAdding: .day, value: -offset, to: now) else { return nil }
            return Slot.allCases.allSatisfy({ entries.contains(key($0, day, calendar: calendar)) }) ? day : nil
        }
    }

    static var streak: (current: Int, best: Int) { Streaks.compute(dates: fullDays()) }

    static func reset() { UserDefaults.standard.removeObject(forKey: storageKey) }
}

/// Grobe Färbe-Last der letzten sieben Tage aus dem Tagebuch. Auf dem iPhone gerechnet, keine Messung.
enum StainLoad {
    enum Level: Int { case low, medium, high }

    static func entries(_ all: [StainEntry], days: Int = 7, now: Date = .now) -> [StainEntry] {
        // Ganze Kalendertage: heute und die Tage davor. Sonst zählte der Anfang eines achten Tages mit.
        let today = Calendar.current.startOfDay(for: now)
        let start = Calendar.current.date(byAdding: .day, value: 1 - days, to: today) ?? today
        return all.filter { $0.date >= start && $0.date <= now }
    }

    static func points(_ all: [StainEntry], now: Date = .now) -> Int {
        entries(all, now: now).reduce(0) { $0 + $1.kind.weight }
    }

    /// Bis 10 Punkte pro Woche niedrig (etwa ein Kaffee jeden zweiten Tag), bis 25 mittel, darüber hoch.
    static func level(points: Int) -> Level {
        switch points {
        case ..<11: return .low
        case 11...25: return .medium
        default: return .high
        }
    }

    /// Häufigste Färber der Woche, nach Last sortiert.
    static func topKinds(_ all: [StainEntry], now: Date = .now, limit: Int = 2) -> [StainKind] {
        var load: [StainKind: Int] = [:]
        for entry in entries(all, now: now) { load[entry.kind, default: 0] += entry.kind.weight }
        return load.sorted { $0.value == $1.value ? $0.key.rawValue < $1.key.rawValue : $0.value > $1.value }
            .prefix(limit).map(\.key)
    }

    /// Die letzten sieben Tage (oder `days`), heute zuletzt, je Tag die Einträge in der Reihenfolge des Eintragens.
    static func week(_ all: [StainEntry], days: Int = 7, now: Date = .now, calendar: Calendar = TextLanguage.calendar) -> [(day: Date, kinds: [StainKind])] {
        (0..<days).reversed().compactMap { offset in
            guard let day = calendar.date(byAdding: .day, value: -offset, to: calendar.startOfDay(for: now)) else { return nil }
            let kinds = all.filter { calendar.isDate($0.date, inSameDayAs: day) && $0.date <= now }.sorted { $0.date < $1.date }.map(\.kind)
            return (day, kinds)
        }
    }

    /// Wie oft jeder Färber in der Woche vorkam, häufigste zuerst.
    static func weekCounts(_ all: [StainEntry], now: Date = .now) -> [(kind: StainKind, count: Int)] {
        counts(entries(all, now: now))
    }

    static func counts(_ entries: [StainEntry]) -> [(kind: StainKind, count: Int)] {
        let kinds = entries.map(\.kind)
        let counted = StainKind.allCases.map { kind in (kind: kind, count: kinds.filter { $0 == kind }.count) }
        // Gleich oft: Reihenfolge der Liste (stabil, denn sie wird nur nach Zahl verglichen).
        return counted.enumerated().filter { $0.element.count > 0 }
            .sorted { $0.element.count == $1.element.count ? $0.offset < $1.offset : $0.element.count > $1.element.count }
            .map(\.element)
    }

    static func count(_ kind: StainKind, in all: [StainEntry], on day: Date = .now) -> Int {
        all.filter { $0.kind == kind && Calendar.current.isDate($0.date, inSameDayAs: day) }.count
    }
}

/// Die Fototage im Tagebuch. Nur vergleichbare Fotos, denn nur zwischen ihnen lässt sich etwas ablesen.
enum DiaryPhotos {
    /// Das letzte Foto vor heute, wenn es höchstens sieben Tage her ist (sonst reicht die Wochenansicht nicht bis dahin).
    static func previous(_ checks: [SmileCheck], now: Date = .now, calendar: Calendar = TextLanguage.calendar) -> SmileCheck? {
        let today = calendar.startOfDay(for: now)
        let start = calendar.date(byAdding: .day, value: -7, to: today) ?? today
        return TrendSet.comparable(checks).filter { $0.date >= start && $0.date < today }.max { $0.date < $1.date }
    }

    static func today(_ checks: [SmileCheck], now: Date = .now, calendar: Calendar = TextLanguage.calendar) -> SmileCheck? {
        TrendSet.comparable(checks).filter { calendar.isDate($0.date, inSameDayAs: now) }.max { $0.date < $1.date }
    }

    /// Wie viele Tage die Ansicht zeigt: sieben, bei einem Foto vor genau sieben Tagen acht. So steht jedes Foto unter seinem Tag.
    static func dayCount(since photo: Date?, now: Date = .now, calendar: Calendar = TextLanguage.calendar) -> Int {
        guard let photo else { return 7 }
        return min(max(age(of: photo, now: now, calendar: calendar) + 1, 7), 8)
    }

    /// Spalte der Ansicht mit `dayCount` Tagen; die letzte ist heute.
    static func column(of date: Date, dayCount: Int = 7, now: Date = .now, calendar: Calendar = TextLanguage.calendar) -> Int {
        min(max(dayCount - 1 - age(of: date, now: now, calendar: calendar), 0), dayCount - 1)
    }

    private static func age(of date: Date, now: Date, calendar: Calendar) -> Int {
        // Von Mittag zu Mittag: Wird die Uhr um Mitternacht umgestellt (Kairo), beginnt ein Tag erst um 1 Uhr und zählte sonst nicht voll.
        func noon(_ value: Date) -> Date { calendar.date(bySettingHour: 12, minute: 0, second: 0, of: value) ?? value }
        return calendar.dateComponents([.day], from: noon(date), to: noon(now)).day ?? 0
    }
}

/// Pflegetipps: erst die zum eigenen Tagebuch passenden, dann die der KI, ohne Doppelungen, höchstens drei.
enum CareTips {
    static func merged(diary: [StainKind], habits: [String], ai: [String]) -> [String] {
        var kinds = diary
        for habit in habits {
            if let kind = StainKind(rawValue: habit), !kinds.contains(kind) { kinds.append(kind) }
        }
        var tips = kinds.prefix(2).map(\.tip)
        for tip in ai where !tips.contains(tip) { tips.append(tip) }
        return Array(tips.prefix(3))
    }
}

/// Die Antwort auf die erste Frage im Ergebnis: das Ziel und was dieses Foto dafür bedeutet. `nil` ohne Antwort.
@MainActor
enum GoalNote {
    static func key(_ answers: OnboardingAnswers) -> String? {
        guard let goal = answers["goal"], GoalView.goals.contains(goal) else { return nil }
        // Unter 18 fällt „Aufhellung verfolgen“ weg: dann wie „Einfach wissen“.
        if goal == "whitening", !Adult.isAdult(answers) { return "curious" }
        return goal
    }

    static func make(_ answers: OnboardingAnswers) -> (title: String, detail: String)? {
        guard let key = key(answers) else { return nil }
        return (T("result.goal", ProfileScreen.goalText(answers)), T("result.goal.\(key)"))
    }
}

/// Mitteilungen des iPhones. Austauschbar, damit die Tests sehen, was wirklich geplant wird.
struct ReminderDesk {
    var ask: () async -> Bool
    var isAllowed: () async -> Bool
    var add: (_ id: String, _ date: Date, _ title: String, _ body: String) async -> Void
    var cancel: ([String]) -> Void
    /// Ausdrücklich abgelehnt: Dann sagt es die Seite, die eine Erinnerung zusagt.
    var isDenied: () async -> Bool = { await Reminders.promise() == .none }

    static let live = ReminderDesk(
        ask: { await Reminders.requestPermission() },
        isAllowed: { await Reminders.isAuthorized() },
        add: { id, date, title, body in await Reminders.scheduleOnce(id: id, at: date, title: title, body: body) },
        cancel: { Reminders.cancel($0) }
    )
    static var current = live

    static let hour = 10

    static func atTen(_ day: Date, calendar: Calendar) -> Date {
        calendar.date(bySettingHour: hour, minute: 0, second: 0, of: day) ?? day
    }

    static func tomorrowAtTen(_ now: Date, calendar: Calendar) -> Date {
        atTen(calendar.date(byAdding: .day, value: 1, to: now) ?? now, calendar: calendar)
    }
}

/// Zahnarzt-Kontrolle: letzter Besuch und Abstand (nur auf dem iPhone).
enum DentistPlan {
    static let lastVisitKey = "laechelcheck.dentist.last"
    static let intervalKey = "laechelcheck.dentist.months"
    /// Der letzte Besuch ist nur aus der Fragebogen-Antwort geschätzt.
    static let estimateKey = "laechelcheck.dentist.estimate"
    /// Für welche fällige Kontrolle schon eine Mitteilung geplant ist und wann sie kommt.
    static let plannedDueKey = "laechelcheck.dentist.planned.due"
    static let plannedAtKey = "laechelcheck.dentist.planned.at"
    static let reminderID = "laechelcheck.dentist"

    static var lastVisit: Date? {
        get { UserDefaults.standard.object(forKey: lastVisitKey) as? Date }
        set { UserDefaults.standard.set(newValue, forKey: lastVisitKey) }
    }

    static var isEstimate: Bool {
        get { lastVisit != nil && UserDefaults.standard.bool(forKey: estimateKey) }
        set { UserDefaults.standard.set(newValue, forKey: estimateKey) }
    }

    /// Üblich sind zwei Kontrollen im Jahr; einstellbar 6 oder 12 Monate.
    static var intervalMonths: Int {
        get { let v = UserDefaults.standard.integer(forKey: intervalKey); return v == 0 ? 6 : v }
        set { UserDefaults.standard.set(newValue, forKey: intervalKey) }
    }

    static func nextDue(lastVisit: Date?, months: Int, calendar: Calendar = TextLanguage.calendar) -> Date? {
        guard let lastVisit else { return nil }
        return calendar.date(byAdding: .month, value: months, to: lastVisit)
    }

    /// Fällig ist die Kontrolle den ganzen Tag, nicht erst ab der Uhrzeit, zu der der letzte Besuch eingetragen wurde: Die Mitteilung kommt um 10 Uhr.
    static func isDue(_ due: Date, now: Date = .now, calendar: Calendar = TextLanguage.calendar) -> Bool {
        calendar.startOfDay(for: due) <= now
    }

    static var upcoming: Date? { nextDue(lastVisit: lastVisit, months: intervalMonths) }

    /// „März 2027“, geschätzt „ca. März 2027“.
    static func monthText(_ due: Date, isEstimate: Bool) -> String {
        let month = due.formatted(Day.style(.dateTime.month(.wide).year()))
        return isEstimate ? T("dentist.approx", month) : month
    }

    /// Zu welcher Antwort des Fragebogens ein Datum passt.
    static func answer(for visit: Date, now: Date = .now, calendar: Calendar = TextLanguage.calendar) -> String {
        let months = calendar.dateComponents([.month], from: visit, to: now).month ?? 0
        return months < 6 ? "recent" : (months < 12 ? "year" : "longer")
    }

    /// Nach dem ersten gesicherten Foto bietet „Heute“ an, den letzten Termin einzutragen. Ab dem zweiten Foto steht das nur noch im Profil.
    static func isOffered(photos: Int) -> Bool { lastVisit == nil && photos == 1 }

    /// Bis Dezember 2026 fragte der Fragebogen nach dem Zahnarzt: Aus der alten Antwort einen ungefähren letzten Besuch ableiten.
    /// Ohne Antwort bleibt alles, wie es ist. Ein selbst eingetragenes Datum bleibt, solange die
    /// Antwort dazu passt; sonst gilt die neue Antwort, wieder als Schätzung.
    static func seedFromAnswers(_ answers: OnboardingAnswers, now: Date = .now) {
        guard answers["dentist"] != nil else { return }
        let months: Int?
        switch answers["dentist"] {
        case "recent": months = 3
        case "year": months = 9
        case "longer": months = 15
        default: months = nil
        }
        guard let months else {
            if isEstimate { lastVisit = nil; isEstimate = false }
            return
        }
        if let lastVisit, answer(for: lastVisit, now: now) == answers["dentist"] { return }
        lastVisit = Calendar.current.date(byAdding: .month, value: -months, to: now)
        isEstimate = true
    }

    /// Eine Mitteilung je fälliger Kontrolle: am Tag selbst um 10 Uhr, ist sie schon fällig, morgen um 10 Uhr. `nil`, wenn sie
    /// für diese Kontrolle schon gekommen ist.
    static func reminderDate(due: Date, planned: (due: Date, at: Date)?, now: Date = .now, calendar: Calendar = TextLanguage.calendar) -> Date? {
        if let planned, planned.due == due { return planned.at > now ? planned.at : nil }
        let day = ReminderDesk.atTen(due, calendar: calendar)
        return day > now ? day : ReminderDesk.tomorrowAtTen(now, calendar: calendar)
    }

    private static var planned: (due: Date, at: Date)? {
        guard let due = UserDefaults.standard.object(forKey: plannedDueKey) as? Date,
              let at = UserDefaults.standard.object(forKey: plannedAtKey) as? Date else { return nil }
        return (due, at)
    }

    /// Plant die Erinnerung passend zum gespeicherten Stand. `false`, wenn Mitteilungen nicht erlaubt sind.
    @discardableResult
    static func scheduleReminder(asks: Bool, now: Date = .now) async -> Bool {
        let desk = ReminderDesk.current
        guard let due = upcoming else {
            desk.cancel([reminderID])
            return true
        }
        guard await (asks ? desk.ask() : desk.isAllowed()) else { return false }
        desk.cancel([reminderID])
        guard let at = reminderDate(due: due, planned: planned, now: now) else { return true }
        UserDefaults.standard.set(due, forKey: plannedDueKey)
        UserDefaults.standard.set(at, forKey: plannedAtKey)
        await desk.add(reminderID, at, T("reminder.dentist.title"), T(isEstimate ? "reminder.dentist.body.approx" : "reminder.dentist.body"))
        return true
    }

    static func reset() {
        for key in [lastVisitKey, intervalKey, estimateKey, plannedDueKey, plannedAtKey] { UserDefaults.standard.removeObject(forKey: key) }
        ReminderDesk.current.cancel([reminderID])
    }
}

/// Vergleichsfoto im festen Takt. Hier entstehen alle Mitteilungen dazu, immer aus dem letzten Foto, das zählt, und dem Takt.
enum PhotoRhythm {
    static let reminderID = "laechelcheck.photo.weekly"
    static let daysKey = "laechelcheck.photo.days"
    static let customKey = "laechelcheck.photo.days.custom"
    /// Beginn der geplanten Reihe und wofür sie gilt (letztes Foto, Takt). Bleibt über Neustarts gleich.
    static let seriesKey = "laechelcheck.photo.series"
    /// So viele Termine stehen im Voraus fest: Wer eine Mitteilung übergeht, bekommt im selben Takt die nächste.
    static let ahead = 6
    static var reminderIDs: [String] { [reminderID] + (1..<ahead).map { "\(reminderID).\($0)" } }

    /// 7 (wöchentlich, während einer Aufhellung) oder 28 Tage (sonst).
    static var intervalDays: Int {
        get { let v = UserDefaults.standard.integer(forKey: daysKey); return v == 0 ? 7 : v }
        set { UserDefaults.standard.set(newValue, forKey: daysKey) }
    }

    /// Selbst gewählter Takt: Fragebogen und Aufhellung ändern ihn nicht mehr.
    static func choose(_ days: Int) {
        intervalDays = days
        UserDefaults.standard.set(true, forKey: customKey)
    }

    static func applyDefault(for method: WhiteningMethod) {
        guard !UserDefaults.standard.bool(forKey: customKey) else { return }
        intervalDays = method == .none ? 28 : 7
    }

    static func nextPhoto(after last: Date?, days: Int = intervalDays, calendar: Calendar = TextLanguage.calendar) -> Date? {
        guard let last else { return nil }
        return calendar.date(byAdding: .day, value: days, to: calendar.startOfDay(for: last))
    }

    /// Reihe der Mitteilungen: Beginn, dazu das Foto und der Takt, für die sie gilt.
    struct Series: Codable, Equatable {
        var start: Date
        var last: Date?
        var days: Int

        func fits(last other: Date?, days: Int) -> Bool {
            guard self.days == days else { return false }
            switch (last, other) {
            case (nil, nil): return true
            case (let mine?, let other?): return abs(mine.timeIntervalSince(other)) < 1
            default: return false
            }
        }
    }

    /// Die geplante Reihe gilt weiter, solange Foto und Takt gleich bleiben: Ein Neustart verschiebt nichts. Eine neue beginnt am
    /// Termin; ist der schon vorbei oder zählt noch kein Foto, wird genau einmal morgen um 10 Uhr nachgeholt, danach im Takt.
    static func series(last: Date?, days: Int = intervalDays, planned: Series? = nil, now: Date = .now, calendar: Calendar = TextLanguage.calendar) -> Series {
        if let planned, planned.fits(last: last, days: days) { return planned }
        let due = nextPhoto(after: last, days: days, calendar: calendar).map { ReminderDesk.atTen($0, calendar: calendar) }
        return Series(start: due.flatMap { $0 > now ? $0 : nil } ?? ReminderDesk.tomorrowAtTen(now, calendar: calendar), last: last, days: days)
    }

    /// Die nächsten Mitteilungen. `last` ist das letzte Foto, das zählt. `window` ist der Tag, an dem schon „Jetzt ans Fenster“ kommt.
    static func reminderDates(last: Date?, hasPhotos: Bool, days: Int = intervalDays, planned: Series? = nil, window: Date? = nil,
                              now: Date = .now, calendar: Calendar = TextLanguage.calendar) -> [Date] {
        guard hasPhotos, days > 0 else { return [] }
        let start = series(last: last, days: days, planned: planned, now: now, calendar: calendar).start
        let gone = max(0, (calendar.dateComponents([.day], from: start, to: now).day ?? 0) / days)
        return (gone...(gone + ahead)).compactMap { calendar.date(byAdding: .day, value: $0 * days, to: start) }
            .map { ReminderDesk.atTen($0, calendar: calendar) }
            .filter { $0 > now }.prefix(ahead)
            .filter { date in window.map { !calendar.isDate($0, inSameDayAs: date) } ?? true }
    }

    private static var planned: Series? {
        get { UserDefaults.standard.data(forKey: seriesKey).flatMap { try? JSONDecoder().decode(Series.self, from: $0) } }
        set { UserDefaults.standard.set(newValue.flatMap { try? JSONEncoder().encode($0) }, forKey: seriesKey) }
    }

    static func reset() {
        UserDefaults.standard.removeObject(forKey: daysKey)
        UserDefaults.standard.removeObject(forKey: customKey)
        planned = nil
        ReminderDesk.current.cancel(reminderIDs)
    }

    /// `false`, wenn Mitteilungen nicht erlaubt sind.
    @discardableResult
    static func schedule(last: Date?, hasPhotos: Bool, asks: Bool, now: Date = .now) async -> Bool {
        let desk = ReminderDesk.current
        guard hasPhotos else {
            planned = nil
            desk.cancel(reminderIDs)
            return true
        }
        guard await (asks ? desk.ask() : desk.isAllowed()) else { return false }
        let current = series(last: last, planned: planned, now: now)
        let dates = reminderDates(last: last, hasPhotos: hasPhotos, planned: current, window: WindowReminder.day(now: now), now: now)
        planned = current
        desk.cancel(reminderIDs)
        for (id, date) in zip(reminderIDs, dates) { await desk.add(id, date, T("reminder.photo.title"), T("reminder.photo.body")) }
        return true
    }

    @MainActor private static var running: Task<Void, Never>?

    /// Nach jedem Schritt, der den Termin ändert: Sichern, Löschen, Takt, Methode, Alles löschen, App-Start. Plant immer aus dem
    /// Bestand, die Aufrufe laufen nacheinander.
    @MainActor @discardableResult
    static func replan(_ context: ModelContext, asks: Bool = false, now: Date = .now) -> Task<Void, Never> {
        let checks = (try? context.fetch(FetchDescriptor<SmileCheck>())) ?? []
        let last = TrendSet.comparable(checks).map(\.date).max()
        let hasPhotos = !checks.isEmpty
        let before = running
        let task = Task { @MainActor in
            await before?.value
            await schedule(last: last, hasPhotos: hasPhotos, asks: asks, now: now)
            await DentistPlan.scheduleReminder(asks: asks, now: now)
        }
        running = task
        return task
    }
}

/// Einmalige Erinnerung nach einem Foto bei falschem Licht: morgen um 10 Uhr ans Fenster.
enum WindowReminder {
    static let reminderID = "laechelcheck.photo.window"
    static let dayKey = "laechelcheck.photo.window.day"

    /// Wann sie kommt, solange das noch bevorsteht.
    static func day(now: Date = .now) -> Date? {
        (UserDefaults.standard.object(forKey: dayKey) as? Date).flatMap { $0 > now ? $0 : nil }
    }

    /// `false`, wenn Mitteilungen nicht erlaubt sind.
    static func schedule(now: Date = .now) async -> Bool {
        let desk = ReminderDesk.current
        guard await desk.ask() else { return false }
        let date = ReminderDesk.tomorrowAtTen(now, calendar: .current)
        UserDefaults.standard.set(date, forKey: dayKey)
        await desk.add(reminderID, date, T("reminder.window.title"), T("reminder.photo.body"))
        return true
    }

    static func cancel() {
        UserDefaults.standard.removeObject(forKey: dayKey)
        ReminderDesk.current.cancel([reminderID])
    }
}

/// Kronen, Füllungen oder Verblendungen vorn, wie unter „Ergänzen“ eingetragen. Bleibt auf dem iPhone und steht bei
/// jedem weiteren Ergebnis; mitgeschickt wird die Angabe nur, wenn man dort darauf tippt.
enum Restorations {
    static let key = "laechelcheck.restorations"

    static var note: String {
        get { UserDefaults.standard.string(forKey: key) ?? "" }
        set { UserDefaults.standard.set(String(newValue.trimmingCharacters(in: .whitespacesAndNewlines).prefix(120)), forKey: key) }
    }

    /// „Deine Angabe: Krone oben links. Füllungen, Kronen und Veneers hellen nicht auf.“
    static var line: String {
        note.isEmpty ? T("whitening.restorations") : T("restorations.yours", note) + " " + T("whitening.restorations")
    }

    static func reset() { UserDefaults.standard.removeObject(forKey: key) }
}

/// Aufhellen begleitet die App erst ab 18. Bekannt ist nur das Geburtsjahr, darum zählt erst das Jahr nach dem 18. Geburtstag;
/// ohne Angabe gilt: nicht volljährig.
enum Adult {
    static func isAdult(_ answers: OnboardingAnswers, now: Date = .now) -> Bool {
        guard let year = answers.int("birthYear") else { return false }
        return AgeGate.age(birthYear: year, now: now) > 18
    }
}

/// Gelöschter Tagebuch-Eintrag, der an seine alte Stelle zurück kann.
struct DiaryUndo: Equatable {
    let kind: StainKind
    let date: Date

    /// `false`: nicht gesichert, dann bleibt „Rückgängig“ stehen.
    @MainActor @discardableResult
    func restore(in context: ModelContext, by write: ((ModelContext) throws -> Void)? = nil) -> Bool {
        context.insert(StainEntry(kind: kind, date: date))
        return write == nil ? context.sichernOderMelden() : context.sichern(write)
    }
}

/// „Keine Aufhellung“ gewählt: Methode und Beginn von davor, damit der Beginn nicht verloren geht.
struct WhiteningUndo: Equatable {
    let method: WhiteningMethod
    let start: Date

    func restore() {
        WhiteningPlan.method = method
        WhiteningPlan.start = start
    }
}

/// Laufende Aufhellung: Methode und Beginn (nur auf dem iPhone).
enum WhiteningPlan {
    static let methodKey = "laechelcheck.whitening.method"
    static let startKey = "laechelcheck.whitening.start"

    static var method: WhiteningMethod {
        get {
            guard isAllowed else { return .none }
            return WhiteningMethod(rawValue: UserDefaults.standard.string(forKey: methodKey) ?? "") ?? .none
        }
        set { UserDefaults.standard.set(newValue.rawValue, forKey: methodKey) }
    }

    static var start: Date? {
        get { isAllowed ? UserDefaults.standard.object(forKey: startKey) as? Date : nil }
        set { UserDefaults.standard.set(newValue, forKey: startKey) }
    }

    /// Unter 18 keine Erwartung, kein Takt, keine Bilanz: nur der Verweis auf die Praxis.
    static var isAllowed: Bool { Adult.isAdult(OnboardingStore.load()) }

    /// Was an einem Tag lief. Ein älteres Foto von vor dem Beginn trägt keine Aufhellung.
    static func method(on date: Date, calendar: Calendar = TextLanguage.calendar) -> WhiteningMethod {
        guard let start, date < calendar.startOfDay(for: start) else { return method }
        return .none
    }

    /// Im Plan geht es ums Aufhellen: eine Methode ist gewählt oder das Ziel heißt „Aufhellung verfolgen“. Nur ab 18.
    static func needsCare(_ answers: OnboardingAnswers) -> Bool {
        let method = answers["whitening"].flatMap(WhiteningMethod.init(rawValue:)) ?? .none
        return Adult.isAdult(answers) && (method != .none || answers["goal"] == "whitening")
    }

    /// Das Ziel „Aufhellung verfolgen“ fällt nach dem Geburtsjahr weg: Das sagt der Fragebogen sofort.
    static func losesGoal(_ answers: OnboardingAnswers) -> Bool {
        answers["goal"] == "whitening" && answers.int("birthYear") != nil && !Adult.isAdult(answers)
    }

    /// Übernimmt die Antwort, auch beim zweiten Mal. Dieselbe Methode behält ihren Beginn.
    static func seedFromAnswers(_ answers: OnboardingAnswers, now: Date = .now) {
        let answered = answers["whitening"].flatMap(WhiteningMethod.init(rawValue:))
        guard Adult.isAdult(answers, now: now) else { return choose(.none, now: now) }
        if let answered { choose(answered, now: now) }
    }

    /// Eine andere Methode beginnt heute, außer der Nutzer behält den Beginn (`keepsStart`). Sonst bekäme sie die Zeit der alten gutgeschrieben.
    static func choose(_ value: WhiteningMethod, keepsStart: Bool = false, now: Date = .now) {
        let old = method
        method = value
        if value == .none {
            start = nil
        } else if UserDefaults.standard.object(forKey: startKey) == nil || (old != value && !keepsStart) {
            start = now
        }
    }

    /// Bilanz seit Beginn der Aufhellung: Mittel gegen Mittel, am Anfang die letzten beiden Fotos von davor. Dafür braucht es vier
    /// zählende Fotos, davon zwei seit dem Beginn; vorher ist es zu früh.
    static func balance(checks: [SmileCheck], since start: Date?) -> ShadeTrend? {
        guard let start, Self.pair(checks: checks, since: start) != nil else { return nil }
        let sorted = TrendSet.comparable(checks).sorted { $0.date < $1.date }
        let day = Calendar.current.startOfDay(for: start)
        let after = sorted.filter { $0.date >= day }
        let series = sorted.filter { $0.date < day }.suffix(2) + after
        let missing = max(ShadeTrend.photosForMeans - series.count, 2 - after.count)
        guard missing <= 0 else { return .tooEarly(missing) }
        return ShadeTrend.overall(series.map(\.reading), keepsStart: true)
    }

    /// Ausgangsfoto: das letzte, das vor dem ersten Tag der Aufhellung zählt; fehlt es, das erste danach.
    static func baseline(checks: [SmileCheck], since start: Date) -> SmileCheck? {
        let sorted = TrendSet.comparable(checks).sorted { $0.date < $1.date }
        let day = Calendar.current.startOfDay(for: start)
        return sorted.last { $0.date < day } ?? sorted.first
    }

    /// Die beiden Fotos der Bilanz. `nil`, solange seit dem Beginn kein zweites Foto zählt.
    static func pair(checks: [SmileCheck], since start: Date?) -> (first: SmileCheck, last: SmileCheck)? {
        guard let start, let first = baseline(checks: checks, since: start) else { return nil }
        let day = Calendar.current.startOfDay(for: start)
        guard let last = TrendSet.comparable(checks).filter({ $0.date >= day }).max(by: { $0.date < $1.date }),
              first.id != last.id else { return nil }
        return (first, last)
    }

    static func reset() {
        UserDefaults.standard.removeObject(forKey: methodKey)
        UserDefaults.standard.removeObject(forKey: startKey)
    }
}

/// Verlauf als Text (CSV) zum Teilen. Immer frei, auch ohne Abo.
enum HistoryExport {
    static func csv(_ checks: [SmileCheck]) -> String {
        let header = T("export.header")
        let rows = checks.sorted { $0.date < $1.date }.map { check in
            [
                check.date.inTextLanguage(date: .numeric),
                "\(check.stage)",
                // Mit einfachem Bindestrich macht Excel aus „3-5“ den 3. Mai.
                "\(check.lowStage)–\(check.highStage)",
                T("comparability.\(check.comparabilityRaw)"),
                T(check.countsInTrend ? "export.inTrend.yes" : "export.inTrend.no")
            ].joined(separator: ";")
        }
        return ([header] + rows).joined(separator: "\n")
    }
}

/// Der Verlauf als Datei. Als bloßer Text geteilt, käme eine Textdatei an, die Excel nicht als Tabelle öffnet.
struct HistoryTable: Transferable {
    static let fileName = "Laechelcheck.csv"
    let csv: String

    /// Mit UTF-8-Kennung am Anfang: Ohne sie zeigt Excel Umlaute als Zeichensalat.
    var data: Data { Data(("\u{FEFF}" + TableRegion.adapted(csv)).utf8) }

    static var transferRepresentation: some TransferRepresentation {
        DataRepresentation(exportedContentType: .commaSeparatedText) { table in table.data }
            .suggestedFileName(fileName)
    }
}
