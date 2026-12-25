import Foundation
import SwiftData

/// Lesen und Schreiben des Tagebuchs (SwiftData, nur auf dem Gerät).
@MainActor
enum Diary {
    static func all(_ context: ModelContext) -> [DayLog] {
        (try? context.fetch(FetchDescriptor<DayLog>(sortBy: [SortDescriptor(\.day)]))) ?? []
    }

    static func log(for day: Date, in context: ModelContext) -> DayLog? {
        let d = CycleMath.day(day)
        let next = CycleMath.add(1, to: d)
        var fd = FetchDescriptor<DayLog>(predicate: #Predicate { $0.day >= d && $0.day < next })
        fd.fetchLimit = 1
        return (try? context.fetch(fd))?.first
    }

    /// Eintrag des Tages holen oder anlegen (ein Eintrag je Tag, auch bei Doppeltipp).
    static func ensureLog(for day: Date, in context: ModelContext) -> DayLog {
        if let existing = log(for: day, in: context) { return existing }
        let new = DayLog(day: day)
        context.insert(new)
        return new
    }

    static func periodSpans(_ logs: [DayLog]) -> [PeriodSpan] {
        CycleMath.spans(fromDays: Set(logs.filter(\.isPeriod).map(\.day)))
    }

    /// Einträge nach einem Wechsel der Zeitzone wieder auf Mitternacht ihres Kalendertags stellen (und alten Einträgen
    /// die feste Tageszahl geben). Sonst rutschten sie auf den Vortag.
    static func realign(in context: ModelContext) {
        var changed = false
        for log in all(context) {
            if log.dayKey == 0 {
                log.dayKey = CycleMath.key(log.day)
                changed = true
            }
            if let day = CycleMath.date(key: log.dayKey), day != log.day {
                log.day = day
                changed = true
            }
        }
        if changed { try? context.save() }
    }

    /// Letzter Tag mit „Pille genommen“ oder „Pille vergessen“.
    static func lastPill(_ logs: [DayLog]) -> Date? {
        logs.filter { $0.symptoms.contains(.pillTaken) || $0.symptoms.contains(.pillMissed) }.map(\.day).max()
    }

    /// „Periode hat begonnen“ bzw. „dauert noch an“: nur den Tag als Periodentag eintragen. Die Stärke bleibt offen,
    /// bis die Nutzerin sie selbst wählt.
    @discardableResult
    static func startPeriod(on day: Date, in context: ModelContext) -> StartUndo {
        let existing = log(for: day, in: context)
        var undo = StartUndo(day: CycleMath.day(day), existed: existing != nil, wasPeriod: existing?.isPeriod ?? false,
                             flowRaw: existing?.flowRaw ?? "", declinedRaw: existing?.declinedRaw)
        let entry = existing ?? ensureLog(for: day, in: context)
        entry.isPeriod = true
        if entry.flow == .spotting { entry.flow = nil }
        var declined = entry.declined
        declined.remove(.flow)
        entry.declined = declined
        try? context.save()
        // Schließt der Tag an eine beendete Periode an, läuft sie wieder.
        if let span = periodSpans(all(context)).last(where: { $0.contains(day) }), endedFlag(span.start) {
            reopenPeriod(startedOn: span.start)
            undo.reopened = span.start
        }
        return undo
    }

    /// Zustand des Tages vor „Periode hat heute begonnen“ (für „Rückgängig“, das den ganzen Tag bleibt).
    struct StartUndo: Equatable, Codable {
        var day: Date
        var existed: Bool
        var wasPeriod: Bool
        var flowRaw: String
        var declinedRaw: String?
        /// Beginn einer beendeten Periode, die durch den Tipp wieder läuft.
        var reopened: Date?
    }

    /// Rücknahme des Tipps von heute merken, auch über einen Neustart der App.
    static func remember(_ undo: StartUndo?) {
        if let undo, let data = try? JSONEncoder().encode(undo) {
            UserDefaults.standard.set(data, forKey: undoKey)
        } else {
            UserDefaults.standard.removeObject(forKey: undoKey)
        }
    }

    /// Gemerkte Rücknahme, nur am selben Tag und solange er noch als Periodentag eingetragen ist.
    static func rememberedUndo(today: Date, logs: [DayLog]) -> StartUndo? {
        guard let data = UserDefaults.standard.data(forKey: undoKey),
              let undo = try? JSONDecoder().decode(StartUndo.self, from: data), undo.day == CycleMath.day(today),
              logs.contains(where: { $0.day == undo.day && $0.isPeriod }) else { return nil }
        return undo
    }

    /// „Rückgängig“: Periode und Blutung des Tages wie vor dem Tipp. Was danach dazugekommen ist (Beschwerden, Notiz),
    /// bleibt stehen.
    static func undoStart(_ undo: StartUndo, in context: ModelContext) {
        remember(nil)
        guard let entry = log(for: undo.day, in: context) else { return }
        entry.isPeriod = undo.wasPeriod
        entry.flowRaw = undo.flowRaw
        if EntryQuestion.decode(undo.declinedRaw ?? "").contains(.flow) { entry.declined.insert(.flow) }
        if entry.isEmpty { context.delete(entry) }
        try? context.save()
        if let start = undo.reopened { endPeriod(startedOn: start) }
    }

    /// Stärke eines laufenden Periodentags setzen („Wie stark ist sie heute?“); derselbe Tipp noch einmal nimmt sie weg.
    static func setFlow(_ flow: Flow, on day: Date, in context: ModelContext) {
        guard flow.countsAsPeriod, let entry = log(for: day, in: context), entry.isPeriod else { return }
        entry.flow = entry.flow == flow ? nil : flow
        try? context.save()
    }

    /// Tage, die eine offene Periode bis heute ergänzt: ab dem Tag nach dem letzten eingetragenen bis zur üblichen
    /// Dauer. Ein Tag mit „keine Blutung“ oder Schmierblutung beendet die Reihe.
    static func openDays(last: PeriodSpan, today: Date, usualPeriod: Int, stops: Set<Date>) -> [Date] {
        let end = min(CycleMath.day(today), CycleMath.add(max(1, usualPeriod) - 1, to: last.start))
        var result: [Date] = []
        var d = CycleMath.add(1, to: last.end)
        while d <= end, !stops.contains(d) {
            result.append(d)
            d = CycleMath.add(1, to: d)
        }
        return result
    }

    /// Laufende Periode fortführen, auch wenn die App ein paar Tage zu war. Wird beim Öffnen und beim Tageswechsel
    /// aufgerufen; „Heute“ sagt dazu, dass die Tage mitzählen.
    static func continueOpenPeriod(today: Date, usualPeriod: Int, in context: ModelContext) {
        let logs = all(context)
        guard let last = periodSpans(logs).last, last.start <= CycleMath.day(today), !endedFlag(last.start) else { return }
        let stops = Set(logs.filter { $0.declined.contains(.flow) || $0.flow == .spotting }.map(\.day))
        let days = openDays(last: last, today: today, usualPeriod: usualPeriod, stops: stops)
        guard !days.isEmpty else { return }
        for d in days { ensureLog(for: d, in: context).isPeriod = true }
        try? context.save()
    }

    /// Letzte Periode nachtragen: Beginn und die üblichen Folgetage bis heute. Beendet ist sie nur, wenn die üblichen
    /// Tage schon vorbei sind.
    static func logFirstPeriod(start: Date, usualPeriod: Int, today: Date, in context: ModelContext) {
        let last = CycleMath.add(max(1, usualPeriod) - 1, to: start)
        var d = CycleMath.day(start)
        while d <= min(last, CycleMath.day(today)) {
            ensureLog(for: d, in: context).isPeriod = true
            d = CycleMath.add(1, to: d)
        }
        try? context.save()
        if last < CycleMath.day(today), let span = periodSpans(all(context)).last(where: { $0.contains(start) }) {
            endPeriod(startedOn: span.start)
        }
    }

    /// Periode beenden. `lastDay` ist der letzte Tag mit Blutung (heute oder gestern); spätere Tage zählen nicht mehr.
    static func finishPeriod(_ span: PeriodSpan, lastDay: Date, in context: ModelContext) {
        for log in all(context) where log.day > CycleMath.day(lastDay) && log.day <= span.end && log.isPeriod {
            log.isPeriod = false
            if log.flow?.countsAsPeriod == true { log.flow = nil }
            if log.isEmpty { context.delete(log) }
        }
        try? context.save()
        endPeriod(startedOn: span.start)
    }

    static func endPeriod(startedOn start: Date) {
        var ended = Set(UserDefaults.standard.stringArray(forKey: endedKey) ?? [])
        ended.insert(key(start))
        UserDefaults.standard.set(ended.sorted(), forKey: endedKey)
    }

    static func reopenPeriod(startedOn start: Date) {
        var ended = Set(UserDefaults.standard.stringArray(forKey: endedKey) ?? [])
        guard ended.remove(key(start)) != nil else { return }
        UserDefaults.standard.set(ended.sorted(), forKey: endedKey)
    }

    private static let endedKey = "endedPeriods"
    private static let undoKey = "startUndo"

    /// Ist ein Tag nach dem Speichern ein Periodentag? Blutung (außer Schmierblutung) ja; „keine Blutung“,
    /// Schmierblutung oder eine wieder abgewählte Stärke nein; ohne Angabe bleibt es, wie es war.
    static func isPeriodDay(flow: Flow?, declined: Set<EntryQuestion>, was: Bool, hadFlow: Flow?) -> Bool {
        if let flow { return flow.countsAsPeriod }
        if declined.contains(.flow) || hadFlow?.countsAsPeriod == true { return false }
        return was
    }

    /// Ein neu eingetragener positiver Test aus den letzten 30 Tagen hält die Vorausschau an, außer es kam danach schon
    /// eine Periode.
    static func pausesForecast(added: Bool, day: Date, today: Date, lastPeriodStart: Date?) -> Bool {
        guard added, CycleMath.days(from: day, to: today) <= 30 else { return false }
        guard let lastPeriodStart else { return true }
        return lastPeriodStart <= CycleMath.day(day)
    }

    /// Eintrag eines Tages speichern. Leere Einträge werden gelöscht. Rückgabe: soll die Vorausschau pausieren?
    @discardableResult
    static func save(_ draft: EntryDraft, on day: Date, today: Date, in context: ModelContext) -> Bool {
        let before = periodSpans(all(context)).last(where: { $0.contains(day) })
        let log = ensureLog(for: day, in: context)
        let wasPeriod = log.isPeriod
        let hadTest = log.symptoms.contains(.testPositive)
        log.isPeriod = isPeriodDay(flow: draft.flow, declined: draft.declined, was: wasPeriod, hadFlow: log.flow)
        log.flow = draft.flow
        log.symptoms = draft.symptoms
        log.temperature = draft.temperatureValue
        log.note = draft.note.trimmingCharacters(in: .whitespacesAndNewlines)
        log.declined = draft.declined
        let isPeriod = log.isPeriod
        if log.isEmpty { context.delete(log) }
        try? context.save()
        // Ein abgewählter Periodentag beendet die Periode, sonst trüge die App ihn beim nächsten Öffnen wieder ein.
        if wasPeriod, !isPeriod, let before { endPeriod(startedOn: before.start) }
        let added = draft.symptoms.contains(.testPositive) && !hadTest
        return pausesForecast(added: added, day: day, today: today, lastPeriodStart: periodSpans(all(context)).last?.start)
    }

    static func endedFlag(_ start: Date) -> Bool {
        (UserDefaults.standard.stringArray(forKey: endedKey) ?? []).contains(key(start))
    }

    private static func key(_ d: Date) -> String {
        let c = CycleMath.calendar.dateComponents([.year, .month, .day], from: d)
        return "\(c.year ?? 0)-\(c.month ?? 0)-\(c.day ?? 0)"
    }

    /// Periodentage aus dem Kalender übernehmen (Tage antippen, Speichern).
    static func setPeriodDays(_ days: Set<Date>, inMonthsOf range: ClosedRange<Date>, in context: ModelContext) {
        let wanted = Set(days.map(CycleMath.day))
        for log in all(context) where range.contains(log.day) {
            log.isPeriod = wanted.contains(log.day)
            if !log.isPeriod, log.flow?.countsAsPeriod == true { log.flow = nil }
            if log.isPeriod, log.declined.contains(.flow) {
                var declined = log.declined
                declined.remove(.flow)
                log.declined = declined
            }
            if log.isEmpty { context.delete(log) }
        }
        for d in wanted where log(for: d, in: context) == nil {
            context.insert(DayLog(day: d, isPeriod: true))
        }
        try? context.save()
    }

    /// Eingelesene Tage übernehmen. Tage, die es hier schon gibt, bleiben unverändert. Rückgabe: Zahl der neuen Tage.
    @discardableResult
    static func importDays(_ values: [DayValue], today: Date, in context: ModelContext) -> Int {
        var known = Set(all(context).map(\.day))
        var added = 0
        for v in values where !known.contains(v.day) {
            let log = DayLog(day: v.day, isPeriod: v.isPeriod, flow: v.flow, symptoms: v.symptoms, temperature: v.temperature,
                             note: v.note, declined: v.declined)
            guard !log.isEmpty else { continue }
            context.insert(log)
            known.insert(v.day)
            added += 1
        }
        try? context.save()
        // Eingelesene Perioden sind vorbei, außer sie reichen bis heute.
        for span in periodSpans(all(context)) where span.end < CycleMath.day(today) { endPeriod(startedOn: span.start) }
        return added
    }

    static func deleteAll(in context: ModelContext) {
        for log in all(context) { context.delete(log) }
        try? context.save()
        UserDefaults.standard.removeObject(forKey: endedKey)
        remember(nil)
    }
}

/// Nur für automatische Bildschirmfotos (`-seedDemo YES`): erfundene Einträge. Sie ERSETZEN alles, was schon da ist, damit
/// jedes Foto denselben Stand zeigt. `-seedCase` wählt den Fall. In der veröffentlichten Fassung ohne Wirkung.
@MainActor
enum DemoData {
    enum Case: String, CaseIterable {
        /// Tag 24 von etwa 29, vier Tage nach dem Fenster, Eintrag von gestern.
        case usual
        /// Noch nichts eingetragen.
        case empty
        /// Die Periode begann heute.
        case start
        /// Dritter Tag der Periode.
        case period
        /// Drei Tage später als geschätzt.
        case late
        /// Kinderwunsch, zwei Tage vor den fruchtbaren Tagen.
        case conceive

        /// So viele Tage ist der Beginn der letzten Periode her.
        var daysAgo: Int {
            switch self {
            case .usual, .empty: return 23
            case .start: return 0
            case .period: return 2
            case .late: return 33
            case .conceive: return 8
            }
        }
    }

    static var isRequested: Bool {
        #if DEBUG
        return UserDefaults.standard.bool(forKey: "seedDemo")
        #else
        return false
        #endif
    }

    static func seedIfRequested(context: ModelContext, store: CycleStore) {
        guard isRequested else { return }
        seed(Case(rawValue: UserDefaults.standard.string(forKey: "seedCase") ?? "") ?? .usual, context: context, store: store)
    }

    static func seed(_ example: Case, context: ModelContext, store: CycleStore) {
        Diary.deleteAll(in: context)
        var settings = CycleSettings()
        settings.goal = example == .conceive ? .conceive : .track
        store.settings = settings
        store.plan = ReminderPlan(periodSoon: example != .empty)
        guard example != .empty else { return }
        for log in samples(example) where example != .start || log.day < CycleMath.day(.now) { context.insert(log) }
        try? context.save()
        for span in Diary.periodSpans(Diary.all(context)) where span.end < CycleMath.add(-3, to: .now) {
            Diary.endPeriod(startedOn: span.start)
        }
        if example == .start { Diary.remember(Diary.startPeriod(on: .now, in: context)) }
    }

    /// Längen der abgeschlossenen Zyklen, neueste zuerst.
    static let lengths = [29, 29, 28, 30, 29]
    private static let flows: [Flow] = [.medium, .heavy, .heavy, .light, .light]
    /// Beschwerden vor der Periode, je Zyklus (neueste zuerst): Tage vorher.
    private static let before: [[Int: Set<Symptom>]] = [
        [3: [.cravings, .tired], 1: [.irritable]], [4: [.cravings], 2: [.headache]], [:],
        [2: [.cravings, .tired], 1: [.irritable]], [3: [.cravings], 1: [.tired]]
    ]

    static func samples(_ example: Case = .usual, today: Date = .now) -> [DayLog] {
        var start = CycleMath.add(-example.daysAgo, to: today)
        var starts = [start]
        for l in lengths { start = CycleMath.add(-l, to: start); starts.append(start) }
        var result: [DayLog] = []
        for (i, s) in starts.enumerated() {
            for (k, flow) in flows.enumerated() where i > 0 || k <= example.daysAgo {
                let symptoms: Set<Symptom> = k == 0 ? [.cramps, .tired] : k == 1 ? [.cramps] : []
                result.append(DayLog(day: CycleMath.add(k, to: s), isPeriod: true, flow: flow, symptoms: symptoms))
            }
            guard i < before.count else { continue }
            for (days, symptoms) in before[i] {
                result.append(DayLog(day: CycleMath.add(-days, to: s), symptoms: symptoms))
            }
        }
        if example.daysAgo >= 23 {
            result.append(DayLog(day: CycleMath.add(-9, to: today), symptoms: [.eggWhite, .libidoHigh]))
            result.append(DayLog(day: CycleMath.add(-1, to: today), symptoms: [.irritable, .cravings, .tired]))
        }
        return result
    }
}
