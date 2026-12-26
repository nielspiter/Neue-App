import Foundation

/// Der Reisetag eines Flugs: Abflug, Ankunft und die beiden freiwilligen Zeiten davor. Hier steht die eine Regel, welches Ereignis
/// als Nächstes zählt. Titel, größte Zahl und Startbahn lesen sie, darum meinen sie immer dasselbe.
struct TravelDay: Equatable {
    enum Kind: String, CaseIterable { case leave, boarding, departure, arrival }

    struct Stop: Equatable {
        let kind: Kind
        let at: Date
    }

    /// Das nächste Ereignis, von `now` aus gesehen.
    struct Next: Equatable {
        let kind: Kind
        let at: Date
        /// Volle Minuten bis dahin, angebrochene zählen mit (wie die Uhr des iPhones).
        let minutes: Int
        /// Genau in dieser Minute.
        let isNow: Bool
    }

    let departure: Date
    let arrival: Date
    /// Nur Zeiten, die zu diesem Abflug passen: weniger als 24 Stunden davor, Losfahren vor dem Boarding.
    let stops: [Stop]

    static let day: TimeInterval = 86_400
    /// So lange vor dem ersten Halt zählt schon der Halt statt des Abflugs.
    static let near: TimeInterval = 3 * 3600

    init(departure: Date, arrival: Date, leave: Date? = nil, boarding: Date? = nil) {
        self.departure = departure
        self.arrival = arrival
        func fits(_ date: Date?) -> Date? {
            guard let date, date < departure, departure.timeIntervalSince(date) < Self.day else { return nil }
            return date
        }
        let board = fits(boarding)
        let go = fits(leave).flatMap { $0 < (board ?? departure) ? $0 : nil }
        stops = [go.map { Stop(kind: .leave, at: $0) }, board.map { Stop(kind: .boarding, at: $0) }].compactMap { $0 }
    }

    /// Gerechnet wird mit der neuen Abflugzeit, wenn eine Verspätung eingetragen ist.
    init(_ flight: Flight) {
        self.init(departure: flight.departure, arrival: flight.arrival, leave: flight.leaveAt, boarding: flight.boardingAt)
    }

    /// Ab drei Stunden vor dem ersten Halt (ohne Halt: vor dem Abflug) wird aus dem feinen Strich die große Startbahn, bis zum Abheben.
    func onRunway(_ now: Date) -> Bool { (stops.first?.at ?? departure).timeIntervalSince(now) <= Self.near }

    /// Die Minute des Abflugs gehört noch zum Boden („Abflug jetzt“).
    func inAir(_ now: Date) -> Bool { now >= departure.addingTimeInterval(60) }

    func next(_ now: Date) -> Next {
        func event(_ kind: Kind, _ at: Date) -> Next {
            let rest = at.timeIntervalSince(now)
            return Next(kind: kind, at: at, minutes: max(0, Int((rest / 60 - 1e-6).rounded(.up))), isNow: rest <= 0 && rest > -60)
        }
        if inAir(now) { return event(.arrival, arrival) }
        // Ein Halt zählt, bis seine Minute vorbei ist.
        guard departure.timeIntervalSince(now) <= Self.day, let i = stops.firstIndex(where: { now < $0.at.addingTimeInterval(60) }) else {
            return event(.departure, departure)
        }
        // Vor dem ersten Halt gilt der Abflug, bis der Halt nahe ist. Danach folgt ein Halt auf den anderen.
        if i == 0, stops[0].at.timeIntervalSince(now) > Self.near { return event(.departure, departure) }
        return event(stops[i].kind, stops[i].at)
    }
}

/// Zwei Ausführungen derselben Bahn: der feine Strich und die Startbahn von oben.
struct RunwayLook: Equatable {
    let plane: CGFloat
    /// Länge und Zahl der Streifen der Schwelle.
    let key: CGFloat
    let stripes: Int
    let stripe: CGFloat
    let gap: CGFloat
    let height: CGFloat
    /// Höhe eines Halts: Strich am unteren Rand, auf dem feinen Strich der Durchmesser des Rings.
    let mark: CGFloat
    /// Höhe und Abstand der Winkel zwischen geplantem und neuem Abflug.
    let chevron: CGFloat

    var isWide: Bool { self != .line }

    static let line = RunwayLook(plane: 26, key: 16, stripes: 4, stripe: 3, gap: 3, height: 32, mark: 10, chevron: 11)
    static let wide = RunwayLook(plane: 40, key: 28, stripes: 5, stripe: 4, gap: 5, height: 64, mark: 11, chevron: 14)
    /// Kleine iPhones.
    static let wideSmall = RunwayLook(plane: 32, key: 24, stripes: 5, stripe: 4, gap: 3, height: 48, mark: 9, chevron: 14)
}

/// Maße der Startbahn. Zwischen dem ersten Halt und der Schwelle ist jede Minute gleich viel Breite; auch das Flugzeug fährt in diesem Maß.
/// Auf der großen Bahn steht die Mitte des Flugzeugs genau bei der Uhrzeit, auf dem feinen Strich die Nase. Ein Halt ist ein Strich am Rand,
/// darum verdeckt ihn das Flugzeug nie.
struct RunwayTrack: Equatable {
    let width: CGFloat
    let look: RunwayLook
    /// Stelle jedes Halts.
    let stops: [CGFloat]
    /// So viele Halte sind erreicht.
    let passed: Int
    let nose: CGFloat
    /// Beginn der Winkel, wenn der Abflug später ist als geplant.
    let planned: CGFloat?
    /// Auf dem feinen Strich ist der Teil bis zum ersten Halt nicht maßstäblich und darum gepunktet.
    let dottedTo: CGFloat?

    /// Rechtes Ende der Linie.
    var end: CGFloat { width - look.key - 8 }
    var tail: CGFloat { nose - look.plane }
    /// Ein Winkel je volle Teilung bis zur Schwelle: Mehr Verspätung sind mehr Winkel.
    var chevrons: Int { planned.map { max(0, Int((end - $0) / look.chevron)) } ?? 0 }

    init(day: TravelDay, now: Date, late: Int = 0, width: CGFloat, look: RunwayLook = .line) {
        self.init(rest: day.departure.timeIntervalSince(now) / 60, stops: day.stops.map { day.departure.timeIntervalSince($0.at) / 60 },
                  late: late, width: width, look: look)
    }

    /// `rest` und `stops` in Minuten vor dem Abflug, der früheste Halt zuerst. `late`: Verspätung in Minuten, unter 15 ohne Winkel.
    init(rest: Double, stops: [Double], late: Int = 0, width: CGFloat, look: RunwayLook = .line) {
        self.width = width
        self.look = look
        let end = width - look.key - 8
        // Von der Mitte des Flugzeugs bis zur Nase.
        let half: CGFloat = look.isWide ? look.plane / 2 : 0
        let start: CGFloat = stops.isEmpty ? look.plane - half : look.isWide ? half + 23 : (width * 0.3).rounded()
        let span = max(1, stops.first ?? (look.isWide ? 180 : 1440))
        func x(_ minutes: Double) -> CGFloat { start + (end - half - start) * CGFloat(1 - minutes / span) }
        let left = max(0, rest)
        // Vor dem ersten Halt steht das Flugzeug still.
        let nose = left >= span ? (look.isWide && !stops.isEmpty ? look.plane + 8 : look.plane) : x(left) + half
        self.stops = stops.map(x)
        self.nose = nose
        passed = stops.filter { left <= $0 + 1e-6 }.count
        planned = late >= 15 ? max(nose + 6, x(min(Double(late), span)) + half) : nil
        dottedTo = look.isWide || stops.isEmpty || nose >= start ? nil : start - 6
    }
}

/// Verspätung auf derselben Bahn: Die rechte Kante der Schwelle sind genau drei Stunden, sonst bei 70 % der Breite. Passt die Verspätung in
/// diesem Maß nicht auf die Zeile, rückt die Schwelle nach links.
struct DelayTrack: Equatable {
    let minutes: Int
    let width: CGFloat
    let nose: CGFloat
    /// Rechte Kante der Schwelle.
    let key: CGFloat

    static let plane: CGFloat = 24, stripe: CGFloat = 12

    var tail: CGFloat { nose - Self.plane }
    var middle: CGFloat { nose - Self.plane / 2 }
    var claims: Bool { minutes >= 180 }

    init(minutes: Int, width: CGFloat) {
        self.minutes = minutes
        self.width = width
        let late = CGFloat(max(0, minutes))
        let key = late > 257 ? width * min(0.7, 180 / late * 0.98) : width * 0.7
        self.key = key
        let raw = max(Self.plane, late * key / 180)
        // Kurz hinter der Schwelle steht das Flugzeug frei dahinter, kurz davor frei davor.
        nose = minutes >= 180 ? max(raw, key + 28) : min(raw, key - 16)
    }
}
