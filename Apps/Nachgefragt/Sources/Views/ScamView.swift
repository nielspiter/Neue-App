import SwiftUI
import UIKit
import PhotoCore

/// „Betrug?“: Der Haken fragt, ob an einer Nachricht etwas faul ist. Ein Hauptknopf (Bildschirmfoto), darunter drei Wege als Zeilen
/// und die eine Regel, die immer gilt. Hilfe nach einem Klick steht fest unten. Das Ergebnis zeigt `NoteScreen`.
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
        .photoSources($picking, images: $asker.scamPhotos)
        .speechSupport(speech, asksFirst: $showsMicIntro, start: startListening)
        .hidesMenu(typing || isHearing)
        .sheet(isPresented: $showsAftermath) { AftermathSheet().keepsTextSize() }
        .onAppear { if ScreenshotSupport.showsAftermath { showsAftermath = true } }
    }

    private var isHearing: Bool { speech.isListening || speech.status == .finishing }
    private var isLarge: Bool { typeSize.isAccessibilitySize }
    private var hasText: Bool { !draft.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty }
    private var showsTextArea: Bool { showsText || !draft.isEmpty }
    private var hasSomething: Bool { !asker.scamPhotos.isEmpty || hasText }
    private var isFull: Bool { asker.scamPhotos.count >= PhotoPicking.maxPhotos }

    private func page(_ photos: Binding<[UIImage]>) -> some View {
        VStack(alignment: .leading, spacing: 0) {
            head
            VStack(alignment: .leading, spacing: 14) {
                if let message = asker.errorMessage { NoticeLine(text: message) }
                SpeechStatusView(speech: speech)
                if asker.isWorking {
                    WorkingBlock().padding(.top, 12)
                } else {
                    input(photos)
                    ways
                }
            }
            .padding(.top, 18)
            advice.padding(.top, 8)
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
            .padding(.trailing, 118)
            .frame(minHeight: 184, alignment: .topLeading)
            .overlay(alignment: .topTrailing) {
                HookPicture(scale: 0.85, line: 560)
                    .padding(.trailing, 37)
                    .offset(y: -494)
            }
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
            draft = text
            isCall = true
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
                    draft = text
                }
            }
            .labelStyle(.titleOnly)
            .tint(Look.accent)
            .frame(minHeight: 50)
        }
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
                            zettel: zettel, showsDay: true, isFirst: zettel.id == recent.first?.id, isLast: zettel.id == recent.last?.id
                        ) { asker.path = [.note(zettel.id)] }
                    }
                }
                .coordinateSpace(.named(CordColumn.space))
            }
            .padding(.top, 28)
        }
    }

    private func check() {
        typing = false
        let source: MessageSource = hasText ? (isCall ? .call : .text) : .photo
        let request = AskRequest(mode: .scam, text: draft, images: PhotoPicking.jpegs(asker.scamPhotos), source: source)
        asker.ask(request, core: core, store: store) {
            draft = ""
            asker.scamPhotos = []
            showsText = false
            isCall = false
        }
    }
}

/// „Schon geklickt oder bezahlt?“: die nächsten Schritte, fest in der App. Funktioniert ohne Internet, ohne KI und kostet keine Frage.
/// Reihenfolge nach Verbraucherzentrale: sperren, sichern, anzeigen, der Bank schriftlich melden.
struct AftermathSheet: View {
    @Environment(\.dismiss) private var dismiss
    @AppStorage(Prefs.trustedName) private var trustedName = ""
    @AppStorage(Prefs.trustedPhone) private var trustedPhone = ""

    var body: some View {
        let person = TrustedPerson(name: trustedName, phone: trustedPhone)
        VStack(spacing: 0) {
            ScrollView {
                VStack(alignment: .leading, spacing: Look.gap) {
                    Text(T("after.title"))
                        .font(Look.screenTitle)
                        .foregroundStyle(Look.ink)
                        .accessibilityAddTraits(.isHeader)
                    Text(T("after.intro"))
                        .font(Look.lead)
                        .foregroundStyle(Look.ink)
                    NumberedList([T("after.step1"), T("after.step2"), T("after.step3"), T("after.step4"), T("after.step5")])
                    // Sperr-Notruf 116 116: gibt es so nur in Deutschland; nicht jede Bank nimmt teil.
                    if Locale.current.region?.identifier == "DE" {
                        CallButton(title: T("after.block"), url: URL(string: "tel:116116"))
                        Text(T("after.block.note"))
                            .smallText()
                            .foregroundStyle(Look.mute)
                    }
                    if let call = person.callURL {
                        CallButton(title: T("scam.callTrusted", person.displayName), url: call, kind: .outlined)
                    }
                    Text(T("after.offline"))
                        .smallText()
                        .foregroundStyle(Look.mute)
                }
                .fixedSize(horizontal: false, vertical: true)
                .padding(Look.gutter)
            }
            .fixedFoot {
                Button(T("common.close")) { dismiss() }
                    .buttonStyle(.wordOutlined)
                    .padding(.horizontal, Look.gutter)
                    .padding(.vertical, 12)
            }
        }
        .background(Look.paper.ignoresSafeArea())
    }
}
