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

/// Der Brief als weißes Dokument, darüber sein Stand. Unten steht nur „Teilen oder senden“; danach fragt die App, ob der Brief
/// gesendet ist. Erst diese Antwort startet die Frist, nie das Teilen selbst. Fehlt noch etwas, ist „Fehlende Angaben ergänzen“
/// der Knopf; Teilen und Kopieren gibt es erst ohne Lücken.
@MainActor
struct LetterView: View {
    @Environment(\.dismiss) private var dismiss
    @Environment(\.today) private var today
    @Bindable var file: CaseFile
    var mode: LetterMode = .first
    @Environment(\.scenePhase) private var scenePhase
    @Environment(\.dynamicTypeSize) private var typeSize
    @State private var copied = false
    @State private var editing = false
    @State private var sharing = false
    /// Der Brief wurde geteilt oder kopiert: Erst jetzt lässt er sich als gesendet markieren.
    @State private var handedOver = false
    @State private var askAfterShare = false
    /// Kopiert und noch nicht gefragt: Die Frage kommt, sobald man aus der anderen App zurück ist.
    @State private var askOnReturn = false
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
            VStack(alignment: .leading, spacing: 16) {
                status
                if !gaps.isEmpty { gapBlock }
                Group {
                    if let parts {
                        LetterPage(parts: parts)
                    } else {
                        // Älterer Wortlaut: genau so, wie er verschickt wurde.
                        Text(text).font(Typo.text(15)).foregroundStyle(Palette.ink).lineSpacing(3)
                            .fixedSize(horizontal: false, vertical: true)
                    }
                }
                .frame(maxWidth: .infinity, alignment: .leading)
                .padding(20)
                .background(Palette.paper)
                .overlay(Rectangle().strokeBorder(Palette.line, lineWidth: 1))
                .textSelection(.enabled)
                .accessibilityIdentifier("letterPage")
                if !mode.isSent {
                    belowSheet
                    if typeSize.isAccessibilitySize { footer }
                }
            }
            .padding(.horizontal, 20)
            .padding(.top, 16)
            .padding(.bottom, 32)
        }
        .background(Palette.card)
        .fixedFooter(shown: !mode.isSent && !typeSize.isAccessibilitySize, color: Palette.card) { footer }
        .navigationTitle(T(mode.isReminder ? "letter.title.reminder" : "letter.title"))
        .navigationBarTitleDisplayMode(.inline)
        .toolbarBackground(Palette.card, for: .navigationBar)
        .toolbar {
            ToolbarItem(placement: .cancellationAction) { CloseButton { dismiss() } }
            ToolbarItem(placement: .primaryAction) {
                if gaps.isEmpty {
                    Button {
                        UIPasteboard.general.string = text
                        copied = true
                        handedOver = true
                        askOnReturn = !mode.isSent
                        Haptics.tick()
                    } label: { Image(systemName: copied ? "checkmark" : "doc.on.doc") }
                    .accessibilityLabel(copied ? T("letter.copied") : T("letter.copy"))
                    .accessibilityIdentifier("copyLetter")
                }
            }
        }
        .sheet(isPresented: $editing) { DetailsSheet(file: file) }
        .sheet(item: $dating, onDismiss: closeWhenDone) { a in StepDateSheet(file: file, action: a) }
        .sheet(isPresented: $sharing, onDismiss: { if askAfterShare { askAfterShare = false; asking = true } }) {
            ShareSheet(text: text) { completed in
                handedOver = handedOver || completed
                askAfterShare = completed && !mode.isSent
                sharing = false
            }
            .presentationDetents([.medium, .large])
        }
        .onChange(of: scenePhase) { _, phase in
            guard phase == .active, askOnReturn, !sharing, !editing, dating == nil else { return }
            askOnReturn = false
            asking = true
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

    /// Stand des Briefs, mit dem Zeichen aus den Listen. Wohin er geht, steht nur hier und nie im Brief.
    private var status: some View {
        HStack(alignment: .center, spacing: 14) {
            MiniLane(look: mode.isSent ? MiniLane.look(file, now: today) : .draft)
            VStack(alignment: .leading, spacing: 1) {
                if mode.isSent {
                    if let day = mode == .sentFirst ? file.sentAt : file.remindedAt {
                        Text(T("letter.sentOn", day.longDay)).font(Typo.text(15, .semibold, .subheadline)).foregroundStyle(Palette.ink)
                    }
                } else {
                    Text(T("letter.notSent")).font(Typo.text(15, .semibold, .subheadline)).foregroundStyle(Palette.ink)
                    Text(T("letter.channel")).font(Typo.text(15, .regular, .subheadline)).foregroundStyle(Palette.muted)
                    if !file.counterparty.isEmpty {
                        Text(T("letter.thenDays", file.counterparty, mode.isReminder ? Deadlines.secondDays : Deadlines.firstDays))
                            .font(Typo.text(15, .regular, .subheadline)).foregroundStyle(Palette.muted)
                    }
                }
            }
            .fixedSize(horizontal: false, vertical: true)
            Spacer(minLength: 0)
        }
        .frame(minHeight: 52)
        .accessibilityElement(children: .combine)
        .accessibilityIdentifier("letterStatus")
    }

    private var gapBlock: some View {
        VStack(alignment: .leading, spacing: 4) {
            Text(T("letter.gaps")).font(Typo.text(16, .semibold, .callout)).foregroundStyle(Palette.ink)
            Text(gaps.map { T("letter.gap.\($0.rawValue)") }.joined(separator: ", "))
                .font(Typo.text(16, .regular, .body)).foregroundStyle(Palette.ink)
        }
        .fixedSize(horizontal: false, vertical: true)
        .frame(maxWidth: .infinity, alignment: .leading)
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
    }

    /// Nach „gesendet“ ist der Brief erledigt: zurück zur Akte.
    private func closeWhenDone() {
        let done: Deadlines.Stage = mode.isReminder ? .waitingSecond : .waitingFirst
        if file.stage == done { dismiss() }
    }
}

/// Der Brief: Absender, Empfänger, Ort und Datum rechts, Betreff, Text, Gruß. Betrag und Zahltag sind hervorgehoben.
struct LetterPage: View {
    let parts: LetterBuilder.Parts

    private var small: Font { Typo.text(13, .regular, .footnote) }
    private var plain: Font { Typo.text(15) }

    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            VStack(alignment: .leading, spacing: 1) {
                if let name = parts.sender.first { Text(name) }
                if parts.sender.count > 1 { Text(parts.sender.dropFirst().joined(separator: ", ")) }
            }
            .font(small).foregroundStyle(Palette.muted)
            Text(parts.recipient).font(plain).foregroundStyle(Palette.ink).padding(.top, 16)
            Text(parts.placeAndDate).font(small).foregroundStyle(Palette.muted)
                .multilineTextAlignment(.trailing)
                .frame(maxWidth: .infinity, alignment: .trailing)
                .padding(.top, 16)
            Text(parts.subject).font(Typo.text(17, .semibold, .headline)).foregroundStyle(Palette.ink).padding(.top, 16)
            if !parts.reference.isEmpty {
                Text(parts.reference).font(small).foregroundStyle(Palette.muted).padding(.top, 2)
            }
            ForEach(Array(parts.paragraphs.enumerated()), id: \.offset) { i, text in
                Text(Self.emphasized(text, parts.strong)).font(plain).foregroundStyle(Palette.ink).lineSpacing(2.5)
                    .padding(.top, i == 0 ? 12 : 11)
            }
            if !parts.name.isEmpty { Text(parts.name).font(plain).foregroundStyle(Palette.ink).padding(.top, 2) }
        }
        .fixedSize(horizontal: false, vertical: true)
    }

    /// Hebt die genannten Stellen hervor, der Wortlaut bleibt gleich.
    static func emphasized(_ text: String, _ strong: [String]) -> AttributedString {
        var out = AttributedString(text)
        for word in strong where !word.isEmpty {
            if let range = out.range(of: word) { out[range].font = Typo.text(15, .semibold) }
        }
        return out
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
