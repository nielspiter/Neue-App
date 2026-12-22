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
    @State private var showLetter = false
    @State private var reminderLetter = false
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
                    if file.activeDeadline != nil { BallLine(file: file) }
                    nextStep
                    if remindersOff, file.activeDeadline != nil { remindersHint }
                    if file.claimAmount > 0 { amountBlock }
                    if !file.reasonKeys.isEmpty { reasons }
                    if let lim = file.limitation, file.isOpen {
                        Text(T("case.limitation", lim.formatted(.dateTime.day().month(.wide).year().locale(AppLang.locale))))
                            .font(Typo.text(13, .regular, .footnote)).foregroundStyle(Palette.muted)
                    }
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
        .fullScreenCover(isPresented: $showLetter) { NavigationStack { LetterView(file: file, reminder: reminderLetter) } }
        .sheet(isPresented: $paying) { PaidSheet(file: file) }
        .onAppear {
            // Nur für automatische Bildschirmfotos (`-shotLetter YES`): Brief direkt zeigen.
            if UserDefaults.standard.bool(forKey: "shotLetter"), file.kind != .proceeding { showLetter = true }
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
        if !file.origin.isEmpty { parts.append("\(file.origin) → \(file.destination)") }
        if let d = file.travelDate { parts.append(d.formatted(.dateTime.day().month(.abbreviated).year().locale(AppLang.locale))) }
        return parts.filter { !$0.isEmpty }.joined(separator: " · ")
    }

    /// Ein Satz + ein Hauptknopf + Textlinks – je nach Stand (CaseFlow.actions). Auch nach Fristende bleiben
    /// „Geld ist da“ und „abgelehnt“ erreichbar (Sammelklagen-P5).
    @ViewBuilder private var nextStep: some View {
        let actions = CaseFlow.actions(file)
        VStack(alignment: .leading, spacing: 12) {
            Text(stepText).font(Typo.text(20, .regular, .title3)).foregroundStyle(Palette.ink)
                .fixedSize(horizontal: false, vertical: true)
            if let main = actions.first {
                MainButton(title: RegistrationFields.actionTitle(main)) { perform(main) }
                    .accessibilityIdentifier(main == .letter ? "openLetter" : "main.\(main.rawValue)")
            }
            ForEach(Array(actions.dropFirst()), id: \.self) { a in
                if a == .conciliationLink {
                    Link(RegistrationFields.actionTitle(a), destination: URL(string: "https://schlichtung-reise-und-verkehr.de")!)
                        .font(Typo.text(16, .semibold, .callout)).foregroundStyle(Palette.accent)
                        .frame(maxWidth: .infinity, minHeight: 44)
                } else {
                    TextLink(title: RegistrationFields.actionTitle(a)) { perform(a) }
                        .accessibilityIdentifier("action.\(a.rawValue)")
                }
            }
        }
    }

    private func perform(_ a: CaseAction) {
        switch a {
        case .letter: reminderLetter = false; showLetter = true
        case .markSent: file.markSent(); Haptics.success()
        case .remind: reminderLetter = true; showLetter = true
        case .markReminded: file.markReminded()
        case .paid: paying = true
        case .rejected, .proceedingEnded: file.markRejected()
        case .conciliation: file.markConciliation()
        case .conciliationLink, .openRegister, .markRegistered: break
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
        case .draft: return T("case.step.draft")
        case .waitingFirst, .waitingSecond:
            guard let d = file.activeDeadline else { return "" }
            let left = Deadlines.daysLeft(until: d)
            return left < 0 ? T("case.step.overdue", file.counterparty) : T("case.step.waiting", file.counterparty, d.shortDay)
        case .conciliation: return T("case.step.conciliation")
        case .rejected: return T("case.step.rejected")
        case .paid: return T("case.step.paid", file.paidAmount.money())
        case .registered: return RegistrationFields.stepText(file)
        }
    }

    private var amountBlock: some View {
        VStack(alignment: .leading, spacing: 4) {
            Text(T(file.stage == .paid ? "case.amount.paid" : "case.amount")).font(Typo.text(13, .medium, .footnote)).foregroundStyle(Palette.muted)
            Text(file.stage == .paid ? file.paidAmount.money() : file.claimAmount.money())
                .font(Typo.value(40, .largeTitle))
                .foregroundStyle(file.stage == .paid ? Palette.paid : Palette.ink)
        }
    }

    private var reasons: some View {
        VStack(alignment: .leading, spacing: 6) {
            Text(T("case.why")).font(Typo.text(13, .medium, .footnote)).foregroundStyle(Palette.muted)
            ForEach(file.reasonKeys, id: \.self) { k in
                Text("– " + T(k)).font(Typo.text(15, .regular, .subheadline)).foregroundStyle(Palette.ink)
                    .fixedSize(horizontal: false, vertical: true)
            }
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

    private var proceeding: Proceeding? { catalog.proceeding(id: file.proceedingID) }

    var body: some View {
        let actions = CaseFlow.actions(file)
        VStack(alignment: .leading, spacing: 18) {
            Text(RegistrationFields.stepText(file)).font(Typo.text(20, .regular, .title3)).foregroundStyle(Palette.ink)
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
    }

    private func perform(_ a: CaseAction) {
        switch a {
        case .openRegister: UIApplication.shared.open(proceeding?.registerLink ?? ProceedingCatalog.registerURL)
        case .markRegistered: file.markRegistered(); Haptics.success()
        case .paid: paying = true
        case .proceedingEnded, .rejected: file.markRejected()
        default: break
        }
    }

    /// Eigene Angaben zum Eintippen, Angaben zum Verfahren zum Kopieren.
    private var fieldsBlock: some View {
        let fields = RegistrationFields.fields(file, proceeding)
        return VStack(alignment: .leading, spacing: 0) {
            HStack {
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

/// Der Brief als Vollbildschirm: Felder fein unterstrichen, großer Zeilenabstand; Kopieren oder Teilen, dann „gesendet“.
struct LetterView: View {
    @Environment(\.dismiss) private var dismiss
    @Bindable var file: CaseFile
    var reminder = false
    @State private var copied = false

    private var text: String { LetterBuilder.full(file, reminder: reminder) }

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 18) {
                Text(LetterBuilder.subject(file)).font(Typo.text(18, .semibold, .headline)).foregroundStyle(Palette.ink)
                ForEach(LetterBuilder.fields(file), id: \.label) { f in
                    HStack(alignment: .firstTextBaseline) {
                        Text(f.label).font(Typo.text(14, .regular, .footnote)).foregroundStyle(Palette.muted)
                        Spacer()
                        Text(f.value).font(Typo.text(16, .medium, .body)).foregroundStyle(Palette.ink)
                            .underline(true, color: Palette.accent.opacity(0.6))
                    }
                }
                Text(LetterBuilder.body(file, reminder: reminder))
                    .font(Typo.text(17, .regular, .body)).foregroundStyle(Palette.ink)
                    .lineSpacing(7)
                    .textSelection(.enabled)
                Text(T("letter.hint")).font(Typo.text(13, .regular, .footnote)).foregroundStyle(Palette.muted)
            }
            .padding(24)
        }
        .background(Palette.paper)
        .safeAreaInset(edge: .bottom) {
            VStack(spacing: 4) {
                ShareLink(item: text) {
                    Text(T("letter.share")).font(Typo.text(17, .semibold, .headline)).foregroundStyle(Palette.onAccent)
                        .frame(maxWidth: .infinity, minHeight: 54).background(Palette.accent, in: Capsule())
                }
                TextLink(title: T(reminder ? "case.markReminded" : "case.markSent")) {
                    if reminder { file.markReminded() } else { file.markSent() }
                    Haptics.success()
                    dismiss()
                }
                .accessibilityIdentifier("markSent")
            }
            .padding(.horizontal, 20).padding(.top, 8)
            .background(Palette.paper)
        }
        .navigationTitle(T(reminder ? "letter.title.reminder" : "letter.title"))
        .navigationBarTitleDisplayMode(.inline)
        .toolbar {
            ToolbarItem(placement: .cancellationAction) { Button(T("common.close")) { dismiss() } }
            ToolbarItem(placement: .primaryAction) {
                Button(copied ? T("letter.copied") : T("letter.copy")) {
                    UIPasteboard.general.string = text
                    copied = true
                }
            }
        }
    }
}
