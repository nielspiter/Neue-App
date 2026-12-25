import SwiftUI
import SwiftData
import PhotoCore

/// „Fall“ (Platz 1 = V2 „Fristfaden über dem eigenen Anschreiben“): oben die Fristlinie, darunter der nächste Schritt,
/// der Brief als eigener Vollbildschirm (Auflage 2).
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
            VStack(alignment: .leading, spacing: 20) {
                VStack(alignment: .leading, spacing: 6) {
                    Text(file.counterparty).font(Typo.head(28)).foregroundStyle(Palette.ink)
                    Text(subtitle).font(Typo.text(15, .regular, .subheadline)).foregroundStyle(Palette.muted)
                }
                if file.kind == .proceeding {
                    RegistrationBody(file: file, paying: $paying)
                } else {
                    if [.draft, .waitingFirst, .waitingSecond].contains(file.stage) {
                        TurnLine(party: file.counterparty, yours: TurnLine.isYours(file, now: today))
                    }
                    if let band = Fristband(file: file, now: today) { band }
                    nextStep
                    if remindersOff, file.activeDeadline != nil { remindersHint }
                    if file.claimAmount > 0 { amountBlock }
                    if !file.reasonKeys.isEmpty { reasons }
                    if let limit = file.limit(), file.stage != .paid { limitBlock(limit) }
                    ownDetails
                }
                if file.previousStage != nil {
                    TextLink(title: T(file.isOpen ? "case.stepBack" : "case.reopen")) { confirmBack = true }
                        .accessibilityIdentifier("stepBack")
                }
                Button(role: .destructive) { confirmDelete = true } label: {
                    Text(T("case.delete")).font(Typo.text(15, .regular, .callout))
                }
                .padding(.top, 12)
            }
            .padding(20)
        }
        .background(Palette.paper)
        .toolbar { ToolbarItem(placement: .cancellationAction) { Button(T("common.close")) { dismiss() } } }
        .fullScreenCover(item: $letter) { mode in NavigationStack { LetterView(file: file, mode: mode) } }
        .sheet(isPresented: $editingDetails) { DetailsSheet(file: file) }
        .sheet(item: $dating) { a in StepDateSheet(file: file, action: a) }
        .confirmationDialog(T("case.stepBack.q"), isPresented: $confirmBack, titleVisibility: .visible) {
            Button(T(file.isOpen ? "case.stepBack" : "case.reopen")) { file.stepBack() }
        }
        .sheet(isPresented: $paying) { PaidSheet(file: file) }
        .onAppear {
            // Nur für automatische Bildschirmfotos (`-shotLetter YES`): Brief direkt zeigen.
            if UserDefaults.standard.bool(forKey: "shotLetter"), file.kind != .proceeding { letter = .first }
        }
        .task { if file.activeDeadline != nil { remindersOff = await SentFlow.remindersBlocked() } }
        // Erstes „Als gesendet“ (hier oder im Brief): Erlaubnis für Mitteilungen erfragen und die Erinnerung planen.
        .onChange(of: file.stageRaw) { _, raw in
            guard raw == Deadlines.Stage.waitingFirst.rawValue || raw == Deadlines.Stage.waitingSecond.rawValue else { return }
            let list = cases
            Task { remindersOff = await SentFlow.afterSent(cases: list) }
        }
        .confirmationDialog(T("case.delete.q"), isPresented: $confirmDelete, titleVisibility: .visible) {
            Button(T("case.delete"), role: .destructive) {
                context.delete(file)
                try? context.save()
                dismiss()
            }
        }
    }

    private var subtitle: String {
        var parts: [String] = [file.reference]
        if !file.origin.isEmpty { parts.append([file.origin, file.via, file.destination].filter { !$0.isEmpty }.joined(separator: " → ")) }
        if let d = file.travel { parts.append(d.formatted(.dateTime.day().month(.abbreviated).year().locale(AppLang.locale))) }
        return parts.filter { !$0.isEmpty }.joined(separator: " · ")
    }

    /// Ein Satz + ein Hauptknopf + Textlinks – je nach Stand (CaseFlow.actions). Auch nach Fristende bleiben
    /// „Geld ist da“ und „abgelehnt“ erreichbar (Sammelklagen-P5).
    @ViewBuilder private var nextStep: some View {
        let actions = CaseFlow.actions(file, now: today)
        // Bei der Schlichtung zählt zuerst die Seite der Stelle, dann das Bestätigen des Antrags.
        let link = actions.first { $0 == .conciliationLink || $0 == .conciliationAbroad }
        let main = file.stage == .conciliation ? actions.first : (link ?? actions.first)
        VStack(alignment: .leading, spacing: 12) {
            Text(stepText).font(Typo.text(20, .regular, .title3)).foregroundStyle(Palette.ink)
                .fixedSize(horizontal: false, vertical: true)
            if let main {
                MainButton(title: RegistrationFields.actionTitle(main)) { perform(main) }
                    .accessibilityIdentifier(main == .letter ? "openLetter" : "main.\(main.rawValue)")
            }
            ForEach(actions.filter { $0 != main }, id: \.self) { a in
                TextLink(title: RegistrationFields.actionTitle(a)) { perform(a) }
                    .accessibilityIdentifier("action.\(a.rawValue)")
            }
            if file.stage != .draft {
                if !file.letterText.isEmpty { TextLink(title: T("case.sentLetter")) { letter = .sentFirst } }
                if !file.reminderText.isEmpty { TextLink(title: T("case.sentReminder")) { letter = .sentReminder } }
            }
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
            Text(T(over ? "case.limit.over" : "case.limit")).font(Typo.text(13, .medium, .footnote))
                .foregroundStyle(over ? Palette.bad : Palette.muted)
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
                Text(T("details.title")).font(Typo.text(13, .medium, .footnote)).foregroundStyle(Palette.muted)
                Spacer()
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

    private var amountBlock: some View {
        VStack(alignment: .leading, spacing: 4) {
            Text(T(file.stage == .paid ? "case.amount.paid" : "case.amount")).font(Typo.text(13, .medium, .footnote)).foregroundStyle(Palette.muted)
            Text(file.stage == .paid ? file.paidAmount.money() : file.claimAmount.money())
                .font(Typo.value(40, .largeTitle)).lineLimit(1).minimumScaleFactor(0.6)
                .foregroundStyle(file.stage == .paid ? Palette.paid : Palette.ink)
            if file.kind == .flight, file.persons > 1, file.stage != .paid {
                Text(T("case.amount.persons", file.persons, file.amountHigh.money())).font(Typo.text(15, .regular, .subheadline)).foregroundStyle(Palette.muted)
            }
        }
    }

    private var reasons: some View {
        VStack(alignment: .leading, spacing: 0) {
            Text(T("case.why")).font(Typo.text(13, .medium, .footnote)).foregroundStyle(Palette.muted)
            ForEach(Array(file.reasonKeys.enumerated()), id: \.element) { i, k in ReasonRow(key: k, divider: i > 0) }
            if !file.sourceKey.isEmpty {
                Text(T(file.sourceKey)).font(Typo.text(13, .regular, .footnote)).foregroundStyle(Palette.muted)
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

    var body: some View {
        let actions = CaseFlow.actions(file)
        VStack(alignment: .leading, spacing: 18) {
            if file.stage == .draft, let p = proceeding, p.registrationUntil != nil { RegistrationDeadline(proceeding: p) }
            Text(RegistrationFields.stepText(file, proceeding, now: today)).font(Typo.text(20, .regular, .title3)).foregroundStyle(Palette.ink)
                .fixedSize(horizontal: false, vertical: true)
                .accessibilityIdentifier("registrationStep")
            if let main = actions.first {
                MainButton(title: RegistrationFields.actionTitle(main)) { perform(main) }
                    .accessibilityIdentifier("main.\(main.rawValue)")
            }
            ForEach(Array(actions.dropFirst()), id: \.self) { a in
                TextLink(title: RegistrationFields.actionTitle(a)) { perform(a) }
                    .accessibilityIdentifier("action.\(a.rawValue)")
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
                Text(T("reg.title")).font(Typo.text(14, .medium, .footnote)).foregroundStyle(Palette.muted)
                Spacer()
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

enum LetterMode: String, Identifiable {
    case first, reminder
    /// Schon verschickter Wortlaut, nur zum Nachlesen.
    case sentFirst, sentReminder

    var id: String { rawValue }
    var isReminder: Bool { self == .reminder || self == .sentReminder }
    var isSent: Bool { self == .sentFirst || self == .sentReminder }
}

/// Der Brief als Vollbildschirm: Felder fein unterstrichen, großer Zeilenabstand; Kopieren oder Teilen, dann „gesendet“.
/// Fehlt noch etwas, ist „Fehlende Angaben ergänzen“ der Hauptknopf; Teilen und Kopieren gibt es erst ohne Lücken.
struct LetterView: View {
    @Environment(\.dismiss) private var dismiss
    @Environment(\.today) private var today
    @Bindable var file: CaseFile
    var mode: LetterMode = .first
    @State private var copied = false
    @State private var editing = false
    @State private var dating: CaseAction?

    private var gaps: [LetterBuilder.Gap] { mode.isSent ? [] : LetterBuilder.gaps(file) }

    private var text: String {
        switch mode {
        case .sentFirst: return file.letterText
        case .sentReminder: return file.reminderText
        case .first, .reminder: return LetterBuilder.full(file, reminder: mode.isReminder, now: today)
        }
    }

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 18) {
                if !gaps.isEmpty { gapBlock }
                if mode.isSent {
                    if let day = mode == .sentFirst ? file.sentAt : file.remindedAt {
                        Text(T("letter.sentOn", day.longDay)).font(Typo.text(14, .medium, .footnote)).foregroundStyle(Palette.muted)
                    }
                    letterText(text)
                } else {
                    Text(LetterBuilder.subject(file)).font(Typo.text(18, .semibold, .headline)).foregroundStyle(Palette.ink)
                        .fixedSize(horizontal: false, vertical: true)
                    VStack(spacing: 10) {
                        ForEach(LetterBuilder.fields(file), id: \.label) { f in PairRow(label: f.label, value: f.value) }
                    }
                    letterText(LetterBuilder.body(file, reminder: mode.isReminder, now: today))
                    Text(T("letter.hint")).font(Typo.text(13, .regular, .footnote)).foregroundStyle(Palette.muted)
                    if file.persons > 1 {
                        Text(T("letter.hint.persons")).font(Typo.text(13, .regular, .footnote)).foregroundStyle(Palette.muted)
                    }
                }
            }
            .padding(24)
        }
        .background(Palette.paper)
        .safeAreaInset(edge: .bottom) { if !mode.isSent { buttons } }
        .navigationTitle(T(mode.isReminder ? "letter.title.reminder" : "letter.title"))
        .navigationBarTitleDisplayMode(.inline)
        .toolbar {
            ToolbarItem(placement: .cancellationAction) { Button(T("common.close")) { dismiss() } }
            ToolbarItem(placement: .primaryAction) {
                if gaps.isEmpty {
                    Button(copied ? T("letter.copied") : T("letter.copy")) {
                        UIPasteboard.general.string = text
                        copied = true
                    }
                }
            }
        }
        .sheet(isPresented: $editing) { DetailsSheet(file: file) }
        .sheet(item: $dating, onDismiss: closeWhenDone) { a in StepDateSheet(file: file, action: a) }
    }

    private func letterText(_ value: String) -> some View {
        Text(value)
            .font(Typo.text(17, .regular, .body)).foregroundStyle(Palette.ink)
            .lineSpacing(7)
            .textSelection(.enabled)
            .fixedSize(horizontal: false, vertical: true)
    }

    private var gapBlock: some View {
        VStack(alignment: .leading, spacing: 6) {
            Text(T("letter.gaps")).font(Typo.text(16, .semibold, .callout)).foregroundStyle(Palette.ink)
            Text(gaps.map { T("letter.gap.\($0.rawValue)") }.joined(separator: ", "))
                .font(Typo.text(16, .regular, .body)).foregroundStyle(Palette.ink)
        }
        .fixedSize(horizontal: false, vertical: true)
        .padding(16)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(Palette.tint, in: RoundedRectangle(cornerRadius: 16, style: .continuous))
        .accessibilityIdentifier("letterGaps")
    }

    private var buttons: some View {
        VStack(spacing: 4) {
            if gaps.isEmpty {
                ShareLink(item: text) {
                    Text(T("letter.share")).font(Typo.text(17, .semibold, .headline)).foregroundStyle(Palette.onAccent)
                        .multilineTextAlignment(.center)
                        .padding(.horizontal, 20).padding(.vertical, 10)
                        .frame(maxWidth: .infinity, minHeight: 54).background(Palette.accent, in: Capsule())
                }
                TextLink(title: T("details.title")) { editing = true }
                TextLink(title: T(mode.isReminder ? "case.markReminded" : "case.markSent")) { dating = mode.isReminder ? .markReminded : .markSent }
                    .accessibilityIdentifier("markSent")
            } else {
                MainButton(title: T("letter.fill")) { editing = true }
                    .accessibilityIdentifier("fillGaps")
            }
        }
        .padding(.horizontal, 20).padding(.top, 8)
        .background(Palette.paper)
        // Der Brief läuft über dem Knopf weich aus, statt mitten im Satz hart zu enden.
        .overlay(alignment: .top) {
            LinearGradient(colors: [Palette.paper.opacity(0), Palette.paper], startPoint: .top, endPoint: .bottom)
                .frame(height: 24).offset(y: -24).allowsHitTesting(false).accessibilityHidden(true)
        }
    }

    /// Nach „gesendet“ ist der Brief erledigt: zurück zur Akte.
    private func closeWhenDone() {
        let done: Deadlines.Stage = mode.isReminder ? .waitingSecond : .waitingFirst
        if file.stage == done { dismiss() }
    }
}
