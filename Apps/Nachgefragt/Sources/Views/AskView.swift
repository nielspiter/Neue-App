import SwiftUI
import UIKit
import PhotoCore

/// „Fragen“ (Entwurf F2): große Frage, riesiges blaues Sprechfeld, darunter „Foto zeigen“ und „Schreiben“,
/// die gelbe Betrugs-Check-Leiste mit „Prüfen ›“ und der letzte Zettel mit Lochrand.
struct AskView: View {
    @Environment(CoreServices.self) private var core
    @Environment(NoteStore.self) private var store
    @Environment(Asker.self) private var asker
    @AppStorage(Prefs.askDraft) private var draft = ""
    @State private var speech = SpeechInput()
    @State private var images: [UIImage] = []
    @State private var panel: Panel? = nil
    @State private var showsMicIntro = false
    @State private var startAfterIntro = false
    @FocusState private var typing: Bool

    /// Welcher Bereich unter den zwei Knöpfen offen ist.
    enum Panel { case write, photo }

    let onShowScam: () -> Void

    init(onShowScam: @escaping () -> Void) {
        self.onShowScam = onShowScam
    }

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: Look.gap) {
                Text(T("ask.title"))
                    .font(Look.screenTitle)
                    .foregroundStyle(Look.ink)
                    .fixedSize(horizontal: false, vertical: true)
                    .accessibilityAddTraits(.isHeader)
                speakField
                if speech.isListening {
                    Text(speech.transcript.isEmpty ? T("ask.listening.hint") : speech.transcript)
                        .font(Look.lead)
                        .foregroundStyle(Look.ink)
                        .fixedSize(horizontal: false, vertical: true)
                        .boxed()
                }
                speechProblem
                choiceButtons
                Group {
                    if showsWrite { writeSection }
                    if showsPhoto { photoSection }
                    if showsWrite || showsPhoto { sendButton }
                }
                Group {
                    if asker.isWorking { WorkingLine() }
                    if let message = asker.errorMessage { NoticeLine(text: message) }
                }
                scamBar
                lastNote
                allowanceLine
            }
            .padding(.horizontal, Look.gutter)
            .padding(.top, 2)
            .padding(.bottom, Look.gap * 2)
        }
        .scrollDismissesKeyboard(.interactively)
        .onDisappear { speech.cancel() }
        .sheet(isPresented: $showsMicIntro, onDismiss: {
            if startAfterIntro {
                startAfterIntro = false
                startListening()
            }
        }) {
            MicIntroSheet(
                onContinue: { startAfterIntro = true; showsMicIntro = false },
                onCancel: { showsMicIntro = false }
            )
        }
    }

    private var showsWrite: Bool { panel == .write || !draft.isEmpty }
    private var showsPhoto: Bool { panel == .photo || !images.isEmpty }

    // MARK: Sprechfeld

    private var speakField: some View {
        Button {
            if speech.isListening {
                speech.stop()
            } else if SpeechBridge.needsAsking {
                typing = false
                showsMicIntro = true
            } else {
                startListening()
            }
        } label: {
            HStack(spacing: 16) {
                Image(systemName: speech.isListening ? "stop.fill" : "mic.fill")
                    .font(.system(size: 40, weight: .bold))
                    .foregroundStyle(Look.onHighlight)
                    .frame(width: 76, height: 100)
                    .background(Look.highlight)
                    .accessibilityHidden(true)
                VStack(alignment: .leading, spacing: 6) {
                    Text(speech.isListening ? T("ask.speak.stop") : T("ask.speak"))
                        .font(Look.display)
                        .lineLimit(1)
                        .minimumScaleFactor(0.6)
                    Text(speech.isListening ? T("ask.speak.stop.sub") : T("ask.speak.sub"))
                        .font(Look.body)
                        .fixedSize(horizontal: false, vertical: true)
                }
                .foregroundStyle(Look.onAccent)
                .frame(maxWidth: .infinity, alignment: .leading)
            }
            .multilineTextAlignment(.leading)
            .padding(18)
            .frame(maxWidth: .infinity, minHeight: Look.speakHeight, alignment: .leading)
            .background(speech.isListening ? Look.caution : Look.accent)
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .disabled(asker.isWorking)
        .accessibilityLabel(speech.isListening ? T("ask.speak.stop") : T("ask.speak"))
        .accessibilityHint(speech.isListening ? T("ask.speak.stop.sub") : T("ask.speak.sub"))
    }

    private func startListening() {
        typing = false
        speech.start(languageCode: AppLanguageChoice.resolvedCode) { text in
            guard !text.isEmpty else { return }
            draft = text
            send()
        }
    }

    @ViewBuilder
    private var speechProblem: some View {
        switch speech.status {
        case .denied: NoticeLine(text: T("ask.speak.denied"), color: Look.mute)
        case .unavailable: NoticeLine(text: T("ask.speak.unavailable"), color: Look.mute)
        default: EmptyView()
        }
    }

    // MARK: Foto zeigen / Schreiben

    private var choiceButtons: some View {
        ButtonPair {
            Button {
                panel = panel == .photo ? nil : .photo
            } label: {
                HStack(spacing: 8) {
                    Image(systemName: "camera")
                        .accessibilityHidden(true)
                    Text(T("ask.photo"))
                }
            }
            .buttonStyle(.wordOutlined)
            .accessibilityAddTraits(showsPhoto ? .isSelected : [])
        } second: {
            Button(T("ask.write")) {
                if panel == .write {
                    panel = nil
                    typing = false
                } else {
                    panel = .write
                    typing = true
                }
            }
            .buttonStyle(.wordOutlined)
            .accessibilityAddTraits(showsWrite ? .isSelected : [])
        }
    }

    private var writeSection: some View {
        TextField(T("ask.write.placeholder"), text: $draft, axis: .vertical)
            .font(Look.lead)
            .foregroundStyle(Look.ink)
            .lineLimit(2...8)
            .focused($typing)
            .padding(12)
            .background(Look.card)
            .overlay(Rectangle().stroke(Look.rule, lineWidth: Look.border))
            .submitLabel(.send)
    }

    private var photoSection: some View {
        VStack(alignment: .leading, spacing: Look.tight) {
            Text(T("ask.photo.sub"))
                .font(Look.small)
                .foregroundStyle(Look.mute)
                .fixedSize(horizontal: false, vertical: true)
            PhotoInput(images: $images, cameraTitle: T("photo.camera"), libraryTitle: T("photo.library"))
        }
    }

    private var sendButton: some View {
        Button(T("ask.send")) { send() }
            .buttonStyle(.word)
            .disabled(asker.isWorking || (draft.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty && images.isEmpty))
    }

    // MARK: Betrugs-Check-Leiste

    /// Gelbe Leiste: Titel, kurzer Satz und schwarzer Knopf „Prüfen ›“. Die ganze Leiste führt zum Betrugs-Check.
    private var scamBar: some View {
        Button(action: onShowScam) {
            ViewThatFits(in: .horizontal) {
                HStack(spacing: 10) {
                    scamBarText
                    scamBarKnob
                }
                VStack(alignment: .leading, spacing: 10) {
                    scamBarText
                    scamBarKnob
                }
            }
            .padding(.horizontal, 14)
            .padding(.vertical, 12)
            .frame(maxWidth: .infinity, alignment: .leading)
            .background(Look.highlight)
            .overlay(Rectangle().stroke(Look.rule, lineWidth: Look.border))
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(T("scam.title"))
        .accessibilityHint(T("ask.scamBar.text"))
        .accessibilityAddTraits(.isButton)
    }

    private var scamBarText: some View {
        VStack(alignment: .leading, spacing: 4) {
            Text(T("scam.title"))
                .font(Look.sectionTitle)
            Text(T("ask.scamBar.text"))
                .font(Look.body)
                .fixedSize(horizontal: false, vertical: true)
        }
        .foregroundStyle(Look.onHighlight)
        .frame(maxWidth: .infinity, alignment: .leading)
    }

    private var scamBarKnob: some View {
        Text(T("ask.scamBar.button"))
            .font(Look.button)
            .foregroundStyle(Look.highlight)
            .lineLimit(1)
            .padding(.horizontal, 14)
            .frame(minHeight: 52)
            .background(Look.onHighlight)
            .fixedSize()
    }

    // MARK: Letzter Zettel, Gratis-Fragen

    @ViewBuilder
    private var lastNote: some View {
        if let last = store.latest(.question) {
            Button {
                asker.path = [.note(last.id)]
            } label: {
                PaperNote {
                    VStack(alignment: .leading, spacing: 4) {
                        Text(T("ask.last", last.date.noteStamp))
                            .font(Look.small)
                            .foregroundStyle(Look.mute)
                            .fixedSize(horizontal: false, vertical: true)
                        Text(last.note.title.isEmpty ? last.question : last.note.title)
                            .font(Look.sectionTitle)
                            .foregroundStyle(Look.ink)
                            .multilineTextAlignment(.leading)
                            .fixedSize(horizontal: false, vertical: true)
                        if !last.note.shortAnswer.isEmpty {
                            Text(last.note.shortAnswer)
                                .font(Look.body)
                                .foregroundStyle(Look.ink)
                                .multilineTextAlignment(.leading)
                                .lineLimit(2)
                        }
                    }
                    .padding(.horizontal, 14)
                    .padding(.top, 8)
                    .padding(.bottom, 12)
                }
                .contentShape(Rectangle())
            }
            .buttonStyle(.plain)
            .accessibilityHint(T("notes.open"))
        }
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
        let request = AskRequest(mode: .question, text: draft, images: PhotoInput.jpegs(images))
        asker.ask(request, core: core, store: store) {
            draft = ""
            images = []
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
