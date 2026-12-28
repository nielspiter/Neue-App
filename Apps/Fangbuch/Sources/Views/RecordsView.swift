import SwiftUI
import SwiftData
import PhotoCore

/// Rekorde: Je Art liegt der längste eigene Fang am selben Lineal, das beim Rollen oben stehen bleibt.
/// Geschätzte Längen sind Umrisse mit ihrer Spanne, sie zählen nicht als Rekord. Danach Köder, Monate und Mond, zuletzt die Ziele als Zeilen.
struct RecordsView: View {
    @Environment(BadgeStore.self) private var badges
    @Query(sort: \Catch.date, order: .reverse) private var catches: [Catch]
    let onScan: () -> Void

    @Environment(\.dynamicTypeSize) private var typeSize

    static let nameWidth: CGFloat = 120

    private var records: [SpeciesRecord] { CatchInsights.records(catches) }
    private var baits: [BaitStat] { CatchInsights.baitStats(catches) }

    var body: some View {
        ScrollViewReader { proxy in
            ScrollView {
                LazyVStack(alignment: .leading, spacing: 0, pinnedViews: [.sectionHeaders]) {
                    if !catches.isEmpty, typeSize.isAccessibilitySize {
                        only.padding(.horizontal, FangStyle.gutter).padding(.bottom, 14)
                    }
                    if catches.isEmpty {
                        EmptyTape(title: T("records.empty.title"), message: T("records.empty.body"),
                                   actionTitle: T("scan.button"), action: onScan)
                            .padding(.top, 28)
                    } else {
                        RecordShelves(records: records.filter { max($0.longestCm, $0.estimatedCm) > 0 })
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
                .padding(.bottom, 24)
            }
            .onAppear {
                if ScreenshotSupport.shotFocus == "bite" { proxy.scrollTo("bite", anchor: .top) }
            }
        }
        .fangBackground()
        .fangSubpage(T("me.records.short"), size: 28) {
            // Bei großer Schrift steht es im Inhalt, der Kopf hätte dafür keinen Platz.
            if !catches.isEmpty, !typeSize.isAccessibilitySize { only }
        }
    }

    /// „Nur selbst gemessen“
    private var only: some View {
        Text(T("records.only"))
            .font(FangStyle.font(15))
            .foregroundStyle(FangStyle.sub)
            .multilineTextAlignment(.trailing)
            .lineLimit(2)
            .minimumScaleFactor(0.8)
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
                        .foregroundStyle(line.done ? FangStyle.ink : FangStyle.sub)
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
            let best = CatchInsights.bestBaits(catches).map(\.title)
            if !best.isEmpty, baits.count > 1 {
                Text(T(best.count == 1 ? "records.bait.insight" : "records.bait.tie", best.joined(separator: ", ")))
                    .font(FangStyle.text(.subheadline))
                    .foregroundStyle(FangStyle.sub)
                    .fixedSize(horizontal: false, vertical: true)
            }
        }
    }
}

/// Alle Rekorde an einem liegenden Lineal: je Art der längste Fang in seiner wahren Länge, darunter Name, Tag und Zahl.
/// Ohne Fotos: Sie rückten nur einzelne Namen ein; das eigene Foto steht am Fang.
/// Ein Abschnitt der rollenden Liste; das Lineal ist sein Kopf und bleibt oben stehen.
struct RecordShelves: View {
    let records: [SpeciesRecord]
    @Environment(\.dynamicTypeSize) private var typeSize
    @State private var width: CGFloat = 393

    private var sorted: [SpeciesRecord] {
        records.sorted { (Self.shown($0).best ?? 0) > (Self.shown($1).best ?? 0) }
    }

    /// Gezeigt wird der gemessene Rekord; ohne ihn der längste andere Fang mit seiner Herkunft (reine Logik, getestet).
    nonisolated static func shown(_ record: SpeciesRecord) -> LengthInfo {
        record.longestMeasured ? .measured(record.longestCm) : record.estimate
    }

    /// Am Lineal liegt die Zeichnung der Art; was nicht als Rekord zählt, ist ein grauer Schatten (reine Logik, getestet).
    nonisolated static func picture(_ record: SpeciesRecord) -> FishPicture {
        record.longestMeasured ? .drawing(.of(record.species)) : .outline(.of(record.species))
    }

    var body: some View {
        let sorted = self.sorted
        let end = HangMath.shelfTop(sorted.first.flatMap { Self.shown($0).best } ?? 0)
        let scale = max(width - FangStyle.gutter * 2, 1) / CGFloat(end)
        Section {
            ForEach(sorted, id: \.key) { record in
                row(record, scale: scale, end: end)
                    .padding(.top, record.key == sorted.first?.key ? 14 : 44)
            }
            if records.contains(where: { !$0.longestMeasured }) {
                Text(T("records.outline"))
                    .font(FangStyle.font(15))
                    .foregroundStyle(FangStyle.sub)
                    .fixedSize(horizontal: false, vertical: true)
                    .padding(.horizontal, FangStyle.gutter)
                    .padding(.top, 24)
            }
        } header: {
            LyingScale(top: end, scale: scale, step: 20, ticks: 5)
                .readsWidth($width)
                .background(FangStyle.paper)
        }
    }

    private func row(_ record: SpeciesRecord, scale: CGFloat, end: Double) -> some View {
        let info = Self.shown(record)
        let picture = Self.picture(record)
        let long = max(CGFloat(info.best ?? 0) * scale, 1)
        let large = typeSize.isAccessibilitySize
        return VStack(alignment: .leading, spacing: 6) {
            FishImage(picture: picture)
                .frame(width: long, height: long * picture.ratio)
                .background(alignment: .leading) { guides(scale: scale, end: end) }
            FangStack(alignment: .center, spacing: 12) {
                VStack(alignment: .leading, spacing: 0) {
                    Text(record.name)
                        .font(FangStyle.font(17, .semibold))
                        .foregroundStyle(FangStyle.ink)
                        .wholeWords(record.name)
                    Text(record.longestMeasured ? CatchTable.dayText(record.longestDate, calendar: record.clock) : T("records.none"))
                        .font(FangStyle.font(15))
                        .foregroundStyle(FangStyle.sub)
                        .fixedSize(horizontal: false, vertical: true)
                }
                if !large { Spacer(minLength: 0) }
                BigNumber(number: LengthLabel(info).number, unit: T("table.cm"), size: 34).layoutPriority(1)
            }
        }
        .padding(.horizontal, FangStyle.gutter)
        .frame(maxWidth: .infinity, alignment: .leading)
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(accessibilityText(record))
    }

    /// Das Lineal reicht als feine Linien bei 20, 40, 60 … hinter jeden Fisch.
    private func guides(scale: CGFloat, end: Double) -> some View {
        ZStack(alignment: .leading) {
            ForEach(Array(stride(from: 20.0, to: end, by: 20)), id: \.self) { cm in
                Rectangle().fill(FangStyle.hairline).frame(width: 1).offset(x: CGFloat(cm) * scale - 0.5)
            }
        }
        .frame(width: CGFloat(end) * scale, alignment: .leading)
        .padding(.vertical, -4)
        .accessibilityHidden(true)
    }

    private func accessibilityText(_ record: SpeciesRecord) -> String {
        var parts = [record.name, T("records.bait.count", record.count)]
        if record.longestMeasured { parts.append(CatchInsights.cm(record.longestCm) + ", " + T("records.measured")) }
        if record.estimatedCm > 0 {
            parts.append(LengthLabel(record.estimate).text + ", " + LengthLabel(record.estimate).word + ", " + T("records.none"))
        }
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
