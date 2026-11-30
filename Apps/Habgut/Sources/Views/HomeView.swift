import SwiftUI
import SwiftData
import PhotoCore

/// Übersicht: Summe des Hausrats, ein nächster Schritt, Räume mit Stand.
struct HomeView: View {
    @Environment(\.theme) private var theme
    @Environment(CoreServices.self) private var core
    @Query(sort: \Room.createdAt) private var rooms: [Room]
    let onScan: (Room?) -> Void
    let onOpen: (Room) -> Void
    let onCheck: () -> Void

    @State private var shared: SharedFile?
    @State private var lastBackup = BackupFile.lastBackup

    private var totals: Totals { Totals(items: rooms.flatMap(\.items)) }
    private var next: NextStep { NextStep.compute(rooms: rooms, lastBackup: lastBackup, insuredSum: Household.insured) }

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(spacing: 18) {
                    Card { TotalsBlock(totals: totals) }
                    nextCard
                    VStack(alignment: .leading, spacing: 10) {
                        SectionHeader(T("home.rooms"), trailing: T("home.rooms.count", "\(rooms.filter { !$0.items.isEmpty }.count)", "\(rooms.count)"))
                        ForEach(rooms) { room in
                            Button { onOpen(room) } label: { RoomRow(room: room) }
                                .buttonStyle(.plain)
                        }
                    }
                    warrantyCard
                    categoryCard
                    Text(T("home.honest")).font(theme.font(.caption)).foregroundStyle(.secondary)
                        .multilineTextAlignment(.center)
                        .fixedSize(horizontal: false, vertical: true)
                }
                .padding(20)
                .padding(.bottom, 24)
            }
            .screenBackground()
            .navigationTitle(T("tab.home"))
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) { ScanToolbarButton { onScan(nil) } }
            }
            .shareSheet($shared)
            .onAppear { lastBackup = BackupFile.lastBackup }
        }
    }

    /// Garantien, die bald enden: rechtzeitig reklamieren statt neu kaufen.
    @ViewBuilder private var warrantyCard: some View {
        let soon = WarrantyReminder.endingSoon(rooms.flatMap(\.items))
        if !soon.isEmpty {
            VStack(alignment: .leading, spacing: 10) {
                SectionHeader(T("home.warranty"))
                VStack(spacing: 8) {
                    ForEach(soon.prefix(4)) { item in
                        KeyValueRow(item.name.isEmpty ? T("item.unnamed") : item.name,
                                    value: item.warrantyUntil?.formatted(date: .abbreviated, time: .omitted) ?? "",
                                    systemImage: "checkmark.seal")
                    }
                }
                .padding(14)
                .cardSurface()
            }
        }
    }

    /// Auswertung nach Warengruppe: wo der Wert steckt.
    @ViewBuilder private var categoryCard: some View {
        let groups = CategoryBreakdown.make(rooms.flatMap(\.items))
        if groups.count >= 2 {
            VStack(alignment: .leading, spacing: 10) {
                SectionHeader(T("home.categories"))
                VStack(spacing: 10) {
                    ForEach(groups.prefix(5), id: \.category) { group in
                        VStack(alignment: .leading, spacing: 4) {
                            KeyValueRow(group.category.title, value: group.range.text, systemImage: group.category.symbol)
                            ShareBar(value: group.share, tint: theme.accent)
                        }
                    }
                }
                .padding(14)
                .cardSurface()
            }
        }
    }

    @ViewBuilder private var nextCard: some View {
        Card {
            VStack(alignment: .leading, spacing: 10) {
                Label(T("next.title"), systemImage: "arrow.right.circle.fill")
                    .font(theme.font(.caption, weight: .semibold))
                    .foregroundStyle(theme.accent)
                switch next {
                case .scanRoom(let id, let name):
                    Text(T("next.scan", name)).font(theme.heading(.title3))
                    Text(T("next.scan.d")).font(theme.font(.subheadline)).foregroundStyle(.secondary)
                    Button(T("next.scan.button")) { onScan(rooms.first { $0.id == id }) }.buttonStyle(.primary)
                case .addReceipts(let names):
                    Text(T("next.receipts")).font(theme.heading(.title3))
                    Text(names.joined(separator: " · ")).font(theme.font(.subheadline, weight: .semibold))
                    Text(T("next.receipts.d")).font(theme.font(.subheadline)).foregroundStyle(.secondary)
                    if let room = rooms.first(where: { room in room.items.contains { names.contains($0.name) && !$0.hasReceipt } }) {
                        Button(T("next.receipts.button")) { onOpen(room) }.buttonStyle(.primary)
                    }
                case .backup:
                    Text(T("next.backup")).font(theme.heading(.title3))
                    Text(T("next.backup.d")).font(theme.font(.subheadline)).foregroundStyle(.secondary)
                    Button(T("next.backup.button")) {
                        if let url = BackupFile.write(rooms: rooms) {
                            shared = SharedFile(url: url)
                            lastBackup = BackupFile.lastBackup
                        }
                    }
                    .buttonStyle(.primary)
                case .check:
                    Text(T("next.check")).font(theme.heading(.title3))
                    Text(T("next.check.d")).font(theme.font(.subheadline)).foregroundStyle(.secondary)
                    Button(T("next.check.button"), action: onCheck).buttonStyle(.primary)
                case .done:
                    Text(T("next.done")).font(theme.heading(.title3))
                    Text(T("next.done.d")).font(theme.font(.subheadline)).foregroundStyle(.secondary)
                    Button(T("next.done.button")) { onScan(nil) }.buttonStyle(.secondary)
                }
            }
            .frame(maxWidth: .infinity, alignment: .leading)
        }
    }
}

/// Eine Zeile je Raum: Symbol, Name, Anzahl, Summe, wann zuletzt geprüft.
struct RoomRow: View {
    @Environment(\.theme) private var theme
    let room: Room

    var body: some View {
        let totals = room.totals
        HStack(spacing: 12) {
            Image(systemName: room.kind.symbol)
                .font(.title3)
                .foregroundStyle(theme.accent)
                .frame(width: 40, height: 40)
                .background(theme.accent.opacity(0.08), in: RoundedRectangle(cornerRadius: 10, style: .continuous))
                .accessibilityHidden(true)
            VStack(alignment: .leading, spacing: 2) {
                Text(room.name).font(theme.font(.body, weight: .semibold))
                Text(subtitle(totals)).font(theme.font(.caption)).foregroundStyle(.secondary)
            }
            Spacer()
            Text(totals.itemCount == 0 ? "–" : totals.allText)
                .font(theme.font(.subheadline, weight: .semibold))
                .multilineTextAlignment(.trailing)
            Image(systemName: "chevron.right").font(.caption).foregroundStyle(.tertiary).accessibilityHidden(true)
        }
        .padding(12)
        .cardSurface()
    }

    private func subtitle(_ totals: Totals) -> String {
        guard totals.itemCount > 0 else { return T("room.empty") }
        let checked = room.lastScanAt.map { T("room.checked", $0.formatted(date: .abbreviated, time: .omitted)) } ?? ""
        let base = T("room.summary", "\(totals.itemCount)", "\(totals.receiptCount)")
        return checked.isEmpty ? base : "\(base) · \(checked)"
    }
}
