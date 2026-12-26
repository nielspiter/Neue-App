import Foundation
import PhotoCore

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

    private static func key(_ slot: Slot, _ date: Date, calendar: Calendar = .current) -> String {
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
    static func fullDays(calendar: Calendar = .current, now: Date = .now) -> [Date] {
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
    static func week(_ all: [StainEntry], days: Int = 7, now: Date = .now, calendar: Calendar = .current) -> [(day: Date, kinds: [StainKind])] {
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
    static func previous(_ checks: [SmileCheck], now: Date = .now, calendar: Calendar = .current) -> SmileCheck? {
        let today = calendar.startOfDay(for: now)
        let start = calendar.date(byAdding: .day, value: -7, to: today) ?? today
        return TrendSet.comparable(checks).filter { $0.date >= start && $0.date < today }.max { $0.date < $1.date }
    }

    static func today(_ checks: [SmileCheck], now: Date = .now, calendar: Calendar = .current) -> SmileCheck? {
        TrendSet.comparable(checks).filter { calendar.isDate($0.date, inSameDayAs: now) }.max { $0.date < $1.date }
    }

    /// Wie viele Tage die Ansicht zeigt: sieben, bei einem Foto vor genau sieben Tagen acht. So steht jedes Foto unter seinem Tag.
    static func dayCount(since photo: Date?, now: Date = .now, calendar: Calendar = .current) -> Int {
        guard let photo else { return 7 }
        return min(max(age(of: photo, now: now, calendar: calendar) + 1, 7), 8)
    }

    /// Spalte der Ansicht mit `dayCount` Tagen; die letzte ist heute.
    static func column(of date: Date, dayCount: Int = 7, now: Date = .now, calendar: Calendar = .current) -> Int {
        min(max(dayCount - 1 - age(of: date, now: now, calendar: calendar), 0), dayCount - 1)
    }

    private static func age(of date: Date, now: Date, calendar: Calendar) -> Int {
        calendar.dateComponents([.day], from: calendar.startOfDay(for: date), to: calendar.startOfDay(for: now)).day ?? 0
    }
}

/// Pflegetipps: erst die zum eigenen Tagebuch passenden, dann die der KI, ohne Doppelungen, höchstens vier.
enum CareTips {
    static func merged(diary: [StainKind], habits: [String], ai: [String]) -> [String] {
        var kinds = diary
        for habit in habits {
            if let kind = StainKind(rawValue: habit), !kinds.contains(kind) { kinds.append(kind) }
        }
        var tips = kinds.prefix(2).map(\.tip)
        for tip in ai where !tips.contains(tip) { tips.append(tip) }
        return Array(tips.prefix(4))
    }
}

/// Zahnarzt-Kontrolle: letzter Besuch und Abstand (nur auf dem iPhone).
enum DentistPlan {
    static let lastVisitKey = "laechelcheck.dentist.last"
    static let intervalKey = "laechelcheck.dentist.months"
    static let reminderID = "laechelcheck.dentist"

    static var lastVisit: Date? {
        get { UserDefaults.standard.object(forKey: lastVisitKey) as? Date }
        set { UserDefaults.standard.set(newValue, forKey: lastVisitKey) }
    }

    /// Üblich sind zwei Kontrollen im Jahr; einstellbar 6 oder 12 Monate.
    static var intervalMonths: Int {
        get { let v = UserDefaults.standard.integer(forKey: intervalKey); return v == 0 ? 6 : v }
        set { UserDefaults.standard.set(newValue, forKey: intervalKey) }
    }

    static func nextDue(lastVisit: Date?, months: Int, calendar: Calendar = .current) -> Date? {
        guard let lastVisit else { return nil }
        return calendar.date(byAdding: .month, value: months, to: lastVisit)
    }

    static var upcoming: Date? { nextDue(lastVisit: lastVisit, months: intervalMonths) }

    /// Aus der Fragebogen-Antwort einen ungefähren letzten Besuch ableiten, wenn noch keiner eingetragen ist.
    static func seedFromAnswers(_ answers: OnboardingAnswers, now: Date = .now) {
        guard lastVisit == nil else { return }
        let months: Int?
        switch answers["dentist"] {
        case "recent": months = 3
        case "year": months = 9
        case "longer": months = 15
        default: months = nil
        }
        if let months { lastVisit = Calendar.current.date(byAdding: .month, value: -months, to: now) }
    }

    static func scheduleReminder() async {
        Reminders.cancel([reminderID])
        guard let due = upcoming, due > .now else { return }
        await Reminders.scheduleOnce(id: reminderID, at: due, title: T("reminder.dentist.title"), body: T("reminder.dentist.body"))
    }

    static func reset() {
        UserDefaults.standard.removeObject(forKey: lastVisitKey)
        UserDefaults.standard.removeObject(forKey: intervalKey)
        Reminders.cancel([reminderID])
    }
}

/// Vergleichsfoto im festen Takt: gleicher Wochentag, gleiche Uhrzeit.
enum PhotoRhythm {
    static let reminderID = "laechelcheck.photo.weekly"
    static let daysKey = "laechelcheck.photo.days"

    /// 7 (wöchentlich, während einer Aufhellung) oder 28 Tage (sonst).
    static var intervalDays: Int {
        get { let v = UserDefaults.standard.integer(forKey: daysKey); return v == 0 ? 7 : v }
        set { UserDefaults.standard.set(newValue, forKey: daysKey) }
    }

    static func nextPhoto(after last: Date?, days: Int = intervalDays, calendar: Calendar = .current) -> Date? {
        guard let last else { return nil }
        return calendar.date(byAdding: .day, value: days, to: calendar.startOfDay(for: last))
    }

    static func reset() {
        UserDefaults.standard.removeObject(forKey: daysKey)
        Reminders.cancel([reminderID])
    }

    static func schedule(after last: Date) async {
        Reminders.cancel([reminderID])
        guard let next = nextPhoto(after: last),
              let at = Calendar.current.date(bySettingHour: 10, minute: 0, second: 0, of: next) else { return }
        await Reminders.scheduleOnce(id: reminderID, at: at, title: T("reminder.photo.title"), body: T("reminder.photo.body"))
    }
}

/// Einmalige Erinnerung nach einem Foto bei falschem Licht: morgen um 10 Uhr ans Fenster.
enum WindowReminder {
    static let reminderID = "laechelcheck.photo.window"

    /// `false`, wenn Mitteilungen nicht erlaubt sind.
    static func schedule() async -> Bool {
        guard await Reminders.requestPermission() else { return false }
        await Reminders.scheduleOnce(id: reminderID, afterDays: 1, hour: 10, title: T("reminder.window.title"), body: T("reminder.photo.body"))
        return true
    }

    static func cancel() { Reminders.cancel([reminderID]) }
}

/// Laufende Aufhellung: Methode und Beginn (nur auf dem iPhone).
enum WhiteningPlan {
    static let methodKey = "laechelcheck.whitening.method"
    static let startKey = "laechelcheck.whitening.start"

    static var method: WhiteningMethod {
        get { WhiteningMethod(rawValue: UserDefaults.standard.string(forKey: methodKey) ?? "") ?? .none }
        set { UserDefaults.standard.set(newValue.rawValue, forKey: methodKey) }
    }

    static var start: Date? {
        get { UserDefaults.standard.object(forKey: startKey) as? Date }
        set { UserDefaults.standard.set(newValue, forKey: startKey) }
    }

    static func seedFromAnswers(_ answers: OnboardingAnswers, now: Date = .now) {
        guard UserDefaults.standard.string(forKey: methodKey) == nil,
              let raw = answers["whitening"], let method = WhiteningMethod(rawValue: raw) else { return }
        self.method = method
        if method != .none { start = now }
    }

    /// Bilanz seit Beginn der Aufhellung: erstes Foto ab Beginn gegen das neueste.
    static func balance(checks: [SmileCheck], since start: Date?) -> ShadeTrend? {
        guard let pair = Self.pair(checks: checks, since: start) else { return nil }
        return ShadeTrend.between(previous: pair.first.stage, previousQuality: pair.first.comparability,
                                  current: pair.last.stage, currentQuality: pair.last.comparability)
    }

    /// Die beiden Fotos der Bilanz. `nil`, solange seit Beginn keine zwei Fotos zählen.
    static func pair(checks: [SmileCheck], since start: Date?) -> (first: SmileCheck, last: SmileCheck)? {
        guard let start else { return nil }
        let sorted = TrendSet.comparable(checks)
            .filter { $0.date >= Calendar.current.startOfDay(for: start) }.sorted { $0.date < $1.date }
        guard let first = sorted.first, let last = sorted.last, first.id != last.id else { return nil }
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
                check.date.formatted(date: .numeric, time: .omitted),
                "\(check.stage)",
                "\(check.lowStage)-\(check.highStage)",
                T("comparability.\(check.comparabilityRaw)"),
                T(check.countsInTrend ? "export.inTrend.yes" : "export.inTrend.no")
            ].joined(separator: ";")
        }
        return ([header] + rows).joined(separator: "\n")
    }
}
