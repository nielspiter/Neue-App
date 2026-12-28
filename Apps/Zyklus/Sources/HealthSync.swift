import Foundation
import HealthKit
import SwiftData

/// Reine Regeln für das Übernehmen aus Apple Health, ohne HealthKit (für Tests).
enum HealthMerge {
    /// Ein Tag aus Apple Health mit der Stärke dort: 1 ohne Angabe, 2 leicht, 3 mittel, 4 stark, 5 keine Blutung.
    struct Entry: Equatable, Sendable {
        var day: Date
        var level: Int
    }

    static let none = 5
    /// Länger ist keine Periode, sondern ein falscher Eintrag einer anderen App.
    static let maxDays = 14

    /// Kalendertage (`CycleMath.key`) eines Eintrags, in der Zeitzone, in der er entstand. Leer, wenn er unmöglich lang ist.
    static func dayKeys(from start: Date, to end: Date, zone: TimeZone?) -> [Int] {
        var calendar = Calendar(identifier: .gregorian)
        calendar.timeZone = zone ?? .current
        // Endet der Eintrag genau um Mitternacht, gehört der neue Tag nicht dazu.
        let last = calendar.startOfDay(for: end > start ? end.addingTimeInterval(-1) : start)
        var day = calendar.startOfDay(for: start)
        var keys: [Int] = []
        while day <= last {
            guard keys.count < maxDays else { return [] }
            keys.append(CycleMath.key(day, calendar: calendar))
            guard let next = calendar.date(byAdding: .day, value: 1, to: day) else { break }
            day = calendar.startOfDay(for: next)
        }
        return keys
    }

    /// Ein Wert je Kalendertag, auch wenn mehrere Apps denselben Tag eintrugen: Es gilt die stärkste Angabe. Das Ende einer Periode
    /// ist nur bekannt, wenn am Tag danach ausdrücklich „keine Blutung“ steht.
    static func days(_ entries: [Entry], today: Date) -> [DayValue] {
        let today = CycleMath.day(today)
        var levels: [Date: Int] = [:]
        for entry in entries where (1...5).contains(entry.level) && CycleMath.day(entry.day) <= today {
            let day = CycleMath.day(entry.day)
            levels[day] = max(levels[day] ?? 0, entry.level == none ? 0 : entry.level)
        }
        let bleeding = levels.filter { $0.value > 0 }
        let ends = Set(CycleMath.spans(fromDays: Set(bleeding.keys)).map(\.end).filter { levels[CycleMath.add(1, to: $0)] == 0 })
        return bleeding.keys.sorted().map { day in
            DayValue(day: day, isPeriod: true, flow: flow(bleeding[day] ?? 1), end: ends.contains(day) ? .known : nil)
        }
    }

    private static func flow(_ level: Int) -> Flow? {
        switch level {
        case 2: return .light
        case 3: return .medium
        case 4: return .heavy
        default: return nil
        }
    }

    /// Was davon neu ist. Eigenes geht vor: Eigene Angaben zur Blutung bleiben, eine eigene Periode behält ihren Beginn, und hat sie ein
    /// bekanntes Ende, auch ihre Dauer. Ist ihr Ende offen oder unbekannt, kommen Tage danach dazu. Alles andere ist doppelt oder widerspricht.
    static func fresh(_ values: [DayValue], own: [DayValue], facts: CycleFacts) -> [DayValue] {
        let spans = CycleMath.spans(of: own, facts: facts)
        let ownDays = Set(own.filter(\.isPeriod).map(\.day))
        let answered = Set(own.filter { $0.isPeriod || $0.flow != nil || $0.isNoBleeding }.map(\.day))

        func keepsOwn(_ added: Set<Date>) -> Bool {
            let after = CycleMath.spans(fromDays: ownDays.union(added))
            return spans.allSatisfy { mine in
                after.contains { $0.start == mine.start && (mine.isLengthUnknown || $0.length == mine.length) }
            }
        }

        var result: [DayValue] = []
        for period in CycleMath.spans(fromDays: Set(values.map(\.day))) {
            let days = values.filter { period.contains($0.day) && !answered.contains($0.day) }
            if keepsOwn(Set(days.map(\.day))) {
                result += days
            } else if let mine = spans.first(where: { $0.start <= period.end && $0.end >= period.start }) {
                let later = days.filter { $0.day > mine.start }
                if keepsOwn(Set(later.map(\.day))) { result += later }
            }
        }
        return result
    }
}

/// Liest Periodentage aus Apple Health. Nur lesen, nie schreiben, nur nach einem Tipp und der Erlaubnis im iPhone.
enum HealthSync {
    static var isAvailable: Bool { HKHealthStore.isHealthDataAvailable() }

    /// Alle Periodentage bis heute. `nil`: Apple Health antwortet nicht. Leer: nichts eingetragen oder nicht erlaubt; Apple verrät den
    /// Unterschied nicht.
    static func read(today: Date) async -> [DayValue]? {
        guard isAvailable, let type = HKObjectType.categoryType(forIdentifier: .menstrualFlow) else { return nil }
        let store = HKHealthStore()
        do {
            try await store.requestAuthorization(toShare: [], read: [type])
        } catch {
            return nil
        }
        let found = await withCheckedContinuation { (continuation: CheckedContinuation<[(keys: [Int], level: Int)]?, Never>) in
            let query = HKSampleQuery(sampleType: type, predicate: nil, limit: HKObjectQueryNoLimit, sortDescriptors: nil) { _, samples, _ in
                continuation.resume(returning: samples?.compactMap { found -> (keys: [Int], level: Int)? in
                    guard let sample = found as? HKCategorySample else { return nil }
                    let zone = (sample.metadata?[HKMetadataKeyTimeZone] as? String).flatMap { TimeZone(identifier: $0) }
                    return (keys: HealthMerge.dayKeys(from: sample.startDate, to: sample.endDate, zone: zone), level: sample.value)
                })
            }
            store.execute(query)
        }
        guard let found else { return nil }
        let entries = found.flatMap { item in
            item.keys.compactMap { key in CycleMath.date(key: key).map { HealthMerge.Entry(day: $0, level: item.level) } }
        }
        return HealthMerge.days(entries, today: today)
    }
}

extension CycleStore {
    enum HealthResult: Equatable {
        case added(Int)
        /// Nichts Neues; der Satz sagt, warum.
        case nothing(String)
        /// Nicht gespeichert, alles steht wie davor.
        case saveFailed

        /// Satz für die Nutzerin.
        var note: String? {
            switch self {
            case .added(let count): return count == 1 ? T("me.import.one") : T("me.import.done", count)
            case .nothing(let text): return text
            case .saveFailed: return nil
            }
        }
    }

    /// Fragt nach der Erlaubnis, liest und übernimmt, was hier noch fehlt.
    func importHealth(in context: ModelContext) async -> HealthResult {
        guard let days = await HealthSync.read(today: today) else { return .nothing(T("health.failed")) }
        return take(days, in: context)
    }

    /// Zweiter Teil ohne Apple Health (auch für Tests).
    func take(_ days: [DayValue], in context: ModelContext) -> HealthResult {
        guard !days.isEmpty else { return .nothing(T("health.none")) }
        let added = Diary.importHealth(days, today: today, in: context)
        guard !Diary.didFail else { return .saveFailed }
        noteChange()
        return added == 0 ? .nothing(T("health.known")) : .added(added)
    }
}
