import SwiftUI
import SwiftData
import PhotoCore

/// Alle bisher bestimmten Unkräuter mit Lösungsweg, dazu der Grundsatz "ohne Gift".
struct WeedsView: View {
    @Environment(\.theme) private var theme
    @Query(sort: \LawnCheck.date, order: .reverse) private var checks: [LawnCheck]
    let onScan: () -> Void

    @State private var expanded: String?

    private var finds: [WeedFind] { WeedFind.collect(checks) }

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 18) {
                    principles
                    Button(action: onScan) {
                        Label(T("weeds.scan"), systemImage: "camera.macro").frame(maxWidth: .infinity)
                    }
                    .buttonStyle(.primary)
                    if finds.isEmpty {
                        EmptyStateView(systemImage: "leaf", title: T("weeds.empty.title"), message: T("weeds.empty.body"))
                    } else {
                        SectionHeader(T("weeds.found"), trailing: "\(finds.count)")
                        ForEach(finds) { find in findRow(find) }
                    }
                }
                .padding(.horizontal, 18)
                .padding(.bottom, 110)
            }
            .screenBackground()
            .navigationTitle(T("weeds.title"))
        }
    }

    private var principles: some View {
        Card {
            VStack(alignment: .leading, spacing: 10) {
                Text(T("weeds.principle.title")).font(theme.heading(.headline))
                ForEach(WeedMethod.allCases, id: \.self) { method in
                    HStack(alignment: .top, spacing: 10) {
                        Image(systemName: method.symbol).foregroundStyle(theme.accent).frame(width: 22)
                        VStack(alignment: .leading, spacing: 1) {
                            Text(T("method.\(method.rawValue)")).font(theme.font(.subheadline, weight: .bold))
                            Text(T("method.\(method.rawValue).d")).font(theme.font(.caption)).foregroundStyle(.secondary)
                        }
                    }
                }
                Label(T("weeds.nochem"), systemImage: "hand.raised.fill")
                    .font(theme.font(.caption, weight: .semibold)).foregroundStyle(theme.accentSecondary)
            }
        }
    }

    @ViewBuilder private func findRow(_ find: WeedFind) -> some View {
        let isOpen = expanded == find.id
        VStack(spacing: 0) {
            Button {
                withAnimation(.snappy) { expanded = isOpen ? nil : find.id }
            } label: {
                HStack(spacing: 12) {
                    LawnThumb(data: find.photo, size: 50)
                    VStack(alignment: .leading, spacing: 2) {
                        Text(find.weed.name).font(theme.heading(.headline)).foregroundStyle(.primary)
                        Text(T("weeds.seen", find.count, find.lastSeen.formatted(date: .abbreviated, time: .omitted)))
                            .font(theme.font(.caption)).foregroundStyle(.secondary)
                    }
                    Spacer()
                    Image(systemName: isOpen ? "chevron.up" : "chevron.down").foregroundStyle(.tertiary)
                }
                .padding(12)
                .cardSurface()
            }
            .buttonStyle(.plain)
            if isOpen {
                WeedCard(weed: find.weed)
                    .padding(.top, 8)
                    .transition(.opacity.combined(with: .move(edge: .top)))
            }
        }
    }
}

/// Ein Unkraut, zusammengefasst über alle Prüfungen.
struct WeedFind: Identifiable {
    var id: String { weed.name.lowercased() }
    var weed: Weed
    var count: Int
    var lastSeen: Date
    var photo: Data?

    /// Neueste Beschreibung je Name, gezählt über alle Prüfungen (Prüfungen neueste zuerst).
    static func collect(_ checks: [LawnCheck]) -> [WeedFind] {
        var result: [String: WeedFind] = [:]
        var order: [String] = []
        for check in checks.sorted(by: { $0.date > $1.date }) {
            for weed in check.analysis?.weeds ?? [] {
                let key = weed.name.lowercased()
                if var existing = result[key] {
                    existing.count += 1
                    result[key] = existing
                } else {
                    result[key] = WeedFind(weed: weed, count: 1, lastSeen: check.date, photo: check.photo)
                    order.append(key)
                }
            }
        }
        return order.compactMap { result[$0] }
    }
}
