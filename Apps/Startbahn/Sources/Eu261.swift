import Foundation

/// Fluggastrechte-Prüfer nach EU-Verordnung 261/2004 (SOLL.md V1). Rechnet nur auf dem Gerät.
/// Ergebnis heißt immer „voraussichtlich“, keine Rechtsberatung.
///
/// Grundlagen (Stand 12/2026):
/// - Art. 3: gilt bei Abflug in der EU/EWR/Schweiz (jede Airline) oder bei Ankunft dort mit einer Airline aus der EU/EWR/Schweiz.
///   Es zählt die Airline, die den Flug durchführt (Art. 2 b, Art. 3 (1) b), nicht die auf dem Ticket. Die Flugnummer sagt das nicht,
///   darum fragt die App bei Abflug außerhalb und Ankunft in der EU immer; ohne Antwort weder Zusage noch Absage.
/// - Vorverlegung um mehr als eine Stunde zählt wie eine Annullierung (EuGH, 21.12.2021, C-146/20 u. a.). Dazu nennt die App nur diesen
///   Satz und keinen Betrag (Quelle und Grenzen in SOLL.md, Runde 8).
/// - Art. 7(1): 250 € bis 1.500 km; 400 € innerhalb der EU über 1.500 km und sonst 1.500–3.500 km; 600 € über 3.500 km.
/// - EuGH Sturgeon (C-402/07) und Nelson (C-581/10): Ankunft ≥ 3 h später zählt wie eine Annullierung.
/// - Art. 7(2): Kürzung um 50 %, wenn die Ersatzbeförderung höchstens 2 h / 3 h / 4 h später ankommt (je Entfernungsstufe);
///   bei Verspätung über 3.500 km entsprechend 50 % bei 3 bis unter 4 h (EuGH Sturgeon Rn. 63).
/// - Art. 5(1)(c): keine Entschädigung bei Annullierung, die ≥ 14 Tage vorher mitgeteilt wurde.
/// - Art. 5(1)(c)(ii)/(iii): auch keine bei 7 bis 13 Tagen Vorlauf, wenn der Ersatzflug höchstens 2 h früher abfliegt und weniger
///   als 4 h später ankommt; unter 7 Tagen bei höchstens 1 h früher und weniger als 2 h später.
/// - Ohne Angabe, wie lange vorher die Annullierung mitgeteilt wurde, fragt die App: Ab 14 Tagen stünde nichts zu.
/// - Ohne Angabe, ob es einen Ersatzflug gab, nennt die App bei Annullierung und Nichtbeförderung keinen Betrag, sondern fragt.
/// - Mehrere Flüge in einer Buchung sind ein Ganzes (`Trips`, `Claim`): EuGH C-537/17 für die Geltung, C-559/16 für die Entfernung. Hin- und
///   Rückflug bleiben zwei (EuGH C-173/07).
/// - Großbritannien hat seit dem Austritt eine eigene, fast gleiche Regelung (UK 261): dafür nur ein Hinweis, kein Betrag. Bei Ankunft dort aus
///   einem Drittland gilt sie, wenn eine britische oder EU-Airline flog. Die Flugnummer sagt das nicht, darum nennt der Hinweis die Bedingung.
/// - Art. 5(3): keine Entschädigung bei außergewöhnlichen Umständen (Unwetter, Fluglotsenstreik, Sicherheitsrisiko).
/// - Frist (Deutschland): 3 Jahre ab Ende des Jahres des Flugs (§§ 195, 199 BGB), gerechnet am Abflugort. Andere Länder: nicht belegt,
///   darum nur der Hinweis, dass die Frist dort auch deutlich kürzer sein kann.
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

    /// Wer den Flug durchgeführt hat, laut Nutzer.
    enum Carrier: String, CaseIterable, Codable, Sendable {
        /// Die Airline der Flugnummer selbst.
        case ticket
        /// Eine andere mit Sitz in der EU, Norwegen, Island oder der Schweiz.
        case otherEU
        /// Eine andere von außerhalb.
        case otherOutside
    }

    /// So viele Tage nennt das Schreiben an die Airline.
    static let replyDays = 14

    struct Input: Equatable, Sendable {
        var from: String
        var to: String
        var airlineCode: String
        var disruption: Disruption
        /// Wie viel später am Endziel angekommen (Minuten). Bei Annullierung: Ankunft mit der Ersatzbeförderung, falls bekannt.
        var arrivalDelayMinutes: Int?
        /// Wie viele Tage vor dem Abflug die Annullierung mitgeteilt wurde.
        var cancellationNoticeDays: Int?
        /// Wie viele Minuten der Ersatzflug früher abflog als geplant (0 = gleich oder später); `nil` = nicht bekannt.
        var rerouteEarlierMinutes: Int?
        /// Gab es bei einer Annullierung einen Ersatzflug? `nil` = nicht angegeben.
        var rerouted: Bool?
        var cause: Cause = .unknown
        var flightDate: Date
        /// Sitz der Airline in der EU/EWR/Schweiz, wie ihn der Nutzer angegeben hat; `nil` = nicht angegeben.
        var airlineInEU: Bool?
        /// `nil` = noch nicht beantwortet.
        var carrier: Carrier?
        /// Um so viele Minuten wurde der Abflug vorverlegt (0 = nicht).
        var departureEarlierMinutes = 0
    }

    enum Verdict: Equatable, Sendable {
        /// Voraussichtlich Anspruch in dieser Höhe (pro Person).
        case likely(amount: Int)
        /// Anspruch hängt am Grund (die Airline muss ihn nennen).
        case depends(amount: Int)
        /// Voraussichtlich kein Anspruch.
        case none
        /// Hängt daran, wer geflogen ist oder wo diese Airline sitzt: nachfragen statt „kein Anspruch“.
        case needsAirline
        /// Annullierung mit bald angekommenem Ersatzflug: hängt an dessen Abflug, also erst fragen.
        case needsReroute
        /// Annullierung, und niemand hat gesagt, wie lange vorher: Ab 14 Tagen stünde nichts zu.
        case needsNotice
        /// Etwas ging schief, und offen ist, ob mehrere Flüge eine Buchung waren (nur `Claim`).
        case needsBooking
        /// Etwas ging schief, und offen ist, ob man an einem Ort nur umstieg oder dort blieb (nur `Claim`).
        case needsStay
        /// Offen, ob der Nutzer in dem Flug überhaupt saß (nur `Claim`).
        case needsFlew
        /// Kein sicher abgedeckter Fall: „Hier kann ein Anspruch bestehen. Bitte prüfen lassen.“ Nie mit Betrag (nur `Claim`).
        case advise
        /// Eine Buchung mit einer Strecke, bei der nicht sicher ist, ob die Verordnung gilt (nur `Claim`).
        case unclear
        /// EU-Recht gilt nicht, aber die britische Regelung kann gelten.
        case ukRules
        /// Gelandet, aber niemand hat gesagt, wann: erst die Ankunft, dann ein Urteil.
        case needsArrival
        /// Um mehr als eine Stunde vorverlegt: zählt wie eine Annullierung. Ohne Betrag.
        case movedForward
        /// Nicht zu prüfen (Flughafen unbekannt).
        case unknown

        /// Steht ein Betrag (auch 0 €) fest? Bei offenen Fragen wird keiner gezeigt.
        var showsAmount: Bool {
            switch self {
            case .likely, .depends, .none: return true
            case .needsAirline, .needsReroute, .needsNotice, .needsBooking, .needsStay, .needsFlew, .advise, .unclear, .needsArrival, .movedForward, .ukRules, .unknown: return false
            }
        }

        /// Wartet auf eine Antwort des Nutzers.
        var isOpenQuestion: Bool { [.needsAirline, .needsReroute, .needsNotice, .needsBooking, .needsStay, .needsFlew].contains(self) }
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
            case .none, .unknown, .needsAirline, .needsReroute, .needsNotice, .needsBooking, .needsStay, .needsFlew, .advise, .unclear, .needsArrival, .movedForward, .ukRules: return 0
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

    /// Abflug außerhalb, Ankunft in der EU: Nur dann hängt die Verordnung an der Airline, die fliegt.
    static func asksCarrier(from: Airport?, to: Airport?) -> Bool {
        guard let from, let to else { return false }
        return !from.inEU261Area && to.inEU261Area
    }

    /// Gilt die Verordnung für diesen Flug? `nil` = noch offen, wer geflogen ist oder wo diese Airline sitzt. Die eine Stelle, an der das
    /// entschieden wird: Urteil, Satz, Bahn, Vorlesetext, Liste und Summe lesen nur sie.
    static func applies(from: Airport, to: Airport, airlineCode: String, airlineInEU: Bool? = nil, carrier: Carrier? = nil) -> Bool? {
        if from.inEU261Area { return true }
        guard to.inEU261Area else { return false }
        switch carrier {
        case nil: return nil
        case .otherEU?: return true
        case .otherOutside?: return false
        // Die Tabelle weiß es sicher; die Antwort des Nutzers zählt nur für unbekannte Kürzel.
        case .ticket?: return Airlines.find(airlineCode)?.euCarrier ?? airlineInEU
        }
    }

    /// Was drei Stunden Verspätung bei diesem Flug wert sind. Satz, Bahn und VoiceOver lesen nur diese eine Regel,
    /// damit nirgends Geld in Aussicht steht, wo es keines gibt.
    enum DelayRule: Equatable, Sendable {
        /// Die Verordnung gilt: Ab drei Stunden steht Geld zu.
        case counts
        /// Sie gilt, aber der Grund ist außergewöhnlich.
        case excused
        /// Sie gilt für diesen Flug nicht.
        case outside
        /// Flughafen, ausführende Airline oder ihr Sitz unbekannt.
        case unclear

        /// Der eine Satz unter „Voraussichtlich kein Anspruch“.
        var noteKey: String? {
            switch self {
            case .excused: return "rights.excused"
            case .outside: return "rights.outside"
            case .counts, .unclear: return nil
            }
        }
    }

    static func delayRule(_ input: Input) -> DelayRule {
        guard let a = Airports.find(input.from), let b = Airports.find(input.to) else { return .unclear }
        switch applies(from: a, to: b, airlineCode: input.airlineCode, airlineInEU: input.airlineInEU, carrier: input.carrier) {
        case nil: return .unclear
        case false?: return .outside
        case true?: return input.cause == .extraordinary ? .excused : .counts
        }
    }

    /// Was bei einem kommenden Flug voraussichtlich zusteht und ab welcher Verspätung in vollen Stunden. `nil`, wenn die Verordnung nicht
    /// gilt oder das noch an der Airline hängt. Über 3.500 km gibt es den vollen Betrag erst ab vier Stunden.
    static func promise(_ f: Flight) -> (hours: Int, amount: Int)? {
        for hours in [3, 4] {
            var input = f.rightsInput
            input.disruption = .delay
            input.cause = .airline
            input.arrivalDelayMinutes = hours * 60
            let r = evaluate(input)
            if r.amount > 0, !r.reduced { return (hours, r.amount) }
        }
        return nil
    }

    /// Verspätung für die Bahn mit der Drei-Stunden-Schwelle: nur mit bekannter Ankunft und nur, wo ab drei Stunden wirklich Geld zusteht.
    static func runwayDelay(_ input: Input, _ verdict: Verdict, _ rule: DelayRule) -> Int? {
        guard [.none, .delay].contains(input.disruption), let late = input.arrivalDelayMinutes, rule == .counts, verdict != .movedForward else { return nil }
        return max(0, late)
    }

    /// Dieselbe Bahn, solange nicht feststeht, ob die Verordnung gilt: Sie misst dann nur.
    static func measuredDelay(_ input: Input, _ verdict: Verdict, _ rule: DelayRule) -> Int? {
        if let late = runwayDelay(input, verdict, rule) { return late }
        guard [.none, .delay].contains(input.disruption), let late = input.arrivalDelayMinutes, input.departureEarlierMinutes <= 60, rule == .unclear,
              Airports.find(input.from) != nil, Airports.find(input.to) != nil else { return nil }
        return max(0, late)
    }

    // MARK: Ergebnisse ohne Rechnung

    /// Die Frist zählt am Abflugort: Silvester 23:30 in New York ist noch das alte Jahr.
    private static func localDeadline(_ input: Input, calendar: Calendar = .current) -> Date {
        var local = calendar
        if let zone = Airports.find(input.from)?.timeZone { local.timeZone = zone }
        return deadline(for: input.flightDate, calendar: local)
    }

    private static func plain(_ verdict: Verdict, _ input: Input) -> Result {
        Result(verdict: verdict, distanceKm: Airports.distanceKm(input.from, input.to), tier: 0, reduced: false, checks: [], deadline: localDeadline(input))
    }

    /// Nicht mitgeflogen: nichts zu prüfen.
    static func nothing(_ input: Input) -> Result { plain(.none, input) }

    /// Erst muss feststehen, ob man nur umstieg (`stay`) und ob es eine Buchung war.
    static func waiting(_ input: Input, stay: Bool) -> Result { plain(stay ? .needsStay : .needsBooking, input) }

    /// Kein sicher abgedeckter Fall.
    static func advise(_ input: Input) -> Result { plain(.advise, input) }

    /// Erst muss feststehen, ob man an Bord war.
    static func asksFlew(_ input: Input) -> Result { plain(.needsFlew, input) }

    /// Erst muss feststehen, ob es einen Ersatzflug gab.
    static func asksRerouted(_ input: Input) -> Result { plain(.needsReroute, input) }

    /// Ob die Verordnung gilt, ist nicht sicher: „unklar“ statt Betrag, wo es darauf ankäme; wo auch sonst nichts zustünde, bleibt es dabei.
    static func doubtful(_ input: Input) -> Result {
        if input.cause == .extraordinary, input.disruption != .deniedBoarding { return plain(.none, input) }
        switch input.disruption {
        case .none, .delay:
            guard let late = input.arrivalDelayMinutes else { return plain(.needsArrival, input) }
            return plain(late >= 180 ? .unclear : .none, input)
        case .cancellation: return plain((input.cancellationNoticeDays ?? 0) < 14 ? .unclear : .none, input)
        case .deniedBoarding: return plain(.unclear, input)
        }
    }

    /// Kann die britische Regelung gelten? Abflug dort (jede Airline), oder Ankunft dort von außerhalb der EU, egal unter welcher Nummer:
    /// Wer flog, weiß die App nicht, und auf solchen Strecken fliegt oft eine andere Airline als die auf dem Ticket.
    static func ukMayApply(from: Airport, to: Airport) -> Bool { from.country == "GB" || (to.country == "GB" && !from.inEU261Area) }

    /// Grenzen nach Art. 5(1)(c): Vorlauf unter 7 Tagen oder 7 bis 13 Tage.
    static func rerouteLimits(noticeDays: Int) -> (earlier: Int, late: Int) { noticeDays < 7 ? (60, 120) : (120, 240) }

    /// Muss nach dem Abflug des Ersatzflugs gefragt werden? Nur wenn er früh genug ankam, dass die Antwort entscheidet.
    static func asksForReroute(_ input: Input) -> Bool {
        guard input.disruption == .cancellation, input.rerouted != false, let late = input.arrivalDelayMinutes else { return false }
        let notice = input.cancellationNoticeDays ?? 0
        return notice < 14 && late < rerouteLimits(noticeDays: notice).late
    }

    /// Annullierung unter 14 Tagen vorher oder Nichtbeförderung, und niemand hat gesagt, ob es einen Ersatzflug gab und wann er ankam: erst
    /// fragen. Kam er bald an, darf die Airline in beiden Fällen halbieren (Art. 4 Abs. 3 mit Art. 7 Abs. 2).
    static func asksIfRerouted(_ input: Input) -> Bool {
        let counts = input.disruption == .cancellation && (input.cancellationNoticeDays ?? 0) < 14 || input.disruption == .deniedBoarding
        return counts && input.rerouted != false && input.arrivalDelayMinutes == nil
    }

    /// Frist zum Einfordern (Deutschland): 31.12. des dritten Jahres nach dem Flugjahr.
    static func deadline(for flightDate: Date, calendar: Calendar = .current) -> Date {
        let year = calendar.component(.year, from: flightDate)
        return calendar.date(from: DateComponents(year: year + 3, month: 12, day: 31, hour: 23, minute: 59)) ?? flightDate
    }

    static func evaluate(_ input: Input, calendar: Calendar = .current) -> Result {
        let deadline = localDeadline(input, calendar: calendar)
        guard let a = Airports.find(input.from), let b = Airports.find(input.to) else {
            return Result(verdict: .unknown, distanceKm: nil, tier: 0, reduced: false,
                          checks: [Check(key: "rights.check.airport", value: "?", passed: nil)], deadline: deadline)
        }
        let d = Airports.distanceKm(a, b)
        let intraEU = a.inEU261Area && b.inEU261Area
        let full = tier(distanceKm: d, intraEU: intraEU)
        var checks: [Check] = []

        let applies = Self.applies(from: a, to: b, airlineCode: input.airlineCode, airlineInEU: input.airlineInEU, carrier: input.carrier)
        checks.append(Check(key: a.inEU261Area ? "rights.check.departEU" : "rights.check.arriveEU",
                            value: applies.map { $0 ? "✓" : "✗" } ?? "?", passed: applies))
        // Gilt die Verordnung nicht, ist die Entfernung bedeutungslos.
        if applies != false { checks.append(Check(key: "rights.check.distance", value: "\(Int(d.rounded()))", passed: nil)) }
        func done(_ v: Verdict, reduced: Bool = false) -> Result {
            // Ohne Anspruch steht der Grund dafür oben.
            let ordered = v == .none ? checks.filter { $0.passed == false } + checks.filter { $0.passed != false } : checks
            return Result(verdict: v, distanceKm: d, tier: full, reduced: reduced, checks: ordered, deadline: deadline)
        }
        /// Pünktlich oder verspätet lässt sich ohne Ankunft nicht sagen.
        let noArrival = [.none, .delay].contains(input.disruption) && input.arrivalDelayMinutes == nil && input.cause != .extraordinary
        guard let applies else {
            // Nur nachfragen, wenn die Antwort etwas ändert.
            var asEU = input
            asEU.carrier = .otherEU
            let r = evaluate(asEU, calendar: calendar)
            if r.verdict == .needsArrival { return done(.needsArrival) }
            return done(r.amount > 0 || [.needsReroute, .needsNotice, .movedForward].contains(r.verdict) ? .needsAirline : .none)
        }
        guard applies else {
            // Nur bei einer Störung, die auch zählen würde: Großbritannien rechnet mit denselben Schwellen.
            guard ukMayApply(from: a, to: b) else { return done(.none) }
            if noArrival { return done(.needsArrival) }
            let schwer: Bool
            switch input.disruption {
            case .none: schwer = false
            case .delay: schwer = (input.arrivalDelayMinutes ?? 0) >= 180
            case .cancellation: schwer = (input.cancellationNoticeDays ?? 0) < 14
            case .deniedBoarding: schwer = true
            }
            return done(schwer ? .ukRules : .none)
        }

        // Über eine Stunde vorverlegt zählt wie eine Annullierung. Wie viel dann zusteht, sagt die App nicht: Die Kürzungen für Ersatzflüge
        // passen darauf nicht. Drei Stunden zu spät am Ziel, „kein Ersatzflug“ und 14 Tage Vorlauf rechnen weiter wie immer.
        if input.departureEarlierMinutes > 60, input.cause != .extraordinary {
            let early: Bool
            switch input.disruption {
            case .none, .delay: early = (input.arrivalDelayMinutes ?? 0) < 180
            case .cancellation: early = input.rerouted == true && (input.cancellationNoticeDays ?? 0) < 14
            case .deniedBoarding: early = false
            }
            if early {
                checks.append(Check(key: "rights.check.early", value: Self.hm(input.departureEarlierMinutes), passed: true))
                return done(.movedForward)
            }
        }

        var reduced = false
        switch input.disruption {
        case .none, .delay:
            guard let late = input.arrivalDelayMinutes else { return done(noArrival ? .needsArrival : .none) }
            let ok = late >= 180
            checks.append(Check(key: "rights.check.delay", value: Self.hm(late), passed: ok))
            guard ok else { return done(.none) }
            // Über 3.500 km (außerhalb der EU): 3 bis unter 4 h nur die Hälfte.
            if full == 600, late < 240 { reduced = true }
        case .cancellation:
            // Bei außergewöhnlichen Umständen gibt es so oder so nichts, dann muss auch niemand antworten.
            guard let notice = input.cancellationNoticeDays else { return done(input.cause == .extraordinary ? .none : .needsNotice) }
            let ok = notice < 14
            checks.append(Check(key: "rights.check.notice", value: "\(notice)", passed: ok))
            guard ok else { return done(.none) }
            if asksIfRerouted(input), input.cause != .extraordinary {
                checks.append(Check(key: "rights.check.rerouted", value: "?", passed: nil))
                return done(.needsReroute)
            }
            if asksForReroute(input) {
                let grenze = rerouteLimits(noticeDays: notice).earlier
                guard let frueher = input.rerouteEarlierMinutes else {
                    checks.append(Check(key: "rights.check.rerouteDeparture", value: "?", passed: nil))
                    return done(.needsReroute)
                }
                checks.append(Check(key: "rights.check.rerouteDeparture", value: Self.hm(frueher), passed: frueher > grenze))
                if frueher <= grenze { return done(.none) }
            }
            // „Kein Ersatzflug“ gilt auch dann, wenn noch eine alte Ankunftszeit dasteht.
            if input.rerouted != false, let late = input.arrivalDelayMinutes, late <= reductionLimitMinutes(distanceKm: d, intraEU: intraEU) {
                reduced = true
                checks.append(Check(key: "rights.check.reroute", value: Self.hm(late), passed: nil))
            }
        case .deniedBoarding:
            checks.append(Check(key: "rights.check.denied", value: "✓", passed: true))
            if asksIfRerouted(input) {
                checks.append(Check(key: "rights.check.rerouted", value: "?", passed: nil))
                return done(.needsReroute)
            }
            if input.rerouted != false, let late = input.arrivalDelayMinutes, late <= reductionLimitMinutes(distanceKm: d, intraEU: intraEU) {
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

    /// „45 min“, „1 h“, „3 h 41 min“: ohne führende Null und ohne „0 min“, Zahl und Einheit bleiben zusammen.
    static func hm(_ minutes: Int) -> String {
        let m = max(0, minutes), hours = "\(m / 60)\u{00A0}h", rest = "\(m % 60)\u{00A0}min"
        return m < 60 ? rest : m % 60 == 0 ? hours : hours + " " + rest
    }
}
