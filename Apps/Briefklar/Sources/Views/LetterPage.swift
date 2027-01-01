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
    @Environment(\.keep) private var keep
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
    @State private var editsLetterDate = false
    @State private var cutout: LetterCutout?
    @State private var searched = false
    @State private var pageHeight: CGFloat = 0
    @State private var barHeight: CGFloat = 0

    private var spots: [QuoteSpot?] { item.spots ?? [] }
    private var mainSpot: QuoteSpot? { spots.first ?? nil }
    private var plan: DeadlineRules.Plan { item.rule(for: analysis.deadline, in: analysis) }
    private var isAppointment: Bool { analysis.deadline.kind == "appear" }
    private var isLarge: Bool { typeSize.isAccessibilitySize }
    /// Warnzeichen: Was der Brief sagt, steht nur als seine Behauptung da. Frist, Gericht und Kündigung bleiben immer sichtbar.
    private var isDoubtful: Bool { item.isDoubtful }

    var body: some View {
        ScrollView {
            FoldStack(fold: isLarge ? nil : PostFold.make(page: pageHeight, above: barHeight + 14)) {
                VStack(alignment: .leading, spacing: 16) {
                    if !warning.isEmpty { WarningText(warning) }
                    // Zweifel am Brief zuerst: noch vor Frist und Betrag.
                    ScamBlock(item: item, analysis: analysis)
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
        .sheet(isPresented: $editsLetterDate) { LetterDateEditor(item: item) { keep(context) } }
    }

    // MARK: Ansage

    /// Ab dem Briefdatum gerechnet und ohne offene Zweifel: Dann darf „rechtzeitig“ dastehen.
    private var isSafe: Bool { plan.isSafe && !item.deadlineManual && !item.deadlineIsOpen }
    /// Der sichere Tag ist vorbei: Der Weg zur Klärung rückt nach vorn.
    private var isSafeDayOver: Bool { item.isSafeDayOver(now: today) }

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
            LetterHero(cutout: cutout, dateText: dateText, isEstimated: isEstimated,
                       maxPhotoHeight: LetterHero.photoLimit(page: pageHeight, bar: barHeight)) { showPages = true }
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

    /// Was zu tun ist und wie lange noch. Bei Warnzeichen steht hier „erst prüfen“ statt einer Zahlungsaufforderung.
    private var summaryLines: some View {
        VStack(alignment: .leading, spacing: 4) {
            if item.isClosed {
                Text(T("detail.closed.banner", (item.closedAt ?? .now).dayMonthYear))
                    .font(.post(.title3, strong: true)).foregroundStyle(Palette.ink)
            }
            if day != nil {
                Text(item.hidesDemand(analysis.deadline.kind) ? item.checkText.sentenceStart : actionText)
                    .font(.post(fixed: min(actionSize, 42))).foregroundStyle(Palette.ink)
                if !item.isClosed {
                    if isSafeDayOver, let day {
                        ForEach(Letters.safeLines(date: day, stated: plan.stated, letterDate: nil, now: today), id: \.self) { WarningText($0) }
                        arrivalRow.padding(.top, 10)
                    } else {
                        Text(countdown.sentenceStart)
                            .font(.post(size: 17, strong: daysLeft < 0)).foregroundStyle(Palette.ink)
                        // Bei Warnzeichen heißt es „erst prüfen“, nicht „handle bis“.
                        if isSafe, !item.hidesDemand(analysis.deadline.kind), let day {
                            ForEach(Letters.safeLines(date: day, stated: plan.stated, letterDate: analysis.letterDay(now: item.createdAt), now: today), id: \.self) {
                                Text($0).font(.post(size: 17)).foregroundStyle(Palette.ink).lineSpacing(3)
                            }
                        }
                        if isOwnWord { Text(T("own.body")).font(.post(size: 17)).foregroundStyle(Palette.ink).lineSpacing(3) }
                    }
                }
            } else {
                Text(item.noDayText).font(.post(size: 17)).foregroundStyle(Palette.ink).lineSpacing(3)
                if !analysis.inOneSentence.isEmpty, !isDoubtful {
                    let sentence = LinkTask.safe(analysis.inOneSentence, in: analysis)
                    Text(sentence).font(.post(.title3, strong: true)).foregroundStyle(Palette.ink)
                        .readingDirection(of: sentence)
                        .padding(.top, 14)
                }
            }
            if !item.isClosed {
                // Klage oder Berufung: Wohin, bis wann und wer hilft, gleich hier.
                if analysis.deadline.kind == "objection" {
                    RemedyChoice(item: item, deadline: analysis.deadline).padding(.top, 14)
                    RemedyBlock(deadline: analysis.deadline, until: day, isEstimated: isEstimated, country: item.rulesCountry).padding(.top, 14)
                }
                if let kind = Termination.kind(of: analysis) { TerminationBlock(kind: kind, country: item.rulesCountry).padding(.top, 14) }
                TerminationQuestion(item: item, analysis: analysis).padding(.top, 14)
            }
            // Ein Balken über Datum, Frist oder Betrag: nachfragen, nie raten.
            ForEach(Covered.questions(analysis), id: \.self) { WarningText($0).padding(.top, 14) }
            // Eine fehlende oder unlesbare Seite kann eine Frist enthalten.
            if let hint = analysis.pageHint { WarningText(hint).padding(.top, 14) }
        }
        .fixedSize(horizontal: false, vertical: true)
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(.top, 14)
    }

    /// Nur der angegebene Ankunftstag trägt das Datum: Das steht auch nach „Datum stimmt“ dabei.
    private var isOwnWord: Bool { plan.isOwnWord && !item.deadlineManual }
    private var countdown: String {
        let left = Letters.countdownText(daysLeft, isAppointment: isAppointment, isSafe: isSafe)
        return isOwnWord ? T("own.short", left) : left
    }

    private var daysLeft: Int { day.map { Letters.daysLeft(until: $0, now: today) } ?? 0 }

    private var actionText: String {
        let action = Letters.actionText(analysis.deadline, in: analysis).sentenceStart
        guard let time = item.mainTime else { return action }
        return "\(time.text)\n\(action)"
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
            PostRow(title: T("reply.title"), detail: item.draft != nil ? T("reply.saved") : ReplyTemplates.aiReply(for: analysis, country: item.rulesCountry) != nil ? T("reply.draft") : "") {
                onOpen(.part(.reply))
            }
            if showsAsk { PostRow(title: T("ask.title")) { onOpen(.part(.ask)) } }
            if !images.isEmpty { PostRow(title: T("row.photo"), detail: letterLine) { showPages = true } }
            Rule()
        }
    }

    /// Zwei bis drei Sätze der Erklärung, gleich lesbar. Bei größter Schrift nur der erste.
    private var plainWords: String {
        // Bei Zweifeln wiederholt die App nicht, was der Brief verlangt.
        if isDoubtful { return T("scam.row") }
        return isLarge ? Letters.firstSentence(analysis.summary) : Letters.firstSentences(analysis.summary)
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

    /// „Wann kam der Brief an?“ Freiwillig, solange ein sicheres Datum dasteht.
    @ViewBuilder
    private var arrivalRow: some View {
        if let receipt = item.receiptDeadline(in: analysis) {
            if let received = item.receivedAt {
                PostRow(title: T("row.received", received.dayMonth), detail: T("receipt.done")) { onOpen(.part(.receipt)) }
            } else {
                let needsDay = item.rule(for: receipt, in: analysis).needsDay
                PostRow(title: T("receipt.title"), detail: needsDay ? T("row.receipt.needed") : T("row.receipt.optional"), strong: needsDay || isSafeDayOver) {
                    onOpen(.part(.receipt))
                }
            }
        }
    }

    /// Ob die Frist sicher ist, steht immer als erste Zeile unter dem Datum.
    @ViewBuilder
    private var estimateRow: some View {
        if !isSafeDayOver { arrivalRow }
        if isOwnWord { PostRow(title: T("letterdate.move"), detail: T("letterdate.row"), strong: true) { editsLetterDate = true } }
        if item.deadlineIsOpen {
            PostRow(title: T("row.unsure"), detail: T("row.unsure.sub"), strong: true) { onOpen(.part(.deadline)) }
        }
    }

    private func otherTitle(_ other: LetterAnalysis.Deadline) -> String {
        if item.hidesDemand(other.kind) { return T("scam.claim") }
        return other.kind == "objection" ? T("row.disagree") : T("deadline.also", Letters.deadlineKindLabel(other.kind))
    }

    private func otherDetail(_ other: LetterAnalysis.Deadline) -> String {
        let plan = item.rule(for: other, in: analysis)
        guard let date = plan.date else {
            return other.kind == "objection" ? "\(Remedy.label(for: other)): \(T("hero.unclear"))" : T("hero.unclear")
        }
        let isSame = day.map { Calendar.current.isDate($0, inSameDayAs: date) } ?? false
        let by = (other.kind == "appear" ? T("hero.on", date.dayMonth) : T("hero.by", date.dayMonth)).sentenceMiddle
        let line: String
        if other.kind == "objection" {
            // Das Wort aus dem Brief, in jeder Sprache: „Klage bis …“ ist etwas anderes als „Widerspruch bis …“.
            line = T(isSame ? "row.objection.same" : "row.objection", Remedy.label(for: other), by)
        } else {
            line = by.sentenceStart
        }
        // Verstrichen, aber noch sichtbar: Vorn steht dann die Frist, die noch kommt.
        let days = Letters.daysLeft(until: date, now: today)
        if days < 0, !item.isClosed {
            return "\(line), \(Letters.countdownText(days, isAppointment: other.kind == "appear", isSafe: plan.isSafe && !plan.isEstimated))"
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
        if isDoubtful { return "" }
        if let amount = analysis.amounts.first { return "\(amount.label): \(Letters.money(amount))" }
        return analysis.references.first?.label ?? ""
    }

    /// „Steuerbescheid 2025, vom 20. Nov. 2026“
    private var letterLine: String {
        let subject = item.hidesTitle ? Letters.letterTypeLabel("other") : analysis.subject.isEmpty ? Letters.letterTypeLabel(analysis.letterType) : analysis.subject
        guard let date = analysis.letterDay(now: item.createdAt) else { return subject }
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
    @Environment(\.keep) private var keep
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
    @State private var editsLetterDate = false

    private var move: NextMove { NextMove.pick(for: item, analysis, asksReminder: offersReminder && reminder == .ask) }
    /// Bis klar ist, ob schon erinnert wird, steht keine Beschriftung da, die gleich wieder wechselt.
    private var isWaiting: Bool { offersReminder && reminder == nil }

    var body: some View {
        Button(move == .finish ? finishTitle : move.title, action: perform)
            .buttonStyle(.ink)
            .opacity(isWaiting ? 0 : 1)
            .disabled(isWaiting)
            .sheet(isPresented: $editDeadline) {
                DeadlineEditor(item: item) { keep(context) }
            }
            .sheet(isPresented: $editsLetterDate) { LetterDateEditor(item: item) { keep(context) } }
            .sheet(isPresented: $showCalendar) { LetterCalendar(item: item, analysis: analysis) { showCalendar = false } }
    }

    private func perform() {
        switch move {
        case .remindPayment, .remindAppointment, .remindDeadline:
            Task {
                reminder = await ReminderPlan.enable(item)
                keep(context)
            }
        case .paymentData: onOpen(.part(.facts))
        case .calendar: showCalendar = true
        case .reply: onOpen(.part(.reply))
        case .addDeadline: editDeadline = true
        case .askArrival: onOpen(.part(.receipt))
        case .askLetterDate: editsLetterDate = true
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
        if item.deadlineIsOpen || item.dueDates.first?.isOwnWord == true { return T("calendar.title.open", item.title) }
        return analysis.deadline.kind == "appear" ? T("calendar.title.appear", item.title) : T("calendar.title", item.title)
    }

    var body: some View {
        if let date = item.deadline {
            CalendarSheet(title: title, date: date, time: item.mainTime, notes: item.hidesDemand(analysis.deadline.kind) ? T("scam.advice") : LinkTask.safe(analysis.deadline.description, in: analysis), onClose: onClose)
                .ignoresSafeArea()
        }
    }
}

/// Erinnerung mit dem, was wirklich gilt: geplant an …, noch nicht erlaubt, zu spät.
struct ReminderRow: View {
    @Environment(\.scenePhase) private var scenePhase
    @Environment(\.openURL) private var openURL
    @Environment(\.modelContext) private var context
    @Environment(\.keep) private var keep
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
            guard item.modelContext != nil else { return }
            if on {
                set(await ReminderPlan.enable(item))
            } else {
                item.remindersOn = false
                set(await ReminderPlan.sync(item))
            }
            keep(context)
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

/// Klage, Berufung und andere Wege ohne Vorlage: wohin, bis wann und wer hilft. Nennt der Satz keinen Weg, sagt der Block das.
struct RemedyBlock: View {
    let deadline: LetterAnalysis.Deadline
    var until: Date?
    var isEstimated = false
    let country: String

    static func lines(_ deadline: LetterAnalysis.Deadline, until: Date?, isEstimated: Bool, country: String) -> [String] {
        guard let remedy = Remedy.find(for: deadline) else { return [T("remedy.unnamed")] }
        // Der Nutzer hat „an die Behörde“ gewählt: Wie der Weg heißt, muss er am Brief nachlesen.
        if remedy.hasTemplate, !remedy.isNamed { return [T("remedy.unnamed")] }
        // Bei offener Wahl fragt `RemedyChoice` gleich darüber.
        guard !remedy.hasTemplate, remedy.choices.isEmpty else { return [] }
        let day = until.map { isEstimated ? T("deadline.estimated.short", $0.dayMonthYear) : $0.dayMonthYear }
        return [remedy.whereText, day.map { T("remedy.until", $0) } ?? T("remedy.until.unknown"), remedy.helpText(country: country)]
    }

    var body: some View {
        let lines = Self.lines(deadline, until: until, isEstimated: isEstimated, country: country)
        if !lines.isEmpty {
            VStack(alignment: .leading, spacing: 8) {
                WarningText(lines[0])
                ForEach(Array(lines.dropFirst().enumerated()), id: \.offset) { _, line in
                    Text(line).font(.post(size: 17)).foregroundStyle(Palette.ink).lineSpacing(3)
                }
            }
            .fixedSize(horizontal: false, vertical: true)
        }
    }
}

/// Wer hat schon Widerspruch oder Klage erhoben? Ist der Weg nicht eindeutig, liest der Nutzer am Brief nach; erst dann gibt es eine Vorlage.
struct RemedyChoice: View {
    @Environment(\.modelContext) private var context
    @Environment(\.keep) private var keep
    @Bindable var item: LetterCase
    let deadline: LetterAnalysis.Deadline

    var body: some View {
        if !item.isClosed, let options = Remedy.printed(for: deadline)?.options, !options.isEmpty {
            VStack(alignment: .leading, spacing: 10) {
                Text(T("remedy.which")).font(.post(size: 17, strong: true)).foregroundStyle(Palette.ink)
                Text(T("remedy.ask")).font(.post(size: 17)).foregroundStyle(Palette.ink).lineSpacing(3)
                ChoiceRows(options: options.map { Choice(id: $0.id, title: $0.title) }, selection: Binding(get: { deadline.chosenRemedy ?? "" }, set: {
                    item.choose(remedy: $0, for: deadline)
                    keep(context)
                }))
            }
            .fixedSize(horizontal: false, vertical: true)
        }
    }
}

/// Könnte eine Kündigung sein: Die Frage steht groß da, mit dem Grund, warum sie zählt. Bei „Ja“ kommt der feste Hinweis mit den kurzen Fristen.
/// Bei sicher harmlosen Briefen bleibt nur ein Satz zum Antippen.
struct TerminationQuestion: View {
    @Environment(\.modelContext) private var context
    @Environment(\.keep) private var keep
    @Bindable var item: LetterCase
    let analysis: LetterAnalysis

    var body: some View {
        if !item.isClosed, let offer = Termination.offer(analysis) {
            let reason = Termination.reason(country: item.rulesCountry, kind: offer.kind)
            if isSmall(offer) {
                Button(T("termination.report", reason)) { answer(offer.kind == .job ? "job" : offer.kind == .home ? "home" : "yes") }
                    .buttonStyle(.textLink)
            } else {
                VStack(alignment: .leading, spacing: 10) {
                    Text(reason).font(isQuiet(offer) ? .post(size: 17, strong: true) : .post(.title3, strong: true)).foregroundStyle(Palette.ink)
                    if case .question(let kind) = offer {
                        Text(Termination.question(kind)).font(.post(size: 17)).foregroundStyle(Palette.ink).lineSpacing(3)
                    }
                    ChoiceRows(options: options(offer.kind), selection: Binding(get: { selected(offer.kind) }, set: { answer($0) }))
                }
                .fixedSize(horizontal: false, vertical: true)
            }
        }
    }

    /// Nichts klingt nach Kündigung: dieselbe Frage, nur kleiner.
    private func isQuiet(_ offer: Termination.Offer) -> Bool {
        if case .notice = offer { return true }
        return false
    }

    /// Wirkt der Brief verdächtig, steht die Warnung vorn, nicht die Frage ohne Anlass.
    private func isSmall(_ offer: Termination.Offer) -> Bool {
        switch offer {
        case .question: return false
        case .notice: return item.isSuspicious && analysis.toldTermination == nil
        case .link: return analysis.toldTermination == nil
        }
    }

    /// Weiß die App nicht, ob es um Arbeit oder Wohnung geht, fragt sie das gleich mit: Davon hängt ab, was dann gilt.
    private func options(_ kind: Termination.Kind) -> [Choice] {
        let yes = kind == .open ? [Choice(id: "job", title: T("termination.ask.yes.job")), Choice(id: "home", title: T("termination.ask.yes.home"))]
            : [Choice(id: "yes", title: T("termination.ask.yes"))]
        return yes + [Choice(id: "no", title: T("termination.ask.no"))]
    }

    private func selected(_ kind: Termination.Kind) -> String {
        guard let told = analysis.toldTermination else { return "" }
        guard told else { return "no" }
        return kind != .open ? "yes" : analysis.toldKind == .job ? "job" : analysis.toldKind == .home ? "home" : ""
    }

    private func answer(_ id: String) {
        item.answerTermination(id)
        keep(context)
    }
}

/// Kündigung vom Arbeitgeber oder Vermieter: fester Hinweis auf die Frist im Gesetz, ohne gerechnetes Datum.
struct TerminationBlock: View {
    let kind: Termination.Kind
    let country: String

    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            WarningText(Termination.title(kind))
            Text(Termination.text(country: country, kind: kind)).font(.post(size: 17)).foregroundStyle(Palette.ink).lineSpacing(3)
        }
        .fixedSize(horizontal: false, vertical: true)
    }
}
