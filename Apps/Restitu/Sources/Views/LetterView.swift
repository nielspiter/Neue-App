import SwiftUI
import SwiftData
import PhotoCore

enum LetterMode: String, Identifiable {
    case first, reminder
    /// Schon verschickter Wortlaut, nur zum Nachlesen.
    case sentFirst, sentReminder

    var id: String { rawValue }
    var isReminder: Bool { self == .reminder || self == .sentReminder }
    var isSent: Bool { self == .sentFirst || self == .sentReminder }
}

/// Der Brief als Blatt auf dem Schreibtisch. Unten steht nur „Teilen oder senden“; ob er abgeschickt ist, fragt die App erst
/// danach. Fehlt noch etwas, ist „Fehlende Angaben ergänzen“ der Knopf; Teilen und Kopieren gibt es erst ohne Lücken.
@MainActor
struct LetterView: View {
    @Environment(\.dismiss) private var dismiss
    @Environment(\.today) private var today
    @Bindable var file: CaseFile
    var mode: LetterMode = .first
    @State private var copied = false
    @State private var editing = false
    @State private var sharing = false
    /// Der Brief wurde geteilt oder kopiert: Erst jetzt lässt er sich als gesendet markieren.
    @State private var handedOver = false
    @State private var askAfterShare = false
    @State private var asking = false
    @State private var dating: CaseAction?

    private var gaps: [LetterBuilder.Gap] { mode.isSent ? [] : LetterBuilder.gaps(file) }
    private var step: CaseAction { mode.isReminder ? .markReminded : .markSent }

    private var parts: LetterBuilder.Parts? {
        mode.isSent ? LetterBuilder.sentParts(file, reminder: mode.isReminder) : LetterBuilder.parts(file, reminder: mode.isReminder, now: today)
    }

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
                if mode.isSent, let day = mode == .sentFirst ? file.sentAt : file.remindedAt {
                    Text(T("letter.sentOn", day.longDay)).font(Typo.text(15, .medium, .subheadline)).foregroundStyle(Palette.muted)
                        .padding(.horizontal, 8)
                }
                if !gaps.isEmpty { gapBlock }
                if let parts {
                    LetterSheet(parts: parts).textSelection(.enabled)
                } else {
                    // Älterer Wortlaut: genau so, wie er verschickt wurde.
                    Text(text).font(Typo.serif(17)).foregroundStyle(Palette.ink).lineSpacing(5)
                        .fixedSize(horizontal: false, vertical: true)
                        .frame(maxWidth: .infinity, alignment: .leading)
                        .padding(.horizontal, 24).padding(.vertical, 28)
                        .paperSheet()
                        .textSelection(.enabled)
                }
                if !mode.isSent { belowSheet }
            }
            .padding(.horizontal, 12)
            .padding(.top, 12)
            .padding(.bottom, 32)
        }
        .background(Palette.desk)
        .safeAreaInset(edge: .bottom) { if !mode.isSent { footer } }
        .navigationTitle(T(mode.isReminder ? "letter.title.reminder" : "letter.title"))
        .navigationBarTitleDisplayMode(.inline)
        .toolbarBackground(Palette.desk, for: .navigationBar)
        .toolbar {
            ToolbarItem(placement: .cancellationAction) { Button(T("common.close")) { dismiss() } }
            ToolbarItem(placement: .primaryAction) {
                if gaps.isEmpty {
                    Button(copied ? T("letter.copied") : T("letter.copy")) {
                        UIPasteboard.general.string = text
                        copied = true
                        handedOver = true
                    }
                    .accessibilityIdentifier("copyLetter")
                }
            }
        }
        .sheet(isPresented: $editing) { DetailsSheet(file: file) }
        .sheet(item: $dating, onDismiss: closeWhenDone) { a in StepDateSheet(file: file, action: a) }
        .sheet(isPresented: $sharing, onDismiss: { if askAfterShare { askAfterShare = false; asking = true } }) {
            ShareSheet(text: text) { completed in
                handedOver = handedOver || completed
                askAfterShare = completed
                sharing = false
            }
            .presentationDetents([.medium, .large])
        }
        .confirmationDialog(T("letter.sent.q"), isPresented: $asking, titleVisibility: .visible) {
            Button(T("letter.sent.today")) {
                StepDateSheet.apply(step, to: file, on: Date.now.noon)
                Haptics.success()
                closeWhenDone()
            }
            Button(T("letter.sent.other")) { dating = step }
            Button(T("letter.sent.no"), role: .cancel) {}
        } message: {
            Text(T("letter.sent.why", file.counterparty))
        }
    }

    private var gapBlock: some View {
        VStack(alignment: .leading, spacing: 4) {
            Text(T("letter.gaps")).font(Typo.text(16, .semibold, .callout)).foregroundStyle(Palette.ink)
            Text(gaps.map { T("letter.gap.\($0.rawValue)") }.joined(separator: ", "))
                .font(Typo.text(16, .regular, .body)).foregroundStyle(Palette.ink)
        }
        .fixedSize(horizontal: false, vertical: true)
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(.horizontal, 8)
        .accessibilityElement(children: .combine)
        .accessibilityIdentifier("letterGaps")
    }

    /// Alles, was nicht der Brief ist, steht darunter und rollt mit.
    private var belowSheet: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text(T("letter.hint")).font(Typo.text(15, .regular, .subheadline)).foregroundStyle(Palette.muted)
                .fixedSize(horizontal: false, vertical: true)
            if file.persons > 1 {
                Text(T("letter.hint.persons")).font(Typo.text(15, .regular, .subheadline)).foregroundStyle(Palette.muted)
                    .fixedSize(horizontal: false, vertical: true)
            }
            if gaps.isEmpty {
                TextLink(title: T("letter.edit")) { editing = true }
                    .accessibilityIdentifier("letterDetails")
                if handedOver {
                    TextLink(title: T(mode.isReminder ? "case.markReminded" : "case.markSent")) { dating = step }
                        .accessibilityIdentifier("markSent")
                }
            }
        }
        .padding(.horizontal, 8)
    }

    private var footer: some View {
        Group {
            if gaps.isEmpty {
                MainButton(title: T("letter.share")) { sharing = true }
                    .accessibilityIdentifier("shareLetter")
            } else {
                MainButton(title: T("letter.fill")) { editing = true }
                    .accessibilityIdentifier("fillGaps")
            }
        }
        .padding(.horizontal, 20).padding(.vertical, 10)
        .background(Palette.desk)
        // Das Blatt läuft über dem Knopf weich aus, statt mitten im Satz hart zu enden.
        .overlay(alignment: .top) {
            LinearGradient(colors: [Palette.desk.opacity(0), Palette.desk], startPoint: .top, endPoint: .bottom)
                .frame(height: 24).offset(y: -24).allowsHitTesting(false).accessibilityHidden(true)
        }
    }

    /// Nach „gesendet“ ist der Brief erledigt: zurück zur Akte.
    private func closeWhenDone() {
        let done: Deadlines.Stage = mode.isReminder ? .waitingSecond : .waitingFirst
        if file.stage == done { dismiss() }
    }
}

/// Das Teilen-Blatt von iOS. Anders als `ShareLink` meldet es, ob wirklich geteilt oder abgebrochen wurde.
private struct ShareSheet: UIViewControllerRepresentable {
    let text: String
    let onDone: (Bool) -> Void

    func makeUIViewController(context: Context) -> UIActivityViewController {
        let controller = UIActivityViewController(activityItems: [text], applicationActivities: nil)
        controller.completionWithItemsHandler = { _, completed, _, _ in onDone(completed) }
        return controller
    }

    func updateUIViewController(_ controller: UIActivityViewController, context: Context) {}
}
