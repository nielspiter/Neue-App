import SwiftUI
import UIKit
import UniformTypeIdentifiers
import PhotoCore

/// Das Schreiben an die Airline, vollständig zu lesen. Konto und Name fehlen und lassen sich direkt im Text eintragen. Sie stehen nur in
/// diesem Blatt: nicht in der Datenbank, nicht in Einstellungen, nicht in Protokollen. Geht es zu, sind sie weg.
struct LetterView: View {
    let claim: Claim
    let amount: Int
    @State private var letter: ClaimLetter
    /// Der Text, der zuletzt kopiert wurde. Jede Änderung danach zählt wieder als nicht kopiert.
    @State private var copiedText: String?
    /// Die App ist nicht vorn: iOS macht dann ein Vorschaubild, auf dem Name und Konto nicht stehen sollen.
    @State private var isCovered = false
    @FocusState private var gap: Gap?
    @Environment(\.dismiss) private var dismiss
    @Environment(\.jetzt) private var now
    @Environment(AppNav.self) private var nav

    enum Gap: Hashable { case iban, name }

    init(claim: Claim, amount: Int) {
        self.claim = claim
        self.amount = amount
        _letter = State(initialValue: ClaimLetter(claim: claim, amount: amount))
    }

    private var isCopied: Bool { copiedText == letter.plain }

    var body: some View {
        ScrollViewReader { scroll in
            ScrollView {
                VStack(alignment: .leading, spacing: 0) {
                    HeadInScroll(head: head)
                    paper.padding(.top, 16)
                    if gap != nil { Note(text: T("letter.onlyHere")).id("note") }
                }
                .dynamicTypeSize(...DynamicTypeSize.accessibility2)
                .rand().padding(.bottom, 16).underHead()
                // Tippen neben ein Feld schließt es.
                .background(Color.clear.contentShape(Rectangle()).onTapGesture { gap = nil })
            }
            .onChange(of: gap) { _, open in
                guard open != nil else { return }
                Task { @MainActor in
                    try? await Task.sleep(for: .milliseconds(350))
                    withAnimation(.easeOut(duration: 0.25)) { scroll.scrollTo("note", anchor: .bottom) }
                }
            }
        }
        .pinnedHead(head)
        .safeAreaInset(edge: .bottom, spacing: 0) { if gap == nil { foot } }
        .sheetLook()
        .onAppear { nav.sheetSeen = true }
        .onReceive(NotificationCenter.default.publisher(for: UIApplication.willResignActiveNotification)) { _ in isCovered = true }
        .onReceive(NotificationCenter.default.publisher(for: UIApplication.didBecomeActiveNotification)) { _ in isCovered = false }
        .onDisappear {
            letter.iban = ""
            letter.name = ""
        }
        #if DEBUG
        .task { await openShot() }
        #endif
    }

    private var head: SheetHead {
        SheetHead(title: T("letter.title"), sub: ClaimLetter.airline(claim.subject) + " · " + Double(amount).money() + " " + T("rights.perPerson"),
                  button: T("action.done")) { if gap == nil { dismiss() } else { gap = nil } }
    }

    private var paper: some View {
        VStack(alignment: .leading, spacing: Screen.isSmall ? 6 : 8) {
            ForEach(letter.paragraphs.indices, id: \.self) { i in
                VStack(alignment: .leading, spacing: 0) {
                    Text(letter.paragraphs[i]).schrift(i == 1 ? .t15b : .t15).fixedSize(horizontal: false, vertical: true)
                    if i == letter.accountIndex {
                        HStack(alignment: .firstTextBaseline, spacing: 4) {
                            Text(T("letter.account")).schrift(.t15).fixedSize()
                            entry(.iban, $letter.iban, filled: letter.hasIBAN, ask: T("letter.addIBAN"))
                        }
                    }
                    if i == letter.nameIndex { entry(.name, $letter.name, filled: letter.hasName, ask: T("letter.addName")) }
                }
            }
        }
        .foregroundStyle(Palette.ink)
        .padding(.horizontal, 16).padding(.vertical, 14)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background {
            RoundedRectangle(cornerRadius: Palette.radius, style: .continuous).fill(Palette.sheetCard)
                .overlay(RoundedRectangle(cornerRadius: Palette.radius, style: .continuous).strokeBorder(Palette.hair, lineWidth: 1))
        }
    }

    /// Eine Lücke im Text: erst grün zum Antippen, dann ein Feld an derselben Stelle.
    private func entry(_ which: Gap, _ text: Binding<String>, filled: Bool, ask: String) -> some View {
        let open = gap == which
        return ZStack(alignment: .leading) {
            TextField(ask, text: text, prompt: Text(verbatim: ""))
                .schrift(.t15).foregroundStyle(Palette.ink)
                .focused($gap, equals: which)
                .submitLabel(.done)
                .onSubmit { gap = nil }
                .autocorrectionDisabled()
                .modifier(GapInput(which: which))
                .opacity(Self.fieldOpacity(shows: open || filled, covered: isCovered))
                .accessibilityIdentifier(which == .iban ? "letterIBAN" : "letterName")
            if isCovered, filled { Text(verbatim: "•••").schrift(.t15).allowsHitTesting(false).accessibilityHidden(true) }
            if !open, !filled {
                Text(ask).schrift(.t15b).foregroundStyle(Palette.accent).lineLimit(1).allowsHitTesting(false).accessibilityHidden(true)
            }
        }
        .overlay(alignment: .bottom) { if open { Rectangle().fill(Palette.accent).frame(height: 1.5) } }
        // 44 hoch zum Antippen, ohne die Zeile zu dehnen.
        .padding(.vertical, 12).contentShape(Rectangle()).onTapGesture { gap = which }.padding(.vertical, -12)
        .onChange(of: text.wrappedValue) { _, new in
            guard which == .iban else { return }
            let pretty = ClaimLetter.grouped(new)
            if pretty != new { text.wrappedValue = pretty }
        }
    }

    /// Eine leere Lücke bleibt antippbar, eine abgedeckte ist ganz unsichtbar.
    static func fieldOpacity(shows: Bool, covered: Bool) -> Double { covered ? 0 : shows ? 1 : 0.02 }

    /// Den Namen darf iOS vorschlagen, das Konto nicht.
    private struct GapInput: ViewModifier {
        let which: Gap
        func body(content: Content) -> some View {
            if which == .name { content.textContentType(.name).textInputAutocapitalization(.words) } else {
                content.textContentType(nil).keyboardType(.asciiCapable).textInputAutocapitalization(.characters)
            }
        }
    }

    // MARK: Fuß

    /// Ein voller Knopf für den nächsten Schritt: kopieren, dann ergänzen, was fehlt. Erst der fertige, kopierte Brief wird als gefordert markiert.
    private var foot: some View {
        Foot(line: false, ground: Palette.sheet) {
            Text(isCopied ? letter.afterCopy : T("letter.notSent")).schrift(.t13).foregroundStyle(Palette.ink)
                .multilineTextAlignment(.center).fixedSize(horizontal: false, vertical: true).padding(.bottom, 10)
            if isCopied, let fill = letter.fillTitle {
                Button(fill) { gap = letter.hasIBAN ? .name : .iban }.buttonStyle(BlockButtonStyle()).accessibilityIdentifier("fillLetter")
                again
            } else if isCopied, claim.claimedAt == nil {
                Button(T("rights.markClaimed"), action: markClaimed).buttonStyle(BlockButtonStyle()).accessibilityIdentifier("claimLetter")
                again
            } else {
                Button(T("steps.copy"), action: copy).buttonStyle(BlockButtonStyle()).accessibilityIdentifier("copyLetter")
            }
        }
    }

    private var again: some View {
        Button(T("letter.again"), action: copy).buttonStyle(BlockButtonStyle(outlined: true, follows: true)).accessibilityIdentifier("copyAgain")
    }

    /// Nur auf diesem iPhone und nur zehn Minuten lang in der Zwischenablage.
    private func copy() {
        let text = letter.plain
        Self.put(text)
        copiedText = text
        Haptics.success()
        UIAccessibility.post(notification: .announcement, argument: T("steps.copied"))
    }

    /// Für jeden Text, den die App zum Einfügen anbietet, auch die Bitte um Umbuchung mit dem Buchungscode.
    static func put(_ text: String) {
        UIPasteboard.general.setItems([[UTType.utf8PlainText.identifier: text]], options: pasteOptions(now: .now))
    }

    static func pasteOptions(now: Date) -> [UIPasteboard.OptionsKey: Any] { [.localOnly: true, .expirationDate: now.addingTimeInterval(600)] }

    private func markClaimed() {
        claim.markClaimed(letterCopied: true, now: now)
        Haptics.success()
        dismiss()
    }

    #if DEBUG
    /// Nur für Bildschirmfotos: kopiert, beim Tippen oder ausgefüllt. Erfundene Angaben.
    private func openShot() async {
        guard ShotTime.isShot, let state = UserDefaults.standard.string(forKey: "shotLetter"), state != "open" else { return }
        if state != "copied" { letter.iban = "AT61 1904 3002 3457 3201"; letter.name = state == "typing" ? "Lena Ber" : "Lena Berger" }
        if state == "typing" {
            try? await Task.sleep(for: .milliseconds(700))
            gap = .name
        } else { copiedText = letter.plain }
    }
    #endif
}
