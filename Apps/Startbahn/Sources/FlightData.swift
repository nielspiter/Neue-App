import Foundation

/// Ein Treffer der Flugdaten-Quelle (noch nicht gespeichert).
struct FlightInfo: Equatable, Identifiable, Sendable {
    var id: String { number + "-" + String(Int(scheduledDeparture.timeIntervalSince1970)) }
    let number: String
    let origin: String
    let destination: String
    let scheduledDeparture: Date
    let scheduledArrival: Date
    var estimatedDeparture: Date?
    var estimatedArrival: Date?
    var status: FlightStatus = .scheduled
    var terminal = ""
    var gate = ""
    var arrivalTerminal = ""
    var baggageBelt = ""
    var aircraft = ""
    var registration = ""
    var inboundNumber = ""
    var inboundOrigin = ""
    var inboundLanded = false
    let source: FlightSource
}

/// Austauschbare Flugdaten-Quelle (SOLL.md P7). Fassung 1: nur `SampleFlightSource` (Beispieldaten, nichts verlässt das iPhone).
/// Eine echte Schnittstelle kommt erst nach dem Ja des Inhabers zu den Kosten (Frage `flugtracker-flugdaten`).
protocol FlightDataSource: Sendable {
    /// Sucht Flüge zu Flugnummer und Tag (Tag in der Zeitzone des Abflugs).
    func search(number: String, day: Date) async throws -> [FlightInfo]
    var isSample: Bool { get }
}

/// Beispiel-Quelle: feste Beispielflüge und für jede andere gültige Nummer ein erfundener, aber stabiler Flug.
/// Alles ist in der App als „Beispiel“ gekennzeichnet.
struct SampleFlightSource: FlightDataSource {
    var isSample: Bool { true }
    var calendar: Calendar = .current

    struct Route: Sendable {
        let number: String, from: String, to: String, depHour: Int, depMinute: Int, minutes: Int, aircraft: String
    }

    static let routes: [Route] = [
        Route(number: "OS111", from: "VIE", to: "FRA", depHour: 6, depMinute: 50, minutes: 85, aircraft: "A320"),
        Route(number: "LH400", from: "FRA", to: "JFK", depHour: 10, depMinute: 5, minutes: 530, aircraft: "A350"),
        Route(number: "OS88", from: "JFK", to: "VIE", depHour: 18, depMinute: 40, minutes: 525, aircraft: "B767"),
        Route(number: "EW9581", from: "PMI", to: "VIE", depHour: 17, depMinute: 15, minutes: 135, aircraft: "A320"),
        Route(number: "LH401", from: "JFK", to: "FRA", depHour: 17, depMinute: 55, minutes: 470, aircraft: "A350"),
        Route(number: "TP1271", from: "VIE", to: "LIS", depHour: 11, depMinute: 20, minutes: 225, aircraft: "A321"),
        Route(number: "LX1571", from: "ZRH", to: "VIE", depHour: 7, depMinute: 30, minutes: 80, aircraft: "A220"),
        Route(number: "FR1023", from: "BER", to: "PMI", depHour: 6, depMinute: 10, minutes: 150, aircraft: "B737")
    ]

    func search(number: String, day: Date) async throws -> [FlightInfo] {
        let n = FlightNumber.normalize(number)
        guard !n.isEmpty else { return [] }
        let route = Self.routes.first { $0.number == n } ?? Self.invented(n)
        return [info(route, day: day)]
    }

    /// Stabiler erfundener Flug zu einer unbekannten Nummer (gleiche Nummer → gleiche Strecke).
    static func invented(_ n: String) -> Route {
        let seed = n.unicodeScalars.reduce(UInt64(1469598103934665603)) { ($0 ^ UInt64($1.value)) &* 1099511628211 }
        let pool = Airports.all.filter { $0.inEU261Area }
        let a = pool[Int(seed % UInt64(pool.count))]
        var b = pool[Int((seed / 7) % UInt64(pool.count))]
        if b == a { b = pool[(Int(seed % UInt64(pool.count)) + 1) % pool.count] }
        let km = Airports.distanceKm(a, b)
        let minutes = Int(km / 760 * 60) + 35
        return Route(number: n, from: a.iata, to: b.iata, depHour: 6 + Int(seed % 14), depMinute: Int((seed / 13) % 12) * 5,
                     minutes: minutes, aircraft: "A320")
    }

    func info(_ r: Route, day: Date) -> FlightInfo {
        var cal = calendar
        cal.timeZone = Airports.find(r.from)?.timeZone ?? calendar.timeZone
        let parts = calendar.dateComponents([.year, .month, .day], from: day)
        let dep = cal.date(from: DateComponents(year: parts.year, month: parts.month, day: parts.day,
                                                hour: r.depHour, minute: r.depMinute)) ?? day
        let arr = dep.addingTimeInterval(TimeInterval(r.minutes * 60))
        var f = FlightInfo(number: r.number, origin: r.from, destination: r.to, scheduledDeparture: dep,
                           scheduledArrival: arr, source: .sample)
        f.aircraft = r.aircraft
        f.terminal = r.from == "FRA" ? "1" : r.from == "VIE" ? "3" : ""
        f.gate = r.from == "FRA" ? "Z 50" : r.from == "VIE" ? "F 27" : ""
        return f
    }
}

extension Flight {
    /// Neuer gespeicherter Flug aus einem Treffer.
    convenience init(info: FlightInfo) {
        self.init(number: info.number, origin: info.origin, destination: info.destination,
                  scheduledDeparture: info.scheduledDeparture, scheduledArrival: info.scheduledArrival, source: info.source)
        apply(info)
    }

    /// Neue Angaben der Quelle übernehmen; Eingaben des Nutzers (Sitz, Buchungscode, Notizen, Rechte) bleiben.
    func apply(_ info: FlightInfo) {
        estimatedDeparture = info.estimatedDeparture
        estimatedArrival = info.estimatedArrival
        status = info.status
        terminal = info.terminal
        gate = info.gate
        arrivalTerminal = info.arrivalTerminal
        baggageBelt = info.baggageBelt
        aircraft = info.aircraft
        registration = info.registration
        inboundNumber = info.inboundNumber
        inboundOrigin = info.inboundOrigin
        inboundLanded = info.inboundLanded
        sourceRaw = info.source.rawValue
        updatedAt = .now
    }
}

/// Gratis-Grenze und Umsteigen (rein, testbar).
enum Plan {
    /// Gratis: 3 kommende Flüge gleichzeitig (SOLL.md 9).
    static let freeUpcoming = 3

    static func canAdd(upcomingCount: Int, hasAccess: Bool) -> Bool {
        hasAccess || upcomingCount < freeUpcoming
    }

    /// Mindestumsteigezeit, wenn nichts bekannt ist (übliche Werte großer Drehkreuze 45–60 min).
    static let defaultConnectionMinutes = 45

    /// Gateschluss, wenn nichts bekannt ist (übliche Angabe 15–20 min vor Abflug).
    static let gateCloseMinutes = 20

    enum Buffer: Equatable { case good, tight, missed }

    struct Connection: Equatable {
        let airport: String
        /// Zeit zwischen Ankunft und nächstem Abflug.
        let gapMinutes: Int
        let walkMinutes: Int
        /// Puffer bis zum (angenommenen) Gateschluss.
        var spareMinutes: Int { gapMinutes - walkMinutes - Plan.gateCloseMinutes }
        var buffer: Buffer { spareMinutes < 0 ? .missed : spareMinutes < 30 ? .tight : .good }
    }

    /// Umstieg zwischen zwei Flügen: gleicher Flughafen, nächster Abflug innerhalb von 24 h.
    static func connection(from a: Flight, to b: Flight) -> Connection? {
        guard a.destination == b.origin else { return nil }
        let gap = Int(b.departure.timeIntervalSince(a.arrival) / 60)
        guard gap > -180, gap < 24 * 60 else { return nil }
        return Connection(airport: a.destination, gapMinutes: gap, walkMinutes: defaultConnectionMinutes)
    }
}

/// Zahlen fürs Logbuch (SOLL.md P5): nur geflogene Flüge.
struct LogbookStats: Equatable {
    var flights = 0
    var km = 0.0
    var minutes = 0
    var airports: Set<String> = []
    var countries: Set<String> = []
    var airlines: Set<String> = []

    static let earthCircumferenceKm = 40_075.0

    static func make(_ flights: [Flight], year: Int? = nil, now: Date = .now, calendar: Calendar = .current) -> LogbookStats {
        var s = LogbookStats()
        for f in flights where f.arrival <= now && f.status != .cancelled {
            if let year, calendar.component(.year, from: f.scheduledDeparture) != year { continue }
            s.flights += 1
            s.km += f.distanceKm ?? 0
            s.minutes += f.durationMinutes
            s.airports.formUnion([f.origin, f.destination])
            for code in [f.origin, f.destination] {
                if let c = Airports.find(code)?.country { s.countries.insert(c) }
            }
            s.airlines.insert(f.airlineCode)
        }
        return s
    }

    /// Tabelle zum Teilen (Komma-getrennt, UTF-8). Zeiten in UTC, damit sie eindeutig sind.
    static func csv(_ flights: [Flight]) -> String {
        let iso = ISO8601DateFormatter()
        func q(_ s: String) -> String { s.contains(where: { $0 == "," || $0 == "\"" || $0 == "\n" }) ? "\"" + s.replacingOccurrences(of: "\"", with: "\"\"") + "\"" : s }
        var lines = ["date,flight,from,to,departure_utc,arrival_utc,km,minutes,aircraft,seat,status"]
        for f in flights.sorted(by: { $0.scheduledDeparture < $1.scheduledDeparture }) {
            let day = String(iso.string(from: f.scheduledDeparture).prefix(10))
            lines.append([day, f.number, f.origin, f.destination, iso.string(from: f.departure), iso.string(from: f.arrival),
                          f.distanceKm.map { String(Int($0.rounded())) } ?? "", String(f.durationMinutes), q(f.aircraft),
                          q(f.seat), f.statusRaw].joined(separator: ","))
        }
        return lines.joined(separator: "\n") + "\n"
    }
}
