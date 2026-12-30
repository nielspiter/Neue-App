import SwiftUI
import SwiftData
import PhotoCore

/// Ein gerade gelöschter Flug, bis „Rückgängig“ ausgedient hat. Nur im Arbeitsspeicher.
@MainActor
struct Removal: Identifiable {
    let id = UUID()
    /// „OS 111 gelöscht“.
    let text: String
    private let flight: Flight
    /// Welche verpassten Flüge auf ihn als neuen Flug zeigten.
    private let links: [(flight: UUID, link: String?)]

    /// Löscht den Flug und merkt sich, was dazugehörte. `nil`: Es ließ sich nicht sichern, der Flug ist noch da.
    static func remove(_ flight: Flight, from flights: [Flight], context: ModelContext) -> Removal? {
        let links = flights.filter { $0.replacedBy == flight.uuid }.map { (flight: $0.uuid, link: $0.linkRaw) }
        let removal = Removal(text: T("undo.flight", flight.displayNumber.unbroken), flight: flight.copied(), links: links)
        Plan.forget(flight, in: flights)
        context.delete(flight)
        return context.keep() ? removal : nil
    }

    /// Derselbe Flug mit allen Angaben, dem Vermerk „gefordert“ und seinen Verknüpfungen.
    func restore(among flights: [Flight], context: ModelContext) -> Bool {
        guard !flights.contains(where: { $0.uuid == flight.uuid }) else { return true }
        context.insert(flight.copied())
        for old in links {
            guard let missed = flights.first(where: { $0.uuid == old.flight }), missed.replacedBy == nil else { continue }
            missed.replacedBy = flight.uuid
            missed.linkRaw = old.link
        }
        return context.keep()
    }

    private init(text: String, flight: Flight, links: [(flight: UUID, link: String?)]) {
        self.text = text
        self.flight = flight
        self.links = links
    }
}

extension Flight {
    /// Jedes gespeicherte Feld, auch die Kennung. Ein neues Feld gehört auch hierher (`RemovalTests` zählt nach).
    func copied() -> Flight {
        let f = Flight(number: number, origin: origin, destination: destination, scheduledDeparture: scheduledDeparture, scheduledArrival: scheduledArrival)
        f.uuid = uuid
        f.number = number
        f.origin = origin
        f.destination = destination
        f.estimatedDeparture = estimatedDeparture
        f.estimatedArrival = estimatedArrival
        f.statusRaw = statusRaw
        f.terminal = terminal
        f.gate = gate
        f.arrivalTerminal = arrivalTerminal
        f.baggageBelt = baggageBelt
        f.seat = seat
        f.aircraft = aircraft
        f.registration = registration
        f.inboundNumber = inboundNumber
        f.inboundOrigin = inboundOrigin
        f.inboundLanded = inboundLanded
        f.bookingCode = bookingCode
        f.notes = notes
        f.sourceRaw = sourceRaw
        f.updatedAt = updatedAt
        f.createdAt = createdAt
        f.disruptionRaw = disruptionRaw
        f.causeRaw = causeRaw
        f.cancellationNoticeDays = cancellationNoticeDays
        f.rerouteEarlierMinutes = rerouteEarlierMinutes
        f.rerouted = rerouted
        f.leaveAt = leaveAt
        f.boardingAt = boardingAt
        f.airlineInEU = airlineInEU
        f.carrierRaw = carrierRaw
        f.actualArrival = actualArrival
        f.claimedAt = claimedAt
        f.replyBy = replyBy
        f.bookedTogether = bookedTogether
        f.stayed = stayed
        f.replacedBy = replacedBy
        f.linkRaw = linkRaw
        f.flew = flew
        f.claimedAlone = claimedAlone
        return f
    }
}

/// Über der Leiste: was gelöscht wurde und „Rückgängig“. Läuft nicht ab; das Kreuz oder ein anderer Reiter nimmt es weg.
struct UndoBar: View {
    let removal: Removal
    let onUndo: () -> Void
    let onClose: () -> Void
    @Environment(\.dynamicTypeSize) private var typeSize

    var body: some View {
        VStack(spacing: 0) {
            Line()
            ViewThatFits(in: .horizontal) {
                HStack(spacing: 12) {
                    Text(removal.text).schrift(.t15).lineLimit(1)
                    Spacer(minLength: 0)
                    undo
                    close
                }
                VStack(alignment: .leading, spacing: 0) {
                    Text(removal.text).schrift(.t15).fixedSize(horizontal: false, vertical: true).padding(.top, 8)
                    HStack(spacing: 12) {
                        undo
                        Spacer(minLength: 0)
                        close
                    }
                }
            }
            .foregroundStyle(Palette.ink)
            .rand().padding(.vertical, 4)
            .dynamicTypeSize(...DynamicTypeSize.accessibility2)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(Palette.paper)
        .onAppear { UIAccessibility.post(notification: .announcement, argument: removal.text + ". " + T("undo.action")) }
    }

    private var undo: some View {
        Button(T("undo.action"), action: onUndo).buttonStyle(LinkStyle(schrift: .t15b)).accessibilityIdentifier("undoRemove")
    }

    private var close: some View {
        Button(action: onClose) {
            Icon(.close, size: typeSize.isAccessibilitySize ? 28 : 20).foregroundStyle(Palette.muted).frame(width: 44, height: 44, alignment: .trailing).contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .accessibilityLabel(T("pay.close"))
        .accessibilityIdentifier("undoClose")
    }
}
