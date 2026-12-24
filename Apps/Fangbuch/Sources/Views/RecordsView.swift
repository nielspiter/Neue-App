import SwiftUI
import SwiftData
import PhotoCore

/// Statistik (Entwurf v3 Statistik, Platz 1): ein Satz mit großen Zahlen, Rekorde je Art als Tusche-Balken (geschätzte Längen
/// schraffiert, sie zählen nicht als Rekord), Köder als Strichliste, Beißzeit als 24-Stunden-Bild, darunter die Abzeichen.
struct RecordsView: View {
    @Environment(BadgeStore.self) private var badges
    @Query(sort: \Catch.date, order: .reverse) private var catches: [Catch]
    let onScan: () -> Void
    /// `true`: im Bereich „Ich“ geöffnet (dort gibt es schon einen Navigationsstapel).
    var embedded = false

    @Environment(\.dynamicTypeSize) private var typeSize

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
                VStack(alignment: .leading, spacing: 22) {
                    FangTitle(text: T("stats.title"))
                    if catches.isEmpty {
                        EmptyStateView(systemImage: "trophy", title: T("records.empty.title"), message: T("records.empty.body"),
                                       actionTitle: T("scan.button"), action: onScan)
                    } else {
                        summary
                        recordSection
                        baitSection
                        BiteSection(catches: catches).id("bite")
                    }
                    VStack(alignment: .leading, spacing: 10) {
                        FangLabel(T("water.goals"), ruled: true)
                        RoadmapView(steps: SeasonGoals.steps(catches: catches, onScan: onScan))
                        Text(T("tip.\((Calendar.current.ordinality(of: .day, in: .year, for: .now) ?? 1) % 7)"))
                            .font(FangStyle.text(.footnote))
                            .foregroundStyle(FangStyle.sub)
                            .fixedSize(horizontal: false, vertical: true)
                    }
                    VStack(alignment: .leading, spacing: 10) {
                        FangLabel(T("records.badges"), ruled: true)
                        BadgeGrid(store: badges)
                    }
                }
                .padding(.horizontal, FangStyle.gutter)
                .padding(.bottom, FangStyle.dockOverhang + 24)
            }
            .onAppear {
                if ScreenshotSupport.shotFocus == "bite" { proxy.scrollTo("bite", anchor: .top) }
            }
        }
        .fangBackground()
        .navigationTitle(T("stats.title"))
        .navigationBarTitleDisplayMode(.inline)
        .toolbar(.visible, for: .navigationBar)
        .fangTopBar()
        .toolbar { ToolbarItem(placement: .principal) { Text(verbatim: "") } }
    }

    // MARK: Satz mit großen Zahlen

    private var summary: some View {
        let days = CatchInsights.fishingDays(catches)
        let share = Int((CatchInsights.releaseShare(catches) * 100).rounded())
        let big = FangStyle.display(46, relativeTo: .largeTitle)
        let small = FangStyle.text(.title3)
        let catchesText: String = " " + T("stats.sum.catches", days) + " "
        let speciesText: String = " " + T("stats.sum.species") + " "
        let releasedText: String = " " + T("stats.sum.released")
        let first: Text = Text(verbatim: String(catches.count)).font(big) + Text(verbatim: catchesText).font(small)
        let second: Text = Text(verbatim: String(CatchInsights.speciesCount(catches))).font(big) + Text(verbatim: speciesText).font(small)
        let third: Text = Text(verbatim: T("stats.percent", share)).font(big) + Text(verbatim: releasedText).font(small)
        return (first + second + third)
            .foregroundStyle(FangStyle.ink)
            .fixedSize(horizontal: false, vertical: true)
    }

    // MARK: Rekorde

    /// Maßstab der Balken: längster Wert (gemessen oder geschätzt), auf volle 10 cm.
    private var scale: Double {
        let longest = records.map { max($0.longestCm, $0.estimatedCm) }.max() ?? 0
        return max((longest / 10).rounded(.up) * 10, 10)
    }

    private var recordSection: some View {
        VStack(alignment: .leading, spacing: 10) {
            FangLabel(T("stats.records.label"))
            HStack(spacing: 8) {
                if !typeSize.isAccessibilitySize { Color.clear.frame(width: RecordBar.nameWidth, height: 1) }
                VStack(spacing: 2) {
                    FangRuler(spacing: 6, height: 8)
                    HStack {
                        Text(verbatim: "0")
                        Spacer()
                        Text((scale / 2).whole)
                        Spacer()
                        Text(scale.whole)
                    }
                    .font(FangStyle.axis(12))
                    .foregroundStyle(FangStyle.ink)
                }
                Color.clear.frame(width: RecordBar.valueWidth, height: 1)
            }
            .accessibilityHidden(true)
            ForEach(records) { record in
                RecordBar(record: record, scale: scale)
            }
        }
    }

    // MARK: Köder als Strichliste

    private var baitSection: some View {
        VStack(alignment: .leading, spacing: 8) {
            FangLabel(T("stats.baits.label"))
            ForEach(baits) { stat in
                FangStack(spacing: 10) {
                    Text(stat.bait.title)
                        .font(FangStyle.text(.subheadline))
                        .lineLimit(1)
                        .minimumScaleFactor(0.7)
                        .frame(width: typeSize.isAccessibilitySize ? nil : RecordBar.nameWidth, alignment: .leading)
                    TallyMarks(count: stat.count)
                    Spacer(minLength: 4)
                    Text(verbatim: String(stat.count))
                        .font(FangStyle.display(20, relativeTo: .title3))
                        .monospacedDigit()
                }
                .foregroundStyle(FangStyle.ink)
                .accessibilityElement(children: .ignore)
                .accessibilityLabel(stat.bait.title + ", " + T("records.bait.count", stat.count))
            }
            if let best = baits.first, baits.count > 1 {
                Text(T("records.bait.insight", best.bait.title))
                    .font(FangStyle.text(.footnote, bold: true))
                    .foregroundStyle(FangStyle.ink)
            }
        }
    }
}

/// Rekord einer Art als Balken: gemessen in Tusche, nur geschätzt schraffiert (zählt nicht als Rekord), rechts die Zahl.
struct RecordBar: View {
    let record: SpeciesRecord
    let scale: Double

    static let nameWidth: CGFloat = 92
    static let valueWidth: CGFloat = 64

    @Environment(\.dynamicTypeSize) private var typeSize

    var body: some View {
        let stacked = typeSize.isAccessibilitySize
        let name = Text(record.name).font(FangStyle.text(.subheadline, bold: true)).lineLimit(1).minimumScaleFactor(0.6)
        return VStack(alignment: .leading, spacing: 4) {
          if stacked { name }
          HStack(spacing: 8) {
            if !stacked { name.frame(width: Self.nameWidth, alignment: .leading) }
            GeometryReader { geo in
                let width = geo.size.width
                let measured = record.longestMeasured ? record.longestCm : 0
                let estimate = record.estimatedCm > measured ? record.estimatedCm : 0
                ZStack(alignment: .leading) {
                    if estimate > 0 {
                        HatchBox(color: FangStyle.ink)
                            .frame(width: max(width * CGFloat(estimate / scale), 4))
                    }
                    if measured > 0 {
                        Rectangle()
                            .fill(FangStyle.petrol)
                            .frame(width: max(width * CGFloat(measured / scale), 4))
                    }
                }
            }
            .frame(height: 18)
            HStack(alignment: .firstTextBaseline, spacing: 3) {
                Text(record.longestMeasured ? record.longestCm.whole : "–")
                    .font(FangStyle.display(22, relativeTo: .title3))
                    .monospacedDigit()
                if record.estimatedCm > (record.longestMeasured ? record.longestCm : 0) {
                    Text(T("length.approx", record.estimatedCm.whole))
                        .font(FangStyle.text(.footnote, bold: true))
                        .lineLimit(1)
                }
            }
            .lineLimit(1)
            .minimumScaleFactor(0.6)
            .frame(width: Self.valueWidth, alignment: .leading)
          }
        }
        .foregroundStyle(FangStyle.ink)
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(accessibilityText)
    }

    private var accessibilityText: String {
        var parts = [record.name, T("records.bait.count", record.count)]
        if record.longestMeasured { parts.append(CatchInsights.cm(record.longestCm) + ", " + T("records.measured")) }
        if record.estimatedCm > 0 { parts.append(T("length.approx", CatchInsights.cm(record.estimatedCm)) + ", " + T("records.estimated")) }
        return parts.joined(separator: ", ")
    }
}
