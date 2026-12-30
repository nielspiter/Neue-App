import Foundation
import Observation
import PhotoCore

// MARK: - Bordkarte lesen (auf dem iPhone, ohne Server)

/// Inhalt des Strichcodes einer Bordkarte (IATA-Standard „BCBP“, Resolution 792, Pflichtteil 60 Zeichen).
/// Der Strichcode wird mit der Kamera auf dem iPhone gelesen (VisionKit); nichts verlässt das Gerät.
struct BoardingPass: Equatable {
    var passengerName: String
    var bookingCode: String
    var from: String
    var to: String
    var carrier: String
    var flightNumber: String
    /// Tag im Jahr (1…366) laut Bordkarte.
    var dayOfYear: Int

    /// Umsteigeflughäfen in Reihenfolge; leer = Direktflug. `from`/`to` sind Start und Endziel der Buchung.
    var via: [String] = []

    /// „LH 1172“.
    var flight: String { "\(carrier) \(flightNumber)" }

    /// Mögliche Reisetage: Die Bordkarte nennt nur den Tag im Jahr, nie das Jahr. Nächstes, dieses und die drei
    /// Jahre davor (so lange lässt sich nach deutschem Recht fordern), der nächstliegende zuerst. Tag 366 gibt es nur in Schaltjahren.
    func dates(now: Date = .now, calendar: Calendar = TextLanguage.calendar) -> [Date] {
        let year = calendar.component(.year, from: now)
        return (-3...1).map { year + $0 }.compactMap { y -> Date? in
            guard let jan1 = calendar.date(from: DateComponents(year: y, month: 1, day: 1)),
                  let d = calendar.date(byAdding: .day, value: dayOfYear - 1, to: jan1), calendar.component(.year, from: d) == y else { return nil }
            return d
        }
        .sorted { abs($0.timeIntervalSince(now)) < abs($1.timeIntervalSince(now)) }
    }

    /// Der nächstliegende Tag, auch wenn er noch kommt.
    func date(now: Date = .now, calendar: Calendar = TextLanguage.calendar) -> Date? { dates(now: now, calendar: calendar).first }

    /// Muss das Jahr bestätigt werden? Ja, wenn der nächstliegende Tag in einem anderen Jahr liegt oder mehr als 60 Tage entfernt ist.
    func yearIsOpen(now: Date = .now, calendar: Calendar = TextLanguage.calendar) -> Bool {
        guard let d = date(now: now, calendar: calendar) else { return false }
        return calendar.component(.year, from: d) != calendar.component(.year, from: now) || abs(d.timeIntervalSince(now)) > 60 * 86_400
    }
}

enum BoardingPassParser {
    private struct Leg {
        let pnr, from, to, carrier, number: String
        let day: Int
    }

    /// Liest den Pflichtteil jedes Flugabschnitts. Gibt nil zurück, wenn es keine Bordkarte ist.
    /// Aufbau: Kopf (Zeichen 0–22), dann je Abschnitt 37 Pflichtzeichen; die letzten zwei nennen (hexadezimal) die Länge der
    /// freien Angaben dahinter. Mehrere Abschnitte einer Buchung ergeben Start und Endziel (EuGH C-11/11).
    static func parse(_ raw: String) -> BoardingPass? {
        let s = Array(raw)
        guard s.count >= 58, s[0] == "M", let count = s[1].wholeNumberValue, count >= 1 else { return nil }
        func field(_ start: Int, _ len: Int) -> String {
            guard start < s.count else { return "" }
            return String(s[start..<min(start + len, s.count)]).trimmingCharacters(in: .whitespaces)
        }
        func leg(_ o: Int) -> Leg? {
            let from = field(o + 7, 3), to = field(o + 10, 3), carrier = field(o + 13, 3)
            guard from.count == 3, to.count == 3, from.allSatisfy(\.isLetter), to.allSatisfy(\.isLetter),
                  let day = Int(field(o + 21, 3)), (1...366).contains(day), !carrier.isEmpty else { return nil }
            // Führende Nullen weg, Buchstaben-Zusatz bleibt („0117A“ → „117A“).
            var number = Substring(field(o + 16, 5))
            while number.count > 1, number.first == "0" { number = number.dropFirst() }
            return Leg(pnr: field(o, 7), from: from.uppercased(), to: to.uppercased(), carrier: carrier.uppercased(), number: String(number), day: day)
        }
        guard let first = leg(23) else { return nil }
        var legs = [first]
        var start = 23
        while legs.count < count, let extra = Int(field(start + 35, 2), radix: 16) {
            start += 37 + extra
            // Nur anschließende Flüge derselben Reise: gleiche Kette, höchstens einen Tag später, keine Rückkehr zum Start.
            guard let next = leg(start), let last = legs.last, next.from == last.to, next.to != first.from,
                  (0...1).contains(next.day - last.day) || next.day < last.day && last.day >= 365 && next.day == 1 else { break }
            legs.append(next)
        }
        return BoardingPass(passengerName: displayName(field(2, 20)), bookingCode: first.pnr, from: first.from, to: legs[legs.count - 1].to,
                            carrier: first.carrier, flightNumber: first.number, dayOfYear: first.day, via: legs.dropLast().map(\.to))
    }

    /// „MUSTERMANN/ERIKA MS“ → „Erika Mustermann“.
    static func displayName(_ raw: String) -> String {
        let parts = raw.split(separator: "/", maxSplits: 1).map { String($0) }
        func cap(_ w: String) -> String { w.lowercased().split(separator: " ").map { $0.prefix(1).uppercased() + $0.dropFirst() }.joined(separator: " ") }
        guard parts.count == 2 else { return cap(raw) }
        var given = parts[1]
        for title in [" MR", " MRS", " MS", " MSTR", " MISS", " DR"] where given.hasSuffix(title) {
            given = String(given.dropLast(title.count))
        }
        return "\(cap(given)) \(cap(parts[0]))".trimmingCharacters(in: .whitespaces)
    }
}

/// Fluggesellschaften mit Betriebsgenehmigung in der EU, Island, Norwegen oder der Schweiz (Art. 2 c, Art. 3 Abs. 1 b VO 261/2004).
/// Es gibt keine vollständige amtliche Liste zum Mitliefern. Deshalb drei Antworten: ja, nein, nicht bekannt – dann fragt die App
/// (nachschauen kann man in der Buchungsbestätigung). Abgeglichen mit Amtsblatt C/2024/5012 und den Angaben der Gesellschaften, 24.12.2026.
enum Carriers {
    static let euCodes: Set<String> = [
        "LH", "EW", "4U", "CL", "VL", "4Y", "OS", "LX", "WK", "SN", "DE", "X3", "TB", "OR", "DI", "EN", "AF", "A5", "KL", "WA", "HV", "TO", "TX", "BF",
        "SS", "IB", "I2", "YW", "VY", "UX", "NT", "V7", "AZ", "NO", "GQ", "BQ", "KM", "SK", "DY", "D8", "WF", "AY", "TP", "S4", "EI", "FR",
        "LO", "OK", "QS", "W6", "W4", "BT", "A3", "OA", "OU", "RO", "FB", "LG", "EC", "2L", "FI", "OG", "HG", "CY"
    ]

    /// Bekannte Gesellschaften mit Sitz außerhalb. Hier zählt nur der Abflug in der EU.
    static let otherCodes: Set<String> = [
        "BA", "LS", "BY", "VS", "RK", "W9", "TK", "PC", "XQ", "XC", "EK", "EY", "QR", "FZ", "G9", "SV", "GF", "WY", "KU", "RJ", "ME", "LY", "IZ",
        "MS", "SM", "AT", "TU", "BJ", "ET", "KQ", "SA", "UA", "DL", "AA", "B6", "AS", "WN", "NK", "F9", "AC", "WS", "TS", "AM", "CM", "AV", "LA",
        "G3", "AD", "AR", "SQ", "TR", "CX", "HX", "TG", "JL", "NH", "KE", "OZ", "CA", "MU", "CZ", "HU", "BR", "CI", "VN", "MH", "AK", "GA", "AI", "6E",
        "UL", "PK", "BG", "QF", "NZ", "J2", "HY", "KC", "SU", "PS"
    ]

    /// Gesellschaften mit Sitz in Deutschland (für Verjährung nach deutschem Recht und Schlichtung).
    static let germanCodes: Set<String> = ["LH", "EW", "4U", "CL", "VL", "4Y", "DE", "X3"]

    /// Sitz in der EU? nil = nicht bekannt (auch easyJet „U2“ und Air Serbia „JU“: mehrere Gesellschaften oder Sonderabkommen).
    static func scope(_ raw: String) -> Bool? {
        let c = code(for: raw)
        if euCodes.contains(c) { return true }
        if otherCodes.contains(c) { return false }
        return nil
    }

    /// Sicher EU? Nimmt den Code („LH“) oder den eingetippten Namen („Lufthansa“).
    static func isEU(_ raw: String) -> Bool { scope(raw) == true }

    /// Flugnummer ohne das Kürzel der Gesellschaft: „LH1172“ und „LH 1172“ werden bei Lufthansa zu „1172“.
    static func number(_ raw: String, carrier: String) -> String {
        let text = raw.trimmingCharacters(in: .whitespaces), sign = code(for: carrier)
        guard sign.count == 2 || sign.count == 3, text.uppercased().hasPrefix(sign) else { return text }
        let rest = text.dropFirst(sign.count).trimmingCharacters(in: .whitespaces)
        return rest.first?.isNumber == true ? rest : text
    }

    static func isGerman(_ raw: String) -> Bool { germanCodes.contains(code(for: raw)) }

    /// Code zu Code oder bekanntem Namen (Groß-/Kleinschreibung und Akzente egal); sonst der Text in Großbuchstaben.
    static func code(for raw: String) -> String {
        let trimmed = raw.trimmingCharacters(in: .whitespaces)
        let folded = Airports.fold(trimmed)
        let hits = names.filter { Airports.fold($0.value) == folded }.map(\.key).sorted()
        return hits.first ?? trimmed.uppercased()
    }

    /// Namen der häufigsten Gesellschaften (für Anschreiben und Liste); sonst bleibt der Code stehen.
    static let names: [String: String] = [
        "LH": "Lufthansa", "EW": "Eurowings", "4U": "Germanwings", "CL": "Lufthansa CityLine", "VL": "Lufthansa City Airlines", "4Y": "Discover Airlines",
        "OS": "Austrian Airlines", "LX": "Swiss", "WK": "Edelweiss", "SN": "Brussels Airlines", "DE": "Condor", "X3": "TUIfly", "TB": "TUI fly Belgium",
        "OR": "TUI fly Netherlands", "DI": "Marabu", "EN": "Air Dolomiti", "AF": "Air France", "KL": "KLM", "HV": "Transavia", "TO": "Transavia France",
        "TX": "Air Caraïbes", "BF": "French Bee", "SS": "Corsair", "IB": "Iberia", "I2": "Iberia Express", "VY": "Vueling", "UX": "Air Europa", "NT": "Binter",
        "V7": "Volotea", "AZ": "ITA Airways", "NO": "Neos", "GQ": "Sky Express", "BQ": "SkyAlps", "KM": "KM Malta Airlines", "SK": "SAS", "DY": "Norwegian",
        "WF": "Widerøe", "AY": "Finnair", "TP": "TAP Air Portugal", "S4": "Azores Airlines", "EI": "Aer Lingus", "FR": "Ryanair", "LO": "LOT",
        "OK": "Czech Airlines", "QS": "Smartwings", "W6": "Wizz Air", "BT": "airBaltic", "A3": "Aegean", "OA": "Olympic Air", "OU": "Croatia Airlines",
        "RO": "TAROM", "LG": "Luxair", "EC": "easyJet Europe", "FI": "Icelandair", "CY": "Cyprus Airways", "U2": "easyJet", "JU": "Air Serbia",
        "BA": "British Airways", "LS": "Jet2", "VS": "Virgin Atlantic", "RK": "Ryanair UK", "W9": "Wizz Air UK", "BY": "TUI Airways",
        "TK": "Turkish Airlines", "PC": "Pegasus", "XQ": "SunExpress", "XC": "Corendon Airlines", "EK": "Emirates", "EY": "Etihad", "QR": "Qatar Airways",
        "MS": "EgyptAir", "AT": "Royal Air Maroc", "TU": "Tunisair", "UA": "United", "DL": "Delta", "AA": "American Airlines", "AC": "Air Canada",
        "SQ": "Singapore Airlines", "TG": "Thai Airways", "CX": "Cathay Pacific", "JL": "Japan Airlines", "NH": "ANA", "KE": "Korean Air",
        "CA": "Air China", "ET": "Ethiopian Airlines"
    ]

    /// Name zum Code; unbekannte kurze Codes groß, eingetippte Namen („Lufthansa“) unverändert.
    static func name(_ code: String) -> String {
        let raw = code.trimmingCharacters(in: .whitespaces)
        if let known = names[raw.uppercased()] { return known }
        return raw.count <= 3 ? raw.uppercased() : raw
    }

    /// „Lufthansa LH 1172“ bei bekanntem Code, sonst nur einmal der Name/Code („Condor 2024“, nicht „CONDOR Condor 2024“).
    static func flightLabel(_ carrier: String, _ number: String) -> String {
        let raw = carrier.trimmingCharacters(in: .whitespaces)
        let parts: [String]
        if let known = names[raw.uppercased()] { parts = [known, raw.uppercased(), number] } else { parts = [name(raw), number] }
        return parts.filter { !$0.isEmpty }.joined(separator: " ")
    }
}

// MARK: - Prüfung zusammensetzen

/// Eingaben des Bildschirms „Prüfen“ in einer Form, die sich prüfen und testen lässt.
/// Antworten sind anfangs leer (nil): Was fehlt, steht in `missing`; vorher gibt es kein Ergebnis.
struct CheckInput: Equatable, Codable {
    var mode: TransportMode = .flight
    var carrier = ""
    var flightNumber = ""
    var from = ""
    /// Endziel der Buchung (beim Umsteigen nicht der erste Zwischenstopp).
    var to = ""
    /// Umsteigen über … (nur zur Anzeige und im Brief).
    var via = ""
    var date: Date = .now
    /// Nach dem Scan mit unklarem Jahr: die möglichen Tage („JJJJ-MM-TT“), bis der Nutzer einen bestätigt. Sonst leer.
    var yearChoices: [String] = []
    /// Bahn und Fernbus: Land von Abfahrt und Ankunft (ISO 3166, `Countries.elsewhere` = anderes Land); nil = noch nicht gewählt.
    var fromCountry: String?
    var toCountry: String?
    var disruption: Disruption = .delay
    var delayMinutes: Int?
    var notice: Notice?
    /// Ersatzflug angeboten?
    var rerouteOffered: Answer?
    var rerouteEarlier: Int?
    var rerouteLater: Int?
    var cause: Cause = .unknown
    var ticketPrice: Double = 0
    var ticket: TicketKind = .single
    var seasonRate: SeasonRate = .local2
    /// Nur wenn ein Flughafen nicht in der Liste steht: Entfernung und Lage nach Angabe des Nutzers.
    var distanceKm: Double = 0
    var departsEU: Answer?
    var arrivesEU: Answer?
    /// Nur wenn es darauf ankommt und die Gesellschaft nicht bekannt ist.
    var carrierEU: Answer?
    /// Fernbus: Strecke mindestens 250 km? Wahl zwischen Weiterfahrt und Erstattung angeboten?
    var busLong: Answer?
    var choiceOffered: Answer?
    var passengerName = ""
    var bookingCode = ""
    /// Künftiger Reisetag, den ein Wechsel auf „Verspätung“ auf heute gesetzt hat: Beim Zurückwechseln gilt er wieder.
    var heldDay: Date?

    /// Was für ein Ergebnis noch fehlt (Textschlüssel `check.need.<name>`).
    enum Need: String, CaseIterable {
        case from, to, distance, departsEU, arrivesEU, carrierEU, delay, notice, reroute, rerouteTimes, price, busLong, choice
        case fromCountry, toCountry, year, future
    }

    /// Liegt der Reisetag noch vor uns? Eintragen lässt sich das nur bei einem Ausfall, der schon angekündigt ist.
    func isAhead(now: Date = .now, calendar: Calendar = TextLanguage.calendar) -> Bool {
        DayKey.string(date, calendar: calendar) > DayKey.string(now, calendar: calendar)
    }

    /// Spätester wählbarer Reisetag: heute, bei einem angekündigten Ausfall bis zu 13 Monate voraus.
    func latestDay(now: Date = .now, calendar: Calendar = TextLanguage.calendar) -> Date {
        guard disruption == .cancellation else { return now }
        return calendar.date(byAdding: .month, value: 13, to: now) ?? now
    }

    /// Welche Antworten auf „Wann erfahren?“ noch möglich sind: Wer es heute schon weiß, hat es nicht erst später erfahren.
    func noticeChoices(now: Date = .now, calendar: Calendar = TextLanguage.calendar) -> [Notice] {
        let days = isAhead(now: now, calendar: calendar) ? Deadlines.daysLeft(until: date, now: now, calendar: calendar) : 0
        return days >= 14 ? [.days14] : days >= 7 ? [.days7to13, .days14, .unknown] : Notice.allCases
    }

    /// Die Antwort, soweit sie zum Reisetag passt; bei mindestens 14 Tagen bis zum Flug steht sie schon fest.
    func knownNotice(now: Date = .now, calendar: Calendar = TextLanguage.calendar) -> Notice? {
        let choices = noticeChoices(now: now, calendar: calendar)
        if choices.count == 1 { return choices[0] }
        return notice.flatMap { choices.contains($0) ? $0 : nil }
    }

    /// Bahn und Fernbus: beide Länder genannt, aber dafür gibt es keine geprüfte Regel.
    var hasNoRule: Bool {
        guard mode != .flight, let fromCountry, let toCountry else { return false }
        return !Countries.hasRule(mode, from: fromCountry, to: toCountry)
    }

    /// Zeitkarten: Die festen Beträge sind nur für Deutschland belegt.
    private var hasNoSeasonRate: Bool { mode == .rail && ticket == .season && !(fromCountry == "DE" && toCountry == "DE") }

    /// Flug: Entfernung aus den Flughäfen (Großkreis), sonst Angabe des Nutzers.
    var flightDistance: Double? {
        guard let a = Airports.find(from), let b = Airports.find(to) else { return distanceKm > 0 ? distanceKm : nil }
        return Airports.distanceKm(a, b)
    }

    var departsInScope: Bool? { Airports.find(from)?.inScope ?? departsEU?.bool }
    var arrivesInScope: Bool? { Airports.find(to)?.inScope ?? arrivesEU?.bool }
    var carrierInScope: Bool? { Carriers.scope(carrier) ?? carrierEU?.bool }

    /// Der Sitz der Gesellschaft zählt nur bei Abflug außerhalb und Ankunft innerhalb der EU.
    var needsCarrierQuestion: Bool {
        mode == .flight && departsInScope != true && arrivesInScope != false && Carriers.scope(carrier) == nil
            && !(from.isEmpty && to.isEmpty)
    }

    /// Ersatzflug fragen: bei Ausfall mit weniger als 14 Tagen (oder unbekannt) und bei Nichtbeförderung.
    var asksReroute: Bool { asksReroute() }

    func asksReroute(now: Date = .now, calendar: Calendar = TextLanguage.calendar) -> Bool {
        let notice = knownNotice(now: now, calendar: calendar)
        return mode == .flight && (disruption == .deniedBoarding || (disruption == .cancellation && notice != nil && notice != .days14))
    }

    /// Zählt eine Verspätung für die Rechnung?
    var asksDelay: Bool { asksDelay() }

    func asksDelay(now: Date = .now, calendar: Calendar = TextLanguage.calendar) -> Bool {
        switch mode {
        case .flight: return disruption == .delay
        // Vor der Reise steht noch nicht fest, wann man ankommt.
        case .rail: return !(disruption == .cancellation && isAhead(now: now, calendar: calendar))
        case .bus: return disruption == .delay
        }
    }

    /// Wählbare Vorfälle: Bei der Bahn gibt es „nicht mitgenommen“ nicht.
    static func disruptions(for mode: TransportMode) -> [Disruption] {
        mode == .rail ? [.delay, .cancellation] : Disruption.allCases
    }

    /// Fragt die App nach der Ursache? Nicht bei Nichtbeförderung (C-22/11) und nicht beim Fernbus (dort ohne Einfluss).
    var asksCause: Bool { mode == .rail || (mode == .flight && disruption != .deniedBoarding) }

    var missing: [Need] { missing() }

    func missing(now: Date = .now, calendar: Calendar = TextLanguage.calendar) -> [Need] {
        var out: [Need] = []
        let asksDelay = asksDelay(now: now, calendar: calendar), asksReroute = asksReroute(now: now, calendar: calendar)
        if mode != .flight {
            if fromCountry == nil { out.append(.fromCountry) }
            if toCountry == nil { out.append(.toCountry) }
            // Ohne geprüfte Regel ändern die übrigen Antworten nichts.
            if hasNoRule { return out }
        }
        switch mode {
        case .flight:
            let a = Airports.find(from), b = Airports.find(to)
            if from.isEmpty { out.append(.from) }
            if to.isEmpty { out.append(.to) }
            if !from.isEmpty, !to.isEmpty {
                if flightDistance == nil { out.append(.distance) }
                if a == nil, departsEU == nil { out.append(.departsEU) }
                if b == nil, arrivesEU == nil { out.append(.arrivesEU) }
                if needsCarrierQuestion, carrierEU == nil, out.isEmpty { out.append(.carrierEU) }
            }
            if asksDelay, delayMinutes == nil { out.append(.delay) }
            if disruption == .cancellation, knownNotice(now: now, calendar: calendar) == nil { out.append(.notice) }
            if asksReroute {
                if rerouteOffered == nil { out.append(.reroute) }
                else if rerouteOffered == .yes, rerouteLater == nil || (disruption == .cancellation && rerouteEarlier == nil) { out.append(.rerouteTimes) }
            }
        case .rail:
            if ticket != .season, ticketPrice <= 0 { out.append(.price) }
            if asksDelay, delayMinutes == nil { out.append(.delay) }
        case .bus:
            if ticketPrice <= 0 { out.append(.price) }
            if busLong == nil { out.append(.busLong) }
            if asksDelay, delayMinutes == nil { out.append(.delay) }
            if choiceOffered == nil { out.append(.choice) }
        }
        if !yearChoices.isEmpty { out.append(.year) }
        else if disruption != .cancellation, isAhead(now: now, calendar: calendar) { out.append(.future) }
        return out
    }

    private func reroute(now: Date, calendar: Calendar) -> Reroute {
        guard asksReroute(now: now, calendar: calendar) else { return .notOffered }
        switch rerouteOffered {
        case .no: return .notOffered
        case .yes: return .offered(earlier: rerouteEarlier ?? 0, later: rerouteLater ?? 0)
        case .unknown, nil: return .unknown
        }
    }

    func assess(now: Date = .now, calendar: Calendar = TextLanguage.calendar) -> Assessment? {
        guard missing(now: now, calendar: calendar).isEmpty else { return nil }
        func open(_ key: String, _ source: String) -> Assessment {
            Assessment(verdict: .uncertain, certainty: .low, low: 0, high: 0, sourceKey: source, reasonKeys: [key], distanceKm: nil)
        }
        if hasNoRule { return open("why.ground.noRule", "") }
        if hasNoSeasonRate { return open("why.rail.seasonAbroad", RailRules.source) }
        if mode == .rail, disruption == .cancellation, isAhead(now: now, calendar: calendar) { return open("why.rail.advance", RailRules.source) }
        let day = DayKey.string(date, calendar: calendar)
        switch mode {
        case .flight:
            guard let km = flightDistance else { return nil }
            let law = FlightLaw.on(day)
            // Neues Recht, dessen Einzelwerte nicht am Verordnungstext geprüft sind: kein Betrag, der als geltend erscheint.
            if !law.isConfirmed { return open("why.flight.newLaw", law.sourceKey) }
            var r = FlightRules.assess(FlightCase(
                distanceKm: km, departsInScope: departsInScope, arrivesInScope: arrivesInScope, carrierInScope: carrierInScope,
                disruption: disruption, arrivalDelayMinutes: delayMinutes ?? 0,
                noticeDays: disruption == .cancellation ? knownNotice(now: now, calendar: calendar)?.days : nil,
                cause: cause, reroute: reroute(now: now, calendar: calendar), law: law))
            // Verjährt oder zu spät: nicht verschweigen, aber auch nicht „kein Anspruch“ sagen (hängt vom Recht des Landes ab).
            let limit = law == .eu2026 ? Deadlines.newFlightLimit(travel: date, calendar: calendar) : Deadlines.limitation(travel: date, calendar: calendar)
            if r.high > 0, Deadlines.daysLeft(until: limit, now: now, calendar: calendar) < 0 {
                r.markLate(law == .eu2026 ? "why.flight.expired9" : "why.flight.expired")
            }
            return r
        case .rail:
            var r = RailRules.assess(RailCase(ticketPrice: ticketPrice, arrivalDelayMinutes: delayMinutes ?? 0, forceMajeure: cause == .extraordinary,
                                              ticket: ticket, seasonRate: seasonRate, cancelled: disruption == .cancellation,
                                              exemptionPossible: !(fromCountry == "DE" && toCountry == "DE")))
            markLateGround(&r, now: now, calendar: calendar)
            return r
        case .bus:
            let km: Double? = busLong == .yes ? 250 : busLong == .no ? 0 : nil
            var r = BusRules.assess(BusCase(ticketPrice: ticketPrice, distanceKm: km, departureDelayMinutes: delayMinutes ?? 0,
                                            cancelled: disruption == .cancellation, choiceOffered: choiceOffered?.bool,
                                            overbooked: disruption == .deniedBoarding))
            markLateGround(&r, now: now, calendar: calendar)
            return r
        }
    }

    private func markLateGround(_ r: inout Assessment, now: Date, calendar: Calendar) {
        let limit = Deadlines.groundLimit(travel: date, calendar: calendar)
        if r.high > 0, Deadlines.daysLeft(until: limit, now: now, calendar: calendar) < 0 { r.markLate("why.ground.late") }
    }

    /// Neue Akte aus Eingabe und Ergebnis.
    func makeCase(_ a: Assessment, now: Date = .now) -> CaseFile {
        let c = CaseFile(kind: mode == .flight ? .flight : mode == .rail ? .rail : .bus, counterparty: "")
        c.passengerName = passengerName
        c.bookingCode = bookingCode
        fill(c, a, now: now)
        return c
    }

    /// Schreibt Reise, Vorfall und Ergebnis in die Akte (beim Anlegen und nach jeder Änderung). Eigene Angaben wie Name und Anschrift bleiben.
    func fill(_ c: CaseFile, _ a: Assessment, now: Date = .now) {
        let code = carrier.trimmingCharacters(in: .whitespaces)
        let number = mode == .flight ? Carriers.number(flightNumber, carrier: carrier) : flightNumber
        c.counterparty = mode == .flight ? Carriers.name(carrier) : code
        // Das Kürzel, nicht der Name: „SAS“ mit „SK1172“ ist Flug „SK 1172“.
        c.reference = mode == .flight && code.count <= 3 ? "\(Carriers.code(for: code)) \(number)".trimmingCharacters(in: .whitespaces) : flightNumber
        c.origin = mode == .flight ? from.uppercased() : from
        c.destination = mode == .flight ? to.uppercased() : to
        c.via = mode == .flight ? via.uppercased() : ""
        c.travel = date
        c.amountLow = a.low
        c.amountHigh = a.high
        c.reasonKeys = a.reasonKeys
        c.sourceKey = a.sourceKey
        c.disruptionRaw = disruption.rawValue
        c.delayMinutes = asksDelay(now: now) ? delayMinutes : nil
        c.ticketPrice = mode == .flight || ticket == .season && mode == .rail ? 0 : ticketPrice
        c.ticketKindRaw = mode == .rail ? ticket.rawValue : ""
        // Was heute aus dem Reisetag folgt (mindestens 14 Tage vorher erfahren), gilt auch später noch.
        var kept = self
        kept.heldDay = nil
        if mode == .flight, disruption == .cancellation { kept.notice = knownNotice(now: now) }
        c.inputRaw = Pack.string(kept)
    }

    mutating func apply(_ pass: BoardingPass, now: Date = .now) {
        // Alles Alte weg: Eine neue Bordkarte ist ein neuer Fall, ohne Verspätung und ohne Ursache.
        self = CheckInput()
        carrier = pass.carrier
        flightNumber = pass.flightNumber
        from = pass.from
        to = pass.to
        via = pass.via.joined(separator: ", ")
        passengerName = pass.passengerName
        bookingCode = pass.bookingCode
        if let d = pass.date(now: now) { date = d }
        // Unklares Jahr: zeigen und bestätigen lassen, nie still festlegen.
        if pass.yearIsOpen(now: now) { yearChoices = pass.dates(now: now).map { DayKey.string($0) } }
    }
}

extension Assessment {
    /// Frist vorbei: aus „kommt in Frage“ wird „offen“, der Grund steht oben.
    mutating func markLate(_ key: String) {
        verdict = .uncertain
        certainty = .low
        low = 0
        reasonKeys.insert(key, at: 0)
    }
}

// MARK: - Verbandsverfahren (Katalog)

/// Ein Eintrag aus Resources/verfahren.json. Nur Angaben mit Quelle; `verified == false` heißt: vor der Anmeldung im
/// Verbandsklageregister des Bundesamts für Justiz prüfen (Hürde „Katalog-Quelle“).
struct Proceeding: Codable, Identifiable, Equatable {
    enum Kind: String, Codable, CaseIterable { case data, energy, telecom, finance, travel, consumer }

    /// Übersetzte Texte je Sprache (Deutsch steht in `title`/`affected`).
    struct Texts: Codable, Equatable {
        let title: String?
        let affected: String?
    }

    let id: String
    let kind: Kind
    let title: String
    let plaintiff: String
    let defendant: String
    /// Wer betroffen sein kann (ein Satz, Deutsch; Übersetzungen in `i18n`).
    let affected: String
    let court: String?
    let source: URL
    let verified: Bool
    /// Ob ein Betrag erstritten werden soll (Abhilfeklage) oder nur festgestellt wird (Musterfeststellungsklage).
    let remedy: Bool
    /// Land des Verfahrens (ISO 3166, z. B. "DE"); fehlt = "DE" (ältere Katalog-Fassung).
    let country: String?
    let caseNumber: String?
    /// Stand der Anmeldung im Register laut Quelle: open | soon | closed | unknown.
    let registration: Registration?
    /// Datum, an dem die Angaben zuletzt mit der Quelle verglichen wurden (JJJJ-MM-TT).
    let asOf: String?
    /// Seit wann die Anmeldung laut Quelle offen ist (JJJJ-MM-TT), falls bekannt.
    let openSince: String?
    /// Letzter Tag der Anmeldung (JJJJ-MM-TT, einschließlich), sobald er feststeht (§ 46 VDuG).
    let registrationUntil: String?
    /// Klageart laut Register; fehlt = nach `remedy`.
    let procedure: Procedure?
    /// Nächster bekannter Termin.
    let nextEvent: NextEvent?
    let nextDate: String?
    /// Verbandsklageregister (Bundesamt für Justiz), Seite dieser Klage.
    let register: URL?
    let i18n: [String: Texts]?

    enum Registration: String, Codable { case open, soon, closed, unknown }
    enum Procedure: String, Codable { case abhilfe, muster, both, unknown }
    enum NextEvent: String, Codable { case hearing, judgment, eugh }

    var countryCode: String { (country ?? "DE").uppercased() }

    /// Ganze Tage bis zum letzten Anmeldetag (heute = 0); nil, wenn kein Datum feststeht. Es zählt der Tag in Deutschland.
    func daysLeft(now: Date = .now) -> Int? {
        guard let until = registrationUntil.flatMap({ DayKey.date($0, calendar: Self.berlin) }) else { return nil }
        return Deadlines.daysLeft(until: until, now: now, calendar: Self.berlin)
    }

    /// Stand der Anmeldung heute: Nach dem letzten Tag ist sie beendet, auch wenn die Liste noch „offen“ sagt.
    func state(now: Date = .now) -> Registration {
        if let left = daysLeft(now: now), left < 0 { return .closed }
        return registration ?? .unknown
    }

    var registrationState: Registration { state() }

    /// Anmeldung läuft in höchstens 30 Tagen ab.
    func endsSoon(now: Date = .now) -> Bool {
        guard state(now: now) == .open, let left = daysLeft(now: now) else { return false }
        return left <= 30
    }

    var procedureKind: Procedure { procedure ?? (remedy ? .abhilfe : .muster) }

    static let berlin: Calendar = {
        var c = Calendar(identifier: .gregorian)
        c.timeZone = TimeZone(identifier: "Europe/Berlin") ?? .current
        return c
    }()

    var registerLink: URL { register ?? ProceedingCatalog.registerURL }

    /// Titel und Betroffene in der gewählten App-Sprache (sonst Deutsch).
    func localTitle(_ lang: String = AppLang.current) -> String {
        lang == "de" ? title : (i18n?[lang]?.title ?? title)
    }

    func localAffected(_ lang: String = AppLang.current) -> String {
        lang == "de" ? affected : (i18n?[lang]?.affected ?? affected)
    }
}

extension Proceeding {
    /// Eine kurze Zeile, wer betroffen ist (Texte `proc.short.<id>`). Klagen, die erst mit einer neueren Liste kamen, haben
    /// keine; dann gilt der volle Text.
    var shortAffected: String {
        let key = "proc.short." + id
        let text = T(key)
        return text == key ? localAffected() : text
    }
}

/// Die Liste der Verfahren als Datei: Stand (`updated`) und Einträge. Ältere Fassung: nur die Liste.
struct ProceedingSnapshot: Equatable {
    var updated: Date?
    var proceedings: [Proceeding]
}

enum ProceedingCatalog {
    static let registerURL = URL(string: "https://www.bundesjustizamt.de/DE/Themen/Verbraucherrechte/VerbandsklageregisterMusterfeststellungsklagenregister/Verbandsklagenregister/Verbandsklagen/Verbandsklagen_node.html")!
    /// Öffentliche Datei ohne Nutzerdaten; die App lädt sie nur herunter (GET ohne Zusatzangaben), gesendet wird nichts.
    /// Feste Adresse der Hilfeseiten (docs/restitu/verfahren.json), nicht mehr ein Arbeitszweig. Vor jeder Änderung
    /// `python3 tools/pruefe_verfahren.py` laufen lassen und `updated` erhöhen: Die App übernimmt nur einen neueren Stand.
    static let remoteURL = URL(string: "https://nielspiter.github.io/Neue-App/restitu/verfahren.json")!
    /// Ab so vielen Tagen gilt der Stand als alt und wird deutlich gezeigt.
    static let staleDays = 30

    /// Ein Eintrag, der sich nicht lesen lässt (unbekannte Art, unbekannter Stand, kaputte Quelle), wird übersprungen –
    /// nicht die ganze Datei verworfen.
    private struct Lossy: Decodable {
        let value: Proceeding?
        init(from decoder: Decoder) throws { value = try? Proceeding(from: decoder) }
    }

    private struct FileForm: Decodable {
        let updated: String?
        let proceedings: [Lossy]
    }

    /// Nur Einträge mit https-Quelle und eindeutiger Kennung.
    private static func usable(_ list: [Lossy]) -> [Proceeding] {
        var seen = Set<String>()
        // Doppelte Kennungen: nur der erste Eintrag zählt.
        return list.compactMap(\.value).filter { $0.source.scheme == "https" && !$0.id.isEmpty && seen.insert($0.id).inserted }
    }

    static func load(bundle: Bundle = .main) -> [Proceeding] {
        loadSnapshot(bundle: bundle)?.proceedings ?? []
    }

    static func loadSnapshot(bundle: Bundle = .main) -> ProceedingSnapshot? {
        guard let url = bundle.url(forResource: "verfahren", withExtension: "json"),
              let data = try? Data(contentsOf: url) else { return nil }
        return snapshot(data)
    }

    static func decode(_ data: Data) -> [Proceeding] {
        snapshot(data)?.proceedings ?? []
    }

    /// Liest beide Formen (Objekt mit `updated` + `proceedings` oder nur die Liste). Leere oder kaputte Dateien: nil.
    static func snapshot(_ data: Data) -> ProceedingSnapshot? {
        let decoder = JSONDecoder()
        if let file = try? decoder.decode(FileForm.self, from: data) {
            let list = usable(file.proceedings)
            guard !list.isEmpty else { return nil }
            let updated = file.updated.flatMap(day) ?? list.compactMap { $0.asOf.flatMap(day) }.max()
            return ProceedingSnapshot(updated: updated, proceedings: list)
        }
        if let raw = try? decoder.decode([Lossy].self, from: data) {
            let list = usable(raw)
            guard !list.isEmpty else { return nil }
            return ProceedingSnapshot(updated: list.compactMap { $0.asOf.flatMap(day) }.max(), proceedings: list)
        }
        return nil
    }

    /// „2026-12-21“ → Datum (Mittag UTC, damit es in jeder Zeitzone derselbe Tag bleibt).
    static func day(_ text: String) -> Date? {
        let f = DateFormatter()
        f.calendar = Calendar(identifier: .gregorian)
        f.locale = Locale(identifier: "en_US_POSIX")
        f.timeZone = TimeZone(identifier: "UTC")
        f.dateFormat = "yyyy-MM-dd"
        return f.date(from: text).map { $0.addingTimeInterval(12 * 3600) }
    }

    /// Der neuere von zwei Ständen (gleich alt: der erste).
    static func newer(_ a: ProceedingSnapshot?, _ b: ProceedingSnapshot?) -> ProceedingSnapshot? {
        guard let a else { return b }
        guard let b else { return a }
        return (b.updated ?? .distantPast) > (a.updated ?? .distantPast) ? b : a
    }

    /// Stand älter als 30 Tage (oder unbekannt)?
    static func isStale(_ updated: Date?, now: Date = .now) -> Bool {
        guard let updated else { return true }
        return now.timeIntervalSince(updated) > Double(staleDays) * 86_400
    }

    /// Länder im Katalog, sortiert (für den Land-Filter).
    static func countries(_ list: [Proceeding]) -> [String] {
        Array(Set(list.map(\.countryCode))).sorted()
    }

    /// Filter nach Land (nil = alle) und Sortierung: offene Anmeldung zuerst, geschlossene zuletzt.
    static func filtered(_ list: [Proceeding], country: String?, now: Date = .now) -> [Proceeding] {
        let order: [Proceeding.Registration: Int] = [.open: 0, .soon: 1, .unknown: 2, .closed: 3]
        return list.filter { country == nil || $0.countryCode == country }
            .enumerated()
            .sorted { (order[$0.element.state(now: now)]!, $0.offset) < (order[$1.element.state(now: now)]!, $1.offset) }
            .map(\.element)
    }

    /// Klagen, deren Anmeldung bald endet, die früheste zuerst.
    static func endingSoon(_ list: [Proceeding], now: Date = .now) -> [Proceeding] {
        list.filter { $0.endsSoon(now: now) }.sorted { ($0.registrationUntil ?? "") < ($1.registrationUntil ?? "") }
    }

    /// Nach Stand der Anmeldung (offen, bald, unklar, beendet): Der Stand steht einmal als Überschrift statt in jeder Zeile.
    static func byState(_ list: [Proceeding], now: Date = .now) -> [(Proceeding.Registration, [Proceeding])] {
        [Proceeding.Registration.open, .soon, .unknown, .closed].compactMap { state in
            let items = list.filter { $0.state(now: now) == state }
            return items.isEmpty ? nil : (state, items)
        }
    }

    /// Nach Art gruppiert, Reihenfolge wie `Proceeding.Kind.allCases`.
    static func grouped(_ list: [Proceeding]) -> [(Proceeding.Kind, [Proceeding])] {
        Proceeding.Kind.allCases.compactMap { k in
            let items = list.filter { $0.kind == k }
            return items.isEmpty ? nil : (k, items)
        }
    }
}

/// „Was betrifft Sie?“: drei kurze Fragen (Bereich, Unternehmen, nur jetzt anmeldbar). Gefiltert werden nur mit dem Register
/// verglichene Klagen mit eigenem Registerlink und Prüfdatum. Die Antworten bleiben im Arbeitsspeicher.
struct ProceedingMatch: Equatable {
    var areas: Set<Proceeding.Kind> = []
    /// Beklagte Unternehmen (`Proceeding.defendant`).
    var companies: Set<String> = []
    var onlyOpen = false

    var isActive: Bool { !areas.isEmpty || !companies.isEmpty || onlyOpen }

    static func isChecked(_ p: Proceeding) -> Bool {
        p.verified && p.register != nil && p.asOf.flatMap(ProceedingCatalog.day) != nil
    }

    /// Antwortmöglichkeiten zur ersten Frage, in fester Reihenfolge.
    static func areaChoices(_ list: [Proceeding]) -> [Proceeding.Kind] {
        ProceedingCatalog.grouped(list.filter(isChecked)).map { $0.0 }
    }

    /// Antwortmöglichkeiten zur zweiten Frage: je Unternehmen eine Klage, nur aus den gewählten Bereichen.
    func companyChoices(_ list: [Proceeding]) -> [Proceeding] {
        var seen = Set<String>()
        return list.filter { Self.isChecked($0) && (areas.isEmpty || areas.contains($0.kind)) && seen.insert($0.defendant).inserted }
    }

    mutating func toggle(area: Proceeding.Kind, in list: [Proceeding]) {
        if areas.remove(area) == nil { areas.insert(area) }
        // Unternehmen, die nicht mehr zur Auswahl stehen, fallen mit weg.
        companies.formIntersection(companyChoices(list).map(\.defendant))
    }

    mutating func toggle(company: String) {
        if companies.remove(company) == nil { companies.insert(company) }
    }

    /// Ohne Antwort bleibt die Liste, wie sie ist.
    func apply(_ list: [Proceeding], now: Date = .now) -> [Proceeding] {
        guard isActive else { return list }
        return list.filter { p in
            Self.isChecked(p)
                && (areas.isEmpty || areas.contains(p.kind))
                && (companies.isEmpty || companies.contains(p.defendant))
                && (!onlyOpen || p.state(now: now) == .open)
        }
    }
}

/// Hält die Liste der Verfahren: mitgeliefert, zuletzt geladen (Zwischenspeicher auf dem iPhone) oder frisch aus dem Netz –
/// es gilt der neueste Stand. Ohne Netz bleibt die mitgelieferte bzw. zuletzt geladene Liste.
@MainActor
@Observable
final class CatalogStore {
    static let shared = CatalogStore()

    private(set) var proceedings: [Proceeding] = []
    private(set) var updated: Date?
    private(set) var isLoading = false
    private var didRefresh = false
    /// Neue und vorgemerkte Klagen (nur auf dem iPhone).
    private(set) var memory: ClaimMemory
    private let cacheURL: URL?
    private let defaults: UserDefaults
    private let download: () async -> Data?

    init(bundle: Bundle = .main, cacheURL: URL? = CatalogStore.defaultCacheURL, defaults: UserDefaults = .standard,
         now: Date = .now, download: @escaping () async -> Data? = CatalogStore.fetch) {
        self.cacheURL = cacheURL
        self.defaults = defaults
        self.download = download
        memory = ClaimMemory.load(defaults)
        let cached = cacheURL.flatMap { try? Data(contentsOf: $0) }.flatMap(ProceedingCatalog.snapshot)
        if let best = ProceedingCatalog.newer(ProceedingCatalog.loadSnapshot(bundle: bundle), cached) { apply(best, now: now) }
    }

    nonisolated static var defaultCacheURL: URL? {
        FileManager.default.urls(for: .applicationSupportDirectory, in: .userDomainMask).first?
            .appendingPathComponent("verfahren.json")
    }

    var isStale: Bool { ProceedingCatalog.isStale(updated) }

    func proceeding(id: String) -> Proceeding? { proceedings.first { $0.id == id } }

    /// Letzter Anmeldetag je Klage (JJJJ-MM-TT), für die Erinnerungen.
    var registrationDeadlines: [String: String] {
        Dictionary(proceedings.compactMap { p in p.registrationUntil.map { (p.id, $0) } }, uniquingKeysWith: { first, _ in first })
    }

    /// Einmal je App-Start nachladen. Ohne Netz gilt der Versuch nicht: Beim nächsten Öffnen lädt die App noch einmal.
    /// Liegt der letzte Abruf für eine vorgemerkte Klage länger zurück, auch in einer noch laufenden App.
    func refreshIfNeeded(now: Date = .now) async {
        let isDue = memory.watched.values.contains { now.timeIntervalSince($0.checkedAt) > 86_400 }
        guard !didRefresh || isDue, !isLoading else { return }
        didRefresh = await refresh(now: now)
    }

    // MARK: Neu und vorgemerkt

    private func remember(_ change: (inout ClaimMemory) -> Void) {
        var next = memory
        change(&next)
        guard next != memory else { return }
        memory = next
        if let data = try? JSONEncoder().encode(next) { defaults.set(data, forKey: ClaimMemory.key) }
    }

    func setWatched(_ id: String, _ on: Bool, now: Date = .now) { remember { $0.setWatched(id, on, now: now) } }

    func markSeen(_ id: String) { remember { $0.seen(id) } }

    /// „Alle Daten löschen“: nichts mehr vorgemerkt, nichts mehr neu.
    func forget() {
        defaults.removeObject(forKey: ClaimMemory.key)
        memory = ClaimMemory(known: Set(proceedings.map(\.id)))
    }

    /// Die öffentliche Datei (kein Konto, keine Kennung, keine Cookies); nil ohne brauchbare Antwort.
    nonisolated static func fetch() async -> Data? {
        let config = URLSessionConfiguration.ephemeral
        config.httpShouldSetCookies = false
        config.httpCookieAcceptPolicy = .never
        config.timeoutIntervalForRequest = 15
        let session = URLSession(configuration: config)
        defer { session.finishTasksAndInvalidate() }
        var request = URLRequest(url: ProceedingCatalog.remoteURL, cachePolicy: .reloadIgnoringLocalCacheData)
        request.httpMethod = "GET"
        guard let (data, response) = try? await session.data(for: request),
              (response as? HTTPURLResponse)?.statusCode == 200, data.count < 1_000_000 else { return nil }
        return data
    }

    /// Lädt die Liste; nur ein neuerer Stand ersetzt den alten. Gibt zurück, ob eine lesbare Liste kam.
    @discardableResult
    func refresh(now: Date = .now) async -> Bool {
        isLoading = true
        defer { isLoading = false }
        guard let data = await download(), let fresh = ProceedingCatalog.snapshot(data) else { return false }
        let current = ProceedingSnapshot(updated: updated, proceedings: proceedings)
        guard ProceedingCatalog.newer(current, fresh) == fresh, fresh != current else {
            remember { $0.checked(now) }
            return true
        }
        apply(fresh, now: now)
        remember { $0.checked(now) }
        if let cacheURL {
            try? FileManager.default.createDirectory(at: cacheURL.deletingLastPathComponent(), withIntermediateDirectories: true)
            try? data.write(to: cacheURL, options: .atomic)
        }
        return true
    }

    private func apply(_ snapshot: ProceedingSnapshot, now: Date) {
        proceedings = snapshot.proceedings
        updated = snapshot.updated
        remember { $0.take(snapshot.proceedings, now: now) }
    }
}

extension CaseFile {
    /// Name für Listen und Überschriften. Klagen heißen immer wie in der Liste, in der Sprache der App – nicht so, wie sie beim
    /// Anlegen hießen.
    @MainActor var listTitle: String {
        guard kind == .proceeding, let known = CatalogStore.shared.proceeding(id: proceedingID) else { return shortTitle }
        return known.localTitle()
    }
}

/// Was auf „Fristen“ steht (ohne Bildschirm, testbar): die früheste Frist ganz oben, dann was Sie selbst tun müssen, dann
/// das, worauf Sie nur warten. Jede offene Akte kommt genau einmal vor.
struct Agenda {
    var lead: CaseFile?
    /// Klage zur Akte ganz oben, wenn dort eine Anmeldung endet.
    var leadProceeding: Proceeding?
    var yours: [CaseFile] = []
    var later: [CaseFile] = []

    init(_ cases: [CaseFile], now: Date = .now, proceeding: (String) -> Proceeding?) {
        let open = cases.filter(\.isOpen)
        /// Letzter Tag, der jetzt zählt: Frist aus einem Brief oder Ende der Anmeldung in höchstens 30 Tagen.
        func deadline(_ c: CaseFile) -> Date? {
            // Ohne Anspruch steht die Akte nie oben: Es gibt nichts zu fordern.
            guard !c.hasNoClaim else { return nil }
            if let d = c.activeDeadline { return d }
            guard c.kind == .proceeding, c.stage == .draft, let p = proceeding(c.proceedingID), p.endsSoon(now: now) else { return nil }
            return p.registrationUntil.flatMap { DayKey.date($0) }
        }
        let dated = open.compactMap { c -> (CaseFile, Date)? in deadline(c).map { (c, $0) } }
        lead = dated.min(by: { $0.1 < $1.1 })?.0
        leadProceeding = lead.flatMap { $0.kind == .proceeding ? proceeding($0.proceedingID) : nil }
        for c in open where c !== lead {
            // Eine Klage, deren Anmeldung vorbei ist oder noch nicht begonnen hat, lässt sich gerade nicht erledigen.
            let state = c.kind == .proceeding ? proceeding(c.proceedingID)?.state(now: now) : nil
            if TurnLine.isYours(c, now: now), state != .closed, state != .soon { yours.append(c) } else { later.append(c) }
        }
        func byDay(_ a: CaseFile, _ b: CaseFile) -> Bool { (deadline(a) ?? .distantFuture) < (deadline(b) ?? .distantFuture) }
        yours.sort(by: byDay)
        later.sort(by: byDay)
    }
}

// MARK: - Anmeldung im Verbandsklageregister

/// Angaben, die man bei der Anmeldung im Register des Bundesamts für Justiz eintippt (§ 46 VDuG): zum Kopieren.
/// Kein Brief an die Gegenseite, keine Zahlfrist, kein Konto – die Anmeldung geht nur über das Register.
enum RegistrationFields {
    static func fields(_ c: CaseFile, _ p: Proceeding?) -> [LetterBuilder.Field] {
        var out = [
            LetterBuilder.Field(label: T("reg.f.name"), value: c.passengerName),
            LetterBuilder.Field(label: T("reg.f.address"), value: c.address),
            LetterBuilder.Field(label: T("reg.f.customer"), value: c.customerNumber),
            LetterBuilder.Field(label: T("reg.f.defendant"), value: p?.defendant ?? c.counterparty)
        ]
        if let court = p?.court { out.append(LetterBuilder.Field(label: T("reg.f.court"), value: court)) }
        if let number = p?.caseNumber { out.append(LetterBuilder.Field(label: T("reg.f.casenumber"), value: number)) }
        out.append(LetterBuilder.Field(label: T("reg.f.subject"), value: p?.localTitle() ?? c.reference))
        return out
    }

    /// Alle Angaben als Text zum Kopieren (leere Felder als „noch eintragen“).
    static func text(_ c: CaseFile, _ p: Proceeding?) -> String {
        let head = T("letter.subject.proceeding", p?.defendant ?? c.counterparty)
        return ([head] + lines(fields(c, p))).joined(separator: "\n")
    }

    /// „Bezeichnung: Wert“ je Feld; leere Felder als „noch eintragen“.
    static func lines(_ fields: [LetterBuilder.Field]) -> [String] {
        fields.map { f in
            let value = f.value.isEmpty ? T("reg.f.empty") : f.value
            return "\(f.label): \(value)"
        }
    }

    /// Die drei Schritte der Anmeldung, solange sie möglich ist.
    static var steps: [String] { [T("reg.s1"), T("reg.s2"), T("reg.s3", T("reg.markRegistered"))] }

    static func showsSteps(_ c: CaseFile, _ p: Proceeding?, now: Date = .now) -> Bool {
        guard c.stage == .draft else { return false }
        let state = p?.state(now: now)
        return state != .closed && state != .soon
    }

    /// Satz zum Stand der Anmeldung.
    static func stepText(_ c: CaseFile, _ p: Proceeding? = nil, now: Date = .now) -> String {
        switch c.stage {
        case .draft:
            guard let p else { return T("reg.step.draft") }
            if p.state(now: now) == .closed { return T("reg.step.closed") }
            if p.state(now: now) == .soon { return T("reg.step.soon") }
            if let until = p.registrationUntil.flatMap({ DayKey.date($0) }) { return T("reg.step.until", until.longDay) + " " + T("reg.step.draft") }
            return T("reg.step.draft")
        case .registered, .waitingFirst, .waitingSecond, .conciliation:
            let day = (c.registeredAt ?? c.sentAt ?? c.createdAt).longDay
            return T("reg.step.registered", day)
        case .paid: return T("case.step.paid", c.paidAmount.money())
        case .rejected: return T("reg.step.ended")
        }
    }

    static func actionTitle(_ a: CaseAction) -> String {
        switch a {
        case .letter: return T("case.letter")
        case .markSent: return T("case.markSent")
        case .letterAgain: return T("case.letterAgain")
        case .remind: return T("deadlines.remind")
        case .markReminded: return T("case.markReminded")
        case .paid: return T("deadlines.paid")
        case .rejected: return T("case.rejected")
        case .conciliation: return T("case.conciliation")
        case .conciliationLink: return T("case.soep")
        case .conciliationAbroad: return T("case.abroad")
        case .openRegister: return T("reg.open")
        case .markRegistered: return T("reg.markRegistered")
        case .proceedingEnded: return T("reg.ended")
        }
    }

    /// Alles, was der Bildschirm einer Verbandsklage-Akte zeigen kann (für den Test „kein Zahlungstext“).
    static func screenTexts(_ c: CaseFile, _ p: Proceeding?) -> [String] {
        var out = fields(c, p).flatMap { [$0.label, $0.value] }
        out += [text(c, p), stepText(c, p), LetterBuilder.full(c)]
        out += CaseFlow.actions(c).map(actionTitle) + steps
        out += ["reg.title", "reg.hint", "reg.copy", "reg.copied", "reg.copyAll", "reg.unknown", "reg.f.empty", "stage.registered",
                "stage.draft.proceeding"].map { T($0) }
        if let p { out += [p.localTitle(), p.localAffected()] }
        return out
    }
}

// MARK: - Anschreiben

/// Das eigene Anschreiben an die Gegenseite (statt Inkasso-Portal, keine Provision). Text in der gewählten App-Sprache.
enum LetterBuilder {
    struct Field: Equatable {
        let label: String
        let value: String
    }

    /// Was im Brief noch fehlt (Textschlüssel `letter.gap.<name>`). Erst ohne Lücken lässt er sich teilen.
    enum Gap: String, CaseIterable { case name, address, company, number, date, route, what, companions, iban, claim }

    static func gaps(_ c: CaseFile) -> [Gap] {
        guard c.kind != .proceeding else { return [] }
        var out: [Gap] = []
        func empty(_ s: String) -> Bool { s.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty }
        if empty(c.passengerName) { out.append(.name) }
        if empty(c.address) { out.append(.address) }
        if empty(c.counterparty) { out.append(.company) }
        if c.kind == .flight, !c.reference.contains(where: \.isNumber) { out.append(.number) }
        if c.travel == nil { out.append(.date) }
        if empty(c.origin) || empty(c.destination) { out.append(.route) }
        // Eine Verspätung ohne Dauer kann der Brief nicht behaupten (ältere Akten: mindestens 3 Stunden, wenn die Prüfung das ergab).
        if c.disruption == nil || (c.disruption == .delay && c.delayMinutes == nil && !c.reasonKeys.contains("why.flight.over3h")) { out.append(.what) }
        if c.persons > 1, empty(c.coTravellers) { out.append(.companions) }
        // Ohne IBAN geht der Brief auch; eine falsche darf nicht hinein.
        if !empty(c.iban), !IBAN.isValid(c.iban) { out.append(.iban) }
        if c.hasNoClaim { out.append(.claim) }
        return out
    }

    /// Angaben über dem Brief, die vor dem Absenden geprüft werden sollen.
    static func fields(_ c: CaseFile) -> [Field] {
        var out: [Field] = []
        if !c.reference.isEmpty { out.append(Field(label: T(c.kind == .flight ? "check.f.flight" : c.kind == .bus ? "mode.bus" : "mode.rail"), value: c.reference)) }
        if let d = c.travel { out.append(Field(label: T("letter.f.date"), value: d.longDay)) }
        if !c.origin.isEmpty { out.append(Field(label: T("letter.f.route"), value: "\(c.origin) → \(c.destination)")) }
        if !c.bookingCode.isEmpty { out.append(Field(label: T("letter.f.booking"), value: c.bookingCode)) }
        if c.claimAmount > 0 { out.append(Field(label: T("letter.f.amount"), value: c.claimAmount.money())) }
        return out
    }

    static func subject(_ c: CaseFile) -> String {
        switch c.kind {
        case .flight: return T("letter.subject.flight", c.reference)
        case .rail, .bus: return T("letter.subject.ground", c.reference.isEmpty ? c.counterparty : c.reference)
        case .proceeding: return T("letter.subject.proceeding", c.counterparty)
        }
    }

    /// Der Brief in seinen Teilen: Das Blatt auf dem Bildschirm und der geteilte Text entstehen aus denselben Angaben.
    struct Parts: Equatable {
        /// Name und Anschrift, zeilenweise.
        var sender: [String]
        var recipient: String
        /// „Frankfurt am Main, 25. Dezember 2026“.
        var placeAndDate: String
        var subject: String
        /// „Buchungscode X7KQ2P“ oder leer.
        var reference: String
        /// Anrede bis Gruß.
        var paragraphs: [String]
        var name: String
        /// Betrag und Zahltag: auf dem Blatt fett, im geteilten Text wie der übrige.
        var strong: [String] = []

        /// Der ganze Brief als Text, so wie er geteilt, kopiert und gespeichert wird.
        var text: String {
            let head = reference.isEmpty ? subject : subject + "\n" + reference
            return ([sender.joined(separator: "\n"), recipient, placeAndDate, head] + paragraphs + [name])
                .filter { !$0.isEmpty }.joined(separator: "\n\n")
        }
    }

    /// In der Sprache des Briefs; sie kann von der App abweichen.
    static func parts(_ c: CaseFile, reminder: Bool = false, now: Date = .now) -> Parts {
        guard !c.letterLang.isEmpty else { return write(c, reminder: reminder, now: now) }
        return AppLang.$letter.withValue(c.letterLang) { write(c, reminder: reminder, now: now) }
    }

    private static func write(_ c: CaseFile, reminder: Bool, now: Date) -> Parts {
        let name = c.passengerName.trimmingCharacters(in: .whitespacesAndNewlines)
        return Parts(sender: ([name] + addressLines(c.address)).filter { !$0.isEmpty },
                     recipient: ([c.counterparty] + addressLines(c.companyAddress)).filter { !$0.isEmpty }.joined(separator: "\n"),
                     placeAndDate: [place(c.address), now.longDay].filter { !$0.isEmpty }.joined(separator: ", "),
                     subject: subject(c),
                     reference: c.bookingCode.isEmpty ? "" : T("letter.f.booking") + " " + c.bookingCode,
                     paragraphs: paragraphs(c, reminder: reminder, now: now),
                     name: name,
                     strong: [c.claimAmount.money(), payUntil(reminder: reminder, now: now).longDay])
    }

    /// Der verschickte Brief als Blatt; nil, wenn der gespeicherte Wortlaut anders ist (ältere Fassung, andere Sprache,
    /// später geänderte Angaben). Dann gilt allein der gespeicherte Text.
    static func sentParts(_ c: CaseFile, reminder: Bool) -> Parts? {
        guard c.kind != .proceeding, let day = reminder ? c.reminderDay ?? c.remindedAt : c.letterDay ?? c.sentAt else { return nil }
        let rebuilt = parts(c, reminder: reminder, now: day)
        return rebuilt.text == (reminder ? c.reminderText : c.letterText) ? rebuilt : nil
    }

    static func addressLines(_ address: String) -> [String] {
        address.split(whereSeparator: { $0 == "\n" || $0 == "," }).map { $0.trimmingCharacters(in: .whitespaces) }.filter { !$0.isEmpty }
    }

    /// Ort aus der Anschrift: was hinter der Postleitzahl steht („60311 Frankfurt am Main“ → „Frankfurt am Main“).
    /// Ohne erkennbare Postleitzahl leer; dann steht oben nur das Datum.
    static func place(_ address: String) -> String {
        guard let code = try? NSRegularExpression(pattern: #"(?:^|\s)(?:[A-Z]{1,2}-)?(?:\d{2}-\d{3}|\d{4}-\d{3}|\d{4,5})\s+(?:[A-Z]{2}\s+)?(\p{L}.*)$"#) else { return "" }
        for line in addressLines(address).reversed() {
            guard let hit = code.firstMatch(in: line, range: NSRange(line.startIndex..., in: line)),
                  let range = Range(hit.range(at: 1), in: line) else { continue }
            return String(line[range])
        }
        return ""
    }

    /// Zahltag im Brief: 30 Tage nach dem Brief, 14 nach der Erinnerung.
    static func payUntil(reminder: Bool, now: Date) -> Date {
        Calendar.current.date(byAdding: .day, value: reminder ? Deadlines.secondDays : Deadlines.firstDays, to: now) ?? now
    }

    /// Anrede, Sachverhalt, Forderung, Frist, Konto, Gruß.
    private static func paragraphs(_ c: CaseFile, reminder: Bool, now: Date) -> [String] {
        let deadline = payUntil(reminder: reminder, now: now)
        var lines: [String] = [T("letter.greeting")]
        if reminder, let sent = c.sentAt { lines.append(T("letter.reminder.intro", sent.longDay)) }
        let date = c.travel?.longDay ?? "–"
        let src = T(c.sourceKey.isEmpty ? (c.kind == .flight ? "src.eu261" : c.kind == .bus ? "src.bus181" : "src.rail2021") : c.sourceKey)
        switch c.kind {
        case .flight:
            // „Ich war Fluggast“ stimmt nur, wenn man geflogen ist.
            var facts = T(flightWhatKey(c) == "letter.flight.what.delay" ? "letter.flight.facts" : "letter.flight.booked", c.reference, date, Airports.label(c.origin), Airports.label(c.destination))
            if !c.via.isEmpty { facts += " " + T("letter.flight.via", c.via) }
            if let m = c.delayMinutes, m > 0, flightWhatKey(c) == "letter.flight.what.delay" {
                facts += " " + T("letter.flight.what.delayTime", duration(m))
            } else {
                facts += " " + T(flightWhatKey(c))
            }
            lines.append(facts)
            if c.persons > 1 {
                lines.append(T("letter.persons", c.coTravellers.replacingOccurrences(of: "\n", with: ", ")))
                lines.append(T("letter.flight.claim.persons", c.amountHigh.money(), src, c.claimAmount.money()))
            } else {
                lines.append(T("letter.flight.claim", c.claimAmount.money(), src))
            }
        case .rail, .bus:
            var facts = T(c.ticketKind == .season ? "letter.ground.season" : "letter.ground.trip", c.reference.isEmpty ? c.counterparty : c.reference, date,
                          c.origin.isEmpty ? "–" : c.origin, c.destination.isEmpty ? "–" : c.destination)
            facts += " " + groundWhat(c)
            if c.ticketPrice > 0 { facts += " " + T("letter.ground.price", c.ticketPrice.money()) }
            lines.append(facts)
            lines.append(T("letter.ground.claim", c.claimAmount.money(), src))
        case .proceeding:
            break
        }
        lines.append(T("letter.deadline", deadline.longDay))
        lines.append(IBAN.isValid(c.iban) ? T("letter.bank", IBAN.grouped(c.iban)) : T("letter.bank.later"))
        lines.append(T("letter.closing"))
        return lines.filter { !$0.isEmpty }
    }

    static func duration(_ minutes: Int) -> String { T("common.hm", minutes / 60, minutes % 60) }

    /// Was bei Bahn oder Bus passiert ist. Beim Bus zählen Abfahrt, Ausfall und Überbuchung, nicht die Ankunft.
    static func groundWhat(_ c: CaseFile) -> String {
        let time = c.delayMinutes.flatMap { $0 > 0 ? duration($0) : nil }
        // Nur wer „Nein“ geantwortet hat, behauptet das auch. „Weiß ich nicht“ bleibt aus dem Brief.
        let noChoice = c.kind == .bus && c.choiceOffered == .no ? T("letter.bus.noChoice") : ""
        var what: [String] = []
        switch (c.kind, c.disruption) {
        case (.bus, .delay?): what = [time.map { T("letter.bus.what.delay", $0) } ?? "", noChoice]
        case (.bus, .cancellation?): what = [T("letter.bus.what.cancel"), noChoice]
        case (.bus, .deniedBoarding?): what = [T("letter.bus.what.denied"), noChoice]
        case (_, .cancellation?): what = [T("letter.rail.what.cancel"), time.map { T("letter.rail.what.delay", $0) } ?? ""]
        case (_, .delay?): what = [time.map { T("letter.rail.what.delay", $0) } ?? ""]
        default: break
        }
        return what.filter { !$0.isEmpty }.joined(separator: " ")
    }

    /// Was beim Flug passiert ist: aus der Akte, bei älteren Akten aus den Gründen der Prüfung.
    static func flightWhatKey(_ c: CaseFile) -> String {
        switch c.disruption {
        case .deniedBoarding?: return "letter.flight.what.denied"
        case .cancellation?: return "letter.flight.what.cancel"
        case .delay?, nil: return "letter.flight.what.delay"
        }
    }

    static func full(_ c: CaseFile, reminder: Bool = false, now: Date = .now) -> String {
        // Verbandsklage: kein Brief an die Gegenseite, nur die Angaben für das Register (ohne Frist und Konto).
        if c.kind == .proceeding {
            return subject(c) + "\n\n" + RegistrationFields.lines(RegistrationFields.fields(c, nil)).joined(separator: "\n")
        }
        return parts(c, reminder: reminder, now: now).text
    }
}

/// Prüfsumme und Schreibweise einer IBAN (ISO 13616, Rest 97).
enum IBAN {
    static func clean(_ raw: String) -> String { raw.uppercased().filter { !$0.isWhitespace } }

    static func isValid(_ raw: String) -> Bool {
        let s = clean(raw)
        guard (15...34).contains(s.count), s.allSatisfy({ $0.isASCII && ($0.isLetter || $0.isNumber) }),
              s.prefix(2).allSatisfy(\.isLetter), s.dropFirst(2).prefix(2).allSatisfy(\.isNumber) else { return false }
        if s.hasPrefix("DE"), s.count != 22 { return false }
        var rest = 0
        for ch in String(s.dropFirst(4)) + String(s.prefix(4)) {
            guard let v = Int(String(ch), radix: 36) else { return false }
            rest = (rest * (v > 9 ? 100 : 10) + v) % 97
        }
        return rest == 1
    }

    /// „DE12 3456 …“.
    static func grouped(_ raw: String) -> String {
        let s = Array(clean(raw))
        return stride(from: 0, to: s.count, by: 4).map { String(s[$0..<min($0 + 4, s.count)]) }.joined(separator: " ")
    }
}
