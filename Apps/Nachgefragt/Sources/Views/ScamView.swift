import SwiftUI
import UIKit
import PhotoCore

/// „Betrug?“: Der Haken fragt, ob an einer Nachricht etwas faul ist. Ein Hauptknopf (Bildschirmfoto), die drei anderen Wege hinter
/// „Anders zeigen“, darüber die eine Regel, die immer gilt: Sie ist ohne Rollen ganz zu lesen. Hilfe nach einem Klick steht fest unten.
/// Das Ergebnis zeigt `NoteScreen`.
struct ScamView: View {
    @Environment(CoreServices.self) private var core
    @Environment(NoteStore.self) private var store
    @Environment(Asker.self) private var asker
    @Environment(\.dynamicTypeSize) private var typeSize
    @AppStorage(Prefs.scamDraft) private var draft = ""
    @AppStorage(Prefs.scamDraftIsCall) private var isCall = false
    @State private var picking = PhotoPicking()
    @State private var speech = SpeechInput()
    @State private var showsText = false
    @State private var showsHowTo = false
    @State private var showsWays = ScreenshotSupport.showsWays
    /// Höhe der Statusleiste und Breite der Seite: danach richtet sich, wo die Schnur herkommt.
    @State private var topInset: CGFloat = 59
    @State private var pageWidth: CGFloat = 393
    @State private var showsMicIntro = false
    @State private var showsAftermath = false
    @FocusState private var typing: Bool

    var body: some View {
        @Bindable var asker = asker
        // Kein `Group`: Dort liefe `onDisappear` bei jedem Wechsel und bräche die Aufnahme ab.
        ZStack {
            if isHearing {
                ListeningPage(speech: speech, hint: T("scam.call.hint"))
            } else {
                PageScroll { _ in page($asker.scamPhotos) }
                    .fixedFoot {
                        if !typing { AlarmRow { showsAftermath = true }.padding(.top, 4).padding(.bottom, 12) }
                    }
            }
        }
        .onGeometryChange(for: CGFloat.self) { $0.safeAreaInsets.top } action: { topInset = $0 }
        .onGeometryChange(for: CGFloat.self) { $0.size.width } action: { pageWidth = $0 }
        .photoSources($picking, images: $asker.scamPhotos)
        .speechSupport(speech, asksFirst: $showsMicIntro, start: startListening)
        .hidesMenu(typing || isHearing)
        .sheet(isPresented: $showsAftermath) { AftermathSheet().keepsTextSize() }
        .onAppear { if ScreenshotSupport.showsAftermath { showsAftermath = true } }
    }

    private var isHearing: Bool { speech.isListening || speech.status == .finishing }
    private var isLarge: Bool { typeSize.isAccessibilitySize }
    /// Gibt es oben eine Aussparung, hinter der die Schnur hervorkommt?
    private var entersCentered: Bool { topInset > 30 }
    private var hasText: Bool { !draft.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty }
    private var showsTextArea: Bool { showsText || !draft.isEmpty }
    private var hasSomething: Bool { !asker.scamPhotos.isEmpty || hasText }
    private var isFull: Bool { asker.scamPhotos.count >= PhotoPicking.maxPhotos }

    private func page(_ photos: Binding<[UIImage]>) -> some View {
        VStack(alignment: .leading, spacing: 0) {
            head
            // Bei sehr großer Schrift zuerst der Knopf: Der Satz füllte sonst den ersten Bildschirm.
            if !isLarge { advice.padding(.top, 18) }
            VStack(alignment: .leading, spacing: 14) {
                AlertBoxes(text: draft, mode: .scam) { check(isWished: true) }
                NoAnswerNotice()
                SpeechStatusView(speech: speech)
                if asker.isWorking {
                    WorkingBlock { asker.cancel() }.padding(.top, 12)
                } else {
                    input(photos)
                    ways
                }
            }
            .padding(.top, 18)
            if isLarge { advice.padding(.top, 8) }
            recentChecks
        }
        .padding(.horizontal, Look.gutter)
        .padding(.top, 8)
        .padding(.bottom, 24)
    }

    // MARK: Kopf mit Haken

    /// Rechts kommt der Haken an seiner Schnur von oben ins Bild; der Text hält Abstand. Bei sehr großer Schrift hängt er klein daneben.
    @ViewBuilder
    private var head: some View {
        if isLarge {
            VStack(alignment: .trailing, spacing: 4) {
                ProfileButton { asker.path = [.profile] }
                HStack(alignment: .top, spacing: 6) {
                    headline
                    HookPicture(scale: 0.5).padding(.top, 12)
                }
            }
        } else {
            VStack(alignment: .leading, spacing: 8) {
                headline
                Text(T("scam.sub"))
                    .font(Look.body)
                    .foregroundStyle(Look.mute)
                    .fixedSize(horizontal: false, vertical: true)
            }
            .padding(.trailing, HookOnCord.textMargin(width: pageWidth - 2 * Look.gutter, entersCentered: entersCentered))
            .frame(maxWidth: .infinity, minHeight: 184, alignment: .topLeading)
            .overlay(alignment: .top) { HookOnCord(entersCentered: entersCentered) }
            .overlay(alignment: .topTrailing) { ProfileButton { asker.path = [.profile] } }
        }
    }

    private var headline: some View {
        Text(T("scam.question"))
            .font(isLarge ? Look.screenTitle : Look.noteTitle)
            .tracking(-0.7)
            .foregroundStyle(Look.ink)
            .minimumScaleFactor(0.75)
            .fixedSize(horizontal: false, vertical: true)
            .frame(maxWidth: .infinity, alignment: .leading)
            .accessibilityAddTraits(.isHeader)
    }

    // MARK: Wege

    /// Was schon da ist, steht oben: Text, Fotos und „Nachricht prüfen“.
    @ViewBuilder
    private func input(_ photos: Binding<[UIImage]>) -> some View {
        if showsTextArea { textArea }
        if !asker.scamPhotos.isEmpty || picking.isLoading || picking.problem != nil {
            PhotoStrip(images: photos, picking: picking)
        }
        if hasSomething {
            Button(T("scam.check")) { check() }
                .buttonStyle(.word)
                .disabled(picking.isLoading || speech.isBusy)
        }
    }

    private var ways: some View {
        VStack(spacing: 0) {
            // Nur eine kräftige Fläche je Seite: Sobald etwas zu prüfen da ist, wird dieser Knopf ruhig.
            Button(T("scam.screenshot")) { picking.openLibrary() }
                .buttonStyle(WordButtonStyle(kind: hasSomething ? .outlined : .filled))
                .disabled(isFull)
            howTo
            ActionRow(
                symbol: "ellipsis.circle", title: T("scam.other"), showsLine: showsWays, arrow: showsWays ? "chevron.up" : "chevron.down"
            ) { showsWays.toggle() }
            .accessibilityAddTraits(showsWays ? .isSelected : [])
            if showsWays { otherWays }
        }
    }

    private var otherWays: some View {
        VStack(spacing: 0) {
            ActionRow(symbol: "camera", title: T("scam.camera")) { picking.openCamera() }
                .disabled(isFull)
            ActionRow(symbol: "phone", title: T("scam.call"), action: tellAboutCall)
                .disabled(speech.isBusy)
            ActionRow(symbol: "text.alignleft", title: T("scam.text"), showsLine: false) {
                isCall = false
                showsText = true
                typing = true
            }
        }
    }

    private func tellAboutCall() {
        if SpeechBridge.needsIntro(for: AppLanguageChoice.resolvedCode) {
            showsMicIntro = true
        } else {
            startListening()
        }
    }

    private func startListening() {
        typing = false
        asker.clearNotices()
        speech.start(languageCode: AppLanguageChoice.resolvedCode) { text, byUser in
            // Wer eine eingefügte Nachricht mündlich ergänzt, zeigt weiter eine Nachricht.
            if !hasText { isCall = true }
            draft = TranscriptCollector.joined(draft, text)
            if byUser { check() }
        }
    }

    private var advice: some View {
        Text(T("scam.never"))
            .font(Look.body)
            .foregroundStyle(Look.ink)
            .fixedSize(horizontal: false, vertical: true)
    }

    private var howTo: some View {
        VStack(alignment: .leading, spacing: 4) {
            Button { showsHowTo.toggle() } label: {
                HStack(spacing: 12) {
                    if !isLarge {
                        Image(systemName: "questionmark.circle").font(Look.body).frame(minWidth: 32).accessibilityHidden(true)
                    }
                    Text(T("scam.howto.title"))
                        .multilineTextAlignment(.leading)
                        .fixedSize(horizontal: false, vertical: true)
                    Spacer(minLength: 0)
                }
                .font(Look.linkFont)
                .foregroundStyle(Look.accentText)
                .padding(.vertical, 10)
                .frame(minHeight: 52)
                .contentShape(Rectangle())
            }
            .buttonStyle(.plain)
            .accessibilityAddTraits(showsHowTo ? .isSelected : [])
            if showsHowTo {
                Text(T("scam.howto.text"))
                    .font(Look.body)
                    .foregroundStyle(Look.ink)
                    .fixedSize(horizontal: false, vertical: true)
                    .padding(.bottom, 8)
            }
        }
    }

    // MARK: Text einfügen

    private var textArea: some View {
        VStack(alignment: .leading, spacing: Look.tight) {
            TextField(T("scam.text.placeholder"), text: $draft, axis: .vertical)
                .font(Look.lead)
                .foregroundStyle(Look.ink)
                .lineLimit(3...10)
                .focused($typing)
                .padding(16)
                .background(Look.card, in: RoundedRectangle(cornerRadius: Look.radius, style: .continuous))
            // Einfügen ohne Rückfrage des Systems: Apples Einfügen-Knopf.
            PasteButton(payloadType: String.self) { strings in
                guard let text = strings.first else { return }
                Task { @MainActor in
                    isCall = false
                    draft = ScamView.pasted(text, into: draft)
                }
            }
            .labelStyle(.titleOnly)
            .tint(Look.accent)
            .frame(minHeight: 50)
        }
    }

    /// Eingefügtes kommt zu dem dazu, was schon da steht: Getipptes geht nie still verloren.
    nonisolated static func pasted(_ text: String, into draft: String) -> String {
        TranscriptCollector.joined(draft, text)
    }

    // MARK: Zuletzt geprüft

    @ViewBuilder
    private var recentChecks: some View {
        let recent = Array(store.notes.filter { $0.mode == .scam }.prefix(3))
        if !recent.isEmpty {
            VStack(alignment: .leading, spacing: 0) {
                Text(T("scam.recent"))
                    .font(Look.sectionTitle)
                    .foregroundStyle(Look.ink)
                    .padding(.bottom, 4)
                    .accessibilityAddTraits(.isHeader)
                VStack(spacing: 0) {
                    ForEach(recent) { zettel in
                        NoteRow(
                            zettel: store.shown(zettel), showsDay: true, isFirst: zettel.id == recent.first?.id, isLast: zettel.id == recent.last?.id
                        ) { asker.path = [.note(zettel.id)] }
                    }
                }
                .coordinateSpace(.named(CordColumn.space))
            }
            .padding(.top, 28)
        }
    }

    private func check(isWished: Bool = false) {
        typing = false
        guard let images = PhotoPicking.jpegs(asker.scamPhotos) else {
            picking.problem = .loadFailed
            return
        }
        let source: MessageSource = hasText ? (isCall ? .call : .text) : .photo
        let request = AskRequest(mode: .scam, text: draft, images: images, source: source)
        asker.ask(request, isWished: isWished, core: core, store: store) {
            draft = ""
            asker.scamPhotos = []
            showsText = false
            isCall = false
        }
    }
}

/// Was passiert ist, und welche der festen Schritte dazu gehören. Reihenfolge nach Verbraucherzentrale: sperren, sichern, anzeigen.
enum Aftermath: String, CaseIterable {
    case money, password, program, click, all

    /// Die vier Antworten auf „Was ist passiert?“; `all` zeigt jeden Schritt.
    static let answers: [Aftermath] = [.money, .password, .program, .click]

    var title: String { T(self == .all ? "after.title" : "after.\(rawValue)") }

    var symbol: String {
        switch self {
        case .money: return "creditcard"
        case .password: return "key"
        case .program: return "arrow.down.circle"
        case .click: return "hand.tap"
        case .all: return "list.number"
        }
    }

    /// Schlüssel der Schritte. Bei PIN und Fernzugriff ist oft auch das Konto in Gefahr, darum steht dort der Schritt mit der Bank dabei.
    var steps: [String] {
        switch self {
        case .money: return ["after.step1", "after.step2", "after.step5"]
        case .password: return ["after.step3", "after.step1", "after.step2", "after.step5"]
        case .program: return ["after.step4", "after.step1", "after.step2", "after.step5"]
        case .click: return ["after.step2"]
        case .all: return ["after.step1", "after.step2", "after.step3", "after.step4", "after.step5"]
        }
    }

    /// Was an der Schnur steht: je Schritt ein kurzer Satz, ausführlich der ganze Wortlaut. „Alle Schritte“ gelten je nach Fall, darum
    /// steht dort immer der ganze Wortlaut mit seiner Frage davor.
    func lines(isDetailed: Bool) -> [String] {
        if isDetailed || self == .all { return steps.map { T($0) } }
        return steps.map { T(shortKey($0)) }
    }

    /// Den Anruf bei der Bank braucht nach einer Überweisung jeder, sonst nur, wenn Geld oder Kartendaten betroffen sind.
    func shortKey(_ step: String) -> String {
        if step == "after.step1", self != .money { return "after.step1.if" }
        return step + ".short"
    }

    /// Nur geklickt: Dafür muss niemand seine Karte sperren.
    var needsBlocking: Bool { self != .click }
}

/// „Schon geklickt oder bezahlt?“: erst die Frage, was passiert ist, dann nur die passenden Schritte, der Anruf ganz oben. Alles fest in der
/// App: funktioniert ohne Internet, ohne KI und kostet keine Frage. „Alle Schritte zeigen“ steht auf beiden Seiten.
struct AftermathSheet: View {
    @Environment(\.dismiss) private var dismiss
    @Environment(\.dynamicTypeSize) private var typeSize
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @AppStorage(Prefs.trustedName) private var trustedName = ""
    @AppStorage(Prefs.trustedPhone) private var trustedPhone = ""
    @State private var chosen: Aftermath?
    @State private var showsDetails = false

    var body: some View {
        VStack(spacing: 0) {
            ScrollView {
                VStack(alignment: .leading, spacing: Look.gap) {
                    if let chosen { help(chosen) } else { question }
                    Text(T("after.offline"))
                        .smallText()
                        .foregroundStyle(Look.mute)
                }
                .fixedSize(horizontal: false, vertical: true)
                .frame(maxWidth: .infinity, alignment: .leading)
                .padding(Look.gutter)
            }
            // Nach der Antwort beginnt die Seite wieder oben.
            .id(chosen)
            .fixedFoot {
                Button(T("common.close")) { dismiss() }
                    .buttonStyle(.wordOutlined)
                    .padding(.horizontal, Look.gutter)
                    .padding(.vertical, 12)
            }
        }
        .background(Look.paper.ignoresSafeArea())
        .onAppear { if let shot = ScreenshotSupport.aftermath { chosen = shot } }
    }

    // MARK: Frage

    @ViewBuilder
    private var question: some View {
        heading(T("after.what"))
        Text(T("after.intro"))
            .font(Look.lead)
            .foregroundStyle(Look.ink)
        VStack(spacing: 10) {
            ForEach(Aftermath.answers, id: \.self) { answer in
                Button { choose(answer) } label: { answerLabel(answer) }.buttonStyle(.plain)
            }
        }
        .padding(.top, 4)
        allSteps
    }

    /// Vier gleichwertige Karten: An einer Schnur sähen sie wie eine feste Reihenfolge aus.
    private func answerLabel(_ answer: Aftermath) -> some View {
        HStack(spacing: 14) {
            // Bei sehr großer Schrift gehört die Breite dem Wort.
            if !typeSize.isAccessibilitySize {
                Image(systemName: answer.symbol).font(Look.sectionTitle).frame(minWidth: 36).accessibilityHidden(true)
            }
            Text(answer.title)
                .font(Look.rowTitle)
                .multilineTextAlignment(.leading)
                .fixedSize(horizontal: false, vertical: true)
                .frame(maxWidth: .infinity, alignment: .leading)
            Image(systemName: "chevron.right").smallText().foregroundStyle(Look.mute).accessibilityHidden(true)
        }
        .foregroundStyle(Look.ink)
        .padding(.horizontal, 18)
        .padding(.vertical, 12)
        .frame(minHeight: 78)
        .background(Look.card, in: RoundedRectangle(cornerRadius: Look.radius, style: .continuous))
        .contentShape(Rectangle())
    }

    private var allSteps: some View {
        ActionRow(symbol: Aftermath.all.symbol, title: T("after.all"), showsLine: false) { choose(.all) }
    }

    // MARK: Hilfe

    @ViewBuilder
    private func help(_ chosen: Aftermath) -> some View {
        Button { choose(nil) } label: { PillLabel(title: T("common.back"), symbol: "chevron.left") }
            .buttonStyle(.plain)
        heading(chosen.title)
        calls(chosen)
        CordSteps(chosen.lines(isDetailed: showsDetails))
        if chosen != .all {
            VStack(spacing: 0) {
                detailRow
                allSteps
            }
        }
    }

    /// Kurze Sätze oder der ganze Wortlaut der Schritte.
    private var detailRow: some View {
        ActionRow(
            symbol: "text.alignleft", title: showsDetails ? T("note.more.hide") : T("after.details"),
            arrow: showsDetails ? "chevron.up" : "chevron.down"
        ) { showsDetails.toggle() }
    }

    /// Wen man jetzt anruft: zuerst der Sperr-Notruf, dann die Vertrauensperson. Genau ein Knopf ist kräftig.
    @ViewBuilder
    private func calls(_ chosen: Aftermath) -> some View {
        // Sperr-Notruf 116 116: gibt es so nur in Deutschland; nicht jede Bank nimmt teil.
        let blocks = chosen.needsBlocking && Locale.current.region?.identifier == "DE"
        if blocks {
            CallButton(title: T("after.block"), url: URL(string: "tel:116116"), showsPhone: true)
            Text(T("after.block.note"))
                .smallText()
                .foregroundStyle(Look.mute)
        }
        let person = TrustedPerson(name: trustedName, phone: trustedPhone)
        if let call = person.callURL {
            CallButton(title: T("scam.callTrusted", person.displayName), url: call, kind: blocks ? .outlined : .filled, showsPhone: true)
        }
    }

    private func heading(_ title: String) -> some View {
        Text(title)
            .font(Look.screenTitle)
            .foregroundStyle(Look.ink)
            .accessibilityAddTraits(.isHeader)
    }

    private func choose(_ new: Aftermath?) {
        Haptics.tap()
        showsDetails = false
        withAnimation(reduceMotion ? nil : .easeOut(duration: 0.2)) { chosen = new }
        UIAccessibility.post(notification: .screenChanged, argument: nil)
    }
}
