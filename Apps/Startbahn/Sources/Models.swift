import Foundation
import SwiftData

/// Stand eines Flugs (von der Flugdaten-Quelle oder vom Nutzer).
enum FlightStatus: String, Codable, CaseIterable, Sendable {
    case scheduled, boarding, departed, landed, delayed, cancelled, diverted

    var titleKey: String { "status." + rawValue }
    /// Kurzform für die Abflugtafel (2–4 Zeichen, nicht übersetzt wie auf echten Tafeln).
    var boardCode: String {
        switch self {
        case .scheduled: return "OK"
        case .boarding: return "GO"
        case .departed: return "AB"
        case .landed: return "AN"
        case .delayed: return "+"
        case .cancelled: return "X"
        case .diverted: return "UML"
        }
    }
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
    /// Tatsächliche Ankunft am Endziel (bei Annullierung: mit der Ersatzbeförderung).
    var actualArrival: Date?
    var claimedAt: Date?

    init(number: String, origin: String, destination: String, scheduledDeparture: Date, scheduledArrival: Date,
         source: FlightSource = .user) {
        self.number = FlightNumber.normalize(number).isEmpty ? number.uppercased() : FlightNumber.normalize(number)
        self.origin = origin.uppercased()
        self.destination = destination.uppercased()
        self.scheduledDeparture = scheduledDeparture
        self.scheduledArrival = scheduledArrival
        self.sourceRaw = source.rawValue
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

    var displayNumber: String { FlightNumber.display(number) }
    var airlineCode: String { String(number.prefix(2)) }
    var airline: Airline? { Airlines.find(airlineCode) }
    var originAirport: Airport? { Airports.find(origin) }
    var destinationAirport: Airport? { Airports.find(destination) }

    /// „Wien → Frankfurt“.
    var route: String { (originAirport?.city ?? origin) + " → " + (destinationAirport?.city ?? destination) }

    var departure: Date { estimatedDeparture ?? scheduledDeparture }
    var arrival: Date { actualArrival ?? estimatedArrival ?? scheduledArrival }

    /// Verspätung bei Ankunft in Minuten (positiv = später).
    var arrivalDelayMinutes: Int { Int(arrival.timeIntervalSince(scheduledArrival) / 60) }
    var departureDelayMinutes: Int { Int(departure.timeIntervalSince(scheduledDeparture) / 60) }

    var durationMinutes: Int { max(0, Int(scheduledArrival.timeIntervalSince(scheduledDeparture) / 60)) }
    var distanceKm: Double? { Airports.distanceKm(origin, destination) }

    /// Annulliert laut Nutzer („Was ist passiert?“) oder laut Stand. Überall diese eine Regel: Start, Erinnerungen, Rechte, Logbuch.
    var isCancelled: Bool { disruption == .cancellation || (disruption == .none && status == .cancelled) }

    func isUpcoming(now: Date = .now) -> Bool { arrival > now && !isCancelled }

    /// Zählt im Logbuch: gelandet, und bei einer Annullierung nur mit Ersatzflug.
    func isFlown(now: Date = .now) -> Bool { arrival <= now && (!isCancelled || rerouted == true) }

    /// Gehört in die Rechte-Liste: vorbei, annulliert, nicht mitgenommen oder verspätet. Nie Beispiele.
    func isRightsCase(now: Date = .now) -> Bool {
        !isSample && (!isUpcoming(now: now) || disruption != .none || arrivalDelayMinutes >= 15)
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
                           rerouteEarlierMinutes: rerouteEarlierMinutes, rerouted: rerouted, cause: cause, flightDate: scheduledDeparture, airlineInEU: airlineInEU)
    }

    var rights: Eu261.Result { Eu261.evaluate(rightsInput) }

    /// Verspätung für die Bahn mit der Drei-Stunden-Schwelle: nur mit bekannter Ankunft und nur, wo ab drei Stunden wirklich Geld zusteht.
    var delayOnRunway: Int? {
        let input = rightsInput
        guard [.none, .delay].contains(input.disruption), let late = input.arrivalDelayMinutes, Eu261.delayRule(input) == .counts else { return nil }
        return max(0, late)
    }

    /// Die Ankunft ist nur aus dem neuen Abflug geschätzt.
    var arrivalIsEstimate: Bool {
        actualArrival == nil && estimatedArrival != nil && source != .provider && [.none, .delay].contains(rightsInput.disruption)
    }

    /// Neuer Abflug vom Nutzer. Die erwartete Ankunft rückt um dieselbe Zeit mit; die geplanten Zeiten bleiben stehen,
    /// damit die Verspätung in Rechten, Erinnerungen und Start weiter zählt.
    func setNewDeparture(_ date: Date?) {
        estimatedDeparture = date
        estimatedArrival = date.map { scheduledArrival.addingTimeInterval($0.timeIntervalSince(scheduledDeparture)) }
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
