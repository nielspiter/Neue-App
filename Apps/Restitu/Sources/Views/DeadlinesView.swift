import SwiftUI
import SwiftData
import PhotoCore

/// Start „Fristen“ (Platz 1 = V5 „Ein Satz“ + Auflagen Blindtest 2): ein großer Satz direkt auf der Fläche,
/// ein breiter Hauptknopf + Textlink „Geld ist da“, „Danach“-Liste mit Linien, unten ruhig „zurückgeholt … ohne Provision“.
@MainActor
struct DeadlinesView: View {
    @Environment(AppNav.self) private var nav
    @Query(sort: \CaseFile.createdAt, order: .reverse) private var cases: [CaseFile]
    @State private var paying: CaseFile?
    @State private var letterFor: CaseFile?
    @State private var catalog = CatalogStore.shared
    @Environment(\.today) private var today

    private var timed: [CaseFile] { Ledger.byDeadline(cases) }
    private var lead: CaseFile? { timed.first }
    private var rest: [CaseFile] { cases.filter { $0.isOpen && $0 !== lead } }
    private var year: Int { Calendar.current.component(.year, from: today) }

    /// Vorbereitete Klagen, deren Anmeldung in höchstens 30 Tagen endet: stehen ganz oben, denn diese Frist ist endgültig.
    private var endingRegistrations: [(CaseFile, Proceeding)] {
        cases.compactMap { c in
            guard c.kind == .proceeding, c.stage == .draft, let p = catalog.proceeding(id: c.proceedingID), p.endsSoon(now: today) else { return nil }
            return (c, p)
        }
    }
    private var recovered: Double { Ledger.recovered(cases, year: year) }

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 32) {
                ScreenHeader(title: T("tab.deadlines"))
                ForEach(endingRegistrations, id: \.0.uuid) { item in registrationBlock(item.0, item.1) }
                if let c = lead { leadBlock(c) } else if endingRegistrations.isEmpty { emptyBlock }
                if !rest.isEmpty { later }
                // Lauf 2 D3: zwischen „Danach“ und der Jahressumme nur der normale Abstand (32 pt).
                footer
            }
            .padding(.horizontal, 20)
            .padding(.bottom, 24)
        }
        .background(Palette.paper)
        .statusBarShield(Palette.paper)
        .sheet(item: $paying) { c in PaidSheet(file: c) }
        .sheet(item: $letterFor) { c in NavigationStack { LetterView(file: c, mode: .reminder) } }
    }

    private func registrationBlock(_ c: CaseFile, _ p: Proceeding) -> some View {
        Button { nav.openCase = c } label: { RegistrationDeadline(proceeding: p, title: p.localTitle()) }
            .buttonStyle(.plain)
            .accessibilityIdentifier("registrationSoon")
    }

    private func leadBlock(_ c: CaseFile) -> some View {
        let days = Deadlines.daysLeft(until: c.activeDeadline ?? today, now: today)
        let left = max(days, 0), overdue = days < 0
        return VStack(alignment: .leading, spacing: 16) {
            sentence(party: c.counterparty, days: left, amount: c.claimAmount, overdue: overdue)
                .accessibilityIdentifier("leadSentence")
            // Lauf 5 D1/D6: Fristband direkt unter dem Satz, darunter eine graue Zeile „LH 1172 · FRA → LIS“.
            TurnLine(party: c.counterparty, yours: overdue)
            if let band = Fristband(file: c, now: today) { band }
            let route = routeLine(c)
            if !route.isEmpty {
                Text(route).font(Typo.text(15, .regular, .subheadline)).foregroundStyle(Palette.subtle)
                    .fixedSize(horizontal: false, vertical: true)
            }
            VStack(spacing: 4) {
                // Nach der ersten Frist: Erinnerung schreiben. Nach der zweiten: Akte mit dem nächsten Schritt öffnen.
                MainButton(title: T(overdue && c.stage == .waitingFirst ? "deadlines.remind" : overdue ? "deadlines.next" : "deadlines.open")) {
                    if overdue, c.stage == .waitingFirst { letterFor = c } else { nav.openCase = c }
                }
                TextLink(title: T("deadlines.paid")) { paying = c }
            }
        }
    }

    private func sentence(party: String, days: Int, amount: Double, overdue: Bool) -> Text {
        LeadSentence.text(party: party, days: days, amount: amount, overdue: overdue, size: 30)
    }

    /// „LH 1172 · FRA → LIS“ (eine Zeile statt des Erklärsatzes).
    private func routeLine(_ c: CaseFile) -> String {
        LeadSentence.routeLine(c)
    }

    private var emptyBlock: some View {
        VStack(alignment: .leading, spacing: 16) {
            Text(T("deadlines.empty")).font(Typo.text(30, .regular, .title)).foregroundStyle(Palette.ink)
                .fixedSize(horizontal: false, vertical: true)
            Text(T("deadlines.empty.sub")).font(Typo.text(16, .regular, .callout)).foregroundStyle(Palette.muted)
            MainButton(title: T("deadlines.check")) { nav.tab = .check }
        }
    }

    /// Restitu-D4: einspaltig, Name einzeilig (17 pt), Stand darunter (15 pt), nur eine Linie zwischen den Zeilen.
    private var later: some View {
        VStack(alignment: .leading, spacing: 0) {
            Text(T("deadlines.later")).font(Typo.text(14, .medium, .footnote)).foregroundStyle(Palette.muted)
                .padding(.bottom, 4)
            ForEach(Array(rest.enumerated()), id: \.element.uuid) { i, c in
                Button { nav.openCase = c } label: {
                    HStack(spacing: 12) {
                        VStack(alignment: .leading, spacing: 3) {
                            Text(c.shortTitle).font(Typo.text(17, .medium, .body)).foregroundStyle(Palette.ink)
                                .lineLimit(2)
                            Text(CaseStatus.text(c, catalog.proceeding(id: c.proceedingID), now: today))
                                .font(Typo.text(15, .regular, .subheadline)).foregroundStyle(Palette.muted)
                                .lineLimit(3)
                        }
                        Spacer(minLength: 0)
                        Image(systemName: "chevron.right").font(.footnote).foregroundStyle(Palette.muted)
                    }
                    .padding(.vertical, 12)
                    .overlay(alignment: .top) { if i > 0 { Rectangle().fill(Palette.line).frame(height: 1) } }
                    .contentShape(Rectangle())
                }
                .buttonStyle(.plain)
            }
        }
    }

    /// Ruhiges Markenzeichen unten (Auflage 1): größere Zahl, feine Linie, kleiner Fristfaden der nächsten Frist.
    private var footer: some View {
        VStack(alignment: .leading, spacing: 10) {
            Rectangle().fill(Palette.line).frame(height: 1)
            Text(T("deadlines.recovered", String(year))).font(Typo.text(14, .regular, .footnote)).foregroundStyle(Palette.muted)
            ViewThatFits(in: .horizontal) {
                HStack(alignment: .firstTextBaseline, spacing: 10) { recoveredAmount; commissionNote }
                VStack(alignment: .leading, spacing: 4) { recoveredAmount; commissionNote }
            }
            if recovered > 0 {
                Text(T("deadlines.saved", Commission.saved(on: recovered).money()))
                    .font(Typo.text(14, .regular, .footnote)).foregroundStyle(Palette.muted)
                    .fixedSize(horizontal: false, vertical: true)
            }
        }
        .accessibilityElement(children: .combine)
    }

    private var recoveredAmount: some View {
        Text(recovered.money()).font(Typo.value(40, .largeTitle)).foregroundStyle(Palette.ink).lineLimit(1).minimumScaleFactor(0.6)
    }

    private var commissionNote: some View {
        Text(T("deadlines.nocommission")).font(Typo.text(14, .medium, .footnote)).foregroundStyle(Palette.muted)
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
    /// Name der Klage darüber; leer im Einzelbild (dort steht er schon als Überschrift).
    var title = ""
    @Environment(\.today) private var today

    static func daysText(_ left: Int) -> String {
        left == 0 ? T("proc.lastDay") : left == 1 ? T("proc.daysLeft.one") : T("proc.daysLeft", left)
    }

    var body: some View {
        if let left = proceeding.daysLeft(now: today), let until = proceeding.registrationUntil.flatMap({ DayKey.date($0) }) {
            VStack(alignment: .leading, spacing: 4) {
                if !title.isEmpty { Text(title).font(Typo.text(15, .semibold, .subheadline)).foregroundStyle(Palette.accent) }
                Text(left < 0 ? T("proc.until.over", until.longDay) : T("proc.until", until.longDay))
                    .font(Typo.text(22, .semibold, .title3)).foregroundStyle(Palette.ink)
                if left >= 0 {
                    Text(Self.daysText(left)).font(Typo.text(15, .regular, .subheadline)).foregroundStyle(Palette.muted)
                }
            }
            .fixedSize(horizontal: false, vertical: true)
            .padding(16)
            .frame(maxWidth: .infinity, alignment: .leading)
            .background(Palette.tint, in: RoundedRectangle(cornerRadius: 16, style: .continuous))
            .accessibilityElement(children: .combine)
            .accessibilityIdentifier("registrationUntil")
        }
    }
}

/// „Geld ist da“: Betrag bestätigen (vorausgefüllt), Akte schließen.
struct PaidSheet: View {
    @Environment(\.dismiss) private var dismiss
    let file: CaseFile
    @State private var amount: Double
    @State private var day = Date.now

    init(file: CaseFile) {
        self.file = file
        _amount = State(initialValue: file.claimAmount)
    }

    var body: some View {
        NavigationStack {
            Form {
                Section {
                    AmountField(title: T("paid.amount"), value: $amount)
                        .font(Typo.value(28))
                    DatePicker(T("paid.day"), selection: $day, in: ...Date.now, displayedComponents: .date)
                }
                Section { Text(T("paid.note")).font(Typo.text(14, .regular, .footnote)).foregroundStyle(Palette.muted) }
            }
            .navigationTitle(file.title)
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) { Button(T("common.cancel")) { dismiss() } }
                ToolbarItem(placement: .confirmationAction) {
                    Button(T("common.save")) {
                        file.markPaid(amount: amount, day.noon)
                        Haptics.success()
                        dismiss()
                    }
                    .disabled(amount <= 0)
                }
            }
        }
        .presentationDetents([.medium, .large])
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
        return (Text(T("deadlines.sentence.a", party)) + Text(dayText).foregroundColor(Palette.accent)
                + Text(T("deadlines.sentence.b")) + Text(amount.money()).bold() + Text(T("deadlines.sentence.c")))
            .font(Typo.text(size, .regular, .title))
            .foregroundColor(Palette.ink)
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
