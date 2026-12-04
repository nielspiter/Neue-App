import SwiftUI
import SwiftData
import PhotoCore

/// Rekorde und Köder: persönliche Bestmarken je Art, welcher Köder wirklich fängt, Abzeichen.
struct RecordsView: View {
    @Environment(\.theme) private var theme
    @Environment(BadgeStore.self) private var badges
    @Query(sort: \Catch.date, order: .reverse) private var catches: [Catch]
    @Query(sort: \BlankDay.date, order: .reverse) private var blanks: [BlankDay]
    let onScan: () -> Void

    private var records: [SpeciesRecord] { CatchInsights.records(catches) }
    private var baits: [BaitStat] { CatchInsights.baitStats(catches) }

    var body: some View {
        NavigationStack {
            ScrollViewReader { proxy in
            ScrollView {
                VStack(alignment: .leading, spacing: 20) {
                    if catches.isEmpty {
                        EmptyStateView(systemImage: "trophy", title: T("records.empty.title"), message: T("records.empty.body"),
                                       actionTitle: T("scan.button"), action: onScan)
                            .padding(.top, 40)
                    } else {
                        recordSection
                        daysSection.id("days")
                        if !waterList.isEmpty { watersSection }
                        baitSection
                        biteSection.id("bite")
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
                if let focus = ScreenshotSupport.shotFocus, ["bite", "days"].contains(focus) { proxy.scrollTo(focus, anchor: .top) }
            }
            }
            .screenBackground()
            .navigationTitle(T("tab.records"))
        }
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

    private func recordRow(_ record: SpeciesRecord) -> some View {
        HStack(spacing: 12) {
            VStack(alignment: .leading, spacing: 2) {
                Text(record.name).font(theme.font(.body, weight: .semibold))
                Text(record.averageCm > 0 ? T("records.row.detail", record.count, CatchInsights.cm(record.averageCm))
                                          : T("records.row.count", record.count))
                    .font(theme.font(.caption))
                    .foregroundStyle(.secondary)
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

    // MARK: Angeltage und Gewässer

    private var dayStats: FishingLog.DayStats { FishingLog.dayStats(catches: catches, blanks: blanks) }
    private var waterList: [FishingLog.WaterSummary] { FishingLog.waters(catches: catches, blanks: blanks) }

    /// Erfolgsquote wie im Angler-Tagebuch: Tage mit Fang gegen alle Angeltage (Tage ohne Fang trägt man in „Am Wasser“ ein).
    private var daysSection: some View {
        let stats = dayStats
        return VStack(alignment: .leading, spacing: 10) {
            SectionHeader(T("records.days"))
            HStack(spacing: 10) {
                StatTile(value: "\(stats.total)", label: T("records.days.total"), systemImage: "calendar")
                StatTile(value: "\(stats.withCatch)", label: T("records.days.withCatch"), systemImage: "fish.fill")
                StatTile(value: stats.successRate.map { "\(Int(($0 * 100).rounded())) %" } ?? "–",
                         label: T("records.days.rate"), systemImage: "target")
            }
            Text(blanks.isEmpty ? T("records.days.hint") : T("records.days.blanks", blanks.count))
                .font(theme.font(.caption))
                .foregroundStyle(.secondary)
        }
    }

    private var watersSection: some View {
        VStack(alignment: .leading, spacing: 10) {
            SectionHeader(T("records.waters"), trailing: "\(waterList.count)")
            Card(padding: 4) {
                VStack(spacing: 0) {
                    ForEach(Array(waterList.prefix(8).enumerated()), id: \.element.id) { index, water in
                        if index > 0 { Divider().padding(.leading, 14) }
                        waterRow(water)
                    }
                }
            }
        }
    }

    private func waterRow(_ water: FishingLog.WaterSummary) -> some View {
        HStack(spacing: 12) {
            VStack(alignment: .leading, spacing: 2) {
                Text(water.name).font(theme.font(.body, weight: .semibold)).lineLimit(1)
                Text(T("records.water.detail", water.catches, water.days, water.lastVisit.formatted(date: .abbreviated, time: .omitted)))
                    .font(theme.font(.caption))
                    .foregroundStyle(.secondary)
                if let top = water.topSpecies {
                    Text(T("records.water.top", top)).font(theme.font(.caption)).foregroundStyle(.secondary)
                }
            }
            Spacer()
            if let url = FishingLog.mapsURL(for: water) {
                Link(destination: url) {
                    Image(systemName: "map").font(.body.weight(.semibold)).foregroundStyle(theme.accent)
                        .frame(width: 44, height: 44)
                }
                .accessibilityLabel(T("records.water.map", water.name))
            }
        }
        .padding(.horizontal, 14)
        .padding(.vertical, 10)
        .accessibilityElement(children: .contain)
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
                                Text(stat.averageCm > 0 ? T("records.bait.top", species, CatchInsights.cm(stat.averageCm))
                                                        : T("records.bait.topOnly", species))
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

    // MARK: Beißzeiten (nur aus den eigenen Fängen)

    private var biteSection: some View {
        let times = CatchInsights.biteTimes(catches)
        let maxCount = max(times.map(\.count).max() ?? 1, 1)
        let months = CatchInsights.biteMonths(catches)
        let maxMonth = max(months.max() ?? 1, 1)
        let best = times.max { $0.count < $1.count }
        return VStack(alignment: .leading, spacing: 10) {
            SectionHeader(T("bite.title"))
            Card {
                VStack(alignment: .leading, spacing: 14) {
                    HStack(alignment: .bottom, spacing: 10) {
                        ForEach(times) { entry in
                            VStack(spacing: 6) {
                                Text("\(entry.count)").font(theme.font(.caption, weight: .semibold)).monospacedDigit()
                                RoundedRectangle(cornerRadius: 6, style: .continuous)
                                    .fill(entry.part == best?.part ? AnyShapeStyle(theme.gradient) : AnyShapeStyle(Color.secondary.opacity(0.2)))
                                    .frame(height: max(70 * CGFloat(entry.count) / CGFloat(maxCount), 6))
                                Text(entry.part.title).font(theme.font(.caption2)).foregroundStyle(.secondary)
                                    .lineLimit(1).minimumScaleFactor(0.8)
                            }
                            .frame(maxWidth: .infinity)
                            .accessibilityElement(children: .combine)
                        }
                    }
                    .frame(height: 110, alignment: .bottom)
                    HStack(alignment: .bottom, spacing: 3) {
                        ForEach(0..<12, id: \.self) { index in
                            VStack(spacing: 3) {
                                Capsule()
                                    .fill(months[index] > 0 ? AnyShapeStyle(theme.accent) : AnyShapeStyle(Color.secondary.opacity(0.15)))
                                    .frame(height: max(36 * CGFloat(months[index]) / CGFloat(maxMonth), 4))
                                Text(Calendar.current.veryShortMonthSymbols[index]).font(.system(size: 9)).foregroundStyle(.secondary)
                            }
                            .frame(maxWidth: .infinity)
                        }
                    }
                    .frame(height: 52, alignment: .bottom)
                    .accessibilityHidden(true)
                    HStack(spacing: 8) {
                        ForEach(CatchInsights.biteMoons(catches)) { entry in
                            VStack(spacing: 4) {
                                Image(systemName: entry.phase.symbol).foregroundStyle(theme.accent)
                                Text("\(entry.count)").font(theme.font(.caption, weight: .semibold)).monospacedDigit()
                                Text(entry.phase.title).font(theme.font(.caption2)).foregroundStyle(.secondary)
                                    .lineLimit(1).minimumScaleFactor(0.7)
                            }
                            .frame(maxWidth: .infinity)
                            .accessibilityElement(children: .combine)
                        }
                    }
                    Text(T("bite.basis", catches.count, catches.filter { $0.pressureHPa != nil }.count))
                        .font(theme.font(.caption)).foregroundStyle(.secondary)
                    let pressure = CatchInsights.bitePressure(catches)
                    if let top = pressure.max(by: { $0.count < $1.count }), pressure.map(\.count).reduce(0, +) >= 3 {
                        Label(T("bite.pressure", top.band.title), systemImage: "gauge.with.dots.needle.50percent")
                            .font(theme.font(.footnote))
                            .foregroundStyle(.secondary)
                    }
                    if let best, best.count > 0, catches.count >= 3 {
                        Label(T("bite.insight", best.part.title), systemImage: "clock.fill")
                            .font(theme.font(.footnote))
                            .foregroundStyle(theme.accent)
                    }
                }
            }
        }
    }
}
