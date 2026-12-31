import SwiftUI
import SwiftData
import PhotoCore

/// Zeigt die gewählte Unterseite eines Briefs.
struct LetterPartView: View {
    @Environment(\.modelContext) private var context
    @Environment(\.keep) private var keep
    @Environment(BadgeStore.self) private var badges
    @Bindable var item: LetterCase
    let analysis: LetterAnalysis
    let hasPhoto: Bool
    var isSaved = true
    let stop: Stop
    var asksLeft = 0
    var onAsk: (String) -> Void = { _ in }
    let onOpen: (Stop) -> Void
    let onBack: () -> Void
    let onCompleteStep: () -> Void
    let onUndoStep: () -> Void

    var body: some View {
        switch stop {
        case .part(let part): page(part)
        case .other(let index):
            if analysis.otherDeadlines.indices.contains(index) { other(index) }
        case .letter: EmptyView()
        }
    }

    @ViewBuilder
    private func page(_ part: LetterPart) -> some View {
        switch part {
        case .words:
            WordsPage(item: item, analysis: analysis, isSaved: isSaved, onOpen: onOpen, onBack: onBack,
                      onCompleteStep: onCompleteStep, onUndoStep: onUndoStep)
        case .receipt:
            if let deadline = item.receiptDeadline(in: analysis) {
                ReceiptPage(item: item, analysis: analysis, deadline: deadline, onBack: onBack) {
                    save()
                    onBack()
                }
            } else {
                // Inzwischen von Hand gesetzt oder erledigt: Es gibt nichts mehr zu fragen.
                Color.clear.onAppear(perform: onBack)
            }
        case .deadline:
            DeadlinePage(item: item, analysis: analysis, isFound: isFound(0), hasPhoto: hasPhoto, isSaved: isSaved, onOpen: onOpen, onBack: onBack, onSave: save)
        case .facts:
            SubPage(title: T("result.facts"), onBack: onBack) {
                ScamBlock(item: item, analysis: analysis)
                if item.isDoubtful { ClaimHeading() }
                FactsBlock(amounts: analysis.amounts, references: analysis.references, item: item)
            }
        case .reply:
            SubPage(title: T("reply.title"), onBack: onBack) {
                ReplyBlock(item: item, analysis: analysis)
            } foot: {
                ReplyButton(item: item, analysis: analysis) { badges.evaluate("replied", when: isSaved) }
            }
        case .ask:
            SubPage(title: T("ask.title"), onBack: onBack) {
                AskBlock(asksLeft: asksLeft, suggestions: [T("ask.suggest.1"), T("ask.suggest.2"), T("ask.suggest.3")], onAsk: onAsk)
            }
        }
    }

    private func isFound(_ index: Int) -> Bool {
        guard let spots = item.spots, spots.indices.contains(index) else { return false }
        return spots[index] != nil
    }

    private func save() { keep(context) }

    private func other(_ index: Int) -> some View {
        let deadline = analysis.otherDeadlines[index]
        return SubPage(title: deadline.kind == "objection" ? T("row.disagree") : Letters.deadlineKindLabel(deadline.kind).sentenceStart, onBack: onBack) {
            if item.hidesDemand(deadline.kind) { ScamBlock(item: item, analysis: analysis) }
            OtherDeadline(deadline: deadline, about: LinkTask.safe(deadline.description, in: analysis), letterDate: analysis.letterDay(now: item.createdAt), plan: item.rule(for: deadline, in: analysis), hidesDemand: item.hidesDemand(deadline.kind), isFound: isFound(index + 1), hasPhoto: hasPhoto)
            if item.receivedAt == nil, item.receiptDeadline(in: analysis) != nil, item.rule(for: deadline, in: analysis).asksForReceipt {
                let needsDay = item.rule(for: deadline, in: analysis).needsDay
                PostRow(title: T("receipt.title"), detail: needsDay ? T("row.receipt.needed") : T("row.receipt.optional"), strong: needsDay) { onOpen(.part(.receipt)) }.padding(.top, 20)
            }
            if item.canConfirm(item.rule(for: deadline, in: analysis)) {
                Text(T("deadline.other.check")).font(.post(size: 17)).foregroundStyle(Palette.ink).lineSpacing(3)
                    .fixedSize(horizontal: false, vertical: true).padding(.top, 20)
                PostRow(title: T("deadline.confirm"), strong: true) {
                    Haptics.success()
                    item.confirm(deadline)
                    save()
                    // Sonst sagte die Mitteilung weiter „voraussichtlich“.
                    if isSaved { Task { await ReminderPlan.sync(item) } }
                }
                .padding(.top, 10)
            }
            if deadline.kind == "objection" {
                RemedyChoice(item: item, deadline: deadline).padding(.top, 20)
                let plan = item.rule(for: deadline, in: analysis)
                RemedyBlock(deadline: deadline, until: plan.date, isEstimated: plan.isEstimated, country: item.rulesCountry).padding(.vertical, 20)
                if Remedy.find(for: deadline)?.hasTemplate ?? true {
                    PostRow(title: T("move.reply"), detail: Remedy.label(for: deadline)) { onOpen(.part(.reply)) }
                }
                HelpBlock(help: analysis.neededHelp, country: item.rulesCountry).padding(.top, 20)
            }
        }
    }
}

/// „In einfachen Worten“: Frist, Erklärung, was sonst passiert und die nächsten Schritte.
struct WordsPage: View {
    static let detailedKey = "briefklar.detailed"
    @AppStorage(WordsPage.detailedKey) private var detailed = true
    @ScaledMetric(relativeTo: .title) private var dateSize: CGFloat = 28
    @State private var reader = ReadAloud()
    @State private var reminder: ReminderState?
    @Bindable var item: LetterCase
    let analysis: LetterAnalysis
    let isSaved: Bool
    let onOpen: (Stop) -> Void
    let onBack: () -> Void
    let onCompleteStep: () -> Void
    let onUndoStep: () -> Void

    private var isDoubtful: Bool { item.isDoubtful }
    private var isAppointment: Bool { analysis.deadline.kind == "appear" }
    /// „Bis 15. Januar Warnzeichen: erst prüfen.“ Damit fehlt die Frist auch beim Vorlesen nicht.
    private var due: String {
        let headline = Headline(item, now: .now)
        return headline.when.map { "\($0): \(headline.what)" } ?? ""
    }

    var body: some View {
        SubPage(title: T("result.plain"), accessory: AnyView(readButton), onBack: onBack) {
            FoldColumn {
                ScamBlock(item: item, analysis: analysis)
                headline
                if isDoubtful { ClaimHeading().padding(.top, 14) }
                Text(analysis.summary).font(.post(size: 18)).foregroundStyle(Palette.ink).lineSpacing(4).readingDirection(of: analysis.summary)
                    .fixedSize(horizontal: false, vertical: true)
                    .padding(.top, 14)
                OriginalBlock(analysis: analysis) { onOpen(.part(.deadline)) }.padding(.top, 20)
                if !analysis.ifIgnored.isEmpty {
                    VStack(alignment: .leading, spacing: 4) {
                        heading(T("result.ifIgnored"))
                        Text(analysis.ifIgnored.sentenceStart).font(.post(size: 17)).foregroundStyle(Palette.ink).lineSpacing(3)
                            .readingDirection(of: analysis.ifIgnored)
                            .fixedSize(horizontal: false, vertical: true)
                    }
                    .padding(.top, 20)
                }
                if let kind = Termination.kind(of: analysis) { TerminationBlock(kind: kind, country: item.rulesCountry).padding(.top, 20) }
                TerminationQuestion(item: item, analysis: analysis).padding(.top, 20)
                if !item.steps.isEmpty {
                    // Auch die Schritte können zum Zahlen auffordern: Sie stehen noch einmal klar unter „Das behauptet der Brief“.
                    if isDoubtful { ClaimHeading().padding(.top, 24) }
                    StepsBlock(steps: item.steps, completed: item.isClosed ? item.steps.count : item.completedSteps,
                               canComplete: isSaved && !item.isClosed, onComplete: onCompleteStep, onUndo: onUndoStep)
                }
                if let index = analysis.otherDeadlines.firstIndex(where: { $0.kind == "objection" }) {
                    PostRow(title: T("row.disagree"), detail: Remedy.label(for: analysis.otherDeadlines[index])) { onOpen(.other(index)) }
                        .overlay(alignment: .bottom) { Rule() }
                        .padding(.top, item.steps.isEmpty ? 24 : -1)
                }
                points
                TermsBlock(terms: analysis.terms).padding(.top, 24)
                HelpBlock(help: analysis.neededHelp, country: item.rulesCountry).padding(.top, 24)
                if !analysis.note.isEmpty {
                    Text(analysis.note).font(.post(.subheadline)).foregroundStyle(Palette.soft).readingDirection(of: analysis.note).padding(.top, 20)
                }
                LegalNote().padding(.top, 24)
            }
        } foot: {
            MainButton(item: item, analysis: analysis, offersReminder: false, reminder: $reminder, onOpen: onOpen, onFinish: onBack)
        }
        .onDisappear { reader.stop() }
    }

    private var readButton: some View {
        RoundButton(symbol: reader.isSpeaking ? "stop.fill" : "speaker.wave.2", label: reader.isSpeaking ? T("read.stop") : T("read.start")) {
            reader.toggle(Spoken.text(analysis, detailed: detailed, country: item.rulesCountry, checked: item.checkedValues, isDoubtful: isDoubtful, due: due))
        }
    }

    private func heading(_ text: String) -> some View {
        Text(text).font(.post(.title3, strong: true)).foregroundStyle(Palette.ink)
            .fixedSize(horizontal: false, vertical: true)
            .accessibilityAddTraits(.isHeader)
    }

    @ViewBuilder
    private var headline: some View {
        let size: CGFloat = min(dateSize, 42)
        if let date = item.deadline {
            VStack(alignment: .leading, spacing: 10) {
                MarkedDate(text: isAppointment ? T("hero.on", date.dayMonth) : T("hero.by", date.dayMonth),
                           isOpen: item.deadlineIsOpen, font: .post(fixed: size), seed: 4)
                if !item.hidesDemand(analysis.deadline.kind) {
                    Text(Letters.actionText(analysis.deadline, in: analysis).sentenceStart)
                        .font(.post(fixed: size)).foregroundStyle(Palette.ink)
                        .fixedSize(horizontal: false, vertical: true)
                }
            }
            .padding(.top, 8)
            .accessibilityElement(children: .combine)
        } else {
            Text(item.isUnclear ? T("hero.unclear") : T("deadline.none.title")).font(.post(fixed: size)).foregroundStyle(Palette.ink)
        }
    }

    /// Die Einzelheiten, wenn gewünscht.
    @ViewBuilder
    private var points: some View {
        if !analysis.keyPoints.isEmpty {
            VStack(alignment: .leading, spacing: 10) {
                if detailed {
                    ForEach(Array(analysis.keyPoints.enumerated()), id: \.offset) { index, point in
                        HStack(alignment: .firstTextBaseline, spacing: 12) {
                            Text("\(index + 1)").font(.post(size: 17, strong: true)).monospacedDigit().foregroundStyle(Palette.soft)
                            Text(point).font(.post(size: 17)).foregroundStyle(Palette.ink).lineSpacing(3).readingDirection(of: point)
                        }
                    }
                }
                Button(detailed ? T("result.short") : T("result.detailed")) { detailed.toggle() }.buttonStyle(.textLink)
            }
            .fixedSize(horizontal: false, vertical: true)
            .padding(.top, 24)
        }
    }

}

/// Was „Vorlesen“ spricht. Bei Warnzeichen zuerst Warnung und Rat, und was der Brief verlangt, nur als seine Behauptung.
enum Spoken {
    static func text(_ analysis: LetterAnalysis, detailed: Bool, country: String, checked: Set<String> = [], isDoubtful: Bool, due: String = "") -> String {
        let signs = ScamCheck.warnings(for: analysis, country: country, checked: checked)
        let ignored = analysis.ifIgnored.isEmpty ? "" : "\(T("result.ifIgnored")): \(analysis.ifIgnored)"
        let notice = Termination.kind(of: analysis).map { "\(Termination.title($0)) \(Termination.text(country: country, kind: $0))" } ?? question(analysis, country: country)
        let points = detailed ? analysis.keyPoints : []
        let parts: [String]
        // Schon ein einziges Zeichen steht vor allem anderen.
        let warning = signs.isEmpty ? [] : [Headline.sentence(T("scam.title"))] + signs.map(Headline.sentence) + [T("scam.advice")]
        // Amt mit Link oder Code: der sichere Weg vor dem, was der Brief verlangt.
        let link = signs.isEmpty && LinkTask.paysByLink(analysis) ? T("scam.officialPay") : LinkTask.isOfficial(analysis) ? signs.isEmpty ? T("scam.officialLink") : T("scam.openYourself") : ""
        if isDoubtful {
            parts = warning + [link, due, notice, T("scam.claim") + ":", analysis.summary, ignored] + points
        } else {
            parts = warning + [link, LinkTask.safe(analysis.inOneSentence, in: analysis), notice, analysis.summary, ignored] + points
        }
        return parts.filter { !$0.isEmpty }.joined(separator: " ")
    }

    /// Dieselbe Frage mit Grund wie auf der Seite, solange sie offen ist.
    private static func question(_ analysis: LetterAnalysis, country: String) -> String {
        guard analysis.toldTermination == nil, let offer = Termination.offer(analysis) else { return "" }
        let reason = Termination.reason(country: country, kind: offer.kind)
        switch offer {
        case .question(let kind): return "\(reason) \(Termination.question(kind))"
        case .notice: return reason
        case .link: return ""
        }
    }
}

/// Überschrift über allem, was ein verdächtiger Brief verlangt.
struct ClaimHeading: View {
    var body: some View {
        Text(T("scam.claim")).font(.post(.title3, strong: true)).foregroundStyle(Palette.ink)
            .fixedSize(horizontal: false, vertical: true)
            .accessibilityAddTraits(.isHeader)
    }
}

/// Woher die Frist kommt und was man mit ihr tun kann: Wortlaut, Rechnung, Erinnerung, Kalender, ändern.
struct DeadlinePage: View {
    @Bindable var item: LetterCase
    let analysis: LetterAnalysis
    let isFound: Bool
    let hasPhoto: Bool
    let isSaved: Bool
    let onOpen: (Stop) -> Void
    let onBack: () -> Void
    let onSave: () -> Void
    @Environment(\.today) private var today
    @State private var showCalendar = false
    @State private var editDeadline = false
    @State private var editsLetterDate = false

    private var plan: DeadlineRules.Plan { item.rule(for: analysis.deadline, in: analysis) }

    var body: some View {
        SubPage(title: item.deadline == nil ? T("row.deadline.none") : T("row.deadline"), onBack: onBack) {
            VStack(alignment: .leading, spacing: 14) {
                if let date = item.deadline {
                    MarkedDate(text: analysis.deadline.kind == "appear" ? T("hero.on", date.dayMonthYear) : T("hero.by", date.dayMonthYear),
                               isOpen: item.deadlineIsOpen, font: .post(.title2, strong: true))
                        .padding(.top, 8)
                }
                QuoteText(quote: analysis.deadline.quote, isFound: isFound, hasPhoto: hasPhoto)
                reasons
            }
            .padding(.bottom, 20)
            if analysis.deadline.kind == "objection" {
                RemedyBlock(deadline: analysis.deadline, until: item.deadline, isEstimated: item.deadlineIsOpen, country: item.rulesCountry)
                    .padding(.bottom, 20)
            }
            actions
        }
        .sheet(isPresented: $editDeadline) { DeadlineEditor(item: item, onSave: onSave) }
        .sheet(isPresented: $editsLetterDate) { LetterDateEditor(item: item, onSave: onSave) }
        .sheet(isPresented: $showCalendar) { LetterCalendar(item: item, analysis: analysis) { showCalendar = false } }
    }

    @ViewBuilder
    private var reasons: some View {
        if item.deadline != nil {
            if item.deadlineManual {
                note(T("deadline.manual"))
            } else {
                if plan.dateDiffers && item.deadlineIsOpen { WarningText(T("deadline.differs")) }
                if plan.periodDiffers && item.deadlineIsOpen { WarningText(T("deadline.differs.period")) }
                if let date = item.deadline, plan.isSafe, !item.deadlineIsOpen, !item.isClosed, !item.hidesDemand(analysis.deadline.kind) {
                    ForEach(Letters.safeLines(date: date, stated: plan.stated, letterDate: analysis.letterDay(now: item.createdAt), now: today), id: \.self) {
                        Text($0).font(.post(size: 17)).foregroundStyle(Palette.ink).lineSpacing(3).fixedSize(horizontal: false, vertical: true)
                    }
                }
                if item.deadlineIsOpen, !plan.dateDiffers, !plan.periodDiffers { WarningText(T("deadline.other.check")) }
                if !plan.calculation.isEmpty { note(plan.calculation) }
                if !plan.statedCalculation.isEmpty { note(plan.statedCalculation) }
                if plan.isOwnWord { WarningText(T("own.body")) }
                if !plan.calculation.isEmpty && analysis.deadline.basis != "fixed_date" { note(T("deadline.rule", DeadlineRules.asOf)) }
                if analysis.deadline.basis != "fixed_date" && QuotePeriod.countsWorkdays(analysis.deadline.quote) { note(T("deadline.workdays")) }
            }
        } else if item.isUnclear {
            note(item.noDayText)
        }
    }

    private func note(_ text: String) -> some View {
        Text(text).font(.post(size: 17)).foregroundStyle(Palette.soft).lineSpacing(3).fixedSize(horizontal: false, vertical: true)
    }

    @ViewBuilder
    private var actions: some View {
        if !item.isClosed {
            VStack(alignment: .leading, spacing: 0) {
                if isSaved, !item.dueDates.isEmpty { ReminderRow(item: item) }
                if item.receiptDeadline(in: analysis) != nil { PostRow(title: T("receipt.title")) { onOpen(.part(.receipt)) } }
                if !item.deadlineManual, plan.isOwnWord || plan.needsDay || item.ownLetterDate != nil {
                    PostRow(title: T("letterdate.move"), detail: item.ownLetterDate.map { T("letter.dated", $0.dayMonthYear).sentenceStart } ?? T("letterdate.row")) { editsLetterDate = true }
                }
                if item.deadline != nil { PostRow(title: T("deadline.calendar")) { showCalendar = true } }
                if item.deadlineIsOpen {
                    PostRow(title: T("deadline.confirm"), strong: true) {
                        Haptics.success()
                        item.setDeadline(item.deadline)
                        onSave()
                    }
                }
                PostRow(title: item.deadline == nil ? T("deadline.add") : T("deadline.edit")) { editDeadline = true }
                Rule()
            }
        }
    }
}

/// Weitere Frist im selben Brief, mit eigener Stelle und Rechnung.
struct OtherDeadline: View {
    @Environment(\.today) private var today
    let deadline: LetterAnalysis.Deadline
    /// Was bis dahin zu tun ist, ohne Link als Aufgabe.
    let about: String
    var letterDate: Date?
    let plan: DeadlineRules.Plan
    /// Warnzeichen: nicht wiederholen, was der Brief verlangt.
    var hidesDemand = false
    let isFound: Bool
    let hasPhoto: Bool

    var body: some View {
        VStack(alignment: .leading, spacing: 14) {
            if let date = plan.date {
                MarkedDate(text: deadline.kind == "appear" ? T("hero.on", date.dayMonth) : T("hero.by", date.dayMonth),
                           isOpen: plan.isEstimated, font: .post(.title, strong: true), seed: 2)
                    .padding(.top, 8)
                Text(status(date)).font(.post(size: 17)).foregroundStyle(Palette.ink)
                if plan.isSafe, !plan.isEstimated, !hidesDemand {
                    ForEach(Letters.safeLines(date: date, stated: plan.stated, letterDate: letterDate, now: today), id: \.self) {
                        Text($0).font(.post(size: 17)).foregroundStyle(Palette.ink).lineSpacing(3)
                    }
                }
            } else {
                Text(T("hero.unclear")).font(.post(.title, strong: true)).foregroundStyle(Palette.ink)
                Text(plan.missingQuote ? T("deadline.notFound.body") : plan.needsDay ? LetterCase.needsDayText(plan) : T("deadline.noPeriod.body")).font(.post(size: 17)).foregroundStyle(Palette.ink)
            }
            if !about.isEmpty, !hidesDemand {
                Text(about).font(.post(size: 17)).foregroundStyle(Palette.ink).lineSpacing(3).readingDirection(of: about)
            }
            if plan.isManual { Text(T("deadline.manual")).font(.post(size: 17)).foregroundStyle(Palette.ink) }
            if plan.isOwnWord { Text(T("own.body")).font(.post(size: 17)).foregroundStyle(Palette.ink).lineSpacing(3) }
            QuoteText(quote: deadline.quote, isFound: isFound, hasPhoto: hasPhoto)
            if !plan.calculation.isEmpty { Text(plan.calculation).font(.post(.subheadline)).foregroundStyle(Palette.soft) }
            if plan.periodDiffers { WarningText(T("deadline.differs.period")) }
        }
        .fixedSize(horizontal: false, vertical: true)
    }

    private func status(_ date: Date) -> String {
        let left = Letters.countdownText(Letters.daysLeft(until: date, now: today), isAppointment: deadline.kind == "appear", isSafe: plan.isSafe && !plan.isEstimated).sentenceStart
        return deadline.time.map { "\($0.text), \(left)" } ?? left
    }
}
