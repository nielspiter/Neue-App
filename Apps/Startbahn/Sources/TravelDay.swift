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
    /// Lage der Halte zwischen Flugzeug am Anfang und Schwelle.
    let one: CGFloat
    let two: [CGFloat]

    var isWide: Bool { self != .line }

    static let line = RunwayLook(plane: 26, key: 16, stripes: 4, stripe: 3, gap: 3, height: 32, one: 0.60, two: [0.56, 0.78])
    static let wide = RunwayLook(plane: 40, key: 28, stripes: 5, stripe: 4, gap: 5, height: 64, one: 0.60, two: [0.45, 0.70])
    /// Kleine iPhones.
    static let wideSmall = RunwayLook(plane: 32, key: 24, stripes: 5, stripe: 4, gap: 3, height: 48, one: 0.60, two: [0.45, 0.70])
}

/// Maße der Startbahn: eine Linie, bis zu zwei Halte, ein Flugzeug. Gerechnet wird die Nase; das Flugzeug verdeckt nie einen Halt.
struct RunwayTrack: Equatable {
    let width: CGFloat
    let look: RunwayLook
    /// Mitte jedes Halts.
    let rings: [CGFloat]
    /// So viele Halte sind erreicht.
    let passed: Int
    let nose: CGFloat

    static let plane: CGFloat = RunwayLook.line.plane, key: CGFloat = RunwayLook.line.key, ring: CGFloat = 5

    /// Rechtes Ende der Linie.
    var end: CGFloat { width - look.key - 8 }
    var tail: CGFloat { nose - look.plane }

    init(day: TravelDay, now: Date, width: CGFloat, look: RunwayLook = .line) {
        self.init(rest: day.departure.timeIntervalSince(now) / 60, stops: day.stops.map { day.departure.timeIntervalSince($0.at) / 60 }, width: width, look: look)
    }

    /// `rest` und `stops` in Minuten vor dem Abflug, der früheste Halt zuerst.
    init(rest: Double, stops: [Double], width: CGFloat, look: RunwayLook = .line) {
        self.width = width
        self.look = look
        let place: [CGFloat] = stops.count == 2 ? look.two : stops.count == 1 ? [look.one] : []
        let rings = place.map { look.plane + $0 * (width - look.plane - look.key - 8) }
        let r = min(1440, max(0, rest))
        let passed = stops.filter { r <= $0 + 1e-6 }.count
        let marks = [1440] + stops + [0]
        let from = passed == 0 ? look.plane : rings[passed - 1] + 11 + look.plane
        let to = max(from, passed == rings.count ? width - look.key - 14 : rings[passed] - 11)
        let long = marks[passed] - marks[passed + 1]
        let share = long > 0 ? min(1, max(0, (marks[passed] - r) / long)) : 1
        self.rings = rings
        self.passed = passed
        nose = from + (to - from) * CGFloat(share)
    }
}

/// Verspätung auf derselben Bahn: Die Schwelle beginnt bei 70 % der Breite und steht für drei Stunden. Der Maßstab ist davor und dahinter gleich.
struct DelayTrack: Equatable {
    let minutes: Int
    let width: CGFloat
    let nose: CGFloat

    /// Linke Kante der Schwelle.
    var key: CGFloat { (width * 0.7).rounded() }
    var tail: CGFloat { nose - RunwayTrack.plane }
    var middle: CGFloat { nose - RunwayTrack.plane / 2 }
    var claims: Bool { minutes >= 180 }

    init(minutes: Int, width: CGFloat) {
        self.minutes = minutes
        self.width = width
        let key = (width * 0.7).rounded()
        let raw = CGFloat(max(0, minutes)) * key / 180
        // Ab genau drei Stunden steht das ganze Flugzeug hinter der Schwelle, davor höchstens 6 pt vor ihr.
        nose = minutes >= 180 ? min(width - 2, max(key + RunwayTrack.key + 10 + RunwayTrack.plane, raw))
                              : min(key - 6, max(RunwayTrack.plane, raw))
    }

    /// Mitte der Beschriftung: genau über dem Flugzeug, am Rand nur so weit verschoben, dass sie nicht übersteht.
    func label(_ textWidth: CGFloat) -> CGFloat { min(width - textWidth / 2, max(textWidth / 2, middle)) }
}
