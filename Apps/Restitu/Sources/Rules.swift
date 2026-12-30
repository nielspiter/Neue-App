import Foundation
import PhotoCore

/// Fahrgastrechte, berechnet auf dem iPhone (SOLL.md 14 A-K2-1). Nur feste Gesetzessätze, keine KI-Schätzung.
/// Ergebnis ist nie „Ihnen stehen … zu“, sondern immer „kommt in Frage, wenn …“ mit Spanne, Sicherheit und Quelle.
/// Quellen (geprüft am 24.12.2026):
/// - Flug: VO (EG) 261/2004 Art. 3, 4, 5, 6, 7; EuGH C-402/07 (3 Stunden), C-22/11 (Nichtbeförderung), C-11/11 und C-559/16 (Umsteigen,
///   Luftlinie Start–Endziel); für Reisetage ab 23.10.2027 VO (EU) 2026/2202 (Amtsblatt L 2026/2202).
/// - Bahn: VO (EU) 2021/782 Art. 18, 19, 28; Pauschalen für Zeitkarten laut bahn.de und Europäischem Verbraucherzentrum (evz.de).
/// - Fernbus: VO (EU) 181/2011 Art. 19, 27.
/// Grundsatz: Fehlt eine Angabe, wird gefragt oder „offen“ gezeigt – nie „kein Anspruch“ daraus abgeleitet.
enum Verdict: String, Codable, CaseIterable {
    /// kommt in Frage
    case likely
    /// unsicher (z. B. Ursache unbekannt)
    case uncertain
    /// eher nicht
    case unlikely
}

enum Certainty: String, Codable, CaseIterable { case high, medium, low }

enum TransportMode: String, Codable, CaseIterable { case flight, rail, bus }

/// Antwort auf eine Frage. „Weiß nicht“ ist erlaubt und ergibt ein offenes Ergebnis, keine Absage.
enum Answer: String, Codable, CaseIterable {
    case yes, no, unknown

    var bool: Bool? { self == .yes ? true : self == .no ? false : nil }
    init(_ value: Bool?) { self = value == true ? .yes : value == false ? .no : .unknown }
}

/// Wann über den Ausfall informiert wurde (die Stufen aus Art. 5 Abs. 1 c VO 261/2004).
enum Notice: String, Codable, CaseIterable {
    case under7, days7to13, days14, unknown

    /// Ein Tageswert innerhalb der Stufe für die Rechnung; nil = nicht bekannt.
    var days: Int? {
        switch self {
        case .under7: return 0
        case .days7to13: return 7
        case .days14: return 14
        case .unknown: return nil
        }
    }
}

/// Ersatzflug: wie viel früher ab, wie viel später am Ziel (Minuten).
enum Reroute: Equatable {
    case notOffered
    case unknown
    case offered(earlier: Int, later: Int)
}

/// Was ist passiert?
enum Disruption: String, Codable, CaseIterable {
    case delay
    case cancellation
    case deniedBoarding
}

/// Ursache, soweit bekannt. Außergewöhnliche Umstände (Wetter, Fluglotsenstreik, Sicherheit) schließen Flug-Entschädigung meist aus.
enum Cause: String, Codable, CaseIterable {
    case unknown
    /// Technik, Personalmangel, Streik eigener Leute: zählt nicht als außergewöhnlich (EuGH C-549/07, C-195/17).
    case airlineFault
    /// Wetter, Fluglotsen, Sicherheitslage, Vogelschlag.
    case extraordinary
}

/// Art eines Grundes: erfüllt (Haken) oder einschränkend/verneinend (neutrales Zeichen).
enum ReasonKind: Equatable {
    case met, limit

    /// Einschränkende oder verneinende Gründe; alle übrigen gelten als erfüllt.
    static let limiting: Set<String> = [
        "why.flight.outOfScope", "why.flight.scopeUnknown", "why.flight.under3h", "why.flight.notice14", "why.flight.longhaulHalf",
        "why.flight.half2026", "why.flight.rerouteHalf", "why.flight.rerouteClose", "why.flight.rerouteUnknown", "why.flight.deniedTerms",
        "why.flight.cancelUnknownNotice", "why.flight.expired", "why.flight.expired9", "why.cause.extraordinary", "why.cause.unknown",
        "why.rail.under60", "why.rail.min4", "why.rail.forceMajeure", "why.rail.collect", "why.rail.season20", "why.rail.refund",
        "why.flight.newLaw", "why.ground.noRule", "why.rail.national", "why.rail.seasonAbroad", "why.rail.advance",
        "why.bus.under250", "why.bus.distanceUnknown", "why.bus.under120", "why.bus.choiceOffered", "why.bus.choiceUnknown", "why.ground.late"
    ]

    static func of(_ key: String) -> ReasonKind { limiting.contains(key) ? .limit : .met }
}

struct Assessment: Equatable {
    var verdict: Verdict
    var certainty: Certainty
    /// Untere und obere Grenze in Euro (gleich, wenn fest).
    var low: Double
    var high: Double
    /// Textschlüssel der Rechtsgrundlage, z. B. "src.eu261".
    var sourceKey: String
    /// Textschlüssel der Begründung, in Reihenfolge.
    var reasonKeys: [String]
    /// Kilometer (Flug: Großkreis; Bahn/Bus: Angabe des Nutzers), falls bekannt.
    var distanceKm: Double?

    var isFixed: Bool { low == high }
    /// Lohnt ein Brief? Nicht bei 0 € und nicht, solange kleine Zeitkarten-Beträge erst gesammelt werden müssen.
    var canClaim: Bool { high > 0 && !reasonKeys.contains("why.rail.collect") }
    /// Dafür gibt es keine Regel, die wir an einer Quelle geprüft haben: kein Betrag, aber auch kein „kein Anspruch“.
    var hasNoRule: Bool { reasonKeys.contains { ["why.ground.noRule", "why.rail.seasonAbroad", "why.flight.newLaw", "why.flight.outOfScope"].contains($0) } }
    /// Satz zur Sicherheit; bei „eher nicht“ nie „Voraussetzungen erfüllt“.
    var certaintyKey: String { verdict == .unlikely ? "certainty.notMet" : "certainty.\(certainty.rawValue)" }
}

// MARK: - Flug (VO 261/2004)

struct Airport: Equatable, Identifiable {
    let code: String
    let city: String
    let lat: Double
    let lon: Double
    /// Land (ISO 3166).
    let country: String
    /// Ort, Name und andere Schreibweisen, klein und ohne Akzente (nur für die Suche).
    let search: String

    var id: String { code }
    /// Flughafen in der EU, im EWR oder in der Schweiz (Geltungsbereich der Verordnung).
    var inScope: Bool { Airports.scopeCountries.contains(country) }
}

enum Airports {
    /// EU-Staaten mit den französischen Gebieten, in denen EU-Recht gilt (GF GP MQ RE YT MF), dazu Island, Norwegen, Liechtenstein, Schweiz.
    /// Nicht dabei: Vereinigtes Königreich, Färöer, Grönland, Französisch-Polynesien. Nordzypern (ECN) und Spitzbergen (LYR) fehlen
    /// in der Liste mit Absicht: dort fragt die App nach.
    static let scopeCountries: Set<String> = [
        "AT", "BE", "BG", "CY", "CZ", "DE", "DK", "EE", "ES", "FI", "FR", "GR", "HR", "HU", "IE", "IT", "LT", "LU", "LV", "MT", "NL", "PL", "PT",
        "RO", "SE", "SI", "SK", "GF", "GP", "MQ", "RE", "YT", "MF", "IS", "NO", "LI", "CH"
    ]

    /// Alle Flughäfen mit Linienverkehr (rund 4.000), aus Resources/flughaefen.csv (OurAirports, gemeinfrei; tools/flughaefen.py).
    static let all: [Airport] = load()
    private static let byCode: [String: Airport] = Dictionary(all.map { ($0.code, $0) }, uniquingKeysWith: { first, _ in first })

    private static func load() -> [Airport] {
        guard let url = Bundle.main.url(forResource: "flughaefen", withExtension: "csv"),
              let text = try? String(contentsOf: url, encoding: .utf8) else { return [] }
        return text.split(separator: "\n").compactMap { line in
            let f = line.split(separator: ";", omittingEmptySubsequences: false).map(String.init)
            guard f.count == 6, let lat = Double(f[2]), let lon = Double(f[3]) else { return nil }
            return Airport(code: f[0], city: f[1], lat: lat, lon: lon, country: f[4], search: fold(f[1] + " " + f[5]))
        }
    }

    static func fold(_ text: String) -> String {
        text.folding(options: [.diacriticInsensitive, .caseInsensitive], locale: Locale(identifier: "en_US_POSIX"))
    }

    static func find(_ code: String) -> Airport? {
        byCode[code.trimmingCharacters(in: .whitespaces).uppercased()]
    }

    /// Suche nach Ort, Name oder Code: genauer Code zuerst, dann Orte, die so beginnen, dann der Rest.
    static func search(_ text: String, limit: Int = 40) -> [Airport] {
        let q = fold(text.trimmingCharacters(in: .whitespaces))
        guard q.count >= 2 else { return [] }
        let code = q.uppercased()
        var ranked: [(Int, Airport)] = []
        for a in all {
            if a.code == code { ranked.append((0, a)) }
            else if a.search.hasPrefix(q) { ranked.append((a.inScope ? 1 : 2, a)) }
            else if a.search.contains(" " + q) { ranked.append((a.inScope ? 3 : 4, a)) }
        }
        return ranked.enumerated().sorted { ($0.element.0, $0.offset) < ($1.element.0, $1.offset) }.prefix(limit).map(\.element.1)
    }

    /// „Lissabon (LIS)“ in der Sprache der App, bei unbekanntem Code nur der Code.
    static func label(_ code: String) -> String {
        guard let a = find(code) else { return code.uppercased() }
        return "\(a.localCity) (\(a.code))"
    }

    /// Großkreis-Entfernung in km (Haversine, Erdradius 6371 km) – so rechnen auch Gerichte nach Art. 7 Abs. 4.
    static func distanceKm(_ a: Airport, _ b: Airport) -> Double {
        let r = 6371.0
        let p1 = a.lat * .pi / 180, p2 = b.lat * .pi / 180
        let dp = (b.lat - a.lat) * .pi / 180, dl = (b.lon - a.lon) * .pi / 180
        let h = sin(dp / 2) * sin(dp / 2) + cos(p1) * cos(p2) * sin(dl / 2) * sin(dl / 2)
        return 2 * r * asin(min(1, sqrt(h)))
    }
}

/// Welches Recht gilt, hängt vom Reisetag ab.
enum FlightLaw: Equatable {
    /// VO (EG) 261/2004.
    case eu2004
    /// VO (EU) 2026/2202, für Flüge ab dem 23.10.2027 (Geltungstag laut EFTA, efta.int/eea-lex/32026R2202, geprüft 27.12.2026).
    case eu2026

    /// Sind Beträge und Fristen am Verordnungstext geprüft? Beim neuen Recht nicht: Die Halbierung bis 4 Stunden und die 9 Monate
    /// stehen bisher nur in der Fachpresse. Solange nennt die App dafür keinen Betrag (`CheckInput.assess`).
    var isConfirmed: Bool { self == .eu2004 }

    static let newFrom = "2027-10-23"

    /// Reisetag als „JJJJ-MM-TT“.
    static func on(_ day: String) -> FlightLaw { day >= newFrom ? .eu2026 : .eu2004 }

    var sourceKey: String { self == .eu2004 ? "src.eu261" : "src.eu2026" }
}

struct FlightCase: Equatable {
    /// Luftlinie vom Start bis zum Endziel der Buchung (EuGH C-559/16).
    var distanceKm: Double
    /// Abflug im Geltungsbereich (nil = nicht bekannt).
    var departsInScope: Bool?
    /// Ankunft im Geltungsbereich (nil = nicht bekannt).
    var arrivesInScope: Bool?
    /// Fluggesellschaft aus dem Geltungsbereich (nur wichtig bei Abflug außerhalb; nil = nicht bekannt).
    var carrierInScope: Bool?
    var disruption: Disruption
    /// Verspätung am Endziel in Minuten (Türöffnung, EuGH C-452/13).
    var arrivalDelayMinutes: Int
    /// Bei Annullierung: wie viele Tage vorher informiert.
    var noticeDays: Int?
    var cause: Cause
    /// Bei Annullierung und Nichtbeförderung: Ersatzflug.
    var reroute: Reroute = .notOffered
    var law: FlightLaw = .eu2004
}

enum FlightRules {
    static let source = "src.eu261"

    /// Entfernungsstufe nach Art. 7 Abs. 1: 250 / 400 / 600 €.
    static func band(distanceKm: Double, bothInScope: Bool) -> Double {
        if distanceKm <= 1500 { return 250 }
        if bothInScope || distanceKm <= 3500 { return 400 }
        return 600
    }

    /// Fällt der Flug unter das EU-Recht? nil = lässt sich mit den Angaben nicht sagen.
    static func applies(_ f: FlightCase) -> Bool? {
        if f.departsInScope == true { return true }
        if f.arrivesInScope == true, f.carrierInScope == true { return true }
        if f.departsInScope == false, f.arrivesInScope == false || f.carrierInScope == false { return false }
        return nil
    }

    /// Kein Anspruch wegen eines eng passenden Ersatzflugs (Art. 5 Abs. 1 c ii/iii; neu: weniger als 14 Tage einheitlich).
    static func rerouteIsClose(notice: Int, earlier: Int, later: Int, law: FlightLaw) -> Bool {
        if law == .eu2026 { return earlier <= 60 && later <= 120 }
        return notice >= 7 ? (earlier <= 120 && later < 240) : (earlier <= 60 && later < 120)
    }

    /// Kürzung um die Hälfte bei Ersatzflug (Art. 7 Abs. 2): Ankunft höchstens 2, 3 oder 4 Stunden später; neu einheitlich 4 Stunden.
    static func rerouteHalves(band: Double, later: Int, law: FlightLaw) -> Bool {
        if law == .eu2026 { return later <= 240 }
        return later <= (band == 250 ? 120 : band == 400 ? 180 : 240)
    }

    static func assess(_ f: FlightCase) -> Assessment {
        let src = f.law.sourceKey
        func no(_ key: String) -> Assessment {
            Assessment(verdict: .unlikely, certainty: .high, low: 0, high: 0, sourceKey: src, reasonKeys: [key], distanceKm: f.distanceKm)
        }
        let scope = applies(f)
        if scope == false { return no("why.flight.outOfScope") }

        // Innerhalb des Geltungsbereichs höchstens 400 €. Ist ein Ort unbekannt, bleiben über 3.500 km beide Stufen möglich.
        let knownBoth: Bool? = f.departsInScope == false || f.arrivesInScope == false ? false
            : (f.departsInScope == true && f.arrivesInScope == true ? true : nil)
        let top = band(distanceKm: f.distanceKm, bothInScope: knownBoth ?? false)
        let bottom = band(distanceKm: f.distanceKm, bothInScope: knownBoth ?? true)

        var reasons = [scope == nil ? "why.flight.scopeUnknown" : "why.flight.scope"]
        var low = bottom, high = top
        /// Etwas Entscheidendes ist offen (außer der Ursache): Spanne ab 0 €, „hängt noch ab“.
        var open = scope == nil

        switch f.disruption {
        case .delay:
            // Bisher „drei Stunden oder mehr“ (C-402/07), im neuen Recht „mehr als drei Stunden“.
            guard f.law == .eu2004 ? f.arrivalDelayMinutes >= 180 : f.arrivalDelayMinutes > 180 else { return no("why.flight.under3h") }
            reasons.append("why.flight.over3h")
            if f.law == .eu2026, f.arrivalDelayMinutes <= 240 {
                low /= 2; high /= 2
                reasons.append("why.flight.half2026")
            } else if f.law == .eu2004, top == 600, f.arrivalDelayMinutes < 240 {
                // Langstrecke mit 3–4 h: Kürzung um die Hälfte möglich (Art. 7 Abs. 2 c, C-402/07 Rn. 63).
                low = 300; high = bottom == 600 ? 300 : bottom
                reasons.append("why.flight.longhaulHalf")
            }
        case .cancellation:
            if let d = f.noticeDays, d >= 14 { return no("why.flight.notice14") }
            if f.noticeDays == nil {
                open = true
                reasons.append("why.flight.cancelUnknownNotice")
            } else {
                reasons.append("why.flight.cancelShortNotice")
            }
            switch f.reroute {
            case .notOffered: break
            case .unknown:
                open = true
                reasons.append("why.flight.rerouteUnknown")
            case .offered(let earlier, let later):
                if let d = f.noticeDays, rerouteIsClose(notice: d, earlier: earlier, later: later, law: f.law) {
                    return no("why.flight.rerouteClose")
                }
                if rerouteHalves(band: top, later: later, law: f.law) {
                    low /= 2; high /= 2
                    reasons.append("why.flight.rerouteHalf")
                }
            }
        case .deniedBoarding:
            reasons.append("why.flight.denied")
            if case .offered(_, let later) = f.reroute, rerouteHalves(band: top, later: later, law: f.law) {
                low /= 2; high /= 2
                reasons.append("why.flight.rerouteHalf")
            } else if f.reroute == .unknown {
                low /= 2
                reasons.append("why.flight.rerouteUnknown")
            }
            reasons.append("why.flight.deniedTerms")
        }
        reasons.append(top == 250 ? "why.flight.band250" : top == 400 ? "why.flight.band400" : "why.flight.band600")

        func result(_ v: Verdict, _ c: Certainty) -> Assessment {
            Assessment(verdict: v, certainty: c, low: low, high: high, sourceKey: src, reasonKeys: reasons, distanceKm: f.distanceKm)
        }
        // Bei Nichtbeförderung zählt die Ursache nicht: Außergewöhnliche Umstände entlasten hier nicht (EuGH C-22/11).
        let cause: Cause = f.disruption == .deniedBoarding ? .airlineFault : f.cause
        if f.disruption != .deniedBoarding {
            reasons.append(cause == .airlineFault ? "why.cause.airline" : cause == .unknown ? "why.cause.unknown" : "why.cause.extraordinary")
        }
        if cause == .extraordinary { low = 0; return result(.uncertain, .low) }
        if open { low = 0; return result(.uncertain, .medium) }
        return result(.likely, cause == .unknown ? .medium : .high)
    }
}

// MARK: - Bahn (VO 2021/782) und Fernbus (VO 181/2011)

enum TicketKind: String, Codable, CaseIterable { case single, returnTrip, season }

/// Pauschalen je Verspätungsfall für Zeitkarten (bahn.de und evz.de, geprüft 24.12.2026); höchstens 25 % des Kartenwerts.
enum SeasonRate: String, Codable, CaseIterable {
    case local2, local1, long2, long1, bahncard2, bahncard1

    var amount: Double {
        switch self {
        case .local2: return 1.5
        case .local1: return 2.25
        case .long2: return 5
        case .long1: return 7.5
        case .bahncard2: return 10
        case .bahncard1: return 15
        }
    }
}

struct RailCase: Equatable {
    var ticketPrice: Double
    var arrivalDelayMinutes: Int
    /// Höhere Gewalt (Unwetter, Personen im Gleis): seit 7.6.2023 kein Anspruch (Art. 19 Abs. 10). Streik des Bahnpersonals zählt nicht dazu.
    var forceMajeure: Bool = false
    var ticket: TicketKind = .single
    var seasonRate: SeasonRate = .local2
    var cancelled: Bool = false
    /// Nicht nur innerhalb Deutschlands: Einige EU-Staaten nehmen Stadt-, Vorort- und Regionalzüge aus (Art. 2 VO 2021/782).
    var exemptionPossible: Bool = false
}

/// Für welche Länder Bahn- und Busregeln belegt sind (N2). Für alle übrigen nennt die App keinen Betrag.
/// - Bahn: VO (EU) 2021/782 gilt in der Union. Norwegen, die Schweiz und das Vereinigte Königreich sind hier nicht belegt.
/// - Fernbus: VO (EU) 181/2011 Art. 2 Abs. 1: Abfahrt oder Ankunft in einem Mitgliedstaat (gesetze.legal/eu/vo_eu_2011_181/2).
/// Stand 27.12.2026.
enum Countries {
    static let eu: Set<String> = [
        "AT", "BE", "BG", "CY", "CZ", "DE", "DK", "EE", "ES", "FI", "FR", "GR", "HR", "HU", "IE", "IT", "LT", "LU", "LV", "MT", "NL", "PL", "PT",
        "RO", "SE", "SI", "SK"
    ]
    static let others = ["AL", "BA", "CH", "GB", "LI", "MD", "ME", "MK", "NO", "RS", "TR", "UA"]
    /// Ein Land, das nicht in der Auswahl steht.
    static let elsewhere = "XX"

    static func hasRule(_ mode: TransportMode, from: String, to: String) -> Bool {
        switch mode {
        case .flight: return true
        case .rail: return eu.contains(from) && eu.contains(to)
        case .bus: return eu.contains(from) || eu.contains(to)
        }
    }

    static func name(_ code: String) -> String {
        code == elsewhere ? T("country.other") : Locale(identifier: AppLang.current).localizedString(forRegionCode: code) ?? code
    }

    /// Zur Auswahl, nach Namen sortiert; „anderes Land“ am Ende.
    static var choices: [(code: String, name: String)] {
        let locale = Locale(identifier: AppLang.current)
        return (Array(eu) + others).map { (code: $0, name: name($0)) }
            .sorted { $0.name.compare($1.name, options: .caseInsensitive, locale: locale) == .orderedAscending }
            + [(code: elsewhere, name: name(elsewhere))]
    }
}

enum RailRules {
    static let source = "src.rail2021"
    /// Unter 4 € muss das Unternehmen nicht zahlen (Art. 19 Abs. 8).
    static let minimumPayout = 4.0

    static func share(delayMinutes: Int) -> Double {
        if delayMinutes >= 120 { return 0.5 }
        if delayMinutes >= 60 { return 0.25 }
        return 0
    }

    static func assess(_ r: RailCase) -> Assessment {
        func result(_ v: Verdict, _ c: Certainty, _ low: Double, _ high: Double, _ reasons: [String]) -> Assessment {
            // Wer wegen des Ausfalls nicht gefahren ist, bekommt den Fahrpreis zurück (Art. 18): immer dazusagen.
            // Bei einer möglichen Ausnahme des Landes bleibt ein offener Punkt.
            Assessment(verdict: v, certainty: r.exemptionPossible && high > 0 && c == .high ? .medium : c, low: low, high: high, sourceKey: source,
                       reasonKeys: reasons + (r.exemptionPossible && high > 0 ? ["why.rail.national"] : [])
                           + (r.cancelled && r.ticket != .season ? ["why.rail.refund"] : []), distanceKm: nil)
        }
        if r.ticket == .season {
            guard r.arrivalDelayMinutes >= 60 else { return result(.uncertain, .low, 0, 0, ["why.rail.season20"]) }
            let amount = r.seasonRate.amount
            if r.forceMajeure {
                return result(.uncertain, .low, 0, amount, ["why.rail.season", "why.rail.forceMajeure"] + (amount < minimumPayout ? ["why.rail.collect"] : []))
            }
            if amount < minimumPayout { return result(.likely, .medium, amount, amount, ["why.rail.season", "why.rail.collect"]) }
            return result(.likely, .high, amount, amount, ["why.rail.season"])
        }
        let s = share(delayMinutes: r.arrivalDelayMinutes)
        guard s > 0 else {
            // Ausfall ohne Ankunft am selben Tag ist oben nicht erfasst; die Erstattung nach Art. 18 bleibt möglich.
            return result(r.cancelled ? .uncertain : .unlikely, r.cancelled ? .low : .high, 0, 0, ["why.rail.under60"])
        }
        // Hin- und Rückfahrkarte: Nur die betroffene Fahrt zählt, also der halbe Preis (Art. 19 Abs. 2, evz.de).
        let base = r.ticket == .returnTrip ? r.ticketPrice / 2 : r.ticketPrice
        let amount = roundCents(base * s)
        var reasons = [s == 0.5 ? "why.rail.50" : "why.rail.25"]
        if r.ticket == .returnTrip { reasons.append("why.rail.return") }
        if amount < minimumPayout { return result(.unlikely, .high, 0, 0, reasons + ["why.rail.min4"]) }
        if r.forceMajeure { return result(.uncertain, .low, 0, amount, reasons + ["why.rail.forceMajeure"]) }
        return result(.likely, .high, amount, amount, reasons)
    }
}

struct BusCase: Equatable {
    var ticketPrice: Double
    /// Planmäßige Strecke in km (Anspruch nur ab 250 km); nil = nicht bekannt.
    var distanceKm: Double?
    /// Abfahrt vom Busbahnhof verspätet in Minuten.
    var departureDelayMinutes: Int
    var cancelled: Bool
    /// Hat das Unternehmen die Wahl zwischen Weiterfahrt und Erstattung angeboten? Dann keine 50 % (Art. 19 Abs. 2). nil = nicht bekannt.
    var choiceOffered: Bool?
    /// Trotz Fahrkarte nicht mitgenommen (überbucht): zählt wie ein Ausfall (Art. 19 Abs. 1).
    var overbooked: Bool = false
}

enum BusRules {
    static let source = "src.bus181"

    static func assess(_ b: BusCase) -> Assessment {
        func no(_ key: String, _ c: Certainty = .high) -> Assessment {
            Assessment(verdict: .unlikely, certainty: c, low: 0, high: 0, sourceKey: source, reasonKeys: [key], distanceKm: b.distanceKm)
        }
        if let km = b.distanceKm, km < 250 { return no("why.bus.under250") }
        guard b.cancelled || b.overbooked || b.departureDelayMinutes > 120 else { return no("why.bus.under120") }
        if b.choiceOffered == true { return no("why.bus.choiceOffered", .medium) }
        let amount = roundCents(b.ticketPrice * 0.5)
        var reasons = ["why.bus.50"]
        if b.distanceKm == nil { reasons.append("why.bus.distanceUnknown") }
        if b.choiceOffered == nil { reasons.append("why.bus.choiceUnknown") }
        let open = reasons.count > 1
        return Assessment(verdict: open ? .uncertain : .likely, certainty: open ? .medium : .high, low: open ? 0 : amount, high: amount,
                          sourceKey: source, reasonKeys: reasons, distanceKm: b.distanceKm)
    }
}

/// Kaufmännisch auf Cent runden (22,475 → 22,48).
func roundCents(_ v: Double) -> Double {
    (v * 100 + 1e-9).rounded(.toNearestOrAwayFromZero) / 100
}

/// Ein Tag ohne Uhrzeit und Zeitzone („2027-01-01“): bleibt derselbe Tag, egal wo das iPhone gerade ist.
enum DayKey {
    static func string(_ date: Date, calendar: Calendar = TextLanguage.calendar) -> String {
        var greg = Calendar(identifier: .gregorian)
        greg.timeZone = calendar.timeZone
        let c = greg.dateComponents([.year, .month, .day], from: date)
        return String(format: "%04d-%02d-%02d", c.year ?? 0, c.month ?? 0, c.day ?? 0)
    }

    /// Mittag dieses Tages in der Zeitzone des Kalenders.
    static func date(_ day: String, calendar: Calendar = TextLanguage.calendar) -> Date? {
        let parts = day.split(separator: "-").compactMap { Int($0) }
        guard parts.count == 3 else { return nil }
        var greg = Calendar(identifier: .gregorian)
        greg.timeZone = calendar.timeZone
        return greg.date(from: DateComponents(year: parts[0], month: parts[1], day: parts[2], hour: 12))
    }
}

// MARK: - Fristen-Wache

/// Frist 1 (Antwort auf das Anschreiben) → Frist 2 (Erinnerung) → Schlichtung (Schlichtungsstelle Reise & Verkehr, früher söp) → Verjährung.
enum Deadlines {
    /// Frist im ersten Anschreiben (Annahme, wie Flugärger/Verbraucherzentrale: 30 Tage).
    static let firstDays = 30
    /// Frist in der Erinnerung.
    static let secondDays = 14

    enum Stage: String, Codable, CaseIterable {
        case draft, waitingFirst, waitingSecond, conciliation, paid, rejected
        /// Nur bei Verbandsklagen: im Register angemeldet. Keine Zahlfrist, das Verfahren läuft beim Gericht.
        case registered
    }

    static func firstDeadline(sent: Date, calendar: Calendar = TextLanguage.calendar) -> Date {
        calendar.date(byAdding: .day, value: firstDays, to: calendar.startOfDay(for: sent)) ?? sent
    }

    static func secondDeadline(reminded: Date, calendar: Calendar = TextLanguage.calendar) -> Date {
        calendar.date(byAdding: .day, value: secondDays, to: calendar.startOfDay(for: reminded)) ?? reminded
    }

    /// Regelverjährung in Deutschland: 3 Jahre ab Ende des Jahres der Reise (§§ 195, 199 BGB).
    static func limitation(travel: Date, calendar: Calendar = TextLanguage.calendar) -> Date {
        let year = calendar.component(.year, from: travel)
        return calendar.date(from: DateComponents(year: year + 3, month: 12, day: 31)) ?? travel
    }

    /// Bahn und Fernbus: Beschwerde beim Unternehmen binnen 3 Monaten (VO 2021/782 Art. 28 Abs. 2, VO 181/2011 Art. 27).
    /// Die Deutsche Bahn nennt für Entschädigungen 12 Monate; gezeigt wird die kürzere, sichere Frist.
    static func groundLimit(travel: Date, calendar: Calendar = TextLanguage.calendar) -> Date {
        calendar.date(byAdding: .month, value: 3, to: calendar.startOfDay(for: travel)) ?? travel
    }

    /// Neues Fluggastrecht: 9 Monate ab dem Abflug (laut Fachpresse, neuer Art. 7 Abs. 9 VO 2026/2202). Nicht am Verordnungstext
    /// geprüft; die App nennt den Tag deshalb nur als vorsichtigen Rat.
    static func newFlightLimit(travel: Date, calendar: Calendar = TextLanguage.calendar) -> Date {
        calendar.date(byAdding: .month, value: 9, to: calendar.startOfDay(for: travel)) ?? travel
    }

    /// Schlichtung ohne Antwort erst nach mehr als zwei Monaten (§ 57b Abs. 2 LuftVG): Brief 24.12.2026 → ab 25.2.2027.
    static func conciliationEarliest(sent: Date, calendar: Calendar = TextLanguage.calendar) -> Date {
        let months = calendar.date(byAdding: .month, value: 2, to: calendar.startOfDay(for: sent)) ?? sent
        return calendar.date(byAdding: .day, value: 1, to: months) ?? months
    }

    /// Ganze Tage bis zur Frist (heute = 0, gestern abgelaufen = -1).
    static func daysLeft(until deadline: Date, now: Date = .now, calendar: Calendar = TextLanguage.calendar) -> Int {
        calendar.dateComponents([.day], from: calendar.startOfDay(for: now), to: calendar.startOfDay(for: deadline)).day ?? 0
    }
}

/// Provision von Inkasso-Portalen: 20 bis 50 Prozent (Europäisches Verbraucherzentrum Deutschland, evz.de, Stand 31.3.2026,
/// abgerufen 24.12.2026). Gezeigt wird überall ein Beispiel mit 30 Prozent, immer als Beispiel benannt.
enum Commission {
    static let typicalShare = 0.30
    static func saved(on amount: Double) -> Double { roundCents(amount * typicalShare) }
}
