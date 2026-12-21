import Foundation

/// Fluggastrechte-Prüfer nach EU-Verordnung 261/2004 (SOLL.md V1). Rechnet nur auf dem Gerät.
/// Ergebnis heißt immer „voraussichtlich“, keine Rechtsberatung.
///
/// Grundlagen (Stand 12/2026):
/// - Art. 3: gilt bei Abflug in der EU/EWR/Schweiz (jede Airline) oder bei Ankunft dort mit einer Airline aus der EU/EWR/Schweiz.
/// - Art. 7(1): 250 € bis 1.500 km; 400 € innerhalb der EU über 1.500 km und sonst 1.500–3.500 km; 600 € über 3.500 km.
/// - EuGH Sturgeon (C-402/07) und Nelson (C-581/10): Ankunft ≥ 3 h später zählt wie eine Annullierung.
/// - Art. 7(2): Kürzung um 50 %, wenn die Ersatzbeförderung höchstens 2 h / 3 h / 4 h später ankommt (je Entfernungsstufe);
///   bei Verspätung über 3.500 km entsprechend 50 % bei 3 bis unter 4 h (EuGH Sturgeon Rn. 63).
/// - Art. 5(1)(c): keine Entschädigung bei Annullierung, die ≥ 14 Tage vorher mitgeteilt wurde.
/// - Art. 5(3): keine Entschädigung bei außergewöhnlichen Umständen (Unwetter, Fluglotsenstreik, Sicherheitsrisiko).
/// - Frist (Deutschland): 3 Jahre ab Ende des Jahres des Flugs (§§ 195, 199 BGB).
enum Eu261 {
    enum Disruption: String, CaseIterable, Codable, Sendable {
        case none, delay, cancellation, deniedBoarding
        var titleKey: String { "disruption." + rawValue }
    }

    enum Cause: String, CaseIterable, Codable, Sendable {
        /// Unbekannt: das Schreiben fragt den Grund ab.
        case unknown
        /// Technik, Personal, Planung, Streik eigener Leute: zählt nicht als außergewöhnlich (EuGH C-195/20, C-28/20).
        case airline
        /// Unwetter, Fluglotsenstreik, Sicherheit, Vogelschlag: meist kein Anspruch.
        case extraordinary
        var titleKey: String { "cause." + rawValue }
    }

    struct Input: Equatable, Sendable {
        var from: String
        var to: String
        var airlineCode: String
        var disruption: Disruption
        /// Wie viel später am Endziel angekommen (Minuten). Bei Annullierung: Ankunft mit der Ersatzbeförderung, falls bekannt.
        var arrivalDelayMinutes: Int?
        /// Wie viele Tage vor dem Abflug die Annullierung mitgeteilt wurde.
        var cancellationNoticeDays: Int?
        var cause: Cause = .unknown
        var flightDate: Date
        /// Sitz der Airline in der EU/EWR/Schweiz, wie ihn der Nutzer angegeben hat; `nil` = nicht angegeben.
        var airlineInEU: Bool?
    }

    enum Verdict: Equatable, Sendable {
        /// Voraussichtlich Anspruch in dieser Höhe (pro Person).
        case likely(amount: Int)
        /// Anspruch hängt am Grund (die Airline muss ihn nennen).
        case depends(amount: Int)
        /// Voraussichtlich kein Anspruch.
        case none
        /// Hängt am Sitz der Airline, und den kennt die App nicht: nachfragen statt „kein Anspruch“.
        case needsAirline
        /// Nicht zu prüfen (Flughafen unbekannt).
        case unknown
    }

    /// Ein Prüfpunkt mit Text-Schlüssel und Ergebnis (für „Warum“).
    struct Check: Equatable, Sendable {
        let key: String
        let value: String
        let passed: Bool?
    }

    struct Result: Equatable, Sendable {
        let verdict: Verdict
        let distanceKm: Double?
        /// Volle Stufe vor einer Kürzung.
        let tier: Int
        let reduced: Bool
        let checks: [Check]
        let deadline: Date

        var amount: Int {
            switch verdict {
            case .likely(let a), .depends(let a): return a
            case .none, .unknown, .needsAirline: return 0
            }
        }
    }

    /// Volle Stufe nach Art. 7(1).
    static func tier(distanceKm d: Double, intraEU: Bool) -> Int {
        if d <= 1500 { return 250 }
        if intraEU || d <= 3500 { return 400 }
        return 600
    }

    /// Grenze für die 50-%-Kürzung in Minuten (Art. 7(2)).
    static func reductionLimitMinutes(distanceKm d: Double, intraEU: Bool) -> Int {
        if d <= 1500 { return 120 }
        if intraEU || d <= 3500 { return 180 }
        return 240
    }

    /// Gilt die Verordnung für diesen Flug? `nil` = hängt am unbekannten Sitz der Airline.
    static func applies(from: Airport, to: Airport, airlineCode: String, airlineInEU: Bool? = nil) -> Bool? {
        if from.inEU261Area { return true }
        guard to.inEU261Area else { return false }
        return airlineInEU ?? Airlines.find(airlineCode)?.euCarrier
    }

    /// Frist zum Einfordern (Deutschland): 31.12. des dritten Jahres nach dem Flugjahr.
    static func deadline(for flightDate: Date, calendar: Calendar = .current) -> Date {
        let year = calendar.component(.year, from: flightDate)
        return calendar.date(from: DateComponents(year: year + 3, month: 12, day: 31, hour: 23, minute: 59)) ?? flightDate
    }

    static func evaluate(_ input: Input, calendar: Calendar = .current) -> Result {
        let deadline = Self.deadline(for: input.flightDate, calendar: calendar)
        guard let a = Airports.find(input.from), let b = Airports.find(input.to) else {
            return Result(verdict: .unknown, distanceKm: nil, tier: 0, reduced: false,
                          checks: [Check(key: "rights.check.airport", value: "?", passed: nil)], deadline: deadline)
        }
        let d = Airports.distanceKm(a, b)
        let intraEU = a.inEU261Area && b.inEU261Area
        let full = tier(distanceKm: d, intraEU: intraEU)
        var checks: [Check] = []

        let applies = Self.applies(from: a, to: b, airlineCode: input.airlineCode, airlineInEU: input.airlineInEU)
        checks.append(Check(key: a.inEU261Area ? "rights.check.departEU" : "rights.check.arriveEU",
                            value: applies.map { $0 ? "✓" : "✗" } ?? "?", passed: applies))
        checks.append(Check(key: "rights.check.distance", value: "\(Int(d.rounded()))", passed: nil))
        func done(_ v: Verdict, reduced: Bool = false) -> Result {
            Result(verdict: v, distanceKm: d, tier: full, reduced: reduced, checks: checks, deadline: deadline)
        }
        guard let applies else {
            // Nur nachfragen, wenn die Antwort etwas ändert.
            var asEU = input
            asEU.airlineInEU = true
            return done(evaluate(asEU, calendar: calendar).amount > 0 ? .needsAirline : .none)
        }
        guard applies else { return done(.none) }

        var reduced = false
        switch input.disruption {
        case .none:
            return done(.none)
        case .delay:
            let late = input.arrivalDelayMinutes ?? 0
            let ok = late >= 180
            checks.append(Check(key: "rights.check.delay", value: Self.hm(late), passed: ok))
            guard ok else { return done(.none) }
            // Über 3.500 km (außerhalb der EU): 3 bis unter 4 h nur die Hälfte.
            if full == 600, late < 240 { reduced = true }
        case .cancellation:
            let notice = input.cancellationNoticeDays ?? 0
            let ok = notice < 14
            checks.append(Check(key: "rights.check.notice", value: "\(notice)", passed: ok))
            guard ok else { return done(.none) }
            if let late = input.arrivalDelayMinutes, late <= reductionLimitMinutes(distanceKm: d, intraEU: intraEU) {
                reduced = true
                checks.append(Check(key: "rights.check.reroute", value: Self.hm(late), passed: nil))
            }
        case .deniedBoarding:
            checks.append(Check(key: "rights.check.denied", value: "✓", passed: true))
            if let late = input.arrivalDelayMinutes, late <= reductionLimitMinutes(distanceKm: d, intraEU: intraEU) {
                reduced = true
                checks.append(Check(key: "rights.check.reroute", value: Self.hm(late), passed: nil))
            }
        }

        let amount = reduced ? full / 2 : full
        // Bei Nichtbeförderung zählt der Grund nicht (Art. 4); sonst entscheidet er.
        if input.disruption == .deniedBoarding { return done(.likely(amount: amount), reduced: reduced) }
        switch input.cause {
        case .airline:
            checks.append(Check(key: "rights.check.cause", value: "✓", passed: true))
            return done(.likely(amount: amount), reduced: reduced)
        case .unknown:
            checks.append(Check(key: "rights.check.cause", value: "?", passed: nil))
            return done(.depends(amount: amount), reduced: reduced)
        case .extraordinary:
            checks.append(Check(key: "rights.check.cause", value: "✗", passed: false))
            return done(.none, reduced: reduced)
        }
    }

    /// „3 h 41 min“.
    static func hm(_ minutes: Int) -> String {
        let m = max(0, minutes)
        return m >= 60 ? "\(m / 60) h \(String(format: "%02d", m % 60)) min" : "\(m) min"
    }
}
