import SwiftUI
import SwiftData
import PhotoCore

/// „Fall“ (Platz 1 = V2 „Fristfaden über dem eigenen Anschreiben“): oben die Fristlinie, darunter der nächste Schritt,
/// der Brief als eigener Vollbildschirm (Auflage 2).
struct CaseDetailView: View {
    @Environment(\.dismiss) private var dismiss
    @Environment(\.modelContext) private var context
    @Bindable var file: CaseFile
    @State private var showLetter = false
    @State private var reminderLetter = false
    @State private var paying = false
    @State private var confirmDelete = false

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 20) {
                VStack(alignment: .leading, spacing: 6) {
                    Text(file.counterparty).font(Typo.head(28)).foregroundStyle(Palette.ink)
                    Text(subtitle).font(Typo.text(15, .regular, .subheadline)).foregroundStyle(Palette.muted)
                }
                if file.kind != .proceeding { DeadlineThread(file: file) }
                nextStep
                if file.claimAmount > 0 { amountBlock }
                if !file.reasonKeys.isEmpty { reasons }
                if let lim = file.limitation, file.isOpen {
                    Text(T("case.limitation", lim.formatted(.dateTime.day().month(.wide).year().locale(AppLang.locale))))
                        .font(Typo.text(13, .regular, .footnote)).foregroundStyle(Palette.muted)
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

    /// Ein Satz + ein Hauptknopf + Textlink – je nach Stand.
    @ViewBuilder private var nextStep: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text(stepText).font(Typo.text(20, .regular, .title3)).foregroundStyle(Palette.ink)
                .fixedSize(horizontal: false, vertical: true)
            switch file.stage {
            case .draft:
                MainButton(title: T(file.kind == .proceeding ? "case.prepare.proceeding" : "case.letter")) {
                    reminderLetter = false; showLetter = true
                }
                .accessibilityIdentifier("openLetter")
                TextLink(title: T("case.markSent")) { file.markSent(); Haptics.success() }
            case .waitingFirst:
                if overdue {
                    MainButton(title: T("deadlines.remind")) { reminderLetter = true; showLetter = true }
                    TextLink(title: T("case.markReminded")) { file.markReminded() }
                } else {
                    MainButton(title: T("deadlines.paid")) { paying = true }
                    TextLink(title: T("case.rejected")) { file.markRejected() }
                }
            case .waitingSecond:
                if overdue {
                    MainButton(title: T("case.conciliation")) { file.markConciliation() }
                    Link(T("case.soep"), destination: URL(string: "https://schlichtung-reise-und-verkehr.de")!)
                        .font(Typo.text(16, .semibold, .callout)).foregroundStyle(Palette.accent)
                } else {
                    MainButton(title: T("deadlines.paid")) { paying = true }
                    TextLink(title: T("case.rejected")) { file.markRejected() }
                }
            case .conciliation:
                MainButton(title: T("deadlines.paid")) { paying = true }
                Link(T("case.soep"), destination: URL(string: "https://schlichtung-reise-und-verkehr.de")!)
                    .font(Typo.text(16, .semibold, .callout)).foregroundStyle(Palette.accent)
            case .rejected:
                MainButton(title: T("case.conciliation")) { file.markConciliation() }
            case .paid:
                EmptyView()
            }
        }
    }

    private var overdue: Bool { (file.activeDeadline.map { Deadlines.daysLeft(until: $0) } ?? 0) < 0 }

    private var stepText: String {
        switch file.stage {
        case .draft: return T(file.kind == .proceeding ? "case.step.draft.proceeding" : "case.step.draft")
        case .waitingFirst, .waitingSecond:
            guard let d = file.activeDeadline else { return "" }
            let left = Deadlines.daysLeft(until: d)
            return left < 0 ? T("case.step.overdue", file.counterparty) : T("case.step.waiting", file.counterparty, d.shortDay)
        case .conciliation: return T("case.step.conciliation")
        case .rejected: return T("case.step.rejected")
        case .paid: return T("case.step.paid", file.paidAmount.money())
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
