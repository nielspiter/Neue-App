import SwiftUI
import SwiftData
import PhotoCore

/// Start „Fristen“ (Platz 1 = V5 „Ein Satz“ + Auflagen Blindtest 2): ein großer Satz direkt auf der Fläche,
/// ein breiter Hauptknopf + Textlink „Geld ist da“, „Danach“-Liste mit Linien, unten ruhig „zurückgeholt … ohne Provision“.
struct DeadlinesView: View {
    @Environment(AppNav.self) private var nav
    @Query(sort: \CaseFile.createdAt, order: .reverse) private var cases: [CaseFile]
    @State private var paying: CaseFile?
    @State private var letterFor: CaseFile?

    private var timed: [CaseFile] { Ledger.byDeadline(cases) }
    private var lead: CaseFile? { timed.first }
    private var rest: [CaseFile] { cases.filter { $0.isOpen && $0 !== lead } }
    private var year: Int { Calendar.current.component(.year, from: .now) }
    private var recovered: Double { Ledger.recovered(cases, year: year) }

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 32) {
                ScreenHeader(title: T("tab.deadlines"))
                if let c = lead { leadBlock(c) } else { emptyBlock }
                if !rest.isEmpty { later }
                // Lauf 2 D3: zwischen „Danach“ und der Jahressumme nur der normale Abstand (32 pt).
                footer
            }
            .padding(.horizontal, 20)
            .padding(.bottom, 24)
        }
        .background(Palette.paper)
        .sheet(item: $paying) { c in PaidSheet(file: c) }
        .sheet(item: $letterFor) { c in NavigationStack { LetterView(file: c, reminder: true) } }
    }

    private func leadBlock(_ c: CaseFile) -> some View {
        let left = max(Deadlines.daysLeft(until: c.activeDeadline ?? .now), 0)
        let overdue = Deadlines.daysLeft(until: c.activeDeadline ?? .now) < 0
        return VStack(alignment: .leading, spacing: 16) {
            sentence(party: c.counterparty, days: left, amount: c.claimAmount, overdue: overdue)
                .accessibilityIdentifier("leadSentence")
            // Lauf 5 D1/D6: Fristband direkt unter dem Satz, darunter eine graue Zeile „LH 1172 · FRA → LIS“.
            if let band = Fristband(file: c) { band }
            let route = routeLine(c)
            if !route.isEmpty {
                Text(route).font(Typo.text(15, .regular, .subheadline)).foregroundStyle(Palette.subtle)
                    .lineLimit(1).minimumScaleFactor(0.85)
            }
            VStack(spacing: 4) {
                MainButton(title: T(overdue ? "deadlines.remind" : "deadlines.open")) {
                    if overdue { letterFor = c } else { nav.openCase = c }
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
                                .lineLimit(1).minimumScaleFactor(0.85)
                            Text(status(c)).font(Typo.text(15, .regular, .subheadline)).foregroundStyle(Palette.muted)
                                .lineLimit(1).minimumScaleFactor(0.85)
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

    private func status(_ c: CaseFile) -> String {
        switch c.stage {
        case .draft: return T(c.kind == .proceeding ? "stage.draft.proceeding" : "stage.draft")
        case .registered: return T("stage.registered")
        case .waitingFirst: return T("stage.waitingFirst")
        case .waitingSecond: return T("stage.waitingSecond")
        case .conciliation: return T("stage.conciliation")
        case .paid: return T("stage.paid")
        case .rejected: return T("stage.rejected")
        }
    }

    /// Ruhiges Markenzeichen unten (Auflage 1): größere Zahl, feine Linie, kleiner Fristfaden der nächsten Frist.
    private var footer: some View {
        VStack(alignment: .leading, spacing: 10) {
            Rectangle().fill(Palette.line).frame(height: 1)
            Text(T("deadlines.recovered", String(year))).font(Typo.text(14, .regular, .footnote)).foregroundStyle(Palette.muted)
            HStack(alignment: .firstTextBaseline, spacing: 10) {
                Text(recovered.money()).font(Typo.value(40, .largeTitle)).foregroundStyle(Palette.ink)
                Text(T("deadlines.nocommission")).font(Typo.text(14, .medium, .footnote)).foregroundStyle(Palette.muted)
            }
            if recovered > 0 {
                Text(T("deadlines.saved", Commission.saved(on: recovered).money()))
                    .font(Typo.text(14, .regular, .footnote)).foregroundStyle(Palette.muted)
            }
        }
        .accessibilityElement(children: .combine)
    }
}

/// „Geld ist da“: Betrag bestätigen (vorausgefüllt), Akte schließen.
struct PaidSheet: View {
    @Environment(\.dismiss) private var dismiss
    let file: CaseFile
    @State private var amount: Double = 0

    var body: some View {
        NavigationStack {
            Form {
                Section(T("paid.amount")) {
                    TextField(T("paid.amount"), value: $amount, format: .number.precision(.fractionLength(2)))
                        .keyboardType(.decimalPad)
                        .font(Typo.value(28))
                }
                Section { Text(T("paid.note")).font(Typo.text(14, .regular, .footnote)).foregroundStyle(Palette.muted) }
            }
            .navigationTitle(file.title)
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) { Button(T("common.cancel")) { dismiss() } }
                ToolbarItem(placement: .confirmationAction) {
                    Button(T("common.save")) {
                        file.markPaid(amount: amount)
                        Haptics.success()
                        dismiss()
                    }
                    .disabled(amount <= 0)
                }
            }
            .onAppear { amount = file.claimAmount }
        }
        .presentationDetents([.medium])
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
        case .proceeding:
            break
        }
        return parts.joined(separator: " · ")
    }
}
