import SwiftUI
import UIKit
import PhotoCore

/// „Fragen“: riesiger Sprechknopf, darunter Schreiben, Foto zeigen und der letzte Zettel.
struct AskView: View {
    @Environment(CoreServices.self) private var core
    @Environment(NoteStore.self) private var store
    @Environment(Asker.self) private var asker
    @AppStorage(Prefs.askDraft) private var draft = ""
    @State private var speech = SpeechInput()
    @State private var images: [UIImage] = []
    @FocusState private var typing: Bool

    let onShowNotes: () -> Void

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: Look.gap) {
                speakButton
                if speech.isListening {
                    Text(speech.transcript.isEmpty ? T("ask.listening.hint") : speech.transcript)
                        .font(Look.lead)
                        .foregroundStyle(Look.ink)
                        .fixedSize(horizontal: false, vertical: true)
                        .boxed()
                }
                speechProblem
                writeSection
                photoSection
                sendButton
                if asker.isWorking { WorkingLine() }
                if let message = asker.errorMessage { NoticeLine(text: message) }
                allowanceLine
                lastNote
            }
            .padding(.horizontal, Look.gutter)
            .padding(.bottom, Look.gap * 2)
        }
        .scrollDismissesKeyboard(.interactively)
        .onDisappear { speech.cancel() }
    }

    // MARK: Teile

    private var speakButton: some View {
        Button {
            if speech.isListening {
                speech.stop()
            } else {
                typing = false
                speech.start(languageCode: AppLanguageChoice.resolvedCode) { text in
                    guard !text.isEmpty else { return }
                    draft = text
                    send()
                }
            }
        } label: {
            VStack(spacing: 6) {
                Text(speech.isListening ? T("ask.speak.stop") : T("ask.speak"))
                    .font(Look.speakButton)
                Text(speech.isListening ? T("ask.speak.stop.sub") : T("ask.speak.sub"))
                    .font(Look.body)
            }
            .multilineTextAlignment(.center)
            .foregroundStyle(Look.onAccent)
            .frame(maxWidth: .infinity, minHeight: Look.speakHeight)
            .padding(.vertical, 12)
            .background(speech.isListening ? Look.caution : Look.accent, in: RoundedRectangle(cornerRadius: Look.radius))
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .disabled(asker.isWorking)
        .accessibilityHint(T("ask.speak.sub"))
    }

    @ViewBuilder
    private var speechProblem: some View {
        switch speech.status {
        case .denied: NoticeLine(text: T("ask.speak.denied"), color: Look.mute)
        case .unavailable: NoticeLine(text: T("ask.speak.unavailable"), color: Look.mute)
        default: EmptyView()
        }
    }

    private var writeSection: some View {
        VStack(alignment: .leading, spacing: Look.tight) {
            Text(T("ask.write"))
                .font(Look.sectionTitle)
                .foregroundStyle(Look.ink)
            TextField(T("ask.write.placeholder"), text: $draft, axis: .vertical)
                .font(Look.lead)
                .foregroundStyle(Look.ink)
                .lineLimit(2...8)
                .focused($typing)
                .padding(12)
                .background(Look.field, in: RoundedRectangle(cornerRadius: Look.radius))
                .overlay(RoundedRectangle(cornerRadius: Look.radius).stroke(Look.rule, lineWidth: Look.border))
                .submitLabel(.send)
        }
    }

    private var photoSection: some View {
        VStack(alignment: .leading, spacing: Look.tight) {
            Text(T("ask.photo"))
                .font(Look.sectionTitle)
                .foregroundStyle(Look.ink)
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

    @ViewBuilder
    private var allowanceLine: some View {
        if let left = asker.freeLeftToday(core: core) {
            Text(T("ask.freeLeft", left, DailyAllowance.freePerDay))
                .font(Look.small)
                .foregroundStyle(Look.mute)
                .fixedSize(horizontal: false, vertical: true)
        }
    }

    @ViewBuilder
    private var lastNote: some View {
        if let last = store.latest(.question) {
            VStack(alignment: .leading, spacing: Look.tight) {
                Text(T("ask.last"))
                    .font(Look.sectionTitle)
                    .foregroundStyle(Look.ink)
                NoteRow(zettel: last) { asker.path = [.note(last.id)] }
                Button(T("ask.allNotes"), action: onShowNotes)
                    .buttonStyle(.wordOutlined)
            }
            .padding(.top, Look.gap)
        }
    }

    // MARK: Abschicken

    private func send() {
        typing = false
        let request = AskRequest(mode: .question, text: draft, images: PhotoInput.jpegs(images))
        asker.ask(request, core: core, store: store) {
            draft = ""
            images = []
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
