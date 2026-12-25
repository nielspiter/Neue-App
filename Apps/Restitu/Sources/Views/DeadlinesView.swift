import SwiftUI
import SwiftData
import PhotoCore

/// Start „Fristen“: eine Hauptsache. Direkt unter dem Titel der Satz zur frühesten Frist, darunter die Tagesleiste und die eine
/// Frage dazu; dann, was Sie selbst tun müssen, dann, worauf Sie nur warten. Keine Akte steht zweimal da (`Agenda`).
@MainActor
struct DeadlinesView: View {
    @Environment(AppNav.self) private var nav
    @Query(sort: \CaseFile.createdAt, order: .reverse) private var cases: [CaseFile]
    @State private var paying: CaseFile?
    @State private var rejecting: CaseFile?
    @State private var letterFor: CaseFile?
    @State private var catalog = CatalogStore.shared
    @Environment(\.today) private var today

    private var year: Int { Calendar.current.component(.year, from: today) }

    var body: some View {
        let agenda = Agenda(cases, now: today) { catalog.proceeding(id: $0) }
        ScrollView {
            VStack(alignment: .leading, spacing: 32) {
                VStack(alignment: .leading, spacing: 14) {
                    ScreenHeader(title: T("tab.deadlines"))
                    if let c = agenda.lead {
                        if let p = agenda.leadProceeding { registrationLead(c, p) } else { deadlineLead(c) }
                    } else {
                        emptyBlock
                    }
                }
                list(T("deadlines.yours"), agenda.yours)
                list(T("deadlines.later"), agenda.later)
                if !cases.isEmpty { footer }
            }
            .padding(.horizontal, 20)
            .padding(.bottom, 32)
        }
        .background(Palette.paper)
        .statusBarShield(Palette.paper)
        .sheet(item: $paying) { c in PaidSheet(file: c) }
        .sheet(item: $rejecting) { c in StepDateSheet(file: c, action: .rejected) }
        .sheet(item: $letterFor) { c in NavigationStack { LetterView(file: c, mode: .reminder) } }
    }

    // MARK: Hauptsache

    private func deadlineLead(_ c: CaseFile) -> some View {
        let days = Deadlines.daysLeft(until: c.activeDeadline ?? today, now: today)
        let overdue = days < 0
        return VStack(alignment: .leading, spacing: 18) {
            LeadSentence.text(party: c.counterparty, days: max(days, 0), amount: c.claimAmount, overdue: overdue, size: 27)
                .fixedSize(horizontal: false, vertical: true)
                .accessibilityIdentifier("leadSentence")
            if let band = Fristband(file: c, now: today) { band }
            fileLine(c)
            if overdue {
                // Nach der ersten Frist: Erinnerung schreiben. Nach der zweiten: Akte mit dem nächsten Schritt öffnen.
                MainButton(title: T(c.stage == .waitingFirst ? "deadlines.remind" : "deadlines.next")) {
                    if c.stage == .waitingFirst { letterFor = c } else { nav.openCase = c }
                }
            }
            VStack(alignment: .leading, spacing: 12) {
                Text(T("deadlines.answered", c.counterparty)).font(Typo.text(17, .semibold, .headline)).foregroundStyle(Palette.ink)
                    .fixedSize(horizontal: false, vertical: true)
                AnswerPair(choices: [
                    .init(title: T("deadlines.paid"), id: "leadPaid") { paying = c },
                    .init(title: T("case.rejected"), id: "leadRejected") { rejecting = c }
                ])
            }
        }
    }

    /// „LH 1172 · FRA → LIS“ links, „Akte öffnen“ rechts; bei wenig Platz untereinander.
    private func fileLine(_ c: CaseFile) -> some View {
        let route = Text(LeadSentence.routeLine(c)).font(Typo.text(15, .regular, .subheadline)).foregroundStyle(Palette.muted)
        let open = Button { nav.openCase = c } label: {
            Text(T("deadlines.open")).font(Typo.text(15, .semibold, .subheadline)).foregroundStyle(Palette.accent)
                .frame(minHeight: 44).contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .accessibilityIdentifier("openLead")
        return ViewThatFits(in: .horizontal) {
            HStack { route.lineLimit(1); Spacer(minLength: 12); open }
            VStack(alignment: .leading, spacing: 0) { route; open }
        }
    }

    /// Früheste Frist ist das Ende einer Anmeldung: Hier sind Sie am Zug, darum ein gefüllter Knopf.
    private func registrationLead(_ c: CaseFile, _ p: Proceeding) -> some View {
        VStack(alignment: .leading, spacing: 18) {
            LeadSentence.registration(title: p.localTitle(), days: max(p.daysLeft(now: today) ?? 0, 0), size: 27)
                .fixedSize(horizontal: false, vertical: true)
                .accessibilityIdentifier("leadSentence")
            if let until = p.registrationUntil.flatMap({ DayKey.date($0) }) {
                PairRow(label: T("proc.deadline"), value: until.longDay)
            }
            MainButton(title: T("deadlines.open")) { nav.openCase = c }
                .accessibilityIdentifier("registrationSoon")
        }
    }

    private var emptyBlock: some View {
        VStack(alignment: .leading, spacing: 18) {
            Text(T("deadlines.empty")).font(Typo.text(27, .regular, .title)).foregroundStyle(Palette.ink)
                .fixedSize(horizontal: false, vertical: true)
            Text(T("deadlines.empty.sub")).font(Typo.text(16, .regular, .callout)).foregroundStyle(Palette.muted)
                .fixedSize(horizontal: false, vertical: true)
            // Noch gar keine Akte: das Blatt zeigt, was hier einmal liegt.
            if cases.isEmpty {
                SheetOnDesk(parts: SampleLetter.parts(), isSample: true)
                    .frame(height: 260)
                    .padding(.horizontal, -20)
            }
            MainButton(title: T("deadlines.check")) { nav.tab = .check }
        }
    }

    // MARK: Listen

    @ViewBuilder private func list(_ title: String, _ items: [CaseFile]) -> some View {
        if !items.isEmpty {
            VStack(alignment: .leading, spacing: 0) {
                SectionTitle(title)
                ForEach(items, id: \.uuid) { c in
                    Button { nav.openCase = c } label: {
                        SheetRow(look: MiniSheet.look(c), title: c.listTitle,
                                 subtitle: CaseStatus.text(c, catalog.proceeding(id: c.proceedingID), now: today))
                    }
                    .buttonStyle(.plain)
                }
            }
        }
    }

    /// Eine ruhige Zeile: Der große Betrag steht in „Akten“.
    @ViewBuilder private var footer: some View {
        let recovered = Ledger.recovered(cases, year: year)
        if recovered > 0 { PairRow(label: T("deadlines.recovered", String(year)), value: recovered.money()) }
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
            if let until = p.registrationUntil.flatMap({ DayKey.date($0) }) { return T("proc.until", until.longDay) }
            return T("stage.draft.proceeding")
        case .registered: return T("stage.registered")
        case .waitingFirst, .waitingSecond:
            if CaseFlow.isOverdue(c, now: now) { return T("stage.overdue") }
            if let d = c.activeDeadline { return T("files.line.deadline", d.shortDay) }
            return T(c.stage == .waitingFirst ? "stage.waitingFirst" : "stage.waitingSecond")
        case .conciliation: return T("stage.conciliation")
        case .paid: return T("files.line.paid", c.paidAmount.money())
        case .rejected: return T("stage.rejected")
        }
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
                PaidDoneView(file: file, amount: amount, day: day) { dismiss() }
            } else {
                form
            }
        }
        .presentationDetents([.medium, .large], selection: $detent)
        .presentationBackground(Palette.paper)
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
            .toolbar {
                ToolbarItem(placement: .cancellationAction) { Button(T("common.cancel")) { dismiss() } }
                ToolbarItem(placement: .confirmationAction) {
                    Button(T("common.save")) {
                        file.markPaid(amount: amount, day.noon)
                        Haptics.success()
                        detent = .large
                        withAnimation(.easeInOut(duration: 0.3)) { isDone = true }
                    }
                    .disabled(amount <= 0)
                }
            }
        }
    }
}

/// Der schönste Moment: der eigene Brief mit Stempel, darunter groß der Betrag.
struct PaidDoneView: View {
    let file: CaseFile
    let amount: Double
    let day: Date
    let onClose: () -> Void
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @State private var stamped = false

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 0) {
                if file.kind == .proceeding {
                    Palette.desk.frame(height: 200)
                        .overlay { PaidStamp(day: day).scaleEffect(stamped ? 1.5 : 2.4).opacity(stamped ? 1 : 0) }
                } else {
                    SheetOnDesk(parts: LetterBuilder.parts(file, now: file.sentAt ?? file.createdAt), paidOn: day, stampShown: stamped)
                        .frame(height: 330)
                }
                VStack(alignment: .leading, spacing: 10) {
                    Text(amount.money()).font(Typo.value(58, .largeTitle)).foregroundStyle(Palette.ink)
                        .lineLimit(1).minimumScaleFactor(0.5)
                        .accessibilityIdentifier("paidAmount")
                    Text(T("paid.done", file.counterparty)).font(Typo.text(22, .regular, .title3)).foregroundStyle(Palette.ink)
                        .fixedSize(horizontal: false, vertical: true)
                    if file.kind != .proceeding {
                        Text(T("deadlines.saved", Commission.saved(on: amount).money()))
                            .font(Typo.text(15, .regular, .subheadline)).foregroundStyle(Palette.muted)
                            .fixedSize(horizontal: false, vertical: true)
                    }
                }
                .padding(.horizontal, 20)
                .padding(.vertical, 28)
            }
        }
        .scrollBounceBehavior(.basedOnSize)
        .background(Palette.paper)
        .safeAreaInset(edge: .bottom) {
            MainButton(title: T("common.done"), action: onClose)
                .accessibilityIdentifier("paidDone")
                .padding(.horizontal, 20).padding(.vertical, 10)
                .background(Palette.paper)
        }
        .onAppear {
            if reduceMotion {
                stamped = true
            } else {
                withAnimation(.spring(response: 0.35, dampingFraction: 0.62).delay(0.35)) { stamped = true }
            }
        }
    }
}

/// Der große Satz der Startseite (auch als Beispiel auf der Begrüßung): Tage in Akzentfarbe, Betrag fett.
enum LeadSentence {
    static func text(party: String, days: Int, amount: Double, overdue: Bool, size: CGFloat) -> Text {
        if overdue {
            return (Text(T("deadlines.sentence.overdue.a", party)) + Text(amount.money()).bold() + Text(T("deadlines.sentence.overdue.b")))
                .font(Typo.text(size, .regular, .title))
                .foregroundColor(Palette.ink)
        }
        // Am letzten Tag ein eigener Satz statt „hat noch 0 Tage“.
        if days == 0 {
            return (Text(T("deadlines.sentence.today.a", party)) + Text(amount.money()).bold() + Text(T("deadlines.sentence.today.b")))
                .font(Typo.text(size, .regular, .title))
                .foregroundColor(Palette.ink)
        }
        let dayText = days == 1 ? T("deadlines.day1") : T("deadlines.days", days)
        return (Text(T("deadlines.sentence.a", party)) + Text(dayText).bold().foregroundColor(Palette.accent)
                + Text(T("deadlines.sentence.b")) + Text(amount.money()).bold() + Text(T("deadlines.sentence.c")))
            .font(Typo.text(size, .regular, .title))
            .foregroundColor(Palette.ink)
    }

    /// „Sie haben noch 13 Tage, um sich zur Klage „…“ anzumelden.“
    static func registration(title: String, days: Int, size: CGFloat) -> Text {
        let font = Typo.text(size, .regular, .title)
        guard days > 0 else { return Text(T("deadlines.reg.today", title)).font(font).foregroundColor(Palette.ink) }
        let dayText = days == 1 ? T("deadlines.day1") : T("deadlines.days", days)
        return (Text(T("deadlines.reg.a")) + Text(dayText).bold().foregroundColor(Palette.accent) + Text(T("deadlines.reg.b", title)))
            .font(font).foregroundColor(Palette.ink)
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
