import SwiftUI
import UIKit
import PhotoCore

/// „Betrugs-Check“, Einstieg: ein Hauptknopf (Bildschirmfoto), darunter drei Wege als Zeilen, die eine Regel, die immer gilt,
/// und Hilfe, wenn schon etwas passiert ist. Das Ergebnis zeigt `NoteScreen`.
struct ScamView: View {
    @Environment(CoreServices.self) private var core
    @Environment(NoteStore.self) private var store
    @Environment(Asker.self) private var asker
    @AppStorage(Prefs.scamDraft) private var draft = ""
    @State private var picking = PhotoPicking()
    @State private var speech = SpeechInput()
    @State private var showsText = false
    @State private var showsHowTo = false
    @State private var showsMicIntro = false
    @State private var showsAftermath = false
    @FocusState private var typing: Bool

    var body: some View {
        @Bindable var asker = asker
        ScrollView {
            VStack(alignment: .leading, spacing: Look.gap) {
                Text(T("scam.question"))
                    .font(Look.screenTitle)
                    .foregroundStyle(Look.ink)
                    .fixedSize(horizontal: false, vertical: true)
                    .accessibilityAddTraits(.isHeader)
                ways
                SpeechStatusView(speech: speech, hint: T("scam.call.hint"))
                if showsTextArea { textArea }
                if !asker.scamPhotos.isEmpty || picking.isLoading || picking.problem != nil {
                    PhotoStrip(images: $asker.scamPhotos, picking: picking)
                }
                checkButton
                Group {
                    if asker.isWorking { WorkingLine() }
                    if let message = asker.errorMessage { NoticeLine(text: message) }
                }
                advice
                recentChecks
            }
            .padding(.horizontal, Look.gutter)
            .padding(.top, 2)
            .padding(.bottom, Look.gap * 2)
        }
        .scrollDismissesKeyboard(.interactively)
        .photoSources($picking, images: $asker.scamPhotos)
        .speechSupport(speech, asksFirst: $showsMicIntro, start: startListening)
        .sheet(isPresented: $showsAftermath) { AftermathSheet() }
        .onAppear { if ScreenshotSupport.showsAftermath { showsAftermath = true } }
    }

    private var showsTextArea: Bool { showsText || !draft.isEmpty }
    private var isFull: Bool { asker.scamPhotos.count >= PhotoPicking.maxPhotos }

    @ViewBuilder
    private var advice: some View {
        howTo
        Text(T("scam.never"))
            .font(Look.lead)
            .foregroundStyle(Look.ink)
            .fixedSize(horizontal: false, vertical: true)
        ActionRow(symbol: "exclamationmark.triangle", title: T("after.row")) { showsAftermath = true }
            .overlay(alignment: .top) { Rectangle().fill(Look.rule).frame(height: Look.hairline) }
    }

    // MARK: Wege

    private var ways: some View {
        VStack(spacing: 4) {
            Button(T("scam.screenshot")) { picking.openLibrary() }
                .buttonStyle(.word)
                .disabled(isFull || asker.isWorking)
            ActionRow(symbol: "camera", title: T("scam.camera")) { picking.openCamera() }
                .disabled(isFull || asker.isWorking)
            if speech.isListening {
                Button(T("ask.speak.stop")) { speech.stop() }
                    .buttonStyle(.wordDanger)
                    .padding(.vertical, 6)
            } else {
                ActionRow(symbol: "phone", title: T("scam.call"), action: tellAboutCall)
                    .disabled(asker.isWorking || speech.isBusy)
            }
            ActionRow(symbol: "doc.on.clipboard", title: T("scam.text"), showsLine: false) {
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
            if byUser { check() }
        }
    }

    @ViewBuilder
    private var checkButton: some View {
        if !asker.scamPhotos.isEmpty || !draft.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty {
            Button(T("scam.check")) { check() }
                .buttonStyle(.word)
                .disabled(asker.isWorking || picking.isLoading || speech.isBusy)
        }
    }

    private var howTo: some View {
        VStack(alignment: .leading, spacing: 4) {
            Button { showsHowTo.toggle() } label: {
                Text(T("scam.howto.title"))
                    .font(Look.bodyStrong)
                    .foregroundStyle(Look.accent)
                    .multilineTextAlignment(.leading)
                    .fixedSize(horizontal: false, vertical: true)
                    .frame(minHeight: 44, alignment: .leading)
                    .contentShape(Rectangle())
            }
            .buttonStyle(.plain)
            .accessibilityAddTraits(showsHowTo ? .isSelected : [])
            if showsHowTo {
                Text(T("scam.howto.text"))
                    .font(Look.body)
                    .foregroundStyle(Look.ink)
                    .fixedSize(horizontal: false, vertical: true)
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
                .padding(14)
                .background(Look.card)
                .cardFrame()
            // Einfügen ohne Rückfrage des Systems: Apples Einfügen-Knopf.
            PasteButton(payloadType: String.self) { strings in
                guard let text = strings.first else { return }
                Task { @MainActor in draft = text }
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
                ForEach(recent) { zettel in
                    NoteRow(zettel: zettel, showsDay: true) { asker.path = [.note(zettel.id)] }
                }
            }
            .padding(.top, Look.tight)
        }
    }

    private func check() {
        typing = false
        let request = AskRequest(mode: .scam, text: draft, images: PhotoPicking.jpegs(asker.scamPhotos))
        asker.ask(request, core: core, store: store) {
            draft = ""
            asker.scamPhotos = []
            showsText = false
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
                            .font(Look.small)
                            .foregroundStyle(Look.mute)
                    }
                    if let call = person.callURL {
                        CallButton(title: T("scam.callTrusted", person.displayName), url: call, kind: .outlined)
                    }
                    Text(T("after.offline"))
                        .font(Look.small)
                        .foregroundStyle(Look.mute)
                }
                .fixedSize(horizontal: false, vertical: true)
                .padding(Look.gutter)
            }
            Button(T("common.close")) { dismiss() }
                .buttonStyle(.wordOutlined)
                .padding(Look.gutter)
        }
        .background(Look.paper.ignoresSafeArea())
    }
}
