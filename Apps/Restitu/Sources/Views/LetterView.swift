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

/// Der Brief auf einer Karte wie auf „Prüfen“, darüber sein Stand als Pfeil: hell, solange noch nichts geschehen ist. Unten steht nur „Teilen oder senden“; danach fragt die App, ob der Brief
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
    /// Als gesendet bestätigt: Dann schließt sich der Brief.
    @State private var confirmed = false
    @State private var receiptStore = ReceiptStore.shared
    /// Belege der Akte gehen mit, solange man sie nicht abwählt.
    @State private var withReceipts = true

    private var gaps: [LetterBuilder.Gap] { mode.isSent ? [] : LetterBuilder.gaps(file) }
    private var step: CaseAction { mode.isReminder ? .markReminded : .markSent }

    private var parts: LetterBuilder.Parts? {
        mode.isSent ? LetterBuilder.sentParts(file, reminder: mode.isReminder) : LetterBuilder.parts(file, reminder: mode.isReminder, now: today)
    }

    private var receipts: [URL] { mode.isSent ? [] : receiptStore.list(file.uuid) }

    private var shareItems: [Any] {
        var items: [Any] = [text]
        if withReceipts { items += receipts.map { $0 as Any } }
        return items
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
            VStack(alignment: .leading, spacing: 0) {
                status
                if !gaps.isEmpty { gapBlock.padding(.top, 14) }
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
                .background(Palette.sheet, in: page)
                .overlay { page.strokeBorder(Palette.edge, lineWidth: 1) }
                .textSelection(.enabled)
                .accessibilityIdentifier("letterPage")
                .padding(.top, 18)
                if !mode.isSent { belowSheet.padding(.top, 8) }
                if typeSize.isAccessibilitySize { footer.padding(.top, 20) }
            }
            .padding(.horizontal, BandMetrics.edge)
            .padding(.bottom, 24)
        }
        .background(Palette.paper)
        .fixedFooter(shown: !typeSize.isAccessibilitySize) { footer }
        .fixedHeader {
            SheetHeader(title: T(mode.isReminder ? "letter.title.reminder" : "case.yourLetter")) { dismiss() }
        }
        .sheet(isPresented: $editing) { DetailsSheet(file: file) }
        .sheet(item: $dating, onDismiss: closeWhenDone) { a in StepDateSheet(file: file, action: a) { confirmed = true } }
        .sheet(isPresented: $sharing, onDismiss: { if askAfterShare { askAfterShare = false; asking = true } }) {
            ShareSheet(items: shareItems) { completed in
                if completed { handOver() }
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
                confirmed = true
                closeWhenDone()
            }
            Button(T("letter.sent.other")) { dating = step }
            Button(T("letter.sent.no"), role: .cancel) {}
        } message: {
            Text(T("letter.sent.why", file.counterparty))
        }
    }

    private var page: RoundedRectangle { RoundedRectangle(cornerRadius: 22, style: .continuous) }

    private var days: Int { mode.isReminder ? Deadlines.secondDays : Deadlines.firstDays }

    /// Stand des Briefs in Worten und als Pfeil: vor dem Senden so viele helle Tage, wie danach laufen; danach der Stand der Akte.
    private var status: some View {
        VStack(alignment: .leading, spacing: 12) {
            Sentence.bold(statusText, Typo.text(17), Typo.text(17, .semibold)).foregroundStyle(Palette.ink)
                .fixedSize(horizontal: false, vertical: true)
            DayArrow(look: mode.isSent ? FileBand.of(file, proceeding: nil, now: today) : .days(days))
                .padding(.trailing, -BandMetrics.edge)
        }
        .accessibilityElement(children: .combine)
        .accessibilityIdentifier("letterStatus")
    }

    private var statusText: String {
        if mode.isSent {
            let day = mode == .sentFirst ? file.sentAt : file.remindedAt
            let sent = day.map { "**" + T("letter.sentOn", $0.longDay) + "**" } ?? ""
            let isOutdated = mode == .sentFirst ? file.letterIsOutdated : file.reminderIsOutdated
            return isOutdated ? sent + (sent.isEmpty ? "" : ". ") + T("letter.outdated") : sent
        }
        let open = "**" + T("letter.notSent") + ".**"
        return file.counterparty.isEmpty ? open : open + " " + T("letter.thenDays", file.counterparty, days)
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

    /// Angaben ändern und, sobald der Brief geteilt oder kopiert ist, das Bestätigen; beides rollt mit.
    private var belowSheet: some View {
        VStack(alignment: .leading, spacing: 6) {
            if gaps.isEmpty {
                TextLink(title: T("letter.edit")) { editing = true }
                    .accessibilityIdentifier("letterDetails")
                if handedOver {
                    TextLink(title: T(mode.isReminder ? "case.markReminded" : "case.markSent")) { dating = step }
                        .accessibilityIdentifier("markSent")
                }
            }
            ChoiceRow(title: T("letter.lang"), selection: $file.letterLang,
                      options: [("", T("letter.lang.app", AppLang.nativeName(AppLang.current)))] + AppLang.codes.map { ($0, AppLang.nativeName($0)) })
                .accessibilityIdentifier("letterLang")
            Text(T("letter.lang.hint")).font(Typo.text(15, .regular, .subheadline)).foregroundStyle(Palette.muted)
                .fixedSize(horizontal: false, vertical: true)
            if file.persons > 1 {
                Text(T("letter.hint.persons")).font(Typo.text(15, .regular, .subheadline)).foregroundStyle(Palette.muted)
                    .fixedSize(horizontal: false, vertical: true)
            }
        }
    }

    /// Vor dem Senden: der Hinweis, wohin der Brief geht (nie im Brief selbst), „Teilen“ und „Kopieren“. Danach nur noch „Kopieren“.
    @ViewBuilder private var footer: some View {
        if mode.isSent {
            copyLink
        } else if gaps.isEmpty {
            VStack(alignment: .leading, spacing: 10) {
                Text(T("letter.hint") + " " + T("letter.channel")).font(Typo.text(15, .regular, .subheadline)).foregroundStyle(Palette.muted)
                    .fixedSize(horizontal: false, vertical: true)
                if !receipts.isEmpty {
                    Toggle(isOn: $withReceipts) {
                        Text(TPlural("letter.receipts", count: receipts.count, receipts.count)).font(Typo.text(16)).foregroundStyle(Palette.ink)
                            .fixedSize(horizontal: false, vertical: true)
                    }
                    .toggleStyle(LineSwitchStyle())
                    .accessibilityIdentifier("letterReceipts")
                }
                MainButton(title: T("letter.share")) { sharing = true }
                    .accessibilityIdentifier("shareLetter")
                copyLink.padding(.top, -6).padding(.bottom, -10)
            }
        } else {
            MainButton(title: T("letter.fill")) { editing = true }
                .accessibilityIdentifier("fillGaps")
        }
    }

    private var copyLink: some View {
        TextLink(title: T(copied ? "letter.copied" : "letter.copy")) {
            UIPasteboard.general.string = text
            copied = true
            handOver()
            askOnReturn = !mode.isSent
            Haptics.tick()
        }
        .accessibilityIdentifier("copyLetter")
    }

    /// Nach „gesendet“ ist der Brief erledigt: zurück zur Akte.
    private func closeWhenDone() {
        if confirmed { dismiss() }
    }

    /// Dieser Wortlaut hat die App verlassen: Er gilt, wenn man das Senden erst später bestätigt.
    private func handOver() {
        guard !mode.isSent else { return }
        handedOver = true
        file.rememberShared(text, reminder: mode.isReminder, day: today)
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
    /// Der Brief und, wenn gewählt, die Belege der Akte als Dateien.
    let items: [Any]
    let onDone: (Bool) -> Void

    func makeUIViewController(context: Context) -> UIActivityViewController {
        let controller = UIActivityViewController(activityItems: items, applicationActivities: nil)
        controller.completionWithItemsHandler = { _, completed, _, _ in onDone(completed) }
        return controller
    }

    func updateUIViewController(_ controller: UIActivityViewController, context: Context) {}
}
