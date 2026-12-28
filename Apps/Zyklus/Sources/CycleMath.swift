import Foundation

/// Eine Periode: erster Tag und Zahl der Tage (nur Kalendertage, ohne Uhrzeit).
struct PeriodSpan: Equatable, Sendable {
    var start: Date
    var length: Int
    /// Die Person hat das Ende nicht genannt: Die Dauer ist nicht bekannt und zählt nirgends mit, egal wie viele Tage
    /// eingetragen sind. Entschieden wird das nur in `CycleMath.spans(periodDays:…)`.
    var isLengthUnknown = false
    /// Das Ende stammt aus einer älteren Fassung, die es auch ohne Angabe der Person vermerkte: gilt weiter, mit Hinweis.
    var isOldEnd = false
    /// Am Tag danach steht „keine Blutung“ oder Schmierblutung: Damit ist das Ende bekannt.
    var endsByEntry = false
    /// In dem Zyklus, der mit dieser Periode beginnt, steht ein positiver Schwangerschaftstest.
    var hasPositiveTest = false
    /// Die Person hat gesagt, dass der Abstand bis zur nächsten Periode stimmt.
    var isConfirmed = false

    var end: Date { CycleMath.add(length - 1, to: start) }

    func contains(_ day: Date) -> Bool {
        let d = CycleMath.day(day)
        return d >= start && d <= end
    }
}

/// Zählt ein Abstand zwischen zwei Perioden im Durchschnitt? Wenn nicht, warum.
enum CycleVerdict: Equatable, Sendable {
    case counts
    /// Kürzer, als ein Zyklus sein kann.
    case tooShort
    /// So lang, dass dazwischen vermutlich ein Eintrag fehlt. Die Person kann sagen, dass er stimmt.
    case looksMissing
    case positiveTest
}

/// Ein abgeschlossener Zyklus mit dem Urteil, ob er zählt.
struct JudgedCycle: Equatable, Sendable {
    var start: Date
    /// Beginn der nächsten Periode.
    var next: Date
    var length: Int
    var verdict: CycleVerdict
}

/// Was die Person außerhalb der Tageseinträge gesagt hat und die Rechnung braucht.
struct CycleFacts: Equatable, Sendable {
    /// Erste Tage der Perioden, deren Ende genannt ist (`CycleMath.key`).
    var ended: Set<Int> = []
    /// Beendete Perioden, deren letzten Tag niemand genannt hat.
    var unknownLength: Set<Int> = []
    /// Beendete Perioden mit einem Vermerk aus einer älteren Fassung.
    var oldEnds: Set<Int> = []
    /// Bestätigte Abstände (`CycleMath.pairKey`).
    var confirmed: Set<String> = []
    var usualCycle = 28
}

/// Phase im Zyklus (eigene Namen, kurze eigene Texte in `Localizable.strings`).
enum CyclePhase: String, Sendable, CaseIterable {
    case period, follicular, fertile, luteal, late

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
    /// Wahrscheinlichster Eisprung; nil, wenn die Zyklen zu stark schwanken, um einen Tag zu nennen.
    var ovulation: Date?
    /// Je stärker die eigenen Zyklen schwanken, desto breiter.
    var fertile: ClosedRange<Date>?
    var phase: CyclePhase?
    /// Tage, die die Periode über dem erwarteten Beginn liegt (0 = nicht verspätet).
    var lateDays: Int = 0
    /// Durchschnittliche Zykluslänge, auf der die Vorausschau beruht.
    var cycleLength: Int
    var periodLength: Int
    /// Beruht auf echten Zyklen (mindestens einer) oder nur auf den Angaben im Fragebogen.
    var basedOnHistory: Bool
    /// Längen der letzten abgeschlossenen Zyklen, auf denen die Vorausschau beruht (älteste zuerst, höchstens sechs).
    var recentCycles: [Int] = []
    /// Ende des jüngsten gerechneten Zyklus, nil ohne einen.
    var basisEnd: Date?
    /// Der letzte abgeschlossene Zyklus sieht nach einem vergessenen Eintrag aus und zählt deshalb nicht.
    var missing: JudgedCycle?
    /// Nach einem positiven Test fehlt noch die erste Periode danach: Es gibt nichts zu schätzen.
    var awaitsPeriod = false

    /// So alt dürfen die gerechneten Zyklen sein, ohne dass die App es dazusagt.
    static let oldBasisDays = 60
    /// Zwischen dem jüngsten gerechneten Zyklus und dem laufenden liegt eine lange Lücke.
    var hasOldBasis: Bool {
        guard let basisEnd, let cycleDay, let nextStart else { return false }
        let start = CycleMath.add(-cycleLength, to: nextStart)
        return cycleDay > 0 && CycleMath.days(from: basisEnd, to: start) > Forecast.oldBasisDays
    }

    /// Ab hier fehlt eher ein Eintrag, als dass der Zyklus so lang ist.
    static let missingEntryAfterLateDays = 14
    /// Drei ausgebliebene Perioden: Der NHS rät zum Arztbesuch (Quelle unter „Ich“).
    static let doctorAfterCycleDay = 90

    var mayMissEntry: Bool { lateDays > Forecast.missingEntryAfterLateDays }
    var suggestsDoctor: Bool { lateDays > 0 && (cycleDay ?? 0) > Forecast.doctorAfterCycleDay }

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

/// Kennzahlen für den Kopf im Verlauf. Nur abgeschlossene Zyklen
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

    /// Beschwerden, ohne Wohlbefinden.
    var items: [Item]
    /// Wohlbefinden (`Symptom.isWellbeing`), für sich gezählt.
    var wellbeing: [Item] = []
    /// Zahl der Zyklen, die mitgezählt wurden (Basis).
    var base: Int

    /// `before`: die `days` Tage vor Periodenbeginn (nur Perioden, vor denen schon etwas eingetragen war – sonst gibt es
    /// dort nichts zu zählen); sonst die Periodentage selbst. Gezählt werden nur Beschwerden (`Symptom.isPattern`).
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
            for sym in seen where sym.isPattern { counts[sym, default: 0] += 1 }
        }
        let sorted = counts.sorted { $0.value != $1.value ? $0.value > $1.value : $0.key.rawValue < $1.key.rawValue }
        let all = sorted.map { Item(symptom: $0.key, count: $0.value) }
        return SymptomTally(items: Array(all.filter { !$0.symptom.isWellbeing }.prefix(top)),
                            wellbeing: all.filter { $0.symptom.isWellbeing }, base: counted.count)
    }
}

enum CycleMath {
    static let validCycle = 15...60
    static let maxCyclesForAverage = 6
    /// Eisprung ca. 14 Tage vor der nächsten Periode; fruchtbar 5 Tage davor bis 1 Tag danach.
    static let lutealDays = 14
    static let fertileBefore = 5
    static let fertileAfter = 1
    /// Bis zu so vielen Tagen Unterschied zwischen kürzestem und längstem Zyklus genügen die üblichen sieben Tage.
    static let fertileTolerance = 2
    /// Weitere Zyklen voraus nennt die App nur, solange die Spanne noch etwas aussagt.
    static let maxFertileAhead = 21
    /// Ab hier kann ein Abstand nach einem vergessenen Eintrag aussehen.
    static let gapThreshold = 45
    static let gapFactor = 1.5
    /// Zwei lange Abstände unter drei aufeinanderfolgenden: Sie sind echt, außer der eine ist fast doppelt so lang
    /// oder länger. Dann fehlt darin eher eine Periode.
    static let repeatDistance = 2
    static let repeatFactor = 1.75

    static var calendar: Calendar = makeCalendar()

    private static func makeCalendar() -> Calendar {
        var cal = Calendar(identifier: .gregorian)
        cal.timeZone = .current
        return cal
    }

    /// Nach einem Wechsel der Zeitzone (Reise): neue Zone übernehmen. Die Einträge zieht `Diary.realign` nach.
    static func refreshCalendar() {
        NSTimeZone.resetSystemTimeZone()
        calendar = makeCalendar()
    }

    /// Kalendertag als Zahl (20261224), unabhängig von der Zeitzone.
    static func key(_ date: Date, calendar cal: Calendar = CycleMath.calendar) -> Int {
        let c = cal.dateComponents([.year, .month, .day], from: date)
        return (c.year ?? 0) * 10_000 + (c.month ?? 0) * 100 + (c.day ?? 0)
    }

    /// Mitternacht des Kalendertags in der heutigen Zeitzone, nil bei unmöglichen Werten (z. B. 30. Februar).
    static func date(key: Int, calendar cal: Calendar = CycleMath.calendar) -> Date? {
        let parts = DateComponents(year: key / 10_000, month: key / 100 % 100, day: key % 100)
        guard key > 10_000_000, let raw = cal.date(from: parts) else { return nil }
        let day = cal.startOfDay(for: raw)
        return self.key(day, calendar: cal) == key ? day : nil
    }

    static func day(_ date: Date) -> Date { calendar.startOfDay(for: date) }
    /// Immer der Beginn des Tages: Wo die Uhr um Mitternacht umgestellt wird, beginnt ein Tag im Jahr erst um 1 Uhr.
    static func add(_ days: Int, to date: Date) -> Date {
        calendar.date(byAdding: .day, value: days, to: day(date)).map { day($0) } ?? date
    }

    /// Kalendertage zwischen zwei Tagen, unabhängig davon, wie viele Stunden sie haben.
    static func days(from a: Date, to b: Date) -> Int { number(b) - number(a) }

    /// Fortlaufende Nummer eines Kalendertags (julianische Tageszahl).
    private static func number(_ date: Date) -> Int {
        let c = calendar.dateComponents([.year, .month, .day], from: date)
        let month = c.month ?? 1, shift = (14 - month) / 12
        let y = (c.year ?? 0) + 4800 - shift, m = month + 12 * shift - 3
        return (c.day ?? 1) + (153 * m + 2) / 5 + 365 * y + y / 4 - y / 100 + y / 400
    }

    static func monthStart(_ date: Date) -> Date {
        calendar.date(from: calendar.dateComponents([.year, .month], from: date)) ?? day(date)
    }

    /// Montage der Wochen, die den Monat berühren.
    static func weeks(of month: Date) -> [Date] {
        let count = calendar.range(of: .day, in: .month, for: month)?.count ?? 30
        let lead = (calendar.component(.weekday, from: month) + 5) % 7
        let first = add(-lead, to: month)
        return (0..<(lead + count + 6) / 7).map { add($0 * 7, to: first) }
    }

    /// „Mo“ bis „So“ in der Sprache der App.
    static func weekdaySymbols(_ locale: Locale) -> [String] {
        var cal = calendar
        cal.locale = locale
        let s = cal.shortStandaloneWeekdaySymbols
        return Array(s[1...]) + [s[0]]
    }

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

    /// Perioden mit allem, was die Rechnung über sie wissen muss. Nur hier entscheidet sich, ob eine Dauer bekannt ist: wenn
    /// die Person das Ende genannt hat oder am Tag danach keine Blutung eintrug. Nie wegen der Zahl der Tage.
    /// `noBleeding`: Tage mit „keine Blutung“ oder Schmierblutung.
    static func spans(periodDays: Set<Date>, noBleeding: Set<Date>, positiveTests: [Date], facts: CycleFacts) -> [PeriodSpan] {
        var result = spans(fromDays: periodDays)
        for i in result.indices {
            let start = result[i].start
            let next = i + 1 < result.count ? result[i + 1].start : nil
            let id = key(start)
            result[i].endsByEntry = noBleeding.contains(add(1, to: result[i].end))
            result[i].isLengthUnknown = !result[i].endsByEntry && (!facts.ended.contains(id) || facts.unknownLength.contains(id))
            result[i].isOldEnd = !result[i].endsByEntry && !result[i].isLengthUnknown && facts.oldEnds.contains(id)
            result[i].hasPositiveTest = positiveTests.contains { day in day >= start && next.map { day < $0 } ?? true }
            if let next { result[i].isConfirmed = facts.confirmed.contains(pairKey(start, next)) }
        }
        return result
    }

    static func spans(of values: [DayValue], facts: CycleFacts = CycleFacts()) -> [PeriodSpan] {
        spans(periodDays: Set(values.filter(\.isPeriod).map(\.day)), noBleeding: Set(values.filter(\.isNoBleeding).map(\.day)),
              positiveTests: values.filter { $0.symptoms.contains(.testPositive) }.map(\.day), facts: facts)
    }

    /// Kennung eines Abstands. Ändert sich einer der beiden Tage, gilt eine Bestätigung nicht mehr.
    static func pairKey(_ start: Date, _ next: Date) -> String { "\(key(start))-\(key(next))" }

    /// Alle abgeschlossenen Zyklen, älteste zuerst, je mit dem Urteil, ob sie im Durchschnitt zählen.
    static func judge(_ periods: [PeriodSpan], usualCycle: Int = 28) -> [JudgedCycle] {
        let sorted = periods.sorted { $0.start < $1.start }
        let lengths = zip(sorted, sorted.dropFirst()).map { days(from: $0.start, to: $1.start) }
        let excluded = Set(lengths.indices.filter { sorted[$0].hasPositiveTest })
        let confirmed = Set(lengths.indices.filter { sorted[$0].isConfirmed })
        let verdicts = verdicts(lengths, usualCycle: usualCycle, excluded: excluded, confirmed: confirmed)
        return lengths.indices.map {
            JudgedCycle(start: sorted[$0].start, next: sorted[$0 + 1].start, length: lengths[$0], verdict: verdicts[$0])
        }
    }

    /// Vermutung, dass in einem Abstand ein Eintrag fehlt: über 45 Tage und mindestens anderthalbmal so lang wie der mittlere
    /// der letzten sechs gezählten Zyklen davor und wie der letzte von ihnen (sie dürfen allmählich länger werden). Gibt es davor keinen, gelten die danach, sonst die Angabe aus dem Fragebogen.
    /// Wiederholt sich ein langer Abstand, ist er echt und zählt: So bleiben Zyklen sichtbar, die dauerhaft länger werden.
    static func verdicts(_ lengths: [Int], usualCycle: Int = 28, excluded: Set<Int> = [], confirmed: Set<Int> = []) -> [CycleVerdict] {
        let usable = lengths.indices.filter { !excluded.contains($0) && (lengths[$0] >= validCycle.lowerBound || confirmed.contains($0)) }
        let real = confirmed.union(repeatedLong(lengths, usable))
        var result: [CycleVerdict] = []
        for i in lengths.indices {
            let length = lengths[i]
            if excluded.contains(i) {
                result.append(.positiveTest)
            } else if confirmed.contains(i) {
                result.append(.counts)
            } else if length < validCycle.lowerBound {
                result.append(.tooShort)
            } else if length <= gapThreshold || real.contains(i) {
                result.append(.counts)
            } else {
                var others = result.indices.filter { result[$0] == .counts }.suffix(maxCyclesForAverage).map { lengths[$0] }
                if others.isEmpty {
                    others = usable.filter { $0 > i && (lengths[$0] <= gapThreshold || real.contains($0)) }
                        .prefix(maxCyclesForAverage).map { lengths[$0] }
                }
                let latest = others.last ?? usualCycle
                others.sort()
                let usual = others.isEmpty ? usualCycle : max(latest, others[(others.count - 1) / 2])
                result.append(Double(length) >= gapFactor * Double(usual) ? .looksMissing : .counts)
            }
        }
        return result
    }

    /// Lange Abstände, in deren Nähe (`repeatDistance`) ein zweiter ähnlich langer liegt.
    private static func repeatedLong(_ lengths: [Int], _ usable: [Int]) -> Set<Int> {
        var result = Set<Int>()
        for (a, i) in usable.enumerated() where lengths[i] > gapThreshold {
            for j in usable.dropFirst(a + 1).prefix(repeatDistance) where lengths[j] > gapThreshold {
                if Double(max(lengths[i], lengths[j])) < repeatFactor * Double(min(lengths[i], lengths[j])) { result.formUnion([i, j]) }
            }
        }
        return result
    }

    /// Längen der abgeschlossenen Zyklen, die im Durchschnitt zählen, älteste zuerst.
    static func cycleLengths(_ periods: [PeriodSpan], usualCycle: Int = 28) -> [Int] {
        judge(periods, usualCycle: usualCycle).filter { $0.verdict == .counts }.map(\.length)
    }

    /// Dasselbe für bloße Längen.
    static func counted(_ lengths: [Int]) -> [Int] {
        zip(lengths, verdicts(lengths)).filter { $0.1 == .counts }.map(\.0)
    }

    /// Die letzte Periode reicht bis heute oder gestern: Sie kann noch andauern.
    private static func mayContinue(_ last: PeriodSpan?, today: Date) -> Bool {
        last.map { add(1, to: $0.end) >= day(today) } ?? false
    }

    /// Dauer der Perioden für den Durchschnitt, nur eingetragene Tage. Eine laufende Periode zählt erst mit, wenn sie vorbei
    /// ist: Sonst zöge ihr erster Tag den Durchschnitt nach unten. Ohne bekanntes Ende ist die Dauer unbekannt.
    static func periodLengths(_ periods: [PeriodSpan], today: Date) -> [Int] {
        let sorted = periods.sorted { $0.start < $1.start }
        let isOpen = sorted.count > 1 && mayContinue(sorted.last, today: today)
        return (isOpen ? sorted.dropLast() : sorted[...]).filter { !$0.isLengthUnknown }.map(\.length)
    }

    static func stats(_ periods: [PeriodSpan], last count: Int = 12) -> CycleStats {
        let sorted = periods.sorted { $0.start < $1.start }
        return CycleStats(cycleLengths: Array(cycleLengths(sorted).suffix(count)),
                          periodLengths: Array(sorted.filter { !$0.isLengthUnknown }.map(\.length).suffix(count)))
    }

    /// Vorausschau für `today`. `usualCycle`/`usualPeriod` aus dem Fragebogen gelten, solange es keine echten Zyklen gibt.
    static func forecast(periods: [PeriodSpan], today: Date, usualCycle: Int = 28, usualPeriod: Int = 5) -> Forecast {
        let today = day(today)
        let sorted = periods.filter { $0.start <= today }.sorted { $0.start < $1.start }
        let judged = judge(sorted, usualCycle: usualCycle)
        let counting = judged.filter { $0.verdict == .counts }
        let recent = counting.suffix(maxCyclesForAverage).map(\.length)
        let cycle = recent.isEmpty ? usualCycle : Int((Double(recent.reduce(0, +)) / Double(recent.count)).rounded())
        let lengths = Array(periodLengths(sorted, today: today).suffix(maxCyclesForAverage))
        var periodLength = lengths.isEmpty ? usualPeriod
            : Int((Double(lengths.reduce(0, +)) / Double(lengths.count)).rounded())
        // Nur eine Periode, und sie läuft noch: mindestens so lang wie im Fragebogen angegeben.
        if sorted.count == 1, mayContinue(sorted[0], today: today) { periodLength = max(periodLength, usualPeriod) }
        var f = Forecast(cycleLength: cycle, periodLength: periodLength, basedOnHistory: !recent.isEmpty,
                         recentCycles: recent, basisEnd: counting.last?.next)
        guard let last = sorted.last else { return f }
        if let newest = judged.last, newest.verdict == .looksMissing { f.missing = newest }
        // Nach einem positiven Test die Tage seit der alten Periode weiterzuzählen, hieße nichts.
        if last.hasPositiveTest, add(cycle, to: last.start) < today {
            f.awaitsPeriod = true
            return f
        }

        let cycleDay = days(from: last.start, to: today) + 1
        f.cycleDay = cycleDay
        if last.contains(today) { f.periodDay = cycleDay }

        let next = add(cycle, to: last.start)
        // Bleibt die Periode aus, zählt die App ehrlich weiter, statt still einen neuen Zyklus zu erfinden.
        if next < today, f.periodDay == nil { f.lateDays = days(from: next, to: today) }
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
        // Ist die Periode überfällig, stimmt die Annahme für diesen Zyklus nicht mehr: keine fruchtbaren Tage nennen.
        if f.lateDays == 0 {
            let spread = recent.count >= 2 ? (recent.max() ?? 0) - (recent.min() ?? 0) : 0
            f.ovulation = spread > 7 ? nil : ovulation
            if let window = fertileWindow(next: next, cycle: cycle, recent: recent) {
                f.fertile = max(window.lowerBound, last.start)...window.upperBound
            }
        }
        f.phase = phase(today: today, period: f.periodDay != nil, fertile: f.fertile, ovulation: ovulation, late: f.lateDays > 0)
        return f
    }

    /// Fruchtbare Tage vor der Periode, die `ahead` Zyklen nach der nächsten erwartet wird: fünf Tage vor bis einen Tag nach
    /// dem Eisprung. Schwanken die eigenen Zyklen, gilt das vom kürzesten bis zum längsten, ohne zwei eigene Zyklen drei Tage
    /// früher und später wie beim Beginn der Periode (`StartSpan`), mit jedem Zyklus voraus breiter.
    /// nil, wenn die Spanne für einen späteren Zyklus nichts mehr aussagt.
    static func fertileWindow(next: Date, cycle: Int, recent: [Int], ahead: Int = 0) -> ClosedRange<Date>? {
        var early = 0, late = 0
        if recent.count < 2 {
            early = StartSpan.marginWithoutHistory * (ahead + 1)
            late = early
        } else if recent.count >= 2, let lo = recent.min(), let hi = recent.max(), hi - lo > fertileTolerance {
            early = max(0, cycle - lo) * (ahead + 1)
            late = max(0, hi - cycle) * (ahead + 1)
        }
        let width = early + late + fertileBefore + fertileAfter + 1
        guard ahead == 0 || width <= maxFertileAhead else { return nil }
        let ovulation = add(ahead * cycle - lutealDays, to: next)
        return add(-fertileBefore - early, to: ovulation)...add(fertileAfter + late, to: ovulation)
    }

    /// Breiter als die üblichen sieben Tage: Die eigenen Zyklen schwanken, oder es gibt noch keine zwei.
    static func isWide(_ window: ClosedRange<Date>) -> Bool {
        days(from: window.lowerBound, to: window.upperBound) > fertileBefore + fertileAfter
    }

    static func phase(today: Date, period: Bool, fertile: ClosedRange<Date>?, ovulation: Date, late: Bool) -> CyclePhase {
        if period { return .period }
        if late { return .late }
        if let fertile, fertile.contains(today) { return .fertile }
        return today < ovulation ? .follicular : .luteal
    }

    /// Geschätzte fruchtbare Tage und Eisprünge für den Kalender, bis zu `cycles` Zyklen voraus. Überfällig: nichts.
    static func projected(periods: [PeriodSpan], today: Date, usualCycle: Int, usualPeriod: Int, cycles: Int = 3)
        -> (fertile: Set<Date>, ovulation: Set<Date>) {
        let f = forecast(periods: periods, today: today, usualCycle: usualCycle, usualPeriod: usualPeriod)
        guard let next = f.nextStart, let current = f.fertile, f.lateDays == 0 else { return ([], []) }
        var fe = Set<Date>(), ov = Set<Date>()
        for k in 0..<cycles {
            guard let window = k == 0 ? current : fertileWindow(next: next, cycle: f.cycleLength, recent: f.recentCycles, ahead: k) else { break }
            if f.ovulation != nil { ov.insert(add(k * f.cycleLength - lutealDays, to: next)) }
            for i in 0...max(0, days(from: window.lowerBound, to: window.upperBound)) { fe.insert(add(i, to: window.lowerBound)) }
        }
        return (fe, ov)
    }
}
