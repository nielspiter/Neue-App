import SwiftUI
import PhotoCore

/// Vergleich mit dem Vormonat: Summe, Unterschied, beide Monate als steigende Linie und je Kategorie ein Balken. Fixkosten bleiben
/// draußen. Gebaut wie „Monat“: über der großen Zahl, was sie bedeutet, darunter die zweite Zahl in Violett.
struct ComparisonView: View {
    @Environment(BudgetStore.self) private var store
    @Environment(\.mrActions) private var actions
    @Environment(\.dynamicTypeSize) private var typeSize
    @State private var offset = 0

    var body: some View {
        let month = store.currentMonth.shifted(by: offset)
        let c = store.comparison(month)
        VStack(alignment: .leading, spacing: 0) {
            MonthStepper(offset: $offset, month: month, startDay: store.monthStartDay)
            Text(T("compare.meaning")).mr(.text).foregroundStyle(MR.sub).mrWrap()
            BigAmount(c.now, currency: store.currency, type: .figure)
            difference(c)
            if !c.rows.isEmpty {
                chart(c, month)
                rows(c)
            }
        }
    }

    private func name(_ month: BudgetMonth) -> String {
        store.monthStartDay == 1 ? month.start.monthName.capitalizedFirst : month.rangeText
    }

    /// Der Satz mit dem Betrag groß und violett, wie „109,29 € pro Tag“ auf „Monat“.
    @ViewBuilder
    private func difference(_ c: MonthComparison) -> some View {
        let text = Self.sentence(c, store.currency)
        let amount = abs(c.now - c.before).shown(store.currency)
        let words = MRType.text.font(typeSize)
        if c.hasBefore, c.now != c.before, let range = text.range(of: amount) {
            let first = Text(verbatim: String(text[..<range.lowerBound])).font(words).foregroundStyle(MR.ink)
            let number = Text(verbatim: amount).font(MRType.perDay.font(typeSize)).tracking(-0.25).foregroundStyle(MR.ac)
            let last = Text(verbatim: String(text[range.upperBound...])).font(words).foregroundStyle(MR.ink)
            (first + number + last).lineSpacing(typeSize.isAccessibilitySize ? 5 : 0).mrWrap().mrSentenceLine()
        } else {
            Text(text).mr(.text).foregroundStyle(MR.ink).mrWrap()
        }
    }

    /// „12,40 € weniger als im Vormonat bis zum gleichen Tag“
    static func sentence(_ c: MonthComparison, _ currency: String) -> String {
        guard c.hasBefore else { return T("compare.noBefore") }
        let difference = c.now - c.before
        let running = c.through != nil
        if difference == 0 { return T(running ? "compare.same.running" : "compare.same") }
        let amount = abs(difference).shown(currency)
        if difference < 0 { return T(running ? "compare.less.running" : "compare.less", amount) }
        return T(running ? "compare.more.running" : "compare.more", amount)
    }

    /// Randlos wie die Linie auf „Monat“. Alles, was das Bild sagt, steht darüber in Worten.
    private func chart(_ c: MonthComparison, _ month: BudgetMonth) -> some View {
        VStack(alignment: .leading, spacing: 0) {
            if c.hasBefore {
                FlowLayout(spacing: 18) {
                    legend(MR.ac, name(month))
                    legend(MR.bar, name(month.shifted(by: -1)))
                }
                .padding(.top, 12)
            }
            ComparisonChart(comparison: c, currency: store.currency)
                .padding(.horizontal, -MRGrid.margin)
                .padding(.top, 8)
            RampAxis(first: month.start.dayShort, today: c.through == nil ? "" : T("month.today"), last: month.lastDay.dayShort,
                     lastShort: month.lastDay.dayOnly) { width in
                CompareGeometry(curve: c.curve, size: CGSize(width: width, height: 100), label: .zero).x(c.curve.mark)
            }
            .padding(.horizontal, -MRGrid.margin)
            .padding(.top, 6)
        }
        .accessibilityHidden(true)
    }

    private func rows(_ c: MonthComparison) -> some View {
        let top = c.rows.map(\.now.double).max() ?? 1
        return VStack(alignment: .leading, spacing: 0) {
            // „Nach Kategorie  ausgegeben“: Auch hier steht bei den Zahlen, was sie bedeuten.
            MRSectionHead(title: T("compare.byCategory"), note: T("compare.spent")) { EmptyView() }
            VStack(alignment: .leading, spacing: 24) {
                ForEach(c.rows) { row in
                    Button { actions.showCategory(row.category, offset) } label: {
                        ComparisonRow(row: row, top: top, currency: store.currency, hasBefore: c.hasBefore, isRunning: c.through != nil)
                    }
                    .buttonStyle(.plain)
                }
            }
            .padding(.top, 12)
        }
        .padding(.top, 24)
    }

    private func legend(_ color: Color, _ text: String) -> some View {
        HStack(spacing: 7) {
            Circle().fill(color).frame(width: 9, height: 9)
            Text(text).mr(.note).foregroundStyle(MR.sub).mrWrap()
        }
    }
}

/// Lage der beiden Linien, ohne Ansicht, damit sie prüfbar ist. Beide beginnen unten bei null und steigen mit jeder Ausgabe, ein
/// Euro ist für beide gleich hoch: Die höhere ist der teurere Monat, der Abstand am verglichenen Tag der Unterschied im Satz darüber.
struct CompareGeometry {
    let curve: MonthComparison.Curve
    let size: CGSize
    /// Größe des Betrags am Abstand; `zero` = keiner.
    let label: CGSize

    /// Vom Ende des Abstands bis zum Betrag: Der Punkt hat 7.
    private static let clear: CGFloat = 9

    private var most: Double {
        max(MonthComparison.Curve.spent(curve.now, after: curve.mark).double, (curve.before.last ?? 0).double, 1)
    }

    /// Rechts unter steigenden Linien ist immer frei, links über ihnen ebenso.
    var isLabelBelow: Bool { x(curve.mark) + 2 + label.width <= size.width - RampGeometry.margin }
    private var room: CGFloat { max(RampGeometry.inset, label.height + Self.clear) }
    private var top: CGFloat { isLabelBelow ? RampGeometry.inset : room }

    /// Unter der tieferen Linie muss der Betrag noch ins Bild passen. Liegt sie hoch genug, bleibt es beim üblichen Rand.
    private var bottom: CGFloat {
        guard isLabelBelow, label.height > 0 else { return RampGeometry.inset }
        let spent = min(MonthComparison.Curve.spent(curve.now, after: curve.mark), MonthComparison.Curve.spent(curve.before, after: curve.mark))
        let share = min(CGFloat(spent.double / most), 0.99)
        return max(RampGeometry.inset, (room - share * (size.height - top)) / (1 - share))
    }

    /// Ende des Tages `day`; 0 = Monatsbeginn.
    func x(_ day: Int) -> CGFloat {
        RampGeometry.margin + (size.width - 2 * RampGeometry.margin) * CGFloat(day) / CGFloat(max(curve.days, 1))
    }

    func y(_ spent: Decimal) -> CGFloat { size.height - bottom - CGFloat(spent.double / most) * (size.height - top - bottom) }

    private func line(_ list: [Decimal], to last: Int) -> [CGPoint] {
        let start = [CGPoint(x: 0, y: y(0)), CGPoint(x: x(0), y: y(0))]
        guard last > 0 else { return start }
        return start + (1...last).map { CGPoint(x: x($0), y: y(MonthComparison.Curve.spent(list, after: $0))) }
    }

    var now: [CGPoint] { line(curve.now, to: curve.mark) }
    var before: [CGPoint] { line(curve.before, to: max(curve.before.count, curve.mark)) }
    var nowEnd: CGPoint { CGPoint(x: x(curve.mark), y: y(MonthComparison.Curve.spent(curve.now, after: curve.mark))) }
    var beforeEnd: CGPoint { CGPoint(x: x(curve.mark), y: y(MonthComparison.Curve.spent(curve.before, after: curve.mark))) }

    /// Mitte des Betrags am Abstand.
    var labelCenter: CGPoint {
        if isLabelBelow {
            return CGPoint(x: x(curve.mark) + 2 + label.width / 2, y: max(nowEnd.y, beforeEnd.y) + Self.clear + label.height / 2)
        }
        return CGPoint(x: x(curve.mark) - label.width / 2, y: min(nowEnd.y, beforeEnd.y) - Self.clear - label.height / 2)
    }
}

/// Zwei Monate, zwei Linien: dieser violett bis heute, der Vormonat grau bis zu seinem Ende, dazwischen der Unterschied.
struct ComparisonChart: View {
    let comparison: MonthComparison
    let currency: String
    @Environment(\.dynamicTypeSize) private var typeSize

    /// Der Unterschied am Abstand; ohne Vormonat oder ohne Unterschied keiner.
    private var gapText: String? {
        comparison.hasBefore && comparison.curve.gap != 0 ? abs(comparison.curve.gap).shown(currency) : nil
    }

    private var labelSize: CGSize {
        guard let gapText else { return .zero }
        let type = MRType.link.metrics(typeSize)
        let width = (gapText as NSString).size(withAttributes: [.font: MRType.link.face.ui(type.size)]).width
        return CGSize(width: width.rounded(.up), height: type.line)
    }

    var body: some View {
        GeometryReader { geo in
            drawing(CompareGeometry(curve: comparison.curve, size: geo.size, label: labelSize))
        }
        .frame(height: typeSize.isAccessibilitySize ? 180 : 156)
    }

    private func drawing(_ g: CompareGeometry) -> some View {
        ZStack(alignment: .topLeading) {
            MR.hair.frame(height: 1).offset(y: g.y(0) - 0.5)
            if comparison.hasBefore {
                RampLine(points: g.before).stroke(MR.bar, style: StrokeStyle(lineWidth: 2, lineCap: .round, lineJoin: .round))
            }
            RampLine(points: g.now).stroke(MR.ac, style: StrokeStyle(lineWidth: 3, lineCap: .round, lineJoin: .round))
            if let gapText {
                RampLine(points: [g.nowEnd, g.beforeEnd]).stroke(MR.ink, lineWidth: 1)
                Circle().fill(MR.bar).frame(width: 8, height: 8).position(g.beforeEnd)
                Text(verbatim: gapText).mr(.link).foregroundStyle(MR.ink).lineLimit(1).fixedSize()
                    .background(MR.bg).position(g.labelCenter)
            }
            RampDot().position(g.nowEnd)
        }
    }
}

/// Name, der Unterschied in Worten und der Betrag, darunter ein Balken für diesen Monat.
struct ComparisonRow: View {
    let row: MonthComparison.Row
    let top: Double
    let currency: String
    let hasBefore: Bool
    /// Verglichen wird nur bis zum gleichen Tag des Vormonats.
    let isRunning: Bool

    static func words(_ row: MonthComparison.Row, _ currency: String, isRunning: Bool) -> String {
        if row.before == 0 { return T(isRunning ? "compare.rowNew.running" : "compare.rowNew") }
        if row.difference == 0 { return T("compare.rowSame") }
        return T(row.difference > 0 ? "compare.rowMore" : "compare.rowLess", abs(row.difference).shown(currency))
    }

    private var words: String? { hasBefore ? Self.words(row, currency, isRunning: isRunning) : nil }

    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            MRRow(padding: 0, largePadding: 0, largeGap: 0) {
                VStack(alignment: .leading, spacing: 0) {
                    Text(row.category.title).mr(.text).foregroundStyle(MR.ink)
                    if let words { Text(words).mr(.note).foregroundStyle(MR.sub) }
                }
                .mrWrap()
            } value: {
                Text(row.now.shown(currency)).mr(.amount).foregroundStyle(MR.ink).lineLimit(1).fixedSize()
            }
            GeometryReader { geo in
                Capsule().fill(MR.ac).frame(width: row.now > 0 ? max(4, geo.size.width * CGFloat(row.now.double / max(top, 1))) : 0)
            }
            .frame(height: 7)
        }
        .contentShape(Rectangle())
        .accessibilityElement(children: .ignore)
        .accessibilityLabel([row.category.title + ": " + row.now.shown(currency), words].compactMap { $0 }.joined(separator: ", "))
        .accessibilityAddTraits(.isButton)
    }
}
