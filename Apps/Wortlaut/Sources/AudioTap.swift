import AVFoundation

/// Rechnet Ton in ein festes Format um. So bleibt die Datei gleich, auch wenn mitten im Gespräch das Mikrofon wechselt
/// (Kopfhörer an oder ab ändert Abtastrate und Kanäle).
final class BufferConverter {
    let target: AVAudioFormat
    private var converter: AVAudioConverter?
    private var source: AVAudioFormat?

    init(target: AVAudioFormat) { self.target = target }

    func convert(_ buffer: AVAudioPCMBuffer) -> AVAudioPCMBuffer? {
        guard buffer.frameLength > 0 else { return nil }
        if buffer.format == target { return Self.copy(buffer) }
        if source != buffer.format {
            converter = AVAudioConverter(from: buffer.format, to: target)
            converter?.downmix = buffer.format.channelCount > target.channelCount
            source = buffer.format
        }
        guard let converter else { return nil }
        let ratio = target.sampleRate / buffer.format.sampleRate
        let capacity = AVAudioFrameCount((Double(buffer.frameLength) * ratio).rounded(.up)) + 64
        guard let output = AVAudioPCMBuffer(pcmFormat: target, frameCapacity: capacity) else { return nil }
        let once = Once(buffer)
        var error: NSError?
        let status = converter.convert(to: output, error: &error) { _, state in
            guard let next = once.take() else { state.pointee = .noDataNow; return nil }
            state.pointee = .haveData
            return next
        }
        return status == .error || output.frameLength == 0 ? nil : output
    }

    /// Der Ton-Rückruf verwendet seinen Puffer wieder; behalten darf man nur eine Kopie.
    private static func copy(_ buffer: AVAudioPCMBuffer) -> AVAudioPCMBuffer? {
        guard let copy = AVAudioPCMBuffer(pcmFormat: buffer.format, frameCapacity: buffer.frameLength) else { return nil }
        copy.frameLength = buffer.frameLength
        let from = UnsafeMutableAudioBufferListPointer(buffer.mutableAudioBufferList)
        let to = UnsafeMutableAudioBufferListPointer(copy.mutableAudioBufferList)
        for (source, target) in zip(from, to) {
            guard let sourceData = source.mData, let targetData = target.mData else { continue }
            memcpy(targetData, sourceData, Int(min(source.mDataByteSize, target.mDataByteSize)))
        }
        return copy
    }

    private final class Once: @unchecked Sendable {
        private var buffer: AVAudioPCMBuffer?
        init(_ buffer: AVAudioPCMBuffer) { self.buffer = buffer }
        func take() -> AVAudioPCMBuffer? { defer { buffer = nil }; return buffer }
    }
}

/// Nimmt die Ton-Puffer entgegen: schreibt die Tondatei, dazu kurze abgeschlossene Teilstücke als Absturzschutz,
/// gibt den Ton an die Erkennung und misst den Pegel. Thread-sicher über eine Sperre.
///
/// Eine offene m4a-Datei ist nach einem Absturz unlesbar. Die Teilstücke (je 10 s) sind jedes für sich fertig;
/// aus ihnen setzt `RescueStore` das Gespräch wieder zusammen. Nach dem Sichern werden sie gelöscht.
final class AudioTap: @unchecked Sendable {
    static let sampleRate: Double = 44_100
    static let fileSettings: [String: Any] = [
        AVFormatIDKey: kAudioFormatMPEG4AAC, AVSampleRateKey: sampleRate, AVNumberOfChannelsKey: 1,
        AVEncoderBitRateKey: 64_000, AVEncoderAudioQualityKey: AVAudioQuality.high.rawValue
    ]
    static let format = AVAudioFormat(commonFormat: .pcmFormatFloat32, sampleRate: sampleRate, channels: 1, interleaved: false)!

    private let lock = NSLock()
    private let converter = BufferConverter(target: AudioTap.format)
    private var file: AVAudioFile?
    private let partsFolder: URL
    private let partSeconds: Double
    private var part: AVAudioFile?
    private var partIndex = 0
    private var partFrames: AVAudioFramePosition = 0
    private var frames: AVAudioFramePosition = 0
    private var session: (any SpeechSession)?
    /// Ton, der eintrifft, während gerade keine Erkennung läuft (Neustart, Wartezeit). Die nächste holt ihn nach.
    private var backlog: [AVAudioPCMBuffer] = []
    private var backlogFrames: AVAudioFramePosition = 0
    private var holdsBacklog = false
    private var lastReport: Double = -1
    private var didFail = false
    private let onLevel: @Sendable (Float, Double) -> Void
    private let onFailure: @Sendable () -> Void
    private let write: Write
    /// Bis hierher hat eine Erkennung den Ton bekommen.
    private var delivered: AVAudioFramePosition = 0

    /// Schreibt ein Stück Ton; in Tests ersetzt, um einen vollen Speicher nachzustellen.
    typealias Write = @Sendable (AVAudioFile, AVAudioPCMBuffer) throws -> Void

    /// Länger als die größte Wartezeit bis zur nächsten Erkennung (24 s), damit dabei nichts verloren geht.
    static let backlogSeconds: Double = 30

    init(url: URL, partsFolder: URL, partSeconds: Double = 10, write: @escaping Write = { try $0.write(from: $1) },
         onLevel: @escaping @Sendable (Float, Double) -> Void, onFailure: @escaping @Sendable () -> Void = {}) throws {
        self.partsFolder = partsFolder
        self.partSeconds = partSeconds
        self.onLevel = onLevel
        self.onFailure = onFailure
        self.write = write
        file = try AVAudioFile(forWriting: url, settings: Self.fileSettings, commonFormat: .pcmFormatFloat32, interleaved: false)
    }

    func handle(_ buffer: AVAudioPCMBuffer) {
        lock.lock()
        guard let file, let mono = converter.convert(buffer) else { lock.unlock(); return }
        // Nach einem Schreibfehler wird nicht weitergeschrieben: Zeit und Text zählen nur, was wirklich gesichert ist.
        guard !didFail else { lock.unlock(); return }
        do {
            try write(file, mono)
        } catch {
            didFail = true
            lock.unlock()
            onFailure()
            return
        }
        writePart(mono)
        frames += AVAudioFramePosition(mono.frameLength)
        if let session {
            session.append(mono)
            delivered = frames
        } else {
            remember(mono)
        }
        let seconds = Double(frames) / Self.sampleRate
        let report = seconds - lastReport >= 0.1
        if report { lastReport = seconds }
        lock.unlock()
        if report { onLevel(Self.level(of: mono), seconds) }
    }

    private func writePart(_ buffer: AVAudioPCMBuffer) {
        if part == nil {
            let url = partsFolder.appendingPathComponent(RescueStore.partName(partIndex))
            part = try? AVAudioFile(forWriting: url, settings: Self.fileSettings, commonFormat: .pcmFormatFloat32, interleaved: false)
            guard part != nil else { return }
            partIndex += 1
            partFrames = 0
        }
        try? part?.write(from: buffer)
        partFrames += AVAudioFramePosition(buffer.frameLength)
        // Freigeben schließt die Datei ab.
        if Double(partFrames) / Self.sampleRate >= partSeconds { part = nil }
    }

    private func remember(_ buffer: AVAudioPCMBuffer) {
        backlog.append(buffer)
        backlogFrames += AVAudioFramePosition(buffer.frameLength)
        while !holdsBacklog, let first = backlog.first, Double(backlogFrames) / Self.sampleRate > Self.backlogSeconds {
            backlogFrames -= AVAudioFramePosition(first.frameLength)
            backlog.removeFirst()
        }
    }

    /// Zeitpunkt, ab dem die nächste Erkennung Ton bekommt (Versatz ihrer Zeitmarken). Danach `attach` aufrufen.
    func beginHandover() -> Double {
        lock.lock(); defer { lock.unlock() }
        holdsBacklog = true
        return Double(frames - backlogFrames) / Self.sampleRate
    }

    func attach(_ new: any SpeechSession) {
        lock.lock(); defer { lock.unlock() }
        backlog.forEach { new.append($0) }
        if !backlog.isEmpty { delivered = frames }
        backlog = []
        backlogFrames = 0
        holdsBacklog = false
        session = new
    }

    /// Erkennung abhängen. Der Ton bis zur nächsten wird aufgehoben (höchstens `backlogSeconds`).
    func detach() {
        lock.lock(); defer { lock.unlock() }
        session = nil
        holdsBacklog = false
    }

    /// Es ist Ton aufgehoben, den noch keine Erkennung bekommen hat.
    var hasBacklog: Bool {
        lock.lock(); defer { lock.unlock() }
        return backlogFrames > 0
    }

    /// Bis zu dieser Sekunde hat eine Erkennung den Ton bekommen.
    var deliveredSeconds: Double {
        lock.lock(); defer { lock.unlock() }
        return Double(delivered) / Self.sampleRate
    }

    /// Nach „Speicher voll“ beim Fortsetzen: Der nächste Schreibfehler soll wieder gemeldet werden.
    func forgetFailure() {
        lock.lock(); didFail = false; lock.unlock()
    }

    /// Schließt das laufende Teilstück ab (Pause, Unterbrechung), damit bis hierher alles gesichert ist.
    func closePart() {
        lock.lock(); part = nil; lock.unlock()
    }

    func finish() {
        lock.lock(); defer { lock.unlock() }
        session = nil
        backlog = []
        backlogFrames = 0
        part = nil
        file = nil
    }

    static func level(of buffer: AVAudioPCMBuffer) -> Float {
        guard let data = buffer.floatChannelData, buffer.frameLength > 0 else { return 0 }
        let samples = data[0]
        var sum: Float = 0
        for index in 0..<Int(buffer.frameLength) { sum += samples[index] * samples[index] }
        let rms = (sum / Float(buffer.frameLength)).squareRoot()
        // Etwa -50 dB … 0 dB auf 0 … 1.
        let db = 20 * log10(max(rms, 0.000_01))
        return max(0, min(1, (db + 50) / 50))
    }
}

/// Mikrofon als austauschbarer Baustein: in Tests durch einen Nachbau ersetzt.
@MainActor
protocol AudioInput: AnyObject {
    /// Wird gerufen, wenn sich das Tonformat geändert hat und das System die Aufnahme angehalten hat.
    var onConfigurationChange: (@MainActor () -> Void)? { get set }
    /// `false`: Der Ton steht oder hat ein anderes Format; neu starten.
    var isHealthy: Bool { get }
    func requestPermission() async -> Bool
    func activate() throws
    func deactivate()
    func start(_ handler: @escaping @Sendable (AVAudioPCMBuffer) -> Void) throws
    func stop()
}

@MainActor
final class MicrophoneInput: AudioInput {
    enum InputError: Error { case noInput }

    var onConfigurationChange: (@MainActor () -> Void)?
    private var engine: AVAudioEngine?
    private var format: AVAudioFormat?
    private var observer: NSObjectProtocol?

    var isHealthy: Bool {
        guard let engine, engine.isRunning else { return false }
        return engine.inputNode.outputFormat(forBus: 0) == format
    }

    func requestPermission() async -> Bool {
        #if DEBUG
        if PhotoMode.isOn { return false }
        #endif
        return await AVAudioApplication.requestRecordPermission()
    }

    func activate() throws {
        let session = AVAudioSession.sharedInstance()
        try session.setCategory(.playAndRecord, mode: .default, options: [.defaultToSpeaker, .allowBluetooth])
        // Ein klingelnder Anruf hält die Aufnahme nicht an, erst das Annehmen.
        try? session.setPrefersNoInterruptionsFromSystemAlerts(true)
        try session.setActive(true)
    }

    func deactivate() {
        try? AVAudioSession.sharedInstance().setActive(false, options: .notifyOthersOnDeactivation)
    }

    /// Jedes Mal eine frische Maschine: Nach einem Gerätewechsel behält die alte sonst das falsche Format.
    func start(_ handler: @escaping @Sendable (AVAudioPCMBuffer) -> Void) throws {
        stop()
        let engine = AVAudioEngine()
        let node = engine.inputNode
        let format = node.outputFormat(forBus: 0)
        guard format.sampleRate > 0, format.channelCount > 0 else { throw InputError.noInput }
        Self.install(handler, on: node, format: format)
        engine.prepare()
        do {
            try engine.start()
        } catch {
            node.removeTap(onBus: 0)
            throw error
        }
        self.engine = engine
        self.format = format
        observer = NotificationCenter.default.addObserver(forName: .AVAudioEngineConfigurationChange, object: engine, queue: nil) { [weak self] _ in
            onMain { self?.onConfigurationChange?() }
        }
    }

    func stop() {
        if let observer { NotificationCenter.default.removeObserver(observer) }
        observer = nil
        engine?.inputNode.removeTap(onBus: 0)
        engine?.stop()
        engine = nil
        format = nil
    }

    /// Außerhalb des Haupt-Threads: Der Ton-Rückruf läuft auf einem eigenen Thread.
    nonisolated private static func install(_ handler: @escaping @Sendable (AVAudioPCMBuffer) -> Void, on node: AVAudioInputNode, format: AVAudioFormat) {
        node.installTap(onBus: 0, bufferSize: 4096, format: format) { buffer, _ in handler(buffer) }
    }
}
