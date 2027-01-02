import CoreGraphics
import Foundation

// Der Zyklus wächst, die Periode ist die Blüte: das Bild der App. Unten beginnt der Zyklus, darüber steht heute. Von dort
// führen Triebe zu den Tagen, an denen die nächste Periode beginnen könnte. So ist die Schätzung schon als Bild eine
// Spanne und kein Versprechen. Hier nur die Rechnung, ohne Oberfläche (getestet in PflanzeTests).

/// Tage (1-basiert ab dem ersten Periodentag), an denen die nächste Periode beginnen könnte. Nie nur ein einzelner Tag:
/// mindestens ein Tag davor und danach, ohne zwei abgeschlossene Zyklen drei.
struct StartSpan: Equatable, Sendable {
    var first: Int
    var expected: Int
    var last: Int

    static let margin = 1
    static let marginWithoutHistory = 3

    static func make(_ f: Forecast) -> StartSpan {
        let expected = f.cycleLength + 1
        let recent = f.recentCycles
        guard recent.count >= 2, let shortest = recent.min(), let longest = recent.max() else {
            return StartSpan(first: max(2, expected - marginWithoutHistory), expected: expected,
                             last: expected + marginWithoutHistory)
        }
        return StartSpan(first: min(shortest + 1, expected - margin), expected: expected,
                         last: max(longest + 1, expected + margin))
    }

    /// Dieselbe Spanne als Kalendertage, nil ohne eingetragene Periode. `ahead` = so viele Zyklen weiter: Mit jedem Zyklus
    /// wächst die Unsicherheit, deshalb wird die Spanne breiter.
    static func dates(_ f: Forecast, ahead: Int = 0) -> ClosedRange<Date>? {
        guard let start = f.cycleStart else { return nil }
        let span = make(f), k = max(0, ahead) + 1
        return CycleMath.add((span.first - 1) * k, to: start)...CycleMath.add((span.last - 1) * k, to: start)
    }

    /// Wahrscheinlichster Tag, `ahead` Zyklen weiter.
    static func expectedDate(_ f: Forecast, ahead: Int = 0) -> Date? {
        f.cycleStart.map { CycleMath.add(f.cycleLength * (max(0, ahead) + 1), to: $0) }
    }
}

extension Forecast {
    /// Erster Tag des laufenden Zyklus.
    var cycleStart: Date? { nextStart.map { CycleMath.add(-cycleLength, to: $0) } }
}

/// Mögliche Anfänge der Periode im Kalender: dieselben Tage wie auf „Heute“, dazu zwei weitere Zyklen.
struct PossibleStarts: Equatable, Sendable {
    var likely: Set<Date> = []
    var possible: Set<Date> = []

    static let cycles = 3
    /// Überfällig: So viele Tage ab heute zeigt der Kalender als möglich. Weiter voraus lässt sich nichts sagen.
    static let lateDays = 7

    static func make(_ f: Forecast, today: Date) -> PossibleStarts {
        let now = CycleMath.day(today)
        guard let span = StartSpan.dates(f) else { return PossibleStarts() }
        if now > span.upperBound, f.periodDay == nil {
            return PossibleStarts(likely: [], possible: Set((0..<lateDays).map { CycleMath.add($0, to: now) }))
        }
        var result = PossibleStarts()
        for k in 0..<cycles {
            guard let days = StartSpan.dates(f, ahead: k), let likely = StartSpan.expectedDate(f, ahead: k) else { continue }
            var d = days.lowerBound
            while d <= days.upperBound {
                // Vergangene Tage ohne Periode sind nicht mehr möglich.
                if d >= now { if d == likely { result.likely.insert(d) } else { result.possible.insert(d) } }
                d = CycleMath.add(1, to: d)
            }
        }
        return result
    }
}

/// Kopf von „Heute“: eine große Angabe, die Einheit daneben und eine Zeile darunter. Ohne `figure` ist `title` ein Satz.
struct TodayHead: Equatable, Sendable {
    /// „5–7“, „3“, „Tag 3“; nil = nur ein Satz.
    var figure: String?
    var title: String
    var detail: String
    /// Auch der letzte Tag der Spanne ist vorbei.
    var isLate = false

    /// `fertile`: das fruchtbare Fenster, wenn es im Vordergrund steht (Kinderwunsch); dann zählt die Zahl bis dorthin.
    static func make(_ f: Forecast, today: Date, fertile: ClosedRange<Date>? = nil) -> TodayHead? {
        guard let day = f.cycleDay, let dates = StartSpan.dates(f) else { return nil }
        let span = StartSpan.make(f)
        let when = NoBreak.all(DayRange.text(dates))
        if let p = f.periodDay {
            return TodayHead(figure: T("today.fig.period", p), title: T("today.unit.period"), detail: T("today.head.next", when))
        }
        if day > span.last {
            let late = day - span.last
            return TodayHead(figure: "\(late)", title: late == 1 ? T("today.unit.late.one") : T("today.unit.late"),
                             detail: T("today.expectedWas", when), isLate: true)
        }
        if let fertile, let head = conceive(fertile, today: CycleMath.day(today)) { return head }
        if day >= span.first {
            return TodayHead(figure: nil, title: T("today.head.any"),
                             detail: T("today.head.until", NoBreak.all(dates.upperBound.dayMonth)))
        }
        return TodayHead(figure: range(span.first - day, span.last - day), title: T("unit.days"), detail: T("today.until"))
    }

    private static func conceive(_ window: ClosedRange<Date>, today: Date) -> TodayHead? {
        if window.contains(today) {
            return TodayHead(figure: nil, title: T("phase.fertile"),
                             detail: T("today.fertile.until", NoBreak.all(window.upperBound.dayMonth)))
        }
        let days = CycleMath.days(from: today, to: window.lowerBound)
        guard days > 0 else { return nil }
        let isWide = CycleMath.isWide(window)
        return TodayHead(figure: "\(days)", title: days == 1 ? T("unit.day") : T("unit.days"),
                         detail: isWide ? T("today.untilFertile.early") : T("today.untilFertile"))
    }

    /// „5–7“ mit feiner Luft um den Strich; gleiche Werte nur einmal.
    static func range(_ a: Int, _ b: Int) -> String {
        a == b ? "\(a)" : "\(a)\u{200A}–\u{200A}\(b)"
    }

    /// Zum Vorlesen: „5 bis 7 Tage bis zur Periode, geschätzt“.
    var spoken: String {
        let number = figure.map { $0.replacingOccurrences(of: "\u{200A}–\u{200A}", with: " – ") + " " } ?? ""
        return number + title + ", " + detail
    }
}

/// Was die Pflanze zeigt.
struct PlantModel: Equatable, Sendable {
    /// Vor der Spanne oder darin, danach überfällig, oder die Periode läuft.
    enum Stage: Equatable, Sendable { case waiting, late, period }

    /// Erster Tag des Zyklus.
    var start: Date
    var today: Int
    /// Blutung je Periodentag ab Tag 1, nil = eingetragen ohne Stärke.
    var flows: [Flow?]
    var fertile: ClosedRange<Int>?
    var span: StartSpan
    var stage: Stage
    /// Kinderwunsch: Die fruchtbaren Tage stehen groß in der Mitte, die nächste Periode nur klein darüber.
    var isFertileFocus = false

    static func make(spans: [PeriodSpan], flows: [Date: Flow], forecast f: Forecast, showFertile: Bool,
                     focusFertile: Bool = false) -> PlantModel? {
        guard let last = spans.max(by: { $0.start < $1.start }), let cycleDay = f.cycleDay else { return nil }
        let today = max(1, cycleDay), span = StartSpan.make(f)
        let stage: Stage = f.periodDay != nil ? .period : today > span.last ? .late : .waiting
        var fertile: ClosedRange<Int>?
        // Überfällig zählt nur noch, dass jeden Tag etwas möglich ist, während der Periode nur die Periode.
        if showFertile, stage == .waiting, let window = f.fertile {
            // Bei schwankenden Zyklen reicht das Fenster bis in die Periode; deren Tage gehören der Blüte.
            let a = max(last.length + 1, CycleMath.days(from: last.start, to: window.lowerBound) + 1)
            let b = CycleMath.days(from: last.start, to: window.upperBound) + 1
            if a <= b { fertile = a...b }
        }
        let days: [Flow?] = (0..<max(1, last.length)).map { flows[CycleMath.add($0, to: last.start)] }
        let isFocus = focusFertile && fertile.map { $0.lowerBound > days.count && $0.upperBound >= today } == true
        return PlantModel(start: last.start, today: today, flows: days, fertile: fertile, span: span, stage: stage,
                          isFertileFocus: isFocus)
    }

    var periodDays: Int { flows.count }
    var lastDay: Int { max(today, span.last) }

    func date(_ day: Int) -> Date { CycleMath.add(day - 1, to: start) }

    /// Kinderwunsch: Die fruchtbaren Tage reichen bis in die Tage, an denen die Periode schon beginnen könnte. Das sieht ohne
    /// Erklärung wie ein Widerspruch aus; sie steht hinter dem Info-Zeichen (`PlantText.overlap`).
    var hasOverlap: Bool { isFertileFocus && (fertile?.upperBound ?? 0) >= span.first }

    /// Fruchtbare Tage, die noch kommen (heute zählt als erreicht).
    var fertileAhead: [Int] { fertile.map { $0.filter { $0 > today } } ?? [] }
    /// Fruchtbare Tage bis heute; Periodentage gehören der Blüte.
    var fertilePassed: [Int] { fertile.map { $0.filter { $0 <= today && $0 > periodDays } } ?? [] }

    enum Tone: Equatable, Sendable { case period, fertile, possible, plain }

    func tone(_ day: Int) -> Tone {
        if day <= periodDays { return .period }
        if day >= span.first, day <= span.last, day >= today { return .possible }
        if fertile?.contains(day) == true { return .fertile }
        return .plain
    }
}

/// Lage der Pflanze. Die Zeit wächst nach oben: Tag 1 unten, darüber heute, ganz oben die möglichen Anfänge.
struct PlantLayout: Equatable, Sendable {
    /// Eine Umrissblüte für einen möglichen Beginn.
    struct Top: Equatable, Sendable {
        var day: Int
        var center: CGPoint
        var radius: CGFloat
        var isLikely: Bool
    }

    let model: PlantModel
    /// Mitte des Stiels.
    let x: CGFloat
    let todayY: CGFloat
    /// Hier teilt sich der Stiel in die Triebe.
    let fork: CGFloat
    let tops: [Top]
    /// Vergangene mögliche Tage am Stiel (nur überfällig).
    let passed: [Top]
    let bottom: CGFloat
    /// Vor der Periode: unter „Heute“ je Zeichen eine Zeile, links wann, rechts was. nil = dieses Bild hat keine Zeilen.
    let past: PastRows?
    /// Laufende Periode: Platz für „Tag 2 / stark“ neben jeder Blüte.
    let labelsPeriodDays: Bool
    private let anchors: [Anchor]

    /// Senkrechte Lage der Zeilen unter „Heute“, das Jüngste oben.
    struct PastRows: Equatable, Sendable {
        var entry: CGFloat?
        var fertile: CGFloat?
        var period: CGFloat
    }

    private struct Anchor: Equatable, Sendable {
        var day: Int
        var y: CGFloat
    }

    static let gap: CGFloat = 28
    /// Abstand der Worte links und rechts von der Mitte des Stiels.
    static let columnGap: CGFloat = 22
    static let periodStep: CGFloat = 11
    /// Überfällig steht oben nur eine Blüte; dort haben die Tage der Periode mehr Platz.
    static let latePeriodStep: CGFloat = 13
    static let dotStep: CGFloat = 8
    /// Kinderwunsch: Abstand der fruchtbaren Tage.
    static let focusStep: CGFloat = 28
    /// Breite der hellblauen Fläche; beim Kinderwunsch stehen die Tage als Ziffern darin.
    static let bandWidth: CGFloat = 18
    static let focusBandWidth: CGFloat = 32
    /// Ab so vielen fruchtbaren Tagen stehen keine Ziffern mehr in der Fläche, nur noch Anfang und Ende daneben.
    static let wideDays = 10
    /// Höchste Pflanze zum Kinderwunsch.
    static let focusHeight: CGFloat = 420
    /// Kinderwunsch: Lage des ersten fruchtbaren Tages.
    private let focusBase: CGFloat
    /// Abstand der fruchtbaren Tage. Bei einem breiten Fenster rücken sie zusammen, damit die Pflanze ins Bild passt.
    let focusSpacing: CGFloat
    let dotSpacing: CGFloat

    /// So hoch ist das kleinste iPhone höchstens; dort rückt das Bild zusammen, damit es über den Knöpfen Platz hat.
    static let compactScreen: CGFloat = 700

    /// Kinderwunsch: So hoch wird oder so flach bleibt die Pflanze, wenn sie den freien Platz über den Knöpfen füllt.
    static let focusRoom: ClosedRange<CGFloat> = 290...560
    /// Darunter rücken Blüte, Fläche und Periode zusammen.
    static let focusTight: CGFloat = 400

    /// `entryDay`: Tag des letzten Eintrags, der als Blatt am Stiel hängt. `room`: freie Höhe über den Knöpfen (nur Kinderwunsch);
    /// nil = noch nicht gemessen.
    init(_ model: PlantModel, width: CGFloat = 393, entryDay: Int? = nil, isCompact: Bool = false, room: CGFloat? = nil) {
        self.model = model
        // Ohne Eintrag stehen links nur kurze Angaben: Der Stiel rückt dorthin, und die Worte rechts haben mehr Platz.
        let isShifted: Bool = model.isFertileFocus && entryDay == nil && room != nil
        x = (width / 2).rounded(.down) - (isShifted ? 34 : 10)
        let today = model.today
        dotSpacing = min(Self.dotStep, 54 / CGFloat(max(1, model.fertileAhead.count - 1)))
        let bloomed = min(model.periodDays, max(0, today - 1))
        var anchors: [Anchor] = []
        if model.isFertileFocus, let fertile = model.fertile {
            let target: CGFloat? = room.map { min(max($0, Self.focusRoom.lowerBound), Self.focusRoom.upperBound) }
            let isTight: Bool = target.map { $0 < Self.focusTight } ?? false
            // Mitte des letzten fruchtbaren Tages.
            let head: CGFloat = isTight ? 68 : 88
            let periodStep: CGFloat = isTight ? 8 : Self.periodStep
            fork = isTight ? 50 : 64
            past = nil
            tops = [Top(day: model.span.expected, center: CGPoint(x: x, y: isTight ? 24 : 34), radius: isTight ? 16 : 18, isLikely: true)]
            passed = []
            labelsPeriodDays = false
            let isBefore = today < fertile.lowerBound
            let lowDay = isBefore ? today : fertile.lowerBound
            let between = max(0, lowDay - 1 - bloomed)
            let step = between == 0 ? 0 : min(6.2, (isTight ? 14 : 30) / CGFloat(between))
            // Ein breites Fenster nutzt die Höhe, die der Rest der Pflanze frei lässt.
            let below: CGFloat = 26 + CGFloat(between) * step + CGFloat(max(0, bloomed - 1)) * periodStep + 16
            let rest: CGFloat = head + (isBefore ? 34 : 0) + below
            let usual = 6 * Self.focusStep
            let steps = CGFloat(max(1, fertile.count - 1))
            if let target {
                // Mit Ziffern höchstens 40 Punkte je Tag, damit die Reihe eine Reihe bleibt, und nie so eng, dass sie sich berühren.
                let most: CGFloat = fertile.count < Self.wideDays ? 40 : 60
                let least: CGFloat = fertile.count < Self.wideDays ? 19 : 2
                focusSpacing = min(most, max(least, (target - rest) / steps))
            } else {
                let length = fertile.count < Self.wideDays ? usual : min(248, max(usual, Self.focusHeight - rest))
                focusSpacing = min(Self.focusStep, length / steps)
            }
            let base = head + CGFloat(fertile.count - 1) * focusSpacing
            focusBase = base
            // Tiefster Punkt über dem Stück bis zur Periode: heute oder der erste fruchtbare Tag.
            let low = isBefore ? base + 34 : base
            let now = isBefore ? low : base - CGFloat(today - fertile.lowerBound) * focusSpacing
            todayY = now
            anchors = [Anchor(day: today, y: now)]
            if today > lowDay { anchors.append(Anchor(day: lowDay, y: low)) }
            if between > 0 { anchors.append(Anchor(day: lowDay - 1, y: low + 26)) }
            anchors += Self.period(bloomed, from: low + 26 + CGFloat(between) * step, step: periodStep)
        } else if model.stage == .late {
            focusBase = 0
            focusSpacing = Self.focusStep
            todayY = 118
            fork = 87
            past = nil
            let span = model.span
            tops = [Top(day: today, center: CGPoint(x: x, y: 44), radius: 34, isLikely: true)]
            let days: [(Int, CGFloat, CGFloat)] = [(span.last, 164, 1), (span.expected, 188, -1), (span.first, 212, 1)]
            let stem = x
            passed = days.map { Top(day: $0.0, center: CGPoint(x: stem + $0.2 * 33, y: $0.1 - 3), radius: 12.5, isLikely: false) }
            anchors = [Anchor(day: today, y: 118), Anchor(day: span.last, y: 164), Anchor(day: span.expected, y: 188),
                       Anchor(day: span.first, y: 212)]
            let between = max(1, span.first - bloomed)
            let top = 212 + CGFloat(between) * min(2.7, 50 / CGFloat(between))
            anchors += Self.period(bloomed, from: top, step: Self.latePeriodStep)
            labelsPeriodDays = false
        } else {
            focusBase = 0
            focusSpacing = Self.focusStep
            let ahead = !model.fertileAhead.isEmpty
            // Was kommt, hat den meisten Platz; das Vergangene darunter rückt zusammen.
            let split: CGFloat = isCompact ? 196 : ahead ? 208 : 226
            fork = split
            let now: CGFloat = split + (ahead ? 92 : 4)
            todayY = now
            let span = model.span
            let small: CGFloat = isCompact ? 26 : 30
            let large: CGFloat = isCompact ? 42 : 48
            let early = CGPoint(x: x - 120, y: isCompact ? 120 : 138)
            let middle = CGPoint(x: x, y: isCompact ? 96 : 104)
            let late = CGPoint(x: x + 136, y: isCompact ? 66 : 70)
            tops = [Top(day: span.first, center: early, radius: small, isLikely: false),
                    Top(day: span.expected, center: middle, radius: large, isLikely: true),
                    Top(day: span.last, center: late, radius: small, isLikely: false)]
            passed = []
            anchors = [Anchor(day: today, y: now)]
            if model.stage == .period {
                let count = max(1, bloomed)
                let step = min(36, 72 / CGFloat(max(1, count - 1)))
                labelsPeriodDays = step >= 34
                past = nil
                anchors += Self.period(bloomed, from: now + 44, step: step)
            } else {
                labelsPeriodDays = false
                let below = Self.pastRows(model, now: now, entryDay: entryDay, isCompact: isCompact)
                past = below.rows
                anchors += below.anchors
            }
        }
        bottom = (anchors.last?.y ?? todayY) + 12
        self.anchors = anchors
    }

    /// Was unter „Heute“ liegt: letzter Eintrag und fruchtbare Tage in ihrer Reihenfolge, zuletzt der Beginn der Periode. Die
    /// Zeilen stehen in festen Abständen, damit nie zwei ineinander laufen; die Tage dazwischen verteilen sich.
    private static func pastRows(_ model: PlantModel, now: CGFloat, entryDay: Int?,
                                 isCompact: Bool) -> (rows: PastRows, anchors: [Anchor]) {
        let today = model.today
        let days: [Int] = model.fertilePassed
        // Kommen noch fruchtbare Tage, stehen die Worte dazu schon über „Heute“.
        let hasRow = model.fertileAhead.isEmpty && !days.isEmpty
        let own: Int? = entryDay.flatMap { $0 > model.periodDays ? min($0, today) : nil }
        let first: CGFloat = isCompact ? 30 : 36
        // Der Eintrag hat bis zu zwei Zeilen.
        let entryStep: CGFloat = isCompact ? 42 : 50
        let fertileStep: CGFloat = isCompact ? 30 : 42
        let half: CGFloat = isCompact ? 8 : 12
        var y: CGFloat = now + first
        var entryY: CGFloat?
        var fertileY: CGFloat?
        let isEntryOlder: Bool = own.map { day in days.last.map { day < $0 } ?? false } ?? false
        if hasRow, isEntryOlder {
            fertileY = y
            y += fertileStep
        }
        if own != nil {
            entryY = y
            y += entryStep
        }
        if hasRow, !isEntryOlder {
            fertileY = y
            y += fertileStep
        }
        if own == nil, !hasRow { y += 20 }
        var anchors: [Anchor] = []
        if let own, own < today, let entryY { anchors.append(Anchor(day: own, y: entryY)) }
        if let oldest = days.first, let newest = days.last {
            if let fertileY, newest < today, newest != own { anchors.append(Anchor(day: newest, y: fertileY - half)) }
            if oldest < newest, oldest != own {
                // Liegt der Eintrag mitten in den fruchtbaren Tagen, reicht die Fläche bis unter sein Blatt.
                let isInside: Bool = own.map { $0 > oldest && $0 < newest } ?? false
                var end: CGFloat = now + first / 3
                if isInside, let entryY { end = entryY + half } else if let fertileY { end = fertileY + half }
                anchors.append(Anchor(day: oldest, y: end))
            }
        }
        let lastPeriodDay: Int = min(model.periodDays, today - 1)
        if lastPeriodDay > 1 { anchors.append(Anchor(day: lastPeriodDay, y: y - 14)) }
        anchors.append(Anchor(day: 1, y: y))
        anchors.sort { $0.day > $1.day }
        return (PastRows(entry: entryY, fertile: fertileY, period: y), anchors)
    }

    /// Periodentage: letzter oben, Tag 1 unten.
    private static func period(_ count: Int, from top: CGFloat, step: CGFloat) -> [Anchor] {
        guard count > 0 else { return [] }
        return (0..<count).map { Anchor(day: count - $0, y: top + CGFloat($0) * step) }
    }

    var height: CGFloat { bottom + 4 }

    /// Senkrechte Lage eines Tages am Stiel (Tag 1 bis heute).
    func y(_ day: Int) -> CGFloat {
        guard let newest = anchors.first, let oldest = anchors.last else { return todayY }
        if day >= newest.day { return newest.y }
        if day <= oldest.day { return oldest.y }
        for (upper, lower) in zip(anchors, anchors.dropFirst()) where day <= upper.day && day >= lower.day {
            guard upper.day > lower.day else { return upper.y }
            let share = CGFloat(upper.day - day) / CGFloat(upper.day - lower.day)
            return upper.y + (lower.y - upper.y) * share
        }
        return todayY
    }

    /// Punkt eines fruchtbaren Tages, der noch kommt: zwischen heute und der Teilung, der nächste unten.
    func aheadY(_ day: Int) -> CGFloat {
        if model.isFertileFocus, let first = model.fertile?.lowerBound {
            return focusBase - CGFloat(day - first) * focusSpacing
        }
        guard let first = model.fertileAhead.first else { return fork }
        return todayY - 30 - CGFloat(day - first) * dotSpacing
    }

    /// Oberes und unteres Ende der hellblauen Fläche: alle fruchtbaren Tage in einem Stück, auch wenn heute dazwischen liegt.
    var fertileBand: (top: CGFloat, bottom: CGFloat)? {
        let ys = model.fertilePassed.map { y($0) } + model.fertileAhead.map { aheadY($0) }
        guard let top = ys.min(), let bottom = ys.max() else { return nil }
        let end: CGFloat = model.isFertileFocus ? 15 : 6
        return (top - end, bottom + end)
    }

    /// Breite der hellblauen Fläche: mit Ziffern breiter als ohne.
    var fertileWidth: CGFloat {
        guard model.isFertileFocus else { return Self.bandWidth }
        return (model.fertile?.count ?? 0) < Self.wideDays ? Self.focusBandWidth : 28
    }

    /// Kinderwunsch: Jeder Tag hat seine Ziffer oder, bei einem breiten Fenster, keiner. Eine Reihe mit Lücken läse sich wie
    /// ein Fehler.
    func hasNumber(_ day: Int) -> Bool {
        guard let days = model.fertile else { return false }
        return days.contains(day) && days.count < Self.wideDays
    }

    struct FertileEnd: Equatable, Sendable {
        var day: Int
        var y: CGFloat
    }

    /// Kinderwunsch: Anfang (unten) und Ende (oben) der fruchtbaren Tage, die links neben der Fläche mit Monat stehen. Leer,
    /// wenn dort der letzte Eintrag hängt (`entryY`); dann steht die Spanne rechts.
    func fertileEnds(entryY: CGFloat?) -> [FertileEnd] {
        guard model.isFertileFocus, let days = model.fertile else { return [] }
        let ends = [days.lowerBound, days.upperBound].map { day in
            FertileEnd(day: day, y: focusBase - CGFloat(day - days.lowerBound) * focusSpacing)
        }
        // Der Eintrag hat bis zu vier Zeilen und beginnt 13 Punkte über seinem Tag.
        let isFree = entryY.map { entry in ends.allSatisfy { $0.y < entry - 24 || $0.y > entry + 76 } } ?? true
        return isFree ? ends : []
    }

    /// Tag, der dem Finger am nächsten liegt.
    func day(at point: CGPoint) -> Int {
        if model.stage != .late, point.y < fork {
            let nearest = tops.min { hypot($0.center.x - point.x, $0.center.y - point.y) < hypot($1.center.x - point.x, $1.center.y - point.y) }
            return nearest?.day ?? model.today
        }
        var candidates = (1...model.today).map { (day: $0, y: y($0)) }
        candidates += model.fertileAhead.map { (day: $0, y: aheadY($0)) }
        return candidates.min { abs($0.y - point.y) < abs($1.y - point.y) }?.day ?? model.today
    }
}
