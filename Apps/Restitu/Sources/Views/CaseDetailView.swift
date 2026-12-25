import SwiftUI
import SwiftData
import PhotoCore

/// „Fall“: Kopf, Betrag, Tagesleiste, dann die eine Frage („Hat … geantwortet?“) oder der nächste Schritt. Darunter der
/// eigene Brief als Zeile, Rechenweg, Frist und Angaben.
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
    @State private var confirmDelete = false
    /// Mitteilungen abgelehnt: kurzer Hinweis, dass keine Erinnerung kommt (Sammelklagen-P3).
    @State private var remindersOff = false

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 30) {
                VStack(alignment: .leading, spacing: 4) {
                    Text(file.kind == .proceeding ? file.listTitle : file.counterparty)
                        .font(Typo.head(30)).foregroundStyle(Palette.ink)
                        .fixedSize(horizontal: false, vertical: true)
                        .accessibilityAddTraits(.isHeader)
                    Text(subtitle).font(Typo.text(15, .regular, .subheadline)).foregroundStyle(Palette.muted)
                        .fixedSize(horizontal: false, vertical: true)
                    if file.kind != .proceeding, shownAmount > 0 { amountBlock.padding(.top, 4) }
                }
                if file.kind == .proceeding {
                    RegistrationBody(file: file, paying: $paying)
                } else {
                    if file.stage == .paid { paidLetter }
                    if let band = Fristband(file: file, now: today) { band }
                    nextStep
                    if remindersOff, file.activeDeadline != nil { remindersHint }
                    letters
                    if !file.reasonKeys.isEmpty { reasons }
                    if let limit = file.limit(), file.stage != .paid { limitBlock(limit) }
                    ownDetails
                }
                VStack(alignment: .leading, spacing: 0) {
                    Rectangle().fill(Palette.line).frame(height: 1)
                    if file.previousStage != nil {
                        quietButton(T(file.isOpen ? "case.stepBack" : "case.reopen"), Palette.accent) { confirmBack = true }
                            .accessibilityIdentifier("stepBack")
                    }
                    quietButton(T("case.delete"), Palette.bad) { confirmDelete = true }
                        .accessibilityIdentifier("deleteCase")
                }
            }
            .padding(.horizontal, 20)
            .padding(.top, 8)
            .padding(.bottom, 32)
        }
        .background(Palette.paper)
        .toolbar { ToolbarItem(placement: .cancellationAction) { Button(T("common.close")) { dismiss() } } }
        .fullScreenCover(item: $letter) { mode in NavigationStack { LetterView(file: file, mode: mode) } }
        .sheet(isPresented: $editingDetails) { DetailsSheet(file: file) }
        .sheet(item: $dating) { a in StepDateSheet(file: file, action: a) }
        .confirmationDialog(T("case.stepBack.q"), isPresented: $confirmBack, titleVisibility: .visible) {
            Button(T(file.isOpen ? "case.stepBack" : "case.reopen")) { file.stepBack() }
            Button(T("common.cancel"), role: .cancel) {}
        }
        .sheet(isPresented: $paying) { PaidSheet(file: file) }
        .onAppear {
            // Nur für automatische Bildschirmfotos (`-shotLetter YES`): Brief direkt zeigen.
            if UserDefaults.standard.bool(forKey: "shotLetter"), file.kind != .proceeding {
                letter = file.letterText.isEmpty ? .first : .sentFirst
            }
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
                context.delete(file)
                try? context.save()
                dismiss()
            }
            Button(T("common.cancel"), role: .cancel) {}
        }
    }

    private var subtitle: String {
        // Bei Klagen steht der Name schon darüber; hier gegen wen.
        var parts: [String] = [file.kind == .proceeding ? file.counterparty : file.reference]
        if !file.origin.isEmpty { parts.append([file.origin, file.via, file.destination].filter { !$0.isEmpty }.joined(separator: " → ")) }
        if let d = file.travel { parts.append(d.formatted(.dateTime.day().month(.abbreviated).year().locale(AppLang.locale))) }
        return parts.filter { !$0.isEmpty }.joined(separator: " · ")
    }

    private func quietButton(_ title: String, _ color: Color, action: @escaping () -> Void) -> some View {
        Button(action: action) {
            Text(title).font(Typo.text(16, .regular, .callout)).foregroundStyle(color)
                .multilineTextAlignment(.leading)
                .fixedSize(horizontal: false, vertical: true)
                .frame(maxWidth: .infinity, minHeight: 48, alignment: .leading)
                .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
    }

    /// Je nach Stand (CaseFlow.actions): Satz, gefüllter Hauptknopf, Textlinks – und immer gleich die Antwort als Knopfpaar
    /// „Geld ist da“ / „Abgelehnt“. Beide bleiben auch nach Fristende erreichbar (Sammelklagen-P5).
    @ViewBuilder private var nextStep: some View {
        let actions = CaseFlow.actions(file, now: today)
        // Bei der Schlichtung zählt zuerst die Seite der Stelle, dann das Bestätigen des Antrags.
        let link = actions.first { $0 == .conciliationLink || $0 == .conciliationAbroad }
        let main = file.stage == .conciliation ? actions.first : (link ?? actions.first)
        let answers = actions.filter { $0 == .paid || $0 == .rejected }
        if file.stage != .paid {
            VStack(alignment: .leading, spacing: 14) {
                if !showsOnlyQuestion {
                    // Ohne laufende Frist sagt keine Leiste, wer am Zug ist.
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
                if !answers.isEmpty {
                    VStack(alignment: .leading, spacing: 12) {
                        // Nach einer Ablehnung ist die Frage beantwortet; dann bleibt nur „Geld ist da“.
                        if answers.count > 1 {
                            Text(T("deadlines.answered", file.counterparty)).font(Typo.text(17, .semibold, .headline)).foregroundStyle(Palette.ink)
                                .fixedSize(horizontal: false, vertical: true)
                        }
                        AnswerPair(choices: answers.map { a in
                            AnswerPair.Choice(title: RegistrationFields.actionTitle(a), id: (a == main ? "main." : "action.") + a.rawValue) { perform(a) }
                        })
                    }
                    .padding(.top, showsOnlyQuestion ? 0 : 6)
                }
            }
        }
    }

    /// Die Frist läuft noch: Leiste und Frage sagen alles, ein Satz dazu wäre doppelt. Am letzten Tag steht er wieder da.
    private var showsOnlyQuestion: Bool {
        guard let d = file.activeDeadline else { return false }
        return Deadlines.daysLeft(until: d, now: today) > 0
    }

    /// Verschickter Brief und Erinnerung als Zeilen mit kleinem Blatt.
    @ViewBuilder private var letters: some View {
        if file.stage != .draft, !(file.letterText.isEmpty && file.reminderText.isEmpty) {
            VStack(alignment: .leading, spacing: 0) {
                Rectangle().fill(Palette.line).frame(height: 1)
                if !file.letterText.isEmpty { letterRow(.sentFirst, "case.yourLetter", file.sentAt) }
                if !file.reminderText.isEmpty { letterRow(.sentReminder, "letter.title.reminder", file.remindedAt) }
            }
        }
    }

    private func letterRow(_ mode: LetterMode, _ key: String, _ day: Date?) -> some View {
        Button { letter = mode } label: {
            SheetRow(look: .sent, title: T(key), subtitle: day.map { T("letter.sentOn", $0.longDay) } ?? "")
        }
        .buttonStyle(.plain)
        .accessibilityIdentifier(mode.rawValue)
    }

    /// Erledigt: der Brief mit Stempel.
    @ViewBuilder private var paidLetter: some View {
        if let day = file.paidAt {
            SheetOnDesk(parts: LetterBuilder.parts(file, now: file.sentAt ?? file.createdAt), paidOn: day)
                .frame(height: 280)
                .padding(.horizontal, -20)
        }
    }

    private func perform(_ a: CaseAction) {
        switch a {
        case .letter: letter = .first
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

    /// Bis wann man fordern kann, je Verkehrsmittel und Land; abgelaufen steht es deutlich da.
    private func limitBlock(_ limit: CaseFile.Limit) -> some View {
        let over = Deadlines.daysLeft(until: limit.date, now: today) < 0
        return VStack(alignment: .leading, spacing: 4) {
            Text(T(over ? "case.limit.over" : "case.limit")).font(Typo.text(15, .semibold, .subheadline))
                .foregroundStyle(over ? Palette.bad : Palette.ink)
            Text(T("case.limit.\(limit.kind.rawValue)", limit.date.longDay))
                .font(Typo.text(15, .regular, .subheadline)).foregroundStyle(Palette.ink)
                .fixedSize(horizontal: false, vertical: true)
        }
        .accessibilityElement(children: .combine)
        .accessibilityIdentifier("caseLimit")
    }

    /// Angaben für den Brief: jederzeit änderbar.
    private var ownDetails: some View {
        VStack(alignment: .leading, spacing: 0) {
            HStack(alignment: .firstTextBaseline) {
                SectionTitle(T("details.title"))
                Spacer(minLength: 12)
                Button(T("check.edit")) { editingDetails = true }
                    .font(Typo.text(15, .semibold, .callout)).foregroundStyle(Palette.accent)
                    .accessibilityIdentifier("editDetails")
            }
            .padding(.bottom, 6)
            PairRow(label: T("details.name"), value: file.passengerName.isEmpty ? T("check.open") : file.passengerName).padding(.vertical, 8)
            PairRow(label: T("details.address"), value: file.address.isEmpty ? T("check.open") : file.address).padding(.vertical, 8)
            PairRow(label: T("details.iban"), value: file.iban.isEmpty ? T("check.open") : IBAN.grouped(file.iban)).padding(.vertical, 8)
        }
    }

    private var remindersHint: some View {
        VStack(alignment: .leading, spacing: 4) {
            Text(T("case.remindersOff")).font(Typo.text(14, .regular, .footnote)).foregroundStyle(Palette.muted)
                .fixedSize(horizontal: false, vertical: true)
            if let url = URL(string: UIApplication.openNotificationSettingsURLString) {
                Link(T("case.remindersOff.open"), destination: url)
                    .font(Typo.text(14, .semibold, .footnote)).foregroundStyle(Palette.accent)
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

    private var shownAmount: Double { file.stage == .paid ? file.paidAmount : file.claimAmount }

    private var amountBlock: some View {
        VStack(alignment: .leading, spacing: 2) {
            Text(shownAmount.money())
                .font(Typo.value(46, .largeTitle)).lineLimit(1).minimumScaleFactor(0.6)
                .foregroundStyle(Palette.ink)
                .accessibilityLabel(T(file.stage == .paid ? "case.amount.paid" : "case.amount") + ": " + shownAmount.money())
            if file.kind == .flight, file.persons > 1, file.stage != .paid {
                Text(T("case.amount.persons", file.persons, file.amountHigh.money())).font(Typo.text(15, .regular, .subheadline)).foregroundStyle(Palette.muted)
                    .fixedSize(horizontal: false, vertical: true)
            }
        }
    }

    private var reasons: some View {
        VStack(alignment: .leading, spacing: 0) {
            SectionTitle(T("case.why"))
            ForEach(Array(file.reasonKeys.enumerated()), id: \.element) { i, k in ReasonRow(key: k, divider: i > 0) }
            if !file.sourceKey.isEmpty {
                Text(T(file.sourceKey)).font(Typo.text(13, .regular, .footnote)).foregroundStyle(Palette.muted)
                    .fixedSize(horizontal: false, vertical: true)
            }
        }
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
            if hasDate, let p = proceeding { RegistrationDeadline(proceeding: p) }
            // Der letzte Tag steht schon darüber; dann folgt nur noch, wie man sich anmeldet.
            Text(hasDate && proceeding?.state(now: today) == .open ? T("reg.step.draft") : RegistrationFields.stepText(file, proceeding, now: today))
                .font(Typo.text(17, .regular, .body)).foregroundStyle(Palette.ink)
                .fixedSize(horizontal: false, vertical: true)
                .accessibilityIdentifier("registrationStep")
            if let main = actions.first {
                MainButton(title: RegistrationFields.actionTitle(main)) { perform(main) }
                    .accessibilityIdentifier("main.\(main.rawValue)")
            }
            ForEach(actions.dropFirst().filter { !answers.contains($0) }, id: \.self) { a in
                TextLink(title: RegistrationFields.actionTitle(a)) { perform(a) }
                    .accessibilityIdentifier("action.\(a.rawValue)")
            }
            if !answers.isEmpty {
                AnswerPair(choices: answers.map { a in
                    AnswerPair.Choice(title: RegistrationFields.actionTitle(a), id: "action." + a.rawValue) { perform(a) }
                })
            }
            if file.isOpen { fieldsBlock }
            if proceeding == nil, !file.proceedingID.isEmpty {
                Text(T("reg.unknown")).font(Typo.text(14, .regular, .footnote)).foregroundStyle(Palette.muted)
            }
            Text(T("reg.hint")).font(Typo.text(13, .regular, .footnote)).foregroundStyle(Palette.muted)
                .fixedSize(horizontal: false, vertical: true)
        }
        .sheet(item: $dating) { a in StepDateSheet(file: file, action: a) }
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
                .font(Typo.text(15, .semibold, .callout)).foregroundStyle(Palette.accent)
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
        .overlay(alignment: .bottom) { Rectangle().fill(Palette.line).frame(height: 1) }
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
            .font(Typo.text(14, .semibold, .footnote)).foregroundStyle(Palette.accent)
        }
        .padding(.vertical, 10)
        .overlay(alignment: .bottom) { Rectangle().fill(Palette.line).frame(height: 1) }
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
    @State private var day = Date.now

    /// Frühester sinnvoller Tag: nicht vor dem vorigen Schritt.
    private var earliest: Date {
        let previous: Date?
        switch action {
        case .markReminded: previous = file.sentAt
        case .conciliation, .rejected: previous = file.remindedAt ?? file.sentAt
        default: previous = nil
        }
        return min(previous ?? .distantPast, .now)
    }

    var body: some View {
        NavigationStack {
            Form {
                DatePicker(T("step.day"), selection: $day, in: earliest...Date.now, displayedComponents: .date)
                Section { Text(T("step.note")).font(Typo.text(14, .regular, .footnote)).foregroundStyle(Palette.muted) }
            }
            .navigationTitle(RegistrationFields.actionTitle(action))
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) { Button(T("common.cancel")) { dismiss() } }
                ToolbarItem(placement: .confirmationAction) {
                    Button(T("common.save")) {
                        StepDateSheet.apply(action, to: file, on: day.noon)
                        Haptics.success()
                        dismiss()
                    }
                    .accessibilityIdentifier("stepSave")
                }
            }
        }
        .presentationDetents([.medium, .large])
    }

    /// Führt den Schritt aus und hält den Wortlaut des Briefs fest.
    static func apply(_ action: CaseAction, to file: CaseFile, on day: Date) {
        switch action {
        case .markSent:
            file.letterText = LetterBuilder.full(file, now: day)
            file.markSent(day)
        case .markReminded:
            file.reminderText = LetterBuilder.full(file, reminder: true, now: day)
            file.markReminded(day)
        case .conciliation: file.markConciliation(day)
        case .rejected, .proceedingEnded: file.markRejected(day)
        case .markRegistered: file.markRegistered(day)
        case .letter, .remind, .paid, .conciliationLink, .conciliationAbroad, .openRegister: break
        }
    }
}

/// Eigene Angaben für den Brief: Name, Anschrift, IBAN, Mitreisende, dazu Buchung und Reise.
struct DetailsSheet: View {
    @Environment(\.dismiss) private var dismiss
    @Bindable var file: CaseFile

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
                    LabeledField(title: T("check.f.company"), text: $file.counterparty)
                    LabeledField(title: T(file.kind == .flight ? "check.f.number" : "check.f.train"), text: $file.reference)
                    LabeledField(title: T("letter.f.booking"), text: $file.bookingCode).textInputAutocapitalization(.characters)
                    LabeledField(title: T(file.kind == .flight ? "check.f.from" : "check.f.fromPlace"), text: $file.origin)
                    LabeledField(title: T(file.kind == .flight ? "check.f.to" : "check.f.toPlace"), text: $file.destination)
                    DatePicker(T("check.f.date"), selection: Binding(get: { file.travel ?? .now }, set: { file.travel = $0 }), in: ...Date.now, displayedComponents: .date)
                    if file.disruption == nil {
                        Picker(T("check.f.what"), selection: $file.disruptionRaw) {
                            Text(T("check.choose")).tag("")
                            ForEach(CheckInput.disruptions(for: file.kind == .rail ? .rail : file.kind == .bus ? .bus : .flight), id: \.self) {
                                Text(T("disruption.\($0.rawValue)")).tag($0.rawValue)
                            }
                        }
                    }
                }
            }
            .scrollDismissesKeyboard(.interactively)
            .navigationTitle(T("details.title"))
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .confirmationAction) { Button(T("common.done")) { dismiss() }.accessibilityIdentifier("detailsDone") }
            }
        }
    }
}
