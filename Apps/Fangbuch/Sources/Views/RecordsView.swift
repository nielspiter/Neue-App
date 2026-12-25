import SwiftUI
import SwiftData
import PhotoCore

/// Rekorde: oben das Lineal von 0 bis 100 cm, darunter liegt je Art der längste eigene Fang im selben Maßstab.
/// Geschätzte Längen sind Umrisse mit „≈“, sie zählen nicht als Rekord. Danach Köder, Monate und Mond, zuletzt die Ziele als Zeilen.
struct RecordsView: View {
    @Environment(BadgeStore.self) private var badges
    @Query(sort: \Catch.date, order: .reverse) private var catches: [Catch]
    let onScan: () -> Void
    /// `true`: im Bereich „Ich“ geöffnet (dort gibt es schon einen Navigationsstapel).
    var embedded = false

    @Environment(\.dynamicTypeSize) private var typeSize

    static let nameWidth: CGFloat = 120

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
                // Das Lineal bleibt beim Rollen oben stehen, damit jeder Fisch abzulesen ist.
                LazyVStack(alignment: .leading, spacing: 0, pinnedViews: .sectionHeaders) {
                    FangTitle(text: T("me.records.short"), subtitle: catches.isEmpty ? nil : T("records.only"), size: 22)
                        .padding(.horizontal, FangStyle.gutter)
                        .padding(.top, 8)
                        .padding(.bottom, 16)
                    if catches.isEmpty {
                        EmptyTape(title: T("records.empty.title"), message: T("records.empty.body"),
                                   actionTitle: T("scan.button"), action: onScan)
                    } else {
                        RecordPanorama(records: records.filter { max($0.longestCm, $0.estimatedCm) > 0 })
                    }
                    VStack(alignment: .leading, spacing: 32) {
                        if !catches.isEmpty {
                            Text(summary)
                                .font(FangStyle.font(15))
                                .foregroundStyle(FangStyle.sub)
                                .fixedSize(horizontal: false, vertical: true)
                            baitSection
                            BiteSection(catches: catches).id("bite")
                        }
                        goalSection
                    }
                    .padding(.horizontal, FangStyle.gutter)
                    .padding(.top, 28)
                }
                .padding(.bottom, FangStyle.dockOverhang + 24)
            }
            .onAppear {
                if ScreenshotSupport.shotFocus == "bite" { proxy.scrollTo("bite", anchor: .top) }
            }
        }
        .fangBackground()
        .navigationTitle(T("me.records.short"))
        .navigationBarTitleDisplayMode(.inline)
        .toolbar(.visible, for: .navigationBar)
        .fangTopBar()
        .toolbar { ToolbarItem(placement: .principal) { Text(verbatim: "") } }
    }

    /// „9 Fänge, 7 Arten, 78 % zurück“
    private var summary: String {
        let share = Int((CatchInsights.releaseShare(catches) * 100).rounded())
        return [T("records.bait.count", catches.count), T("records.species.count", CatchInsights.speciesCount(catches)),
                (T("stats.percent", share) + " " + T("table.released")).glued].joined(separator: ", ")
    }

    // MARK: Ziele und Abzeichen als eine Liste

    private var goalSection: some View {
        let lines = GoalLine.all(catches: catches, unlocked: Set(badges.unlocked.keys))
        return VStack(alignment: .leading, spacing: 0) {
            FangLabel(T("water.goals"), ruled: true)
            ForEach(lines) { line in
                FangStack(alignment: .firstTextBaseline, spacing: 8) {
                    Text(line.title)
                        .font(FangStyle.text(.body))
                        .foregroundStyle(FangStyle.ink)
                        .fixedSize(horizontal: false, vertical: true)
                    Spacer(minLength: 0)
                    Text(line.value)
                        .font(FangStyle.text(.body, bold: true))
                        .foregroundStyle(line.done ? FangStyle.chartreuse : FangStyle.sub)
                        .monospacedDigit()
                }
                .padding(.vertical, 12)
                .overlay(alignment: .bottom) { Rectangle().fill(FangStyle.hairline).frame(height: FangStyle.hair) }
                .accessibilityElement(children: .combine)
            }
        }
    }

    // MARK: Köder als Strichliste

    private var baitSection: some View {
        VStack(alignment: .leading, spacing: 8) {
            FangLabel(T("result.log.bait"), ruled: true)
            ForEach(baits) { stat in
                FangStack(spacing: 10) {
                    Text(stat.bait.title)
                        .font(FangStyle.text(.body))
                        .lineLimit(1)
                        .minimumScaleFactor(0.7)
                        .frame(width: typeSize.isAccessibilitySize ? nil : Self.nameWidth, alignment: .leading)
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
                    .font(FangStyle.text(.subheadline))
                    .foregroundStyle(FangStyle.sub)
                    .fixedSize(horizontal: false, vertical: true)
            }
        }
    }
}

/// Alle Rekorde an einem Lineal: je Art der längste Fang in seiner wahren Länge, Zahl und Name daneben.
struct RecordPanorama: View {
    let records: [SpeciesRecord]
    @Environment(\.dynamicTypeSize) private var typeSize
    @State private var width: CGFloat = 353

    private var sorted: [SpeciesRecord] {
        records.sorted { Self.shown($0).cm > Self.shown($1).cm }
    }

    /// Gezeigt wird der gemessene Rekord; ohne ihn die längste Schätzung als Umriss (reine Logik, getestet).
    nonisolated static func shown(_ record: SpeciesRecord) -> (cm: Double, measured: Bool) {
        record.longestMeasured ? (record.longestCm, true) : (record.estimatedCm, false)
    }

    var body: some View {
        let top = TapeMath.shared(longest: records.map { Self.shown($0).cm }.max() ?? 0)
        Section {
            VStack(alignment: .leading, spacing: 15) {
                ForEach(sorted) { row($0, top: top) }
                if records.contains(where: { !$0.longestMeasured }) {
                    Text(T("records.outline"))
                        .font(FangStyle.font(15))
                        .foregroundStyle(FangStyle.sub)
                        .fixedSize(horizontal: false, vertical: true)
                }
            }
            .frame(maxWidth: .infinity, alignment: .leading)
            .background {
                GeometryReader { geo in
                    Color.clear
                        .onAppear { width = geo.size.width }
                        .onChange(of: geo.size.width) { _, new in width = new }
                }
            }
            .padding(.horizontal, FangStyle.gutter)
            .padding(.top, 14)
        } header: {
            MeasureTape(top: top).background(FangStyle.paper)
        }
    }

    private func row(_ record: SpeciesRecord, top: Double) -> some View {
        let value = Self.shown(record)
        let own = value.measured ? FangPhoto.image(record.cutout) : nil
        let drawn: FishPicture = value.measured ? .drawing(.of(record.species)) : .outline(.of(record.species))
        let fish = FishView(picture: own.map { .cutout($0) } ?? drawn, width: width * CGFloat(TapeMath.position(value.cm, max: top)))
        let words = VStack(alignment: .leading, spacing: 0) {
            Text(CatchTable.lengthText(lengthCm: value.cm, measured: value.measured))
                .font(FangStyle.font(20))
                .monospacedDigit()
                .foregroundStyle(FangStyle.ink)
            Text(record.name).font(FangStyle.font(15)).foregroundStyle(FangStyle.sub)
        }
        let beside = HStack(alignment: .center, spacing: 14) {
            fish
            words.lineLimit(1).fixedSize()
        }
        let below = VStack(alignment: .leading, spacing: 6) {
            fish
            words
        }
        return Group {
            if typeSize.isAccessibilitySize {
                below
            } else {
                // Passt der Name nicht mehr neben den Fisch, steht er darunter.
                ViewThatFits(in: .horizontal) {
                    beside
                    below
                }
            }
        }
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(accessibilityText(record))
    }

    private func accessibilityText(_ record: SpeciesRecord) -> String {
        var parts = [record.name, T("records.bait.count", record.count)]
        if record.longestMeasured { parts.append(CatchInsights.cm(record.longestCm) + ", " + T("records.measured")) }
        if record.estimatedCm > 0 { parts.append(T("length.approx", CatchInsights.cm(record.estimatedCm)) + ", " + T("records.estimated")) }
        return parts.joined(separator: ", ")
    }
}

/// Ziele und Abzeichen in einer Liste: was geschafft ist und was noch fehlt (reine Logik, getestet).
struct GoalLine: Identifiable, Equatable {
    let id: String
    let title: String
    let value: String
    let done: Bool

    /// Ziele der Saison, dazu die Abzeichen ohne eigenes Ziel (zurückgesetzte Fische, eigener Rekord).
    static func all(catches: [Catch], unlocked: Set<String>) -> [GoalLine] {
        var lines = SeasonGoals.goals(catches).map { goal in
            GoalLine(id: goal.id, title: T("goal.\(goal.id)"),
                     value: goal.done ? T("goal.done") : T("goal.progress", min(goal.value, goal.target), goal.target), done: goal.done)
        }
        let released = catches.filter(\.released).count
        lines.append(GoalLine(id: "release", title: T("goal.release"),
                              value: released >= 10 ? T("goal.done") : T("goal.progress", released, 10), done: released >= 10))
        let record = unlocked.contains("record")
        lines.append(GoalLine(id: "record", title: T("goal.record"), value: record ? T("goal.done") : T("goal.open"), done: record))
        return lines
    }
}
