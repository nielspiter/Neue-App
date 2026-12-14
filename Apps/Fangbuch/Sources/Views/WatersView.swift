import SwiftUI
import SwiftData
import PhotoCore

/// Reiter „Gewässer“ (Platz des Karten-Reiters im Leitbild): die eigenen Gewässer als Liste, ohne Standort.
/// Je Gewässer Fänge, Arten, bester Köder und der letzte Angeltag; antippen zeigt die Fänge dort.
struct WatersView: View {
    @Environment(\.theme) private var theme
    @Query(sort: \Catch.date, order: .reverse) private var catches: [Catch]
    @AppStorage(WaterView.waterKey) private var currentWater = ""
    let onScan: () -> Void

    private var stats: [WaterStat] { CatchInsights.waterStats(catches) }

    var body: some View {
        NavigationStack {
            Group {
                if stats.isEmpty {
                    EmptyStateView(systemImage: "water.waves", title: T("waters.empty.title"), message: T("waters.empty.body"),
                                   actionTitle: T("scan.button"), action: onScan)
                } else {
                    List {
                        Section {
                            ForEach(stats) { stat in
                                NavigationLink {
                                    WaterCatchesView(stat: stat)
                                } label: {
                                    row(stat)
                                }
                            }
                        } footer: {
                            Text(T("waters.footer"))
                        }
                    }
                    .scrollContentBackground(.hidden)
                }
            }
            .screenBackground()
            .navigationTitle(T("tab.waters"))
        }
    }

    private func row(_ stat: WaterStat) -> some View {
        HStack(spacing: 12) {
            Image(systemName: "water.waves")
                .font(.title3)
                .foregroundStyle(theme.accent)
                .frame(width: 32)
            VStack(alignment: .leading, spacing: 3) {
                HStack(spacing: 6) {
                    Text(stat.name).font(theme.font(.body, weight: .semibold)).lineLimit(1)
                    if CatchInsights.speciesKey(stat.name) == CatchInsights.speciesKey(currentWater) {
                        Text(T("waters.today")).font(theme.font(.caption2, weight: .semibold))
                            .padding(.horizontal, 6).padding(.vertical, 2)
                            .background(theme.accent.opacity(0.15), in: RoundedRectangle(cornerRadius: 4, style: .continuous))
                    }
                }
                Text(T("waters.row.detail", stat.count, stat.speciesCount))
                    .font(theme.font(.caption)).foregroundStyle(.secondary)
                if let bait = stat.bestBait {
                    Label(T("waters.row.bait", bait.title), systemImage: bait.symbol)
                        .font(theme.font(.caption)).foregroundStyle(.secondary)
                }
            }
            Spacer()
            Text(stat.lastDate.formatted(date: .abbreviated, time: .omitted))
                .font(theme.font(.caption2)).foregroundStyle(.secondary)
        }
        .padding(.vertical, 4)
        .accessibilityElement(children: .combine)
    }
}

/// Fänge an einem Gewässer, neueste zuerst.
struct WaterCatchesView: View {
    @Query(sort: \Catch.date, order: .reverse) private var catches: [Catch]
    let stat: WaterStat

    private var items: [Catch] {
        catches.filter { CatchInsights.speciesKey($0.water) == stat.id }
    }

    var body: some View {
        List {
            ForEach(items) { item in
                NavigationLink { CatchDetailView(item: item) } label: { LogRow(item: item) }
            }
        }
        .scrollContentBackground(.hidden)
        .screenBackground()
        .navigationTitle(stat.name)
    }
}

/// Auswertung je Gewässer (reine Logik, getestet).
struct WaterStat: Identifiable, Equatable {
    /// Vergleichsschlüssel des Namens (Groß/Klein und Akzente egal).
    let id: String
    let name: String
    let count: Int
    let speciesCount: Int
    let bestBait: Bait?
    let lastDate: Date
}

extension CatchInsights {
    /// Eigene Gewässer mit Fängen, zuletzt beangeltes zuerst. Fänge ohne Gewässer zählen nicht.
    /// Art zählt nur bestätigt; bester Köder erst ab zwei Fängen am Gewässer und nie „Sonstiges“.
    static func waterStats(_ catches: [Catch]) -> [WaterStat] {
        let named = catches.filter { !speciesKey($0.water).isEmpty }
        let groups = Dictionary(grouping: named) { speciesKey($0.water) }
        return groups.compactMap { key, group -> WaterStat? in
            guard let newest = group.max(by: { $0.date < $1.date }) else { return nil }
            let species = Set(group.filter(\.speciesConfirmed).map { speciesKey($0.species) })
            let baits = Dictionary(group.filter { $0.bait != .other }.map { ($0.bait, 1) }, uniquingKeysWith: +)
            let best = group.count >= 2
                ? baits.max { $0.value == $1.value ? $0.key.rawValue > $1.key.rawValue : $0.value < $1.value }?.key
                : nil
            return WaterStat(id: key, name: newest.water.trimmingCharacters(in: .whitespaces), count: group.count,
                             speciesCount: species.count, bestBait: best, lastDate: newest.date)
        }
        .sorted { $0.lastDate == $1.lastDate ? $0.name < $1.name : $0.lastDate > $1.lastDate }
    }
}
