import SwiftUI
import SwiftData
import PhotoCore

/// Unterseiten eines Briefs.
enum LetterPart: String, Hashable {
    case receipt, words, deadline, facts, reply, ask
}

/// Wohin ein Tipp führt: ein Brief oder eine seiner Unterseiten.
enum Stop: Hashable {
    case letter(LetterCase)
    case part(LetterPart)
    /// Weitere Frist, gezählt wie in `otherDeadlines`.
    case other(Int)
}

/// Hauptseite eines Briefs: gleich im Ergebnis nach dem Foto und später in der Ablage.
struct LetterPage<Extra: View, Foot: View>: View {
    @Environment(\.modelContext) private var context
    @Environment(\.today) private var today
    @Environment(\.dynamicTypeSize) private var typeSize
    @ScaledMetric(relativeTo: .title) private var actionSize: CGFloat = 28
    @ScaledMetric(relativeTo: .largeTitle) private var plainSize: CGFloat = 40

    @Bindable var item: LetterCase
    let analysis: LetterAnalysis
    let images: [UIImage]
    let barTitle: String
    let barSubtitle: String
    let barSymbol: String
    let onBack: () -> Void
    /// Hinweis ganz oben, z. B. wenn eine Rückfrage ohne Antwort blieb.
    var warning = ""
    var showsAsk = false
    let reminder: ReminderState?
    let onOpen: (Stop) -> Void
    @ViewBuilder let extra: Extra
    @ViewBuilder let foot: Foot

    @State private var showPages = false
    @State private var cutout: LetterCutout?
    @State private var searched = false
    @State private var showsMore = false
    @State private var pageHeight: CGFloat = 0
    @State private var barHeight: CGFloat = 0

    private var spots: [QuoteSpot?] { item.spots ?? [] }
    private var mainSpot: QuoteSpot? { spots.first ?? nil }
    private var plan: DeadlineRules.Plan { item.rule(for: analysis.deadline, in: analysis) }
    private var isAppointment: Bool { analysis.deadline.kind == "appear" }
    private var isLarge: Bool { typeSize.isAccessibilitySize }
    private var scamSigns: [String] { ScamCheck.signs(for: analysis, country: item.rulesCountry) }

    var body: some View {
        ScrollView {
            FoldStack(fold: PostFold.make(page: pageHeight, above: barHeight + 14)) {
                VStack(alignment: .leading, spacing: 16) {
                    if !warning.isEmpty { WarningText(warning) }
                    // Zweifel am Brief zuerst: noch vor Frist und Betrag.
                    ScamBlock(signs: scamSigns)
                }
                .padding(.horizontal, Post.margin)
                hero
                Group {
                    summaryLines
                    // Der Knopf steht gleich unter der Ansage. So schneidet er unten nie eine Zeile ab.
                    foot.padding(.top, 20)
                    if !item.questions.isEmpty { AnswersBlock(questions: item.questions).padding(.top, 24) }
                    Color.clear.frame(height: 16)
                    rows
                    extra
                    LegalNote().padding(.top, 24)
                }
                .padding(.horizontal, Post.margin)
            }
            .padding(.top, 14)
            .padding(.bottom, 28)
        }
        .scrollDismissesKeyboard(.interactively)
        .safeAreaInset(edge: .top, spacing: 0) {
            TopBar(title: barTitle, subtitle: barSubtitle, symbol: barSymbol,
                   label: CoreText.current(barSymbol == "xmark" ? "common.close" : "common.back"), action: onBack)
                .readsHeight($barHeight)
        }
        .background(Palette.surface.ignoresSafeArea())
        .toolbar(.hidden, for: .navigationBar)
        .background { SwipeBack() }
        .readsHeight($pageHeight, onlyGrows: true)
        .task(id: images.count) { await prepareCutout() }
        .fullScreenCover(isPresented: $showPages) {
            PagesViewer(pages: images) { showPages = false }
        }
    }

    // MARK: Ansage

    private var day: Date? {
        if case .dated(let date) = item.mainDeadline { return date }
        return nil
    }

    private var isEstimated: Bool { item.deadlineIsOpen && !item.isClosed }

    private var dateText: String {
        guard let day else { return item.isUnclear ? T("hero.unclear") : T("deadline.none.title") }
        // Geschätzt: kurzes Datum, damit das Wort in derselben Zeile Platz hat.
        let text = isEstimated ? day.dayMonthShort : day.dayMonth
        return isAppointment ? T("hero.on", text) : T("hero.by", text)
    }

    /// Der Strich vom Satz zum Datum behauptet einen Zusammenhang. Bei eigenem oder abweichendem Datum gibt es ihn nicht.
    private var linksSentence: Bool { day != nil && !item.deadlineManual && !plan.dateDiffers }
    private var isSearching: Bool { !images.isEmpty && !searched && cutout == nil && !analysis.deadline.quote.isEmpty }

    @ViewBuilder
    private var hero: some View {
        if !isLarge, linksSentence, let cutout {
            LetterHero(cutout: cutout, dateText: dateText, isEstimated: isEstimated) { showPages = true }
        } else if !isLarge, linksSentence, isSearching {
            // Platz für den Ausschnitt, damit nichts springt.
            Color.clear.frame(height: 252)
        } else {
            VStack(alignment: .leading, spacing: 18) {
                if day == nil {
                    Text(dateText).font(.post(fixed: min(plainSize, 52))).foregroundStyle(Palette.ink)
                        .fixedSize(horizontal: false, vertical: true)
                        .accessibilityAddTraits(.isHeader)
                } else {
                    MarkedDate(text: dateText, isOpen: isEstimated, font: .post(fixed: min(plainSize, 52)), extra: 2)
                        .accessibilityElement(children: .combine)
                        .accessibilityAddTraits(.isHeader)
                }
                // Bei großer Schrift zuerst Frist, Handlung und Knopf; der Wortlaut steht lesbar auf der Seite „Frist“.
                if !item.deadlineManual, !analysis.deadline.quote.isEmpty, !isLarge || day == nil {
                    QuoteText(quote: analysis.deadline.quote, isFound: mainSpot != nil, hasPhoto: !images.isEmpty)
                }
            }
            .padding(.horizontal, Post.margin)
            .padding(.top, 8)
        }
    }

    /// Was zu tun ist und wie lange noch. Wirkt der Brief verdächtig, steht hier keine Aufforderung.
    private var summaryLines: some View {
        VStack(alignment: .leading, spacing: 4) {
            if item.isClosed {
                Text(T("detail.closed.banner", (item.closedAt ?? .now).dayMonthYear))
                    .font(.post(.title3, strong: true)).foregroundStyle(Palette.ink)
            }
            if day != nil {
                if scamSigns.isEmpty {
                    Text(actionText).font(.post(fixed: min(actionSize, 42))).foregroundStyle(Palette.ink)
                }
                if !item.isClosed {
                    Text(Letters.countdownText(daysLeft, isAppointment: isAppointment).sentenceStart)
                        .font(.post(size: 17, strong: daysLeft < 0)).foregroundStyle(Palette.ink)
                }
            } else {
                Text(noDayText).font(.post(size: 17)).foregroundStyle(Palette.ink).lineSpacing(3)
                if !analysis.inOneSentence.isEmpty {
                    Text(analysis.inOneSentence).font(.post(.title3, strong: true)).foregroundStyle(Palette.ink)
                        .readingDirection(of: analysis.inOneSentence)
                        .padding(.top, 14)
                }
            }
        }
        .fixedSize(horizontal: false, vertical: true)
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(.top, 14)
    }

    private var daysLeft: Int { day.map { Letters.daysLeft(until: $0, now: today) } ?? 0 }

    private var actionText: String {
        let action = Letters.actionText(analysis.deadline, in: analysis).sentenceStart
        guard let time = item.mainTime else { return action }
        return "\(time.text)\n\(action)"
    }

    private var noDayText: String {
        switch item.mainDeadline {
        case .missingQuote: return T("deadline.notFound.body")
        case .noPeriod: return T("deadline.noPeriod.body")
        case .none, .dated: return T("deadline.none.body")
        }
    }

    // MARK: Zeilen

    /// Einzelne Zeilen ohne eigenen Stapel, damit unten nie eine halbe steht.
    @ViewBuilder
    private var rows: some View {
        Group {
            if !item.isClosed { estimateRow }
            wordsRow
            ForEach(Array(analysis.otherDeadlines.enumerated()), id: \.offset) { index, other in
                PostRow(title: otherTitle(other), detail: otherDetail(other)) { onOpen(.other(index)) }
            }
            PostRow(title: item.deadline == nil ? T("row.deadline.none") : T("row.deadline"), detail: deadlineDetail) { onOpen(.part(.deadline)) }
            if !analysis.amounts.isEmpty || !analysis.references.isEmpty {
                PostRow(title: T("result.facts"), detail: factsDetail) { onOpen(.part(.facts)) }
            }
            if hasMore {
                PostRow(title: T("row.more"), detail: moreDetail, isOpen: showsMore) {
                    withAnimation(.easeInOut(duration: 0.2)) { showsMore.toggle() }
                }
            }
            if showsMore || !hasMore { moreRows }
            Rule()
        }
    }

    /// Antwort, Rückfragen und Brieffoto stehen eingeklappt; die Antwort ist auch über den Hauptknopf und den Einspruch erreichbar.
    private var hasMore: Bool { showsAsk || !images.isEmpty }

    private var moreDetail: String {
        if item.draft != nil { return T("reply.saved") }
        return showsAsk ? T("ask.title") : ""
    }

    @ViewBuilder
    private var moreRows: some View {
        PostRow(title: T("reply.title"), detail: item.draft != nil ? T("reply.saved") : analysis.reply.needed ? T("reply.draft") : "") {
            onOpen(.part(.reply))
        }
        if showsAsk { PostRow(title: T("ask.title")) { onOpen(.part(.ask)) } }
        if !images.isEmpty { PostRow(title: T("row.photo"), detail: letterLine) { showPages = true } }
    }

    /// Zwei bis drei Sätze der Erklärung, gleich lesbar. Bei Zweifeln am Brief und bei größter Schrift nur der erste.
    private var plainWords: String {
        isLarge || !scamSigns.isEmpty ? Letters.firstSentence(analysis.summary) : Letters.firstSentences(analysis.summary)
    }

    private var wordsRow: some View {
        Button { onOpen(.part(.words)) } label: {
            HStack(spacing: 10) {
                VStack(alignment: .leading, spacing: 2) {
                    Text(T("result.plain")).font(.post(size: 17, strong: true)).foregroundStyle(Palette.ink)
                    Text(plainWords).font(.post(size: 16)).foregroundStyle(Palette.ink).lineSpacing(1)
                        .readingDirection(of: plainWords)
                }
                .multilineTextAlignment(.leading)
                .fixedSize(horizontal: false, vertical: true)
                Chevron()
            }
            .padding(.vertical, 11)
            .frame(maxWidth: .infinity, minHeight: 76, alignment: .leading)
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .overlay(alignment: .top) { Rule() }
    }

    /// Ob die Frist sicher ist, steht immer als erste Zeile unter dem Datum.
    @ViewBuilder
    private var estimateRow: some View {
        if let receipt = item.receiptDeadline(in: analysis) {
            if item.receivedAt == nil {
                let isMain = receipt == analysis.deadline
                PostRow(title: T("receipt.title"),
                        detail: isMain ? T("row.estimated.sub") : T("row.receipt.other"), strong: true) { onOpen(.part(.receipt)) }
            } else {
                PostRow(title: T("row.received", (item.receivedAt ?? .now).dayMonth), detail: T("receipt.done")) { onOpen(.part(.receipt)) }
            }
        }
        if item.deadlineIsOpen, item.receivedAt != nil || !plan.asksForReceipt {
            PostRow(title: T("row.unsure"), detail: T("row.unsure.sub"), strong: true) { onOpen(.part(.deadline)) }
        }
    }

    private func otherTitle(_ other: LetterAnalysis.Deadline) -> String {
        other.kind == "objection" ? T("row.disagree") : T("deadline.also", Letters.deadlineKindLabel(other.kind))
    }

    private func otherDetail(_ other: LetterAnalysis.Deadline) -> String {
        let plan = item.rule(for: other, in: analysis)
        guard let date = plan.date else { return T("hero.unclear") }
        let isSame = day.map { Calendar.current.isDate($0, inSameDayAs: date) } ?? false
        let by = (other.kind == "appear" ? T("hero.on", date.dayMonth) : T("hero.by", date.dayMonth)).sentenceMiddle
        let line: String
        if other.kind == "objection" {
            let word = AppLang.effective == "de" ? ReplyTemplates.remedyWord(for: analysis, country: item.rulesCountry) : T("deadline.kind.objection").sentenceStart
            line = T(isSame ? "row.objection.same" : "row.objection", word, by)
        } else {
            line = by.sentenceStart
        }
        // Gleicher Tag wie oben: Dass er geschätzt ist, sagt schon die erste Zeile.
        let isSaidAbove = isSame && item.deadlineIsOpen && !item.isClosed
        return plan.isEstimated && !isSaidAbove ? T("deadline.estimated.short", line) : line
    }

    private var deadlineDetail: String {
        switch reminder {
        case .planned(let date): return T("remind.next", date.dayAndTime)
        case .denied: return T("row.deadline.denied")
        default: return T("row.deadline.sub")
        }
    }

    private var factsDetail: String {
        if let amount = analysis.amounts.first { return "\(amount.label): \(Letters.money(amount))" }
        return analysis.references.first?.label ?? ""
    }

    /// „Steuerbescheid 2025, vom 20. Nov. 2026“
    private var letterLine: String {
        let subject = analysis.subject.isEmpty ? Letters.letterTypeLabel(analysis.letterType) : analysis.subject
        guard let date = analysis.dateOfLetter else { return subject }
        return "\(subject), \(T("letter.dated", date.dayMonthYear))"
    }

    // MARK: Stelle im Brief

    /// Sucht die Fristsätze einmal auf dem iPhone in den Fotos, merkt sich das Ergebnis und schneidet die Stelle aus.
    private func prepareCutout() async {
        guard !images.isEmpty, cutout == nil else { return }
        if item.spots == nil {
            let quotes = analysis.allDeadlines.map(\.quote)
            guard quotes.contains(where: { !$0.isEmpty }) else {
                searched = true
                return
            }
            let found = await QuoteFinder.locate(quotes, in: images)
            guard !Task.isCancelled else { return }
            item.spots = found
            try? context.save()
        }
        if let spot = mainSpot, images.indices.contains(spot.page) {
            let made = await LetterCrop.make(images[spot.page], spot: spot)
            guard !Task.isCancelled else { return }
            cutout = made
        }
        searched = true
    }
}

/// Warnung im Text: Zeichen und kräftige Schrift statt einer Signalfarbe.
struct WarningText: View {
    let text: String

    init(_ text: String) { self.text = text }

    var body: some View {
        HStack(alignment: .firstTextBaseline, spacing: 10) {
            Image(systemName: "exclamationmark.triangle").font(.body.weight(.semibold)).accessibilityHidden(true)
            Text(text).font(.post(.body, strong: true)).readingDirection(of: text)
        }
        .foregroundStyle(Palette.ink)
        .fixedSize(horizontal: false, vertical: true)
    }
}

/// Der eine Hauptknopf im Brief samt den Fenstern, die er öffnet.
struct MainButton: View {
    @Environment(\.modelContext) private var context
    @Bindable var item: LetterCase
    let analysis: LetterAnalysis
    /// Auf der Hauptseite fragt der Knopf zuerst nach der Erinnerung, auf Unterseiten nicht.
    var offersReminder = true
    @Binding var reminder: ReminderState?
    var finishTitle = T("result.done")
    let onOpen: (Stop) -> Void
    let onFinish: () -> Void

    @State private var showCalendar = false
    @State private var editDeadline = false

    private var move: NextMove { NextMove.pick(for: item, analysis, asksReminder: offersReminder && reminder == .ask) }
    /// Bis klar ist, ob schon erinnert wird, steht keine Beschriftung da, die gleich wieder wechselt.
    private var isWaiting: Bool { offersReminder && reminder == nil }

    var body: some View {
        Button(move == .finish ? finishTitle : move.title, action: perform)
            .buttonStyle(.ink)
            .opacity(isWaiting ? 0 : 1)
            .disabled(isWaiting)
            .sheet(isPresented: $editDeadline) {
                DeadlineEditor(item: item) { try? context.save() }
            }
            .sheet(isPresented: $showCalendar) { LetterCalendar(item: item, analysis: analysis) { showCalendar = false } }
    }

    private func perform() {
        switch move {
        case .remindPayment, .remindAppointment, .remindDeadline:
            Task {
                reminder = await ReminderPlan.enable(item)
                try? context.save()
            }
        case .paymentData: onOpen(.part(.facts))
        case .calendar: showCalendar = true
        case .reply: onOpen(.part(.reply))
        case .addDeadline: editDeadline = true
        case .finish: onFinish()
        }
    }
}

/// Eintrag für den Kalender von iOS mit Titel, Tag und Uhrzeit aus dem Brief.
struct LetterCalendar: View {
    let item: LetterCase
    let analysis: LetterAnalysis
    let onClose: () -> Void

    private var title: String {
        if item.deadlineIsOpen { return T("calendar.title.open", item.title) }
        return analysis.deadline.kind == "appear" ? T("calendar.title.appear", item.title) : T("calendar.title", item.title)
    }

    var body: some View {
        if let date = item.deadline {
            CalendarSheet(title: title, date: date, time: item.mainTime, notes: analysis.deadline.description, onClose: onClose)
                .ignoresSafeArea()
        }
    }
}

/// Erinnerung mit dem, was wirklich gilt: geplant an …, noch nicht erlaubt, zu spät.
struct ReminderRow: View {
    @Environment(\.scenePhase) private var scenePhase
    @Environment(\.openURL) private var openURL
    @Environment(\.modelContext) private var context
    @Bindable var item: LetterCase
    @State private var state: ReminderState?

    /// Ändert sich eine Frist, wird neu geplant.
    private var key: String {
        guard item.modelContext != nil else { return "" }
        return item.reminderKey + "\(scenePhase == .active)"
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
            default:
                Toggle(isOn: Binding(get: { isPlanned }, set: { turn(on: $0) })) {
                    VStack(alignment: .leading, spacing: 2) {
                        Text(T("detail.reminders")).font(.post(.body))
                        if case .planned(let date) = state {
                            Text(T("remind.next", date.dayAndTime)).font(.post(.subheadline)).foregroundStyle(Palette.soft)
                        }
                    }
                }
                .tint(Palette.ring)
                .disabled(state == nil)
            }
        }
        .foregroundStyle(Palette.ink)
        .padding(.vertical, 8)
        .frame(maxWidth: .infinity, minHeight: 60, alignment: .leading)
        .overlay(alignment: .top) { Rule() }
        .task(id: key) { set(await ReminderPlan.sync(item)) }
    }

    private var isPlanned: Bool {
        if case .planned = state { return true }
        return false
    }

    private func set(_ new: ReminderState) {
        guard !Task.isCancelled else { return }
        state = new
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

/// Der Fristsatz im Wortlaut, mit ehrlichem Hinweis, wenn er auf dem Foto nicht sicher zu finden war.
struct QuoteText: View {
    let quote: String
    let isFound: Bool
    let hasPhoto: Bool

    var body: some View {
        if !quote.isEmpty {
            VStack(alignment: .leading, spacing: 6) {
                Text("„\(quote)“")
                    .font(.letter(size: 18))
                    .lineSpacing(5)
                    .foregroundStyle(Palette.ink)
                    .textSelection(.enabled)
                    .readingDirection(of: quote)
                if !isFound && hasPhoto {
                    Text(T("quote.notFound")).font(.post(.subheadline)).foregroundStyle(Palette.soft)
                }
            }
            .fixedSize(horizontal: false, vertical: true)
        }
    }
}
