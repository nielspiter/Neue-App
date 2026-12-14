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

    /// „Periode beginnt heute“: heute und die üblichen Folgetage bis heute als Periode (Folgetage werden erst eingetragen,
    /// wenn sie da sind; die Vorausschau zeigt sie bis dahin gestrichelt).
    @discardableResult
    static func startPeriod(on day: Date, in context: ModelContext) -> StartUndo {
        let existing = log(for: day, in: context)
        let undo = StartUndo(day: CycleMath.day(day), existed: existing != nil, wasPeriod: existing?.isPeriod ?? false,
                             flowRaw: existing?.flowRaw ?? "", declinedRaw: existing?.declinedRaw)
        let entry = existing ?? ensureLog(for: day, in: context)
        entry.isPeriod = true
        if entry.flow == nil { entry.flow = .medium }
        var declined = entry.declined
        declined.remove(.flow)
        entry.declined = declined
        try? context.save()
        return undo
    }

    /// Zustand des Tages vor „Periode hat heute begonnen“ (für „Rückgängig“).
    struct StartUndo: Equatable {
        var day: Date
        var existed: Bool
        var wasPeriod: Bool
        var flowRaw: String
        var declinedRaw: String?
    }

    /// „Rückgängig“: den Tag so herstellen, wie er vor dem Tipp war.
    static func undoStart(_ undo: StartUndo, in context: ModelContext) {
        guard let entry = log(for: undo.day, in: context) else { return }
        if undo.existed {
            entry.isPeriod = undo.wasPeriod
            entry.flowRaw = undo.flowRaw
            entry.declinedRaw = undo.declinedRaw
            if entry.isEmpty { context.delete(entry) }
        } else {
            context.delete(entry)
        }
        try? context.save()
    }

    /// Laufende Periode fortführen: Tage seit Beginn bis heute als Periode markieren, solange unter der üblichen Länge
    /// und nicht beendet. Wird beim Öffnen von „Heute“ aufgerufen.
    static func continueOpenPeriod(today: Date, usualPeriod: Int, in context: ModelContext) {
        let logs = all(context)
        guard let last = periodSpans(logs).last, last.end < CycleMath.day(today) else { return }
        let gap = CycleMath.days(from: last.end, to: today)
        guard gap == 1, last.length < usualPeriod, !endedFlag(last.start) else { return }
        let log = ensureLog(for: today, in: context)
        log.isPeriod = true
        try? context.save()
    }

    /// „Periode endet“: ab morgen keine Fortführung mehr.
    static func endPeriod(startedOn start: Date) {
        var ended = Set(UserDefaults.standard.stringArray(forKey: "endedPeriods") ?? [])
        ended.insert(key(start))
        UserDefaults.standard.set(Array(ended), forKey: "endedPeriods")
    }

    static func endedFlag(_ start: Date) -> Bool {
        (UserDefaults.standard.stringArray(forKey: "endedPeriods") ?? []).contains(key(start))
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

    static func deleteAll(in context: ModelContext) {
        try? context.delete(model: DayLog.self)
        try? context.save()
        UserDefaults.standard.removeObject(forKey: "endedPeriods")
    }
}

/// Nur für automatische Bildschirmfotos in der CI (`-seedDemo YES`): erfundene Beispiel-Einträge der letzten Monate.
@MainActor
enum DemoData {
    static func seedIfRequested(context: ModelContext) {
        guard UserDefaults.standard.bool(forKey: "seedDemo"),
              ((try? context.fetchCount(FetchDescriptor<DayLog>())) ?? 0) == 0 else { return }
        for log in samples() { context.insert(log) }
        try? context.save()
    }

    /// Sechs Zyklen mit 28–30 Tagen; die letzte Periode begann vor 23 Tagen.
    static func samples(today: Date = .now) -> [DayLog] {
        let lengths = [29, 28, 30, 29, 28, 29]
        var start = CycleMath.add(-23, to: today)
        var starts = [start]
        for l in lengths.dropLast() { start = CycleMath.add(-l, to: start); starts.append(start) }
        var result: [DayLog] = []
        let syms: [[Symptom]] = [[.cramps, .tired], [.cramps, .headache], [.bloating], [.cramps, .irritable], [.tired], [.backPain]]
        for (i, s) in starts.enumerated() {
            for k in 0..<5 {
                let flow: Flow = k == 0 ? .medium : k < 3 ? .heavy : .light
                result.append(DayLog(day: CycleMath.add(k, to: s), isPeriod: true, flow: flow,
                                     symptoms: k < 2 ? Set(syms[i % syms.count]) : []))
            }
        }
        result.append(DayLog(day: CycleMath.add(-9, to: today), symptoms: [.eggWhite, .libidoHigh]))
        result.append(DayLog(day: CycleMath.add(-1, to: today), symptoms: [.irritable, .cravings, .tired], note: ""))
        return result
    }
}
