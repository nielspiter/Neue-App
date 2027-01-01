import SwiftUI
import SwiftData
import PhotoCore

/// Start „Fristen“: eine Hauptsache. Wer noch wie lange Zeit hat, darunter das Band (öffnet die Akte) und die eine Frage dazu;
/// dann, was Sie selbst tun müssen, dann, worauf Sie nur warten. Keine Akte steht zweimal da (`Agenda`).
@MainActor
struct DeadlinesView: View {
    @Environment(AppNav.self) private var nav
    @Environment(CoreServices.self) private var core
    @Query(sort: \CaseFile.createdAt, order: .reverse) private var cases: [CaseFile]
    @State private var paying: CaseFile?
    @State private var rejecting: CaseFile?
    @State private var otherFor: CaseFile?
    @State private var letterFor: HomeLetter?
    @State private var catalog = CatalogStore.shared
    /// Das Band läuft nur beim ersten Erscheinen je Start durch, nicht bei jedem Wechsel der Leiste.
    @State private var run: Double
    @MainActor private static var didRun = false
    @Environment(\.today) private var today
    @Environment(\.dynamicTypeSize) private var typeSize
    @AppStorage(LookVariant.storageKey) private var lookRaw = LookVariant.classic.rawValue

    private var big: Bool { typeSize.isAccessibilitySize }
    /// SE: Zahl, Band und Abstände kleiner, damit auch die nächste Akte ins erste Bild passt.
    private var isTight: Bool { !big && PathSize.isTight }

    /// Neue Gestaltung nach Fristende; nil = bisheriger Aufbau.
    private func overduePath(_ c: CaseFile) -> OverduePath? {
        LookVariant.shown(lookRaw) == .bold ? OverduePath(c, now: today) : nil
    }

    init() { _run = State(initialValue: Self.didRun ? 0 : 0.6) }

    var body: some View {
        let agenda = Agenda(cases, now: today) { catalog.proceeding(id: $0) }
        ScrollView {
            VStack(alignment: .leading, spacing: 0) {
                if let c = agenda.lead {
                    if let p = agenda.leadProceeding {
                        registrationLead(c, p)
                    } else if let path = overduePath(c) {
                        OverdueLead(file: c, path: path, choices: choices(c), onOpen: { nav.openCase = c },
                                    onRemind: { letterFor = HomeLetter(file: c, mode: .reminder) })
                    } else {
                        deadlineLead(c)
                    }
                } else {
                    emptyBlock
                }
                if !agenda.yours.isEmpty { list(agenda.yours, isYours: true).padding(.top, isTight ? 18 : 40) }
                if !agenda.later.isEmpty {
                    SectionTitle(T("deadlines.later")).padding(.top, isTight ? 20 : 32).padding(.bottom, 8)
                    list(agenda.later, isYours: false)
                }
                if big, agenda.lead == nil { emptyFooter.padding(.top, 32) }
            }
            .frame(maxWidth: .infinity, alignment: .leading)
            .padding(.horizontal, BandMetrics.edge)
            // Auf dem SE liegt die Uhr direkt darüber: etwas mehr Luft.
            .padding(.top, isTight ? 14 : 8)
            .padding(.bottom, 32)
        }
        .fixedFooter(shown: agenda.lead == nil && !big) { emptyFooter }
        .background(Palette.paper)
        .statusBarShield(Palette.paper)
        .onAppear { Self.didRun = true }
        .sheet(item: $paying) { c in PaidSheet(file: c) }
        .sheet(item: $rejecting) { c in StepDateSheet(file: c, action: .rejected) }
        .sheet(item: $otherFor) { c in OtherAnswerSheet(file: c) }
        .sheet(item: $letterFor) { l in NavigationStack { LetterView(file: l.file, mode: l.mode) } }
    }

    // MARK: Hauptsache

    /// Knopf nach Fristende. Gibt es außer der Antwort nichts zu tun, öffnet er nur die Akte.
    static func title(_ step: CaseAction?) -> String {
        guard let step else { return T("deadlines.open") }
        return HomeLetter.mode(step) == nil ? T("deadlines.next") : RegistrationFields.actionTitle(step)
    }

    private func deadlineLead(_ c: CaseFile) -> some View {
        let days = Deadlines.daysLeft(until: c.activeDeadline ?? today, now: today)
        let overdue = days < 0
        return VStack(alignment: .leading, spacing: 0) {
            LeadBlock(party: c.counterparty, days: days, amount: c.claimAmount)
            if !big { CaseLink(file: c) { nav.openCase = c } }
            if let span = DeadlineSpan(file: c, now: today) {
                Button { nav.openCase = c } label: {
                    DeadlineBand(span: span, run: run).contentShape(Rectangle())
                }
                .buttonStyle(PressStyle())
                .accessibilityElement(children: .ignore)
                .accessibilityLabel([span.a11y, LeadSentence.routeLine(c), T("deadlines.open")].filter { !$0.isEmpty }.joined(separator: " "))
                .accessibilityAddTraits(.isButton)
                .accessibilityAction { nav.openCase = c }
                .accessibilityIdentifier("openLead")
                .padding(.top, big ? 16 : LeadSentence.routeLine(c).isEmpty ? (isTight ? 16 : 28) : isTight ? 4 : 12)
            }
            if overdue {
                // Derselbe Hauptschritt wie in der Akte: Briefe gleich hier, alles andere dort.
                let step = CaseFlow.overdueStep(c, now: today)
                MainButton(title: Self.title(step)) {
                    if let mode = HomeLetter.mode(step) { letterFor = HomeLetter(file: c, mode: mode) } else { nav.openCase = c }
                }
                .accessibilityIdentifier("leadStep")
                .padding(.top, 24)
            }
            AnswerQuestion(party: c.counterparty, isLate: overdue, choices: choices(c))
            .padding(.top, big ? 14 : isTight ? 16 : 26)
            if !overdue { ReminderLine(file: c).padding(.top, isTight ? 8 : 12) }
            // Bei größter Schrift erst hier: Betrag, Band und Antworten sollen ins erste Bild.
            if big { CaseLink(file: c) { nav.openCase = c }.padding(.top, 12) }
        }
    }

    private func choices(_ c: CaseFile) -> [AnswerRow.Choice] {
        [AnswerRow.Choice(title: T("deadlines.paid"), id: "leadPaid") { paying = c },
         AnswerRow.Choice(title: T("case.rejected"), id: "leadRejected") { rejecting = c },
         AnswerRow.Choice(title: T("other.title"), id: "leadOther") { otherFor = c }]
    }

    /// Früheste Frist ist das Ende einer Anmeldung: Hier sind Sie am Zug, darum ein gefüllter Knopf.
    private func registrationLead(_ c: CaseFile, _ p: Proceeding) -> some View {
        VStack(alignment: .leading, spacing: 0) {
            Text(p.localTitle()).font(Typo.lead(.semibold)).foregroundStyle(Palette.ink)
                .fixedSize(horizontal: false, vertical: true)
                .accessibilityAddTraits(.isHeader)
                .accessibilityIdentifier("leadSentence")
            if ClaimBand.fits(p, now: today) {
                ClaimBand(proceeding: p, size: isTight ? 76 : 104, run: run)
            } else {
                RegistrationDeadline(proceeding: p).padding(.top, 12)
            }
            MainButton(title: T("deadlines.open")) { nav.openCase = c }
                .accessibilityIdentifier("registrationSoon")
                .padding(.top, 24)
        }
    }

    // MARK: Leer

    private var emptyBlock: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text(T("deadlines.empty")).font(Typo.title).tracking(-0.4).foregroundStyle(Palette.ink)
                .fixedSize(horizontal: false, vertical: true)
                .accessibilityAddTraits(.isHeader)
            Text(T("deadlines.empty.sub")).font(Typo.text(17)).foregroundStyle(Palette.muted).lineSpacing(2)
                .fixedSize(horizontal: false, vertical: true)
            // Noch gar keine Akte: Das helle Band zeigt, wie eine Frist läuft.
            if cases.isEmpty { emptyLane.padding(.top, 24) }
        }
    }

    private var emptyLane: some View {
        let days = T("deadlines.days", Deadlines.firstDays)
        return VStack(alignment: .leading, spacing: 0) {
            BandView(metrics: .fitting(big: big), look: .days(BandRule.days), backText: big ? "" : T("empty.lane.start"), run: run)
                .padding(.horizontal, -BandMetrics.edge)
            BigNumber(text: days, size: 68).padding(.top, 14)
            Text(T("empty.lane.time")).font(Typo.text(17)).foregroundStyle(Palette.muted)
                .fixedSize(horizontal: false, vertical: true)
        }
        .accessibilityElement(children: .ignore)
        .accessibilityLabel([T("empty.lane.start") + ".", days, T("empty.lane.time") + "."].joined(separator: " "))
        .accessibilityIdentifier("emptyLane")
    }

    private var emptyFooter: some View {
        VStack(spacing: 12) {
            if !core.purchases.hasAccess {
                Text(T("empty.free")).font(Typo.text(15, .regular, .subheadline)).foregroundStyle(Palette.muted)
                    .multilineTextAlignment(.center).fixedSize(horizontal: false, vertical: true)
            }
            MainButton(title: T("deadlines.check")) { nav.tab = .check }
                .accessibilityIdentifier("emptyCheck")
        }
        .frame(maxWidth: .infinity)
    }

    // MARK: Listen

    private func list(_ items: [CaseFile], isYours: Bool) -> some View {
        VStack(alignment: .leading, spacing: 0) {
            Hairline()
            ForEach(items) { c in
                let p = catalog.proceeding(id: c.proceedingID)
                Button { nav.openCase = c } label: {
                    NextRow(title: c.listTitle, subtitle: CaseStatus.line(c, p, isYours: isYours, now: today),
                            value: CaseStatus.daysValue(c, p, now: today))
                }
                .buttonStyle(PressStyle())
                Hairline()
            }
        }
    }
}

/// Brief, der sich von „Fristen“ aus öffnet: die Erinnerung oder, wenn der verschickte überholt ist, ein neuer.
struct HomeLetter: Identifiable {
    let file: CaseFile
    let mode: LetterMode
    var id: String { file.uuid.uuidString + mode.rawValue }

    static func mode(_ step: CaseAction?) -> LetterMode? {
        switch step {
        case .remind: return .reminder
        case .letterAgain: return .first
        default: return nil
        }
    }
}

/// Wer wie lange noch Zeit hat: Name, die Tage groß, darunter die Forderung.
struct LeadBlock: View {
    let party: String
    /// Tage bis zum letzten Tag (heute = 0), danach negativ.
    let days: Int
    let amount: Double
    @Environment(\.dynamicTypeSize) private var typeSize

    var body: some View {
        let big = typeSize.isAccessibilitySize
        VStack(alignment: .leading, spacing: 0) {
            Sentence.bold(first, Typo.lead(), Typo.lead(.semibold)).foregroundStyle(Palette.ink)
                .fixedSize(horizontal: false, vertical: true)
            if days < 0 {
                Text(T("lead.overdue.word")).font(Typo.fixed(44, max: 56)).tracking(-1.2).foregroundStyle(Palette.ink)
                    .fixedSize(horizontal: false, vertical: true)
                    .padding(.top, 4)
            } else {
                BigNumber(text: number, size: big ? 92 : PathSize.isTight ? 76 : 104).padding(.vertical, -5)
            }
            Text(last(big)).font(big ? Typo.lead() : Typo.text(17)).foregroundStyle(Palette.ink)
                .fixedSize(horizontal: false, vertical: true)
                .padding(.top, days < 0 ? 8 : 0)
        }
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(LeadSentence.spoken(party: party, days: days, amount: amount))
        .accessibilityAddTraits(.isHeader)
        .accessibilityIdentifier("leadSentence")
    }

    private var first: String { T(days < 0 ? "lead.overdue" : days == 0 ? "lead.today" : "lead.left", party) }
    private var number: String { LeadSentence.days(days) }

    /// Bei größter Schrift nur die Forderung: Betrag und Band sollen ins erste Bild.
    private func last(_ big: Bool) -> String {
        let claim = T("lead.claim", amount.moneyInSentence)
        if big { return claim }
        return T(days < 0 ? "turn.a11y.you" : days == 0 ? "lead.today.answer" : "lead.answer") + " " + claim
    }
}

/// „LH 1172 · FRA → LIS“ mit Pfeil: um welchen Flug es geht, führt zur Akte. Ohne Nummer und Strecke steht nichts da.
struct CaseLink: View {
    let file: CaseFile
    let open: () -> Void

    var body: some View {
        let line = LeadSentence.routeLine(file)
        if !line.isEmpty {
            Button(action: open) {
                HStack(spacing: 6) {
                    Text(line).font(Typo.text(17, .semibold)).multilineTextAlignment(.leading)
                        .fixedSize(horizontal: false, vertical: true)
                    Image(systemName: "chevron.right").font(Typo.fixed(14, .semibold, max: 22)).accessibilityHidden(true)
                }
                .foregroundStyle(Palette.accent)
                .frame(minHeight: 44)
                .contentShape(Rectangle())
            }
            .buttonStyle(PressStyle())
            .accessibilityLabel("\(line). \(T("deadlines.open"))")
            .accessibilityIdentifier("leadCase")
        }
    }
}

/// „Hat Lufthansa geantwortet?“ und die gleichrangigen Antworten.
struct AnswerQuestion: View {
    let party: String
    /// Die Frist ist um: „inzwischen“.
    var isLate = false
    let choices: [AnswerRow.Choice]

    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text(T(isLate ? "deadlines.answered.late" : "deadlines.answered", party)).font(Typo.question).foregroundStyle(Palette.ink)
                .fixedSize(horizontal: false, vertical: true)
                .accessibilityAddTraits(.isHeader)
            AnswerRow(choices: choices)
        }
    }
}

/// „Keine Antwort? Restitu erinnert Sie am 30. Dez.“ Steht nur da, wenn genau diese Mitteilung geplant wird
/// (`ReminderPlanner.willRemind`): Erinnerungen an, in iOS erlaubt, Tag in der Zukunft.
@MainActor
struct ReminderLine: View {
    let file: CaseFile
    @State private var day: Date?
    @Environment(\.scenePhase) private var scenePhase

    var body: some View {
        // Ohne Erinnerung ein leerer Platz ohne Höhe, damit `task` trotzdem läuft.
        ZStack(alignment: .leading) {
            Color.clear.frame(height: 0)
            if let day {
                Text(T("deadlines.willRemind", day.dayMonth)).font(Typo.text(15, .regular, .subheadline)).foregroundStyle(Palette.muted)
                    .fixedSize(horizontal: false, vertical: true)
                    .accessibilityIdentifier("willRemind")
            }
        }
        // Rückkehr aus den iOS-Einstellungen und jede neue Frist prüfen neu.
        .task(id: "\(scenePhase)\(file.activeDeadline?.description ?? "")") { day = await ReminderPlanner.willRemind(file) }
    }
}

/// Eine Zeile zum Stand einer Akte (Fristen- und Akten-Liste).
enum CaseStatus {
    static func text(_ c: CaseFile, _ p: Proceeding? = nil, now: Date = .now) -> String {
        switch c.stage {
        case .draft:
            guard c.kind == .proceeding else { return T("stage.draft") }
            guard let p else { return T("stage.draft.proceeding") }
            if p.state(now: now) == .closed { return T("proc.reg.closed") }
            if let until = p.registrationUntil.flatMap({ DayKey.date($0) }) { return registration(p, until, now: now) }
            return T("stage.draft.proceeding")
        case .registered: return T("stage.registered")
        case .waitingFirst, .waitingSecond:
            if c.hasNoClaim { return T("stage.noClaim") }
            if CaseFlow.isOverdue(c, now: now) { return T("stage.overdue") }
            if let d = c.activeDeadline { return T("files.line.deadline", d.dayMonth) }
            return T(c.stage == .waitingFirst ? "stage.waitingFirst" : "stage.waitingSecond")
        case .conciliation: return T("stage.conciliation")
        case .paid: return c.paidAt.map { T("files.line.paidOn", $0.dayMonth) } ?? T("files.line.paid", c.paidAmount.money())
        case .rejected: return T("stage.rejected")
        }
    }

    /// „Anmeldung bis 7. Jan.“; liegt das Ende weiter weg, mit Jahr.
    static func registration(_ p: Proceeding, _ until: Date, now: Date = .now) -> String {
        T("files.line.registration", p.endsSoon(now: now) ? until.dayMonth : until.dayMonthYear)
    }

    /// Die Zeile unter dem Namen auf „Fristen“: „Sie sind dran: Anmeldung bis 7. Jan.“ Nach Fristende sagt der Stand das schon selbst.
    static func line(_ c: CaseFile, _ p: Proceeding?, isYours: Bool, now: Date = .now) -> String {
        let status = text(c, p, now: now)
        return isYours && !CaseFlow.isOverdue(c, now: now) ? T("row.yours", status) : status
    }

    /// Tage bis zum nächsten festen Tag einer Akte: Frist oder Ende der Anmeldung. Ohne Tag oder danach: nil.
    static func daysLeft(_ c: CaseFile, _ p: Proceeding?, now: Date = .now) -> Int? {
        guard !c.hasNoClaim else { return nil }
        let left = c.activeDeadline.map { Deadlines.daysLeft(until: $0, now: now) }
            ?? (c.kind == .proceeding && c.stage == .draft ? p?.daysLeft(now: now) : nil)
        return left.flatMap { $0 >= 0 ? $0 : nil }
    }

    /// Stand mit Resttagen: „Frist bis 29. Dez., noch 4 Tage“.
    static func withDays(_ c: CaseFile, _ p: Proceeding?, now: Date = .now) -> String {
        [text(c, p, now: now), daysLeft(c, p, now: now).map(left) ?? ""].filter { !$0.isEmpty }.joined(separator: ", ")
    }

    /// „noch 4 Tage“, am letzten Tag „heute ist der letzte Tag“.
    static func left(_ days: Int) -> String {
        days == 0 ? T("proc.lastDay") : T("case.left", LeadSentence.days(days))
    }

    /// Resttage einer Anmeldung, die bald endet („13 Tage“), sonst leer.
    static func daysValue(_ c: CaseFile, _ p: Proceeding?, now: Date = .now) -> String {
        guard c.kind == .proceeding, c.stage == .draft, let p, p.endsSoon(now: now), let left = p.daysLeft(now: now) else { return "" }
        return left == 0 ? T("band.today") : LeadSentence.days(left)
    }
}

/// Letzter Anmeldetag einer Klage, groß: „Anmeldung nur noch bis 7. Januar 2027“, darunter die Tage.
struct RegistrationDeadline: View {
    let proceeding: Proceeding
    @Environment(\.today) private var today

    static func daysText(_ left: Int) -> String {
        left == 0 ? T("proc.lastDay") : left == 1 ? T("proc.daysLeft.one") : T("proc.daysLeft", left)
    }

    var body: some View {
        if let left = proceeding.daysLeft(now: today), let until = proceeding.registrationUntil.flatMap({ DayKey.date($0) }) {
            VStack(alignment: .leading, spacing: 4) {
                Text(left < 0 ? T("proc.until.over", until.longDay) : T("proc.until", until.longDay))
                    .font(Typo.text(22, .semibold, .title3)).foregroundStyle(Palette.ink)
                if left >= 0 {
                    Text(Self.daysText(left)).font(Typo.text(15, .regular, .subheadline)).foregroundStyle(Palette.muted)
                }
            }
            .fixedSize(horizontal: false, vertical: true)
            .frame(maxWidth: .infinity, alignment: .leading)
            .accessibilityElement(children: .combine)
            .accessibilityIdentifier("registrationUntil")
        }
    }
}

/// „Geld ist da“: Betrag bestätigen (vorausgefüllt), Akte schließen – danach im selben Blatt der Erfolg.
@MainActor
struct PaidSheet: View {
    @Environment(\.dismiss) private var dismiss
    @Query private var cases: [CaseFile]
    let file: CaseFile
    @State private var amount: Double
    @State private var day = Date.now
    @State private var isDone: Bool
    @State private var detent: PresentationDetent

    /// Hoch genug für Betrag, Pfeil, Tag und Knopf.
    private static let short = PresentationDetent.fraction(0.65)

    /// - Parameter showsDone: nur für automatische Bildschirmfotos: gleich die Erfolgsseite.
    init(file: CaseFile, showsDone: Bool = false) {
        self.file = file
        _amount = State(initialValue: file.claimAmount)
        _isDone = State(initialValue: showsDone)
        _detent = State(initialValue: showsDone ? .large : Self.short)
    }

    var body: some View {
        Group {
            if isDone {
                PaidDoneView(file: file, amount: amount, day: day, yearTotal: yearTotal) { dismiss() }
            } else {
                form
            }
        }
        .presentationDetents([Self.short, .large], selection: $detent)
        .presentationBackground(Palette.paper)
    }

    /// Im Jahr der Auszahlung zurückgeholt, diese Akte eingerechnet.
    private var yearTotal: Double {
        let year = TextLanguage.calendar.component(.year, from: day)
        return Ledger.recovered(cases.filter { $0.uuid != file.uuid }, year: year) + amount
    }

    private var form: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 16) {
                    AmountField(title: T("paid.amount"), value: $amount)
                        .font(Typo.value(44)).foregroundStyle(Palette.ink)
                        .padding(.vertical, 8)
                        .fieldBox()
                    if file.claimAmount > 0 { claimShare }
                    DatePicker(T("paid.day"), selection: $day, in: ...Date.now, displayedComponents: .date)
                        .editorField()
                    Text(T("paid.note")).font(Typo.text(13, .regular, .footnote)).foregroundStyle(Palette.muted)
                        .fixedSize(horizontal: false, vertical: true)
                }
                .padding(.horizontal, BandMetrics.edge).padding(.bottom, 24)
            }
            .scrollDismissesKeyboard(.interactively)
            .background(Palette.paper)
            .statusBarShield(Palette.paper)
            .fixedHeader { SheetHeader(title: file.listTitle, font: Typo.lead(.semibold), lines: 2) { dismiss() } }
            .fixedFooter {
                if amount <= 0 {
                    Text(T("paid.amount.missing")).font(Typo.text(15, .regular, .subheadline)).foregroundStyle(Palette.muted)
                        .fixedSize(horizontal: false, vertical: true)
                }
                MainButton(title: T("common.save")) {
                    file.markPaid(amount: amount, day.noon)
                    detent = .large
                    withAnimation(.easeInOut(duration: 0.3)) { isDone = true }
                }
                .disabled(amount <= 0)
                .accessibilityIdentifier("paidSave")
            }
        }
    }

    /// Der ganze Pfeil ist die Forderung: grün, was gekommen ist, hell, was bei einer Teilzahlung fehlt.
    private var claimShare: some View {
        let band: CGFloat = 30, share = CGFloat(min(max(amount / file.claimAmount, 0), 1))
        let shape = DayArrowShape(band: band)
        return VStack(alignment: .leading, spacing: 6) {
            shape.fill(BandTone.open.color)
                .overlay {
                    shape.fill(BandTone.paid.straight).mask(alignment: .leading) {
                        GeometryReader { geo in Rectangle().frame(width: geo.size.width * share) }
                    }
                }
                .frame(height: band + 2 * DayArrowShape.over(band))
                .accessibilityHidden(true)
            Text(T("lead.claim", file.claimAmount.money())).font(Typo.text(15, .regular, .subheadline)).foregroundStyle(Palette.muted)
                .fixedSize(horizontal: false, vertical: true)
        }
        .accessibilityIdentifier("paidShare")
    }
}

/// „Etwas anderes“ auf die Frage nach der Antwort: Teilzahlung, Gutschein oder Rückfrage. Die Frist läuft in jedem Fall weiter;
/// nur eine Teilzahlung, die genügt, schließt die Akte.
@MainActor
struct OtherAnswerSheet: View {
    @Environment(\.dismiss) private var dismiss
    let file: CaseFile
    @State private var paying = false

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 0) {
                    block("other.part")
                    Button { paying = true } label: {
                        Text(T("other.part.close")).font(Typo.text(17, .semibold)).foregroundStyle(Palette.accent)
                            .multilineTextAlignment(.leading)
                            .fixedSize(horizontal: false, vertical: true)
                            .frame(minHeight: 44).contentShape(Rectangle())
                    }
                    .buttonStyle(.plain)
                    .padding(.bottom, 6)
                    .accessibilityIdentifier("partClose")
                    Hairline()
                    block("other.voucher").padding(.bottom, 14)
                    Hairline()
                    block("other.question").padding(.bottom, 14)
                    Hairline()
                    Text(T("other.note")).font(Typo.text(15, .regular, .subheadline)).foregroundStyle(Palette.muted)
                        .fixedSize(horizontal: false, vertical: true)
                        .padding(.top, 14)
                }
                .frame(maxWidth: .infinity, alignment: .leading)
                .padding(.horizontal, 20).padding(.bottom, 24)
            }
            .background(Palette.paper)
            .statusBarShield(Palette.paper)
            .fixedHeader { SheetHeader(title: T("other.title"), font: Typo.lead(.semibold), lines: 2) { dismiss() } }
        }
        .sheet(isPresented: $paying, onDismiss: { if file.stage == .paid { dismiss() } }) { PaidSheet(file: file) }
    }

    private func block(_ key: String) -> some View {
        VStack(alignment: .leading, spacing: 4) {
            Text(T(key + ".title")).font(Typo.question).foregroundStyle(Palette.ink)
                .accessibilityAddTraits(.isHeader)
            Text(T(key)).font(Typo.text(17)).foregroundStyle(Palette.ink)
        }
        .fixedSize(horizontal: false, vertical: true)
        .padding(.top, 14)
    }
}

/// Der schönste Moment: Das Band läuft einmal bis zur Pfeilspitze durch, vorn ganz grün, der Betrag steht groß darin.
struct PaidDoneView: View {
    let file: CaseFile
    let amount: Double
    let day: Date
    let yearTotal: Double
    let onClose: () -> Void
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @Environment(\.dynamicTypeSize) private var typeSize

    /// Längere Namen passen nicht in das Band; dort steht dann nur „Geld ist da“.
    static func fitsLane(_ party: String) -> Bool { party.count <= 24 }

    var body: some View {
        let big = typeSize.isAccessibilitySize
        let lane = Self.fitsLane(file.counterparty) ? T("paid.lane", file.counterparty) : T("deadlines.paid")
        ScrollView {
            VStack(alignment: .leading, spacing: 0) {
                VStack(spacing: 0) {
                    BandView(metrics: .large, look: .paid, backText: lane, backSize: 17, amount: amount.money(), run: 0.8)
                }
                .padding(.horizontal, -BandMetrics.edge)
                .accessibilityElement(children: .ignore)
                .accessibilityLabel([lane, amount.money(), day.longDay].joined(separator: ", "))
                .accessibilityIdentifier("paidAmount")
                .padding(.top, big ? 32 : 60)
                Text(T("paid.yours")).font(Typo.text(36, .semibold, .largeTitle)).tracking(-0.7).foregroundStyle(Palette.ink)
                    .fixedSize(horizontal: false, vertical: true)
                    .padding(.top, big ? 32 : 60)
                    .accessibilityAddTraits(.isHeader)
                    .accessibilityIdentifier("paidSentence")
                if file.kind != .proceeding {
                    Text(T("deadlines.saved", Commission.saved(on: amount).money()))
                        .font(Typo.text(17)).foregroundStyle(Palette.muted).lineSpacing(2)
                        .fixedSize(horizontal: false, vertical: true)
                        .padding(.top, 14)
                }
                Hairline().padding(.top, 32)
                LinkRow(title: T("deadlines.recovered", String(TextLanguage.calendar.component(.year, from: day))), value: yearTotal.money(), isStrong: true, opens: false)
                if big { done.padding(.top, 24) }
            }
            .padding(.horizontal, BandMetrics.edge)
            .padding(.bottom, 24)
        }
        .scrollBounceBehavior(.basedOnSize)
        .fixedFooter(shown: !big) { done }
        .background(Palette.paper)
        .task {
            if !reduceMotion { try? await Task.sleep(for: .seconds(0.8)) }
            guard !Task.isCancelled else { return }
            Haptics.success()
        }
    }

    private var done: some View {
        MainButton(title: T("common.done"), action: onClose).accessibilityIdentifier("paidDone")
    }
}

/// Texte zur frühesten Frist.
enum LeadSentence {
    /// „4 Tage“, „1 Tag“, am letzten Tag „heute“.
    static func days(_ n: Int) -> String {
        n == 0 ? T("lead.today.word") : n == 1 ? T("deadlines.day1") : T("deadlines.days", n)
    }

    /// Alles in einem Satz, wie es vorgelesen wird.
    static func spoken(party: String, days n: Int, amount: Double) -> String {
        let claim = T("lead.claim", amount.moneyInSentence)
        let parts: [String]
        if n < 0 {
            parts = [T("lead.overdue", party), T("lead.overdue.word") + ".", T("turn.a11y.you"), claim]
        } else if n == 0 {
            parts = [T("lead.today", party), days(n), T("lead.today.answer"), claim]
        } else {
            parts = [T("lead.left", party), days(n), T("lead.answer"), claim]
        }
        return parts.joined(separator: " ").replacingOccurrences(of: "**", with: "")
    }

    /// „LH 1172 · FRA → LIS“. Flug ohne Nummer: keine Kennung (nicht nur „LH“); Strecke nur mit beiden Flughäfen.
    /// Bahn/Bus: nur die Zugnummer („ICE 123“) oder nichts. Leer = Zeile entfällt.
    static func routeLine(_ c: CaseFile) -> String {
        let ref = c.reference.trimmingCharacters(in: .whitespaces)
        var parts: [String] = []
        switch c.kind {
        case .flight:
            if ref.contains(where: \.isNumber) { parts.append(ref) }
            let from = c.origin.trimmingCharacters(in: .whitespaces), to = c.destination.trimmingCharacters(in: .whitespaces)
            if !from.isEmpty, !to.isEmpty { parts.append("\(from) → \(to)") }
        case .rail, .bus:
            if !ref.isEmpty { parts.append(ref) }
            if !c.origin.isEmpty, !c.destination.isEmpty { parts.append("\(c.origin) → \(c.destination)") }
        case .proceeding:
            break
        }
        return parts.joined(separator: " · ")
    }
}
