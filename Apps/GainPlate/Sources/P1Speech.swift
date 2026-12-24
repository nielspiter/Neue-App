import SwiftUI
import Speech
import AVFoundation
import PhotoCore

/// Paket P1 Nr. 8: eigener Mikrofon-Knopf beim Beschreiben. Die Sprache wird mit der Spracherkennung von Apple
/// nur auf dem iPhone in Text umgewandelt (`requiresOnDeviceRecognition`); Ton und Text gehen dabei nirgendwohin.
/// Erst „Schätzen“ schickt den fertigen Text wie bisher getippten Text (Datenblatt in APP.md).
@MainActor
final class OnDeviceDictation: ObservableObject {
    enum Phase: Equatable { case idle, listening, denied, unavailable }

    @Published private(set) var phase: Phase = .idle
    @Published private(set) var transcript = ""

    private let recognizer: SFSpeechRecognizer?
    private let engine = AVAudioEngine()
    private var request: SFSpeechAudioBufferRecognitionRequest?
    private var task: SFSpeechRecognitionTask?

    init(locale: Locale = .current) {
        recognizer = SFSpeechRecognizer(locale: locale) ?? SFSpeechRecognizer()
    }

    /// Kann dieses iPhone die Sprache ohne Netz erkennen? Sonst bleibt der Knopf weg (kein Weg über Apples Server).
    var isSupported: Bool { recognizer?.supportsOnDeviceRecognition ?? false }

    func toggle() async {
        if phase == .listening { stop() } else { await start() }
    }

    func start() async {
        guard let recognizer, recognizer.supportsOnDeviceRecognition, recognizer.isAvailable else {
            phase = .unavailable
            return
        }
        let speechAllowed: Bool = await withCheckedContinuation { (continuation: CheckedContinuation<Bool, Never>) in
            SFSpeechRecognizer.requestAuthorization { status in
                continuation.resume(returning: status == .authorized)
            }
        }
        let micAllowed: Bool = await AVAudioApplication.requestRecordPermission()
        guard speechAllowed, micAllowed else {
            phase = .denied
            return
        }
        transcript = ""
        do {
            let session = AVAudioSession.sharedInstance()
            try session.setCategory(.record, mode: .measurement, options: .duckOthers)
            try session.setActive(true, options: .notifyOthersOnDeactivation)
            let newRequest = SFSpeechAudioBufferRecognitionRequest()
            newRequest.requiresOnDeviceRecognition = true
            newRequest.shouldReportPartialResults = true
            let input = engine.inputNode
            let format = input.outputFormat(forBus: 0)
            input.removeTap(onBus: 0)
            input.installTap(onBus: 0, bufferSize: 1024, format: format, block: Self.tap(into: newRequest))
            engine.prepare()
            try engine.start()
            request = newRequest
            phase = .listening
            task = recognizer.recognitionTask(with: newRequest, resultHandler: Self.handler { [weak self] text, finished in
                guard let self else { return }
                if let text { self.transcript = text }
                if finished { self.stop() }
            })
        } catch {
            stop()
            phase = .unavailable
        }
    }

    /// Ton-Abgriff außerhalb des Haupt-Threads: reicht die Puffer nur an die Erkennung auf dem iPhone weiter.
    nonisolated private static func tap(into request: SFSpeechAudioBufferRecognitionRequest)
        -> @Sendable (AVAudioPCMBuffer, AVAudioTime) -> Void {
        { buffer, _ in request.append(buffer) }
    }

    /// Ergebnis der Erkennung (kommt auf einem anderen Thread) als Text zurück auf den Haupt-Thread.
    nonisolated private static func handler(
        _ onMain: @escaping @MainActor (String?, Bool) -> Void
    ) -> @Sendable (SFSpeechRecognitionResult?, Error?) -> Void {
        { result, error in
            let text: String? = result?.bestTranscription.formattedString
            let finished: Bool = (result?.isFinal ?? false) || error != nil
            Task { @MainActor in onMain(text, finished) }
        }
    }

    func stop() {
        if engine.isRunning {
            engine.stop()
            engine.inputNode.removeTap(onBus: 0)
        }
        request?.endAudio()
        request = nil
        task = nil
        try? AVAudioSession.sharedInstance().setActive(false, options: .notifyOthersOnDeactivation)
        if phase == .listening { phase = .idle }
    }
}

/// Mikrofon-Knopf unter dem Beschreiben-Feld. Hängt das Gesprochene an den Text an (höchstens `limit` Zeichen).
struct DictationButton: View {
    @Environment(\.theme) private var theme
    @Binding var text: String
    let limit: Int
    @StateObject private var dictation = OnDeviceDictation()
    @AppStorage(EntryPrefs.micKey) private var showsMic = true
    /// Text vor dem Sprechen; das Gesprochene kommt dahinter.
    @State private var prefix = ""

    var body: some View {
        if showsMic && dictation.isSupported {
            VStack(alignment: .leading, spacing: 4) {
                Button {
                    if dictation.phase != .listening {
                        prefix = text.trimmingCharacters(in: .whitespacesAndNewlines)
                    }
                    Haptics.tick()
                    Task { await dictation.toggle() }
                } label: {
                    Label(dictation.phase == .listening ? T("p1.mic.stop") : T("p1.mic.start"),
                          systemImage: dictation.phase == .listening ? "stop.circle.fill" : "mic.fill")
                        .font(GPText.section.font)
                        .foregroundStyle(dictation.phase == .listening ? theme.accent : Color.primary)
                        .frame(minHeight: 36)
                }
                .buttonStyle(.borderless)
                .accessibilityHint(T("p1.mic.hint"))
                switch dictation.phase {
                case .listening:
                    Text(T("p1.mic.listening")).font(GPText.caption.font).foregroundStyle(Color.surfaceSecondary)
                case .denied:
                    Text(T("p1.mic.denied")).font(GPText.caption.font).foregroundStyle(Color.surfaceSecondary)
                        .fixedSize(horizontal: false, vertical: true)
                case .unavailable:
                    Text(T("p1.mic.unavailable")).font(GPText.caption.font).foregroundStyle(Color.surfaceSecondary)
                        .fixedSize(horizontal: false, vertical: true)
                case .idle:
                    EmptyView()
                }
            }
            .onChange(of: dictation.transcript) { _, spoken in
                guard !spoken.isEmpty else { return }
                text = DictationText.merged(prefix: prefix, spoken: spoken, limit: limit)
            }
            .onDisappear { dictation.stop() }
        }
    }
}

/// Getippter Text und Gesprochenes zusammen, gekürzt auf die Feldlänge.
enum DictationText {
    static func merged(prefix: String, spoken: String, limit: Int) -> String {
        let said = spoken.trimmingCharacters(in: .whitespacesAndNewlines)
        let joined = prefix.isEmpty ? said : (said.isEmpty ? prefix : prefix + " " + said)
        return String(joined.prefix(max(limit, 0)))
    }
}
