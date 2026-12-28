import AVFoundation
import SwiftUI

extension Recorder {
    /// Aufnahme für den Bildschirm. Startargumente (nur Debug, für Tests und Bilder): `-qaMic tone|denied` ersetzt das Mikrofon,
    /// `-qaSpeech denied` lehnt die Spracherkennung ab, `-qaStorage full` meldet einen vollen Speicher.
    static func forScreen() -> Recorder {
        let defaults = UserDefaults.standard
        if defaults.bool(forKey: "shotRecord") { return demo() }
        #if DEBUG
        let mic = defaults.string(forKey: "qaMic"), speech = defaults.string(forKey: "qaSpeech")
        let isFull = defaults.string(forKey: "qaStorage") == "full"
        if mic != nil || speech != nil || isFull {
            // Mit nachgebautem Mikrofon wird auch die Erkennung nachgebaut: Die echte ließe Apples Frage offen stehen, und die liegt dann
            // über jedem weiteren Bild.
            let engine: (any SpeechEngine)? = speech == "denied" ? QASpeech(isAllowed: false) : mic != nil ? QASpeech(isAllowed: true) : nil
            return Recorder(input: mic.map { QAInput(allowed: $0 != "denied") }, speech: engine,
                            freeBytes: { isFull ? 10_000_000 : Storage.freeBytes() })
        }
        #endif
        return Recorder(display: LiveRecording())
    }
}

#if DEBUG
/// Mikrofon ohne Gerät: ein leiser Ton statt eines Gesprächs (der Simulator in der Prüfung hat keines).
@MainActor
final class QAInput: AudioInput {
    var onConfigurationChange: (@MainActor () -> Void)?
    var isHealthy: Bool { timer != nil }
    private let allowed: Bool
    private var timer: Timer?

    init(allowed: Bool) { self.allowed = allowed }

    func requestPermission() async -> Bool { allowed }
    func activate() throws {}
    func deactivate() {}
    func stop() { timer?.invalidate(); timer = nil }
    func start(_ handler: @escaping @Sendable (AVAudioPCMBuffer) -> Void) throws {
        stop()
        timer = Timer.scheduledTimer(withTimeInterval: 0.1, repeats: true) { _ in
            let frames = AVAudioFrameCount(AudioTap.sampleRate / 10)
            guard let buffer = AVAudioPCMBuffer(pcmFormat: AudioTap.format, frameCapacity: frames), let data = buffer.floatChannelData else { return }
            buffer.frameLength = frames
            let step: Float = 2 * Float.pi * 220 / Float(AudioTap.sampleRate)
            for frame in 0..<Int(frames) { data[0][frame] = 0.02 * sin(Float(frame) * step) }
            handler(buffer)
        }
    }
}

/// Bildschirmfotos (`-shotDay`): Dort stellt die App nie eine Frage des Systems.
enum PhotoMode {
    static var isOn: Bool { UserDefaults.standard.string(forKey: "shotDay") != nil }
}

/// Deckt beim Start alles leer zu, bis die Ansicht fertig ist und das Gerät wieder zügig antwortet. Auf langsamen Macs entstand das Bild
/// sonst zu früh: Startseite statt Suche, Abschrift noch am Anfang. Ein leeres Bild erkennt das Foto-Skript und wartet weiter.
@MainActor
final class PhotoCurtain {
    static let shared = PhotoCurtain()
    private var window: UIWindow?
    private var hasRun = false

    func cover() {
        guard PhotoMode.isOn, !hasRun,
              let scene = UIApplication.shared.connectedScenes.compactMap({ $0 as? UIWindowScene }).first else { return }
        hasRun = true
        let window = UIWindow(windowScene: scene)
        window.windowLevel = .alert + 1
        window.isUserInteractionEnabled = false
        let page = UIViewController()
        page.view.backgroundColor = .systemBackground
        window.rootViewController = page
        window.isHidden = false
        self.window = window
        Task { @MainActor in
            var calm = 0
            let start = Date.now
            // Anderthalb Sekunden lang ohne Stocken, höchstens 14 Sekunden.
            while calm < 15, Date.now.timeIntervalSince(start) < 14 {
                let tick = Date.now
                try? await Task.sleep(for: .milliseconds(100))
                calm = Date.now.timeIntervalSince(tick) < 0.2 ? calm + 1 : 0
            }
            self.window?.isHidden = true
            self.window = nil
        }
    }
}

/// Erkennung ohne Gerät und ohne Apples Frage: abgelehnt, oder erlaubt, aber ohne Sprache.
@MainActor
final class QASpeech: SpeechEngine {
    private let isAllowed: Bool
    init(isAllowed: Bool) { self.isAllowed = isAllowed }
    func authorize() async -> Bool { isAllowed }
    func prepare(languageCode: String) async -> Bool { false }
    func makeSession(offset: Double, onUpdate: @escaping @Sendable (RecognitionUpdate) -> Void) -> (any SpeechSession)? { nil }
}

/// Prüft im Simulator, ob eine wirklich gesprochene Datei durch `FileTranscriber` läuft (`-qaSpeechFile YES`): Der Text
/// (Grimm, Lincoln: gemeinfrei) wird mit der Sprachausgabe von iOS gesprochen, gespeichert und wieder abgeschrieben.
struct QASpeechFileView: View {
    @State private var result = "läuft"

    var body: some View {
        Text(result)
            .padding()
            .accessibilityIdentifier("qa.speech")
            .task { result = await Self.check() }
    }

    private static let texts = [
        ("de-DE", "Es war einmal ein kleines süßes Mädchen, das hatte jedermann lieb, der sie nur ansah, am allerliebsten aber ihre Großmutter, die wusste gar nicht, was sie alles dem Kinde geben sollte."),
        ("en-US", "Four score and seven years ago our fathers brought forth on this continent a new nation, conceived in liberty, and dedicated to the proposition that all men are created equal.")
    ]

    private static func check() async -> String {
        guard await SystemSpeech().authorize() else { return "Ergebnis: Spracherkennung nicht erlaubt" }
        var lines: [String] = []
        for (code, text) in texts {
            guard await SystemSpeech().prepare(languageCode: code) else {
                lines.append("\(code): auf diesem Gerät nicht ohne Internet verfügbar")
                continue
            }
            // Dreimal hintereinander, damit die Datei mehrere Stücke hat.
            let spoken = Array(repeating: text, count: 3).joined(separator: " ")
            guard let url = await QAVoice().record(spoken, language: code) else {
                lines.append("\(code): keine Stimme")
                continue
            }
            defer { try? FileManager.default.removeItem(at: url) }
            do {
                let rewrite = try await FileTranscriber.run(url: url, languageCode: code, pieceSeconds: 20, finalTimeout: 40)
                guard rewrite.hasText else { lines.append("\(code): Erkennung lief, lieferte aber keinen Text"); continue }
                lines.append("\(code): \(share(of: spoken, in: rewrite.segments.map(\.text).joined(separator: " "))) Prozent der Wörter")
            } catch {
                lines.append("\(code): Erkennung nicht möglich (\(error))")
            }
        }
        return "Ergebnis: " + lines.joined(separator: " · ")
    }

    /// Anteil der Wörter des Vorbilds, die in der Abschrift vorkommen (jedes höchstens so oft, wie es dort steht).
    static func share(of expected: String, in heard: String) -> Int {
        func words(_ text: String) -> [String] { text.lowercased().split { !$0.isLetter && !$0.isNumber }.map(String.init) }
        var left = Dictionary(words(heard).map { ($0, 1) }, uniquingKeysWith: +)
        let wanted = words(expected)
        let found = wanted.filter { word in
            guard let count = left[word], count > 0 else { return false }
            left[word] = count - 1
            return true
        }
        return wanted.isEmpty ? 0 : found.count * 100 / wanted.count
    }
}

/// Spricht einen Text mit der Sprachausgabe von iOS in eine Datei.
final class QAVoice: @unchecked Sendable {
    private let synthesizer = AVSpeechSynthesizer()
    private let lock = NSLock()
    private var file: AVAudioFile?
    private var isDone = false

    func record(_ text: String, language: String) async -> URL? {
        let url = FileManager.default.temporaryDirectory.appendingPathComponent("qa-\(UUID().uuidString).caf")
        let utterance = AVSpeechUtterance(string: text)
        utterance.voice = AVSpeechSynthesisVoice(language: language)
        synthesizer.write(utterance) { [self] buffer in
            guard let pcm = buffer as? AVAudioPCMBuffer else { return }
            lock.withLock {
                if pcm.frameLength == 0 { isDone = true; return }
                if file == nil {
                    file = try? AVAudioFile(forWriting: url, settings: pcm.format.settings, commonFormat: pcm.format.commonFormat, interleaved: pcm.format.isInterleaved)
                }
                try? file?.write(from: pcm)
            }
        }
        let limit = Date.now.addingTimeInterval(60)
        while !lock.withLock({ isDone }), Date.now < limit { try? await Task.sleep(for: .milliseconds(200)) }
        return lock.withLock {
            let hasSound = (file?.length ?? 0) > 0
            file = nil
            return hasSound ? url : nil
        }
    }
}
#endif
