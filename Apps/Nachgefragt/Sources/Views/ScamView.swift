import SwiftUI
import UIKit
import PhotoCore

/// „Betrugs-Check“, Einstieg (Entwurf B5): große Frage, vier Wege (Bildschirmfoto zeigen, mit Kamera abfotografieren,
/// Anruf erzählen, Text einfügen), kurze Anleitung fürs Bildschirmfoto, zuletzt geprüft mit Mini-Stempel.
/// Das Ergebnis (Entwurf B2) zeigt `NoteScreen`.
struct ScamView: View {
    @Environment(CoreServices.self) private var core
    @Environment(NoteStore.self) private var store
    @Environment(Asker.self) private var asker
    @AppStorage(Prefs.scamDraft) private var draft = ""
    @State private var images: [UIImage] = []
    @State private var speech = SpeechInput()
    @State private var showsText = false
    @FocusState private var typing: Bool

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: Look.gap) {
                Text(T("scam.question"))
                    .font(Look.screenTitle)
                    .foregroundStyle(Look.ink)
                    .fixedSize(horizontal: false, vertical: true)
                    .accessibilityAddTraits(.isHeader)

                VStack(spacing: Look.tight) {
                    PhotoInput(images: $images, cameraTitle: T("scam.camera"), libraryTitle: T("scam.screenshot"), stacked: true)
                    callButton
                    if !showsTextArea {
                        Button(T("scam.text")) {
                            showsText = true
                            typing = true
                        }
                        .buttonStyle(.wordOutlined)
                    }
                }

                if speech.isListening {
                    Text(speech.transcript.isEmpty ? T("scam.call.hint") : speech.transcript)
                        .font(Look.lead)
                        .foregroundStyle(Look.ink)
                        .fixedSize(horizontal: false, vertical: true)
                        .boxed()
                }
                speechProblem

                if showsTextArea { textArea }

                if !images.isEmpty || !draft.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty {
                    Button(T("scam.check")) { check() }
                        .buttonStyle(.word)
                        .disabled(asker.isWorking)
                }

                Group {
                    if asker.isWorking { WorkingLine() }
                    if let message = asker.errorMessage { NoticeLine(text: message) }
                }

                VStack(alignment: .leading, spacing: 4) {
                    Text(T("scam.howto.title"))
                        .font(Look.bodyStrong)
                    Text(T("scam.howto.text"))
                        .font(Look.body)
                        .fixedSize(horizontal: false, vertical: true)
                }
                .foregroundStyle(Look.ink)
                .boxed(fill: Look.card)

                SideBarBox(bar: Look.highlight, fill: Look.card, framed: false) {
                    Text(T("scam.never"))
                        .font(Look.bodyStrong)
                        .foregroundStyle(Look.ink)
                        .fixedSize(horizontal: false, vertical: true)
                }

                recentChecks
            }
            .padding(.horizontal, Look.gutter)
            .padding(.top, 2)
            .padding(.bottom, Look.gap * 2)
        }
        .scrollDismissesKeyboard(.interactively)
        .onDisappear { speech.cancel() }
    }

    private var showsTextArea: Bool { showsText || !draft.isEmpty }

    // MARK: Anruf erzählen

    private var callButton: some View {
        Button {
            if speech.isListening {
                speech.stop()
            } else {
                typing = false
                speech.start(languageCode: AppLanguageChoice.resolvedCode) { text in
                    guard !text.isEmpty else { return }
                    draft = text
                    check()
                }
            }
        } label: {
            HStack(spacing: 8) {
                Image(systemName: speech.isListening ? "stop.fill" : "mic.fill")
                    .accessibilityHidden(true)
                Text(speech.isListening ? T("ask.speak.stop") : T("scam.call"))
            }
        }
        .buttonStyle(speech.isListening ? WordButtonStyle(kind: .danger) : WordButtonStyle(kind: .outlined))
        .disabled(asker.isWorking)
    }

    @ViewBuilder
    private var speechProblem: some View {
        switch speech.status {
        case .denied: NoticeLine(text: T("ask.speak.denied"), color: Look.mute)
        case .unavailable: NoticeLine(text: T("ask.speak.unavailable"), color: Look.mute)
        default: EmptyView()
        }
    }

    // MARK: Text einfügen

    private var textArea: some View {
        VStack(alignment: .leading, spacing: Look.tight) {
            Text(T("scam.text"))
                .font(Look.sectionTitle)
                .foregroundStyle(Look.ink)
            TextField(T("scam.text.placeholder"), text: $draft, axis: .vertical)
                .font(Look.lead)
                .foregroundStyle(Look.ink)
                .lineLimit(3...10)
                .focused($typing)
                .padding(12)
                .background(Look.card)
                .overlay(Rectangle().stroke(Look.rule, lineWidth: Look.border))
            // Einfügen ohne Rückfrage des Systems: Apples Einfügen-Knopf.
            PasteButton(payloadType: String.self) { strings in
                if let text = strings.first { draft = text }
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
                ForEach(recent) { zettel in
                    NoteRow(zettel: zettel, showsDay: true) { asker.path = [.note(zettel.id)] }
                }
            }
            .padding(.top, Look.tight)
        }
    }

    private func check() {
        typing = false
        let request = AskRequest(mode: .scam, text: draft, images: PhotoInput.jpegs(images))
        asker.ask(request, core: core, store: store) {
            draft = ""
            images = []
            showsText = false
        }
    }
}

/// Großer Stempel „Vorsicht / Unklar / Wohl harmlos“ mit Satz darunter. Wort statt Ring oder Ampel-Symbol.
struct VerdictStamp: View {
    let verdict: ScamVerdict

    var body: some View {
        VStack(alignment: .trailing, spacing: 2) {
            Stamp(text: Self.title(verdict), color: Self.color(verdict))
            Text(Self.subtitle(verdict))
                .font(Look.bodyStrong)
                .foregroundStyle(Self.color(verdict))
                .multilineTextAlignment(.trailing)
                .fixedSize(horizontal: false, vertical: true)
        }
        .accessibilityElement(children: .combine)
    }

    static func title(_ verdict: ScamVerdict) -> String {
        switch verdict {
        case .caution: return T("stamp.caution")
        case .likelyHarmless: return T("stamp.harmless")
        case .unclear, .none: return T("stamp.unclear")
        }
    }

    static func subtitle(_ verdict: ScamVerdict) -> String {
        switch verdict {
        case .caution: return T("stamp.caution.sub")
        case .likelyHarmless: return T("stamp.harmless.sub")
        case .unclear, .none: return T("stamp.unclear.sub")
        }
    }

    static func color(_ verdict: ScamVerdict) -> Color {
        switch verdict {
        case .caution: return Look.caution
        case .likelyHarmless: return Look.harmless
        case .unclear, .none: return Look.unclear
        }
    }
}
