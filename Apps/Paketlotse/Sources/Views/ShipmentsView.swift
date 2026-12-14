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
                    ScreenTitle(title: T("tab.shipments"), subtitle: summary)
                    if !shipments.isEmpty || !returns.isEmpty { overview }
                    if shipments.isEmpty {
                        EmptyHint(symbol: "shippingbox", title: T("empty.title"), text: T("empty.text"),
                                  button: T("add.title")) { nav.showAdd = true; nav.addReturn = false }
                    }
                    section(.today, T("group.today"), tint: Palette.accent)
                    section(.pickup, T("group.pickup"), tint: Palette.signal)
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

    /// Drei Zahlen oben (Entwurf Start, Variante 2 „Überblick oben“): heute erwartet, abholen, Geld offen.
    private var overview: some View {
        HStack(spacing: 8) {
            tile("\(items(.today).count)", T("group.today"), filled: true) { }
            tile("\(items(.pickup).count)", T("group.pickup"), filled: false) { nav.tab = .pickup }
            tile(Ledger.openSum(returns).money(), T("returns.openSum"), filled: false) { nav.tab = .returns }
        }
    }

    private func tile(_ value: String, _ label: String, filled: Bool, action: @escaping () -> Void) -> some View {
        Button(action: action) {
            VStack(alignment: .leading, spacing: 2) {
                Text(value).font(.title2.weight(.heavy)).lineLimit(1).minimumScaleFactor(0.6)
                Text(label).font(.caption.weight(.semibold)).lineLimit(2).minimumScaleFactor(0.8)
            }
            .foregroundStyle(filled ? Palette.onAccent : Color.primary)
            .frame(maxWidth: .infinity, minHeight: 64, alignment: .leading)
            .padding(12)
            .background(filled ? Palette.accent : Palette.card, in: RoundedRectangle(cornerRadius: 16, style: .continuous))
            .overlay(RoundedRectangle(cornerRadius: 16, style: .continuous).stroke(filled ? Color.clear : Palette.line, lineWidth: 1))
        }
        .buttonStyle(.plain)
        .accessibilityElement(children: .combine)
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
