import SwiftUI
import SwiftData
import PhotoCore

/// „Akte“: Name, die Kehre mit dem Betrag und dem Stand, dann die eine Frage („Hat … geantwortet?“) oder der nächste Schritt.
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
    @Environment(\.dynamicTypeSize) private var typeSize
    @State private var paying = false
    @State private var showsOther = false
    @State private var confirmDelete = false
    /// Mitteilungen abgelehnt: kurzer Hinweis, dass keine Erinnerung kommt (Sammelklagen-P3).
    @State private var remindersOff = false

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 24) {
                VStack(alignment: .leading, spacing: 4) {
                    Text(file.kind == .proceeding ? file.listTitle : file.counterparty)
                        .font(Typo.sentence(29, .semibold)).sentenceStyle()
                        .accessibilityAddTraits(.isHeader)
                    Text(subtitle).font(Typo.text(15, .regular, .subheadline)).foregroundStyle(Palette.muted)
                        .fixedSize(horizontal: false, vertical: true)
                }
                if file.kind == .proceeding {
                    RegistrationBody(file: file, paying: $paying)
                } else {
                    lane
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
        .sheet(isPresented: $showsOther) { OtherAnswerSheet(file: file) }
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
        if let d = file.travel { parts.append(d.dayMonthYear) }
        return parts.filter { !$0.isEmpty }.joined(separator: " · ")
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
                    // Ohne laufende Frist sagt die Kehre nicht, wer am Zug ist.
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
                            Text(T("deadlines.answered", file.counterparty)).font(Typo.question).foregroundStyle(Palette.ink)
                                .fixedSize(horizontal: false, vertical: true)
                        }
                        AnswerPair(choices: answers.map { a in
                            AnswerPair.Choice(title: RegistrationFields.actionTitle(a), id: (a == main ? "main." : "action.") + a.rawValue) { perform(a) }
                        })
                        if answers.count > 1 {
                            TextLink(title: T("other.title")) { showsOther = true }
                                .accessibilityIdentifier("otherAnswer")
                        }
                    }
                    .padding(.top, showsOnlyQuestion ? 0 : 6)
                }
            }
        }
    }

    /// Die Frist läuft noch: Kehre und Frage sagen alles, ein Satz dazu wäre doppelt. Am letzten Tag steht er wieder da.
    private var showsOnlyQuestion: Bool {
        guard let d = file.activeDeadline else { return false }
        return Deadlines.daysLeft(until: d, now: today) > 0
    }

    // MARK: Kehre

    /// Laufende Frist in Tagen; sonst der Stand: offen (Entwurf), bei der Schlichtung, abgelehnt oder ausgezahlt.
    @ViewBuilder private var lane: some View {
        let big = typeSize.isAccessibilitySize
        VStack(alignment: .leading, spacing: 4) {
            if let span = DeadlineSpan(file: file, now: today) {
                DeadlineLane(span: span, metrics: .file, trailing: T(span.overdue ? "turn.a11y.you" : "turn.a11y.party", file.counterparty).withoutPeriod,
                             keepsInner: true) {
                    amountLine
                    if !big { stateLine }
                }
            } else {
                let m = big ? LaneMetrics.largeAmount : .file
                ZStack(alignment: .topLeading) {
                    GeometryReader { geo in stageLane(m, half: Double(m.half(geo.size.width))) }
                    LaneInner(metrics: m) {
                        amountLine
                        if !big { stateLine }
                    }
                }
                .frame(height: m.height)
            }
            if big { stateLine }
        }
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(laneLabel)
        .accessibilityIdentifier("caseLane")
    }

    @ViewBuilder private func stageLane(_ m: LaneMetrics, half: Double) -> some View {
        switch file.stage {
        case .paid: ReturnLane(metrics: m, value: 1, color: Palette.paid, head: Palette.paid)
        case .rejected: ReturnLane(metrics: m, value: half, color: Palette.muted)
        case .conciliation: ReturnLane(metrics: m, value: 1, head: Palette.accent)
        default: ReturnLane(metrics: m, value: 0)
        }
    }

    private var amountLine: some View { BigNumber(text: shownAmount.money(), size: 52) }

    @ViewBuilder private var stateLine: some View {
        Text(stateText).font(Typo.text(15, .semibold, .subheadline)).foregroundStyle(file.activeDeadline == nil ? Palette.muted : Palette.accent)
            .fixedSize(horizontal: false, vertical: true)
        if file.kind == .flight, file.persons > 1, file.stage != .paid {
            Text(T("case.amount.persons", file.persons, file.amountHigh.money())).font(Typo.text(15, .regular, .subheadline)).foregroundStyle(Palette.muted)
                .fixedSize(horizontal: false, vertical: true)
        }
    }

    /// „noch 4 Tage“ oder der Stand der Akte.
    private var stateText: String {
        guard let d = file.activeDeadline else { return CaseStatus.text(file, now: today) }
        let left = Deadlines.daysLeft(until: d, now: today)
        if left < 0 { return T("stage.overdue") }
        if left == 0 { return T("proc.lastDay") }
        return T("case.left", left == 1 ? T("deadlines.day1") : T("deadlines.days", left))
    }

    private var laneLabel: String {
        var parts = [T(file.stage == .paid ? "case.amount.paid" : "case.amount") + ": " + shownAmount.money()]
        if file.kind == .flight, file.persons > 1, file.stage != .paid { parts.append(T("case.amount.persons", file.persons, file.amountHigh.money())) }
        parts.append(DeadlineSpan(file: file, now: today)?.a11y ?? stateText)
        return parts.joined(separator: ". ")
    }

    private var shownAmount: Double { file.stage == .paid ? file.paidAmount : file.claimAmount }

    // MARK: Zeilen

    private var rows: some View {
        VStack(alignment: .leading, spacing: 0) {
            Hairline()
            if file.stage != .draft, !file.letterText.isEmpty { letterRow(.sentFirst, "case.yourLetter", file.sentAt) }
            if file.stage != .draft, !file.reminderText.isEmpty { letterRow(.sentReminder, "letter.title.reminder", file.remindedAt) }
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
            if let limit = file.limit(), file.stage != .paid {
                NavigationLink { LimitPage(limit: limit) } label: { LimitPage.row(limit, now: today) }
                    .buttonStyle(.plain)
                    .accessibilityIdentifier("caseLimit")
                Hairline()
            }
        }
    }

    @ViewBuilder private func letterRow(_ mode: LetterMode, _ key: String, _ day: Date?) -> some View {
        Button { letter = mode } label: { LinkRow(title: T(key), value: day?.dayMonthYear ?? "") }
            .buttonStyle(.plain)
            .accessibilityIdentifier(mode.rawValue)
        Hairline()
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
                if ClaimLane.fits(p, now: today) { ClaimLane(proceeding: p, isSmall: true) } else { RegistrationDeadline(proceeding: p) }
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
                AnswerPair(choices: answers.map { a in
                    AnswerPair.Choice(title: RegistrationFields.actionTitle(a), id: "action." + a.rawValue) { perform(a) }
                })
            }
            if file.isOpen { fieldsBlock }
            if proceeding == nil, !file.proceedingID.isEmpty {
                Text(T("reg.unknown")).font(Typo.text(15, .regular, .subheadline)).foregroundStyle(Palette.muted)
                    .fixedSize(horizontal: false, vertical: true)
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
                        onSave()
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
