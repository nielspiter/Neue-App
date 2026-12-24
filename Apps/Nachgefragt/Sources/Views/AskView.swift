import SwiftUI
import UIKit
import PhotoCore

/// „Fragen“: große Frage, runder Sprech-Knopf (Markenzeichen), darunter „Foto“ und „Schreiben“ und eine Zeile zum Betrugs-Check.
struct AskView: View {
    @Environment(CoreServices.self) private var core
    @Environment(NoteStore.self) private var store
    @Environment(Asker.self) private var asker
    @AppStorage(Prefs.askDraft) private var draft = ""
    @State private var speech = SpeechInput()
    @State private var picking = PhotoPicking()
    @State private var panel: Panel? = nil
    @State private var showsMicIntro = false
    @FocusState private var typing: Bool

    /// Welcher Bereich unter den zwei Knöpfen offen ist.
    enum Panel { case write, photo }

    let onShowScam: () -> Void

    init(onShowScam: @escaping () -> Void) {
        self.onShowScam = onShowScam
    }

    var body: some View {
        @Bindable var asker = asker
        ScrollView {
            VStack(alignment: .leading, spacing: Look.gap) {
                Text(T("ask.title"))
                    .font(Look.screenTitle)
                    .foregroundStyle(Look.ink)
                    .fixedSize(horizontal: false, vertical: true)
                    .accessibilityAddTraits(.isHeader)
                if asker.showsCrisisHelp || ScreenshotSupport.showsCrisis { CrisisBox() }
                speakField
                SpeechStatusView(speech: speech, hint: T("ask.listening.hint"))
                choiceButtons
                panels($asker.askPhotos)
                Group {
                    if asker.isWorking { WorkingLine() }
                    if let message = asker.errorMessage { NoticeLine(text: message) }
                }
                scamRow
                allowanceLine
            }
            .padding(.horizontal, Look.gutter)
            .padding(.top, 2)
            .padding(.bottom, Look.gap * 2)
        }
        .scrollDismissesKeyboard(.interactively)
        .photoSources($picking, images: $asker.askPhotos)
        .speechSupport(speech, asksFirst: $showsMicIntro, start: startListening)
    }

    private var showsWrite: Bool { panel == .write || !draft.isEmpty }
    private var showsPhoto: Bool { panel == .photo || !asker.askPhotos.isEmpty }

    // MARK: Sprechfeld

    private var speakField: some View {
        let isOn = speech.isListening
        return Button {
            if isOn {
                speech.stop()
            } else if SpeechBridge.needsIntro(for: AppLanguageChoice.resolvedCode) {
                typing = false
                showsMicIntro = true
            } else {
                startListening()
            }
        } label: {
            VStack(spacing: 12) {
                VStack(spacing: 6) {
                    Image(systemName: isOn ? "stop.fill" : "mic")
                        .font(.system(size: 38, weight: .medium))
                        .accessibilityHidden(true)
                    Text(isOn ? T("ask.speak.stop") : T("ask.speak"))
                        .font(Look.button)
                        .lineLimit(1)
                        .minimumScaleFactor(0.6)
                        .dynamicTypeSize(...DynamicTypeSize.accessibility1)
                        .padding(.horizontal, 12)
                }
                .foregroundStyle(isOn ? Look.onEmergency : Look.onAccent)
                .frame(width: Look.speakHeight, height: Look.speakHeight)
                .background(isOn ? Look.emergencyFill : Look.accent, in: Circle())
                Text(isOn ? T("ask.speak.stop.sub") : T("ask.speak.sub"))
                    .font(Look.body)
                    .foregroundStyle(Look.mute)
                    .multilineTextAlignment(.center)
                    .fixedSize(horizontal: false, vertical: true)
            }
            .padding(.vertical, 12)
            .frame(maxWidth: .infinity)
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .disabled(asker.isWorking || speech.status == .starting || speech.status == .finishing)
        .accessibilityLabel(isOn ? T("ask.speak.stop") : T("ask.speak"))
        .accessibilityHint(isOn ? T("ask.speak.stop.sub") : T("ask.speak.sub"))
    }

    private func startListening() {
        typing = false
        asker.clearNotices()
        speech.start(languageCode: AppLanguageChoice.resolvedCode) { text, byUser in
            draft = text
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
                choiceLabel("square.and.pencil", T("ask.write"))
            }
            .buttonStyle(.wordOutlined)
            .accessibilityAddTraits(showsWrite ? .isSelected : [])
        }
    }

    private func choiceLabel(_ symbol: String, _ title: String) -> some View {
        HStack(spacing: 8) {
            Image(systemName: symbol).accessibilityHidden(true)
            Text(title)
        }
    }

    @ViewBuilder
    private func panels(_ photos: Binding<[UIImage]>) -> some View {
        if showsWrite { writeSection }
        if showsPhoto { photoSection(photos) }
        if showsWrite || showsPhoto {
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
            .padding(14)
            .background(Look.card)
            .cardFrame()
    }

    private func photoSection(_ photos: Binding<[UIImage]>) -> some View {
        let isFull = asker.askPhotos.count >= PhotoPicking.maxPhotos
        return VStack(alignment: .leading, spacing: Look.tight) {
            Text(T("ask.photo.sub"))
                .font(Look.small)
                .foregroundStyle(Look.mute)
                .fixedSize(horizontal: false, vertical: true)
            ButtonPair {
                Button(T("photo.camera")) { picking.openCamera() }.buttonStyle(.wordOutlined)
            } second: {
                Button(T("photo.library")) { picking.openLibrary() }.buttonStyle(.wordOutlined)
            }
            .disabled(isFull)
            PhotoStrip(images: photos, picking: picking)
        }
    }

    // MARK: Betrugs-Check, Gratis-Fragen

    private var scamRow: some View {
        ActionRow(symbol: "checkmark.shield", title: T("ask.scamRow"), action: onShowScam)
            .overlay(alignment: .top) { Rectangle().fill(Look.rule).frame(height: Look.hairline) }
            .padding(.top, Look.tight)
    }

    @ViewBuilder
    private var allowanceLine: some View {
        if let left = asker.freeLeftToday(core: core) {
            Text(T("ask.freeLeft", left, DailyAllowance.freePerDay))
                .font(Look.small)
                .foregroundStyle(Look.mute)
                .fixedSize(horizontal: false, vertical: true)
        }
    }

    // MARK: Abschicken

    private func send() {
        typing = false
        let request = AskRequest(mode: .question, text: draft, images: PhotoPicking.jpegs(asker.askPhotos))
        asker.ask(request, core: core, store: store) {
            draft = ""
            asker.askPhotos = []
            panel = nil
        }
    }
}

/// Zeile „Der Zettel wird geschrieben …“ (ohne Wortstrom-Animation, ohne Funkeln).
struct WorkingLine: View {
    var body: some View {
        HStack(spacing: 12) {
            ProgressView()
                .controlSize(.large)
                .tint(Look.ink)
            Text(T("ask.working"))
                .font(Look.bodyStrong)
                .foregroundStyle(Look.ink)
                .fixedSize(horizontal: false, vertical: true)
        }
        .boxed()
        .accessibilityElement(children: .combine)
    }
}
