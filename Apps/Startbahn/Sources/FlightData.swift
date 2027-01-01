import Foundation
import CoreTransferable
import UniformTypeIdentifiers

/// Beispielflüge zum Ansehen (nur auf ausdrücklichen Tipp, immer als „Beispiel“ gekennzeichnet). Es gibt keine Suche darin:
/// Die App hat keine Flugdaten-Quelle, also trägt der Nutzer Strecke und Zeiten selbst ein (Entscheidung 22.12.2026).
/// Eine echte Quelle käme als eigener Baustein dazu (`FlightSource.provider`), wenn der Inhaber sie bestellt.
enum SampleFlights {
    struct Route: Sendable {
        let number: String, from: String, to: String, depHour: Int, depMinute: Int, minutes: Int, aircraft: String
    }

    static let connectionOut = Route(number: "OS111", from: "VIE", to: "FRA", depHour: 6, depMinute: 50, minutes: 85, aircraft: "A320")
    static let longOut = Route(number: "LH400", from: "FRA", to: "JFK", depHour: 10, depMinute: 5, minutes: 530, aircraft: "A350")
    static let longBack = Route(number: "OS88", from: "JFK", to: "VIE", depHour: 18, depMinute: 40, minutes: 525, aircraft: "B767")
    static let palma = Route(number: "EW9581", from: "PMI", to: "VIE", depHour: 17, depMinute: 15, minutes: 135, aircraft: "A320")
    static let lisbon = Route(number: "TP1271", from: "VIE", to: "LIS", depHour: 11, depMinute: 20, minutes: 225, aircraft: "A321")
    static let zurich = Route(number: "LX1571", from: "ZRH", to: "VIE", depHour: 7, depMinute: 30, minutes: 80, aircraft: "A220")

    static func flight(_ r: Route, day: Date, source: FlightSource, calendar: Calendar) -> Flight {
        var cal = calendar
        cal.timeZone = Airports.find(r.from)?.timeZone ?? calendar.timeZone
        let parts = calendar.dateComponents([.year, .month, .day], from: day)
        let dep = cal.date(from: DateComponents(year: parts.year, month: parts.month, day: parts.day,
                                                hour: r.depHour, minute: r.depMinute)) ?? day
        let f = Flight(number: r.number, origin: r.from, destination: r.to, scheduledDeparture: dep,
                       scheduledArrival: dep.addingTimeInterval(TimeInterval(r.minutes * 60)), source: source)
        f.aircraft = r.aircraft
        f.terminal = r.from == "FRA" ? "1" : r.from == "VIE" ? "3" : ""
        f.gate = r.from == "FRA" ? "Z 50" : r.from == "VIE" ? "F 27" : ""
        return f
    }
}

/// Gratis-Grenze und Umsteigen (rein, testbar).
enum Plan {
    /// Gratis: 3 kommende Flüge gleichzeitig (SOLL.md 9).
    static let freeUpcoming = 3

    /// Wie viele Gratis-Plätze belegt sind: nur eigene, kommende Flüge, in denen man sitzen wird. Beispiele zählen nie.
    static func used(_ flights: [Flight], now: Date = .now) -> Int {
        taken(flights).filter { !$0.isSample && $0.isUpcoming(now: now) }.count
    }

    /// Darf dieser Flug gespeichert werden? Vergangene Flüge fürs Logbuch sind immer frei.
    static func canSave(_ flight: Flight, among flights: [Flight], hasAccess: Bool, now: Date = .now) -> Bool {
        guard flight.isUpcoming(now: now) else { return true }
        // Der neue Anschluss nimmt den Platz des verlorenen ein, ein Ersatz den der Flüge, die er mit abdeckt.
        let lost = lostFlight(replacedBy: flight, in: flights)?.uuid
        let others = taken(flights.filter { $0.uuid != flight.uuid } + [flight]).filter { $0.uuid != flight.uuid && $0.uuid != lost }
        return canAdd(upcomingCount: used(others, now: now), hasAccess: hasAccess)
    }

    /// Derselbe Flug steht schon da: gleiche Nummer, Strecke und gleicher Tag am Abflugort. Er wird ergänzt, statt ein zweites Mal zu erscheinen.
    static func twin(of f: Flight, in flights: [Flight]) -> Flight? {
        var there = Calendar(identifier: .gregorian)
        there.timeZone = f.originAirport?.timeZone ?? .current
        return flights.first { old in
            guard !old.isSample, !old.isGrounded, !old.isMissed, old.uuid != f.uuid else { return false }
            guard old.number == f.number, old.origin == f.origin, old.destination == f.destination else { return false }
            return there.isDate(old.scheduledDeparture, inSameDayAs: f.scheduledDeparture)
        }
    }

    static func canAdd(upcomingCount: Int, hasAccess: Bool) -> Bool {
        hasAccess || upcomingCount < freeUpcoming
    }

    /// Annahme der App für den Weg zum nächsten Gate, kein Wert des Flughafens: Airlines verkaufen auch kürzere Umstiege.
    static let defaultConnectionMinutes = 45

    /// Gateschluss, wenn nichts bekannt ist (übliche Angabe 15–20 min vor Abflug).
    static let gateCloseMinutes = 20

    /// Wie es um den Umstieg steht. Rot sind nur `short` und `gone`, dazwischen eigene Farbe: `tight` und `planned`.
    enum Buffer: Equatable {
        /// Mindestens 30 Minuten mehr als der Richtwert.
        case good
        /// Bis 29 Minuten darüber.
        case tight
        /// Unter dem Richtwert, weil sich der erste Flug verspätet.
        case short
        /// Schon laut Plan unter dem Richtwert: knapp, aber die Airline kann kürzer rechnen.
        case planned
        /// Der Anschluss geht, bevor der erste Flug ankommt.
        case gone

        /// Rot steht nur hier, auf dem Bildschirm und in den Worten.
        var isAlarm: Bool { self == .short || self == .gone }
    }

    struct Connection: Equatable, Identifiable {
        var id: String { airport }
        let airport: String
        /// Zeit zwischen Ankunft und nächstem Abflug.
        let gapMinutes: Int
        /// Dieselbe Zeit laut Plan.
        let plannedMinutes: Int
        let walkMinutes: Int
        /// Puffer bis zum (angenommenen) Gateschluss.
        var spareMinutes: Int { gapMinutes - needMinutes }
        /// Richtwert der App: Weg und Gateschluss.
        var needMinutes: Int { walkMinutes + Plan.gateCloseMinutes }
        /// So viele Minuten fehlen dazu.
        var shortMinutes: Int { max(0, -spareMinutes) }
        /// Eine Verspätung hat den Umstieg verkürzt.
        var isDelayed: Bool { gapMinutes < plannedMinutes }
        var buffer: Buffer {
            if gapMinutes <= 0 { return .gone }
            if spareMinutes < 0 { return isDelayed ? .short : .planned }
            return spareMinutes < 30 ? .tight : .good
        }
    }

    /// Umstieg zwischen zwei Flügen: gleicher Flughafen, nächster Abflug innerhalb von 24 h. Passte er nach Plan, bleibt er auch dann
    /// stehen, wenn der erste Flug erst nach dem Anschluss ankommt, egal wie viel später.
    static func connection<F: Planned>(from a: F, to b: F) -> Connection? {
        guard a.destination == b.origin else { return nil }
        let gap = Int(b.departure.timeIntervalSince(a.arrival) / 60)
        let planned = b.scheduledDeparture.timeIntervalSince(a.scheduledArrival)
        guard gap > -180 || planned >= 0, gap < 24 * 60 else { return nil }
        return Connection(airport: a.destination, gapMinutes: gap, plannedMinutes: Int(planned / 60), walkMinutes: defaultConnectionMinutes)
    }

    /// Derselbe Umstieg, wenn `b` schon weg ist, wie spät `a` auch kommt.
    static func lostConnection(from a: Flight, to b: Flight) -> Connection {
        connection(from: a, to: b) ?? Connection(airport: a.destination, gapMinutes: Int(b.departure.timeIntervalSince(a.arrival) / 60),
                                                 plannedMinutes: Int(b.scheduledDeparture.timeIntervalSince(a.scheduledArrival) / 60), walkMinutes: defaultConnectionMinutes)
    }

    /// Reichte die Zeit von der Ankunft `at` bis zu `b`? Ja mit dem Richtwert, oder wenn schon der Plan nicht mehr vorsah; nie unter 30 Minuten.
    static func reaches<F: Planned>(_ b: F, at: Date, after a: F) -> Bool {
        let planned = b.scheduledDeparture.timeIntervalSince(a.scheduledArrival) / 60, need = Double(defaultConnectionMinutes + gateCloseMinutes)
        return b.departure.timeIntervalSince(at) / 60 >= min(need, max(30, planned))
    }

    /// Gehörten zwei Flüge nach Plan zusammen? Zählt auch, wenn einer davon annulliert ist.
    static func belongs<F: Planned>(_ a: F, before b: F) -> Bool {
        let gap = b.scheduledDeparture.timeIntervalSince(a.scheduledArrival)
        return a.uuid != b.uuid && a.destination == b.origin && gap >= 0 && gap < 86_400
    }

    /// Der Zubringer, der ohne den Nutzer ging (annulliert oder nicht mitgenommen) und darum `flight` gefährdet. `nil`, sobald ein anderer
    /// eigener Flug rechtzeitig dort landet oder die Ankunft mit dem Ersatzflug vor dem Abflug eingetragen ist.
    static func risk(for flight: Flight, in flights: [Flight]) -> Flight? {
        guard !flight.isSample, !flight.isGrounded, !flight.isMissed, flight.flew != true else { return nil }
        // Fliegt der Ersatz gleich bis ans Ziel, braucht man ihn nicht mehr.
        guard taken(flights).contains(where: { $0.uuid == flight.uuid }) else { return nil }
        let feeders = flights.filter { !$0.isSample && !$0.isMissed && feeds($0, flight, in: flights) }
        guard !feeders.contains(where: { !$0.isGrounded }) else { return nil }
        return feeders.first { c -> Bool in
            if let arrived = c.actualArrival, arrived < flight.departure { return false }
            let later = flights.filter { !$0.isSample && !$0.isGrounded && !$0.isMissed && belongs(c, before: $0) }
            return later.min { $0.scheduledDeparture < $1.scheduledDeparture }?.uuid == flight.uuid
        }
    }

    /// Der Anschluss, für den `flight` durch seine Verspätung zu spät kam (oder kommt).
    static func missed(after flight: Flight, in flights: [Flight]) -> Flight? {
        flights.filter { !$0.isSample && !$0.isGrounded && belongs(flight, before: $0) }
            .min { $0.scheduledDeparture < $1.scheduledDeparture }
            .flatMap { next -> Flight? in
                guard !flight.isGrounded, let c = connection(from: flight, to: next), c.isDelayed, [.short, .gone].contains(c.buffer) else { return nil }
                return next
            }
    }
}

/// Zahlen fürs Logbuch (SOLL.md P5): nur geflogene eigene Flüge, nie Beispiele.
struct LogbookStats: Equatable {
    var flights = 0
    var km = 0.0
    var minutes = 0
    var airports: Set<String> = []
    var countries: Set<String> = []
    var airlines: Set<String> = []

    static let earthCircumferenceKm = 40_075.0

    static func make(_ flights: [Flight], year: Int? = nil, now: Date = .now, calendar: Calendar = .app) -> LogbookStats {
        var s = LogbookStats()
        for f in Plan.flown(flights, now: now) {
            if let year, f.logYear(calendar) != year { continue }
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

    /// Tabelle zum Teilen (UTF-8). Zeiten in UTC, damit sie eindeutig sind.
    /// Mit Dezimalkomma trennt das Semikolon, sonst das Komma: So öffnet Excel die Tabelle in der jeweiligen Region in Spalten.
    static func csv(_ flights: [Flight], locale: Locale = .current) -> String {
        // Schweiz und Liechtenstein: Dezimalpunkt, aber Excel trennt dort mit Semikolon.
        let isSwiss: Bool = ["CH", "LI"].contains(locale.region?.identifier ?? "")
        let separator: Character = locale.decimalSeparator == "," || isSwiss ? ";" : ","
        let iso = ISO8601DateFormatter()
        /// Flugtag am Abflugort, wie er auf der Buchung steht.
        func localDay(_ f: Flight) -> String {
            var cal = Calendar(identifier: .gregorian)
            cal.timeZone = f.originAirport?.timeZone ?? .current
            let c = cal.dateComponents([.year, .month, .day], from: f.scheduledDeparture)
            return String(format: "%04d-%02d-%02d", c.year ?? 0, c.month ?? 0, c.day ?? 0)
        }
        func q(_ text: String) -> String {
            // Was mit = + - @ beginnt, läse eine Tabelle als Formel.
            let s = text.first.map { "=+-@".contains($0) } == true ? "'" + text : text
            return s.contains(where: { $0 == separator || $0 == "\"" || $0.isNewline }) ? "\"" + s.replacingOccurrences(of: "\"", with: "\"\"") + "\"" : s
        }
        var lines = [["date", "flight", "from", "to", "departure_utc", "arrival_utc", "km", "minutes", "aircraft", "seat", "status"]
            .joined(separator: String(separator))]
        for f in flights.filter({ !$0.isSample }).sorted(by: { $0.scheduledDeparture < $1.scheduledDeparture }) {
            let km: String = f.distanceKm.map { String(Int($0.rounded())) } ?? ""
            let status: String = f.isCancelled ? FlightStatus.cancelled.rawValue : f.isGrounded ? "denied" : f.isMissed ? "missed" : f.statusRaw
            let cells: [String] = [localDay(f), q(f.number), q(f.origin), q(f.destination), iso.string(from: f.departure), iso.string(from: f.arrival),
                                   km, String(f.durationMinutes), q(f.aircraft), q(f.seat), status]
            lines.append(cells.joined(separator: String(separator)))
        }
        return lines.joined(separator: "\n") + "\n"
    }
}

/// Das Logbuch als Datei: Als bloßer Text geteilt, öffnete ihn keine Tabelle. Mit Kennung am Anfang, damit Excel Umlaute richtig liest.
struct LogbookFile: Transferable {
    let csv: String
    static var url: URL { FileManager.default.temporaryDirectory.appendingPathComponent("Avinota.csv") }
    var data: Data { Data(("\u{FEFF}" + csv).utf8) }

    static var transferRepresentation: some TransferRepresentation {
        FileRepresentation(exportedContentType: .commaSeparatedText) { file in
            try file.data.write(to: Self.url, options: .atomic)
            return SentTransferredFile(Self.url)
        }
    }

    /// Die zuletzt geteilte Datei enthält alle Flüge.
    static func remove() { try? FileManager.default.removeItem(at: url) }
}

extension Flight {
    /// Jahr im Logbuch: der Flugtag am Abflugort, wie er in der Liste steht. Silvester um 22:00 ab New York ist in Wien schon das neue Jahr.
    func logYear(_ calendar: Calendar = .app) -> Int {
        var local = calendar
        local.timeZone = originAirport?.timeZone ?? calendar.timeZone
        return local.component(.year, from: scheduledDeparture)
    }
}
