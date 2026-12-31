import AVFoundation
import Speech

/// Meldung einer laufenden Erkennung. Zeiten sind Sekunden ab Beginn der Aufnahme.
struct RecognitionUpdate: Sendable {
    enum Kind: Sendable, Equatable {
        /// Zwischenergebnis, wird noch ersetzt.
        case partial
        /// Endgültiges Teilstück, die Erkennung läuft weiter.
        case chunk
        /// Endgültiges Ergebnis, die Erkennung ist zu Ende.
        case final
        /// Zu Ende, weil niemand gesprochen hat. Das ist kein Fehler.
        case noSpeech
        /// Zu Ende wegen eines Fehlers.
        case failed
    }
    var words: [Word]
    var kind: Kind
}

/// Eine laufende Erkennung. Nimmt Ton entgegen und meldet Wörter.
protocol SpeechSession: AnyObject, Sendable {
    /// `true`: braucht nach etwa einer Minute einen Neustart in einer Sprechpause.
    var needsRotation: Bool { get }
    func append(_ buffer: AVAudioPCMBuffer)
    func endAudio()
    func cancel()
}

/// Startet Erkennungen. In Tests durch einen Nachbau ersetzt.
@MainActor
protocol SpeechEngine: AnyObject {
    func authorize() async -> Bool
    /// `true`, wenn das iPhone diese Sprache **ohne Internet** abschreiben kann.
    func prepare(languageCode: String) async -> Bool
    func makeSession(offset: Double, onUpdate: @escaping @Sendable (RecognitionUpdate) -> Void) -> (any SpeechSession)?
}

/// Reihenfolge-treu auf den Haupt-Thread: Zwischenergebnisse dürfen sich nicht überholen.
func onMain(_ work: @escaping @MainActor @Sendable () -> Void) {
    DispatchQueue.main.async { MainActor.assumeIsolated { work() } }
}

/// Apples Erkennung auf dem Gerät. Ab iOS 26 die neue für lange Gespräche (`SpeechAnalyzer`), wenn das Sprachpaket
/// schon auf dem iPhone liegt; sonst, und wenn sie einen Fehler meldet, die bisherige (`SFSpeechRecognizer`).
@MainActor
final class SystemSpeech: SpeechEngine {
    private var recognizer: SFSpeechRecognizer?
    private var analyzerLocale: Locale?
    private var analyzerFormat: AVAudioFormat?

    func authorize() async -> Bool {
        #if DEBUG
        if PhotoMode.isOn { return false }
        #endif
        return await Self.requestAuthorization() == .authorized
    }

    /// Schon abgelehnt oder gesperrt: iOS fragt dann nicht noch einmal, nur die iPhone-Einstellungen helfen.
    nonisolated static var isDenied: Bool {
        let status = SFSpeechRecognizer.authorizationStatus()
        return status == .denied || status == .restricted
    }

    nonisolated private static func requestAuthorization() async -> SFSpeechRecognizerAuthorizationStatus {
        await withCheckedContinuation { continuation in
            SFSpeechRecognizer.requestAuthorization { continuation.resume(returning: $0) }
        }
    }

    func prepare(languageCode: String) async -> Bool {
        let found = SFSpeechRecognizer(locale: Locale(identifier: languageCode))
        recognizer = (found?.supportsOnDeviceRecognition ?? false) ? found : nil
        analyzerLocale = nil
        analyzerFormat = nil
        if #available(iOS 26.0, *), let ready = await SpeechAssets.ready(languageCode) {
            analyzerLocale = ready.locale
            analyzerFormat = ready.format
        }
        return recognizer != nil || analyzerLocale != nil
    }

    func makeSession(offset: Double, onUpdate: @escaping @Sendable (RecognitionUpdate) -> Void) -> (any SpeechSession)? {
        if #available(iOS 26.0, *), let analyzerLocale, let analyzerFormat {
            return AnalyzerSession(locale: analyzerLocale, format: analyzerFormat, offset: offset) { [weak self] update in
                // Ein Fehler der neuen Erkennung: ab jetzt die bisherige verwenden (falls vorhanden).
                if update.kind == .failed { onMain { self?.dropAnalyzer() } }
                onUpdate(update)
            }
        }
        guard let recognizer else { return nil }
        return RecognizerSession(recognizer: recognizer, offset: offset, onUpdate: onUpdate)
    }

    private func dropAnalyzer() {
        if recognizer != nil { analyzerLocale = nil }
    }
}

/// Bisherige Erkennung, streng auf dem Gerät.
final class RecognizerSession: SpeechSession, @unchecked Sendable {
    let needsRotation = true
    private let request = SFSpeechAudioBufferRecognitionRequest()
    private var task: SFSpeechRecognitionTask?

    init(recognizer: SFSpeechRecognizer, offset: Double, onUpdate: @escaping @Sendable (RecognitionUpdate) -> Void) {
        request.requiresOnDeviceRecognition = true
        request.shouldReportPartialResults = true
        request.addsPunctuation = true
        request.taskHint = .dictation
        task = recognizer.recognitionTask(with: request) { result, error in
            let words = result?.bestTranscription.segments.map {
                Word(text: $0.substring, start: offset + $0.timestamp, end: offset + $0.timestamp + $0.duration)
            } ?? []
            if let error {
                onUpdate(RecognitionUpdate(words: words, kind: Self.kind(of: error as NSError)))
            } else {
                onUpdate(RecognitionUpdate(words: words, kind: (result?.isFinal ?? false) ? .final : .partial))
            }
        }
    }

    /// „Keine Sprache erkannt“ (1110) und „noch einmal versuchen“ (203) sind bei Stille normal.
    static func kind(of error: NSError) -> RecognitionUpdate.Kind {
        error.domain == "kAFAssistantErrorDomain" && [203, 1110].contains(error.code) ? .noSpeech : .failed
    }

    func append(_ buffer: AVAudioPCMBuffer) { request.append(buffer) }
    func endAudio() { request.endAudio() }
    func cancel() { task?.cancel() }
}

/// Erkennung ab iOS 26: für lange Gespräche gebaut, meldet fertige Teilstücke mit genauen Zeiten.
@available(iOS 26.0, *)
final class AnalyzerSession: SpeechSession, @unchecked Sendable {
    let needsRotation = false
    private let input: AsyncStream<AnalyzerInput>.Continuation
    private let converter: BufferConverter
    private var tasks: [Task<Void, Never>] = []

    init(locale: Locale, format: AVAudioFormat, offset: Double, onUpdate: @escaping @Sendable (RecognitionUpdate) -> Void) {
        let transcriber = SpeechTranscriber(locale: locale, transcriptionOptions: [], reportingOptions: [.volatileResults],
                                            attributeOptions: [.audioTimeRange])
        let analyzer = SpeechAnalyzer(modules: [transcriber])
        let (stream, continuation) = AsyncStream<AnalyzerInput>.makeStream()
        input = continuation
        converter = BufferConverter(target: format)
        tasks.append(Task {
            do {
                for try await result in transcriber.results {
                    onUpdate(RecognitionUpdate(words: Self.words(result.text, offset: offset), kind: result.isFinal ? .chunk : .partial))
                }
                onUpdate(RecognitionUpdate(words: [], kind: .final))
            } catch {
                onUpdate(RecognitionUpdate(words: [], kind: .failed))
            }
        })
        tasks.append(Task {
            do {
                if let last = try await analyzer.analyzeSequence(stream) {
                    try await analyzer.finalizeAndFinish(through: last)
                } else {
                    await analyzer.cancelAndFinishNow()
                }
            } catch {
                onUpdate(RecognitionUpdate(words: [], kind: .failed))
            }
        })
    }

    static func words(_ text: AttributedString, offset: Double) -> [Word] {
        var words: [Word] = []
        for run in text.runs {
            let pieces = String(text[run.range].characters).split(whereSeparator: \.isWhitespace).map(String.init)
            guard !pieces.isEmpty else { continue }
            // Eine ungültige Zeit ist „keine Zahl“ und ließe sich nicht speichern.
            func number(_ value: Double?) -> Double { value.flatMap { $0.isFinite ? $0 : nil } ?? 0 }
            let start = offset + number(run.audioTimeRange?.start.seconds)
            let length = number(run.audioTimeRange?.duration.seconds)
            for (index, piece) in pieces.enumerated() {
                let step = length / Double(pieces.count)
                words.append(Word(text: piece, start: start + Double(index) * step, end: start + Double(index + 1) * step))
            }
        }
        return words
    }

    func append(_ buffer: AVAudioPCMBuffer) {
        if let converted = converter.convert(buffer) { input.yield(AnalyzerInput(buffer: converted)) }
    }

    func endAudio() { input.finish() }

    func cancel() {
        input.finish()
        tasks.forEach { $0.cancel() }
    }
}

/// Sprachpakete der neuen Erkennung (ab iOS 26). Geladen wird nur auf Tipp, direkt von Apple; Ton wird nie gesendet.
@available(iOS 26.0, *)
enum SpeechAssets {
    static func ready(_ languageCode: String) async -> (locale: Locale, format: AVAudioFormat)? {
        guard let locale = await supported(languageCode) else { return nil }
        let wanted = locale.identifier(.bcp47)
        guard await SpeechTranscriber.installedLocales.contains(where: { $0.identifier(.bcp47) == wanted }) else { return nil }
        let module = SpeechTranscriber(locale: locale, preset: .transcription)
        guard let format = await SpeechAnalyzer.bestAvailableAudioFormat(compatibleWith: [module]) else { return nil }
        return (locale, format)
    }

    static func supported(_ languageCode: String) async -> Locale? {
        guard SpeechTranscriber.isAvailable else { return nil }
        return await SpeechTranscriber.supportedLocale(equivalentTo: Locale(identifier: languageCode))
    }

    static func install(_ languageCode: String) async throws {
        guard let locale = await supported(languageCode) else { return }
        let module = SpeechTranscriber(locale: locale, preset: .transcription)
        try await AssetInventory.assetInstallationRequest(supporting: [module])?.downloadAndInstall()
    }
}
