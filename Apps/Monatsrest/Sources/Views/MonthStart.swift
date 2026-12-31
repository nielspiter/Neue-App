import SwiftUI
import PhotoCore

// Neue Gestaltung von „Monat“, solange kein Geld im Monat eingetragen ist (`LookVariant.bold`): die Frage, um die es geht, die Treppe
// ohne Beträge und drei Schritte. Keine große Null: Sie sähe aus wie ein Ergebnis.

/// Umrechnung ohne Ansicht, damit sie prüfbar ist.
enum MonthStart {
    /// Stufen von heute bis zum letzten Tag, gleichmäßig hinab. Nur ein Muster, keine Beträge.
    static func stairs(_ days: Int, in size: CGSize) -> [CGRect] {
        let count: Int = max(days, 1)
        let top: CGFloat = 14
        let floor: CGFloat = max(size.height - 6, top + 1)
        let width: CGFloat = max(size.width - 2 * StairGeometry.margin, 1) / CGFloat(count)
        return (0..<count).map { step in
            let y: CGFloat = top + (floor - top) * 0.92 * CGFloat(step) / CGFloat(count)
            return CGRect(x: StairGeometry.margin + width * CGFloat(step), y: y, width: width, height: floor - y)
        }
    }

    /// „Was bleibt dir für jeden der 8 Tage?“, am letzten Tag für heute.
    static func question(_ daysLeft: Int) -> String {
        daysLeft > 1 ? T("start.question", daysLeft) : T("start.question.today")
    }

    /// Über „jede Stufe ein Tag“ muss Platz sein: rechts oben, wo die Treppe schon tiefer liegt.
    static func showsHint(_ daysLeft: Int) -> Bool { daysLeft >= 4 }
}

/// Die Treppe als Muster, gestrichelt.
struct StairPlan: View {
    let days: Int
    @Environment(\.dynamicTypeSize) private var typeSize

    var body: some View {
        GeometryReader { geo in
            let stairs: [CGRect] = MonthStart.stairs(days, in: geo.size)
            ZStack(alignment: .topLeading) {
                StairFront(stairs: stairs).fill(MR.tint)
                MR.hair.frame(height: 1).offset(y: geo.size.height - 6.5)
                StairEdge(stairs: stairs)
                    .stroke(MR.was, style: StrokeStyle(lineWidth: 1.8, lineCap: .round, lineJoin: .round, dash: [2, 5]))
                if MonthStart.showsHint(days) && !typeSize.isAccessibilitySize {
                    Text(T("ramp.step")).mr(.link).foregroundStyle(MR.ac).lineLimit(1).fixedSize()
                        .frame(width: max(geo.size.width - StairGeometry.margin, 1), alignment: .trailing)
                }
            }
        }
        .accessibilityHidden(true)
    }
}

/// Frage, Treppe und die drei Schritte bis zur ersten Antwort. Was schon eingetragen ist, trägt einen Haken und seinen Betrag.
struct MonthStartView: View {
    let summary: MonthSummary
    let month: BudgetMonth
    let currency: String
    let onIncome: () -> Void
    @Environment(\.mrActions) private var actions
    @Environment(\.dynamicTypeSize) private var typeSize

    private var large: Bool { typeSize.isAccessibilitySize }

    var body: some View {
        let days: Int = summary.daysLeft
        VStack(alignment: .leading, spacing: 0) {
            question(days)
                .accessibilityAddTraits(.isHeader)
                .padding(.horizontal, MRGrid.margin)
            StairPlan(days: days).frame(height: large ? 90 : MRGrid.isSmall ? 104 : 176).padding(.top, MRGrid.isSmall ? 4 : 12)
            RampAxis(today: T("month.today"), last: days > 1 ? month.lastDay.dayShort : "") { _ in 0 }.padding(.top, 4)
            steps
                .padding(.horizontal, MRGrid.margin)
                .padding(.top, MRGrid.isSmall ? 4 : 18)
        }
    }

    /// So groß wie „109,29 €“ vor „pro Tag“, aber in der leichteren Titelschrift.
    private func question(_ days: Int) -> some View {
        let m = MRType.perDay.metrics(typeSize)
        return Text(MonthStart.question(days)).font(MRFace.regular.font(m.size)).tracking(-0.01 * m.size)
            .foregroundStyle(MR.ink).mrWrap()
    }

    private var steps: some View {
        let examples: String = [T("fix.s.rent"), T("fix.s.energy"), T("fix.s.phone")].joined(separator: ", ")
        let fixed: String = T("calc.fixed") + ": " + summary.fixed.shown(currency)
        let hasFixed: Bool = summary.fixed > 0
        let hasSpent: Bool = summary.spent > 0
        return VStack(alignment: .leading, spacing: 0) {
            MRStep(number: 1, title: T("start.income"), detail: T("start.income.sub"), isNext: true)
            Button(action: onIncome) { Text(T("month.addIncome")) }
                .buttonStyle(MRButtonStyle())
                .accessibilityIdentifier("addIncome")
                .padding(.top, MRGrid.isSmall ? 0 : 4)
                .padding(.bottom, MRGrid.isSmall ? 8 : 14)
            MRRule()
            Button { actions.show(.fixed) } label: {
                MRStep(number: 2, title: T("fix.add"), detail: hasFixed ? fixed : examples, isDone: hasFixed, opens: true)
            }
            .buttonStyle(.plain)
            .accessibilityIdentifier("startFixed")
            MRRule()
            Button { actions.type(false) } label: {
                MRStep(number: 3, title: T("plus.expense"), detail: hasSpent ? T("pots.spent", summary.spent.shown(currency)) : T("plus.expense.sub"),
                       isDone: hasSpent, opens: true)
            }
            .buttonStyle(.plain)
            .accessibilityIdentifier("startExpense")
        }
    }
}

/// Ein nummerierter Schritt; erledigt steht statt der Nummer der Haken.
struct MRStep: View {
    let number: Int
    let title: String
    let detail: String
    /// Der eine Schritt, der jetzt dran ist: Kreis gefüllt.
    var isNext = false
    var isDone = false
    var opens = false
    @Environment(\.dynamicTypeSize) private var typeSize

    var body: some View {
        HStack(spacing: 14) {
            if isDone { MRCircle(isOn: true) } else { circle }
            VStack(alignment: .leading, spacing: 0) {
                Text(title).mr(.text).foregroundStyle(MR.ink)
                Text(detail).mr(.note).foregroundStyle(MR.sub)
            }
            .mrWrap()
            Spacer(minLength: 0)
            if opens { MRIcon(glyph: .chevronRight, size: 20).foregroundStyle(MR.ac).padding(.trailing, -5) }
        }
        .padding(.vertical, 11)
        .contentShape(Rectangle())
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(spoken)
    }

    private var spoken: String {
        let start: String = isDone ? "" : "\(number). "
        return start + title + ", " + detail
    }

    private var circle: some View {
        let side: CGFloat = typeSize.isAccessibilitySize ? 38 : 26
        return ZStack {
            if isNext { Circle().fill(MR.btn) } else { Circle().strokeBorder(MR.ac, lineWidth: 1.5) }
            Text(verbatim: "\(number)").font(MRFace.textMedium.font(side * 0.56)).foregroundStyle(isNext ? MR.onBtn : MR.ac)
        }
        .frame(width: side, height: side)
    }
}
