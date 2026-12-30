import SwiftUI
import UIKit
import PhotoCore

/// „Fragen“: Die Schnur bildet ein großes Fragezeichen, sein Punkt ist der Sprech-Knopf. Darunter „Foto“ und „Schreiben“.
struct AskView: View {
    @Environment(CoreServices.self) private var core
    @Environment(NoteStore.self) private var store
    @Environment(Asker.self) private var asker
    @Environment(\.dynamicTypeSize) private var typeSize
    @AppStorage(Prefs.askDraft) private var draft = ""
    @State private var speech = SpeechInput()
    @State private var picking = PhotoPicking()
    @State private var panel: Panel? = nil
    @State private var showsMicIntro = false
    @State private var showsMyData = false
    @State private var headHeight: CGFloat = 0
    @FocusState private var typing: Bool

    /// Welcher Weg außer Sprechen offen ist.
    enum Panel { case write, photo }

    var body: some View {
        @Bindable var asker = asker
        // Kein `Group`: Dort liefe `onDisappear` bei jedem Wechsel und bräche die Aufnahme ab.
        ZStack {
            if speech.isListening || speech.status == .finishing || ScreenshotSupport.showsListening {
                ListeningPage(speech: ScreenshotSupport.showsListening ? ScreenshotSupport.listeningSample : speech, hint: T("ask.listening.hint"))
            } else {
                PageScroll { height in page($asker.askPhotos, height: height) }
            }
        }
        .photoSources($picking, images: $asker.askPhotos)
        .speechSupport(speech, asksFirst: $showsMicIntro, start: startListening)
        .sheet(isPresented: $showsMyData) { MyDataSheet().keepsTextSize() }
        .hidesMenu(typing || speech.isListening || speech.status == .finishing || ScreenshotSupport.showsListening)
    }

    private var isLarge: Bool { typeSize.isAccessibilitySize }
    private var showsWrite: Bool { panel == .write || !draft.isEmpty }
    private var showsPhoto: Bool { panel == .photo || !asker.askPhotos.isEmpty }
    private var isPanelOpen: Bool { showsWrite || showsPhoto }
    /// Notruf oder Krisentelefon stehen da: schon beim Schreiben, nicht erst nach dem Senden.
    private var showsAlert: Bool {
        let alerts = Asker.alerts(in: draft, mode: .question)
        return alerts.emergency || alerts.crisis || asker.showsEmergencyHelp || asker.showsCrisisHelp
            || ScreenshotSupport.showsCrisis || ScreenshotSupport.showsEmergency
    }

    private var hasMessage: Bool { asker.errorMessage != nil || ScreenshotSupport.noAnswer != nil }

    // MARK: Seite

    private func page(_ photos: Binding<[UIImage]>, height: CGFloat) -> some View {
        VStack(alignment: .leading, spacing: 0) {
            PageHead(title: T("ask.title")) { asker.path = [.profile] }
                .onGeometryChange(for: CGFloat.self) { $0.size.height } action: { headHeight = $0 }
            notices
            if asker.isWorking || ScreenshotSupport.showsWaiting {
                WorkingBlock(question: draft) { asker.cancel() }.padding(.top, 28)
            } else if isPanelOpen {
                panels(photos).padding(.top, Look.gap)
                choiceButtons.padding(.top, 28)
                speakAgainButton.padding(.top, 10)
            } else {
                Spacer(minLength: 14)
                speakMark(height: height)
                Spacer(minLength: 14)
                choiceButtons
            }
            if !asker.isWorking {
                allowanceLine.padding(.top, 12)
                myDataButton
            }
        }
        .padding(.horizontal, Look.gutter)
        .padding(.top, 8)
        .padding(.bottom, isLarge ? 30 : 14)
        .frame(minHeight: height, alignment: .top)
    }

    @ViewBuilder
    private var notices: some View {
        VStack(alignment: .leading, spacing: 12) {
            AlertBoxes(text: draft, mode: .question) { send(isWished: true) }
            NoAnswerNotice()
            SpeechStatusView(speech: speech)
        }
        .padding(.top, showsAlert || hasMessage || speech.needsNotice ? Look.gap : 0)
    }

    // MARK: Fragezeichen mit Sprech-Knopf

    /// Das Fragezeichen nimmt, was neben Überschrift und Knöpfen frei ist; auf kleinen iPhones wird es kleiner.
    private func markScale(height: CGFloat) -> CGFloat {
        if showsAlert || hasMessage || speech.needsNotice { return 0.42 }
        let others: CGFloat = isLarge ? 600 : 484
        // 484 rechnet mit „Meine Daten“ und zwei Zeilen zur Grenze unten, dazu mit zwei Zeilen Überschrift (rund 96 Punkte); steht mehr da, wird das Zeichen kleiner statt die Zeile unten verdeckt.
        let extra = isLarge ? 0 : max(0, headHeight - 100)
        return min(max((height - others - extra) / 292, 0.42), 1.08)
    }

    private func speakMark(height: CGFloat) -> some View {
        VStack(spacing: -7) {
            QuestionCord(scale: markScale(height: height))
            BeadButton(symbol: "mic", title: T("ask.speak"), action: speakTapped)
                .disabled(speech.status == .starting)
                .accessibilityHint(T("ask.speak.sub"))
        }
        .frame(maxWidth: .infinity)
    }

    /// Kleiner Weg zurück zum Sprechen, solange Feld oder Fotos offen sind.
    private var speakAgainButton: some View {
        Button(action: speakTapped) { choiceLabel("mic", T("ask.speak")) }
            .buttonStyle(.wordOutlined)
            .disabled(speech.status == .starting)
            .accessibilityHint(T("ask.speak.sub"))
    }

    private func speakTapped() {
        if SpeechBridge.needsIntro(for: AppLanguageChoice.resolvedCode) {
            typing = false
            showsMicIntro = true
        } else {
            startListening()
        }
    }

    private func startListening() {
        typing = false
        asker.clearNotices()
        speech.start(languageCode: AppLanguageChoice.resolvedCode) { text, byUser in
            draft = TranscriptCollector.joined(draft, text)
            // Von selbst beendet (Anruf, andere App): Der Text steht im Schreibfeld, geschickt wird erst auf Wunsch.
            if byUser { send() }
        }
    }

    // MARK: Foto / Schreiben

    private var choiceButtons: some View {
        ButtonPair {
            Button {
                panel = panel == .photo ? nil : .photo
                typing = false
            } label: {
                choiceLabel("camera", T("ask.photo"))
            }
            .buttonStyle(.wordOutlined)
            .accessibilityAddTraits(showsPhoto ? .isSelected : [])
        } second: {
            Button {
                let opens = panel != .write
                panel = opens ? .write : nil
                typing = opens
            } label: {
                choiceLabel("pencil", T("ask.write"))
            }
            .buttonStyle(.wordOutlined)
            .accessibilityAddTraits(showsWrite ? .isSelected : [])
        }
    }

    private func choiceLabel(_ symbol: String, _ title: String) -> some View {
        HStack(spacing: 9) {
            if !isLarge { Image(systemName: symbol).accessibilityHidden(true) }
            // Bei sehr großer Schrift bekommt das längere Wort mehr Breite, statt kleiner zu werden: beide Knöpfe gleich groß geschrieben und gleich hoch.
            Text(title).lineLimit(1).minimumScaleFactor(0.7).fixedSize(horizontal: isLarge, vertical: false)
        }
    }

    private func panels(_ photos: Binding<[UIImage]>) -> some View {
        VStack(alignment: .leading, spacing: 14) {
            if showsWrite { writeSection }
            if showsPhoto { photoSection(photos) }
            Button(T("ask.send")) { send() }
                .buttonStyle(.word)
                .disabled(!canSend)
        }
    }

    private var canSend: Bool {
        guard !asker.isWorking, !picking.isLoading, !speech.isBusy else { return false }
        return !draft.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty || !asker.askPhotos.isEmpty
    }

    private var writeSection: some View {
        TextField(T("ask.write.placeholder"), text: $draft, axis: .vertical)
            .font(Look.lead)
            .foregroundStyle(Look.ink)
            .lineLimit(2...8)
            .focused($typing)
            .padding(16)
            .background(Look.card, in: RoundedRectangle(cornerRadius: Look.radius, style: .continuous))
    }

    private func photoSection(_ photos: Binding<[UIImage]>) -> some View {
        let isFull = asker.askPhotos.count >= PhotoPicking.maxPhotos
        return VStack(alignment: .leading, spacing: 10) {
            Text(T("ask.photo.sub"))
                .smallText()
                .foregroundStyle(Look.mute)
                .fixedSize(horizontal: false, vertical: true)
            PhotoStrip(images: photos, picking: picking)
            ButtonPair {
                Button(T("photo.camera")) { picking.openCamera() }.buttonStyle(.wordOutlined)
            } second: {
                Button(T("photo.library")) { picking.openLibrary() }.buttonStyle(.wordOutlined)
            }
            .disabled(isFull)
        }
    }

    // MARK: Gratis-Fragen

    @ViewBuilder
    private var allowanceLine: some View {
        if let text = limitText {
            Text(text)
                .smallText()
                .foregroundStyle(Look.mute)
                .multilineTextAlignment(.center)
                .fixedSize(horizontal: false, vertical: true)
                .frame(maxWidth: .infinity)
        }
    }

    /// Ohne Abo: was heute gratis bleibt und was Premium bietet. Mit Abo: was heute noch geht.
    private var limitText: String? {
        if let left = asker.freeLeftToday(core: core) { return Self.freeLimitText(left) }
        if let left = asker.premiumLeftToday(core: core) { return Self.premiumLimitText(left) }
        return nil
    }

    nonisolated static func freeLimitText(_ left: Int) -> String {
        freeLeftText(left) + "\n" + T("ask.premiumLimit", DailyAllowance.premiumPerDay)
    }

    nonisolated static func premiumLimitText(_ left: Int) -> String {
        T("ask.premiumLeft", left, DailyAllowance.premiumPerDay)
    }

    private var myDataButton: some View {
        Button {
            typing = false
            showsMyData = true
        } label: {
            Text(T("mydata.button"))
                .font(Look.linkFont)
                .foregroundStyle(Look.accentText)
                .frame(maxWidth: .infinity, minHeight: 44)
                .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
    }

    nonisolated static func freeLeftText(_ left: Int) -> String {
        switch left {
        case 0: return T("ask.freeLeft.none")
        case 1: return T("ask.freeLeft.one")
        default: return T("ask.freeLeft", left)
        }
    }

    // MARK: Abschicken

    private func send(isWished: Bool = false) {
        typing = false
        guard let images = PhotoPicking.jpegs(asker.askPhotos) else {
            picking.problem = .loadFailed
            return
        }
        let request = AskRequest(mode: .question, text: draft, images: images)
        asker.ask(request, isWished: isWished, core: core, store: store) {
            draft = ""
            asker.askPhotos = []
            panel = nil
        }
    }
}

/// „Die Antwort wird geschrieben …“: Eine Schlinge läuft die Schnur entlang, darüber die eigene Frage.
struct WorkingBlock: View {
    var question: String = ""
    /// Beim Umschreiben einer Antwort stehen die Notruf-Zeilen dort schon.
    var showsNeed = true
    let onCancel: () -> Void
    @Environment(Asker.self) private var asker

    var body: some View {
        VStack(alignment: .leading, spacing: 18) {
            waiting
            Button(T("common.cancel"), action: onCancel).buttonStyle(.wordOutlined)
            // Die KI braucht bis zu 75 Sekunden: Wer in Not ist, soll darauf nicht warten.
            if showsNeed, !asker.showsEmergencyHelp, !asker.showsCrisisHelp { NeedLine() }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
    }

    private var waiting: some View {
        VStack(alignment: .leading, spacing: 18) {
            if !question.isEmpty {
                Text(verbatim: question)
                    .font(Look.noteTitle)
                    .foregroundStyle(Look.ink)
                    .lineLimit(5)
                    .fixedSize(horizontal: false, vertical: true)
            }
            WaitingCord().padding(.horizontal, -Look.gutter)
            Text(T("ask.working"))
                .font(Look.bodyStrong)
                .foregroundStyle(Look.ink)
                .fixedSize(horizontal: false, vertical: true)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .accessibilityElement(children: .combine)
    }
}

extension View {
    /// Blendet das Menü unten aus, solange zugehört oder getippt wird.
    func hidesMenu(_ hides: Bool) -> some View { modifier(HidesMenu(hides: hides)) }
}

private struct HidesMenu: ViewModifier {
    let hides: Bool
    @Environment(Asker.self) private var asker

    func body(content: Content) -> some View {
        content
            .onChange(of: hides, initial: true) { _, now in asker.hidesMenu = now }
            .onDisappear { asker.hidesMenu = false }
    }
}
