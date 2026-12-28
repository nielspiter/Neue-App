import SwiftUI
import SwiftData
import PhotoCore

/// Verlauf: alle Körperlinien hintereinander über die volle Breite, die gewählte kräftig; antippen auf der Zeitachse wechselt das Foto. Dazu Körperfett, Muskeln, Gewicht und Maßband,
/// alle Fotos als Liste, der 12-Wochen-Plan und die Abzeichen.
struct ProgressScreen: View {
    enum Metric: String, CaseIterable, Identifiable {
        case shoulders, waistLine, bodyFat, level, weight, waistTape
        var id: String { rawValue }

        /// Aus der Körperlinie gemessen.
        var part: LineGap.Part? {
            switch self {
            case .shoulders: return .shoulders
            case .waistLine: return .waist
            default: return nil
            }
        }
    }

    @Environment(\.dynamicTypeSize) private var typeSize
    @Environment(PlanStore.self) private var planStore
    @Environment(BadgeStore.self) private var badges
    @Query(sort: \CheckIn.date) private var checkIns: [CheckIn]
    @Query(sort: \Workout.date) private var workouts: [Workout]
    @Query(sort: \BodyMeasure.date) private var measures: [BodyMeasure]

    let now: Date
    let onCheckIn: () -> Void

    @State private var metric: Metric?
    @State private var region = BodyRegion.shoulders
    @State private var showMeasure = false
    @State private var showImport = ScreenshotSupport.opensImport
    @State private var path: [UUID] = []
    @State private var showsAllBadges = false
    /// Angetipptes Foto auf der Zeitachse; `nil` = das neueste.
    @State private var picked: Int?

    private var plan: BodyPlan? { planStore.plan }
    private var isLarge: Bool { typeSize.isAccessibilitySize }
    /// „Zahlen ausblenden“: kein Körperfett, kein Gewicht, kein Maß.
    private var hidesNumbers: Bool { plan?.hidesNumbers == true || care != nil }
    private var care: Care? { Care.needed(plan: plan, checkIns: checkIns) }
    /// Bei einem Schutzhinweis nur die Linien: keine Stufen, keine Werte.
    private var metrics: [Metric] { care != nil ? [.shoulders] : hidesNumbers ? [.shoulders, .level] : Metric.allCases }
    private var current: Metric {
        if let metric, metrics.contains(metric) { return metric }
        if checkIns.isEmpty, !hidesNumbers { return .weight }
        return .shoulders
    }

    var body: some View {
        let lines = HistoryLines(checkIns, comparesNothing: care != nil)
        return NavigationStack(path: $path) {
            GeometryReader { geo in
                FormPage(title: headline(lines), fold: checkIns.isEmpty && !isLarge ? geo.size.height : nil) {
                    if let care { CareNote(text: care.text).foldGap(16) }
                    if checkIns.isEmpty, measures.isEmpty {
                        empty
                    } else {
                        history(lines)
                        if !checkIns.isEmpty { list }
                    }
                    if isLarge { measureButton }
                    photosBlock
                    if let plan { planBlock(plan) }
                    badgeBlock(lines)
                }
            }
            .safeAreaInset(edge: .bottom, spacing: 0) {
                if !isLarge {
                    measureButton.padding(.horizontal, FormLayout.margin).padding(.vertical, 12).background(Ink.ground).softEdge()
                }
            }
            .toolbar(.hidden, for: .navigationBar)
            .navigationDestination(for: UUID.self) { id in
                if let checkIn = checkIns.first(where: { $0.id == id }) { CheckInDetailView(checkIn: checkIn) }
            }
            .sheet(isPresented: $showMeasure) { MeasureSheet() }
            .sheet(isPresented: $showImport) { ImportPhotosView() }
            .task(id: checkIns.count) {
                if ScreenshotSupport.opensDetail, path.isEmpty, let last = checkIns.last { path = [last.id] }
            }
        }
    }

    /// Eine Zahl steht nur bei den Schultern in der Überschrift, nie bei Taille, Gewicht oder Körperfett.
    private func headline(_ lines: HistoryLines) -> String {
        guard current == .shoulders, !hidesNumbers, let change = lines.latest?.shoulders else { return T("hist.title") }
        if ScreenshotSupport.showsExamples { return change.exampleSentence(numbered: true) }
        if change.isOpen { return T("hist.title") }
        if change.isSame { return T("hist.shoulders.same") }
        return change.percent > 0 ? T("hist.shoulders.wider", change.percent) : T("hist.shoulders.narrower", -change.percent)
    }

    @ViewBuilder
    private var measureButton: some View {
        if !hidesNumbers {
            Button(T("measure.open")) { showMeasure = true }.buttonStyle(.formSoft)
        }
    }

    // MARK: Leer

    @ViewBuilder
    private var empty: some View {
        GeometryReader { geo in
            TemplateFigure(place: FigurePlace(height: 620, axisX: geo.size.width / 2, crownY: -40))
        }
        .frame(height: 230)
        .fadesOut(top: 20, bottom: 60)
        Text(T("progress.empty")).font(.body).foregroundStyle(Ink.sub).fixedSize(horizontal: false, vertical: true).foldGap(16)
        Button(T("home.photo.take"), action: onCheckIn).buttonStyle(.formMain).foldGap(16)
    }

    // MARK: Zeitachse

    private func title(_ metric: Metric) -> String {
        switch metric {
        case .shoulders: return T("measure.shoulders")
        case .waistLine: return T("measure.waist")
        case .bodyFat: return T("progress.metric.bf")
        case .level: return T("progress.metric.level")
        case .weight: return T("measure.weight")
        case .waistTape: return T("measure.waist.tape")
        }
    }

    private func entries(_ lines: HistoryLines) -> [HistoryChart.Entry] {
        switch current {
        case .shoulders: return lines.entries(.shoulders, hidesNumbers: hidesNumbers)
        case .waistLine: return lines.entries(.waist, hidesNumbers: hidesNumbers)
        case .bodyFat:
            return checkIns.filter { $0.bfHigh > 0 }.map { checkIn in
                let shown = checkIn.bodyFat.shown
                return HistoryChart.Entry(date: checkIn.date, label: shown.text, mark: .range(shown.low, shown.high))
            }
        case .level:
            return checkIns.compactMap { checkIn in
                checkIn.score(for: region.rawValue).map { score in
                    let level = RegionLevel(score: score)
                    return HistoryChart.Entry(date: checkIn.date, label: level.title, mark: .point(Double(level.rawValue)))
                }
            }
        case .weight:
            return CheckInMath.weights(checkIns: checkIns, measures: measures).map { entry in
                HistoryChart.Entry(date: entry.date, label: entry.kg.oneDecimal + "\u{00A0}kg", mark: .point(entry.kg))
            }
        case .waistTape:
            return measures.filter { $0.waistCm > 0 }.map { entry in
                HistoryChart.Entry(date: entry.date, label: entry.waistCm.oneDecimal + "\u{00A0}cm", mark: .point(entry.waistCm))
            }
        }
    }

    @ViewBuilder
    private func history(_ lines: HistoryLines) -> some View {
        let shown = entries(lines)
        if shown.isEmpty {
            Text(emptyText).font(.body).foregroundStyle(Ink.sub).fixedSize(horizontal: false, vertical: true)
        } else {
            VStack(spacing: 0) {
                if let part = current.part, let index = shownIndex(shown) {
                    HistoryFigure(lines: lines.lines, selected: index, part: part)
                }
                HistoryChart(entries: shown, axis: axis(shown), domain: current == .level ? 0.6...3.4 : nil,
                             isAxisOnly: current.part != nil, selected: current.part == nil ? nil : shownIndex(shown)) { picked = $0 }
            }
            .padding(.horizontal, -FormLayout.margin)
            .id("\(current.rawValue)\(region.rawValue)")
        }
        controls.foldGap(16)
        if !hidesNumbers, current.part != nil, let picked = shownIndex(shown), lines.lines[picked].story?.comparison?.isOpen == true {
            Text(T("measure.waiting")).font(.footnote).foregroundStyle(Ink.sub).fixedSize(horizontal: false, vertical: true).foldGap(12)
        }
        if let caption, !shown.isEmpty {
            Text(caption).font(.footnote).foregroundStyle(Ink.sub).fixedSize(horizontal: false, vertical: true).foldGap(12)
        }
    }

    /// Foto, dessen Linie groß steht: das angetippte, sonst das neueste mit brauchbarer Linie.
    private func shownIndex(_ entries: [HistoryChart.Entry]) -> Int? {
        if let picked, entries.indices.contains(picked), entries[picked].hasLine { return picked }
        return entries.lastIndex { $0.hasLine }
    }

    private func axis(_ entries: [HistoryChart.Entry]) -> HistoryAxis {
        // Gewicht und Maßband haben keine Foto-Termine.
        let hasDates = current != .weight && current != .waistTape
        return HistoryAxis(entries: entries.map(\.date), checkIns: hasDates ? checkIns.map(\.date) : [], plan: plan, now: now)
    }

    @ViewBuilder
    private var controls: some View {
        ViewThatFits(in: .horizontal) {
            HStack(spacing: 10) {
                metricMenu
                if current == .level { regionMenu }
                Spacer(minLength: 8)
                VStack(alignment: .trailing, spacing: 2) {
                    weekText
                    ExampleValuesNote()
                }
                .lineLimit(1)
            }
            VStack(alignment: .leading, spacing: 8) {
                metricMenu
                if current == .level { regionMenu }
                weekText
                ExampleValuesNote()
            }
        }
    }

    @ViewBuilder
    private var weekText: some View {
        if let plan, !plan.isOver(now: now) {
            Text(T("week.of", min(plan.week(now: now), BodyPlan.blockWeeks), BodyPlan.blockWeeks)).font(.subheadline).foregroundStyle(Ink.sub)
        }
    }

    private var metricMenu: some View {
        Menu {
            Picker(T("progress.metric"), selection: Binding(get: { current }, set: { metric = $0 })) {
                ForEach(metrics) { Text(title($0)).tag($0) }
            }
        } label: {
            menuLabel(title(current))
        }
        .accessibilityLabel(T("progress.metric") + ": " + title(current))
    }

    private var regionMenu: some View {
        Menu {
            Picker(T("progress.region"), selection: $region) {
                ForEach(BodyRegion.allCases, id: \.self) { Text($0.title).tag($0) }
            }
        } label: {
            menuLabel(region.title)
        }
        .accessibilityLabel(T("progress.region") + ": " + region.title)
    }

    private func menuLabel(_ text: String) -> some View {
        HStack(spacing: 6) {
            Text(text).lineLimit(1).minimumScaleFactor(0.7)
            Image(systemName: "chevron.down").font(.system(size: 12, weight: .bold))
        }
        .font(.subheadline.weight(.semibold))
        .foregroundStyle(Ink.text)
        .padding(.horizontal, 16)
        .frame(minHeight: 44)
        .background(Ink.soft, in: Capsule())
    }

    private var emptyText: String {
        switch current {
        case .shoulders, .waistLine: return T("progress.empty")
        case .bodyFat, .level: return T("progress.empty.ai")
        case .weight, .waistTape: return T("progress.empty.measure")
        }
    }

    private var caption: String? {
        switch current {
        case .shoulders: return nil
        case .waistLine: return T("measure.note")
        case .bodyFat: return T("progress.caption.bf")
        case .level: return T("progress.caption.level")
        case .weight, .waistTape: return T("progress.caption.measure")
        }
    }

    // MARK: Alle Fotos

    private var list: some View {
        ForEach(checkIns.reversed()) { checkIn in
            VStack(alignment: .leading, spacing: 0) {
                NavigationLink(value: checkIn.id) { CheckInRow(checkIn: checkIn, hideNumbers: hidesNumbers, now: now) }
                    .buttonStyle(.plain)
                Hairline()
            }
            .foldGap(checkIn.id == checkIns.last?.id ? 20 : 0)
        }
    }

    private var photosBlock: some View {
        VStack(alignment: .leading, spacing: 2) {
            Button(T("import.open")) { showImport = true }.buttonStyle(.formText)
            Text(T("import.open.d")).font(.footnote).foregroundStyle(Ink.sub)
            Text(T("compare.private")).font(.footnote).foregroundStyle(Ink.sub).padding(.top, 10)
        }
        .fixedSize(horizontal: false, vertical: true)
    }

    // MARK: Plan

    private func planBlock(_ plan: BodyPlan) -> some View {
        let done = plan.doneDates(checkIns: checkIns.map(\.date))
        let open = zip(plan.checkInDates, done).first { !$0.1 }?.0
        let isOver = plan.isOver(now: now)
        return VStack(alignment: .leading, spacing: 12) {
            FormHeading(T("progress.plan"), trailing: isOver ? nil : T("week.of", min(plan.week(now: now), BodyPlan.blockWeeks), BodyPlan.blockWeeks))
            WeekTape(plan: plan, done: done, now: now, showsDates: true)
            Text(isOver ? T("plan.over") : nextText(open)).font(.body).foregroundStyle(Ink.text).fixedSize(horizontal: false, vertical: true)
            if isOver {
                Button(T("plan.again")) { planStore.startNextBlock(now: now) }.buttonStyle(.formText)
            }
        }
    }

    private func nextText(_ open: Date?) -> String {
        guard let open else { return T("progress.plan.done") }
        return open <= now ? T("progress.plan.due") : T("progress.plan.next", open.weekdayDay)
    }

    // MARK: Abzeichen

    private func badgeBlock(_ lines: HistoryLines) -> some View {
        let all = AppRecipe.badges
        let open = all.filter { badges.unlocked[$0.id] == nil }
        // Erreichte und das nächste offene; der Rest auf Wunsch.
        let shown = showsAllBadges ? all : all.filter { badges.unlocked[$0.id] != nil || $0.id == open.first?.id }
        return VStack(alignment: .leading, spacing: 0) {
            FormHeading(T("progress.badges"), trailing: T("progress.badges.count", badges.unlocked.count, all.count)).padding(.bottom, 8)
            ForEach(shown) { badge in
                Hairline()
                badgeRow(badge, sign: sign(badge.id, lines))
            }
            if shown.count < all.count {
                Hairline()
                Button(T("progress.badges.all")) { withAnimation { showsAllBadges = true } }.buttonStyle(.formText)
            }
        }
    }

    /// Zeichen vor dem Abzeichen: die eigene Linie oder ein Maßband mit dem Stand.
    private func sign(_ id: String, _ lines: HistoryLines) -> BadgeSign.Kind {
        let isDone = badges.unlocked[id] != nil
        func tape(_ done: Int, _ goal: Int) -> BadgeSign.Kind { .tape(done: isDone ? goal : min(max(done, 0), goal), goal: goal) }
        let goal = max(plan?.trainingDays ?? 1, 1)
        switch id {
        case "first_checkin":
            if isDone, let start = lines.lines.first(where: { $0.isStart })?.story { return .figure(start.newest) }
            return tape(checkIns.count, 1)
        case "compare_ready":
            // Das erste Foto mit Startbild, dessen Datum daneben steht, nicht das neueste: So sagen Bild, Datum und Zeitachse dasselbe.
            if isDone, let story = firstCompared.flatMap({ lines.lines[$0].story }) { return .shoulder(story) }
            return tape(checkIns.count, 2)
        case "checkins_4": return tape(checkIns.count, 4)
        case "workouts_10": return tape(workouts.count, 10)
        case "workouts_50": return tape(workouts.count, 50)
        case "week_goal": return tape(workouts.inWeek(of: now).count, goal)
        case "block_done": return tape((plan?.week(now: now) ?? 1) - 1, BodyPlan.blockWeeks)
        default: return tape(0, 1)
        }
    }

    /// Erstes Foto, das sich mit einem älteren vergleichen lässt.
    private var firstCompared: Int? {
        let series = PhotoSeries(checkIns)
        return checkIns.indices.first { series.reference(for: $0) != nil }
    }

    /// Bei den Foto-Abzeichen zählt der Tag des Fotos, auch wenn es erst später eingelesen wurde.
    private func reachedDate(_ id: String) -> Date? {
        guard let unlocked = badges.unlocked[id] else { return nil }
        switch id {
        case "first_checkin": return checkIns.first?.date ?? unlocked
        case "compare_ready": return firstCompared.map { checkIns[$0].date } ?? unlocked
        default: return unlocked
        }
    }

    @ViewBuilder
    private func badgeRow(_ badge: Badge, sign: BadgeSign.Kind) -> some View {
        let date = reachedDate(badge.id)
        let state: String = date?.shortDay ?? sign.progress ?? ""
        Group {
            if isLarge {
                VStack(alignment: .leading, spacing: 4) {
                    badgeText(badge, isOpen: date == nil)
                    if !state.isEmpty { Text(state).font(.subheadline).foregroundStyle(Ink.text) }
                }
                .frame(maxWidth: .infinity, alignment: .leading)
            } else {
                HStack(spacing: 16) {
                    BadgeSign(kind: sign)
                    badgeText(badge, isOpen: date == nil)
                    Spacer(minLength: 8)
                    Text(state).font(.subheadline.weight(date == nil ? .regular : .semibold)).foregroundStyle(Ink.text).lineLimit(1).fixedSize()
                }
            }
        }
        .padding(.vertical, 10)
        .accessibilityElement(children: .combine)
        .accessibilityValue(date == nil ? T("badge.open") : "")
    }

    /// Was zu tun ist, steht nur bei offenen Abzeichen; bei erreichten genügt das Datum.
    private func badgeText(_ badge: Badge, isOpen: Bool) -> some View {
        VStack(alignment: .leading, spacing: 2) {
            Text(badge.title).font(.body.weight(.medium)).foregroundStyle(Ink.text)
            if isOpen { Text(T("badge.goal", badge.detail)).font(.subheadline).foregroundStyle(Ink.sub) }
        }
        .fixedSize(horizontal: false, vertical: true)
    }
}

/// Kleines Zeichen vor einem Abzeichen. Es zeigt etwas: die Linie vom ersten Foto, den Spalt an der Schulter oder den Stand bis zum Ziel.
struct BadgeSign: View {
    enum Kind {
        case figure([CGPoint])
        case shoulder(LineStory)
        case tape(done: Int, goal: Int)

        /// „3 von 4“; bei einem einzigen Schritt sagt eine Zahl nichts.
        var progress: String? {
            guard case .tape(let done, let goal) = self, goal > 1 else { return nil }
            return T("progress.badges.count", done, goal)
        }
    }

    let kind: Kind
    private static let side: CGFloat = 56

    var body: some View {
        drawing
            .frame(width: Self.side, height: Self.side)
            .mask { edge }
            .accessibilityHidden(true)
    }

    /// Ausschnitte laufen weich aus, wo die Figur weitergeht. Das Maßband steht ganz da.
    @ViewBuilder
    private var edge: some View {
        switch kind {
        case .figure:
            Rectangle().fadesOut(bottom: 18)
        case .shoulder:
            LinearGradient(stops: [.init(color: .clear, location: 0), .init(color: .black, location: 0.3)], startPoint: .leading, endPoint: .trailing)
                .fadesOut(top: 10, bottom: 18)
        case .tape:
            Rectangle()
        }
    }

    @ViewBuilder
    private var drawing: some View {
        switch kind {
        case .figure(let points):
            // Kopf bis Hüfte mit beiden Armen: Nichts stößt an den Rand.
            GapFigure(newest: points, place: FigurePlace(height: 124, axisX: 28, crownY: 3), lineWidth: 1.6)
        case .shoulder(let story):
            // Nah an der Schulter, sonst wäre der Spalt nicht zu sehen.
            GapFigure(first: story.first, newest: story.newest, sides: story.sides, showsFirst: true,
                      place: FigurePlace(height: 560, axisX: -36, crownY: -82), lineWidth: 2, oldWidth: 1.2)
        case .tape(let done, let goal):
            tape(done: done, goal: goal)
        }
    }

    /// Höchstens zehn Marken, damit sie einzeln zu sehen sind.
    private func tape(done: Int, goal: Int) -> some View {
        let count = min(max(goal, 1), 10)
        let share: CGFloat = CGFloat(done) / CGFloat(max(goal, 1))
        return ZStack {
            marks(from: 0, to: count, of: count).stroke(Ink.lineOld, style: StrokeStyle(lineWidth: 1.2, lineCap: .round))
            base(1).stroke(Ink.lineOld, lineWidth: 1.2)
            if done > 0 {
                marks(from: 0, to: Int(share * CGFloat(count)), of: count).stroke(Ink.text, style: StrokeStyle(lineWidth: 2.2, lineCap: .round))
                base(share).stroke(Ink.text, lineWidth: 2.2)
            }
        }
    }

    private func base(_ share: CGFloat) -> Path {
        var path = Path()
        path.move(to: CGPoint(x: 3, y: 38))
        path.addLine(to: CGPoint(x: 3 + 50 * share, y: 38))
        return path
    }

    private func marks(from first: Int, to last: Int, of count: Int) -> Path {
        var path = Path()
        for index in first...max(last, first) {
            let x: CGFloat = 3 + 50 * CGFloat(index) / CGFloat(count)
            path.move(to: CGPoint(x: x, y: 38))
            path.addLine(to: CGPoint(x: x, y: index == 0 || index == count ? 20 : 28))
        }
        return path
    }
}

/// Alle Körperlinien, jede im Vergleich zu ihrem Startbild (`PhotoSeries`).
struct HistoryLines {
    struct Line {
        let date: Date
        /// `nil` = keine brauchbare Linie auf diesem Foto.
        let story: LineStory?
        /// Startbild: taugt zum Vergleichen, und es gibt kein älteres, das dazu passt.
        let isStart: Bool
    }

    let lines: [Line]

    /// - Parameter checkIns: ältester zuerst.
    ///   - comparesNothing: Schutzhinweis, nur Linien ohne Vergleich.
    init(_ checkIns: [CheckIn], comparesNothing: Bool = false) {
        let series = PhotoSeries(checkIns)
        let references = checkIns.indices.map { series.reference(for: $0) }
        let first = series.photos.firstIndex { $0.isUsable }
        lines = checkIns.indices.map { index in
            // Startbild ist das erste brauchbare Foto und jedes ohne älteres passendes, mit dem ein späteres verglichen wird.
            let isStart = references[index] == nil && (index == first || references.contains(index))
            guard !series.photos[index].isCutOff, let story = LineStory(series, at: index) else {
                return Line(date: checkIns[index].date, story: nil, isStart: false)
            }
            return Line(date: checkIns[index].date, story: comparesNothing || isStart ? story.lineOnly : story, isStart: isStart)
        }
    }

    /// Neueste Linie gegen die erste; `nil`, solange es nur eine gibt oder die Aufnahmen nicht zusammenpassen.
    var latest: OutlineComparison? { lines.last { $0.story != nil }?.story?.comparison }

    func entries(_ part: LineGap.Part, hidesNumbers: Bool) -> [HistoryChart.Entry] {
        lines.map { line in
            guard let story = line.story else { return HistoryChart.Entry(date: line.date, label: "–", mark: .none) }
            let direction = part == .shoulders ? story.sides.shoulders : story.sides.waist
            let change = part == .shoulders ? story.comparison?.shoulders : story.comparison?.waist
            let label: String
            if line.isStart { label = T("hist.start") } else if hidesNumbers { label = "" } else { label = change?.text ?? "–" }
            return HistoryChart.Entry(date: line.date, label: label, mark: .edge(direction, new: story.newest, old: story.first),
                                      change: hidesNumbers ? .same : direction)
        }
    }
}

/// Alle Aufnahmen genau übereinander über die volle Breite: die älteste hinten, die neueste vorn, die gewählte kräftig mit ihrem Spalt zum Start.
/// Nichts ist versetzt: Gestaffelte Linien sähen aus wie hängende Schultern.
struct HistoryFigure: View {
    let lines: [HistoryLines.Line]
    /// Nummer der gewählten Aufnahme in `lines`.
    let selected: Int
    let part: LineGap.Part

    private static let limit = 8
    private static let baseHeight: CGFloat = 240

    var body: some View {
        let shown = Self.shown(lines, selected: selected)
        return GeometryReader { geo in
            ZStack {
                ForEach(shown, id: \.self) { index in
                    if let story = lines[index].story { layer(story, isSelected: index == selected, place: place(geo.size.width)) }
                }
                if shown.contains(selected), let story = lines[selected].story {
                    GapFigure(first: story.first, newest: story.newest, sides: sides(story), place: place(geo.size.width),
                              lineWidth: 3, oldWidth: 1.4, fillsBody: false)
                }
            }
        }
        .frame(height: Self.baseHeight)
        .fadesOut(top: 20, bottom: 60)
    }

    /// Eine Aufnahme als Fläche mit blasser Kante; die Kante der gewählten zeichnet die oberste Ebene.
    private func layer(_ story: LineStory, isSelected: Bool, place: FigurePlace) -> some View {
        GapFigure(newest: story.newest, place: place, lineWidth: 1.6, lineColor: isSelected ? .clear : Ink.lineOld)
    }

    /// Aufnahmen, die zum Start passen, höchstens acht: Start, neueste und gewählte immer. Passt die gewählte selbst nicht, steht sie allein da.
    static func shown(_ lines: [HistoryLines.Line], selected: Int) -> [Int] {
        let fitting = lines.indices.filter { index in
            guard let story = lines[index].story else { return false }
            return lines[index].isStart || !story.first.isEmpty
        }
        guard fitting.contains(selected) else { return [selected] }
        guard fitting.count > limit else { return fitting }
        let gap = Double(fitting.count - 1) / Double(limit - 2)
        var kept = Set((0..<(limit - 1)).map { fitting[Int((Double($0) * gap).rounded())] })
        kept.insert(selected)
        return kept.sorted()
    }

    private func sides(_ story: LineStory) -> LineGap.Sides {
        part == .shoulders ? LineGap.Sides(shoulders: story.sides.shoulders) : LineGap.Sides(waist: story.sides.waist)
    }

    /// So groß, dass die Schultern von Rand zu Rand reichen.
    private func place(_ width: CGFloat) -> FigurePlace {
        let height: CGFloat = min(width, 440) / 0.31
        let top: CGFloat = part == .shoulders ? 0.118 : 0.27
        return FigurePlace(height: height, axisX: width / 2, crownY: -top * height)
    }
}

/// Zeitachse mit echten Abständen: ausgelassene Termine bleiben als offener Kreis stehen, der nächste ist schon eingetragen.
struct HistoryChart: View {
    enum Mark {
        /// Körperlinie, steht groß über der Achse; `old` leer = ohne Vergleich.
        case edge(LineGap.Direction, new: [CGPoint], old: [CGPoint])
        case range(Double, Double)
        case point(Double)
        case none
    }

    struct Entry {
        let date: Date
        let label: String
        let mark: Mark
        /// Messbar verändert: Der Wert steht halbfett, „breiter“ dazu in Blau.
        var change = LineGap.Direction.same

        var hasLine: Bool {
            if case .edge = mark { return true }
            return false
        }
    }

    let entries: [Entry]
    let axis: HistoryAxis
    /// Fester Wertebereich; `nil` = aus den Einträgen.
    var domain: ClosedRange<Double>?
    /// Körperlinien stehen in `HistoryFigure`; hier bleibt dann nur die Achse.
    var isAxisOnly = false
    /// Foto, dessen Linie gerade groß darüber steht.
    var selected: Int?
    let onSelect: (Int) -> Void

    private var axisY: CGFloat { isAxisOnly ? 14 : 292 }
    private var height: CGFloat { axisY + 56 }
    /// Oberer Rand der Balken und Punkte.
    private static let topY: CGFloat = 38

    var body: some View {
        GeometryReader { geo in
            ScrollView(.horizontal, showsIndicators: false) {
                ZStack(alignment: .topLeading) {
                    drawing
                    Path { path in
                        path.move(to: CGPoint(x: FormLayout.margin, y: axisY))
                        path.addLine(to: CGPoint(x: max(axis.width, geo.size.width) - FormLayout.margin, y: axisY))
                    }
                    .stroke(Ink.hair, lineWidth: 1.5)
                    ForEach(axis.stops) { stop in
                        dot(stop).position(x: stop.x, y: axisY)
                        if stop.isLabelled {
                            // Bei Fotos liest der Knopf darüber Datum und Wert vor.
                            label(stop).accessibilityHidden(isAxisOnly && isPhoto(stop)).position(x: stop.x, y: axisY + 32)
                        }
                    }
                    if isAxisOnly {
                        ForEach(axis.stops) { stop in pick(stop) }
                    }
                }
                .frame(width: max(axis.width, geo.size.width), height: height, alignment: .topLeading)
            }
            .defaultScrollAnchor(.trailing)
        }
        .frame(height: height)
        .dynamicTypeSize(...DynamicTypeSize.xLarge)
        .accessibilityElement(children: .contain)
    }

    // MARK: Punkte und Daten

    private func isPhoto(_ stop: HistoryAxis.Stop) -> Bool {
        if case .entry = stop.kind { return true }
        return false
    }

    @ViewBuilder
    private func dot(_ stop: HistoryAxis.Stop) -> some View {
        switch stop.kind {
        case .entry(let index):
            Circle().fill(Ink.text).frame(width: index == selected ? 16 : 9, height: index == selected ? 16 : 9)
        case .missed:
            Circle().strokeBorder(Ink.lineOld, lineWidth: 1.6).background(Ink.ground, in: Circle()).frame(width: 9.6, height: 9.6)
        case .planned:
            Circle().strokeBorder(Ink.text, lineWidth: 1.8).background(Ink.ground, in: Circle()).frame(width: 9.8, height: 9.8)
        }
    }

    /// Unsichtbarer Knopf über Punkt und Datum: zeigt die Linie dieses Fotos.
    @ViewBuilder
    private func pick(_ stop: HistoryAxis.Stop) -> some View {
        if case .entry(let index) = stop.kind, entries.indices.contains(index) {
            Button { onSelect(index) } label: {
                Color.clear.frame(width: 60, height: height).contentShape(Rectangle())
            }
            .buttonStyle(.plain)
            .disabled(!entries[index].hasLine)
            .position(x: stop.x, y: height / 2)
            .accessibilityLabel(stop.date.fullDay + ", " + entries[index].label)
            .accessibilityAddTraits(index == selected ? .isSelected : [])
        }
    }

    private func value(_ stop: HistoryAxis.Stop) -> String {
        switch stop.kind {
        case .entry(let index): return entries.indices.contains(index) ? entries[index].label : ""
        case .missed: return T("hist.missed")
        case .planned: return T("hist.planned")
        }
    }

    private func change(_ stop: HistoryAxis.Stop) -> LineGap.Direction {
        if case .entry(let index) = stop.kind, entries.indices.contains(index) { return entries[index].change }
        return .same
    }

    private func label(_ stop: HistoryAxis.Stop) -> some View {
        VStack(spacing: 0) {
            Text(stop.date.shortDay).fontWeight(.semibold).foregroundStyle(isPhoto(stop) ? Ink.text : Ink.sub)
            Text(value(stop))
                .fontWeight(change(stop) != .same ? .semibold : .regular)
                .foregroundStyle(change(stop) == .wider ? Ink.gapText : isPhoto(stop) ? Ink.text : Ink.sub)
        }
        .font(.footnote)
        .monospacedDigit()
        .lineLimit(1)
        .minimumScaleFactor(0.65)
        .frame(width: HistoryAxis.labelGap)
        .accessibilityElement(children: .combine)
    }

    // MARK: Zeichnung

    private struct Placed: Identifiable {
        let id: Int
        let x: CGFloat
        let mark: Mark
    }

    private var placed: [Placed] {
        axis.stops.compactMap { stop in
            guard case .entry(let index) = stop.kind, entries.indices.contains(index) else { return nil }
            return Placed(id: index, x: stop.x, mark: entries[index].mark)
        }
    }

    private var drawing: some View {
        let marks = placed
        return ZStack(alignment: .topLeading) {
            valueLine(marks)
            ForEach(marks) { item in line(item) }
        }
        .accessibilityHidden(true)
    }

    @ViewBuilder
    private func line(_ item: Placed) -> some View {
        switch item.mark {
        case .range(let low, let high):
            // Nur die Spanne, keine Linie durch die Mitte: Einen genauen Wert gibt es nicht.
            let top = y(high), bottom = y(low)
            RoundedRectangle(cornerRadius: 6, style: .continuous)
                .fill(item.id == entries.count - 1 ? Ink.text : Ink.lineOld)
                .frame(width: 14, height: max(bottom - top, 14))
                .position(x: item.x, y: (top + bottom) / 2)
        case .point(let value):
            Circle().fill(Ink.text).frame(width: 11, height: 11).position(x: item.x, y: y(value))
        case .edge, .none:
            EmptyView()
        }
    }

    /// Verbindet einzelne Werte (Gewicht, Maßband, Stufen).
    private func valueLine(_ marks: [Placed]) -> some View {
        Path { path in
            let points = marks.compactMap { item -> CGPoint? in
                guard case .point(let value) = item.mark else { return nil }
                return CGPoint(x: item.x, y: y(value))
            }
            if points.count > 1 { path.addLines(points) }
        }
        .stroke(Ink.lineOld, lineWidth: 2)
    }

    private var values: ClosedRange<Double> {
        if let domain { return domain }
        var all: [Double] = []
        for entry in entries {
            switch entry.mark {
            case .range(let low, let high): all += [low, high]
            case .point(let value): all.append(value)
            case .edge, .none: break
            }
        }
        guard let low = all.min(), let high = all.max() else { return 0...1 }
        return (low - 2)...(high + 2)
    }

    private func y(_ value: Double) -> CGFloat {
        let range = values
        let share = (value - range.lowerBound) / (range.upperBound - range.lowerBound)
        return axisY - 24 - CGFloat(share) * (axisY - 24 - Self.topY)
    }
}
