import Foundation
import AVFoundation
import Speech
import Observation

/// Gesprochene Frage → Text, nur auf diesem iPhone (`requiresOnDeviceRecognition`). Kann das iPhone die Sprache
/// nicht selbst erkennen, wird nichts an Apple geschickt; dann bittet die App ums Schreiben (SOLL.md Abschnitt 8).
@MainActor
@Observable
final class SpeechInput {
    enum Status: Equatable {
        case idle
        /// Erlaubnis und Mikrofon werden vorbereitet.
        case starting
        case listening
        /// „Fertig“ ist getippt; die letzten Wörter werden noch erkannt.
        case finishing
        /// Keine Erlaubnis für Mikrofon oder Spracherkennung.
        case denied
        /// Diese Sprache kann das iPhone nicht ohne Internet erkennen, oder das Mikrofon ist gerade belegt.
        case unavailable
        /// Es war nichts zu verstehen.
        case nothingHeard
    }

    private(set) var status: Status = .idle
    private var collector = TranscriptCollector()

    @ObservationIgnored private lazy var engine = AVAudioEngine()
    @ObservationIgnored private var request: SFSpeechAudioBufferRecognitionRequest? = nil
    @ObservationIgnored private var task: SFSpeechRecognitionTask? = nil
    /// Bekommt den erkannten Text und ob der Nutzer selbst „Fertig“ getippt hat.
    @ObservationIgnored private var onFinish: ((String, Bool) -> Void)? = nil
    /// Zählt die Aufnahmen. Rückrufe einer abgebrochenen Aufnahme werden daran erkannt und ignoriert.
    @ObservationIgnored private var run = 0

    init() {}

    #if DEBUG
    /// Nur für Bildschirmfotos: zeigt diesen Text, als würde gerade zugehört. Das Mikrofon bleibt aus.
    init(sample: String) {
        collector.add(sample)
        status = .listening
    }
    #endif

    /// Ein Hinweis steht an (nicht erlaubt, nicht möglich, nichts verstanden).
    var needsNotice: Bool { status == .denied || status == .unavailable || status == .nothingHeard }

    var transcript: String { collector.text }
    /// Das Mikrofon läuft.
    var isListening: Bool { status == .listening }
    /// Zwischen Antippen und fertigem Text.
    var isBusy: Bool { status == .starting || status == .listening || status == .finishing }

    /// Zuhören beginnen. `onFinish` wird nur mit verstandenem Text aufgerufen. Der zweite Wert ist `false`, wenn die Aufnahme
    /// von selbst endete (Anruf, App verlassen, Störung): Dann gehört der Text ins Schreibfeld und wird nicht abgeschickt.
    func start(languageCode: String, onFinish: @escaping (String, Bool) -> Void) {
        guard !isBusy else { return }
        run += 1
        self.onFinish = onFinish
        collector = TranscriptCollector()
        status = .starting
        let current = run
        Task { await begin(languageCode, run: current) }
    }

    /// „Fertig“: Mikrofon aus, kurz auf die letzten Wörter warten, dann den Text weitergeben.
    func stop() {
        guard status == .listening else {
            if status == .starting { cancel() }
            return
        }
        status = .finishing
        stopEngine()
        request?.endAudio()
        let current = run
        Task {
            try? await Task.sleep(nanoseconds: 1_500_000_000)
            guard current == run, status == .finishing else { return }
            finish(byUser: true)
        }
    }

    /// Anruf, Wechsel in eine andere App: Mikrofon aus, das Gesagte bleibt erhalten, wird aber nicht abgeschickt.
    func interrupt() {
        switch status {
        case .starting: break // Apples Frage nach der Erlaubnis liegt gerade darüber.
        case .listening: finish(byUser: false)
        default: break
        }
    }

    /// Abbrechen ohne Weitergabe (beim Verlassen der Seite), auch wenn die Aufnahme erst noch beginnt.
    func cancel() {
        guard isBusy else { return }
        run += 1
        onFinish = nil
        tearDown()
        status = .idle
    }

    private func begin(_ code: String, run current: Int) async {
        // Gibt es für die Sprache gar keine Erkennung, wird erst nicht um Erlaubnis gebeten.
        guard let recognizer = SpeechBridge.recognizer(for: code) else {
            if current == run { status = .unavailable }
            return
        }
        let allowed = await SpeechBridge.requestPermissions()
        guard current == run, status == .starting else { return }
        guard allowed else {
            status = .denied
            return
        }
        guard recognizer.supportsOnDeviceRecognition, recognizer.isAvailable else {
            status = .unavailable
            return
        }
        let request = SFSpeechAudioBufferRecognitionRequest()
        request.shouldReportPartialResults = true
        request.requiresOnDeviceRecognition = true
        do {
            let session = AVAudioSession.sharedInstance()
            try session.setCategory(.record, mode: .measurement, options: .duckOthers)
            try session.setActive(true, options: .notifyOthersOnDeactivation)
            guard SpeechBridge.installTap(on: engine.inputNode, feeding: request) else { throw MicrophoneBusy() }
            engine.prepare()
            try engine.start()
        } catch {
            tearDown()
            status = .unavailable
            return
        }
        self.request = request
        status = .listening
        task = SpeechBridge.recognize(with: recognizer, request: request) { [weak self] text, isDone in
            Task { @MainActor in
                guard let self, self.run == current else { return }
                guard self.status == .listening || self.status == .finishing else { return }
                if let text { self.collector.add(text) }
                if isDone { self.finish(byUser: self.status == .finishing) }
            }
        }
    }

    private func finish(byUser: Bool) {
        run += 1
        let text = collector.text
        let done = onFinish
        onFinish = nil
        tearDown()
        guard !text.isEmpty else {
            status = .nothingHeard
            return
        }
        status = .idle
        done?(text, byUser)
    }

    private func stopEngine() {
        if engine.isRunning { engine.stop() }
        engine.inputNode.removeTap(onBus: 0)
    }

    private func tearDown() {
        stopEngine()
        task?.cancel()
        task = nil
        request = nil
        try? AVAudioSession.sharedInstance().setActive(false, options: .notifyOthersOnDeactivation)
    }

    /// Während eines Telefonats liefert das iPhone kein Mikrofon.
    private struct MicrophoneBusy: Error {}
}

/// Setzt den gesprochenen Text zusammen. Die Erkennung auf dem iPhone fängt nach einer Sprechpause oft von vorn an und
/// verwirft das vorher Gesagte (Apple-Entwicklerforum, Beiträge 762952 und 731761). Hier bleibt es erhalten.
struct TranscriptCollector: Equatable {
    private var finished: [String] = []
    private var current = ""

    init() {}

    var text: String {
        (finished + [current]).filter { !$0.isEmpty }.joined(separator: " ")
    }

    mutating func add(_ partial: String) {
        let new = partial.trimmingCharacters(in: .whitespacesAndNewlines)
        // Leere Zwischenstände dürfen nichts löschen.
        guard !new.isEmpty else { return }
        let newWords = Self.words(new)
        let before = finished.flatMap(Self.words)
        if !before.isEmpty, newWords.count > before.count, Self.common(before, Array(newWords.prefix(before.count + 2))) * 5 >= before.count * 4 {
            // Manchmal liefert das Endergebnis doch wieder alles: nicht doppelt aufschreiben.
            finished = []
        } else if !current.isEmpty, !Self.isRevision(newWords, of: Self.words(current)) {
            finished.append(current)
        }
        current = new
    }

    /// Ist das Neue dieselbe Aussage, nur weiter oder verbessert? Sonst hat die Erkennung nach einer Pause neu begonnen und
    /// beides bleibt stehen. Im Zweifel lieber ein Wort doppelt als eines verloren.
    private static func isRevision(_ new: [String], of old: [String]) -> Bool {
        guard !old.isEmpty else { return true }
        guard !new.isEmpty else { return false }
        // Die Erkennung nimmt höchstens die letzten Wörter zurück, nie den größeren Teil.
        guard new.count * 4 >= old.count * 3 || old.count - new.count <= 1 else { return false }
        let shared = common(old, Array(new.prefix(old.count + 2)))
        if old.count <= 2 { return shared >= 1 || (new.count == old.count && isSimilar(old.joined(), new.joined())) }
        return shared * 2 >= min(old.count, new.count)
    }

    private static func words(_ text: String) -> [String] {
        PlainText.plain(text).split { !$0.isLetter && !$0.isNumber }.map(String.init)
    }

    /// Wie viele Wörter in gleicher Reihenfolge in beiden stehen; ähnliche („Fernseh“, „Fernseher“) zählen als gleich.
    private static func common(_ a: [String], _ b: [String]) -> Int {
        guard !a.isEmpty, !b.isEmpty else { return 0 }
        var row = [Int](repeating: 0, count: b.count + 1)
        for x in a {
            var diagonal = 0
            for (index, y) in b.enumerated() {
                let above = row[index + 1]
                row[index + 1] = isSimilar(x, y) ? diagonal + 1 : max(above, row[index])
                diagonal = above
            }
        }
        return row[b.count]
    }

    private static func isSimilar(_ a: String, _ b: String) -> Bool {
        if a == b { return true }
        let shorter = min(a.count, b.count)
        guard shorter >= 3 else { return false }
        let same = zip(a, b).prefix { $0 == $1 }.count
        return same * 3 >= max(a.count, b.count) * 2
    }

    /// „Sprechen“ hängt an, was schon im Schreibfeld steht.
    static func joined(_ draft: String, _ spoken: String) -> String {
        let written = draft.trimmingCharacters(in: .whitespacesAndNewlines)
        return written.isEmpty ? spoken : written + " " + spoken
    }
}

/// Aufrufe an Apple-Schnittstellen, deren Rückrufe nicht auf dem Haupt-Thread kommen.
/// Bewusst außerhalb von `@MainActor`, damit die Rückrufe keine Haupt-Thread-Prüfung auslösen.
enum SpeechBridge {
    /// Wurde nach Spracherkennung oder Mikrofon noch nie gefragt? Dann zeigt die App zuerst ihre eigene Erklärseite.
    static var needsAsking: Bool {
        SFSpeechRecognizer.authorizationStatus() == .notDetermined
            || AVAudioApplication.shared.recordPermission == .undetermined
    }

    /// Erst Spracherkennung, dann Mikrofon erfragen.
    static func requestPermissions() async -> Bool {
        let speech = await withCheckedContinuation { (continuation: CheckedContinuation<Bool, Never>) in
            SFSpeechRecognizer.requestAuthorization { status in
                continuation.resume(returning: status == .authorized)
            }
        }
        guard speech else { return false }
        return await withCheckedContinuation { (continuation: CheckedContinuation<Bool, Never>) in
            AVAudioApplication.requestRecordPermission { granted in
                continuation.resume(returning: granted)
            }
        }
    }

    /// Spracherkennung für diese Sprache. Ob sie ohne Internet geht, prüft `SpeechInput` nach der Erlaubnis.
    static func recognizer(for code: String) -> SFSpeechRecognizer? {
        SFSpeechRecognizer(locale: locale(for: code))
    }

    /// Eigene Erklärseite nötig? Nur, wenn Apple gleich fragen wird und die Sprache überhaupt geht.
    static func needsIntro(for code: String) -> Bool {
        needsAsking && recognizer(for: code) != nil
    }

    /// `false`, wenn das iPhone gerade keinen Ton liefert (Telefonat); ein Aufruf mit leerem Format würde die App beenden.
    static func installTap(on input: AVAudioInputNode, feeding request: SFSpeechAudioBufferRecognitionRequest) -> Bool {
        let format = input.outputFormat(forBus: 0)
        guard format.sampleRate > 0, format.channelCount > 0 else { return false }
        input.removeTap(onBus: 0)
        input.installTap(onBus: 0, bufferSize: 1024, format: format) { buffer, _ in
            request.append(buffer)
        }
        return true
    }

    static func recognize(
        with recognizer: SFSpeechRecognizer,
        request: SFSpeechAudioBufferRecognitionRequest,
        handler: @escaping @Sendable (String?, Bool) -> Void
    ) -> SFSpeechRecognitionTask {
        recognizer.recognitionTask(with: request) { result, error in
            handler(result?.bestTranscription.formattedString, error != nil || (result?.isFinal ?? false))
        }
    }

    private static let usualLocales = ["de": "de-DE", "en": "en-GB", "fr": "fr-FR", "es": "es-ES", "it": "it-IT",
                                       "pt": "pt-PT", "nl": "nl-NL", "pl": "pl-PL"]

    /// Sprache und Land für die Erkennung: Land des iPhones, wenn die Sprache passt, sonst ein übliches Land.
    static func locale(for code: String) -> Locale {
        if let region = Locale.current.region?.identifier {
            let candidate = Locale(identifier: "\(code)-\(region)")
            if SFSpeechRecognizer.supportedLocales().contains(where: { $0.identifier.replacingOccurrences(of: "_", with: "-") == "\(code)-\(region)" }) {
                return candidate
            }
        }
        return Locale(identifier: usualLocales[code] ?? "en-GB")
    }

    /// Stimme zum Vorlesen in der App-Sprache: erst die des eigenen Landes, dann die übliche der Sprache.
    /// Nie einfach die erste Stimme der Liste, dort stehen auch Spaßstimmen.
    static func voice(for code: String) -> AVSpeechSynthesisVoice? {
        if let region = Locale.current.region?.identifier, let voice = AVSpeechSynthesisVoice(language: "\(code)-\(region)") {
            return voice
        }
        return AVSpeechSynthesisVoice(language: usualLocales[code] ?? code)
    }
}

/// Liest Zettel vor (Stimme des iPhones, ohne Internet) und sagt, welches Stück gerade dran ist.
@MainActor
@Observable
final class Reader {
    enum State { case idle, speaking, paused }

    private(set) var state: State = .idle
    /// Kennung des Stücks, das gerade vorgelesen wird (zum Markieren).
    private(set) var currentPart: String? = nil

    @ObservationIgnored private let synthesizer = AVSpeechSynthesizer()
    @ObservationIgnored private var relay: ReaderRelay? = nil
    @ObservationIgnored private var parts: [SpokenPart] = []
    /// Noch offene Stücke; hält die Objekte fest, damit ihre Kennungen eindeutig bleiben.
    @ObservationIgnored private var open: [(utterance: AVSpeechUtterance, part: String)] = []

    init() {
        let relay = ReaderRelay { [weak self] event, id in
            Task { @MainActor in self?.handle(event, id) }
        }
        self.relay = relay
        synthesizer.delegate = relay
    }

    func read(_ parts: [SpokenPart], languageCode: String, rate: ReadingRate) {
        stop()
        guard !parts.isEmpty else { return }
        self.parts = parts
        try? AVAudioSession.sharedInstance().setCategory(.playback, mode: .spokenAudio, options: .duckOthers)
        try? AVAudioSession.sharedInstance().setActive(true)
        let voice = SpeechBridge.voice(for: languageCode)
        let speed = min(AVSpeechUtteranceMaximumSpeechRate, max(AVSpeechUtteranceMinimumSpeechRate, AVSpeechUtteranceDefaultSpeechRate * rate.factor))
        state = .speaking
        open = parts.map { part in
            let utterance = AVSpeechUtterance(string: part.text)
            utterance.voice = voice
            utterance.rate = speed
            utterance.postUtteranceDelay = 0.25
            return (utterance, part.id)
        }
        for entry in open { synthesizer.speak(entry.utterance) }
    }

    /// Tempo geändert: beim laufenden Stück im neuen Tempo weiterlesen.
    func restart(languageCode: String, rate: ReadingRate) {
        guard state != .idle else { return }
        let from = parts.firstIndex { $0.id == currentPart } ?? 0
        read(Array(parts[from...]), languageCode: languageCode, rate: rate)
    }

    func pause() {
        guard state == .speaking else { return }
        synthesizer.pauseSpeaking(at: .word)
        state = .paused
    }

    func resume() {
        guard state == .paused else { return }
        synthesizer.continueSpeaking()
        state = .speaking
    }

    func stop() {
        guard state != .idle else { return }
        open = []
        synthesizer.stopSpeaking(at: .immediate)
        endSession()
    }

    private func handle(_ event: ReaderRelay.Event, _ id: ObjectIdentifier) {
        // Meldungen eines schon gestoppten Vorlesens gehören zu keinem offenen Stück mehr.
        guard let index = open.firstIndex(where: { ObjectIdentifier($0.utterance) == id }) else { return }
        switch event {
        case .started:
            currentPart = open[index].part
        case .ended:
            open.remove(at: index)
            if open.isEmpty { endSession() }
        }
    }

    private func endSession() {
        state = .idle
        currentPart = nil
        // Musik oder Radio wieder in normaler Lautstärke.
        try? AVAudioSession.sharedInstance().setActive(false, options: .notifyOthersOnDeactivation)
    }
}

/// Meldet Anfang und Ende jedes Stücks an den `Reader`.
final class ReaderRelay: NSObject, AVSpeechSynthesizerDelegate {
    enum Event: Sendable { case started, ended }
    private let onEvent: @Sendable (Event, ObjectIdentifier) -> Void

    init(onEvent: @escaping @Sendable (Event, ObjectIdentifier) -> Void) {
        self.onEvent = onEvent
    }

    func speechSynthesizer(_ synthesizer: AVSpeechSynthesizer, didStart utterance: AVSpeechUtterance) { onEvent(.started, ObjectIdentifier(utterance)) }
    func speechSynthesizer(_ synthesizer: AVSpeechSynthesizer, didFinish utterance: AVSpeechUtterance) { onEvent(.ended, ObjectIdentifier(utterance)) }
    func speechSynthesizer(_ synthesizer: AVSpeechSynthesizer, didCancel utterance: AVSpeechUtterance) { onEvent(.ended, ObjectIdentifier(utterance)) }
}
