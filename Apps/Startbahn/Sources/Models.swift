import Foundation
import SwiftData

/// Stand eines Flugs (von der Flugdaten-Quelle oder vom Nutzer).
enum FlightStatus: String, Codable, CaseIterable, Sendable {
    case scheduled, boarding, departed, landed, delayed, cancelled, diverted
}

/// Woher die Zeiten stammen (SOLL.md Freigabetest: nie wie echt aussehen lassen, was ein Beispiel ist).
enum FlightSource: String, Codable, Sendable {
    case sample, user, provider
}

/// Ein gespeicherter Flug. Liegt nur auf diesem iPhone (SwiftData).
@Model
final class Flight {
    var uuid: UUID = UUID()
    /// Normalisiert, z. B. „LH400“.
    var number: String = ""
    var origin: String = ""
    var destination: String = ""
    var scheduledDeparture: Date = Date()
    var scheduledArrival: Date = Date()
    var estimatedDeparture: Date?
    var estimatedArrival: Date?
    var statusRaw: String = FlightStatus.scheduled.rawValue
    var terminal: String = ""
    var gate: String = ""
    var arrivalTerminal: String = ""
    var baggageBelt: String = ""
    var seat: String = ""
    var aircraft: String = ""
    var registration: String = ""
    /// Zubringer: „LH 107 aus München“ (Freitext von der Quelle).
    var inboundNumber: String = ""
    var inboundOrigin: String = ""
    var inboundLanded: Bool = false
    var bookingCode: String = ""
    var notes: String = ""
    var sourceRaw: String = FlightSource.sample.rawValue
    var updatedAt: Date = Date()
    var createdAt: Date = Date()
    // Rechte-Prüfer (vom Nutzer, falls die Quelle es nicht weiß)
    var disruptionRaw: String = Eu261.Disruption.none.rawValue
    var causeRaw: String = Eu261.Cause.unknown.rawValue
    var cancellationNoticeDays: Int?
    /// Um wie viele Minuten der Ersatzflug früher abflog (nur bei Annullierung, vom Nutzer).
    var rerouteEarlierMinutes: Int?
    /// Gab es bei einer Annullierung einen Ersatzflug? `nil` = noch nicht beantwortet.
    var rerouted: Bool?
    // Reisetag, beides freiwillig vom Nutzer: Marken auf der Startbahn.
    var leaveAt: Date?
    var boardingAt: Date?
    /// Sitz der Airline in der EU laut Nutzer (nur nötig, wenn die App das Kürzel nicht kennt).
    var airlineInEU: Bool?
    /// Wer den Flug durchgeführt hat (`Eu261.Carrier`), laut Nutzer. `nil` = nicht beantwortet, auch bei allen Flügen aus älteren Fassungen.
    var carrierRaw: String?
    /// Tatsächliche Ankunft am Endziel (bei Annullierung: mit der Ersatzbeförderung).
    var actualArrival: Date?
    var claimedAt: Date?
    /// Letzter Tag, bis zu dem das Schreiben um Antwort bittet. Nur gesetzt, wenn das Schreiben kopiert und danach als gefordert markiert
    /// wurde. `nil` bei allen Flügen aus älteren Fassungen: Dann steht kein Datum da.
    var replyBy: Date?
    /// Gehört dieser Flug zur selben Buchung wie der davor? Laut Nutzer, `nil` = nicht beantwortet (auch bei allen älteren Flügen).
    var bookedTogether: Bool?
    /// Lag vor diesem Flug ein Aufenthalt? `true` = dort geblieben, `false` = nur umgestiegen, laut Nutzer. `nil` = nicht beantwortet (auch bei allen
    /// älteren Flügen).
    var stayed: Bool?
    /// Anschluss verpasst: Mit diesem Flug ging es stattdessen weiter. Der verpasste bleibt unter „Rechte“, weil seine geplante Ankunft zählt.
    var replacedBy: UUID?
    /// Wer `replacedBy` gesetzt hat (`Link`). `nil`: der Nutzer selbst, auch bei allen älteren Flügen.
    var linkRaw: String?
    /// „Sind Sie mit diesem Flug geflogen?“ `nil` = nicht gefragt oder nicht beantwortet (auch bei allen älteren Flügen).
    var flew: Bool?
    /// Gefordert nur für diesen Flug, nicht für eine ganze Reise. `nil` bei allen Vermerken aus älteren Fassungen.
    var claimedAlone: Bool?

    init(number: String, origin: String, destination: String, scheduledDeparture: Date, scheduledArrival: Date,
         source: FlightSource = .user) {
        self.number = FlightNumber.normalize(number).isEmpty ? number.uppercased() : FlightNumber.normalize(number)
        self.origin = origin.uppercased()
        self.destination = destination.uppercased()
        self.scheduledDeparture = scheduledDeparture
        self.scheduledArrival = scheduledArrival
        self.sourceRaw = source.rawValue
    }

    /// Als gefordert markieren. Ein Antwortdatum gibt es nur, wenn die App weiß, dass das Schreiben mit den 14 Tagen kopiert wurde.
    func markClaimed(letterCopied: Bool, now: Date = .now, calendar: Calendar = .current) {
        claimedAt = now
        replyBy = letterCopied ? calendar.date(byAdding: .day, value: Eu261.replyDays, to: calendar.startOfDay(for: now)) : nil
    }

    func unmarkClaimed() {
        claimedAt = nil
        replyBy = nil
        claimedAlone = nil
    }

    var status: FlightStatus {
        get { FlightStatus(rawValue: statusRaw) ?? .scheduled }
        set { statusRaw = newValue.rawValue }
    }

    var source: FlightSource { FlightSource(rawValue: sourceRaw) ?? .user }
    var isSample: Bool { source == .sample }

    var disruption: Eu261.Disruption {
        get { Eu261.Disruption(rawValue: disruptionRaw) ?? .none }
        set { disruptionRaw = newValue.rawValue }
    }

    var cause: Eu261.Cause {
        get { Eu261.Cause(rawValue: causeRaw) ?? .unknown }
        set { causeRaw = newValue.rawValue }
    }

    var carrier: Eu261.Carrier? {
        get { carrierRaw.flatMap(Eu261.Carrier.init(rawValue:)) }
        set { carrierRaw = newValue?.rawValue }
    }

    /// Abflug außerhalb, Ankunft in der EU: Es zählt, wer fliegt.
    var asksCarrier: Bool { Eu261.asksCarrier(from: originAirport, to: destinationAirport) }

    var displayNumber: String { FlightNumber.display(number) }
    var airlineCode: String { String(number.prefix(2)) }
    var airline: Airline? { Airlines.find(airlineCode) }
    var originAirport: Airport? { Airports.find(origin) }
    var destinationAirport: Airport? { Airports.find(destination) }

    /// „Wien → Frankfurt“.
    var route: String { (originAirport?.city ?? origin) + " → " + (destinationAirport?.city ?? destination) }

    /// Dieselbe Strecke kurz, wo der Flughafen schon feststeht: „New York → Frankfurt“.
    var townRoute: String { (originAirport?.town ?? origin) + " → " + (destinationAirport?.town ?? destination) }

    var departure: Date { estimatedDeparture ?? scheduledDeparture }
    var arrival: Date { actualArrival ?? estimatedArrival ?? scheduledArrival }

    /// Verspätung bei Ankunft in Minuten (positiv = später).
    var arrivalDelayMinutes: Int { Int(arrival.timeIntervalSince(scheduledArrival) / 60) }
    var departureDelayMinutes: Int { Int(departure.timeIntervalSince(scheduledDeparture) / 60) }

    /// Um so viele Minuten ist der Abflug vorverlegt, sonst 0.
    var departureEarlierMinutes: Int { max(0, -departureDelayMinutes) }

    var durationMinutes: Int { max(0, Int(scheduledArrival.timeIntervalSince(scheduledDeparture) / 60)) }
    var distanceKm: Double? { Airports.distanceKm(origin, destination) }

    /// Annulliert laut Nutzer („Was ist passiert?“) oder laut Stand. Nur für das Wort und für das, was allein bei einer Annullierung gilt (Vorlauf,
    /// früherer Ersatz, gesperrte Bahn). Ob man selbst fliegt, sagt `isGrounded`.
    var isCancelled: Bool { disruption == .cancellation || (disruption == .none && status == .cancelled) }

    /// Der Flug ging ohne den Nutzer: annulliert oder nicht mitgenommen. Er behält seinen Platz in der Reise, und was für ihn einsprang, gehört
    /// zu ihm. Diese eine Regel gilt für Start, Gratis-Plätze, Umstieg, Erinnerungen, Rechte und Logbuch.
    var isGrounded: Bool { isCancelled || disruption == .deniedBoarding }

    /// Woher die Verknüpfung mit dem neuen Flug kommt: `app` löst sich, wenn der Umstieg nach einer Berichtigung wieder passt, `answer` mit der
    /// Antwort, die sie gesetzt hat.
    enum Link: String { case app, answer }

    var link: Link? {
        get { linkRaw.flatMap(Link.init(rawValue:)) }
        set { linkRaw = newValue?.rawValue }
    }

    /// Man saß nicht darin: Ein anderer Flug ist an seiner Stelle eingetragen, oder der Nutzer sagt es. Nicht mehr auf dem Start, nicht im
    /// Logbuch, keine Erinnerung.
    var isMissed: Bool { replacedBy != nil || flew == false }

    func isUpcoming(now: Date = .now) -> Bool { arrival > now && !isGrounded && !isMissed }

    /// Zählt im Logbuch: gelandet, annulliert oder nicht mitgenommen nur mit Ersatzflug. Was andere Flüge daran ändern, weiß `Plan.flown`.
    func isFlown(now: Date = .now) -> Bool { arrival <= now && !isMissed && (!isGrounded || rerouted == true) }

    /// Gehört in die Rechte-Liste: vorbei, annulliert, nicht mitgenommen oder verspätet. Nie Beispiele.
    func isRightsCase(now: Date = .now) -> Bool {
        !isSample && (!isUpcoming(now: now) || disruption != .none || arrivalDelayMinutes >= 15 || departureEarlierMinutes > 60)
    }

    /// Eingabe für den Rechte-Prüfer; die Störung wird aus Stand und Zeiten abgeleitet, wenn der Nutzer nichts gewählt hat.
    var rightsInput: Eu261.Input {
        var d = disruption
        if d == .none {
            if status == .cancelled { d = .cancellation } else if arrivalDelayMinutes >= 15 { d = .delay }
        }
        // Ohne eingetragene Ankunft und ohne neuen Abflug weiß niemand, wie spät es wurde.
        let known = actualArrival != nil || (estimatedArrival != nil && [.none, .delay].contains(d))
        let late: Int? = known ? arrivalDelayMinutes : nil
        return Eu261.Input(from: origin, to: destination, airlineCode: airlineCode, disruption: d,
                           arrivalDelayMinutes: late, cancellationNoticeDays: cancellationNoticeDays,
                           rerouteEarlierMinutes: rerouteEarlierMinutes, rerouted: rerouted, cause: cause, flightDate: scheduledDeparture, airlineInEU: airlineInEU,
                           carrier: carrier, departureEarlierMinutes: departureEarlierMinutes)
    }

    /// Für sich allein gerechnet. Im verpassten Flug saß man nicht, darum gibt es für ihn allein nichts zu prüfen.
    var rights: Eu261.Result { isMissed ? Eu261.nothing(rightsInput) : Eu261.evaluate(rightsInput) }

    /// Verspätung für die Bahn mit der Drei-Stunden-Schwelle: nur mit bekannter Ankunft und nur, wo ab drei Stunden wirklich Geld zusteht.
    var delayOnRunway: Int? {
        let input = rightsInput
        return isMissed ? nil : Eu261.runwayDelay(input, rights.verdict, Eu261.delayRule(input))
    }

    /// Dieselbe Bahn, solange noch offen ist, wer flog: Sie misst dann nur die Verspätung und verspricht kein Geld.
    var delayMeasured: Int? {
        let input = rightsInput
        return isMissed ? nil : Eu261.measuredDelay(input, rights.verdict, Eu261.delayRule(input))
    }

    /// Die Ankunft ist nur aus dem neuen Abflug geschätzt.
    var arrivalIsEstimate: Bool {
        actualArrival == nil && estimatedArrival != nil && source != .provider && [.none, .delay].contains(rightsInput.disruption)
    }

    /// Es fehlt die echte Ankunft: Niemand hat sie genannt, oder sie ist nur geschätzt und entscheidet über Geld.
    /// Solange steht in der Liste weder „kein Anspruch“ noch zählt der Fall zur Summe.
    var awaitsArrival: Bool {
        if isMissed { return false }
        if rights.verdict == .needsArrival { return true }
        // Über eine Stunde früher geht es um die Vorverlegung, nicht um die Ankunft.
        let early = departureEarlierMinutes > 60 && arrivalDelayMinutes < 180
        return arrivalIsEstimate && !early && ([.counts, .unclear].contains(Eu261.delayRule(rightsInput)) || ukMayApply)
    }

    /// EU-Recht gilt nicht, die britische Regelung vielleicht.
    var ukMayApply: Bool {
        guard let a = originAirport, let b = destinationAirport, Eu261.delayRule(rightsInput) == .outside else { return false }
        return Eu261.ukMayApply(from: a, to: b)
    }

    /// Die Strecke geht über die Datumsgrenze (mehr als 180 Längengrade auseinander).
    var crossesDateLine: Bool {
        guard let a = originAirport, let b = destinationAirport else { return false }
        return abs(a.lon - b.lon) > 180
    }

    /// Die Ankunft braucht ihren Tag: ein anderer als der des Abflugs, oder die Uhr am Ziel steht früher als beim Abflug.
    var arrivalNeedsDay: Bool {
        let a = originAirport?.timeZone, b = destinationAirport?.timeZone
        let style = Date.FormatStyle.dateTime.year().month().day()
        return departure.day(style, in: a) != arrival.day(style, in: b) || arrival.clock(in: b) < departure.clock(in: a)
    }

    /// Stand, von dem aus ein neuer Abflug Losfahren und Boarding mitnimmt.
    struct DayBase: Equatable {
        let departure: Date
        let leaveAt: Date?
        let boardingAt: Date?
        /// Was schon vorbei ist, bleibt stehen: Wer unterwegs ist, fährt nicht noch einmal los.
        let movesLeave: Bool
        let movesBoarding: Bool
    }

    func dayBase(now: Date = .distantPast) -> DayBase {
        DayBase(departure: departure, leaveAt: leaveAt, boardingAt: boardingAt,
                movesLeave: leaveAt.map { $0 > now } ?? false, movesBoarding: boardingAt.map { $0 > now } ?? false)
    }

    /// Neuer Abflug vom Nutzer. Die erwartete Ankunft, Losfahren und Boarding rücken um dieselbe Zeit mit; die geplanten Zeiten bleiben
    /// stehen, damit die Verspätung in Rechten, Erinnerungen und Start weiter zählt. `base`: Stand beim Öffnen des Blatts, damit das
    /// Drehen am Rad nichts aufaddiert.
    func setNewDeparture(_ date: Date?, from base: DayBase? = nil) {
        let base = base ?? dayBase()
        estimatedDeparture = date
        estimatedArrival = date.map { scheduledArrival.addingTimeInterval($0.timeIntervalSince(scheduledDeparture)) }
        let shift = departure.timeIntervalSince(base.departure)
        if base.movesLeave { leaveAt = base.leaveAt?.addingTimeInterval(shift) }
        if base.movesBoarding { boardingAt = base.boardingAt?.addingTimeInterval(shift) }
    }

    /// Früher kann niemand angekommen sein. Nach einer Annullierung darf der Ersatzflug vor dem geplanten Abflug gelandet sein; wer nicht
    /// mitgenommen wurde, stand beim Abflug noch da.
    var earliestArrival: Date { isCancelled ? scheduledDeparture.addingTimeInterval(-86_400) : departure }

    /// Tatsächliche Ankunft vom Nutzer. Eine vor dem Abflug wird nicht angenommen; `earliest` kennt auch die Flüge davor (`Plan.earliestArrival`).
    func setArrival(_ date: Date?, earliest: Date? = nil) {
        guard let date, date > earliest ?? earliestArrival else {
            actualArrival = nil
            return
        }
        actualArrival = date
        // Eine Ankunft bei einem Flug, in dem man nicht saß, kann nur die mit dem Ersatzflug sein.
        if [.cancellation, .deniedBoarding].contains(disruption), rerouted == nil { rerouted = true }
        if disruption == .none, arrivalDelayMinutes >= 15 { disruption = .delay }
    }
}

extension Date {
    /// Uhrzeit in der Zeitzone des Flughafens, z. B. „06:50“.
    func clock(in tz: TimeZone?) -> String {
        var cal = Calendar(identifier: .gregorian)
        cal.timeZone = tz ?? .current
        let c = cal.dateComponents([.hour, .minute], from: self)
        return String(format: "%02d:%02d", c.hour ?? 0, c.minute ?? 0)
    }
}
