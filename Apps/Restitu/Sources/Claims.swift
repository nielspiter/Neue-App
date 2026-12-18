import Foundation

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

    /// „LH 1172“.
    var flight: String { "\(carrier) \(flightNumber)" }

    /// Datum aus dem Tag im Jahr: das jüngste passende Datum, das nicht in der Zukunft liegt.
    func date(now: Date = .now, calendar: Calendar = .current) -> Date? {
        let year = calendar.component(.year, from: now)
        for y in [year, year - 1] {
            guard let jan1 = calendar.date(from: DateComponents(year: y, month: 1, day: 1)),
                  let d = calendar.date(byAdding: .day, value: dayOfYear - 1, to: jan1) else { continue }
            if d <= now, calendar.component(.year, from: d) == y { return d }
        }
        return nil
    }
}

enum BoardingPassParser {
    /// Liest den Pflichtteil des ersten Flugabschnitts. Gibt nil zurück, wenn es keine Bordkarte ist.
    static func parse(_ raw: String) -> BoardingPass? {
        let s = Array(raw)
        guard s.count >= 58, s[0] == "M", s[1].isNumber else { return nil }
        func field(_ start: Int, _ len: Int) -> String {
            String(s[start..<min(start + len, s.count)]).trimmingCharacters(in: .whitespaces)
        }
        let name = field(2, 20)
        let pnr = field(23, 7)
        let from = field(30, 3)
        let to = field(33, 3)
        let carrier = field(36, 3)
        let number = field(39, 5)
        guard from.count == 3, to.count == 3, from.allSatisfy(\.isLetter), to.allSatisfy(\.isLetter),
              let day = Int(field(44, 3)), (1...366).contains(day), !carrier.isEmpty else { return nil }
        // Führende Nullen weg, Buchstaben-Zusatz bleibt („0117A“ → „117A“).
        var flightNo = Substring(number)
        while flightNo.count > 1, flightNo.first == "0" { flightNo = flightNo.dropFirst() }
        return BoardingPass(passengerName: displayName(name), bookingCode: pnr, from: from.uppercased(), to: to.uppercased(),
                            carrier: carrier.uppercased(), flightNumber: String(flightNo), dayOfYear: day)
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

/// Fluggesellschaften mit Betriebsgenehmigung in der EU, Island, Norwegen oder der Schweiz (Art. 3 Abs. 1 b VO 261/2004).
/// Annahme: Liste der häufigsten Gesellschaften; unbekannte gelten als „nicht EU“ (dann zählt nur der Abflug in der EU).
enum Carriers {
    static let euCodes: Set<String> = [
        "LH", "EW", "4U", "OS", "LX", "SN", "DE", "X3", "EN", "AF", "KL", "HV", "TO", "IB", "I2", "VY", "UX", "NT", "AZ",
        "SK", "DY", "D8", "AY", "TP", "S4", "EI", "FR", "RK", "LO", "OK", "W6", "W4", "BT", "A3", "OA", "JU", "OU", "RO",
        "FB", "LG", "EC", "EJU", "WK", "2L", "FI", "HG", "4Y", "V7"
    ]

    static func isEU(_ code: String) -> Bool { euCodes.contains(code.uppercased()) }

    /// Namen der häufigsten Gesellschaften (für Anschreiben und Liste); sonst bleibt der Code stehen.
    static let names: [String: String] = [
        "LH": "Lufthansa", "EW": "Eurowings", "4U": "Germanwings", "OS": "Austrian Airlines", "LX": "Swiss", "SN": "Brussels Airlines",
        "DE": "Condor", "X3": "TUIfly", "AF": "Air France", "KL": "KLM", "IB": "Iberia", "VY": "Vueling", "AZ": "ITA Airways",
        "SK": "SAS", "DY": "Norwegian", "AY": "Finnair", "TP": "TAP Air Portugal", "EI": "Aer Lingus", "FR": "Ryanair",
        "LO": "LOT", "W6": "Wizz Air", "A3": "Aegean", "U2": "easyJet", "EC": "easyJet Europe", "BA": "British Airways",
        "TK": "Turkish Airlines", "EK": "Emirates", "UA": "United", "DL": "Delta", "AA": "American Airlines", "PC": "Pegasus"
    ]

    static func name(_ code: String) -> String { names[code.uppercased()] ?? code.uppercased() }
}

// MARK: - Prüfung zusammensetzen

/// Eingaben des Bildschirms „Prüfen“ in einer Form, die sich prüfen und testen lässt.
struct CheckInput: Equatable {
    var mode: TransportMode = .flight
    var carrier = ""
    var flightNumber = ""
    var from = ""
    var to = ""
    var date: Date = .now
    var disruption: Disruption = .delay
    var delayMinutes = 0
    var noticeDays: Int?
    var cause: Cause = .unknown
    var ticketPrice: Double = 0
    var distanceKm: Double = 0
    var choiceOffered = false
    /// Nur wenn ein Flughafen nicht in der Liste steht: Angabe des Nutzers (Annahme: EU).
    var departsEU = true
    var arrivesEU = true
    var passengerName = ""
    var bookingCode = ""

    /// Flug: Entfernung aus den Flughäfen (Großkreis), sonst Angabe des Nutzers.
    var flightDistance: Double? {
        guard let a = Airports.find(from), let b = Airports.find(to) else { return distanceKm > 0 ? distanceKm : nil }
        return Airports.distanceKm(a, b)
    }

    func assess() -> Assessment? {
        switch mode {
        case .flight:
            guard let km = flightDistance else { return nil }
            let a = Airports.find(from), b = Airports.find(to)
            return FlightRules.assess(FlightCase(
                distanceKm: km,
                departsInScope: a?.inScope ?? departsEU,
                arrivesInScope: b?.inScope ?? arrivesEU,
                carrierInScope: Carriers.isEU(carrier),
                disruption: disruption,
                arrivalDelayMinutes: delayMinutes,
                noticeDays: disruption == .cancellation ? noticeDays : nil,
                cause: cause))
        case .rail:
            guard ticketPrice > 0 else { return nil }
            return RailRules.assess(RailCase(ticketPrice: ticketPrice, arrivalDelayMinutes: delayMinutes,
                                             forceMajeure: cause == .extraordinary))
        case .bus:
            guard ticketPrice > 0 else { return nil }
            return BusRules.assess(BusCase(ticketPrice: ticketPrice, distanceKm: distanceKm, departureDelayMinutes: delayMinutes,
                                           cancelled: disruption == .cancellation, choiceOffered: choiceOffered))
        }
    }

    /// Neue Akte aus Eingabe und Ergebnis.
    func makeCase(_ a: Assessment) -> CaseFile {
        let kind: CaseKind = mode == .flight ? .flight : mode == .rail ? .rail : .bus
        let party = mode == .flight ? Carriers.name(carrier) : carrier
        let ref = mode == .flight ? "\(carrier.uppercased()) \(flightNumber)".trimmingCharacters(in: .whitespaces) : flightNumber
        let c = CaseFile(kind: kind, counterparty: party, reference: ref)
        c.origin = from.uppercased()
        c.destination = to.uppercased()
        c.travelDate = date
        c.passengerName = passengerName
        c.bookingCode = bookingCode
        c.amountLow = a.low
        c.amountHigh = a.high
        c.reasonKeys = a.reasonKeys
        c.sourceKey = a.sourceKey
        return c
    }

    mutating func apply(_ pass: BoardingPass, now: Date = .now) {
        mode = .flight
        carrier = pass.carrier
        flightNumber = pass.flightNumber
        from = pass.from
        to = pass.to
        passengerName = pass.passengerName
        bookingCode = pass.bookingCode
        if let d = pass.date(now: now) { date = d }
    }
}

// MARK: - Verbandsverfahren (Katalog)

/// Ein Eintrag aus Resources/verfahren.json. Nur Angaben mit Quelle; `verified == false` heißt: vor der Anmeldung im
/// Verbandsklageregister des Bundesamts für Justiz prüfen (Hürde „Katalog-Quelle“).
struct Proceeding: Codable, Identifiable, Equatable {
    enum Kind: String, Codable, CaseIterable { case data, energy, telecom, finance, travel, consumer }

    let id: String
    let kind: Kind
    let title: String
    let plaintiff: String
    let defendant: String
    /// Wer betroffen sein kann (ein Satz, Deutsch; in der App mit Hinweis auf die Quelle).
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

    enum Registration: String, Codable { case open, soon, closed, unknown }

    var countryCode: String { (country ?? "DE").uppercased() }
    var registrationState: Registration { registration ?? .unknown }
}

enum ProceedingCatalog {
    static let registerURL = URL(string: "https://www.bundesjustizamt.de/DE/Themen/Buergerdienste/Verbandsklageregister/Verbandsklageregister_node.html")!

    static func load(bundle: Bundle = .main) -> [Proceeding] {
        guard let url = bundle.url(forResource: "verfahren", withExtension: "json"),
              let data = try? Data(contentsOf: url) else { return [] }
        return decode(data)
    }

    static func decode(_ data: Data) -> [Proceeding] {
        (try? JSONDecoder().decode([Proceeding].self, from: data)) ?? []
    }

    /// Länder im Katalog, sortiert (für den Land-Filter).
    static func countries(_ list: [Proceeding]) -> [String] {
        Array(Set(list.map(\.countryCode))).sorted()
    }

    /// Filter nach Land (nil = alle) und Sortierung: offene Anmeldung zuerst, geschlossene zuletzt.
    static func filtered(_ list: [Proceeding], country: String?) -> [Proceeding] {
        let order: [Proceeding.Registration: Int] = [.open: 0, .soon: 1, .unknown: 2, .closed: 3]
        return list.filter { country == nil || $0.countryCode == country }
            .enumerated()
            .sorted { (order[$0.element.registrationState]!, $0.offset) < (order[$1.element.registrationState]!, $1.offset) }
            .map(\.element)
    }

    /// Nach Art gruppiert, Reihenfolge wie `Proceeding.Kind.allCases`.
    static func grouped(_ list: [Proceeding]) -> [(Proceeding.Kind, [Proceeding])] {
        Proceeding.Kind.allCases.compactMap { k in
            let items = list.filter { $0.kind == k }
            return items.isEmpty ? nil : (k, items)
        }
    }
}

// MARK: - Anschreiben

/// Das eigene Anschreiben an die Gegenseite (statt Inkasso-Portal, keine Provision). Text in der gewählten App-Sprache.
enum LetterBuilder {
    struct Field: Equatable {
        let label: String
        let value: String
    }

    /// Felder, die im Brief unterstrichen erscheinen und vor dem Absenden geprüft werden sollen.
    static func fields(_ c: CaseFile) -> [Field] {
        var out: [Field] = []
        if !c.reference.isEmpty { out.append(Field(label: T("letter.f.reference"), value: c.reference)) }
        if let d = c.travelDate { out.append(Field(label: T("letter.f.date"), value: d.formatted(.dateTime.day().month(.wide).year().locale(AppLang.locale)))) }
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

    static func body(_ c: CaseFile, reminder: Bool = false, now: Date = .now) -> String {
        let deadline = Calendar.current.date(byAdding: .day, value: reminder ? Deadlines.secondDays : Deadlines.firstDays, to: now) ?? now
        let dl = deadline.formatted(.dateTime.day().month(.wide).year().locale(AppLang.locale))
        var lines: [String] = []
        lines.append(T("letter.greeting"))
        if reminder, let sent = c.sentAt {
            lines.append(T("letter.reminder.intro", sent.formatted(.dateTime.day().month(.wide).year().locale(AppLang.locale))))
        }
        let date = c.travelDate?.formatted(.dateTime.day().month(.wide).year().locale(AppLang.locale)) ?? "–"
        switch c.kind {
        case .flight:
            lines.append(T("letter.flight.facts", c.reference, date, c.origin, c.destination) + " " + T(flightWhatKey(c)))
            lines.append(T("letter.flight.claim", c.claimAmount.money(), T(c.sourceKey.isEmpty ? "src.eu261" : c.sourceKey)))
        case .rail, .bus:
            lines.append(T("letter.ground.facts", c.reference.isEmpty ? c.counterparty : c.reference, date))
            lines.append(T("letter.ground.claim", c.claimAmount.money(), T(c.sourceKey.isEmpty ? "src.rail2021" : c.sourceKey)))
        case .proceeding:
            lines.append(T("letter.proceeding.body", c.counterparty))
        }
        lines.append(T("letter.deadline", dl))
        lines.append(T("letter.bank"))
        lines.append(T("letter.closing"))
        lines.append(c.passengerName.isEmpty ? T("letter.name.placeholder") : c.passengerName)
        return lines.joined(separator: "\n\n")
    }

    /// Was passiert ist, aus den Gründen der Prüfung (keine Sammelformel „verspätet bzw. ausgefallen“).
    static func flightWhatKey(_ c: CaseFile) -> String {
        if c.reasonKeys.contains("why.flight.denied") { return "letter.flight.what.denied" }
        if c.reasonKeys.contains(where: { $0.hasPrefix("why.flight.cancel") || $0 == "why.flight.notice14" }) { return "letter.flight.what.cancel" }
        return "letter.flight.what.delay"
    }

    static func full(_ c: CaseFile, reminder: Bool = false, now: Date = .now) -> String {
        subject(c) + "\n\n" + body(c, reminder: reminder, now: now)
    }
}
