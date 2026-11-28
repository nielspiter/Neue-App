import SwiftUI
import SwiftData
import PhotoCore

/// Rekorde und Köder: persönliche Bestmarken je Art, welcher Köder wirklich fängt, Abzeichen.
struct RecordsView: View {
    @Environment(\.theme) private var theme
    @Environment(BadgeStore.self) private var badges
    @Query(sort: \Catch.date, order: .reverse) private var catches: [Catch]
    let onScan: () -> Void

    private var records: [SpeciesRecord] { CatchInsights.records(catches) }
    private var baits: [BaitStat] { CatchInsights.baitStats(catches) }

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 20) {
                    if catches.isEmpty {
                        EmptyStateView(systemImage: "trophy", title: T("records.empty.title"), message: T("records.empty.body"),
                                       actionTitle: T("scan.button"), action: onScan)
                            .padding(.top, 40)
                    } else {
                        recordSection
                        baitSection
                    }
                    VStack(alignment: .leading, spacing: 10) {
                        SectionHeader(T("records.badges"))
                        BadgeGrid(store: badges)
                    }
                }
                .padding(.horizontal, 18)
                .padding(.bottom, 24)
            }
            .screenBackground()
            .navigationTitle(T("tab.records"))
        }
    }

    // MARK: Rekorde

    private var recordSection: some View {
        VStack(alignment: .leading, spacing: 10) {
            SectionHeader(T("records.species"), trailing: T("records.species.count", records.count))
            if let top = records.max(by: { $0.longestCm < $1.longestCm }) {
                Card(padding: 18) {
                    HStack(spacing: 14) {
                        Image(systemName: "trophy.fill")
                            .font(.title)
                            .foregroundStyle(theme.onAccent)
                            .frame(width: 56, height: 56)
                            .background(theme.gradient, in: RoundedRectangle(cornerRadius: 10, style: .continuous))
                        VStack(alignment: .leading, spacing: 2) {
                            Text(T("records.biggest")).font(theme.font(.caption, weight: .semibold)).foregroundStyle(.secondary)
                            Text(top.name).font(theme.heading(.title3))
                            Text(top.longestDate.formatted(date: .abbreviated, time: .omitted)).font(.caption).foregroundStyle(.secondary)
                        }
                        Spacer()
                        Text(CatchInsights.cm(top.longestCm))
                            .font(.system(size: 30, weight: .bold, design: theme.fontDesign))
                            .monospacedDigit()
                            .foregroundStyle(theme.accent)
                    }
                    .accessibilityElement(children: .combine)
                }
            }
            Card(padding: 4) {
                VStack(spacing: 0) {
                    ForEach(Array(records.enumerated()), id: \.element.id) { index, record in
                        if index > 0 { Divider().padding(.leading, 14) }
                        recordRow(record)
                    }
                }
            }
        }
    }

    private func recordRow(_ record: SpeciesRecord) -> some View {
        HStack(spacing: 12) {
            VStack(alignment: .leading, spacing: 2) {
                Text(record.name).font(theme.font(.body, weight: .semibold))
                Text(T("records.row.detail", record.count, CatchInsights.cm(record.averageCm)))
                    .font(theme.font(.caption))
                    .foregroundStyle(.secondary)
            }
            Spacer()
            HStack(spacing: 4) {
                if record.longestMeasured { Image(systemName: "ruler").font(.caption2).foregroundStyle(.secondary) }
                Text(CatchInsights.cm(record.longestCm)).font(theme.font(.body, weight: .bold)).monospacedDigit()
            }
        }
        .padding(.horizontal, 14)
        .padding(.vertical, 12)
        .accessibilityElement(children: .combine)
    }

    // MARK: Köder

    private var baitSection: some View {
        let maxCount = baits.map(\.count).max() ?? 1
        return VStack(alignment: .leading, spacing: 10) {
            SectionHeader(T("records.baits"))
            Card {
                VStack(alignment: .leading, spacing: 14) {
                    ForEach(baits) { stat in
                        VStack(alignment: .leading, spacing: 6) {
                            HStack {
                                Label(stat.bait.title, systemImage: stat.bait.symbol).font(theme.font(.subheadline, weight: .semibold))
                                Spacer()
                                Text(T("records.bait.count", stat.count)).font(theme.font(.subheadline)).monospacedDigit()
                            }
                            GeometryReader { geo in
                                ZStack(alignment: .leading) {
                                    Capsule().fill(Color.secondary.opacity(0.12))
                                    Capsule().fill(theme.gradient)
                                        .frame(width: max(geo.size.width * CGFloat(stat.count) / CGFloat(maxCount), 8))
                                }
                            }
                            .frame(height: 8)
                            if let species = stat.topSpecies {
                                Text(T("records.bait.top", species, CatchInsights.cm(stat.averageCm)))
                                    .font(theme.font(.caption))
                                    .foregroundStyle(.secondary)
                            }
                        }
                        .accessibilityElement(children: .combine)
                    }
                    if let best = baits.first, baits.count > 1 {
                        Label(T("records.bait.insight", best.bait.title), systemImage: "lightbulb.fill")
                            .font(theme.font(.footnote))
                            .foregroundStyle(theme.accent)
                    }
                }
            }
        }
    }
}
