import SwiftUI
import SwiftData
import PhotoCore

/// Start „Fristen“: eine Hauptsache. Der Satz zur frühesten Frist, darunter die Kehre (öffnet die Akte) und die eine Frage dazu;
/// dann, was Sie selbst tun müssen, dann, worauf Sie nur warten. Keine Akte steht zweimal da (`Agenda`).
@MainActor
struct DeadlinesView: View {
    @Environment(AppNav.self) private var nav
    @Environment(CoreServices.self) private var core
    @Query(sort: \CaseFile.createdAt, order: .reverse) private var cases: [CaseFile]
    @State private var paying: CaseFile?
    @State private var rejecting: CaseFile?
    @State private var otherFor: CaseFile?
    @State private var letterFor: CaseFile?
    @State private var catalog = CatalogStore.shared
    /// Die Kehre läuft nur beim ersten Erscheinen je Start durch, nicht bei jedem Wechsel der Leiste.
    @State private var run: Double = 0.5
    @MainActor private static var didRun = false
    @Environment(\.today) private var today
    @Environment(\.dynamicTypeSize) private var typeSize

    private var year: Int { Calendar.current.component(.year, from: today) }
    private var big: Bool { typeSize.isAccessibilitySize }

    init() { _run = State(initialValue: Self.didRun ? 0 : 0.5) }

    var body: some View {
        let agenda = Agenda(cases, now: today) { catalog.proceeding(id: $0) }
        let recovered = Ledger.recovered(cases, year: year)
        ScrollView {
            VStack(alignment: .leading, spacing: 28) {
                if let c = agenda.lead {
                    if let p = agenda.leadProceeding { registrationLead(c, p) } else { deadlineLead(c) }
                } else {
                    emptyBlock
                }
                if !agenda.yours.isEmpty || !agenda.later.isEmpty || recovered > 0 {
                    VStack(alignment: .leading, spacing: 0) {
                        list(T("deadlines.yours"), agenda.yours)
                        list(T("deadlines.later"), agenda.later)
                        if recovered > 0 {
                            Button { nav.tab = .files } label: {
                                LinkRow(title: T("deadlines.recovered", String(year)), value: recovered.money(), isStrong: true)
                            }
                            .buttonStyle(.plain)
                            .accessibilityIdentifier("recoveredRow")
                        }
                    }
                }
                if big, agenda.lead == nil { emptyFooter }
            }
            .frame(maxWidth: .infinity, alignment: .leading)
            .padding(.horizontal, 20)
            .padding(.top, 16)
            .padding(.bottom, 32)
        }
        .fixedFooter(shown: agenda.lead == nil && !big) { emptyFooter }
        .background(Palette.paper)
        .statusBarShield(Palette.paper)
        .onAppear { Self.didRun = true }
        .sheet(item: $paying) { c in PaidSheet(file: c) }
        .sheet(item: $rejecting) { c in StepDateSheet(file: c, action: .rejected) }
        .sheet(item: $otherFor) { c in OtherAnswerSheet(file: c) }
        .sheet(item: $letterFor) { c in NavigationStack { LetterView(file: c, mode: .reminder) } }
    }

    // MARK: Hauptsache

    private func deadlineLead(_ c: CaseFile) -> some View {
        let days = Deadlines.daysLeft(until: c.activeDeadline ?? today, now: today)
        let overdue = days < 0
        return VStack(alignment: .leading, spacing: 24) {
            LeadSentence.text(party: c.counterparty, days: max(days, 0), amount: c.claimAmount, overdue: overdue)
                .sentenceStyle()
                .accessibilityAddTraits(.isHeader)
                .accessibilityIdentifier("leadSentence")
            if let span = DeadlineSpan(file: c, now: today) {
                Button { nav.openCase = c } label: {
                    DeadlineLane(span: span, run: run) {
                        if overdue { Text(T("turn.a11y.you")).font(Typo.question).foregroundStyle(Palette.ink) }
                        fileLine(c)
                    }
                    .contentShape(Rectangle())
                }
                .buttonStyle(.plain)
                .accessibilityElement(children: .ignore)
                .accessibilityLabel([span.a11y, LeadSentence.routeLine(c), T("deadlines.open")].filter { !$0.isEmpty }.joined(separator: " "))
                .accessibilityAddTraits(.isButton)
                .accessibilityAction { nav.openCase = c }
                .accessibilityIdentifier("openLead")
            }
            if overdue {
                // Nach der ersten Frist: Erinnerung schreiben. Nach der zweiten: Akte mit dem nächsten Schritt öffnen.
                MainButton(title: T(c.stage == .waitingFirst ? "deadlines.remind" : "deadlines.next")) {
                    if c.stage == .waitingFirst { letterFor = c } else { nav.openCase = c }
                }
            }
            VStack(alignment: .leading, spacing: 14) {
                Text(T("deadlines.answered", c.counterparty)).font(Typo.question).foregroundStyle(Palette.ink)
                    .fixedSize(horizontal: false, vertical: true)
                AnswerPair(choices: [
                    .init(title: T("deadlines.paid"), id: "leadPaid") { paying = c },
                    .init(title: T("case.rejected"), id: "leadRejected") { rejecting = c }
                ])
                TextLink(title: T("other.title")) { otherFor = c }
                    .padding(.top, -6)
                    .accessibilityIdentifier("leadOther")
                // Bei großer Schrift hat die Kehre keinen Platz für Text: Der Weg zur Akte steht als eigene Zeile da.
                if big {
                    Button { nav.openCase = c } label: { LinkRow(title: T("deadlines.open"), value: LeadSentence.routeLine(c)) }
                        .buttonStyle(.plain)
                }
            }
        }
    }

    /// „LH 1172 · FRA → LIS ›“ in der Kehre; ohne Angaben „Akte öffnen ›“.
    private func fileLine(_ c: CaseFile) -> some View {
        let route = LeadSentence.routeLine(c)
        return HStack(spacing: 8) {
            Text(route.isEmpty ? T("deadlines.open") : route).font(Typo.text(17, .semibold, .headline)).foregroundStyle(Palette.ink)
                .lineLimit(2).minimumScaleFactor(0.7)
            Chevron()
        }
        .frame(minHeight: 44)
    }

    /// Früheste Frist ist das Ende einer Anmeldung: Hier sind Sie am Zug, darum ein gefüllter Knopf.
    private func registrationLead(_ c: CaseFile, _ p: Proceeding) -> some View {
        VStack(alignment: .leading, spacing: 24) {
            LeadSentence.registration(title: p.localTitle(), days: max(p.daysLeft(now: today) ?? 0, 0))
                .sentenceStyle()
                .accessibilityAddTraits(.isHeader)
                .accessibilityIdentifier("leadSentence")
            if ClaimLane.fits(p, now: today) {
                ClaimLane(proceeding: p)
            } else if let until = p.registrationUntil.flatMap({ DayKey.date($0) }) {
                PairRow(label: T("proc.deadline"), value: until.longDay)
            }
            MainButton(title: T("deadlines.open")) { nav.openCase = c }
                .accessibilityIdentifier("registrationSoon")
        }
    }

    // MARK: Leer

    private var emptyBlock: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text(T("deadlines.empty")).font(Typo.sentence()).sentenceStyle()
                .accessibilityAddTraits(.isHeader)
            Text(T("deadlines.empty.sub")).font(Typo.text(17)).foregroundStyle(Palette.muted).lineSpacing(2)
                .fixedSize(horizontal: false, vertical: true)
            // Noch gar keine Akte: Die helle Kehre zeigt, wie eine Frist läuft.
            if cases.isEmpty { emptyLane.padding(.top, 24) }
        }
    }

    private var emptyLane: some View {
        let m = big ? LaneMetrics.largeAmount : .empty
        let days = T("deadlines.days", Deadlines.firstDays)
        return VStack(alignment: .leading, spacing: 4) {
            Text(T("empty.lane.start")).font(Typo.text(15, .semibold, .subheadline)).foregroundStyle(Palette.ink)
            ZStack(alignment: .topLeading) {
                ReturnLane(metrics: m, pieces: Deadlines.firstDays, value: 0)
                LaneInner(metrics: m) {
                    BigNumber(text: days, size: big ? 52 : 60)
                    if !big { emptyCaption }
                }
            }
            if big { emptyCaption }
            Text(T("empty.lane.end")).font(Typo.text(15, .semibold, .subheadline)).foregroundStyle(Palette.ink)
        }
        .fixedSize(horizontal: false, vertical: true)
        .accessibilityElement(children: .ignore)
        .accessibilityLabel([T("empty.lane.start") + ".", days, T("empty.lane.time") + ".", T("empty.lane.end") + "."].joined(separator: " "))
        .accessibilityIdentifier("emptyLane")
    }

    private var emptyCaption: some View {
        Text(T("empty.lane.time")).font(Typo.text(17)).foregroundStyle(Palette.muted)
            .fixedSize(horizontal: false, vertical: true)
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

    @ViewBuilder private func list(_ title: String, _ items: [CaseFile]) -> some View {
        if !items.isEmpty {
            SectionTitle(title)
            RowStack(items: items) { c in
                let p = catalog.proceeding(id: c.proceedingID)
                let days = CaseStatus.daysValue(c, p, now: today)
                Button { nav.openCase = c } label: {
                    LaneRow(look: MiniLane.look(c, proceeding: p, now: today), title: c.listTitle,
                            subtitle: CaseStatus.text(c, p, now: today), value: days, isUrgent: true)
                }
                .buttonStyle(.plain)
            }
            Hairline().padding(.bottom, title == T("deadlines.yours") ? 12 : 0)
        }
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

    /// Resttage einer Anmeldung, die bald endet („13 Tage“), sonst leer.
    static func daysValue(_ c: CaseFile, _ p: Proceeding?, now: Date = .now) -> String {
        guard c.kind == .proceeding, c.stage == .draft, let p, p.endsSoon(now: now), let left = p.daysLeft(now: now) else { return "" }
        return left == 0 ? T("band.today") : left == 1 ? T("deadlines.day1") : T("deadlines.days", left)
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

    /// - Parameter showsDone: nur für automatische Bildschirmfotos: gleich die Erfolgsseite.
    init(file: CaseFile, showsDone: Bool = false) {
        self.file = file
        _amount = State(initialValue: file.claimAmount)
        _isDone = State(initialValue: showsDone)
        _detent = State(initialValue: showsDone ? .large : .medium)
    }

    var body: some View {
        Group {
            if isDone {
                PaidDoneView(file: file, amount: amount, day: day, yearTotal: yearTotal) { dismiss() }
            } else {
                form
            }
        }
        .presentationDetents([.medium, .large], selection: $detent)
        .presentationBackground(Palette.paper)
    }

    /// Im Jahr der Auszahlung zurückgeholt, diese Akte eingerechnet.
    private var yearTotal: Double {
        let year = Calendar.current.component(.year, from: day)
        return Ledger.recovered(cases.filter { $0.uuid != file.uuid }, year: year) + amount
    }

    private var form: some View {
        NavigationStack {
            Form {
                Section {
                    AmountField(title: T("paid.amount"), value: $amount)
                        .font(Typo.value(28))
                    DatePicker(T("paid.day"), selection: $day, in: ...Date.now, displayedComponents: .date)
                }
                Section { Text(T("paid.note")).font(Typo.text(14, .regular, .footnote)).foregroundStyle(Palette.muted) }
            }
            .navigationTitle(file.listTitle)
            .navigationBarTitleDisplayMode(.inline)
            .toolbar { ToolbarItem(placement: .cancellationAction) { CloseButton { dismiss() } } }
            .formSheet {
                MainButton(title: T("common.save")) {
                    file.markPaid(amount: amount, day.noon)
                    detent = .large
                    withAnimation(.easeInOut(duration: 0.3)) { isDone = true }
                }
                .disabled(amount <= 0)
                .opacity(amount <= 0 ? 0.4 : 1)
                .accessibilityIdentifier("paidSave")
            }
        }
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
            .navigationTitle(T("other.title"))
            .navigationBarTitleDisplayMode(.inline)
            .toolbar { ToolbarItem(placement: .cancellationAction) { CloseButton { dismiss() } } }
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

/// Der schönste Moment: Die Kehre läuft einmal bis zur Pfeilspitze durch und wird grün, der Betrag steht groß darin.
struct PaidDoneView: View {
    let file: CaseFile
    let amount: Double
    let day: Date
    let yearTotal: Double
    let onClose: () -> Void
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @Environment(\.dynamicTypeSize) private var typeSize

    /// Längere Namen passen nicht in die Bahn; sie stehen dann im Satz darunter.
    static func fitsLane(_ party: String) -> Bool { party.count <= 24 }

    var body: some View {
        let big = typeSize.isAccessibilitySize
        let m = LaneMetrics.paid
        let named = Self.fitsLane(file.counterparty)
        ScrollView {
            VStack(alignment: .leading, spacing: 0) {
                ZStack(alignment: .topLeading) {
                    ReturnLane(metrics: m, value: 1, color: Palette.paid, head: Palette.paid, run: 0.7)
                    LaneInner(metrics: m) {
                        BigNumber(text: amount.money(), size: 72).accessibilityIdentifier("paidAmount")
                    }
                    LaneCaption(text: named ? T("paid.lane", file.counterparty) : T("deadlines.paid"), metrics: m, color: Palette.paper)
                    LaneCaption(text: day.longDay, metrics: m, color: Palette.paper, isBottom: true)
                }
                .padding(.top, big ? 32 : 72)
                Text(named && !big ? T("paid.yours") : T("paid.done", file.counterparty)).font(Typo.sentence()).sentenceStyle()
                    .padding(.top, big ? 28 : 56)
                    .accessibilityIdentifier("paidSentence")
                if file.kind != .proceeding {
                    Text(T("deadlines.saved", Commission.saved(on: amount).money()))
                        .font(Typo.text(17)).foregroundStyle(Palette.muted).lineSpacing(2)
                        .fixedSize(horizontal: false, vertical: true)
                        .padding(.top, 12)
                }
                Hairline().padding(.top, 32)
                LinkRow(title: T("deadlines.recovered", String(Calendar.current.component(.year, from: day))), value: yearTotal.money(), isStrong: true, opens: false)
                if big { done.padding(.top, 24) }
            }
            .padding(.horizontal, 20)
            .padding(.bottom, 24)
        }
        .scrollBounceBehavior(.basedOnSize)
        .fixedFooter(shown: !big) { done }
        .background(Palette.paper)
        .task {
            if !reduceMotion { try? await Task.sleep(for: .seconds(0.7)) }
            guard !Task.isCancelled else { return }
            Haptics.success()
        }
    }

    private var done: some View {
        MainButton(title: T("common.done"), action: onClose).accessibilityIdentifier("paidDone")
    }
}

/// Der große Satz der Startseite: Tage halbfett in Akzentfarbe, Betrag halbfett.
enum LeadSentence {
    static let size: CGFloat = 29
    private static func strong(_ s: String, _ color: Color = Palette.ink) -> Text {
        Text(s).font(Typo.sentence(size, .semibold)).foregroundColor(color)
    }
    private static func plain(_ s: String) -> Text { Text(s).font(Typo.sentence(size)) }

    static func text(party: String, days: Int, amount: Double, overdue: Bool) -> Text {
        if overdue {
            return plain(T("deadlines.sentence.overdue.a", party)) + strong(amount.money()) + plain(T("deadlines.sentence.overdue.b"))
        }
        // Am letzten Tag ein eigener Satz statt „hat noch 0 Tage“.
        if days == 0 {
            return plain(T("deadlines.sentence.today.a", party)) + strong(amount.money()) + plain(T("deadlines.sentence.today.b"))
        }
        let dayText = strong(days == 1 ? T("deadlines.day1") : T("deadlines.days", days), Palette.accent)
        let start = plain(T("deadlines.sentence.a", party)) + dayText + plain(T("deadlines.sentence.b"))
        return start + strong(amount.money()) + plain(T("deadlines.sentence.c"))
    }

    /// „Sie haben noch 13 Tage, um sich zur Klage „…“ anzumelden.“
    static func registration(title: String, days: Int) -> Text {
        guard days > 0 else { return plain(T("deadlines.reg.today", title)) }
        let dayText = strong(days == 1 ? T("deadlines.day1") : T("deadlines.days", days), Palette.accent)
        return plain(T("deadlines.reg.a")) + dayText + plain(T("deadlines.reg.b", title))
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
