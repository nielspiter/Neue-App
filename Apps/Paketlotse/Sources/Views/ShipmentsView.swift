import SwiftUI
import SwiftData
import PhotoCore

/// Startseite „Sendungen“: was heute kommt, was abgeholt werden muss, was unterwegs ist; darunter das Archiv (SOLL.md P5).
struct ShipmentsView: View {
    @Environment(AppNav.self) private var nav
    @Environment(\.modelContext) private var context
    @Query(sort: \Shipment.createdAt, order: .reverse) private var shipments: [Shipment]
    @Query private var returns: [ReturnCase]
    @State private var showArchive = false
    @Environment(\.dynamicTypeSize) private var typeSize

    private var open: [Shipment] { shipments.filter(\.isOpen) }
    private var archive: [Shipment] { shipments.filter { !$0.isOpen } }

    private func items(_ g: Ledger.Group) -> [Shipment] {
        open.filter { Ledger.group(of: $0) == g }
            .sorted { ($0.expectedDate ?? .distantFuture) < ($1.expectedDate ?? .distantFuture) }
    }

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 10) {
                    Headline(meta: Date.now.formatted(.dateTime.weekday(.wide).day().month(.wide)), title: headline)
                    if shipments.isEmpty {
                        EmptyHint(symbol: "shippingbox", title: T("empty.title"), text: T("empty.text"),
                                  button: T("add.title")) { nav.showAdd = true; nav.addReturn = false }
                    }
                    section(.overdue, T("group.overdue"), tint: Palette.signal)
                    section(.today, T("group.today"), tint: Palette.accent)
                    pickupTickets
                    weekBand
                    section(.problem, T("group.problem"), tint: Palette.bad)
                    section(.onTheWay, T("group.onTheWay"))
                    if !archive.isEmpty { archiveSection }
                }
                .padding(.horizontal, 16)
                .padding(.bottom, 12)
            }
            .background(Palette.paper)
            .navigationDestination(for: UUID.self) { id in
                if let s = shipments.first(where: { $0.uuid == id }) { ShipmentDetailView(shipment: s) }
            }
            .toolbar(.hidden, for: .navigationBar)
        }
    }

    /// Wochenband unter den heutigen Sendungen (Astra Runde 1: das Heute zuerst). Bei sehr großer Schrift entfällt es,
    /// die Listen darunter zeigen dieselben Pakete.
    @ViewBuilder
    private var weekBand: some View {
        let expected = open.filter { !$0.needsPickup && $0.expectedDate != nil && Ledger.group(of: $0) != .overdue }
        if !expected.isEmpty && !typeSize.isAccessibilitySize {
            GroupHeader(title: T("band.title"))
            ArrivalBand(shipments: expected)
        }
    }

    /// Abholscheine direkt auf dem Start (Markenzeichen 2); Tippen öffnet den Bereich „Abholen“.
    @ViewBuilder
    private var pickupTickets: some View {
        let list = items(.pickup)
        if !list.isEmpty {
            GroupHeader(title: T("group.pickup"), count: list.count, tint: Palette.signal)
            ForEach(list.prefix(2)) { s in
                Button { nav.tab = .pickup } label: { PickupTicket(shipment: s) }
                    .buttonStyle(.plain)
            }
        }
    }

    /// Ein Satz statt Zahlen-Kacheln: was heute kommt und was bereitliegt.
    private var headline: String {
        let today = items(.today).count
        let pick = items(.pickup).count
        if open.isEmpty { return T("head.none") }
        if today == 0 && pick == 0 { return T("head.onTheWay", open.count) }
        return T("head.counts", today, pick)
    }

    private var summary: String {
        let today = items(.today).count
        let pick = items(.pickup).count
        if open.isEmpty { return T("summary.none") }
        return T("summary.line", open.count, today, pick)
    }

    @ViewBuilder
    private func section(_ g: Ledger.Group, _ title: String, tint: Color = Palette.muted) -> some View {
        let list = items(g)
        if !list.isEmpty {
            GroupHeader(title: title, count: list.count, tint: tint)
            ForEach(list) { s in
                NavigationLink(value: s.uuid) { ShipmentTile(shipment: s) }
                    .buttonStyle(.plain)
                    .contextMenu { menu(s) }
            }
        }
    }

    private var archiveSection: some View {
        VStack(alignment: .leading, spacing: 10) {
            Button {
                withAnimation { showArchive.toggle() }
            } label: {
                HStack {
                    GroupHeader(title: T("group.delivered"), count: archive.count)
                    Image(systemName: showArchive ? "chevron.up" : "chevron.down").foregroundStyle(Palette.muted).padding(.top, 10)
                }
            }
            .buttonStyle(.plain)
            if showArchive {
                ForEach(archive) { s in
                    NavigationLink(value: s.uuid) { ShipmentTile(shipment: s).opacity(0.75) }
                        .buttonStyle(.plain)
                        .contextMenu { menu(s) }
                }
            }
        }
    }

    @ViewBuilder
    private func menu(_ s: Shipment) -> some View {
        if s.isOpen {
            Button { s.record(.delivered); try? context.save() } label: { Label(T("action.delivered"), systemImage: "checkmark.seal") }
        } else {
            Button { s.archived = false; s.record(.inTransit); try? context.save() } label: {
                Label(T("action.restore"), systemImage: "arrow.uturn.left")
            }
        }
        Button(role: .destructive) { context.delete(s); try? context.save() } label: { Label(T("action.delete"), systemImage: "trash") }
    }
}
