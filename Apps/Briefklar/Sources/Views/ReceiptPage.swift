import SwiftUI
import PhotoCore

/// „Wann kam der Brief an?“ Freiwillig: Das Hauptdatum zählt ab dem Briefdatum und bleibt. Der angetippte Tag zeigt nur, bis wann es nach
/// dieser Angabe ginge. Nur ohne lesbares Briefdatum rechnet die Frist ab diesem Tag.
struct ReceiptPage: View {
    @Environment(\.today) private var today
    @ScaledMetric(relativeTo: .largeTitle) private var endSize: CGFloat = 40
    @ScaledMetric(relativeTo: .title) private var titleSize: CGFloat = 28
    @Bindable var item: LetterCase
    let analysis: LetterAnalysis
    let deadline: LetterAnalysis.Deadline
    let onBack: () -> Void
    let onSave: () -> Void
    @State private var choice: ArrivalChoice

    init(item: LetterCase, analysis: LetterAnalysis, deadline: LetterAnalysis.Deadline, onBack: @escaping () -> Void, onSave: @escaping () -> Void) {
        _item = Bindable(wrappedValue: item)
        self.analysis = analysis
        self.deadline = deadline
        self.onBack = onBack
        self.onSave = onSave
        let letterDate = analysis.letterDay(now: item.createdAt)
        let suggested = letterDate.map {
            DeadlineRules.suggestedReceipt(letterDate: $0, country: item.rulesCountry, senderKind: item.senderKind, quote: deadline.quote, now: item.createdAt)
        }
        var choice = ArrivalChoice(country: item.rulesCountry, senderKind: item.senderKind, quote: deadline.quote, suggested: suggested,
                                   known: item.receivedAt, answer: ScreenshotSupport.deposit)
        if let later = ScreenshotSupport.laterDays, let day = suggested.flatMap({ Calendar.current.date(byAdding: .day, value: later, to: $0) }) { choice.pick(min(day, item.createdAt)) }
        _choice = State(initialValue: choice)
    }

    private var arrived: Date? { choice.arrived }

    private var letterDate: Date? { analysis.letterDay(now: item.createdAt) }

    /// Förmlich zugestellt: Der Tag auf dem Umschlag zählt.
    private var isFormal: Bool {
        item.rulesCountry == "DE" && (QuotePeriod.isFormalDelivery(deadline.quote) || ["court", "police"].contains(item.senderKind))
    }

    private var explanations: [String] {
        [letterDate == nil ? T("receipt.body.noDate") : T("receipt.body"), T("receipt.mailbox")] + (isFormal ? [T("receipt.body.formal")] : [])
    }

    private var buttonTitle: String {
        if choice.asks, choice.answer == .open { return T("deposit.first") }
        guard arrived != nil else { return T("receipt.pick") }
        guard letterDate == nil, let date = plan.date else { return T("receipt.save") }
        return T("receipt.take", date.dayMonth)
    }

    private var plan: DeadlineRules.Plan {
        DeadlineRules.plan(for: deadline, letterDate: letterDate, senderKind: analysis.sender.kind, receivedAt: arrived,
                           country: item.rulesCountry, now: item.createdAt)
    }

    var body: some View {
        let plan = self.plan
        let grid = ArrivalDays(letterDate: letterDate, arrived: arrived, end: plan.date, today: today)
        SubPage(title: "", onBack: onBack) {
            Text(T("receipt.title"))
                .font(.post(fixed: min(titleSize, 42))).foregroundStyle(Palette.ink)
                .fixedSize(horizontal: false, vertical: true)
                .accessibilityAddTraits(.isHeader)
            if choice.asks { depositQuestion.padding(.top, 14) }
            result(plan, showsToday: grid.days.contains(grid.today)).padding(.top, 12)
            ArrivalCalendar(grid: grid) { day in
                Haptics.tick()
                choice.pick(Letters.noon(day))
            }
            .padding(.horizontal, -Post.margin / 2)
            .padding(.top, 10)
            notes(plan).padding(.top, 12)
        } foot: {
            Button(buttonTitle) {
                guard choice.canTake, let arrived else { return }
                item.confirmReceipt(Letters.noon(arrived))
                Haptics.success()
                onSave()
            }
            .buttonStyle(.ink)
            .disabled(!choice.canTake)
            .opacity(choice.canTake ? 1 : 0.5)
        }
    }

    /// Wer einen hinterlegten Brief abholt, tippt sonst den Abholtag an, und die Frist endet zu spät.
    private var depositQuestion: some View {
        VStack(alignment: .leading, spacing: 10) {
            Text(T("deposit.question")).font(.post(size: 17, strong: true)).foregroundStyle(Palette.ink)
            ChoiceRows(options: [Choice(id: "no", title: T("deposit.no")), Choice(id: "yes", title: T("deposit.yes"))],
                       selection: Binding(get: { choice.answer.rawValue }, set: { choice.reply(ArrivalChoice.Answer(rawValue: $0) ?? .open) }))
            if choice.wasDeposited {
                WarningText(choice.depositText)
                if letterDate != nil {
                    Button(T("deposit.unknown")) {
                        item.clearReceipt()
                        onSave()
                    }
                    .buttonStyle(.textLink)
                }
            }
        }
        .fixedSize(horizontal: false, vertical: true)
    }

    /// Ankunftstag und Frist, darunter das Ende nach der Angabe, dann sofort der Kalender. Punkt, Ring und Marker sind dieselben Zeichen wie dort.
    private func result(_ plan: DeadlineRules.Plan, showsToday: Bool) -> some View {
        VStack(alignment: .leading, spacing: 12) {
            ViewThatFits(in: .horizontal) {
                HStack(spacing: 18) { signs(showsToday: showsToday) }
                VStack(alignment: .leading, spacing: 8) { signs(showsToday: showsToday) }
            }
            if let end = plan.date {
                MarkedDate(text: T("receipt.legend.end.plain", end.dayMonthShort), isOpen: plan.isEstimated,
                           font: .post(fixed: min(endSize, 52)), extra: 2, seed: 4)
                    .accessibilityElement(children: .combine)
            }
            if let stated = plan.stated, let end = plan.date {
                Text(stated > end ? T("safe.stated", stated.dayMonth) : T("safe.stated.same")).font(.post(size: 17, strong: true)).foregroundStyle(Palette.ink)
            }
            if plan.periodDiffers { WarningText(T("deadline.differs.period")) }
        }
        .fixedSize(horizontal: false, vertical: true)
    }

    @ViewBuilder
    private func signs(showsToday: Bool) -> some View {
        if let arrived { sign(T("receipt.legend.arrived", arrived.dayMonthShort), strong: true) { Circle().fill(Palette.ink) } }
        if showsToday { sign(T("receipt.legend.today"), strong: false) { Circle().strokeBorder(Palette.ink, lineWidth: 1.6) } }
    }

    private func sign<Mark: View>(_ text: String, strong: Bool, @ViewBuilder mark: () -> Mark) -> some View {
        HStack(spacing: 9) {
            mark().frame(width: 15, height: 15).accessibilityHidden(true)
            Text(text).font(.post(size: 17, strong: strong)).foregroundStyle(Palette.ink)
        }
    }

    /// Welcher Tag zählt, Hinweis auf Werktage und zum Aufklappen die Rechnung mit dem Stand der Regel.
    private func notes(_ plan: DeadlineRules.Plan) -> some View {
        VStack(alignment: .leading, spacing: 10) {
            if !choice.wasDeposited { ForEach(explanations, id: \.self) { Text($0).font(.post(size: 17)).foregroundStyle(Palette.ink).lineSpacing(3) } }
            if QuotePeriod.countsWorkdays(deadline.quote) {
                Text(T("deadline.workdays")).font(.post(.subheadline)).foregroundStyle(Palette.ink).lineSpacing(2)
            }
            DisclosureGroup {
                VStack(alignment: .leading, spacing: 8) {
                    if !plan.calculation.isEmpty { Text(plan.calculation).foregroundStyle(Palette.ink) }
                    if !plan.statedCalculation.isEmpty { Text(plan.statedCalculation).foregroundStyle(Palette.ink) }
                    Text(T("deadline.rule", DeadlineRules.asOf)).foregroundStyle(Palette.soft)
                }
                .font(.post(.subheadline))
                .lineSpacing(2)
                .frame(maxWidth: .infinity, alignment: .leading)
                .padding(.bottom, 8)
            } label: {
                Text(T("receipt.calc")).font(.post(size: 17)).foregroundStyle(Palette.ink)
                    .frame(minHeight: 44)
            }
            .tint(Palette.soft)
            .overlay(alignment: .top) { Rule() }
        }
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
