import Foundation

/// Fahrgastrechte, berechnet auf dem iPhone (SOLL.md 14 A-K2-1). Nur feste Gesetzessätze, keine KI-Schätzung.
/// Ergebnis ist nie „Ihnen stehen … zu“, sondern immer „kommt in Frage, wenn …“ mit Spanne, Sicherheit und Quelle.
/// Quellen: VO (EG) 261/2004 Art. 5, 6, 7 (+ EuGH C-402/07 „Sturgeon“), VO (EU) 2021/782 Art. 19, VO (EU) 181/2011 Art. 19.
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
        "why.flight.outOfScope", "why.flight.under3h", "why.flight.notice14", "why.flight.longhaulHalf",
        "why.flight.cancelUnknownNotice", "why.cause.extraordinary", "why.cause.unknown",
        "why.rail.under60", "why.rail.min4", "why.rail.forceMajeure",
        "why.bus.under250", "why.bus.under120", "why.bus.choiceOffered"
    ]

    static func of(_ key: String) -> ReasonKind { limiting.contains(key) ? .limit : .met }
}

struct Assessment: Equatable {
    var verdict: Verdict
    var certainty: Certainty
    /// Untere und obere Grenze in Euro (gleich, wenn fest).
    var low: Double
    var high: Double
    /// Textschlüssel der Rechtsgrundlage, z. B. "src.eu261.art7".
    var sourceKey: String
    /// Textschlüssel der Begründung, in Reihenfolge.
    var reasonKeys: [String]
    /// Kilometer (Flug: Großkreis; Bahn/Bus: Angabe des Nutzers), falls bekannt.
    var distanceKm: Double?

    var isFixed: Bool { low == high }
}

// MARK: - Flug (VO 261/2004)

struct Airport: Equatable {
    let code: String
    let city: String
    let lat: Double
    let lon: Double
    /// Flughafen in der EU, im EWR oder der Schweiz (Geltungsbereich der Verordnung).
    let inScope: Bool
}

enum Airports {
    /// Gekürzte Liste der wichtigsten Flughäfen; Rest per Eingabe „Entfernung in km“.
    static let all: [Airport] = [
        Airport(code: "FRA", city: "Frankfurt", lat: 50.0333, lon: 8.5706, inScope: true),
        Airport(code: "MUC", city: "München", lat: 48.3538, lon: 11.7861, inScope: true),
        Airport(code: "BER", city: "Berlin", lat: 52.3667, lon: 13.5033, inScope: true),
        Airport(code: "DUS", city: "Düsseldorf", lat: 51.2895, lon: 6.7668, inScope: true),
        Airport(code: "HAM", city: "Hamburg", lat: 53.6304, lon: 9.9882, inScope: true),
        Airport(code: "CGN", city: "Köln/Bonn", lat: 50.8659, lon: 7.1427, inScope: true),
        Airport(code: "STR", city: "Stuttgart", lat: 48.6899, lon: 9.2220, inScope: true),
        Airport(code: "HAJ", city: "Hannover", lat: 52.4611, lon: 9.6851, inScope: true),
        Airport(code: "NUE", city: "Nürnberg", lat: 49.4987, lon: 11.0669, inScope: true),
        Airport(code: "LEJ", city: "Leipzig/Halle", lat: 51.4239, lon: 12.2364, inScope: true),
        Airport(code: "BRE", city: "Bremen", lat: 53.0475, lon: 8.7867, inScope: true),
        Airport(code: "VIE", city: "Wien", lat: 48.1103, lon: 16.5697, inScope: true),
        Airport(code: "SZG", city: "Salzburg", lat: 47.7933, lon: 13.0043, inScope: true),
        Airport(code: "ZRH", city: "Zürich", lat: 47.4647, lon: 8.5492, inScope: true),
        Airport(code: "GVA", city: "Genève", lat: 46.2381, lon: 6.1090, inScope: true),
        Airport(code: "AMS", city: "Amsterdam", lat: 52.3086, lon: 4.7639, inScope: true),
        Airport(code: "BRU", city: "Bruxelles", lat: 50.9014, lon: 4.4844, inScope: true),
        Airport(code: "CDG", city: "Paris", lat: 49.0097, lon: 2.5479, inScope: true),
        Airport(code: "ORY", city: "Paris-Orly", lat: 48.7262, lon: 2.3652, inScope: true),
        Airport(code: "NCE", city: "Nice", lat: 43.6584, lon: 7.2159, inScope: true),
        Airport(code: "LYS", city: "Lyon", lat: 45.7256, lon: 5.0811, inScope: true),
        Airport(code: "MAD", city: "Madrid", lat: 40.4719, lon: -3.5626, inScope: true),
        Airport(code: "BCN", city: "Barcelona", lat: 41.2971, lon: 2.0785, inScope: true),
        Airport(code: "PMI", city: "Palma", lat: 39.5517, lon: 2.7388, inScope: true),
        Airport(code: "AGP", city: "Málaga", lat: 36.6749, lon: -4.4991, inScope: true),
        Airport(code: "LPA", city: "Gran Canaria", lat: 27.9319, lon: -15.3866, inScope: true),
        Airport(code: "TFS", city: "Tenerife Sur", lat: 28.0445, lon: -16.5725, inScope: true),
        Airport(code: "LIS", city: "Lisboa", lat: 38.7742, lon: -9.1342, inScope: true),
        Airport(code: "OPO", city: "Porto", lat: 41.2481, lon: -8.6814, inScope: true),
        Airport(code: "FAO", city: "Faro", lat: 37.0144, lon: -7.9659, inScope: true),
        Airport(code: "FCO", city: "Roma", lat: 41.8003, lon: 12.2389, inScope: true),
        Airport(code: "MXP", city: "Milano", lat: 45.6306, lon: 8.7281, inScope: true),
        Airport(code: "VCE", city: "Venezia", lat: 45.5053, lon: 12.3519, inScope: true),
        Airport(code: "NAP", city: "Napoli", lat: 40.8860, lon: 14.2908, inScope: true),
        Airport(code: "ATH", city: "Athína", lat: 37.9364, lon: 23.9445, inScope: true),
        Airport(code: "HER", city: "Heraklion", lat: 35.3397, lon: 25.1803, inScope: true),
        Airport(code: "WAW", city: "Warszawa", lat: 52.1657, lon: 20.9671, inScope: true),
        Airport(code: "KRK", city: "Kraków", lat: 50.0777, lon: 19.7848, inScope: true),
        Airport(code: "PRG", city: "Praha", lat: 50.1008, lon: 14.2600, inScope: true),
        Airport(code: "BUD", city: "Budapest", lat: 47.4369, lon: 19.2556, inScope: true),
        Airport(code: "CPH", city: "København", lat: 55.6180, lon: 12.6560, inScope: true),
        Airport(code: "ARN", city: "Stockholm", lat: 59.6519, lon: 17.9186, inScope: true),
        Airport(code: "OSL", city: "Oslo", lat: 60.1939, lon: 11.1004, inScope: true),
        Airport(code: "HEL", city: "Helsinki", lat: 60.3172, lon: 24.9633, inScope: true),
        Airport(code: "DUB", city: "Dublin", lat: 53.4213, lon: -6.2701, inScope: true),
        Airport(code: "LHR", city: "London", lat: 51.4700, lon: -0.4543, inScope: false),
        Airport(code: "IST", city: "İstanbul", lat: 41.2753, lon: 28.7519, inScope: false),
        Airport(code: "AYT", city: "Antalya", lat: 36.8987, lon: 30.8005, inScope: false),
        Airport(code: "HRG", city: "Hurghada", lat: 27.1783, lon: 33.7994, inScope: false),
        Airport(code: "DXB", city: "Dubai", lat: 25.2528, lon: 55.3644, inScope: false),
        Airport(code: "JFK", city: "New York", lat: 40.6413, lon: -73.7781, inScope: false),
        Airport(code: "BKK", city: "Bangkok", lat: 13.6900, lon: 100.7501, inScope: false),
    ]

    static func find(_ code: String) -> Airport? {
        let c = code.trimmingCharacters(in: .whitespaces).uppercased()
        return all.first { $0.code == c }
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

struct FlightCase: Equatable {
    var distanceKm: Double
    /// Abflug im Geltungsbereich.
    var departsInScope: Bool
    /// Ankunft im Geltungsbereich.
    var arrivesInScope: Bool
    /// Fluggesellschaft aus dem Geltungsbereich (nur wichtig bei Abflug außerhalb).
    var carrierInScope: Bool
    var disruption: Disruption
    /// Verspätung bei Ankunft in Minuten (Türöffnung, EuGH C-452/13).
    var arrivalDelayMinutes: Int
    /// Bei Annullierung: wie viele Tage vorher informiert.
    var noticeDays: Int?
    var cause: Cause
}

enum FlightRules {
    static let source = "src.eu261"

    /// Entfernungsstufe nach Art. 7 Abs. 1: 250 / 400 / 600 €.
    static func band(distanceKm: Double, bothInScope: Bool) -> Double {
        if distanceKm <= 1500 { return 250 }
        if bothInScope || distanceKm <= 3500 { return 400 }
        return 600
    }

    static func assess(_ f: FlightCase) -> Assessment {
        var reasons: [String] = []
        let applies = f.departsInScope || (f.arrivesInScope && f.carrierInScope)
        guard applies else {
            return Assessment(verdict: .unlikely, certainty: .high, low: 0, high: 0, sourceKey: source,
                              reasonKeys: ["why.flight.outOfScope"], distanceKm: f.distanceKm)
        }
        let full = band(distanceKm: f.distanceKm, bothInScope: f.departsInScope && f.arrivesInScope)

        var amount = full
        switch f.disruption {
        case .delay:
            guard f.arrivalDelayMinutes >= 180 else {
                return Assessment(verdict: .unlikely, certainty: .high, low: 0, high: 0, sourceKey: source,
                                  reasonKeys: ["why.flight.under3h"], distanceKm: f.distanceKm)
            }
            reasons.append("why.flight.over3h")
            // Langstrecke (600 €) mit 3–4 h: Kürzung um die Hälfte möglich (Art. 7 Abs. 2 c analog, EuGH Sturgeon Rn. 63).
            if full == 600 && f.arrivalDelayMinutes < 240 {
                amount = 300
                reasons.append("why.flight.longhaulHalf")
            }
        case .cancellation:
            if let d = f.noticeDays, d >= 14 {
                return Assessment(verdict: .unlikely, certainty: .high, low: 0, high: 0, sourceKey: source,
                                  reasonKeys: ["why.flight.notice14"], distanceKm: f.distanceKm)
            }
            reasons.append(f.noticeDays == nil ? "why.flight.cancelUnknownNotice" : "why.flight.cancelShortNotice")
        case .deniedBoarding:
            reasons.append("why.flight.denied")
        }
        reasons.append(full == 250 ? "why.flight.band250" : full == 400 ? "why.flight.band400" : "why.flight.band600")

        switch f.cause {
        case .airlineFault:
            reasons.append("why.cause.airline")
            let unsureNotice = f.disruption == .cancellation && f.noticeDays == nil
            return Assessment(verdict: .likely, certainty: unsureNotice ? .medium : .high, low: amount, high: amount,
                              sourceKey: source, reasonKeys: reasons, distanceKm: f.distanceKm)
        case .unknown:
            if f.disruption == .deniedBoarding {
                return Assessment(verdict: .likely, certainty: .high, low: amount, high: amount,
                                  sourceKey: source, reasonKeys: reasons, distanceKm: f.distanceKm)
            }
            reasons.append("why.cause.unknown")
            return Assessment(verdict: .likely, certainty: .medium, low: amount, high: amount,
                              sourceKey: source, reasonKeys: reasons, distanceKm: f.distanceKm)
        case .extraordinary:
            reasons.append("why.cause.extraordinary")
            return Assessment(verdict: .uncertain, certainty: .low, low: 0, high: amount,
                              sourceKey: source, reasonKeys: reasons, distanceKm: f.distanceKm)
        }
    }
}

// MARK: - Bahn (VO 2021/782) und Fernbus (VO 181/2011)

struct RailCase: Equatable {
    var ticketPrice: Double
    var arrivalDelayMinutes: Int
    /// Höhere Gewalt (Unwetter, Personen im Gleis): seit 7.6.2023 kein Anspruch (Art. 19 Abs. 10).
    var forceMajeure: Bool = false
}

enum RailRules {
    static let source = "src.rail2021"
    /// Unter 4 € darf das Unternehmen nicht zahlen (Art. 19 Abs. 8).
    static let minimumPayout = 4.0

    static func share(delayMinutes: Int) -> Double {
        if delayMinutes >= 120 { return 0.5 }
        if delayMinutes >= 60 { return 0.25 }
        return 0
    }

    static func assess(_ r: RailCase) -> Assessment {
        let s = share(delayMinutes: r.arrivalDelayMinutes)
        guard s > 0 else {
            return Assessment(verdict: .unlikely, certainty: .high, low: 0, high: 0, sourceKey: source,
                              reasonKeys: ["why.rail.under60"], distanceKm: nil)
        }
        let amount = roundCents(r.ticketPrice * s)
        var reasons = [s == 0.5 ? "why.rail.50" : "why.rail.25"]
        if amount < minimumPayout {
            reasons.append("why.rail.min4")
            return Assessment(verdict: .unlikely, certainty: .high, low: 0, high: 0, sourceKey: source,
                              reasonKeys: reasons, distanceKm: nil)
        }
        if r.forceMajeure {
            reasons.append("why.rail.forceMajeure")
            return Assessment(verdict: .uncertain, certainty: .low, low: 0, high: amount, sourceKey: source,
                              reasonKeys: reasons, distanceKm: nil)
        }
        return Assessment(verdict: .likely, certainty: .high, low: amount, high: amount, sourceKey: source,
                          reasonKeys: reasons, distanceKm: nil)
    }
}

struct BusCase: Equatable {
    var ticketPrice: Double
    /// Planmäßige Strecke in km (Anspruch nur ab 250 km).
    var distanceKm: Double
    /// Abfahrt verspätet in Minuten.
    var departureDelayMinutes: Int
    var cancelled: Bool
    /// Hat das Unternehmen Weiterfahrt/Umleitung oder Erstattung angeboten? Dann keine 50 % (Art. 19 Abs. 2).
    var choiceOffered: Bool
}

enum BusRules {
    static let source = "src.bus181"

    static func assess(_ b: BusCase) -> Assessment {
        guard b.distanceKm >= 250 else {
            return Assessment(verdict: .unlikely, certainty: .high, low: 0, high: 0, sourceKey: source,
                              reasonKeys: ["why.bus.under250"], distanceKm: b.distanceKm)
        }
        guard b.cancelled || b.departureDelayMinutes > 120 else {
            return Assessment(verdict: .unlikely, certainty: .high, low: 0, high: 0, sourceKey: source,
                              reasonKeys: ["why.bus.under120"], distanceKm: b.distanceKm)
        }
        guard !b.choiceOffered else {
            return Assessment(verdict: .unlikely, certainty: .medium, low: 0, high: 0, sourceKey: source,
                              reasonKeys: ["why.bus.choiceOffered"], distanceKm: b.distanceKm)
        }
        let amount = roundCents(b.ticketPrice * 0.5)
        return Assessment(verdict: .likely, certainty: .high, low: amount, high: amount, sourceKey: source,
                          reasonKeys: ["why.bus.50"], distanceKm: b.distanceKm)
    }
}

/// Kaufmännisch auf Cent runden (22,475 → 22,48).
func roundCents(_ v: Double) -> Double {
    (v * 100 + 1e-9).rounded(.toNearestOrAwayFromZero) / 100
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

    static func firstDeadline(sent: Date, calendar: Calendar = .current) -> Date {
        calendar.date(byAdding: .day, value: firstDays, to: calendar.startOfDay(for: sent)) ?? sent
    }

    static func secondDeadline(reminded: Date, calendar: Calendar = .current) -> Date {
        calendar.date(byAdding: .day, value: secondDays, to: calendar.startOfDay(for: reminded)) ?? reminded
    }

    /// Regelverjährung in Deutschland: 3 Jahre ab Ende des Jahres der Reise (§§ 195, 199 BGB).
    static func limitation(travel: Date, calendar: Calendar = .current) -> Date {
        let year = calendar.component(.year, from: travel)
        return calendar.date(from: DateComponents(year: year + 3, month: 12, day: 31)) ?? travel
    }

    /// Ganze Tage bis zur Frist (heute = 0, gestern abgelaufen = -1).
    static func daysLeft(until deadline: Date, now: Date = .now, calendar: Calendar = .current) -> Int {
        calendar.dateComponents([.day], from: calendar.startOfDay(for: now), to: calendar.startOfDay(for: deadline)).day ?? 0
    }
}

/// „Ohne Provision“-Zeile (SOLL.md V6): was ein Inkasso-Portal typischerweise einbehält (Annahme: 30 % inkl. MwSt.).
enum Commission {
    static let typicalShare = 0.30
    static func saved(on amount: Double) -> Double { roundCents(amount * typicalShare) }
}
