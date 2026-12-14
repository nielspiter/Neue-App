import SwiftUI
import SwiftData
import PhotoCore

/// Rekorde und Köder: persönliche Bestmarken je Art, welcher Köder wirklich fängt, Abzeichen.
struct RecordsView: View {
    @Environment(\.theme) private var theme
    @Environment(BadgeStore.self) private var badges
    @Query(sort: \Catch.date, order: .reverse) private var catches: [Catch]
    let onScan: () -> Void
    /// `true`: im Bereich „Ich“ geöffnet (dort gibt es schon einen Navigationsstapel).
    var embedded = false

    private var records: [SpeciesRecord] { CatchInsights.records(catches) }
    private var baits: [BaitStat] { CatchInsights.baitStats(catches) }

    var body: some View {
        if embedded {
            content
        } else {
            NavigationStack { content }
        }
    }

    private var content: some View {
            ScrollViewReader { proxy in
            ScrollView {
                VStack(alignment: .leading, spacing: 20) {
                    if catches.isEmpty {
                        EmptyStateView(systemImage: "trophy", title: T("records.empty.title"), message: T("records.empty.body"),
                                       actionTitle: T("scan.button"), action: onScan)
                            .padding(.top, 40)
                    } else {
                        // Entwurf Statistik-B1 (Platz 1): oben drei Zahlen, dann Rekorde je Art als Balken, Köder, Beißzeit, Monate.
                        HStack(spacing: 10) {
                            StatTile(value: "\(catches.count)", label: T("water.today.count"), systemImage: "fish.fill")
                            StatTile(value: "\(records.count)", label: T("stats.species"), systemImage: "square.grid.3x3.fill")
                            StatTile(value: "\(catches.filter(\.released).count)", label: T("water.today.released"),
                                     systemImage: "arrow.uturn.backward")
                        }
                        recordSection
                        baitSection
                        BiteSection(catches: catches).id("bite")
                    }
                    VStack(alignment: .leading, spacing: 10) {
                        SectionHeader(T("records.badges"))
                        BadgeGrid(store: badges)
                    }
                }
                .padding(.horizontal, 18)
                .padding(.bottom, 24)
            }
            .onAppear {
                if ScreenshotSupport.shotFocus == "bite" { proxy.scrollTo("bite", anchor: .top) }
            }
            }
            .screenBackground()
            .navigationTitle(T("stats.title"))
    }

    // MARK: Rekorde

    private var recordSection: some View {
        VStack(alignment: .leading, spacing: 10) {
            SectionHeader(T("records.species"), trailing: T("records.species.count", records.count))
            if let top = records.filter({ $0.longestMeasured }).max(by: { $0.longestCm < $1.longestCm }) {
                Card(padding: 18) {
                    HStack(spacing: 14) {
                        Group {
                            if let data = top.photo, let image = UIImage(data: data) {
                                Image(uiImage: image).resizable().scaledToFill()
                            } else {
                                Image(systemName: "trophy.fill").font(.title).foregroundStyle(theme.onAccent)
                                    .frame(maxWidth: .infinity, maxHeight: .infinity)
                                    .background(theme.gradient)
                            }
                        }
                        .frame(width: 72, height: 72)
                        .clipShape(RoundedRectangle(cornerRadius: 12, style: .continuous))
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

    /// Längster Rekord aller Arten: Maßstab für die Balken.
    private var longestOverall: Double { records.map { max($0.longestCm, $0.estimatedCm) }.max() ?? 0 }

    private func recordRow(_ record: SpeciesRecord) -> some View {
        HStack(spacing: 12) {
            VStack(alignment: .leading, spacing: 4) {
                Text(record.name).font(theme.font(.body, weight: .semibold))
                Text(record.averageCm > 0 ? T("records.row.detail", record.count, CatchInsights.cm(record.averageCm))
                                          : T("records.row.count", record.count))
                    .font(theme.font(.caption))
                    .foregroundStyle(.secondary)
                let value = record.longestMeasured ? record.longestCm : record.estimatedCm
                if value > 0, longestOverall > 0 {
                    GeometryReader { geo in
                        ZStack(alignment: .leading) {
                            Capsule().fill(Color.secondary.opacity(0.12))
                            // Geschätzte Längen nur blass: sie zählen nicht als Rekord.
                            Capsule().fill(record.longestMeasured ? AnyShapeStyle(theme.gradient) : AnyShapeStyle(Color.secondary.opacity(0.35)))
                                .frame(width: max(geo.size.width * CGFloat(value / longestOverall), 6))
                        }
                    }
                    .frame(height: 6)
                    .accessibilityHidden(true)
                }
            }
            Spacer()
            VStack(alignment: .trailing, spacing: 1) {
                if record.longestMeasured {
                    Text(CatchInsights.cm(record.longestCm)).font(theme.font(.body, weight: .bold)).monospacedDigit()
                    Label(T("records.measured"), systemImage: "ruler").font(theme.font(.caption2)).foregroundStyle(.secondary)
                } else if record.estimatedCm > 0 {
                    Text(T("length.approx", CatchInsights.cm(record.estimatedCm))).font(theme.font(.body)).monospacedDigit()
                        .foregroundStyle(.secondary)
                    Text(T("records.estimated")).font(theme.font(.caption2)).foregroundStyle(.secondary)
                } else {
                    Text(T("length.unknown")).font(theme.font(.body, weight: .bold))
                }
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
