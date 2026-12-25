import AVFoundation
import Speech
import SwiftUI
import PhotoCore

/// Die beiden Erlaubnisse, nach denen iOS vor der ersten Aufnahme fragt.
struct OpenQuestions: Equatable {
    var microphone: Bool
    var speech: Bool

    var isEmpty: Bool { !microphone && !speech }
    static let both = OpenQuestions(microphone: true, speech: true)

    /// Was iOS noch nicht gefragt hat.
    static var current: OpenQuestions {
        #if DEBUG
        // Tests und Bilder mit nachgebautem Mikrofon fragen nicht.
        if UserDefaults.standard.string(forKey: "qaMic") != nil { return OpenQuestions(microphone: false, speech: false) }
        #endif
        return OpenQuestions(microphone: AVAudioApplication.shared.recordPermission == .undetermined,
                             speech: SFSpeechRecognizer.authorizationStatus() == .notDetermined)
    }

    /// Stellt Apples Fragen nacheinander. Auch nach einem Nein geht es weiter; der Aufnahme-Bildschirm sagt dann, was fehlt.
    @MainActor
    func ask() async {
        if microphone { _ = await MicrophoneInput().requestPermission() }
        if speech { _ = await SystemSpeech().authorize() }
    }
}

/// Was die beiden Fragen bedeuten, am Faden der Aufnahme aufgereiht (Einstieg, Schritt 3, und wenn später eine Erlaubnis fehlt).
/// Der Punkt ist noch grau: Aufgenommen wird erst nach dem Einverständnis.
struct QuestionsOnThread: View {
    let questions: OpenQuestions
    private typealias P = AppRecipe.Palette

    private static let band = Band(spans: [Band.Span(start: 0, end: 5, voice: .unknown), Band.Span(start: 5, end: 13, voice: .unknown),
                                           Band.Span(start: 14, end: 23, voice: .unknown)], marks: [], duration: 60)

    var body: some View {
        VStack(alignment: .leading, spacing: 26) {
            if questions.microphone { question(T("q.ask.mic"), T("q.ask.mic.body")) }
            if questions.speech { question(T("q.ask.speech"), T("q.ask.speech.body")) }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(.top, 84)
        .padding(.leading, 22)
        .background { RecordingTrack(band: Self.band, elapsed: 23, span: 60) }
    }

    private func question(_ title: String, _ text: String) -> some View {
        VStack(alignment: .leading, spacing: 3) {
            Text(title).paperHeading()
            Text(text).font(.body).foregroundStyle(P.muted)
        }
        .fixedSize(horizontal: false, vertical: true)
        .accessibilityElement(children: .combine)
    }
}

/// Fehlt später eine der beiden Erlaubnisse noch: dieselbe Erklärung ohne Zählung und Preis, nur mit der offenen Frage.
struct QuestionsPage: View {
    let questions: OpenQuestions
    let onDone: () -> Void
    let onCancel: () -> Void
    @State private var isAsking = false
    private typealias P = AppRecipe.Palette

    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            Button(action: onCancel) {
                Image(systemName: "xmark").font(.body.weight(.semibold)).foregroundStyle(P.ink)
                    .iconSize()
                    .frame(width: 44, height: 44, alignment: .leading).contentShape(Rectangle())
            }
            .buttonStyle(.plain)
            .accessibilityLabel(T("rec.close"))
            .padding(.horizontal, AppRecipe.margin)
            ScrollView {
                VStack(alignment: .leading, spacing: 34) {
                    PageTitle(text: questions == .both ? T("q.ask.two") : T("q.ask.one"))
                    QuestionsOnThread(questions: questions)
                }
                .padding(.horizontal, AppRecipe.margin)
                .padding(.top, 8).padding(.bottom, 24)
            }
            .scrollBounceBehavior(.basedOnSize)
            Button(T("q.next")) {
                isAsking = true
                Task { await questions.ask(); onDone() }
            }
            .buttonStyle(PillButtonStyle())
            .disabled(isAsking)
            .padding(.horizontal, AppRecipe.margin)
            .padding(.bottom, ScreenEdge.gap(46))
        }
        .pageText()
        .background(P.paper.ignoresSafeArea())
    }
}

/// Große Überschrift auf Einstieg und Bezahlseite (36/42).
struct PageTitle: View {
    let text: String

    var body: some View {
        Text(text)
            .font(AppRecipe.Typo.gantari(36, .semibold, relativeTo: .largeTitle))
            .foregroundStyle(AppRecipe.Palette.ink)
            .fixedSize(horizontal: false, vertical: true)
            // Schon in der Grundgröße groß: So bleibt auch „automaticamente“ in einer Zeile, und der Titel ist größer als der Text.
            .dynamicTypeSize(...DynamicTypeSize.xxxLarge)
            .accessibilityAddTraits(.isHeader)
    }
}

/// „Sind alle einverstanden?“ vor jeder Aufnahme, mit einem Satz zum Vorlesen. „Ja, aufnehmen“ startet sofort.
struct ConsentSheet: View {
    let onConfirm: () -> Void
    let onCancel: () -> Void
    @Environment(\.dynamicTypeSize) private var typeSize
    @State private var height: CGFloat = 396
    private typealias P = AppRecipe.Palette

    var body: some View {
        VStack(spacing: 0) {
            ScrollView {
                content
                    .background { GeometryReader { geo in Color.clear.preference(key: HeightKey.self, value: geo.size.height) } }
            }
            .scrollBounceBehavior(.basedOnSize)
            VStack(spacing: 6) {
                Button(T("consent.go"), action: onConfirm)
                    .buttonStyle(PillButtonStyle())
                    .accessibilityIdentifier("consent.go")
                Button(action: onCancel) {
                    Text(T("common.cancel"))
                        .font(AppRecipe.Typo.gantari(17, .semibold, relativeTo: .headline)).foregroundStyle(P.ink)
                        .frame(maxWidth: .infinity, minHeight: 48)
                        .contentShape(Rectangle())
                }
                .buttonStyle(.plain)
            }
            .dynamicTypeSize(...DynamicTypeSize.accessibility2)
            .padding(.horizontal, AppRecipe.margin)
            .padding(.top, 8)
            .padding(.bottom, 4)
        }
        .pageText()
        .onPreferenceChange(HeightKey.self) { height = max(396, $0 + 160) }
        .background(P.paper.ignoresSafeArea())
        .presentationDetents(typeSize.isAccessibilitySize ? [.large] : [.height(height)])
        .presentationCornerRadius(36)
        .presentationDragIndicator(.visible)
        .presentationBackground(P.paper)
    }

    private var content: some View {
        VStack(alignment: .leading, spacing: 0) {
            Text(T("consent.title"))
                .font(AppRecipe.Typo.gantari(28, .semibold, relativeTo: .title)).foregroundStyle(P.ink)
                .bigTitle()
            Text(AppLanguageChoice.quoted(T("q.consent.phrase")))
                .font(AppRecipe.Typo.gantari(22, .regular, relativeTo: .title2)).foregroundStyle(P.ink)
                .lineSpacing(3)
                .quietText()
                .fixedSize(horizontal: false, vertical: true)
                .padding(.leading, 15)
                .overlay(alignment: .leading) { RoundedRectangle(cornerRadius: 1.5).fill(P.voice2).frame(width: 3).padding(.vertical, 4) }
                .padding(.top, 20)
            Text(T("consent.body")).font(.body).foregroundStyle(P.muted)
                .fixedSize(horizontal: false, vertical: true)
                .padding(.top, 22)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(.horizontal, AppRecipe.margin)
        .padding(.top, 38)
        .padding(.bottom, 16)
    }

    private struct HeightKey: PreferenceKey {
        static let defaultValue: CGFloat = 0
        static func reduce(value: inout CGFloat, nextValue: () -> CGFloat) { value = max(value, nextValue()) }
    }
}
