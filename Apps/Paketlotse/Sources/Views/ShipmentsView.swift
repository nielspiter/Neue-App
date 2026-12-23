import SwiftUI
import SwiftData
import PhotoCore

/// Startseite „Sendungen“: was heute kommt, was abgeholt werden muss, was unterwegs ist; darunter das Archiv (SOLL.md P5).
struct ShipmentsView: View {
    @Environment(AppNav.self) private var nav
    @Environment(\.modelContext) private var context
    @Query(sort: \Shipment.createdAt, order: .reverse) private var shipments: [Shipment]
    @Query private var returns: [ReturnCase]
    @Environment(\.dynamicTypeSize) private var typeSize
    @State private var showArchive = false
    @State private var path: [UUID] = []

    private var open: [Shipment] { shipments.filter(\.isOpen) }
    private var archive: [Shipment] { shipments.filter { !$0.isOpen } }

    private func items(_ g: Ledger.Group) -> [Shipment] {
        open.filter { Ledger.group(of: $0) == g }
            .sorted { ($0.expectedDate ?? .distantFuture) < ($1.expectedDate ?? .distantFuture) }
    }

    var body: some View {
        NavigationStack(path: $path) {
            ScrollViewReader { proxy in
            ScrollView {
                VStack(alignment: .leading, spacing: 10) {
                    VStack(alignment: .leading, spacing: 6) {
                        Headline(meta: Date.now.formatted(.dateTime.weekday(.wide).day().month(.wide).locale(AppLang.locale)), title: headline.title)
                        if let second = headline.second, !(typeSize.isAccessibilitySize && !items(.pickup).isEmpty) {
                            Text(second).font(Typo.text(17)).foregroundStyle(Palette.muted).fixedSize(horizontal: false, vertical: true)
                        }
                    }
                    weekBand { s in withAnimation { proxy.scrollTo(s.uuid, anchor: .center) } }
                    if shipments.isEmpty {
                        EmptyHint(text: T("empty.text"), button: T("add.title")) { nav.addReturn = false; nav.showAdd = true }
                    }
                    section(.overdue, T("group.overdue"), tint: Palette.signal)
                    section(.today, T("group.today"), tint: Palette.accent)
                    pickupTickets
                    section(.problem, T("group.problem"), tint: Palette.bad)
                    section(.onTheWay, T("group.onTheWay"))
                    if !archive.isEmpty { archiveSection }
                }
                .padding(.horizontal, 16)
                .padding(.bottom, 12)
            }
            }
            .background(Palette.paper)
            .navigationDestination(for: UUID.self) { id in
                if let s = shipments.first(where: { $0.uuid == id }) { ShipmentDetailView(shipment: s) }
            }
            .toolbar(.hidden, for: .navigationBar)
            // Nur für Bildschirmfotos: `-shotDetail pickup|today` öffnet eine Beispiel-Sendung.
            .onChange(of: shipments.count, initial: true) { _, _ in
                guard path.isEmpty, let want = UserDefaults.standard.string(forKey: "shotDetail") else { return }
                if let s = open.first(where: { want == "pickup" ? $0.needsPickup : Ledger.group(of: $0) == .today }) { path = [s.uuid] }
            }
        }
    }

    /// Wochenstreifen direkt unter dem Titel.
    @ViewBuilder
    private func weekBand(_ jump: @escaping (Shipment) -> Void) -> some View {
        let expected = open.filter { !$0.needsPickup && $0.expectedDate != nil && Ledger.group(of: $0) != .overdue }
        if !expected.isEmpty { ArrivalBand(shipments: expected, onTap: jump).padding(.vertical, 6) }
    }

    /// Abholscheine direkt auf dem Start (Markenzeichen 2); Tippen öffnet den Bereich „Abholen“.
    @ViewBuilder
    private var pickupTickets: some View {
        let list = items(.pickup)
        if !list.isEmpty {
            GroupHeader(title: T("group.pickup"))
            ForEach(list.prefix(2)) { s in
                Button { nav.tab = .pickup } label: { PickupTicket(shipment: s) }
                    .buttonStyle(.plain)
            }
        }
    }

    /// Sätze statt Zähler.
    private var headline: (title: String, second: String?) { HeadlineText.make(open: open) }

    @ViewBuilder
    private func section(_ g: Ledger.Group, _ title: String, tint: Color = Palette.muted) -> some View {
        let list = items(g)
        if !list.isEmpty {
            GroupHeader(title: title, tint: tint)
            ForEach(list) { s in
                NavigationLink(value: s.uuid) { ShipmentTile(shipment: s) }
                    .buttonStyle(.plain)
                    .id(s.uuid)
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
        if s.canRepeatDelivery() {
            Button { s.record(.outForDelivery); try? context.save() } label: { Label(T("detail.againToday"), systemImage: "box.truck") }
        }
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

/// Was heute los ist, in höchstens zwei Sätzen. Rein, damit Einzahl und Mehrzahl prüfbar sind.
enum HeadlineText {
    static func make(open: [Shipment], now: Date = .now) -> (title: String, second: String?) {
        let today = open.filter { Ledger.group(of: $0, now: now) == .today }
        let pick = open.filter { Ledger.group(of: $0, now: now) == .pickup }
            .sorted { ($0.pickupDeadline ?? .distantFuture) < ($1.pickupDeadline ?? .distantFuture) }
        if open.isEmpty { return (T("head.none"), nil) }
        if let first = today.first {
            return (today.count == 1 ? T("head.today.one", first.displayTitle) : T("head.today.many", today.count), pickup(pick, now))
        }
        if !pick.isEmpty { return (T("head.pickup.title"), pickup(pick, now)) }
        return (T("head.nothingToday"), open.count == 1 ? T("head.way.one") : T("head.way.many", open.count))
    }

    private static func pickup(_ list: [Shipment], _ now: Date) -> String? {
        guard let first = list.first else { return nil }
        if list.count > 1 { return T("head.pickup.many", list.count) }
        guard let d = first.pickupDeadline else { return T("head.pickup.one", first.displayTitle) }
        let days = Ledger.daysUntil(d, from: now)
        if days < 0 { return T("head.pickup.one", first.displayTitle) }
        return days == 0 ? T("head.pickup.today", first.displayTitle)
            : days == 1 ? T("head.pickup.day", first.displayTitle) : T("head.pickup.days", first.displayTitle, days)
    }
}
