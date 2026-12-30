import Foundation
import PhotoCore

// Das Band: alle Kilometer in der Reihenfolge, in der gefahren wurde. Reine Regeln ohne Oberfläche, in den Tests geprüft.

/// Was ein Stück im Band bedeutet.
enum RoadKind: Equatable, Hashable, Sendable {
    /// Vollständig im Buch.
    case booked(Purpose)
    /// Gefahren, es fehlt noch eine Angabe (Fahrtart, Reisezweck, Geschäftspartner, Tachostand …).
    case open
    /// Hier fehlen Kilometer.
    case hole
    /// Noch nicht gefahren oder noch frei.
    case ahead
    /// Fahrt läuft gerade; es fehlt noch nichts.
    case running

    /// Bedeutung einer Fahrt: Erst wenn keine Pflichtangabe mehr fehlt, bekommt sie die Farbe ihrer Fahrtart.
    init(_ trip: Trip) {
        if let purpose = trip.purpose, Rules.missing(trip).isEmpty { self = .booked(purpose) } else { self = .open }
    }
}

/// Ein Stück mit seiner Länge in Kilometern (für das Bild; sehr lange Lücken sind gekürzt).
struct RoadPart: Equatable, Sendable {
    let kind: RoadKind
    let km: Double
}

/// Fahrt oder Lücke in der Reihenfolge, in der gefahren wurde.
enum RoadStep: Equatable, Sendable {
    case trip(Trip)
    case gap(OdometerGap)

    var kind: RoadKind {
        switch self {
        case .trip(let trip): return RoadKind(trip)
        case .gap: return .hole
        }
    }

    /// Kilometer für die Höhe des Stücks.
    var km: Double {
        switch self {
        case .trip(let trip): return trip.distance
        case .gap(let gap): return gap.km
        }
    }
}

/// Was im Band vor und nach einem Stück liegt, mit den Kilometern für die Höhe.
struct RoadAround: Equatable, Sendable {
    var before: RoadKind?
    var after: RoadKind
    var beforeKm: Double?
    var afterKm: Double?
}

/// Was in „Fahrten“ untereinander steht: Tachostände als Marken und dazwischen Fahrten oder Lücken.
enum ChainItem: Equatable, Sendable {
    /// `nil` = kein Stand bekannt, nur die Trennlinie.
    case stand(Double?)
    case step(RoadStep)
}

/// Kopf eines Tages in „Fahrten“: das Datum einmal und die Kilometer seiner Fahrten.
struct DayHead: Equatable, Sendable {
    /// Beginn der obersten Fahrt des Tages.
    let date: Date
    var km: Double = 0
    /// Zahl der Fahrten; gelöschte zählen nicht mit.
    var count = 0
}

/// Eine Zeile im Bericht: eine Woche oder ein Monat.
struct RoadRow: Equatable, Sendable {
    let first: Date
    let last: Date
    /// Ganzer Monat (Jahresansicht), sonst Woche.
    let isMonth: Bool
    let parts: [RoadPart]
    var km: Double { parts.reduce(0) { $0 + $1.km } }
}

/// Ein Monat im Buch für das Bild „Alles im Buch“.
struct BookMonth: Equatable, Sendable {
    /// Erster Tag des Monats.
    let date: Date
    /// So viele Monate zurück (0 = laufender Monat).
    let back: Int
    let km: Double
    let parts: [RoadPart]
    /// Keine Lücke, keine offene Angabe, kein Unterschied zum Tacho ab 1 km, und am Ende abgelesen (`isRead`).
    let isSeamless: Bool
    /// Der Endstand der letzten Fahrt ist abgelesen, oder danach wurde abgelesen. Gerechnete Stände schließen immer aneinander an;
    /// ohne Ablesen kann also keine fehlende Fahrt auffallen.
    let isRead: Bool
    /// Wie `isSeamless`, nur dürfen Unterschiede als Messabweichung bestätigt sein. „Lückenlos“ heißt es dann nicht mehr.
    let isSettled: Bool
    /// Der Unterschied dazu, wie im Bericht (`Rules.visibleDifference`).
    let differenceKm: [Double]
}

/// Was der Eingang über das Buch sagt, wenn keine Fahrt mehr offen ist.
struct BookState: Equatable, Sendable {
    /// Monat mit Fahrten, der im Bild steht.
    let month: BookMonth?
    /// Fahrten, deren Stand nicht passt, und abgelesene Stände, die nicht passen, im ganzen Buch.
    let conflicts: Int
    let overlaps: Int
    /// Der jüngste andere Monat, in dem Kilometer fehlen oder der Tacho abweicht. Bleibt, bis es geklärt ist.
    let other: Rest?
    /// Abschnitte, deren Unterschied jemand als Messabweichung bestätigt hat, im ganzen Buch.
    let checked: Int
    /// Die Summe dieser Abweichungen.
    let checkedKm: [Double]
    /// Fahrten, deren Tacho deutlich von den gemessenen Kilometern abweicht, die jüngste zuerst.
    let deviating: [Trip]
    /// Dieselben, wenn jemand „Tacho stimmt, Messung war ungenau“ angegeben hat, und ihre Abweichungen zusammen.
    let checkedTrips: Int
    let checkedTripKm: [Double]
    /// Unterschiede, die dieselbe Prüfung brauchen, aber zu keiner einzelnen Fahrt gehören.
    let deviations: Int
    /// Ein Jahr, sonst ein Monat, in dem die Unterschiede zusammen zu groß sind (`Rules.drift`), auch wenn sie bestätigt sind.
    let drift: Drift?
    /// Irgendwo im Buch steht eine Lücke, die auch ein Messfehler sein kann.
    let hasDoubt: Bool

    struct Drift: Equatable, Sendable {
        /// Beginn des Zeitraums.
        let date: Date
        let isYear: Bool
        let km: Double
    }

    struct Rest: Equatable, Sendable {
        let date: Date
        let missing: Double
        let differenceKm: [Double]
        /// Alles Fehlende kann auch ein Messfehler sein.
        var isDoubt = false
    }

    /// Seit der letzten Fahrt hat niemand den Tacho abgelesen: Ob eine Fahrt fehlt, weiß die App dann nicht.
    var needsReading: Bool { month.map { !$0.isRead } ?? false }
    /// Es gibt Unterschiede zum Ansehen, offene oder bestätigte.
    var hasDifferences: Bool { checked > 0 || deviations > 0 || hasDoubt || drift != nil || !(month?.differenceKm.isEmpty ?? true) || !(other?.differenceKm.isEmpty ?? true) }
    /// Nur dann heißt es „Alles im Buch“: wenn auch die Prüfliste (`TaxCheck`) in keinem Monat und keinem Jahr etwas nennt. Offene
    /// Fahrten, fehlende Angaben und das Kennzeichen prüft `InboxState`.
    var isWhole: Bool {
        (month?.isSettled ?? false) && conflicts == 0 && overlaps == 0 && other == nil && deviating.isEmpty && deviations == 0 && drift == nil
    }
}

/// Ein Stück im Monatsbild. Passt eine Fahrt nicht mehr in die Reihe, läuft sie in der nächsten weiter.
struct WallPiece: Equatable, Sendable {
    let kind: RoadKind
    let km: Double
    /// Beginnt in der Reihe darüber.
    var continued = false
    /// Geht in der Reihe darunter weiter.
    var goesOn = false
}

/// Kilometer eines Zeitraums nach Bedeutung.
struct RoadSum: Equatable, Sendable {
    var booked: [Purpose: Double] = [:]
    var open: Double = 0
    var missing: Double = 0
    /// Unterschied zwischen Tacho und Fahrten ohne Tachostand, auch doppelt Erfasstes (`StandSpan.difference`).
    var difference: Double = 0

    var inBook: Double { booked.values.reduce(0, +) }
    var driven: Double { inBook + open + missing + difference }

    init(_ trips: [Trip], gaps: [OdometerGap], differences: [StandSpan] = []) {
        for trip in trips where !trip.deleted {
            if case .booked(let purpose) = RoadKind(trip) {
                booked[purpose, default: 0] += trip.distance
            } else {
                open += trip.distance
            }
        }
        missing = gaps.reduce(0) { $0 + $1.km }
        difference = differences.reduce(0) { $0 + $1.difference }
    }
}

extension Rules {
    /// Reiht Lücken zwischen Fahrten ein (`trips` älteste zuerst). Eine Lücke steht vor der Fahrt, die nach ihr beginnt; endet sie
    /// an einem abgelesenen Stand, steht sie vor der ersten Fahrt mit höherem Stand, sonst am Ende. Keine geht verloren.
    static func placed(_ trips: [Trip], gaps: [OdometerGap]) -> [RoadStep] {
        let ids = Set(trips.map(\.id))
        var loose: [OdometerGap] = gaps
            .filter { gap in !(gap.beforeTripID.map { ids.contains($0) } ?? false) }
            .sorted { $0.fromKm < $1.fromKm }
        var result: [RoadStep] = []
        for trip in trips {
            if !trip.deleted, let start = trip.odoStart {
                while let gap = loose.first, gap.toKm <= start + gapTolerance {
                    result.append(.gap(gap))
                    loose.removeFirst()
                }
            }
            if let gap = gaps.first(where: { $0.beforeTripID == trip.id }) { result.append(.gap(gap)) }
            result.append(.trip(trip))
        }
        return result + loose.map { RoadStep.gap($0) }
    }

    /// Fahrten und Lücken eines Fahrzeugs in Fahrtenfolge; eine Lücke steht vor der Fahrt, die nach ihr beginnt.
    static func road(_ trips: [Trip], readings: [OdometerReading] = [], vehicleID: String) -> [RoadStep] {
        let mine = trips.filter { !$0.deleted && $0.vehicleID == vehicleID }.sorted(by: Trip.inOrder)
        return placed(mine, gaps: Rules.gaps(mine, readings: readings, vehicleID: vehicleID))
    }

    /// Liste „Fahrten“: neueste oben, eine Lücke steht unter der Fahrt, die nach ihr beginnt. Gelöschte Fahrten bleiben sichtbar.
    static func column(_ trips: [Trip], gaps: [OdometerGap]) -> [RoadStep] {
        placed(trips.reversed(), gaps: gaps).reversed()
    }

    /// Kette der Kilometerstände, neueste oben: Zwischen zwei anschließenden Fahrten steht ihr gemeinsamer Stand nur einmal.
    /// Passen zwei Fahrten nicht zusammen, stehen beide Stände da.
    static func chain(_ steps: [RoadStep]) -> [ChainItem] {
        var result: [ChainItem] = []
        /// Zuletzt gesetzte Marke, solange nichts darunter steht.
        var mark: Double?
        for step in steps {
            let top: Double?
            let bottom: Double?
            switch step {
            case .trip(let trip):
                top = trip.deleted ? nil : trip.odoEnd
                bottom = trip.deleted ? nil : trip.odoStart
            case .gap(let gap):
                top = gap.toKm
                bottom = gap.fromKm
            }
            // Verglichen wird, was zu lesen ist (ganze Kilometer).
            if mark == nil || (top != nil && top?.rounded() != mark?.rounded()) { result.append(.stand(top)) }
            result.append(.step(step))
            mark = bottom
            if let bottom { result.append(.stand(bottom)) }
        }
        return result
    }

    /// Tagesköpfe für die Kette: Stelle der Marke, an der ein neuer Tag beginnt. Die Reihenfolge der Kette bleibt, wie sie ist;
    /// Lücken gehören zu keinem Tag und zählen nicht mit.
    static func dayHeads(_ items: [ChainItem], calendar: Calendar = TextLanguage.calendar) -> [Int: DayHead] {
        var result: [Int: DayHead] = [:]
        var current: Int?
        for (index, item) in items.enumerated() {
            guard case .step(.trip(let trip)) = item else { continue }
            let known: Date? = current.flatMap { result[$0]?.date }
            let sameDay: Bool = known.map { calendar.isDate($0, inSameDayAs: trip.localStart(in: calendar.timeZone)) } ?? false
            if !sameDay {
                // Vor jeder Fahrt steht in der Kette eine Marke.
                current = max(index - 1, 0)
                result[max(index - 1, 0)] = DayHead(date: trip.localStart(in: calendar.timeZone))
            }
            if let current, !trip.deleted {
                result[current]?.km += trip.distance
                result[current]?.count += 1
            }
        }
        return result
    }

    /// Die Fahrt direkt davor im Band; `nil`, wenn dort eine Lücke ist oder das Band beginnt.
    static func tripBefore(_ trip: Trip, in trips: [Trip], readings: [OdometerReading] = []) -> Trip? {
        var last: Trip?
        for step in road(trips, readings: readings, vehicleID: trip.vehicleID) {
            switch step {
            case .trip(let other):
                if other.id == trip.id { return last }
                last = other
            case .gap:
                last = nil
            }
        }
        return nil
    }

    /// Nachbarn einer Fahrt im Band. Der Entwurf ersetzt die gespeicherte Fassung; nach der letzten Fahrt ist die Straße frei.
    static func roadAround(_ trip: Trip, in trips: [Trip], readings: [OdometerReading] = []) -> RoadAround {
        let steps = road(trips.filter { $0.id != trip.id } + [trip], readings: readings, vehicleID: trip.vehicleID)
        let index = steps.firstIndex { step in
            if case .trip(let other) = step { return other.id == trip.id }
            return false
        }
        return around(index, steps)
    }

    /// Fahrt oder Lücke direkt vor und nach einer Fahrt, um sie aus dem Band heraus zu öffnen.
    static func roadNeighbours(_ trip: Trip, in trips: [Trip],
                               readings: [OdometerReading] = []) -> (before: RoadStep?, after: RoadStep?) {
        let steps = road(trips, readings: readings, vehicleID: trip.vehicleID)
        let found: Int? = steps.firstIndex { step in
            if case .trip(let other) = step { return other.id == trip.id }
            return false
        }
        guard let index = found else { return (nil, nil) }
        let before: RoadStep? = index > 0 ? steps[index - 1] : nil
        let after: RoadStep? = index + 1 < steps.count ? steps[index + 1] : nil
        return (before, after)
    }

    /// Nachbarn einer Lücke zwischen zwei Ständen. Steht dort noch keine Fahrt danach (nur ein abgelesener Stand),
    /// liegt sie am Ende des Bands.
    static func roadAround(gapFrom: Double, to: Double, in trips: [Trip], readings: [OdometerReading] = [],
                           vehicleID: String) -> RoadAround {
        let steps = road(trips, readings: readings, vehicleID: vehicleID)
        let index = steps.firstIndex { step in
            if case .gap(let gap) = step { return gap.fromKm == gapFrom && gap.toKm == to }
            return false
        }
        if index == nil { return RoadAround(before: steps.last?.kind, after: .ahead, beforeKm: steps.last?.km) }
        return around(index, steps)
    }

    private static func around(_ index: Int?, _ steps: [RoadStep]) -> RoadAround {
        guard let index else { return RoadAround(before: nil, after: .ahead) }
        let before: RoadStep? = index > 0 ? steps[index - 1] : nil
        let after: RoadStep? = index + 1 < steps.count ? steps[index + 1] : nil
        return RoadAround(before: before?.kind, after: after?.kind ?? .ahead, beforeKm: before?.km, afterKm: after?.km)
    }

    /// Fahrten und Lücken als Stücke. Eine sehr lange Lücke wird im Bild gekürzt (höchstens zwei Drittel der gefahrenen
    /// Kilometer), damit die Fahrten erkennbar bleiben.
    static func band(_ trips: [Trip], gaps: [OdometerGap]) -> [RoadPart] {
        dated(trips, gaps: gaps).map(\.part)
    }

    /// Unterschied zum Tacho, der gezeigt wird: ab 1 km die Summe. Heben sich einzelne Unterschiede ab 1 km auf, stehen das Mehr
    /// und das Weniger da. Leer: nichts zu zeigen; nur dann heißt es „lückenlos“ und „Keine Angaben offen“. Was als Messabweichung
    /// bestätigt ist, zählt hier nicht mehr.
    static func visibleDifference(_ spans: [StandSpan]) -> [Double] {
        // Gezeigt wird auf 0,1 km genau.
        func counts(_ km: Double) -> Bool { (abs(km) * 10).rounded() >= 10 }
        let spans: [StandSpan] = spans.filter { $0.checkedTime == nil }
        let sum: Double = spans.reduce(0) { $0 + $1.difference }
        if counts(sum) { return [sum] }
        let single: [Double] = spans.map(\.difference).filter(counts)
        return [single.filter { $0 > 0 }.reduce(0, +), single.filter { $0 < 0 }.reduce(0, +)].filter { $0 != 0 }
    }

    /// Der Monat mit der letzten Fahrt eines Fahrzeugs; `nil`, solange es keine gibt.
    static func bookMonth(_ trips: [Trip], readings: [OdometerReading] = [], vehicleID: String, now: Date,
                          calendar: Calendar = TextLanguage.calendar, checks: [DifferenceCheck] = []) -> BookMonth? {
        let mine = trips.filter { !$0.deleted && $0.vehicleID == vehicleID && $0.start <= now }
        guard let last = mine.map({ $0.localStart(in: calendar.timeZone) }).max(), let month = calendar.dateInterval(of: .month, for: last),
              let current = calendar.dateInterval(of: .month, for: now) else { return nil }
        let list = mine.filter { month.holds($0.localStart(in: calendar.timeZone)) }
        let ids = Set(list.map(\.id))
        let spans: [StandSpan] = spans(mine, readings: readings, vehicleID: vehicleID, in: month, checks: checks)
        let open: [OdometerGap] = spans.filter(\.isGap).map(\.gap)
        let doubts: [TripDoubt] = kmDoubts(mine, readings: readings, vehicleID: vehicleID).filter { ids.contains($0.trip.id) }
        let doubtful: Set<UUID> = odoConflicts(mine, readings: readings, vehicleID: vehicleID).union(overlapping(mine, vehicleID: vehicleID))
        let misread: Bool = readingConflicts(mine, readings: readings, vehicleID: vehicleID).contains {
            month.holds(localTime($0, trips: mine))
        }
        let complete: Bool = list.allSatisfy { RoadKind($0) != .open } && doubtful.isDisjoint(with: ids) && !misread
            && !spans.contains(where: \.isDeviation) && !doubts.contains(where: \.isOpen)
            && drift(spans, driven: RoadSum(list, gaps: open, differences: spans).driven) == 0
        let difference: [Double] = visibleDifference(spans)
        let isRead: Bool = list.max { $0.endTime < $1.endTime }.map { final in
            readings.contains { $0.vehicleID == vehicleID && !($0.deleted ?? false) && $0.time >= final.endTime }
                || final.odoEnd.map { !calculatedStands(of: final, readings: readings, trips: mine).contains($0) } ?? false
        } ?? false
        let settled: Bool = open.isEmpty && complete && difference.isEmpty && isRead
        return BookMonth(date: month.start, back: calendar.dateComponents([.month], from: month.start, to: current.start).month ?? 0,
                         km: list.reduce(0) { $0 + $1.distance }, parts: band(list, gaps: open),
                         isSeamless: settled && checkedCount(spans) == 0 && doubts.isEmpty, isRead: isRead, isSettled: settled, differenceKm: difference)
    }

    /// Stand des ganzen Buchs für den Eingang. Die Lücken des laufenden Monats zeigt er schon vorher (`InboxState.Kind.gaps`).
    static func bookState(_ trips: [Trip], readings: [OdometerReading], vehicleID: String, now: Date, calendar: Calendar = TextLanguage.calendar,
                          checks: [DifferenceCheck] = []) -> BookState {
        let mine: [Trip] = trips.filter { !$0.deleted && $0.vehicleID == vehicleID }
        let month: BookMonth? = bookMonth(mine, readings: readings, vehicleID: vehicleID, now: now, calendar: calendar, checks: checks)
        // Derselbe Tag wie im Bericht: der Beginn der Fahrt danach, sonst der des Ablesens.
        let starts: [UUID: Date] = Dictionary(mine.map { ($0.id, $0.localStart(in: calendar.timeZone)) }, uniquingKeysWith: { a, _ in a })
        let all: [StandSpan] = spans(mine, readings: readings, vehicleID: vehicleID, checks: checks)
        let months: [Date: [StandSpan]] = Dictionary(grouping: all) { span in
            let date: Date = span.gap.beforeTripID.flatMap { starts[$0] } ?? span.gap.localEnd(in: calendar.timeZone)
            return calendar.dateInterval(of: .month, for: date)?.start ?? date
        }
        var other: BookState.Rest?
        for (date, list) in months.sorted(by: { $0.key > $1.key }) where other == nil {
            let open: [OdometerGap] = list.filter(\.isGap).map(\.gap)
            let missing: Double = open.reduce(0) { $0 + $1.km }
            // Den Unterschied des gezeigten Monats nennt schon die Zeile unter seinem Bild.
            let difference: [Double] = date == month?.date ? [] : visibleDifference(list)
            if missing > 0 || !difference.isEmpty {
                other = BookState.Rest(date: date, missing: missing, differenceKm: difference, isDoubt: open.allSatisfy(\.mayBeMeasuring))
            }
        }
        let doubts: [TripDoubt] = kmDoubts(mine, readings: readings, vehicleID: vehicleID)
        let checkedTrips: [TripDoubt] = doubts.filter { $0.checkedTime != nil }
        return BookState(month: month,
                         conflicts: odoConflicts(mine, readings: readings, vehicleID: vehicleID).count
                            + readingConflicts(mine, readings: readings, vehicleID: vehicleID).count,
                         overlaps: overlapping(mine, vehicleID: vehicleID).count, other: other, checked: checkedCount(all),
                         checkedKm: checkedKm(all), deviating: doubts.filter(\.isOpen).map(\.trip).reversed(),
                         checkedTrips: checkedTrips.count, checkedTripKm: plusMinus(checkedTrips.map(\.km)), deviations: all.filter(\.isDeviation).count,
                         drift: drift(months, trips: mine, starts: starts, calendar: calendar),
                         hasDoubt: all.contains { $0.isGap && $0.gap.mayBeMeasuring })
    }

    /// Der jüngste Zeitraum, dessen Unterschiede zusammen zu groß sind; ein Jahr geht vor. Dieselbe Rechnung wie im Bericht.
    private static func drift(_ months: [Date: [StandSpan]], trips: [Trip], starts: [UUID: Date], calendar: Calendar) -> BookState.Drift? {
        for unit in [Calendar.Component.year, .month] {
            func start(_ date: Date) -> Date { calendar.dateInterval(of: unit, for: date)?.start ?? date }
            let spans: [Date: [StandSpan]] = Dictionary(months.map { (start($0.key), $0.value) }, uniquingKeysWith: +)
            let driven: [Date: [Trip]] = Dictionary(grouping: trips) { start(starts[$0.id] ?? $0.start) }
            for (date, list) in spans.sorted(by: { $0.key > $1.key }) where list.contains(where: { abs($0.difference) > 0.001 }) {
                let sum = RoadSum(driven[date] ?? [], gaps: list.filter(\.isGap).map(\.gap), differences: list)
                let km: Double = drift(list, driven: sum.driven)
                if km != 0 { return BookState.Drift(date: date, isYear: unit == .year, km: km) }
            }
        }
        return nil
    }

    /// Verteilt das Band auf gleich lange Reihen, sodass ein geschlossenes Rechteck entsteht. Alle Stücke haben denselben
    /// Maßstab; am Ende einer Reihe wird eine Fahrt geteilt.
    static func wall(_ parts: [RoadPart], rows: Int) -> [[WallPiece]] {
        let total: Double = parts.reduce(0) { $0 + $1.km }
        guard total > 0, rows > 0 else { return [] }
        let length: Double = total / Double(rows)
        let tiny: Double = length / 1_000
        var result: [[WallPiece]] = []
        var row: [WallPiece] = []
        var room: Double = length
        for part in parts {
            var rest: Double = part.km
            var continued = false
            while rest > tiny {
                let isLast: Bool = result.count == rows - 1
                let fits: Bool = isLast || rest <= room + tiny
                let km: Double = fits ? rest : room
                row.append(WallPiece(kind: part.kind, km: km, continued: continued, goesOn: !fits))
                rest -= km
                room -= km
                continued = true
                if !isLast && room <= tiny {
                    result.append(row)
                    row = []
                    room = length
                }
            }
        }
        if !row.isEmpty { result.append(row) }
        return result
    }

    private static func dated(_ trips: [Trip], gaps: [OdometerGap]) -> [(date: Date, part: RoadPart)] {
        let driven = trips.filter { !$0.deleted && $0.distance > 0 }.sorted(by: Trip.inOrder)
        let total: Double = driven.reduce(0) { $0 + $1.distance }
        // Ohne Fahrt gibt es nichts, woran sich eine lange Lücke messen ließe.
        let limit: Double = total > 0 ? total * 2 / 3 : .infinity
        var result: [(date: Date, part: RoadPart)] = []
        var waiting: [OdometerGap] = []
        for step in placed(driven, gaps: gaps) {
            switch step {
            case .gap(let gap):
                waiting.append(gap)
            case .trip(let trip):
                let day: Date = trip.localStart
                for gap in waiting {
                    // Endet die Lücke an einem abgelesenen Stand, zählt dessen Tag, aber nie nach der Fahrt dahinter.
                    let own: Date = gap.beforeTripID == trip.id ? day : min(day, gap.localEnd)
                    result.append((max(own, result.last?.date ?? own), RoadPart(kind: .hole, km: min(gap.km, limit))))
                }
                waiting = []
                result.append((day, RoadPart(kind: RoadKind(trip), km: trip.distance)))
            }
        }
        for gap in waiting {
            let own: Date = gap.localEnd
            result.append((max(own, result.last?.date ?? own), RoadPart(kind: .hole, km: min(gap.km, limit))))
        }
        return result
    }

    /// Zeilen des Berichts: bis gut zwei Monate je Kalenderwoche in Fahrtenfolge, darüber je Monat nach Bedeutung
    /// zusammengefasst. Wochen und Monate ohne Fahrt entfallen.
    static func roadRows(_ trips: [Trip], gaps: [OdometerGap], in interval: DateInterval,
                         calendar: Calendar = TextLanguage.calendar) -> [RoadRow] {
        var calendar = calendar
        calendar.firstWeekday = 2
        let byMonth: Bool = interval.duration > 63 * 86_400
        let unit: Calendar.Component = byMonth ? .month : .weekOfYear
        var rows: [RoadRow] = []
        var start: Date?
        var parts: [RoadPart] = []
        func close() {
            guard let start, !parts.isEmpty, let span = calendar.dateInterval(of: unit, for: start) else { return }
            let last: Date = min(span.end, interval.end).addingTimeInterval(-1)
            rows.append(RoadRow(first: max(span.start, interval.start), last: last, isMonth: byMonth,
                                parts: byMonth ? grouped(parts) : parts))
        }
        for item in dated(trips, gaps: gaps) {
            if let known = start, !calendar.isDate(known, equalTo: item.date, toGranularity: unit) {
                close()
                parts = []
                start = nil
            }
            if start == nil { start = item.date }
            parts.append(item.part)
        }
        close()
        return rows
    }

    /// Gleiche Bedeutung zusammen: geschäftlich, Arbeitsweg, privat, offen, Lücke.
    private static func grouped(_ parts: [RoadPart]) -> [RoadPart] {
        let order: [RoadKind] = Purpose.allCases.map { RoadKind.booked($0) } + [.open, .hole]
        return order.compactMap { kind in
            let km: Double = parts.filter { $0.kind == kind }.reduce(0) { $0 + $1.km }
            return km > 0 ? RoadPart(kind: kind, km: km) : nil
        }
    }

    /// Datum der früheren Fahrt, von der der Vorschlag stammt („wie am 3. Dezember“); gleiche Auswahl wie `suggestion`.
    static func earlierTrip(for trip: Trip, history: [Trip]) -> Trip? {
        let target = trip.to.trimmed.lowercased()
        guard !target.isEmpty else { return nil }
        return history
            .filter { !$0.deleted && $0.purpose != nil && $0.to.trimmed.lowercased() == target && $0.id != trip.id }
            .max { $0.endTime < $1.endTime }
    }

    /// Offene Fahrten, deren Frist am selben Tag endet wie die der dringendsten (`inbox` sortiert sie nach vorn).
    static func nextDue(_ open: [Trip], calendar: Calendar = TextLanguage.calendar) -> [Trip] {
        guard let first = open.first else { return [] }
        let day = deadline(of: first, calendar: calendar)
        return open.filter { calendar.isDate(deadline(of: $0, calendar: calendar), inSameDayAs: day) }
    }
}

/// Was die Nachbarfahrten über eine Lücke verraten: Orte als Vorschlag und der Zeitraum, in dem sie liegen muss.
struct GapHint: Equatable, Sendable {
    var vehicleID: String
    var start = ""
    var end = ""
    /// Ende der Fahrt davor und Beginn der Fahrt danach.
    var after: Date?
    var before: Date?
}

extension Rules {
    /// Sucht die Lücke zwischen zwei Ständen beim gezeigten, sonst beim fahrenden Fahrzeug.
    static func gapHint(from: Double, to: Double, trips: [Trip], readings: [OdometerReading] = [], vehicleID: String,
                        activeID: String) -> GapHint {
        for id in [activeID, vehicleID] {
            guard let gap = gaps(trips, readings: readings, vehicleID: id).first(where: { $0.fromKm == from && $0.toKm == to }) else { continue }
            var hint = GapHint(vehicleID: id)
            // Steht an einem Ende nur ein abgelesener Stand, begrenzt sein Zeitpunkt den Zeitraum.
            hint.after = Date(timeIntervalSince1970: gap.fromTime)
            hint.before = Date(timeIntervalSince1970: gap.toTime)
            if let last = trips.first(where: { $0.id == gap.afterTripID }) { hint.start = last.to.trimmed }
            if let next = trips.first(where: { $0.id == gap.beforeTripID }) { hint.end = next.from.trimmed }
            return hint
        }
        // Kilometer nach der letzten Fahrt, von denen nur der abgelesene Stand bekannt ist.
        var hint = GapHint(vehicleID: vehicleID)
        let last = trips.filter { !$0.deleted && $0.vehicleID == vehicleID }.max { $0.endTime < $1.endTime }
        if let last, last.odoEnd == from {
            hint.start = last.to.trimmed
            hint.after = last.end
        }
        return hint
    }
}

/// Was im Zeitraum fürs Finanzamt noch fehlt.
struct TaxCheck: Equatable, Sendable {
    /// Fahrten ohne Fahrtart.
    let unsorted: Int
    /// Eingeordnet, aber Pflichtangaben fehlen.
    let incomplete: Int
    let gaps: Int
    /// Stände, die nicht zu früheren Ständen passen (Fahrten und abgelesene Stände).
    let conflicts: Int
    /// Fahrten, die sich zeitlich überschneiden.
    let overlaps: Int
    /// Stellen, an denen Tacho und gemessene Kilometer deutlich auseinanderliegen.
    let deviations: Int
    /// Viele kleine Unterschiede zum Tacho, zusammen mehr als der übliche Messfehler im Zeitraum; sonst 0.
    let driftKm: Double
    let plateMissing: Bool
    let unsortedKm: Double
    let incompleteKm: Double
    let gapKm: Double
    /// Jede Lücke kann auch ein Messfehler sein. Fehlt irgendwo sicher etwas, darf der beruhigende Satz nicht dabeistehen.
    let allGapsMayBeMeasuring: Bool

    init(_ trips: [Trip], gaps: [OdometerGap], conflicts: Int = 0, overlaps: Int = 0, deviations: Int = 0,
         driftKm: Double = 0, plateMissing: Bool = false) {
        let active = trips.filter { !$0.deleted }
        let open = active.filter(\.isOpen)
        let partial = active.filter { $0.purpose != nil && !Rules.missing($0).isEmpty }
        unsorted = open.count
        incomplete = partial.count
        self.gaps = gaps.count
        self.conflicts = conflicts
        self.overlaps = overlaps
        self.deviations = deviations
        self.driftKm = driftKm
        self.plateMissing = plateMissing
        unsortedKm = open.reduce(0) { $0 + $1.distance }
        incompleteKm = partial.reduce(0) { $0 + $1.distance }
        gapKm = gaps.reduce(0) { $0 + $1.km }
        allGapsMayBeMeasuring = !gaps.isEmpty && gaps.allSatisfy(\.mayBeMeasuring)
    }

    /// Alle offenen Punkte zusammen.
    var count: Int { unsorted + incomplete + gaps + conflicts + overlaps + deviations + (driftKm != 0 ? 1 : 0) + (plateMissing ? 1 : 0) }

    var isEmpty: Bool { count == 0 }
}

/// Alles, was ein Bericht über Kilometer sagt. App, PDF und Tabelle rechnen nur hiermit, damit sie nie verschiedene Zahlen nennen.
struct ReportFacts: Equatable, Sendable {
    /// Fahrten des Zeitraums, älteste zuerst, gelöschte eingeschlossen.
    let trips: [Trip]
    let gaps: [OdometerGap]
    /// Unterschiede zwischen Tacho und Fahrten, die keine Lücke sind. Sie gehen offen in die Summe ein, nichts wird gekappt.
    let differences: [StandSpan]
    /// Kilometer zwischen den Ständen dieses Zeitraums, die schon im Zeitraum davor gefahren und dort gezählt wurden.
    let earlierKm: Double
    /// Kilometer dieses Zeitraums ohne Tachostand, für die bis zu seinem Ende kein Stand folgt.
    let looseKm: Double
    /// Stände, die nur gerechnet sind.
    let estimated: Set<Double>
    /// Fahrten, deren Tachostand nicht zu früheren Ständen passt.
    let conflicts: Set<UUID>
    /// Abgelesene Stände des Zeitraums, die kleiner sind als ein früherer Stand.
    let readingConflicts: [OdometerReading]
    let overlaps: Set<UUID>
    /// Fahrten, deren Tacho deutlich von den gemessenen Kilometern abweicht.
    let deviations: Set<UUID>
    /// Alle Zweifel an einzelnen Fahrten: diese, bestätigte und bloße Vermerke.
    let doubts: [UUID: TripDoubt]
    let sum: RoadSum
    let check: TaxCheck
    /// Unterschied zum Tacho, den App und Prüfliste nennen (`Rules.visibleDifference`).
    var differenceKm: [Double] { Rules.visibleDifference(differences) }
    /// „Keine Angaben offen“ stimmt nur, wenn auch die Kilometer zum Tacho passen.
    var isComplete: Bool { check.isEmpty && differenceKm.isEmpty }
    /// Als Messabweichung bestätigte Abschnitte.
    var checked: Int { Rules.checkedCount(differences) }
    /// Die Summe dieser Abweichungen in Kilometern.
    var checkedKm: [Double] { Rules.checkedKm(differences) }
    /// Fahrten mit der Angabe „Tacho stimmt, Messung war ungenau“, älteste zuerst.
    var checkedTrips: [TripDoubt] { trips.compactMap { doubts[$0.id] }.filter { $0.checkedTime != nil } }

    init(_ all: [Trip], readings: [OdometerReading], vehicle: Vehicle, in interval: DateInterval, checks: [DifferenceCheck] = []) {
        let id: String = vehicle.id
        let list = all.filter { $0.vehicleID == id && interval.holds($0.localStart) }.sorted(by: Trip.inOrder)
        let ids = Set(list.map(\.id))
        trips = list
        let spans: [StandSpan] = Rules.spans(all, readings: readings, vehicleID: id, in: interval, checks: checks)
        gaps = spans.filter(\.isGap).map(\.gap)
        differences = spans.filter { abs($0.difference) > 0.001 }.sorted { $0.gap.toTime < $1.gap.toTime }
        let enclosed = Set(spans.flatMap(\.gap.tripIDs))
        earlierKm = all.filter { enclosed.contains($0.id) && !ids.contains($0.id) }.reduce(0) { $0 + $1.distance }
        looseKm = list.filter { !$0.deleted && ($0.odoStart == nil || $0.odoEnd == nil) && !enclosed.contains($0.id) }
            .reduce(0) { $0 + $1.distance }
        estimated = Rules.estimatedStands(all, readings: readings, vehicleID: id)
        conflicts = Rules.odoConflicts(all, readings: readings, vehicleID: id).intersection(ids)
        readingConflicts = Rules.readingConflicts(all, readings: readings, vehicleID: id).filter {
            interval.holds(Rules.localTime($0, trips: all))
        }
        overlaps = Rules.overlapping(all, vehicleID: id).intersection(ids)
        let found: [TripDoubt] = Rules.kmDoubts(all, readings: readings, vehicleID: id).filter { ids.contains($0.trip.id) }
        doubts = Dictionary(found.map { ($0.trip.id, $0) }, uniquingKeysWith: { a, _ in a })
        deviations = Set(found.filter(\.isOpen).map(\.trip.id))
        sum = RoadSum(list, gaps: gaps, differences: differences)
        check = TaxCheck(list, gaps: gaps, conflicts: conflicts.count + readingConflicts.count, overlaps: overlaps.count,
                         deviations: deviations.count + differences.filter(\.isDeviation).count,
                         driftKm: Rules.drift(differences, driven: sum.driven),
                         plateMissing: vehicle.plate.trimmed.isEmpty)
    }
}
