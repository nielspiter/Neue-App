import SwiftUI
import SwiftData
import PhotoCore

/// „Akte“: Name, der Betrag und bei laufender Frist dasselbe Band wie auf „Fristen“, sonst der Verlauf (`CaseTimeline`); dann die eine Frage („Hat … geantwortet?“) oder der nächste Schritt.
/// Darunter Zeilen zu Brief, Rechenweg, Angaben und Verjährung.
@MainActor
struct CaseDetailView: View {
    @Environment(\.dismiss) private var dismiss
    @Environment(\.modelContext) private var context
    @Query private var cases: [CaseFile]
    @Bindable var file: CaseFile
    @State private var letter: LetterMode?
    @State private var editingDetails = false
    /// Schritt, für den gerade der Tag gewählt wird.
    @State private var dating: CaseAction?
    @State private var confirmBack = false
    @Environment(\.today) private var today
    @State private var paying = false
    @State private var showsOther = false
    @State private var confirmDelete = false
    @State private var problem: String?
    /// Mitteilungen abgelehnt: kurzer Hinweis, dass keine Erinnerung kommt (Sammelklagen-P3).
    @State private var remindersOff = false
    @AppStorage(LookVariant.storageKey) private var lookRaw = LookVariant.classic.rawValue

    /// Neue Gestaltung nach einer Ablehnung: der nächste Schritt; nil = bisheriger Aufbau.
    private var rejectedLink: CaseAction? {
        LookVariant.shown(lookRaw) == .bold ? RejectedPath.link(file, now: today) : nil
    }

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 24) {
                if !subtitle.isEmpty {
                    Text(subtitle).font(Typo.text(15, .regular, .subheadline)).foregroundStyle(Palette.muted)
                        .fixedSize(horizontal: false, vertical: true)
                }
                if file.kind == .proceeding {
                    RegistrationBody(file: file, paying: $paying)
                    VStack(alignment: .leading, spacing: 0) {
                        Hairline()
                        ReceiptsRow(file: file)
                        Hairline()
                    }
                } else if let link = rejectedLink {
                    RejectedLead(file: file, link: link, perform: perform)
                    rows
                } else {
                    overview
                    nextStep
                    if remindersOff, file.activeDeadline != nil { remindersHint }
                    rows
                }
                VStack(alignment: .leading, spacing: 0) {
                    if file.previousStage != nil {
                        quietButton(T(file.isOpen ? "case.stepBack" : "case.reopen"), Palette.accent) { confirmBack = true }
                            .accessibilityIdentifier("stepBack")
                    }
                    quietButton(T("case.delete"), Palette.bad) { confirmDelete = true }
                        .accessibilityIdentifier("deleteCase")
                }
            }
            .padding(.horizontal, BandMetrics.edge)
            .padding(.bottom, 32)
        }
        .background(Palette.paper)
        .fixedHeader {
            // In der neuen Gestaltung ist der Satz die Überschrift, der Name steht kleiner darüber.
            SheetHeader(title: file.kind == .proceeding ? file.listTitle : file.counterparty,
                        font: rejectedLink == nil ? Typo.title : Typo.lead(.semibold), lines: 3) { dismiss() }
        }
        .fullScreenCover(item: $letter) { mode in NavigationStack { LetterView(file: file, mode: mode) } }
        .sheet(isPresented: $editingDetails) { DetailsSheet(file: file) }
        .sheet(item: $dating) { a in StepDateSheet(file: file, action: a) }
        .confirmationDialog(T("case.stepBack.q"), isPresented: $confirmBack, titleVisibility: .visible) {
            Button(T(file.isOpen ? "case.stepBack" : "case.reopen")) { file.stepBack() }
            Button(T("common.cancel"), role: .cancel) {}
        }
        .sheet(isPresented: $paying) { PaidSheet(file: file) }
        .sheet(isPresented: $showsOther) { OtherAnswerSheet(file: file) }
        .onAppear {
            // Nur für automatische Bildschirmfotos (`-shotLetter YES`): Brief direkt zeigen.
            if UserDefaults.standard.bool(forKey: "shotLetter"), file.kind != .proceeding {
                letter = file.letterText.isEmpty ? .first : .sentFirst
            }
            // Ebenso (`-shotTrip YES`): „Ihre Angaben“ und darin „Reise und Vorfall“.
            if UserDefaults.standard.bool(forKey: "shotTrip") { editingDetails = true }
            // Ebenso (`-shotSent YES`): den Tag des Briefs wählen.
            if UserDefaults.standard.bool(forKey: "shotSent"), file.stage == .draft, file.kind != .proceeding { dating = .markSent }
        }
        .task { if file.activeDeadline != nil { remindersOff = await SentFlow.remindersBlocked() } }
        // Erstes „Als gesendet“ (hier oder im Brief): Erlaubnis für Mitteilungen erfragen und die Erinnerung planen.
        .onChange(of: file.stageRaw) { _, raw in
            guard raw == Deadlines.Stage.waitingFirst.rawValue || raw == Deadlines.Stage.waitingSecond.rawValue else { return }
            let list = cases
            Task { remindersOff = await SentFlow.afterSent(cases: list) }
        }
        .confirmationDialog(T("case.delete.q", file.listTitle), isPresented: $confirmDelete, titleVisibility: .visible) {
            Button(T("case.delete"), role: .destructive) {
                let id = file.uuid
                // Die Belege erst danach: Ist die Akte noch da, sind sie es auch.
                guard CaseStore.remove([file], from: context) else {
                    problem = T("delete.failed")
                    return
                }
                ReceiptStore.shared.removeAll(of: id)
                dismiss()
            }
            Button(T("common.cancel"), role: .cancel) {}
        } message: {
            if !ReceiptStore.shared.list(file.uuid).isEmpty { Text(T("receipts.deleted")) }
        }
        .tellsProblem($problem)
    }

    private var subtitle: String {
        // Bei Klagen steht der Name schon darüber; hier gegen wen.
        var parts: [String] = [file.kind == .proceeding ? file.counterparty : file.reference]
        if !file.origin.isEmpty { parts.append([file.origin, file.via, file.destination].filter { !$0.isEmpty }.joined(separator: " → ")) }
        if let d = file.travel { parts.append(d.dayMonthYear) }
        return parts.filter { !$0.isEmpty }.joined(separator: ", ")
    }

    private func quietButton(_ title: String, _ color: Color, action: @escaping () -> Void) -> some View {
        Button(action: action) {
            Text(title).font(Typo.text(17)).foregroundStyle(color)
                .multilineTextAlignment(.leading)
                .fixedSize(horizontal: false, vertical: true)
                .frame(maxWidth: .infinity, minHeight: 48, alignment: .leading)
                .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
    }

    /// Je nach Stand (CaseFlow.actions): Satz, gefüllter Hauptknopf, Textlinks – und immer gleich die Antworten als gleichrangige Knöpfe
    /// „Geld ist da“, „Abgelehnt“, „Etwas anderes“. Sie bleiben auch nach Fristende erreichbar (Sammelklagen-P5).
    @ViewBuilder private var nextStep: some View {
        let actions = CaseFlow.actions(file, now: today)
        let main = CaseFlow.main(file, now: today)
        let answers = actions.filter { $0 == .paid || $0 == .rejected }
        if file.stage != .paid {
            VStack(alignment: .leading, spacing: 14) {
                if file.stage != .draft, file.letterIsOutdated, !file.hasNoClaim {
                    Text(T("case.step.outdated", file.counterparty))
                        .font(Typo.text(17, .regular, .body)).foregroundStyle(Palette.ink)
                        .fixedSize(horizontal: false, vertical: true)
                        .accessibilityIdentifier("letterOutdated")
                }
                if file.hasNoClaim {
                    Text(T("case.step.noClaim")).font(Typo.text(17, .regular, .body)).foregroundStyle(Palette.ink)
                        .fixedSize(horizontal: false, vertical: true)
                        .accessibilityIdentifier("noClaim")
                }
                if file.hasNoClaim ? file.stage == .conciliation : !showsOnlyQuestion {
                    // Ohne laufende Frist sagt der Verlauf nicht, wer am Zug ist.
                    if file.activeDeadline == nil { TurnLine(party: file.counterparty, yours: TurnLine.isYours(file, now: today)) }
                    Text(stepText).font(Typo.text(17, .regular, .body)).foregroundStyle(Palette.ink)
                        .fixedSize(horizontal: false, vertical: true)
                }
                if let main, !answers.contains(main) {
                    MainButton(title: RegistrationFields.actionTitle(main)) { perform(main) }
                        .accessibilityIdentifier(main == .letter ? "openLetter" : "main.\(main.rawValue)")
                }
                ForEach(actions.filter { $0 != main && !answers.contains($0) }, id: \.self) { a in
                    TextLink(title: RegistrationFields.actionTitle(a)) { perform(a) }
                        .accessibilityIdentifier("action.\(a.rawValue)")
                }
                if !answers.isEmpty { answerBlock(answers, main: main).padding(.top, showsOnlyQuestion ? 0 : 10) }
            }
        }
    }

    /// Nach einer Ablehnung ist die Frage beantwortet; dann bleibt nur „Geld ist da“.
    @ViewBuilder private func answerBlock(_ answers: [CaseAction], main: CaseAction?) -> some View {
        let choices = answers.map { a in
            AnswerRow.Choice(title: RegistrationFields.actionTitle(a), id: (a == main ? "main." : "action.") + a.rawValue) { perform(a) }
        }
        if answers.count > 1 {
            AnswerQuestion(party: file.counterparty, isLate: CaseFlow.isOverdue(file, now: today), choices: choices + [
                AnswerRow.Choice(title: T("other.title"), id: "otherAnswer") { showsOther = true }
            ])
        } else {
            AnswerRow(choices: choices)
        }
    }

    /// Die Frist läuft noch: Band und Frage sagen alles, ein Satz dazu wäre doppelt. Am letzten Tag steht er wieder da.
    private var showsOnlyQuestion: Bool {
        guard let d = file.activeDeadline else { return false }
        return Deadlines.daysLeft(until: d, now: today) > 0
    }

    // MARK: Betrag und Verlauf

    private var overview: some View {
        let span = DeadlineSpan(file: file, now: today)
        // Mit laufender Frist sagt das Band alles; sonst steht der Verlauf da.
        let steps = span == nil ? CaseTimeline.steps(file, now: today) : []
        return VStack(alignment: .leading, spacing: 20) {
            VStack(alignment: .leading, spacing: 2) {
                BigNumber(text: shownAmount.money(), size: 68)
                if file.kind == .flight, file.persons > 1, file.stage != .paid {
                    Text(T("case.amount.persons", file.persons, file.amountHigh.money())).font(Typo.text(15, .regular, .subheadline)).foregroundStyle(Palette.muted)
                        .fixedSize(horizontal: false, vertical: true)
                }
            }
            .accessibilityElement(children: .ignore)
            .accessibilityLabel(amountLabel)
            .accessibilityIdentifier("caseAmount")
            if let span { deadline(span) }
            if !steps.isEmpty { TimelineTrack(steps: steps, color: file.stage == .paid ? Palette.paid : Palette.accent) }
        }
    }

    private func deadline(_ span: DeadlineSpan) -> some View {
        VStack(alignment: .leading, spacing: 2) {
            DeadlineBand(span: span, showsLeft: true)
            if let next = nextIfSilent {
                Text(next).font(Typo.text(15, .regular, .subheadline)).foregroundStyle(Palette.muted)
                    .fixedSize(horizontal: false, vertical: true)
            }
        }
        .accessibilityElement(children: .ignore)
        .accessibilityLabel([span.a11y, nextIfSilent ?? ""].filter { !$0.isEmpty }.joined(separator: " "))
        .accessibilityIdentifier("caseBand")
    }

    /// „Ohne Antwort: Erinnerung schreiben“; nach Fristende steht der Schritt schon als Knopf da.
    private var nextIfSilent: String? {
        guard !CaseFlow.isOverdue(file, now: today), !file.hasNoClaim else { return nil }
        switch file.stage {
        case .waitingFirst: return file.letterIsOutdated ? nil : T("case.ifSilent", T("deadlines.remind"))
        case .waitingSecond: return file.letterIsOutdated ? nil : T("case.ifSilent", T(file.isGerman ? "case.tl.body" : "case.tl.body.abroad"))
        default: return nil
        }
    }

    private var amountLabel: String {
        var parts = [T(file.stage == .paid ? "case.amount.paid" : "case.amount") + ": " + shownAmount.money()]
        if file.kind == .flight, file.persons > 1, file.stage != .paid { parts.append(T("case.amount.persons", file.persons, file.amountHigh.money())) }
        return parts.joined(separator: ". ")
    }

    private var shownAmount: Double { file.stage == .paid ? file.paidAmount : file.claimAmount }

    // MARK: Zeilen

    private var rows: some View {
        VStack(alignment: .leading, spacing: 0) {
            Hairline()
            ForEach(Array(file.oldLetters.enumerated()), id: \.offset) { _, old in oldLetterRows(old) }
            if file.stage != .draft, !file.letterText.isEmpty { letterRow(.sentFirst, "case.yourLetter") }
            if file.stage != .draft, !file.reminderText.isEmpty { letterRow(.sentReminder, "letter.title.reminder") }
            if !file.reasonKeys.isEmpty {
                NavigationLink { ReasonsPage(file: file) } label: {
                    LinkRow(title: T("case.why"), value: TPlural("case.reasons", count: file.reasonKeys.count, file.reasonKeys.count))
                }
                .buttonStyle(.plain)
                .accessibilityIdentifier("caseReasons")
                Hairline()
            }
            Button { editingDetails = true } label: { LinkRow(title: T("details.title")) }
                .buttonStyle(.plain)
                .accessibilityIdentifier("editDetails")
            Hairline()
            ReceiptsRow(file: file)
            Hairline()
            if let limit = file.limit(), file.stage != .paid, !file.hasNoClaim {
                NavigationLink { LimitPage(limit: limit) } label: { LimitPage.row(limit, now: today) }
                    .buttonStyle(.plain)
                    .accessibilityIdentifier("caseLimit")
                Hairline()
            }
        }
    }

    @ViewBuilder private func letterRow(_ mode: LetterMode, _ key: String) -> some View {
        let day = mode == .sentReminder ? file.remindedAt : file.sentAt
        let isOutdated = mode == .sentReminder ? file.reminderIsOutdated : file.letterIsOutdated
        Button { letter = mode } label: {
            LinkRow(title: T(key), value: [day?.dayMonth ?? "", isOutdated ? T("letter.outdated.short") : ""].filter { !$0.isEmpty }.joined(separator: ", "))
        }
        .buttonStyle(.plain)
        .accessibilityIdentifier(mode.rawValue)
        Hairline()
    }

    /// Durch einen neuen Brief ersetzte Schreiben: unverändert nachzulesen.
    @ViewBuilder private func oldLetterRows(_ old: SentLetter) -> some View {
        ForEach([(old.letterText, old.sentAt, "case.oldLetter"), (old.reminderText, old.remindedAt, "case.oldReminder")]
            .filter { !$0.0.isEmpty }, id: \.2) { text, day, key in
            NavigationLink { OldLetterPage(title: T(key), text: text, day: day) } label: { LinkRow(title: T(key), value: day?.dayMonth ?? "") }
                .buttonStyle(.plain)
                .accessibilityIdentifier(key)
            Hairline()
        }
    }

    private func perform(_ a: CaseAction) {
        switch a {
        case .letter, .letterAgain: letter = .first
        case .remind: letter = .reminder
        // Jeder Schritt mit wählbarem Tag und Bestätigung; nichts passiert mit einem einzigen Tipp.
        case .markSent, .markReminded, .rejected, .conciliation: dating = a
        case .paid: paying = true
        case .conciliationLink: open("https://schlichtung-reise-und-verkehr.de")
        case .conciliationAbroad: open("https://europa.eu/youreurope/citizens/travel/passenger-rights/index_\(AppLang.current).htm")
        case .openRegister, .markRegistered, .proceedingEnded: break
        }
    }

    private func open(_ address: String) {
        if let url = URL(string: address) { UIApplication.shared.open(url) }
    }

    private var remindersHint: some View {
        VStack(alignment: .leading, spacing: 4) {
            Text(T("case.remindersOff")).font(Typo.text(15, .regular, .subheadline)).foregroundStyle(Palette.muted)
                .fixedSize(horizontal: false, vertical: true)
            if let url = URL(string: UIApplication.openNotificationSettingsURLString) {
                Link(T("case.remindersOff.open"), destination: url)
                    .font(Typo.text(15, .semibold, .subheadline)).foregroundStyle(Palette.accent)
                    .frame(minHeight: 44)
            }
        }
        .accessibilityIdentifier("remindersOff")
    }

    private var stepText: String {
        switch file.stage {
        case .draft: return T(LetterBuilder.gaps(file).isEmpty ? "case.step.draft" : "case.step.gaps")
        case .waitingFirst, .waitingSecond:
            guard let d = file.activeDeadline else { return "" }
            let left = Deadlines.daysLeft(until: d, now: today)
            if left == 0 { return T("case.step.today", file.counterparty) }
            if left > 0 { return T("case.step.waiting", file.counterparty, d.shortDay) }
            let overdue = T("case.step.overdue", file.counterparty)
            guard file.stage == .waitingSecond else { return overdue }
            if CaseFlow.canConciliate(file, now: today) { return overdue + " " + T(file.isGerman ? "case.step.rejected" : "case.step.abroad") }
            return overdue + " " + T("case.step.conciliationFrom", (file.conciliationFrom ?? d).longDay)
        case .conciliation: return T(file.isGerman ? "case.step.conciliation" : "case.step.conciliation.abroad")
        case .rejected: return T("case.step.notLost") + " " + T(file.isGerman ? "case.step.rejected" : "case.step.abroad")
        case .paid: return T("case.step.paid", file.paidAmount.money())
        case .registered: return RegistrationFields.stepText(file)
        }
    }
}

/// Der Verlauf einer Akte: was geschehen ist, wo heute liegt, was als Nächstes kommt.
enum CaseTimeline {
    enum State: Equatable { case done, today, open }

    struct Step: Equatable {
        let title: String
        var value = ""
        let state: State
    }

    static func steps(_ c: CaseFile, now: Date = .now, calendar: Calendar = TextLanguage.calendar) -> [Step] {
        // Verbandsklagen haben keinen Brief und keine Zahlfrist.
        guard c.kind != .proceeding else { return [] }
        if c.stage == .draft {
            return [Step(title: T("case.tl.send"), state: .open),
                    Step(title: T("case.tl.answerTime"), value: T("deadlines.days", Deadlines.firstDays), state: .open)]
        }
        func day(_ d: Date) -> String {
            calendar.component(.year, from: d) == calendar.component(.year, from: now) ? d.dayMonth : d.dayMonthYear
        }
        let body = T(c.isGerman ? "case.tl.body" : "case.tl.body.abroad")
        typealias Event = (title: String, date: Date?)
        let rejected: Event = (T("case.rejected"), c.rejectedAt), applied: Event = (T("case.tl.applied"), c.conciliationAt)
        // Liegt der Fall bei der Schlichtung, kam die Absage vorher; sonst war sie das Ende.
        var events: [Event] = [(T("case.tl.sent"), c.sentAt), (T("case.tl.reminded"), c.remindedAt)]
        events += c.stage == .conciliation ? [rejected, applied] : [applied, rejected]
        events.append((T("deadlines.paid"), c.paidAt))
        var out: [Step] = []
        for event in events {
            if let date = event.date { out.append(Step(title: event.title, value: day(date), state: .done)) }
        }
        if let end = c.activeDeadline {
            let left = Deadlines.daysLeft(until: end, now: now)
            let second = c.stage == .waitingSecond
            if left < 0 {
                out.append(Step(title: T("case.tl.end"), value: day(end), state: .done))
                if second, !CaseFlow.canConciliate(c, now: now), let from = c.conciliationFrom {
                    out.append(Step(title: T("band.today"), state: .today))
                    out.append(Step(title: body, value: T("case.tl.from", day(from)), state: .open))
                } else {
                    out.append(Step(title: T("band.today"), value: T("turn.a11y.you").withoutPeriod, state: .today))
                }
                return out
            }
            if left == 0 {
                out.append(Step(title: T("band.today"), value: T("case.tl.end"), state: .today))
            } else {
                out.append(Step(title: T("band.today"), value: T("case.left", left == 1 ? T("deadlines.day1") : T("deadlines.days", left)), state: .today))
                out.append(Step(title: T("case.tl.end"), value: day(end), state: .open))
            }
            out.append(Step(title: second ? body : T("deadlines.remind"), value: T("case.tl.noAnswer"), state: .open))
        } else if c.stage == .conciliation {
            out.append(Step(title: T("case.tl.result"), state: .open))
        } else if c.stage == .rejected, c.conciliationAt == nil {
            out.append(Step(title: body, state: .open))
        }
        return out
    }
}

/// Der Verlauf als gerade Bahn nach unten: dunkel vergangen, hell steht aus, der schwarze Strich ist heute.
struct TimelineTrack: View {
    let steps: [CaseTimeline.Step]
    var color: Color = Palette.accent
    @Environment(\.dynamicTypeSize) private var typeSize

    var body: some View {
        VStack(alignment: .leading, spacing: 2) {
            ForEach(steps.indices, id: \.self) { row($0) }
        }
        .accessibilityElement(children: .contain)
        .accessibilityIdentifier("caseTimeline")
    }

    private func row(_ i: Int) -> some View {
        let step = steps[i], isToday = step.state == .today, isLast = i == steps.count - 1
        let big = typeSize.isAccessibilitySize
        let layout = big ? AnyLayout(VStackLayout(alignment: .leading, spacing: 2)) : AnyLayout(HStackLayout(alignment: .firstTextBaseline, spacing: 12))
        return layout {
            Text(step.title).font(Typo.text(17, isToday ? .semibold : .regular))
                .foregroundStyle(step.state == .open ? Palette.muted : Palette.ink)
            if !big { Spacer(minLength: 0) }
            if !step.value.isEmpty {
                Text(step.value).font(Typo.text(17, isToday ? .semibold : .regular))
                    .foregroundStyle(isToday ? Palette.accent : Palette.muted)
                    .multilineTextAlignment(big ? .leading : .trailing)
            }
        }
        .fixedSize(horizontal: false, vertical: true)
        .padding(.vertical, 8)
        .padding(.leading, 40)
        .frame(maxWidth: .infinity, minHeight: 44, alignment: .leading)
        .background(alignment: .leading) { piece(step.state, isLast: isLast).frame(width: 24).accessibilityHidden(true) }
        .accessibilityElement(children: .combine)
    }

    /// Ein Stück der Bahn, so hoch wie seine Zeile. Beim heutigen Tag wechselt die Farbe genau am Strich.
    private func piece(_ state: CaseTimeline.State, isLast: Bool) -> some View {
        let shape = TrackPiece(isTip: isLast)
        let mark = state == .today
        return ZStack {
            // Nach „Heute“ folgt nichts mehr: Dann ist alles vergangen, auch die Spitze.
            shape.fill(state == .open || (mark && !isLast) ? Palette.bandOpen : color)
            if mark {
                if !isLast { shape.fill(color).mask(alignment: .top) { GeometryReader { geo in Rectangle().frame(height: geo.size.height / 2) } } }
                Capsule().fill(Palette.ink).frame(width: 24, height: 3)
            }
        }
    }
}

/// 12 breit; das letzte Stück läuft in eine Pfeilspitze nach unten aus, als ein Umriss.
struct TrackPiece: Shape {
    let isTip: Bool

    func path(in rect: CGRect) -> Path {
        let half: CGFloat = 6
        guard isTip else { return Path(CGRect(x: rect.midX - half, y: rect.minY, width: 2 * half, height: rect.height)) }
        let neck = max(rect.maxY - 16, rect.minY)
        return Path { path in
            path.addLines([
                CGPoint(x: rect.midX - half, y: rect.minY), CGPoint(x: rect.midX + half, y: rect.minY), CGPoint(x: rect.midX + half, y: neck),
                CGPoint(x: rect.maxX, y: neck), CGPoint(x: rect.midX, y: rect.maxY), CGPoint(x: rect.minX, y: neck),
                CGPoint(x: rect.midX - half, y: neck)
            ])
            path.closeSubpath()
        }
    }
}

/// Ein ersetzter Brief, Wort für Wort wie verschickt.
struct OldLetterPage: View {
    let title: String
    let text: String
    let day: Date?

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 16) {
                Text([day.map { T("letter.sentOn", $0.longDay) + "." } ?? "", T("letter.outdated")].filter { !$0.isEmpty }.joined(separator: " "))
                    .font(Typo.text(15, .regular, .subheadline)).foregroundStyle(Palette.muted)
                Text(text).font(Typo.text(15)).foregroundStyle(Palette.ink).lineSpacing(3).textSelection(.enabled)
                    .accessibilityIdentifier("oldLetterText")
            }
            .fixedSize(horizontal: false, vertical: true)
            .frame(maxWidth: .infinity, alignment: .leading)
            .padding(20)
        }
        .background(Palette.paper)
        .statusBarShield(Palette.paper)
        .navigationTitle(title)
        .navigationBarTitleDisplayMode(.inline)
    }
}

/// „Rechenweg“: alle Gründe in ganzen Sätzen, darunter die Rechtsgrundlage.
struct ReasonsPage: View {
    let file: CaseFile

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 0) {
                RowStack(items: file.reasonKeys) { ReasonRow(key: $0) }
                if !file.sourceKey.isEmpty {
                    Text(T(file.sourceKey)).font(Typo.text(15, .regular, .subheadline)).foregroundStyle(Palette.muted)
                        .fixedSize(horizontal: false, vertical: true)
                        .padding(.top, 16)
                }
            }
            .frame(maxWidth: .infinity, alignment: .leading)
            .padding(.horizontal, 20).padding(.vertical, 12)
        }
        .background(Palette.paper)
        .statusBarShield(Palette.paper)
        .navigationTitle(T("case.why"))
        .navigationBarTitleDisplayMode(.inline)
    }
}

/// Bis wann man fordern kann, je Verkehrsmittel und Land: der ganze Hinweis. Abgelaufen steht es deutlich da.
struct LimitPage: View {
    let limit: CaseFile.Limit
    @Environment(\.today) private var today

    static func isOver(_ limit: CaseFile.Limit, now: Date) -> Bool { Deadlines.daysLeft(until: limit.date, now: now) < 0 }

    /// Titel und Wert der Zeile. In anderen Ländern steht kein Datum da: Es gilt oft eine kürzere Frist.
    static func texts(_ limit: CaseFile.Limit, now: Date) -> (title: String, value: String) {
        if isOver(limit, now: now) { return (T("case.limit.over"), limit.date.dayMonthYear) }
        switch limit.kind {
        case .german: return (T("case.limit.expires"), limit.date.dayMonthYear)
        case .ninemonths, .rail, .bus: return (T("case.limit.apply"), limit.date.dayMonthYear)
        case .abroad: return (T("case.limit"), T("case.limit.country"))
        }
    }

    static func row(_ limit: CaseFile.Limit, now: Date) -> some View {
        let t = texts(limit, now: now)
        return LinkRow(title: t.title, value: t.value, isStrong: isOver(limit, now: now))
    }

    var body: some View {
        ScrollView {
            Text(T("case.limit.\(limit.kind.rawValue)", limit.date.longDay)).font(Typo.text(17)).foregroundStyle(Palette.ink).lineSpacing(3)
                .fixedSize(horizontal: false, vertical: true)
                .frame(maxWidth: .infinity, alignment: .leading)
                .padding(20)
                .accessibilityIdentifier("limitText")
        }
        .background(Palette.paper)
        .statusBarShield(Palette.paper)
        .navigationTitle(T(Self.isOver(limit, now: today) ? "case.limit.over" : "case.limit"))
        .navigationBarTitleDisplayMode(.inline)
    }
}

/// Verbandsklage (Sammelklagen-P1): kein Brief, keine Zahlfrist. Registerfelder zum Kopieren, Link zum Register,
/// danach Stand „angemeldet“.
@MainActor
struct RegistrationBody: View {
    @Bindable var file: CaseFile
    @Binding var paying: Bool
    @State private var copied: String?
    @State private var catalog = CatalogStore.shared
    @State private var dating: CaseAction?
    @Environment(\.today) private var today

    private var proceeding: Proceeding? { catalog.proceeding(id: file.proceedingID) }
    private var hasDate: Bool { file.stage == .draft && proceeding?.registrationUntil != nil }

    var body: some View {
        let actions = CaseFlow.actions(file)
        let answers = actions.filter { $0 == .paid || $0 == .proceedingEnded }
        VStack(alignment: .leading, spacing: 18) {
            if hasDate, let p = proceeding {
                if ClaimBand.fits(p, now: today) {
                    ClaimBand(proceeding: p, size: 68)
                } else {
                    RegistrationDeadline(proceeding: p)
                }
            }
            // Der letzte Tag steht schon darüber; dann folgt nur noch, wie man sich anmeldet.
            if RegistrationFields.showsSteps(file, proceeding, now: today) {
                VStack(alignment: .leading, spacing: 10) {
                    let steps = RegistrationFields.steps
                    ForEach(steps.indices, id: \.self) { StepRow(number: $0 + 1, text: steps[$0]) }
                }
                .accessibilityIdentifier("registrationStep")
            } else {
                Text(RegistrationFields.stepText(file, proceeding, now: today))
                    .font(Typo.text(17, .regular, .body)).foregroundStyle(Palette.ink)
                    .fixedSize(horizontal: false, vertical: true)
                    .accessibilityIdentifier("registrationStep")
            }
            if let main = actions.first {
                MainButton(title: RegistrationFields.actionTitle(main)) { perform(main) }
                    .accessibilityIdentifier("main.\(main.rawValue)")
            }
            ForEach(actions.dropFirst().filter { !answers.contains($0) }, id: \.self) { a in
                TextLink(title: RegistrationFields.actionTitle(a)) { perform(a) }
                    .accessibilityIdentifier("action.\(a.rawValue)")
            }
            if !answers.isEmpty {
                AnswerRow(choices: answers.map { a in
                    AnswerRow.Choice(title: RegistrationFields.actionTitle(a), id: "action." + a.rawValue) { perform(a) }
                })
            }
            if file.stage == .draft, let p = proceeding, p.state(now: today) == .soon { WatchToggle(proceeding: p) }
            if file.isOpen { fieldsBlock }
            if proceeding == nil, !file.proceedingID.isEmpty {
                Text(T("reg.unknown")).font(Typo.text(15, .regular, .subheadline)).foregroundStyle(Palette.muted)
                    .fixedSize(horizontal: false, vertical: true)
            }
            Text(T("reg.hint")).font(Typo.text(13, .regular, .footnote)).foregroundStyle(Palette.muted)
                .fixedSize(horizontal: false, vertical: true)
        }
        .sheet(item: $dating) { a in StepDateSheet(file: file, action: a) }
        .onAppear { catalog.markSeen(file.proceedingID) }
    }

    private func perform(_ a: CaseAction) {
        switch a {
        case .openRegister: UIApplication.shared.open(proceeding?.registerLink ?? ProceedingCatalog.registerURL)
        case .markRegistered, .proceedingEnded, .rejected: dating = a
        case .paid: paying = true
        default: break
        }
    }

    /// Eigene Angaben zum Eintippen, Angaben zum Verfahren zum Kopieren.
    private var fieldsBlock: some View {
        let fields = RegistrationFields.fields(file, proceeding)
        return VStack(alignment: .leading, spacing: 0) {
            HStack(alignment: .firstTextBaseline) {
                SectionTitle(T("reg.title"))
                Spacer(minLength: 12)
                Button(copied == "*" ? T("reg.copied") : T("reg.copyAll")) {
                    UIPasteboard.general.string = RegistrationFields.text(file, proceeding)
                    copied = "*"
                }
                .font(Typo.text(15, .semibold, .subheadline)).foregroundStyle(Palette.accent)
                .frame(minHeight: 44)
                .accessibilityIdentifier("copyAll")
            }
            .padding(.bottom, 6)
            editable(fields[0].label, $file.passengerName)
            editable(fields[1].label, $file.address)
            editable(fields[2].label, $file.customerNumber)
            ForEach(fields.dropFirst(3), id: \.label) { f in fixedRow(f) }
        }
    }

    private func editable(_ label: String, _ text: Binding<String>) -> some View {
        VStack(alignment: .leading, spacing: 2) {
            Text(label).font(Typo.text(13, .regular, .footnote)).foregroundStyle(Palette.muted)
            TextField(T("reg.f.empty"), text: text, prompt: Text(T("reg.f.empty")).foregroundColor(Palette.placeholder), axis: .vertical)
                .font(Typo.text(16, .regular, .body)).foregroundStyle(Palette.ink)
        }
        .padding(.vertical, 10)
        .overlay(alignment: .bottom) { Hairline() }
    }

    private func fixedRow(_ f: LetterBuilder.Field) -> some View {
        HStack(alignment: .firstTextBaseline, spacing: 12) {
            VStack(alignment: .leading, spacing: 2) {
                Text(f.label).font(Typo.text(13, .regular, .footnote)).foregroundStyle(Palette.muted)
                Text(f.value).font(Typo.text(16, .regular, .body)).foregroundStyle(Palette.ink)
                    .fixedSize(horizontal: false, vertical: true)
                    .textSelection(.enabled)
            }
            Spacer(minLength: 0)
            Button(copied == f.label ? T("reg.copied") : T("reg.copy")) {
                UIPasteboard.general.string = f.value
                copied = f.label
            }
            .font(Typo.text(15, .semibold, .subheadline)).foregroundStyle(Palette.accent)
            .frame(minHeight: 44)
        }
        .padding(.vertical, 10)
        .overlay(alignment: .bottom) { Hairline() }
    }
}

extension CaseAction: Identifiable {
    var id: String { rawValue }
}

/// Tag eines Schritts wählen und bestätigen („gesendet am …“). Vorgabe: heute.
struct StepDateSheet: View {
    @Environment(\.dismiss) private var dismiss
    let file: CaseFile
    let action: CaseAction
    /// Nach dem Sichern, z. B. eine neue Akte erst dann anlegen.
    var onSave: () -> Void = {}
    @State private var day = Date.now
    @Environment(\.today) private var today

    /// Welche Frist mit diesem Tag beginnt (`Deadlines`, dieselbe Rechnung wie danach in der Akte); sonst nil.
    static func deadline(_ action: CaseAction, on day: Date) -> Date? {
        switch action {
        case .markSent: return Deadlines.firstDeadline(sent: day)
        case .markReminded: return Deadlines.secondDeadline(reminded: day)
        default: return nil
        }
    }

    /// Frühester sinnvoller Tag: nicht vor dem vorigen Schritt.
    private var earliest: Date {
        let previous: Date?
        switch action {
        // Ein neuer Brief nach geänderten Angaben geht nicht vor dem alten heraus.
        case .markSent: previous = file.stage == .draft ? nil : file.sentAt
        case .markReminded: previous = file.sentAt
        case .conciliation, .rejected: previous = file.remindedAt ?? file.sentAt
        default: previous = nil
        }
        return min(previous ?? .distantPast, .now)
    }

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 20) {
                    DatePicker(T("step.day"), selection: $day, in: earliest...Date.now, displayedComponents: .date)
                        .editorField()
                    if let end = Self.deadline(action, on: day) { preview(end) }
                    Text(T("step.note")).font(Typo.text(13, .regular, .footnote)).foregroundStyle(Palette.muted)
                        .fixedSize(horizontal: false, vertical: true)
                }
                .padding(.horizontal, BandMetrics.edge).padding(.bottom, 24)
            }
            .background(Palette.paper)
            .statusBarShield(Palette.paper)
            .fixedHeader { SheetHeader(title: RegistrationFields.actionTitle(action), font: Typo.lead(.semibold), lines: 2) { dismiss() } }
            .fixedFooter {
                MainButton(title: T("common.save")) {
                    StepDateSheet.apply(action, to: file, on: day.noon)
                    onSave()
                    Haptics.success()
                    dismiss()
                }
                .accessibilityIdentifier("stepSave")
            }
        }
        .presentationDetents([.fraction(0.6), .large])
        .presentationBackground(Palette.paper)
    }

    /// Der Pfeil der Akte, wie er nach dem Sichern aussieht: Mit dem Tag wandert die Frist.
    private func preview(_ end: Date) -> some View {
        let left = Deadlines.daysLeft(until: end, now: today)
        let text = left < 0 ? T("band.over", end.dayMonthLong) : T("band.deadline.large", end.dayMonthLong) + ", " + CaseStatus.left(left)
        return VStack(alignment: .leading, spacing: 8) {
            DayArrow(look: .days(BandRule.openDays(left: left))).padding(.trailing, -BandMetrics.edge)
            Text(text).font(Typo.text(17, .semibold)).foregroundStyle(Palette.ink)
                .fixedSize(horizontal: false, vertical: true)
        }
        .accessibilityElement(children: .combine)
        .accessibilityIdentifier("stepDeadline")
    }

    /// Führt den Schritt aus und hält den Wortlaut des Briefs fest.
    static func apply(_ action: CaseAction, to file: CaseFile, on day: Date) {
        switch action {
        case .markSent:
            file.keepSentText(reminder: false, day: day)
            file.markSent(day)
        case .markReminded:
            file.keepSentText(reminder: true, day: day)
            file.markReminded(day)
        case .conciliation: file.markConciliation(day)
        case .rejected, .proceedingEnded: file.markRejected(day)
        case .markRegistered: file.markRegistered(day)
        case .letter, .letterAgain, .remind, .paid, .conciliationLink, .conciliationAbroad, .openRegister: break
        }
    }
}

/// Die gespeicherten Antworten einer Akte zum Ändern; jedes Öffnen beginnt mit dem Stand der Akte.
struct TripEdit: Identifiable {
    let id = UUID()
    let input: CheckInput

    init(_ file: CaseFile) { input = file.storedInput() }
}

/// Eigene Angaben für den Brief: Name, Anschrift, IBAN, Mitreisende, Buchung. Reise und Vorfall gehen durch dieselben Schritte wie
/// beim Prüfen; danach sind Betrag, Gründe, Frist und Brief neu gerechnet.
struct DetailsSheet: View {
    @Environment(\.dismiss) private var dismiss
    @Bindable var file: CaseFile
    @State private var trip: TripEdit?
    @State private var hasTrip = true

    private func openTrip() { trip = TripEdit(file) }

    private var tripText: String {
        let route = [file.origin, file.destination].filter { !$0.isEmpty }.joined(separator: " → ")
        return [file.reference.isEmpty ? file.counterparty : file.reference, route, file.travel?.dayMonthYear ?? ""].filter { !$0.isEmpty }.joined(separator: ", ")
    }

    var body: some View {
        NavigationStack {
            Form {
                Section {
                    LabeledField(title: T("details.name"), text: $file.passengerName).textContentType(.name)
                    LabeledField(title: T("details.address"), text: $file.address, hint: T("details.address.hint"), lines: true).textContentType(.fullStreetAddress)
                    LabeledField(title: T("details.iban"), text: $file.iban, hint: "DE…").textInputAutocapitalization(.characters).autocorrectionDisabled()
                    if !file.iban.isEmpty, !IBAN.isValid(file.iban) {
                        Text(T("details.iban.bad")).font(Typo.text(14, .medium, .footnote)).foregroundStyle(Palette.bad)
                    }
                } footer: {
                    Text(T("details.note"))
                }
                if file.kind == .flight {
                    Section {
                        Stepper(T("details.persons", file.persons), value: $file.persons, in: 1...9)
                        if file.persons > 1 { LabeledField(title: T("details.companions"), text: $file.coTravellers, lines: true) }
                    } footer: {
                        Text(T("details.persons.note"))
                    }
                }
                Section {
                    Button(action: openTrip) {
                        HStack(spacing: 10) {
                            VStack(alignment: .leading, spacing: 2) {
                                Text(T("details.trip")).font(Typo.text(13, .regular, .footnote)).foregroundStyle(Palette.muted)
                                Text(tripText).font(Typo.text(17)).foregroundStyle(Palette.ink)
                            }
                            .multilineTextAlignment(.leading)
                            .fixedSize(horizontal: false, vertical: true)
                            Spacer(minLength: 0)
                            Chevron()
                        }
                        .contentShape(Rectangle())
                    }
                    .buttonStyle(.plain)
                    .accessibilityIdentifier("editTrip")
                    LabeledField(title: T("letter.f.booking"), text: $file.bookingCode).textInputAutocapitalization(.characters)
                } footer: {
                    Text(T("details.trip.note"))
                }
                Section {
                    LabeledField(title: T("details.companyAddress"), text: $file.companyAddress, lines: true)
                } footer: {
                    Text(T("details.companyAddress.note"))
                }
            }
            // Vor der ersten Änderung festhalten, worauf ein schon verschickter Brief beruht.
            .onAppear { file.keepStamps() }
            // Das Blatt bringt seine Eingabe mit. Mit `isPresented` zeigte es beim ersten Öffnen den alten, leeren Wert.
            .sheet(item: $trip) { edit in
                CheckEditor(input: Binding(get: { edit.input }, set: { file.update(from: $0) }), hasInput: $hasTrip, mustBeComplete: true)
            }
            // Nur für automatische Bildschirmfotos und den Test (`-shotTrip YES`): derselbe Weg wie der Knopf, sobald das Blatt steht.
            .task {
                guard UserDefaults.standard.bool(forKey: "shotTrip"), trip == nil else { return }
                try? await Task.sleep(for: .seconds(1))
                openTrip()
            }
            .scrollDismissesKeyboard(.interactively)
            .navigationTitle(T("details.title"))
            .navigationBarTitleDisplayMode(.inline)
            .formSheet {
                MainButton(title: T("common.done")) { dismiss() }.accessibilityIdentifier("detailsDone")
            }
        }
    }
}
