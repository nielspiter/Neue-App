import Foundation

/// Eine Periode: erster Tag und Zahl der Tage (nur Kalendertage, ohne Uhrzeit).
struct PeriodSpan: Equatable, Sendable {
    var start: Date
    var length: Int

    var end: Date { CycleMath.add(length - 1, to: start) }

    func contains(_ day: Date) -> Bool {
        let d = CycleMath.day(day)
        return d >= start && d <= end
    }
}

/// Phase im Zyklus (eigene Namen, kurze eigene Texte in `Localizable.strings`).
enum CyclePhase: String, Sendable, CaseIterable {
    case period, follicular, fertile, luteal, late

    var title: String { T("phase.\(rawValue)") }
    var detail: String { T("phase.\(rawValue).d") }
}

/// Vorausschau nach dem Kalender. Immer nur geschätzt, nie zur Verhütung (SOLL.md Nr. 6).
struct Forecast: Equatable, Sendable {
    /// Tag im laufenden Zyklus (1 = erster Periodentag), nil ohne Periode.
    var cycleDay: Int?
    /// Läuft die Periode heute? Dann Tag der Periode (1 …).
    var periodDay: Int?
    /// Erwarteter Beginn der nächsten Periode.
    var nextStart: Date?
    /// Spanne statt eines Tages, wenn die Zyklen um mehr als 7 Tage schwanken.
    var nextRange: ClosedRange<Date>?
    /// Wahrscheinlicher Beginn der nächsten Periode: kürzester bis längster der letzten Zyklen (ein Tag, wenn es noch
    /// keine Spanne gibt). Getrennt von der Blutungsdauer (`periodLength`).
    var startWindow: ClosedRange<Date>?
    var ovulation: Date?
    var fertile: ClosedRange<Date>?
    var phase: CyclePhase?
    /// Tage, die die Periode über dem erwarteten Beginn liegt (0 = nicht verspätet).
    var lateDays: Int = 0
    /// Durchschnittliche Zykluslänge, auf der die Vorausschau beruht.
    var cycleLength: Int
    var periodLength: Int
    /// Beruht auf echten Zyklen (mindestens einer) oder nur auf den Angaben im Fragebogen.
    var basedOnHistory: Bool

    /// Tage bis zur nächsten Periode (negativ = verspätet).
    func daysUntilNext(from today: Date) -> Int? {
        nextStart.map { CycleMath.days(from: CycleMath.day(today), to: $0) }
    }
}

/// Kennzahlen über die letzten Zyklen (Verlauf).
struct CycleStats: Equatable, Sendable {
    var cycleLengths: [Int]
    var periodLengths: [Int]

    var averageCycle: Double? { cycleLengths.isEmpty ? nil : Double(cycleLengths.reduce(0, +)) / Double(cycleLengths.count) }
    var averagePeriod: Double? { periodLengths.isEmpty ? nil : Double(periodLengths.reduce(0, +)) / Double(periodLengths.count) }
    /// Abstand zwischen kürzestem und längstem Zyklus.
    var spread: Int? { cycleLengths.isEmpty ? nil : (cycleLengths.max()! - cycleLengths.min()!) }
    /// Gilt als unregelmäßig, wenn die Zyklen um mehr als 7 Tage schwanken (wie im Soll).
    var isIrregular: Bool { (spread ?? 0) > 7 }
}

/// Kopfzeile im Verlauf: „Ø 28 Tage · Spanne 27–30 Tage · 6 abgeschlossene Zyklen“. Nur abgeschlossene Zyklen
/// (Beginn bis zum nächsten Beginn); der laufende Zyklus zählt nicht mit.
struct CycleSummary: Equatable, Sendable {
    var average: Int
    var shortest: Int
    var longest: Int
    var count: Int

    /// `lengths` = Längen abgeschlossener Zyklen; nil, wenn es noch keinen gibt.
    static func make(completed lengths: [Int]) -> CycleSummary? {
        guard let lo = lengths.min(), let hi = lengths.max() else { return nil }
        let avg = Int((Double(lengths.reduce(0, +)) / Double(lengths.count)).rounded())
        return CycleSummary(average: avg, shortest: lo, longest: hi, count: lengths.count)
    }
}

/// Strichliste: wie viele Zyklen ein Merkmal in einem Zeitfenster hatten, mit ausdrücklicher Basis („4 von 6“).
struct SymptomTally: Equatable, Sendable {
    struct Item: Equatable, Identifiable, Sendable {
        let symptom: Symptom
        let count: Int
        var id: String { symptom.rawValue }
    }

    var items: [Item]
    /// Zahl der Zyklen, die mitgezählt wurden (Basis).
    var base: Int

    /// `before`: die `days` Tage vor Periodenbeginn (nur Perioden, vor denen schon etwas eingetragen war – sonst gibt es
    /// dort nichts zu zählen); sonst die Periodentage selbst. „Kein Ausfluss“ zählt nicht als Beschwerde.
    static func make(values: [DayValue], periods: [PeriodSpan], before: Bool, days: Int, top: Int = 4) -> SymptomTally {
        let firstEntry = values.map(\.day).min()
        let counted = periods.filter { p in
            guard before else { return true }
            guard let firstEntry else { return false }
            return firstEntry < p.start
        }
        var counts: [Symptom: Int] = [:]
        for span in counted {
            let from = before ? CycleMath.add(-days, to: span.start) : span.start
            let to = before ? CycleMath.add(-1, to: span.start) : span.end
            var seen = Set<Symptom>()
            for v in values where v.day >= from && v.day <= to { seen.formUnion(v.symptoms) }
            seen.remove(.dischargeNone)
            for sym in seen { counts[sym, default: 0] += 1 }
        }
        let sorted = counts.sorted { $0.value != $1.value ? $0.value > $1.value : $0.key.rawValue < $1.key.rawValue }
        return SymptomTally(items: sorted.prefix(top).map { Item(symptom: $0.key, count: $0.value) }, base: counted.count)
    }
}

enum CycleMath {
    static let validCycle = 15...60
    static let maxCyclesForAverage = 6
    /// Eisprung ca. 14 Tage vor der nächsten Periode; fruchtbar 5 Tage davor bis 1 Tag danach.
    static let lutealDays = 14
    static let fertileBefore = 5
    static let fertileAfter = 1

    static var calendar: Calendar = {
        var cal = Calendar(identifier: .gregorian)
        cal.timeZone = .current
        return cal
    }()

    static func day(_ date: Date) -> Date { calendar.startOfDay(for: date) }
    static func add(_ days: Int, to date: Date) -> Date { calendar.date(byAdding: .day, value: days, to: day(date)) ?? date }
    static func days(from a: Date, to b: Date) -> Int { calendar.dateComponents([.day], from: day(a), to: day(b)).day ?? 0 }

    /// Fasst einzelne Periodentage zu Perioden zusammen (aufeinanderfolgende Tage; ein Tag Lücke wird überbrückt).
    static func spans(fromDays days: Set<Date>) -> [PeriodSpan] {
        let sorted = Set(days.map(day)).sorted()
        var result: [PeriodSpan] = []
        for d in sorted {
            if var last = result.last, self.days(from: last.end, to: d) <= 2 {
                last.length = self.days(from: last.start, to: d) + 1
                result[result.count - 1] = last
            } else {
                result.append(PeriodSpan(start: d, length: 1))
            }
        }
        return result
    }

    /// Längen der abgeschlossenen Zyklen (Beginn bis nächster Beginn), älteste zuerst, ohne Ausreißer.
    static func cycleLengths(_ periods: [PeriodSpan]) -> [Int] {
        let starts = periods.map(\.start).sorted()
        guard starts.count > 1 else { return [] }
        return zip(starts, starts.dropFirst()).map { days(from: $0, to: $1) }.filter { validCycle.contains($0) }
    }

    static func stats(_ periods: [PeriodSpan], last count: Int = 12) -> CycleStats {
        let sorted = periods.sorted { $0.start < $1.start }
        return CycleStats(cycleLengths: Array(cycleLengths(sorted).suffix(count)),
                          periodLengths: Array(sorted.map(\.length).suffix(count)))
    }

    /// Vorausschau für `today`. `usualCycle`/`usualPeriod` aus dem Fragebogen gelten, solange es keine echten Zyklen gibt.
    static func forecast(periods: [PeriodSpan], today: Date, usualCycle: Int = 28, usualPeriod: Int = 5) -> Forecast {
        let today = day(today)
        let sorted = periods.filter { $0.start <= today }.sorted { $0.start < $1.start }
        let recent = Array(cycleLengths(sorted).suffix(maxCyclesForAverage))
        let cycle = recent.isEmpty ? usualCycle : Int((Double(recent.reduce(0, +)) / Double(recent.count)).rounded())
        let periodLengths = sorted.suffix(maxCyclesForAverage).map(\.length)
        let periodLength = periodLengths.isEmpty ? usualPeriod
            : Int((Double(periodLengths.reduce(0, +)) / Double(periodLengths.count)).rounded())
        var f = Forecast(cycleLength: cycle, periodLength: periodLength, basedOnHistory: !recent.isEmpty)
        guard let last = sorted.last else { return f }

        let cycleDay = days(from: last.start, to: today) + 1
        f.cycleDay = cycleDay
        if last.contains(today) { f.periodDay = cycleDay }

        var next = add(cycle, to: last.start)
        if next < today, f.periodDay == nil {
            f.lateDays = days(from: next, to: today)
            // Bei Verspätung über eine halbe Zykluslänge hinaus: nächste Runde schätzen (z. B. Einträge vergessen).
            if f.lateDays > cycle / 2 { next = add(cycle * ((days(from: last.start, to: today) / cycle) + 1), to: last.start); f.lateDays = 0 }
        }
        f.nextStart = next
        if recent.count >= 2, let lo = recent.min(), let hi = recent.max(), hi - lo > 7 {
            f.nextRange = add(lo, to: last.start)...add(hi, to: last.start)
        }
        f.startWindow = next...next
        if recent.count >= 2, let lo = recent.min(), let hi = recent.max() {
            let window = add(lo, to: last.start)...add(hi, to: last.start)
            if window.contains(next) { f.startWindow = window }
        }
        let ovulation = add(-lutealDays, to: next)
        f.ovulation = ovulation
        f.fertile = add(-fertileBefore, to: ovulation)...add(fertileAfter, to: ovulation)
        f.phase = phase(today: today, period: f.periodDay != nil, fertile: f.fertile, ovulation: ovulation, late: f.lateDays > 0)
        return f
    }

    static func phase(today: Date, period: Bool, fertile: ClosedRange<Date>?, ovulation: Date, late: Bool) -> CyclePhase {
        if period { return .period }
        if late { return .late }
        if let fertile, fertile.contains(today) { return .fertile }
        return today < ovulation ? .follicular : .luteal
    }

    /// Erwartete Periodentage und fruchtbare Tage in einem Zeitraum (für den Kalender), bis zu `cycles` Zyklen voraus.
    static func projected(periods: [PeriodSpan], today: Date, usualCycle: Int, usualPeriod: Int, cycles: Int = 3)
        -> (period: Set<Date>, fertile: Set<Date>, ovulation: Set<Date>) {
        let f = forecast(periods: periods, today: today, usualCycle: usualCycle, usualPeriod: usualPeriod)
        guard let next = f.nextStart else { return ([], [], []) }
        var p = Set<Date>(), fe = Set<Date>(), ov = Set<Date>()
        for k in 0..<cycles {
            let start = add(k * f.cycleLength, to: next)
            for i in 0..<f.periodLength { p.insert(add(i, to: start)) }
            let o = add(-lutealDays, to: start)
            if o >= day(today) || k == 0 {
                ov.insert(o)
                for i in -fertileBefore...fertileAfter { fe.insert(add(i, to: o)) }
            }
        }
        return (p, fe, ov)
    }
}
