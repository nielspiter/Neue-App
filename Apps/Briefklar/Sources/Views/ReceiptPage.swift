import SwiftUI
import PhotoCore

/// „Kam der Brief später an?“ Davon hängt bei vielen Bescheiden die Frist ab. Ein Tipp auf den Tag rechnet sofort neu.
struct ReceiptPage: View {
    @Environment(\.today) private var today
    @Environment(\.dynamicTypeSize) private var typeSize
    @ScaledMetric(relativeTo: .title) private var titleSize: CGFloat = 28
    @Bindable var item: LetterCase
    let analysis: LetterAnalysis
    let deadline: LetterAnalysis.Deadline
    let onBack: () -> Void
    let onSave: () -> Void
    @State private var picked: Date?

    private var letterDate: Date? { analysis.dateOfLetter }

    /// Welche Regel für den Ankunftstag gilt.
    private enum Hint { case post4, formal, plain }

    private var hint: Hint {
        guard item.rulesCountry == "DE" else { return .plain }
        if QuotePeriod.isFormalDelivery(deadline.quote) || ["court", "police"].contains(item.senderKind) { return .formal }
        return DeadlineRules.postalRuleKinds.contains(item.senderKind) && letterDate != nil ? .post4 : .plain
    }

    private var title: String { hint == .post4 ? T("receipt.title.post4") : T("receipt.title") }

    private var explanation: String {
        switch hint {
        case .post4: return T("receipt.body.post4", letterDate?.dayMonthShort ?? "").replacingOccurrences(of: "..", with: ".")
        case .formal: return T("receipt.body.formal")
        case .plain: return T("receipt.body")
        }
    }

    private var arrived: Date {
        picked ?? item.receivedAt ?? DeadlineRules.suggestedReceipt(letterDate: letterDate, country: item.rulesCountry, senderKind: item.senderKind,
                                                                    quote: deadline.quote, now: item.createdAt)
    }

    private var plan: DeadlineRules.Plan {
        DeadlineRules.plan(for: deadline, letterDate: letterDate, senderKind: analysis.sender.kind, receivedAt: arrived,
                           country: item.rulesCountry, now: item.createdAt)
    }

    var body: some View {
        let plan = self.plan
        let grid = ArrivalDays(letterDate: letterDate, arrived: arrived, end: plan.date, today: today)
        SubPage(title: "", onBack: onBack) {
            Text(title)
                .font(.post(fixed: min(titleSize, 42)))
                .foregroundStyle(Palette.ink)
                .fixedSize(horizontal: false, vertical: true)
                .accessibilityAddTraits(.isHeader)
            Text(explanation)
                .font(.post(size: 17)).foregroundStyle(Palette.ink).lineSpacing(3)
                .fixedSize(horizontal: false, vertical: true)
                .padding(.top, 8)
            ArrivalCalendar(grid: grid) { day in
                Haptics.tick()
                picked = Letters.noon(day)
            }
            .padding(.horizontal, -Post.margin / 2)
            .padding(.top, 12)
            legend(plan).padding(.top, 14)
            notes(plan).padding(.top, 14)
        } foot: {
            Button(plan.date.map { T("receipt.take", $0.dayMonth) } ?? T("receipt.ok")) {
                item.confirmReceipt(Letters.noon(arrived))
                Haptics.success()
                onSave()
            }
            .buttonStyle(.ink)
        }
    }

    private func legend(_ plan: DeadlineRules.Plan) -> some View {
        let layout = typeSize >= .xxLarge ? AnyLayout(VStackLayout(alignment: .leading, spacing: 8))
            : AnyLayout(HStackLayout(alignment: .firstTextBaseline, spacing: 18))
        return VStack(alignment: .leading, spacing: 8) {
            // Das Ergebnis zuerst, gleich unter dem Kalender.
            if let end = plan.date {
                sign(plan.periodDiffers ? T("receipt.legend.end.plain", end.dayMonthShort) : T("receipt.legend.end", end.dayMonthShort, periodText)) { MarkerBand(seed: 2).fill(Palette.marker).frame(width: 18, height: 15) }
            }
            layout {
                sign(T("receipt.legend.arrived", arrived.dayMonthShort)) { Circle().fill(Palette.ink).frame(width: 15, height: 15) }
                sign(T("receipt.legend.today")) { Circle().strokeBorder(Palette.ink, lineWidth: 1.6).frame(width: 15, height: 15) }
            }
        }
    }

    /// Zeitraum, wie ihn der Satz im Brief nennt.
    private var periodText: String {
        DeadlineRules.periodText(amount: Int(deadline.periodAmount.rounded()), unit: deadline.periodUnit)
    }

    private func sign<Mark: View>(_ text: String, @ViewBuilder mark: () -> Mark) -> some View {
        HStack(spacing: 9) {
            mark().accessibilityHidden(true)
            Text(text).font(.post(size: 17)).foregroundStyle(Palette.ink).fixedSize(horizontal: false, vertical: true)
        }
    }

    /// Verschobenes Ende, unsicherer Zeitraum, Werktage und der Stand der Regel.
    private func notes(_ plan: DeadlineRules.Plan) -> some View {
        VStack(alignment: .leading, spacing: 10) {
            if plan.periodDiffers { WarningText(T("deadline.differs.period")) }
            if plan.wasMoved || plan.periodDiffers { Text(plan.calculation).foregroundStyle(Palette.ink) }
            if QuotePeriod.countsWorkdays(deadline.quote) { Text(T("deadline.workdays")) }
            Text(T("deadline.rule", DeadlineRules.asOf))
        }
        .font(.post(size: 14, like: .footnote))
        .foregroundStyle(Palette.soft)
        .lineSpacing(2)
        .fixedSize(horizontal: false, vertical: true)
    }
}

/// Sechs Wochen zum Antippen. Kräftig sind nur zwei Tage: schwarzer Punkt = angekommen, Marker = Ende der Frist.
/// Dazwischen läuft der Strich dünn unter den Tagen.
struct ArrivalCalendar: View {
    @ScaledMetric(relativeTo: .body) private var daySize: CGFloat = 18
    let grid: ArrivalDays
    let onPick: (Date) -> Void

    private var rowHeight: CGFloat { max(44, min(daySize, 25) + 26) }
    private var weekdayNames: [String] {
        let formatter = DateFormatter()
        formatter.locale = AppLang.locale
        let names = formatter.shortStandaloneWeekdaySymbols ?? []
        guard names.count == 7 else { return [] }
        return Array(names[1...]) + [names[0]]
    }

    var body: some View {
        VStack(spacing: 0) {
            HStack(spacing: 0) {
                ForEach(weekdayNames, id: \.self) { name in
                    Text(name).font(.post(fixed: 14, strong: false)).foregroundStyle(Palette.soft)
                        .lineLimit(1).minimumScaleFactor(0.7)
                        .frame(maxWidth: .infinity)
                }
            }
            .frame(height: 26)
            .accessibilityHidden(true)
            ForEach(0..<grid.weeks, id: \.self) { week in
                HStack(spacing: 0) {
                    ForEach(Array(grid.week(week).enumerated()), id: \.offset) { index, day in
                        cell(day, isFirst: week == 0 && index == 0)
                    }
                }
                .frame(height: rowHeight)
                .background { band(week) }
            }
        }
    }

    @ViewBuilder
    private func band(_ week: Int) -> some View {
        if let columns = grid.band(inWeek: week) {
            let endsHere = grid.week(week)[columns.upperBound] == grid.end
            GeometryReader { proxy in
                let column: CGFloat = proxy.size.width / 7
                let from: CGFloat = CGFloat(columns.lowerBound) * column
                let to: CGFloat = CGFloat(columns.upperBound + 1) * column
                let lineEnd: CGFloat = endsHere ? to - column + 6 : to
                MarkerPath.line(from: from, to: lineEnd, midY: proxy.size.height / 2 + 18, width: 5, seed: CGFloat(week + 2))
                    .fill(Palette.marker)
                if endsHere {
                    MarkerPath.line(from: to - column + 1, to: to - 1, midY: proxy.size.height / 2, width: 41, seed: CGFloat(week + 3))
                        .fill(Palette.marker)
                }
            }
        }
    }

    private func cell(_ day: Date, isFirst: Bool) -> some View {
        let isArrived = day == grid.arrived
        let isEnd = day == grid.end
        let number = Calendar.current.component(.day, from: day)
        let size: CGFloat = min(daySize, 25)
        let color: Color = isArrived ? Palette.onInk : isEnd ? Palette.markerInk : grid.isSelectable(day) || grid.isInPeriod(day) ? Palette.ink : Palette.soft
        return Button { onPick(day) } label: {
            Text(isFirst || number == 1 ? monthStart(day) : "\(number)")
                .font(.post(fixed: isEnd ? size + 6 : isFirst || number == 1 ? size - 2 : size, strong: isArrived || isEnd))
                .lineLimit(1)
                .minimumScaleFactor(0.6)
                .foregroundStyle(color)
                .frame(maxWidth: .infinity, maxHeight: .infinity)
                .background {
                    if isArrived { Circle().fill(Palette.button).frame(width: 42, height: 42) }
                    if day == grid.today { Circle().strokeBorder(ringColor(isArrived, isEnd), lineWidth: 1.6).frame(width: 32, height: 32) }
                }
                .contentShape(Rectangle())
        }
        .buttonStyle(DayStyle())
        .disabled(!grid.isSelectable(day))
        .accessibilityLabel(day.dayMonthYear)
        .accessibilityValue(isEnd ? T("receipt.legend.end.voice") : day == grid.today ? T("receipt.legend.today") : "")
        .accessibilityAddTraits(isArrived ? [.isSelected] : [])
    }

    private func ringColor(_ isArrived: Bool, _ isEnd: Bool) -> Color {
        isArrived ? Palette.onInk : isEnd ? Palette.markerInk : Palette.ink
    }

    /// „1.12.“ beim ersten Tag eines Monats und ganz oben links.
    private func monthStart(_ day: Date) -> String {
        day.formatted(Date.FormatStyle(locale: AppLang.locale).day().month(.defaultDigits))
    }
}

/// Tag im Kalender: anders als `.plain` verblasst er gesperrt nicht, sonst sind die Zahlen bis zur Frist kaum lesbar.
private struct DayStyle: ButtonStyle {
    func makeBody(configuration: Configuration) -> some View {
        configuration.label.opacity(configuration.isPressed ? 0.5 : 1)
    }
}
