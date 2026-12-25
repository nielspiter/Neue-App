import SwiftUI
import SwiftData
import PhotoCore

/// Inhalt eines Briefs: gleich im Ergebnis nach dem Foto und später in der Ablage.
struct LetterPage: View {
    @Environment(\.modelContext) private var context
    @Environment(BadgeStore.self) private var badges
    @Environment(\.today) private var today
    @Bindable var item: LetterCase
    let analysis: LetterAnalysis
    let images: [UIImage]
    /// Erinnerungen und Abhaken erst, wenn der Brief gespeichert ist (Beispiel-Brief: nicht).
    var isSaved = true
    var onReminderState: (ReminderState) -> Void = { _ in }
    let onCompleteStep: () -> Void
    let onUndoStep: () -> Void

    @State private var showPages = false
    @State private var showCalendar = false
    @State private var editDeadline = false
    @State private var searched = false

    private var spots: [QuoteSpot?] { item.spots ?? [] }
    private var mainSpot: QuoteSpot? { spots.first ?? nil }
    private var plan: DeadlineRules.Plan { item.rule(for: analysis.deadline, in: analysis) }
    /// Die Frist, die am Ankunftstag hängt (die wichtigste zuerst).
    private var receiptDeadline: LetterAnalysis.Deadline? {
        guard !item.isClosed, !item.deadlineManual else { return nil }
        return analysis.allDeadlines.first { item.rule(for: $0, in: analysis).asksForReceipt }
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 24) {
            LetterHeader(analysis: analysis)
            // Zweifel am Brief zuerst: noch vor Frist und Betrag.
            ScamBlock(signs: ScamCheck.signs(for: analysis, country: item.rulesCountry))
            LetterHero(
                image: heroImage, spot: mainSpot, dateText: dateText, action: actionText, detail: detailText,
                isUrgent: isUrgent, isTorn: item.isClosed, onOpenPages: { showPages = true }
            )
            .zIndex(1)
            if item.isClosed { closedLine }
            if !analysis.inOneSentence.isEmpty {
                Text(analysis.inOneSentence)
                    .font(.post(.title3, strong: true))
                    .foregroundStyle(Palette.ink)
                    .fixedSize(horizontal: false, vertical: true)
                    .readingDirection(of: analysis.inOneSentence)
            }
            deadlineReason
            if let receiptDeadline { ReceiptBlock(item: item, quote: receiptDeadline.quote, onChange: save) }
            if !item.isClosed { deadlineActions }
            AnswersBlock(questions: item.questions)
            otherDeadlines
            details
        }
        .task(id: images.count) { await findQuotes() }
        .sheet(isPresented: $editDeadline) {
            DeadlineEditor(item: item, onSave: save)
        }
        .sheet(isPresented: $showCalendar) {
            if let date = item.deadline {
                CalendarSheet(title: calendarTitle, date: date, time: item.mainTime, notes: analysis.deadline.description) { showCalendar = false }
                    .ignoresSafeArea()
            }
        }
        .fullScreenCover(isPresented: $showPages) {
            PagesViewer(pages: images) { showPages = false }
        }
    }

    // MARK: Abriss

    private var heroImage: UIImage? {
        if let mainSpot, images.indices.contains(mainSpot.page) { return images[mainSpot.page] }
        return images.first
    }

    private var isAppointment: Bool { analysis.deadline.kind == "appear" }

    private var calendarTitle: String {
        if item.deadlineIsOpen { return T("calendar.title.open", item.title) }
        return isAppointment ? T("calendar.title.appear", item.title) : T("calendar.title", item.title)
    }

    private var days: Int? { item.deadline.map { Letters.daysLeft(until: $0, now: today) } }
    private var isUrgent: Bool { !item.isClosed && (days.map { Letters.isUrgent(days: $0) } ?? false) }

    private var dateText: String {
        switch item.mainDeadline {
        case .dated(let date):
            return isAppointment ? T("hero.on", date.dayMonth) : T("hero.by", date.dayMonth)
        case .missingQuote, .noPeriod: return T("hero.unclear")
        case .none: return T("deadline.none.title")
        }
    }

    private var actionText: String {
        guard item.deadline != nil else { return "" }
        let action = Letters.actionText(analysis.deadline, in: analysis)
        guard let time = item.mainTime else { return action }
        return "\(time.text)\n\(action)"
    }

    private var detailText: String {
        switch item.mainDeadline {
        case .dated:
            let text = Letters.countdownText(days ?? 0, isAppointment: isAppointment).sentenceStart
            return item.deadlineIsOpen ? T("deadline.estimated.short", text) : text
        case .missingQuote: return T("deadline.notFound.body")
        case .noPeriod: return T("deadline.noPeriod.body")
        case .none: return T("deadline.none.body")
        }
    }

    private var closedLine: some View {
        Text(T("detail.closed.banner", (item.closedAt ?? .now).dayMonthYear))
            .font(.post(.title3, strong: true))
            .foregroundStyle(Palette.ink)
    }

    // MARK: Woher kommt die Frist

    private var deadlineReason: some View {
        VStack(alignment: .leading, spacing: 10) {
            QuoteText(quote: analysis.deadline.quote, isFound: mainSpot != nil, isSearching: !searched && item.spots == nil && !images.isEmpty,
                      hasPhoto: !images.isEmpty)
            if item.deadline != nil {
                if item.deadlineManual {
                    note(T("deadline.manual"))
                } else {
                    if plan.dateDiffers && item.deadlineIsOpen { warning(T("deadline.differs")) }
                    if plan.periodDiffers && item.deadlineIsOpen { warning(T("deadline.differs.period")) }
                    if !plan.calculation.isEmpty { note(plan.calculation) }
                    if !plan.calculation.isEmpty && analysis.deadline.basis != "fixed_date" { note(T("deadline.rule", DeadlineRules.asOf)) }
                    if analysis.deadline.basis != "fixed_date" && QuotePeriod.countsWorkdays(analysis.deadline.quote) { note(T("deadline.workdays")) }
                }
            }
        }
    }

    private func note(_ text: String) -> some View {
        Text(text)
            .font(.post(.subheadline))
            .foregroundStyle(Palette.soft)
            .fixedSize(horizontal: false, vertical: true)
    }

    private func warning(_ text: String) -> some View {
        Text(text)
            .font(.post(.body))
            .foregroundStyle(Palette.urgent)
            .fixedSize(horizontal: false, vertical: true)
    }

    private var deadlineActions: some View {
        VStack(alignment: .leading, spacing: 0) {
            if isSaved, !item.dueDates.isEmpty {
                Perforation()
                ReminderRow(item: item, onState: onReminderState)
            }
            Perforation()
            if item.deadline != nil {
                ActionRow(title: T("deadline.calendar")) { showCalendar = true }
                Perforation()
            }
            ActionRow(title: item.deadline == nil ? T("deadline.add") : T("deadline.edit")) { editDeadline = true }
            Perforation()
        }
    }

    @ViewBuilder
    private var otherDeadlines: some View {
        ForEach(Array(analysis.otherDeadlines.enumerated()), id: \.offset) { index, other in
            OtherDeadline(deadline: other, plan: item.rule(for: other, in: analysis),
                          isFound: spots.indices.contains(index + 1) && spots[index + 1] != nil,
                          hasPhoto: !images.isEmpty, isClosed: item.isClosed)
        }
    }

    // MARK: Rest des Briefs

    @ViewBuilder
    private var details: some View {
        PlainWords(analysis: analysis)
        if !item.steps.isEmpty {
            StepsBlock(steps: item.steps, completed: item.isClosed ? item.steps.count : item.completedSteps,
                       canComplete: isSaved && !item.isClosed, onComplete: onCompleteStep, onUndo: onUndoStep)
        }
        FactsBlock(amounts: analysis.amounts, references: analysis.references, item: item)
            .id("facts")
        ReplyBlock(item: item, analysis: analysis, onUsed: { badges.evaluate("replied", when: isSaved) })
        TermsBlock(terms: analysis.terms)
        HelpBlock(help: analysis.help, country: item.rulesCountry)
        if !analysis.note.isEmpty {
            Text(analysis.note)
                .font(.post(.subheadline))
                .foregroundStyle(Palette.soft)
                .readingDirection(of: analysis.note)
        }
    }

    private func save() { try? context.save() }

    /// Sucht die Fristsätze einmal auf dem iPhone in den Fotos und merkt sich das Ergebnis.
    private func findQuotes() async {
        guard item.spots == nil, !images.isEmpty else { return }
        let quotes = analysis.allDeadlines.map(\.quote)
        guard quotes.contains(where: { !$0.isEmpty }) else {
            searched = true
            return
        }
        let found = await QuoteFinder.locate(quotes, in: images)
        guard !Task.isCancelled else { return }
        item.spots = found
        searched = true
        save()
    }
}

/// Zeile zum Antippen: blauer Text, Pfeil.
struct ActionRow: View {
    let title: String
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            HStack(spacing: 12) {
                Text(title).font(.post(.body)).multilineTextAlignment(.leading)
                Spacer(minLength: 0)
                Image(systemName: "chevron.right").font(.footnote.weight(.semibold)).accessibilityHidden(true)
            }
            .foregroundStyle(Palette.blue)
            .frame(maxWidth: .infinity, minHeight: 56)
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
    }
}

/// Erinnerung mit dem, was wirklich gilt: geplant an …, noch nicht erlaubt, zu spät.
struct ReminderRow: View {
    @Environment(\.scenePhase) private var scenePhase
    @Environment(\.openURL) private var openURL
    @Environment(\.modelContext) private var context
    @Bindable var item: LetterCase
    var onState: (ReminderState) -> Void = { _ in }
    @State private var state: ReminderState?

    /// Ändert sich eine Frist, wird neu geplant.
    private var key: String {
        guard item.modelContext != nil else { return "" }
        return item.dueDates.map { "\(Letters.dayString($0.date))\($0.isOpen)" }.joined() + "\(scenePhase == .active)"
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 2) {
            switch state {
            case .denied:
                Text(T("remind.denied")).font(.post(.body)).fixedSize(horizontal: false, vertical: true)
                Button(T("remind.settings")) {
                    if let url = URL(string: UIApplication.openNotificationSettingsURLString) { openURL(url) }
                }
                .buttonStyle(.textLink)
            case .tooLate:
                Text(T("remind.late")).font(.post(.body)).foregroundStyle(Palette.soft).fixedSize(horizontal: false, vertical: true)
            case .ask:
                Button(T("remind.ask")) { turn(on: true) }.buttonStyle(.textLink)
            default:
                Toggle(isOn: Binding(get: { isPlanned }, set: { turn(on: $0) })) {
                    VStack(alignment: .leading, spacing: 2) {
                        Text(T("detail.reminders")).font(.post(.body))
                        if case .planned(let date) = state {
                            Text(T("remind.next", date.dayAndTime)).font(.post(.subheadline)).foregroundStyle(Palette.soft)
                        }
                    }
                }
                .tint(Palette.blue)
                .disabled(state == nil)
            }
        }
        .padding(.vertical, 8)
        .frame(maxWidth: .infinity, minHeight: 56, alignment: .leading)
        .task(id: key) { set(await ReminderPlan.sync(item)) }
    }

    private var isPlanned: Bool {
        if case .planned = state { return true }
        return false
    }

    private func set(_ new: ReminderState) {
        guard !Task.isCancelled else { return }
        state = new
        onState(new)
    }

    private func turn(on: Bool) {
        Task {
            if on {
                set(await ReminderPlan.enable(item))
            } else {
                item.remindersOn = false
                set(await ReminderPlan.sync(item))
            }
            try? context.save()
        }
    }
}

/// „Wann kam der Brief an?“ Davon hängt bei vielen Bescheiden die Frist ab.
struct ReceiptBlock: View {
    @Bindable var item: LetterCase
    let quote: String
    let onChange: () -> Void
    @State private var picked = Date.now

    private var letterDate: Date? { item.analysis?.dateOfLetter }
    private var earliest: Date { min(letterDate ?? .distantPast, .now) }

    /// Welche Regel für den Ankunftstag gilt, in einem Satz.
    private var hint: String {
        guard item.rulesCountry == "DE" else { return T("receipt.body") }
        if QuotePeriod.isFormalDelivery(quote) || ["court", "police"].contains(item.senderKind) { return T("receipt.body.formal") }
        return DeadlineRules.postalRuleKinds.contains(item.senderKind) ? T("receipt.body.post4") : T("receipt.body")
    }

    var body: some View {
        PlainSection(title: T("receipt.title")) {
            Text(hint)
                .font(.post(.body)).foregroundStyle(Palette.soft).fixedSize(horizontal: false, vertical: true)
            DatePicker(T("receipt.date"), selection: Binding(get: { picked }, set: { confirm($0) }), in: earliest...Date.now, displayedComponents: .date)
                .font(.post(.body, strong: true))
                .tint(Palette.blue)
                .frame(minHeight: 44)
                .environment(\.locale, AppLang.locale)
            if item.receivedAt == nil {
                Button(T("receipt.ok")) { confirm(picked) }.buttonStyle(.textLink)
            } else {
                Text(T("receipt.done")).font(.post(.subheadline)).foregroundStyle(Palette.soft)
            }
        }
        .onAppear {
            picked = item.receivedAt ?? DeadlineRules.suggestedReceipt(letterDate: letterDate, country: item.rulesCountry, senderKind: item.senderKind,
                                                                                quote: quote, now: item.createdAt)
        }
    }

    private func confirm(_ day: Date) {
        picked = day
        Haptics.tick()
        item.confirmReceipt(Letters.noon(day))
        onChange()
    }
}

/// Der Fristsatz im Wortlaut, mit ehrlichem Hinweis, wenn er auf dem Foto nicht sicher zu finden war.
struct QuoteText: View {
    let quote: String
    let isFound: Bool
    let isSearching: Bool
    let hasPhoto: Bool

    var body: some View {
        if !quote.isEmpty {
            VStack(alignment: .leading, spacing: 6) {
                Text("„\(quote)“")
                    .font(.post(.body))
                    .foregroundStyle(Palette.ink)
                    .textSelection(.enabled)
                    .readingDirection(of: quote)
                if !isFound && !isSearching && hasPhoto {
                    Text(T("quote.notFound"))
                        .font(.post(.subheadline))
                        .foregroundStyle(Palette.urgent)
                        .fixedSize(horizontal: false, vertical: true)
                }
            }
        }
    }
}

/// Weitere Frist im selben Brief, mit eigener Stelle und Rechnung.
struct OtherDeadline: View {
    let deadline: LetterAnalysis.Deadline
    let plan: DeadlineRules.Plan
    let isFound: Bool
    let hasPhoto: Bool
    let isClosed: Bool
    @Environment(\.today) private var today

    private var dateText: String {
        guard let date = plan.date else { return T("hero.unclear") }
        let text = deadline.kind == "appear" ? T("hero.on", date.dayMonth) : T("hero.by", date.dayMonth)
        if let time = deadline.time { return "\(text), \(time.text)" }
        return plan.isEstimated ? T("deadline.estimated.short", text) : text
    }

    var body: some View {
        PlainSection(title: T("deadline.also", Letters.deadlineKindLabel(deadline.kind))) {
            Text(dateText)
                .font(.post(.title2, strong: true))
                .foregroundStyle(isClosed ? Palette.ink : Letters.tint(days: plan.date.map { Letters.daysLeft(until: $0, now: today) }))
                .fixedSize(horizontal: false, vertical: true)
            if plan.date == nil {
                Text(plan.missingQuote ? T("deadline.notFound.body") : T("deadline.noPeriod.body"))
                    .font(.post(.body)).foregroundStyle(Palette.soft).fixedSize(horizontal: false, vertical: true)
            }
            if !deadline.description.isEmpty {
                Text(deadline.description).font(.post(.body)).readingDirection(of: deadline.description)
            }
            QuoteText(quote: deadline.quote, isFound: isFound, isSearching: true, hasPhoto: hasPhoto)
            if !plan.calculation.isEmpty {
                Text(plan.calculation).font(.post(.subheadline)).foregroundStyle(Palette.soft).fixedSize(horizontal: false, vertical: true)
            }
        }
    }
}
