import CoreGraphics
import Foundation

// Die Linie, die sich teilt: das Bild der App. Bis heute ist der Zyklus geschehen, also eine einzige breite Linie. Ab
// heute teilt sie sich in Arme, einen je Länge, die deine letzten Zyklen wirklich hatten. So ist die Schätzung schon als
// Bild eine Spanne und kein Versprechen. Hier nur die Rechnung, ohne Oberfläche (getestet in TagebuchTests).

/// Tage (1-basiert ab dem ersten Periodentag), an denen die nächste Periode beginnen könnte. Nie nur ein einzelner Tag:
/// mindestens ein Tag davor und danach, ohne zwei abgeschlossene Zyklen drei.
struct StartSpan: Equatable, Sendable {
    var first: Int
    var expected: Int
    var last: Int
    /// `first` und `last` liegen genau auf dem kürzesten bzw. längsten der letzten Zyklen (sonst nur vorsichtshalber weiter).
    var firstIsMeasured = false
    var lastIsMeasured = false

    static let margin = 1
    static let marginWithoutHistory = 3

    static func make(_ f: Forecast) -> StartSpan {
        let expected = f.cycleLength + 1
        let recent = f.recentCycles
        guard recent.count >= 2, let shortest = recent.min(), let longest = recent.max() else {
            return StartSpan(first: max(2, expected - marginWithoutHistory), expected: expected,
                             last: expected + marginWithoutHistory)
        }
        let first = min(shortest + 1, expected - margin), last = max(longest + 1, expected + margin)
        return StartSpan(first: first, expected: expected, last: last, firstIsMeasured: first == shortest + 1,
                         lastIsMeasured: last == longest + 1)
    }

    /// Dieselbe Spanne als Kalendertage, nil ohne eingetragene Periode.
    static func dates(_ f: Forecast) -> ClosedRange<Date>? {
        guard let start = f.cycleStart else { return nil }
        let span = make(f)
        return CycleMath.add(span.first - 1, to: start)...CycleMath.add(span.last - 1, to: start)
    }

    /// Tage der Spanne ab heute, die vor dem erwarteten Tag liegen (im Kalender eine einzelne dünne Linie).
    static func earlyDays(_ f: Forecast, today: Date) -> Set<Date> {
        guard let next = f.nextStart, let span = dates(f) else { return [] }
        var result = Set<Date>()
        var d = max(span.lowerBound, CycleMath.day(today))
        while d < next, d <= span.upperBound {
            result.insert(d)
            d = CycleMath.add(1, to: d)
        }
        return result
    }
}

extension Forecast {
    /// Erster Tag des laufenden Zyklus.
    var cycleStart: Date? { nextStart.map { CycleMath.add(-cycleLength, to: $0) } }
}

/// Überschrift und Zeile darunter auf „Heute“. Immer eine Spanne, nie ein einzelner fester Tag.
struct TodayHeadline: Equatable, Sendable {
    var title: String
    var detail: String
    /// Auch der letzte Tag der Spanne ist vorbei.
    var isLate = false

    static func make(_ f: Forecast) -> TodayHeadline? {
        guard let day = f.cycleDay, let dates = StartSpan.dates(f) else { return nil }
        let span = StartSpan.make(f)
        let when = NoBreak.all(DayRange.text(dates))
        if let p = f.periodDay {
            return TodayHeadline(title: NoBreak.lastWord(T("today.head.period", p)), detail: T("today.head.next", when))
        }
        if day > span.last {
            let late = day - span.last
            return TodayHeadline(title: late == 1 ? T("today.late.one") : T("today.late", late),
                                 detail: T("today.expectedWas", when), isLate: true)
        }
        if day >= span.first {
            return TodayHeadline(title: T("today.head.any"),
                                 detail: T("today.head.until", NoBreak.all(dates.upperBound.dayMonth)))
        }
        return TodayHeadline(title: NoBreak.numbers(T("today.head.in", span.first - day, span.last - day)),
                             detail: T("today.head.dates", when))
    }
}

/// Was die Linie zeigt: eingetragene Periode, geschätzte fruchtbare Tage, heute und je möglichem Ende ein Arm.
struct BranchModel: Equatable, Sendable {
    /// Ein möglicher Beginn der nächsten Periode. `weight`: wie viele der letzten Zyklen dort geendet hätten.
    struct Arm: Equatable, Sendable {
        var day: Int
        var weight: Double
    }

    /// Erster Tag des Zyklus.
    var start: Date
    var today: Int
    var periodDays: Int
    var fertile: ClosedRange<Int>?
    /// Nach Tagen geordnet, frühester zuerst.
    var arms: [Arm]
    var span: StartSpan

    static func make(spans: [PeriodSpan], forecast f: Forecast, showFertile: Bool) -> BranchModel? {
        guard let last = spans.max(by: { $0.start < $1.start }), let today = f.cycleDay else { return nil }
        let span = StartSpan.make(f)
        var weights: [Int: Double] = [:]
        if f.recentCycles.count >= 2 {
            for length in f.recentCycles { weights[length + 1, default: 0] += 1 }
        } else {
            weights[span.expected] = 1
        }
        // Enden, die kein Zyklus belegt, bekommen nur einen schmalen Arm.
        for day in [span.first, span.expected, span.last] where weights[day] == nil { weights[day] = 0.5 }
        let arms = weights.sorted { $0.key < $1.key }.map { Arm(day: $0.key, weight: $0.value) }
        var fertile: ClosedRange<Int>?
        if showFertile, let window = f.fertile {
            let a = max(1, CycleMath.days(from: last.start, to: window.lowerBound) + 1)
            let b = CycleMath.days(from: last.start, to: window.upperBound) + 1
            if a <= b { fertile = a...b }
        }
        return BranchModel(start: last.start, today: max(1, today), periodDays: max(1, last.length), fertile: fertile,
                           arms: arms, span: span)
    }

    /// Erfundenes Beispiel (Begrüßung, leere Startseite): sechs Zyklen mit 28 bis 30 Tagen, heute ist Tag 24.
    static func example(today: Date) -> BranchModel {
        BranchModel(start: CycleMath.add(-23, to: today), today: 24, periodDays: 5, fertile: 11...17,
                    arms: [Arm(day: 29, weight: 2), Arm(day: 30, weight: 3), Arm(day: 31, weight: 1)],
                    span: StartSpan(first: 29, expected: 30, last: 31, firstIsMeasured: true, lastIsMeasured: true))
    }

    var lastDay: Int { max(today, span.last) }

    func date(_ day: Int) -> Date { CycleMath.add(day - 1, to: start) }

    enum Tone: Equatable, Sendable { case period, fertile, possible, plain }

    func tone(_ day: Int) -> Tone {
        if day <= periodDays { return .period }
        if day >= span.first, day <= span.last, day >= today { return .possible }
        if fertile?.contains(day) == true { return .fertile }
        return .plain
    }
}

/// Lage der Linie: von oben (Tag 1) nach unten. Vergangenes ist gestaucht, die Tage bis zur Periode und die Spanne haben
/// mehr Platz, damit ihre Beschriftung nebeneinander passt.
struct BranchLayout: Equatable, Sendable {
    let model: BranchModel
    /// Letzter Tag des gestauchten Teils.
    private let knee: Int
    private let past: CGFloat
    private let gap: CGFloat
    /// Höhe eines Tages innerhalb der Spanne.
    private let step: CGFloat
    private let tail: CGFloat

    static let top: CGFloat = 16
    static let trunk: CGFloat = 18

    init(_ model: BranchModel) {
        self.model = model
        let first = max(2, model.span.first), last = max(first, model.span.last)
        knee = max(1, min(model.today, first - 1))
        past = knee <= 1 ? 0 : min(112, 28 + CGFloat(knee - 1) * 4)
        gap = min(150, max(40, CGFloat(first - knee) * 23))
        step = last == first ? 0 : min(34, 190 / CGFloat(last - first))
        tail = model.today > last ? min(110, CGFloat(model.today - last) * 24) : 0
    }

    /// Senkrechte Lage der Tagesmitte.
    func y(_ day: Int) -> CGFloat {
        let first = max(2, model.span.first), last = max(first, model.span.last)
        let d = min(max(day, 1), model.lastDay)
        if d <= knee { return Self.top + (knee > 1 ? CGFloat(d - 1) / CGFloat(knee - 1) * past : 0) }
        if d <= first { return Self.top + past + CGFloat(d - knee) / CGFloat(first - knee) * gap }
        let inner = Self.top + past + gap + CGFloat(min(d, last) - first) * step
        guard d > last, model.today > last else { return inner }
        return inner + CGFloat(d - last) / CGFloat(model.today - last) * tail
    }

    var height: CGFloat { y(model.lastDay) + 16 }

    /// Tag, der dem Finger am nächsten liegt.
    func day(atY y: CGFloat) -> Int {
        (1...model.lastDay).min { abs(self.y($0) - y) < abs(self.y($1) - y) } ?? 1
    }

    /// Ein Arm: wo er aus der Linie kommt, wo er endet und wie breit er ist.
    struct ArmLine: Equatable, Sendable {
        var day: Int
        var fromX: CGFloat
        var from: CGFloat
        var toX: CGFloat
        var to: CGFloat
        var width: CGFloat
    }

    /// Arme der Tage nach heute; der längste läuft gerade weiter, der früheste biegt am weitesten ab. Zusammen sind sie so
    /// breit wie die Linie, aus der sie kommen.
    func armLines(trunkX: CGFloat) -> [ArmLine] {
        let open = model.arms.filter { $0.day > model.today }
        guard !open.isEmpty else { return [] }
        let weights: Double = open.map(\.weight).reduce(0, +)
        let total = CGFloat(weights)
        let spread = open.count > 1 ? min(38, 120 / CGFloat(open.count - 1)) : 0
        let start = y(max(knee, min(model.today, model.lastDay)))
        var offset = -Self.trunk / 2
        var result: [ArmLine] = []
        for (index, arm) in open.reversed().enumerated() {
            let share = Self.trunk * CGFloat(arm.weight) / total
            let x = trunkX + offset + share / 2
            offset += share
            result.append(ArmLine(day: arm.day, fromX: x, from: start, toX: index == 0 ? x : trunkX + spread * CGFloat(index),
                                  to: y(arm.day), width: max(3.5, share)))
        }
        return result
    }

    /// Welche Beschriftungen nebeneinander passen: nach Wichtigkeit geordnet, weiter hinten stehende weichen aus.
    func fitting(_ days: [Int], minDistance: CGFloat) -> [Int] {
        var kept: [Int] = []
        for day in days where day >= 1 && day <= model.lastDay && !kept.contains(day) {
            if kept.allSatisfy({ abs(y($0) - y(day)) >= minDistance }) { kept.append(day) }
        }
        return kept
    }
}
