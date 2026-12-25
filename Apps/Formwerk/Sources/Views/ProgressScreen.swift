import SwiftUI
import SwiftData
import PhotoCore

/// Verlauf: jedes Foto als Körperseite auf seinem Datum, der blaue Spalt wächst mit. Dazu Körperfett, Muskeln, Gewicht und Maßband,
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
    @State private var showImport = false
    @State private var showsAllBadges = false

    private var plan: BodyPlan? { planStore.plan }
    private var isLarge: Bool { typeSize.isAccessibilitySize }
    /// „Zahlen ausblenden“: kein Körperfett, kein Gewicht, kein Maß.
    private var hidesNumbers: Bool { plan?.hideBodyFat ?? false }
    private var metrics: [Metric] { hidesNumbers ? [.shoulders, .level] : Metric.allCases }
    private var current: Metric {
        if let metric, metrics.contains(metric) { return metric }
        if checkIns.isEmpty, !hidesNumbers { return .weight }
        return .shoulders
    }

    var body: some View {
        let lines = HistoryLines(checkIns)
        return NavigationStack {
            FormPage(title: headline(lines)) {
                if checkIns.isEmpty, measures.isEmpty {
                    empty
                } else {
                    history(lines)
                    if !checkIns.isEmpty { list }
                }
                if isLarge { measureButton }
                photosBlock
                if let plan { planBlock(plan) }
                Text(T("progress.sentence", checkIns.count, workouts.count))
                    .font(.footnote).foregroundStyle(Ink.sub).fixedSize(horizontal: false, vertical: true)
                badgeBlock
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
        }
    }

    /// Eine Zahl steht nur bei den Schultern in der Überschrift, nie bei Taille, Gewicht oder Körperfett.
    private func headline(_ lines: HistoryLines) -> String {
        guard current == .shoulders, !hidesNumbers, let change = lines.latest?.shoulders else { return T("hist.title") }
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

    private var empty: some View {
        VStack(alignment: .leading, spacing: 16) {
            GeometryReader { geo in
                TemplateFigure(place: FigurePlace(height: 620, axisX: geo.size.width / 2, crownY: -40))
            }
            .frame(height: 230)
            .fadesOut(top: 20, bottom: 60)
            Text(T("progress.empty")).font(.body).foregroundStyle(Ink.sub).fixedSize(horizontal: false, vertical: true)
            Button(T("home.photo.take"), action: onCheckIn).buttonStyle(.formMain)
        }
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
        VStack(alignment: .leading, spacing: 16) {
            if shown.isEmpty {
                Text(emptyText).font(.body).foregroundStyle(Ink.sub).fixedSize(horizontal: false, vertical: true)
            } else {
                HistoryChart(entries: shown, axis: axis(shown), domain: current == .level ? 0.6...3.4 : nil, firstEdge: lines.firstEdge(current.part))
                    .padding(.horizontal, -FormLayout.margin)
                    .id("\(current.rawValue)\(region.rawValue)")
            }
            controls
            if let caption, !shown.isEmpty {
                Text(caption).font(.footnote).foregroundStyle(Ink.sub).fixedSize(horizontal: false, vertical: true)
            }
        }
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
                weekText.lineLimit(1)
            }
            VStack(alignment: .leading, spacing: 8) {
                metricMenu
                if current == .level { regionMenu }
                weekText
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
        VStack(alignment: .leading, spacing: 0) {
            ForEach(checkIns.reversed()) { checkIn in
                NavigationLink(value: checkIn.id) { CheckInRow(checkIn: checkIn, hideNumbers: hidesNumbers, now: now) }
                    .buttonStyle(.plain)
                Hairline()
            }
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

    private var badgeBlock: some View {
        let all = AppRecipe.badges
        let open = all.filter { badges.unlocked[$0.id] == nil }
        // Erreichte und das nächste offene; der Rest auf Wunsch.
        let shown = showsAllBadges ? all : all.filter { badges.unlocked[$0.id] != nil || $0.id == open.first?.id }
        return VStack(alignment: .leading, spacing: 0) {
            FormHeading(T("progress.badges"), trailing: T("progress.badges.count", badges.unlocked.count, all.count)).padding(.bottom, 8)
            ForEach(shown) { badge in
                Hairline()
                badgeRow(badge)
            }
            if shown.count < all.count {
                Hairline()
                Button(T("progress.badges.all")) { withAnimation { showsAllBadges = true } }.buttonStyle(.formText)
            }
        }
    }

    private func badgeRow(_ badge: Badge) -> some View {
        let date = badges.unlocked[badge.id]
        return HStack(alignment: .firstTextBaseline, spacing: 12) {
            VStack(alignment: .leading, spacing: 2) {
                Text(badge.title).font(.body.weight(.medium)).foregroundStyle(date == nil ? Ink.sub : Ink.text)
                Text(badge.detail).font(.footnote).foregroundStyle(Ink.sub)
            }
            .fixedSize(horizontal: false, vertical: true)
            Spacer(minLength: 8)
            if let date {
                Text(date.shortDay).font(.subheadline.weight(.semibold)).foregroundStyle(Ink.text)
            }
        }
        .padding(.vertical, 10)
        .accessibilityElement(children: .combine)
        .accessibilityValue(date == nil ? T("badge.open") : "")
    }
}

/// Alle Körperlinien im Vergleich zur ersten brauchbaren.
struct HistoryLines {
    struct Line {
        let date: Date
        /// `nil` = keine brauchbare Linie auf diesem Foto.
        let story: LineStory?
        let isStart: Bool
    }

    let lines: [Line]
    private let start: LineStory?

    /// - Parameter checkIns: ältester zuerst.
    init(_ checkIns: [CheckIn]) {
        let outlines = checkIns.map { checkIn in checkIn.outline.flatMap { $0.isCutOff ? nil : $0 } }
        let first = outlines.firstIndex { $0 != nil }
        lines = checkIns.indices.map { index in
            guard let outline = outlines[index] else { return Line(date: checkIns[index].date, story: nil, isStart: false) }
            guard let first, first != index else { return Line(date: checkIns[index].date, story: LineStory(newest: outline, first: nil), isStart: true) }
            let story = LineStory(newest: outline, first: (date: checkIns[first].date, outline: outlines[first]))
            return Line(date: checkIns[index].date, story: story, isStart: false)
        }
        start = lines.first { $0.isStart }?.story
    }

    /// Neueste Linie gegen die erste; `nil`, solange es nur eine gibt oder die Aufnahmen nicht zusammenpassen.
    var latest: OutlineComparison? { lines.last { $0.story != nil }?.story?.comparison }

    /// Halbe Breite der ersten Linie: Alle Bögen stehen so zu ihrem Punkt, dass man die Veränderung sieht.
    func firstEdge(_ part: LineGap.Part?) -> CGFloat {
        guard let part, let start else { return 0 }
        return LineGap.edge(start.newest, part: part, right: true, at: part == .shoulders ? 0.215 : 0.378)?.x ?? 0
    }

    func entries(_ part: LineGap.Part, hidesNumbers: Bool) -> [HistoryChart.Entry] {
        lines.map { line in
            guard let story = line.story else { return HistoryChart.Entry(date: line.date, label: "–", mark: .none) }
            let direction = part == .shoulders ? story.sides.shoulders : story.sides.waist
            let change = part == .shoulders ? story.comparison?.shoulders : story.comparison?.waist
            let label: String
            if line.isStart { label = T("hist.start") } else if hidesNumbers { label = "" } else { label = change?.text ?? "–" }
            return HistoryChart.Entry(date: line.date, label: label, mark: .edge(part, direction, new: story.newest, old: direction == .same ? [] : story.first),
                                      change: hidesNumbers ? .same : direction)
        }
    }
}

/// Zeitachse mit echten Abständen: ausgelassene Termine bleiben als offener Kreis stehen, der nächste ist schon eingetragen.
struct HistoryChart: View {
    enum Mark {
        /// Körperseite; `old` leer = ohne Vergleich.
        case edge(LineGap.Part, LineGap.Direction, new: [CGPoint], old: [CGPoint])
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
    }

    let entries: [Entry]
    let axis: HistoryAxis
    /// Fester Wertebereich; `nil` = aus den Einträgen.
    var domain: ClosedRange<Double>?
    let firstEdge: CGFloat

    private static let axisY: CGFloat = 292
    private static let bodyHeight: CGFloat = 1480
    /// Oberer Rand der gezeichneten Kante.
    private static let topY: CGFloat = 38

    var body: some View {
        GeometryReader { geo in
            ScrollView(.horizontal, showsIndicators: false) {
                ZStack(alignment: .topLeading) {
                    drawing
                    Path { path in
                        path.move(to: CGPoint(x: FormLayout.margin, y: Self.axisY))
                        path.addLine(to: CGPoint(x: max(axis.width, geo.size.width) - FormLayout.margin, y: Self.axisY))
                    }
                    .stroke(Ink.hair, lineWidth: 1.5)
                    ForEach(axis.stops) { stop in
                        dot(stop).position(x: stop.x, y: Self.axisY)
                        if stop.isLabelled { label(stop).position(x: stop.x, y: Self.axisY + 32) }
                    }
                }
                .frame(width: max(axis.width, geo.size.width), height: Self.height, alignment: .topLeading)
            }
            .defaultScrollAnchor(.trailing)
        }
        .frame(height: Self.height)
        .dynamicTypeSize(...DynamicTypeSize.xLarge)
        .accessibilityElement(children: .contain)
    }

    private static let height: CGFloat = 348

    // MARK: Punkte und Daten

    private func isPhoto(_ stop: HistoryAxis.Stop) -> Bool {
        if case .entry = stop.kind { return true }
        return false
    }

    @ViewBuilder
    private func dot(_ stop: HistoryAxis.Stop) -> some View {
        switch stop.kind {
        case .entry:
            Circle().fill(Ink.text).frame(width: 9, height: 9)
        case .missed:
            Circle().strokeBorder(Ink.lineOld, lineWidth: 1.6).background(Ink.ground, in: Circle()).frame(width: 9.6, height: 9.6)
        case .planned:
            Circle().strokeBorder(Ink.text, lineWidth: 1.8).background(Ink.ground, in: Circle()).frame(width: 9.8, height: 9.8)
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
            // Erst alle Flächen, dann alle Linien: So deckt bei dichten Terminen keine Fläche eine Linie zu.
            ForEach(marks) { item in fill(item) }
            valueLine(marks)
            ForEach(marks) { item in line(item) }
        }
        .accessibilityHidden(true)
    }

    private func place(_ part: LineGap.Part, x: CGFloat) -> FigurePlace {
        let top: CGFloat = part == .shoulders ? 0.17 : 0.29
        return FigurePlace(height: Self.bodyHeight, axisX: x - (firstEdge + 0.005) * Self.bodyHeight, crownY: Self.topY - top * Self.bodyHeight)
    }

    /// Kante von der Schulterkuppe abwärts; der flache Ansatz zum Hals bleibt weg.
    private func edge(_ points: [CGPoint], _ part: LineGap.Part) -> [CGPoint] {
        let rows: ClosedRange<Double> = part == .shoulders ? 0.17...0.335 : 0.29...0.455
        let found = LineGap.edge(points, part: part, right: true, rows: rows).compactMap { $0 }
        return part == .shoulders ? Array(found.drop(while: { $0.x < firstEdge * 0.78 })) : found
    }

    @ViewBuilder
    private func fill(_ item: Placed) -> some View {
        if case .edge(let part, _, let new, _) = item.mark {
            let spot = place(part, x: item.x)
            let points = edge(new, part).map(spot.point)
            if let first = points.first, let last = points.last, let far = points.map(\.x).max(), let near = points.map(\.x).min() {
                let left = part == .shoulders ? first.x : near - 44
                Path { path in
                    path.addPath(SmoothLine.open(points))
                    path.addLine(to: CGPoint(x: left, y: last.y))
                    path.addLine(to: CGPoint(x: left, y: first.y))
                    path.closeSubpath()
                }
                .fill(LinearGradient(colors: [Ink.body.opacity(0), Ink.bodyDeep], startPoint: UnitPoint(x: left / drawingWidth, y: 0),
                                     endPoint: UnitPoint(x: (far - 12) / drawingWidth, y: 0)))
                .frame(width: drawingWidth, height: Self.height)
            }
        }
    }

    private var drawingWidth: CGFloat { max(axis.width, 1) }

    @ViewBuilder
    private func line(_ item: Placed) -> some View {
        switch item.mark {
        case .edge(let part, let direction, let new, let old):
            let spot = place(part, x: item.x)
            let newest = edge(new, part), oldest = edge(old, part)
            if !oldest.isEmpty {
                if direction == .narrower {
                    Hatch.path(oldest.map(spot.point), newest.map(spot.point)).stroke(Ink.text, lineWidth: Hatch.width)
                } else {
                    SmoothLine.between(oldest.map(spot.point), newest.map(spot.point)).fill(Ink.gap)
                }
                SmoothLine.open(oldest.map(spot.point)).stroke(Ink.lineOld, lineWidth: 1.4)
            }
            SmoothLine.open(newest.map(spot.point)).stroke(Ink.text, style: StrokeStyle(lineWidth: 2.8, lineCap: .round, lineJoin: .round))
        case .range(let low, let high):
            // Nur die Spanne, keine Linie durch die Mitte: Einen genauen Wert gibt es nicht.
            let top = y(high), bottom = y(low)
            RoundedRectangle(cornerRadius: 6, style: .continuous)
                .fill(item.id == entries.count - 1 ? Ink.text : Ink.lineOld)
                .frame(width: 14, height: max(bottom - top, 14))
                .position(x: item.x, y: (top + bottom) / 2)
        case .point(let value):
            Circle().fill(Ink.text).frame(width: 11, height: 11).position(x: item.x, y: y(value))
        case .none:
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
        return Self.axisY - 24 - CGFloat(share) * (Self.axisY - 24 - Self.topY)
    }
}
