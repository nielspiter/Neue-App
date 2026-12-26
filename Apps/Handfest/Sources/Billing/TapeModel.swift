import Foundation

/// Das Maßband als Liste: je Fälligkeitstag eine Haltestelle, dazwischen ein Strich je Tag. Reine Rechnung ohne Oberfläche.
///
/// Die Regeln für echte Daten:
/// - Gleicher Tag: ein Datum, mehrere Rechnungen stehen darunter gebündelt in einer Zeile, die sich aufklappen lässt (`lines`).
/// - Ein Tag ist auf der ganzen Leiste gleich hoch. Jeder Tag hat seinen Strich.
/// - Dicht beieinander: Braucht ein Eintrag mehr Platz als seine Tage, wächst das Maß der ganzen Leiste mit (`scale`).
/// - Durchtrennt wird nur eine lange Strecke ohne Einträge, frühestens ab `leastCut` Tagen (z. B. 60 Tage Verzug); sie nennt ihre Tage und ihr Ende (`gapLines`).
///   Braucht ein kürzeres Stück mehr Platz (aufgeklapptes Bündel), dehnt sich nur dieses Stück, ohne Lücke.
struct TapeModel: Equatable {
    struct Entry: Identifiable, Equatable {
        var id: UUID
        var due: Date?
        var cents: Int
        /// Noch nicht gesendet: gestrichelt, nie überfällig, zählt nicht mit.
        var isPlanned = false
    }

    struct Stop: Identifiable, Equatable {
        /// Tage ab heute (negativ = vorbei, 0 = Heute).
        let day: Int
        let entries: [Entry]
        /// Tage bis zur nächsten Haltestelle; `nil` bei der letzten.
        let daysToNext: Int?
        let isSqueezed: Bool
        /// So hoch ist das Stück im Grundmaß.
        let minHeight: CGFloat
        var id: Int { day }
        var isToday: Bool { day == 0 }
        var isLate: Bool { day < 0 }
    }

    /// Was an einem Tag untereinander steht: ein Eintrag oder mehrere Rechnungen in einer Zeile.
    enum Line: Identifiable, Equatable {
        case single(Entry), bundle([Entry])

        var entries: [Entry] {
            switch self {
            case .single(let entry): [entry]
            case .bundle(let entries): entries
            }
        }
        var id: String {
            switch self {
            case .single(let entry): entry.id.uuidString
            case .bundle: "bundle"
            }
        }
    }

    /// Kürzere Strecken stehen immer ganz im Maß.
    static let leastCut = 7

    /// Unter „Heute“ bleibt mindestens so viel Platz, dass die Kapsel kein Datum berührt.
    static let clearance: CGFloat = 40

    let stops: [Stop]
    /// Punkte je Tag im Grundmaß; dicht gedrängt wird es größer.
    let pace: CGFloat
    /// So viele Tage am Stück stehen höchstens im Maß da.
    let longest: Int
    /// Höher wird ein Tag nie: eine Zeile ohne Knopf.
    static let most: CGFloat = 66

    /// `pace`: Punkte je Tag, `longest`: so viele Tage am Stück stehen im Maßstab da.
    init(_ entries: [Entry], today: Date, pace: CGFloat = 16, longest: Int = 12) {
        self.pace = pace
        self.longest = longest
        var byDay: [Int: [Entry]] = [0: []]
        for entry in entries {
            // Ohne Datum (nur bei alten Daten) zählt der Eintrag zu heute; ein Entwurf ist nie überfällig.
            var day = entry.due.map { today.days(to: $0) } ?? 0
            if entry.isPlanned { day = max(0, day) }
            byDay[day, default: []].append(entry)
        }
        let days = byDay.keys.sorted()
        stops = days.enumerated().map { index, day in
            let gap = index + 1 < days.count ? days[index + 1] - day : nil
            let isSqueezed = (gap ?? 0) > longest
            var height: CGFloat = 0
            if let gap { height = CGFloat(isSqueezed ? longest / 2 : gap) * pace }
            if day == 0 { height = max(height, Self.clearance) }
            return Stop(day: day, entries: byDay[day] ?? [], daysToNext: gap, isSqueezed: isSqueezed, minHeight: height)
        }
    }

    /// Das Maß der Leiste und die Höhe jedes Stücks.
    struct Scale: Equatable {
        /// Punkte je Tag auf allen Stücken, die weder durchtrennt noch gedehnt sind.
        let pace: CGFloat
        let heights: [CGFloat]
        let isCut: [Bool]
    }

    /// Aus dem Platz, den die Einträge brauchen, das Maß der ganzen Leiste. Mit den fertigen Höhen gerufen kommt dasselbe heraus;
    /// so zeichnet das Band genau, was `TapeColumn` angeordnet hat.
    /// - `isEven`: ein Maß für alle. Bei sehr großer Schrift hat jedes Stück sein eigenes, sonst wäre die Leiste endlos lang.
    /// - `above`: So viele Punkte des ersten Stücks stehen schon in der Zeichnung darüber (Seite „… hat bezahlt.“). Dann gilt fest
    ///   deren Maß `pace`; was nicht hineinpasst, dehnt nur sein eigenes Stück.
    func scale(contents: [CGFloat], isEven: Bool, above: CGFloat? = nil) -> Scale {
        func isContinued(_ index: Int) -> Bool { above != nil && index == 0 }
        func full(_ days: Int, _ index: Int, _ pace: CGFloat) -> CGFloat { CGFloat(days) * pace - (isContinued(index) ? above ?? 0 : 0) }
        let needs = stops.enumerated().map { index, stop -> CGFloat in
            let content = index < contents.count ? contents[index] : 0
            return stop.isToday && !isContinued(index) ? max(content, Self.clearance) : content
        }
        let short = CGFloat(longest / 2) * pace
        guard isEven else {
            let heights = stops.enumerated().map { index, stop -> CGFloat in
                guard let days = stop.daysToNext else { return needs[index] }
                return max(needs[index], stop.isSqueezed ? short : full(days, index, pace))
            }
            return Scale(pace: pace, heights: heights, isCut: stops.map(\.isSqueezed))
        }
        func fits(_ index: Int) -> Bool {
            guard let days = stops[index].daysToNext, days <= longest else { return false }
            return needs[index] <= full(days, index, above == nil ? Self.most : pace) + 0.5
        }
        var day = pace
        for index in stops.indices where above == nil && fits(index) {
            day = max(day, needs[index] / CGFloat(stops[index].daysToNext ?? 1))
        }
        day = min(day, max(pace, Self.most))
        let limit = max(CGFloat(longest) * pace, 3 * Self.most)
        var heights: [CGFloat] = [], isCut: [Bool] = []
        for (index, stop) in stops.enumerated() {
            let need = needs[index]
            guard let days = stop.daysToNext else {
                heights.append(need)
                isCut.append(false)
                continue
            }
            let height = full(days, index, day)
            let isLong = days >= Self.leastCut && (days > longest || height > max(limit, need) + 1)
            // Passt der Inhalt nicht in seine Tage, dehnt sich das Stück; durchtrennt sind nur lange leere Strecken.
            heights.append(isLong ? max(need, short) : (fits(index) ? max(height, need) : need))
            isCut.append(isLong)
        }
        return Scale(pace: day, heights: heights, isCut: isCut)
    }

    struct Tick: Equatable {
        let y: CGFloat
        /// Tage nach der Haltestelle.
        let day: Int
    }

    /// Halbe Höhe der Lücke, wo das Band durchtrennt ist.
    static let hole: CGFloat = 18

    /// Die Striche eines Stücks: jeder Tag einer. Durchtrennt zählen sie von beiden Enden bis an die Lücke.
    /// `above`: So viele Punkte des Stücks stehen schon in der Zeichnung darüber.
    static func ticks(height: CGFloat, days: Int?, pace: CGFloat, isCut: Bool = false, above: CGFloat = 0) -> [Tick] {
        guard pace > 0 else { return [] }
        guard let days else {
            // Nach dem letzten Datum läuft das Band im Maß weiter.
            return stride(from: 1, to: max(1, Int((height + above) / pace) + 1), by: 1).map { Tick(y: CGFloat($0) * pace - above, day: $0) }
                .filter { $0.y > 0 }
        }
        guard days > 1 else { return [] }
        let all = (1..<days).map { Tick(y: CGFloat($0) * pace - above, day: $0) }.filter { $0.y > 0 }
        guard isCut else { return all }
        let reach = height / 2 - hole - 4
        let first = all.prefix { $0.y < reach }
        let last = (1..<days).map { Tick(y: height - CGFloat(days - $0) * pace, day: $0) }.drop { $0.y < height - reach }
        return Array(first) + last.filter { $0.day > (first.last?.day ?? 0) }
    }

    /// Punkte je Tag in einem fertigen Stück: das Maß der Leiste, nur in einem gedehnten Stück mehr.
    static func pace(height: CGFloat, days: Int?, pace: CGFloat, isCut: Bool, above: CGFloat = 0) -> CGFloat {
        guard !isCut, let days, days > 0 else { return pace }
        return (height + above) / CGFloat(days)
    }

    /// Die Zeilen eines Tages. Ab zwei gesendeten Rechnungen bilden sie ein Bündel; die am längsten überfällige bleibt einzeln, denn
    /// an ihr hängt der Hauptknopf. Entwürfe zählen nicht mit und stehen einzeln.
    func lines(of stop: Stop) -> [Line] {
        let oldest = oldestLate
        let sent = stop.entries.filter { !$0.isPlanned && $0.id != oldest }
        guard sent.count > 1 else { return stop.entries.map { Line.single($0) } }
        let first = stop.entries.filter { $0.id == oldest }.map { Line.single($0) }
        let planned = stop.entries.filter(\.isPlanned).map { Line.single($0) }
        return first + [Line.bundle(sent)] + planned
    }

    /// Was mitzählt; immer die große Zahl darüber.
    var totalCents: Int {
        let counted = stops.flatMap(\.entries).filter { !$0.isPlanned }
        return counted.reduce(0) { $0 + $1.cents }
    }

    /// Die am längsten überfällige Rechnung: Nur ihr Knopf ist schwarz.
    var oldestLate: UUID? { stops.first(where: \.isLate)?.entries.first?.id }

    /// Steht in der Lücke des durchtrennten Bands: „59 Tage“ und darunter „bis 22.12.“, das Datum der nächsten Haltestelle.
    static func gapLines(_ days: Int, until end: Date) -> [String] {
        [T("more.grid.days", days), T("tape.gap.until", ScalePen.shortDate(end))]
    }

    /// „heute fällig“, „in 4 Tagen fällig“ oder „9 Tage über Ziel“.
    static func dueText(_ days: Int) -> String {
        switch days {
        case ..<(-1): T("start.overdueDays", -days)
        case -1: T("start.overdueOne")
        case 0: T("tape.due.today")
        case 1: T("tape.due.tomorrow")
        default: T("tape.due.days", days)
        }
    }
}

/// Der bezahlte Zeitraum auf der Seite „… hat bezahlt.“: vom Fälligkeitstag bis zum Zahltag.
struct PaidSpan: Equatable {
    static let pace: CGFloat = 17
    /// Länger wird der Block nicht; darüber hinaus bleibt sein Band glatt.
    static let longest = 9
    /// Betrag, Nummer und Satz brauchen mindestens so viel.
    static let least: CGFloat = 132
    /// So weit reicht der Block über den Fälligkeitstag hinaus und unter den Zahltag.
    static let above: CGFloat = 24
    static let below: CGFloat = 24

    /// Punkte je Tag am Block und am Band darunter: Füllen die Tage den Block nicht, ist jeder etwas höher, unten genauso.
    /// Unter fünf Tagen würde das Band darunter zu lang; dort gilt das Grundmaß.
    var dayPace: CGFloat { late >= 5 && !isSqueezed ? height / CGFloat(late) : Self.pace }

    /// Tage nach (positiv) oder vor (negativ) der Fälligkeit.
    let late: Int

    init(due: Date?, paid: Date) { late = due.map { $0.days(to: paid) } ?? 0 }

    var isSqueezed: Bool { late > Self.longest }
    /// Punkte vom Strich des Fälligkeitstags bis zum Zahltag.
    var height: CGFloat { max(Self.least, CGFloat(min(max(late, 0), Self.longest)) * Self.pace) }
    /// Jeder Tag hat seinen Strich, gleichmäßig über den Block verteilt; ein zu langer Zeitraum bleibt glatt.
    var tickedDays: [Int] { late > 1 && !isSqueezed ? Array(1..<late) : [] }

    var text: String {
        switch late {
        case 0: T("paid.onTime")
        case 1: T("paid.late.one")
        case -1: T("paid.early.one")
        case 2...: T("paid.late.days", late)
        default: T("paid.early.days", -late)
        }
    }
}
