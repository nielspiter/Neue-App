import SwiftUI
import PhotoCore

/// „Kam der Brief später an?“ Davon hängt bei vielen Bescheiden die Frist ab. Ein Tipp auf den Tag rechnet sofort neu.
struct ReceiptPage: View {
    @Environment(\.today) private var today
    @ScaledMetric(relativeTo: .largeTitle) private var endSize: CGFloat = 40
    @ScaledMetric(relativeTo: .title2) private var arrivedSize: CGFloat = 24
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
        SubPage(title: title, onBack: onBack) {
            result(plan)
            Text(explanation)
                .font(.post(size: 17)).foregroundStyle(Palette.ink).lineSpacing(3)
                .fixedSize(horizontal: false, vertical: true)
                .padding(.top, 12)
            ArrivalCalendar(grid: grid) { day in
                Haptics.tick()
                picked = Letters.noon(day)
            }
            .padding(.horizontal, -Post.margin / 2)
            .padding(.top, 12)
            notes(showsToday: grid.days.contains(grid.today)).padding(.top, 14)
        } foot: {
            Button(plan.date.map { T("receipt.take", $0.dayMonth) } ?? T("receipt.ok")) {
                item.confirmReceipt(Letters.noon(arrived))
                Haptics.success()
                onSave()
            }
            .buttonStyle(.ink)
        }
    }

    /// Das Ergebnis zuerst und groß: angekommen, Frist, dann ganz sichtbar, wie gerechnet wurde (auch Wochenende und Feiertag).
    /// Punkt und Marker sind dieselben Zeichen wie im Kalender darunter.
    private func result(_ plan: DeadlineRules.Plan) -> some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack(spacing: 9) {
                Circle().fill(Palette.ink).frame(width: 15, height: 15).accessibilityHidden(true)
                Text(T("receipt.legend.arrived", arrived.dayMonthShort))
                    .font(.post(fixed: min(arrivedSize, 40))).foregroundStyle(Palette.ink)
            }
            if let end = plan.date {
                MarkedDate(text: T("receipt.legend.end.plain", end.dayMonthShort), isOpen: isGuess || plan.periodDiffers,
                           font: .post(fixed: min(endSize, 52)), extra: 2, seed: 4)
                    .accessibilityElement(children: .combine)
            }
            if !plan.calculation.isEmpty {
                Text(plan.calculation).font(.post(.subheadline)).foregroundStyle(Palette.ink).lineSpacing(2)
            }
            if plan.periodDiffers { WarningText(T("deadline.differs.period")) }
        }
        .fixedSize(horizontal: false, vertical: true)
    }

    /// Der Tag ist noch ein Vorschlag: weder bestätigt noch angetippt.
    private var isGuess: Bool { item.receivedAt == nil && picked == nil }

    /// Was der Ring im Kalender heißt, Werktage und der Stand der Regel.
    private func notes(showsToday: Bool) -> some View {
        VStack(alignment: .leading, spacing: 10) {
            if showsToday {
                HStack(spacing: 9) {
                    Circle().strokeBorder(Palette.ink, lineWidth: 1.6).frame(width: 15, height: 15).accessibilityHidden(true)
                    Text(T("receipt.legend.today")).foregroundStyle(Palette.ink)
                }
            }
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
