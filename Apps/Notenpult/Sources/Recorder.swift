import AVFoundation
import Foundation
import Observation
import PhotoCore

/// Wozu eine Aufnahme gehört: festgehalten beim Start, damit ein Wechsel des Abschnitts sie nicht falsch einordnet.
struct TakeContext: Equatable {
    let pieceID: UUID
    let sectionID: UUID?
    let bpm: Int
}

/// Das Mikrofon hinter einer kleinen Schnittstelle, damit Tests ohne Aufnahmegerät laufen.
@MainActor
protocol TakeCapture: AnyObject {
    var permission: AVAudioApplication.recordPermission { get }
    var seconds: Double { get }
    func askPermission() async -> Bool
    func start(_ url: URL) throws
    func stop()
}

@MainActor
final class MicrophoneCapture: TakeCapture {
    private var recorder: AVAudioRecorder?

    private enum Failure: Error { case notStarted }

    var permission: AVAudioApplication.recordPermission { AVAudioApplication.shared.recordPermission }
    var seconds: Double { recorder?.currentTime ?? 0 }

    func askPermission() async -> Bool { await AVAudioApplication.requestRecordPermission() }

    func start(_ url: URL) throws {
        AudioSessionHelper.activate(recording: true)
        let settings: [String: Any] = [
            AVFormatIDKey: Int(kAudioFormatMPEG4AAC),
            AVSampleRateKey: 44_100,
            AVNumberOfChannelsKey: 1,
            AVEncoderAudioQualityKey: AVAudioQuality.high.rawValue
        ]
        let recorder = try AVAudioRecorder(url: url, settings: settings)
        guard recorder.record() else { throw Failure.notStarted }
        self.recorder = recorder
    }

    func stop() {
        recorder?.stop()
        recorder = nil
    }
}

/// Aufnahme eines Durchgangs und Wiedergabe zum Vergleich. Dateien liegen im App-Ordner und verlassen das iPhone nie.
@MainActor
@Observable
final class TakeRecorder {
    enum Status: Equatable { case idle, recording, denied, failed }

    private(set) var status: Status = .idle
    /// Aufnahme, die gerade abgespielt wird.
    private(set) var playingID: UUID?
    /// Eine Aufnahme ließ sich nicht abspielen. Das Blatt mit den Aufnahmen sagt es.
    var playFailed = false
    private(set) var recordingStarted: Date?
    /// Wann die letzte Aufnahme endete.
    @ObservationIgnored private(set) var stoppedAt: Date?

    /// Bekommt jede fertige Aufnahme, egal wodurch sie endet: Knopf, „Fertig“, Schließen oder ein Anruf.
    @ObservationIgnored var onTake: ((Take) -> Void)?
    @ObservationIgnored private let capture: TakeCapture
    @ObservationIgnored private var player: AVAudioPlayer?
    @ObservationIgnored private var pending: (url: URL, context: TakeContext)?
    @ObservationIgnored private var queue: [Take] = []
    @ObservationIgnored private var folder: URL?
    @ObservationIgnored private var interruption: NSObjectProtocol?
    private let finish = PlaybackFinish()

    init(capture: TakeCapture? = nil) {
        self.capture = capture ?? MicrophoneCapture()
        interruption = AudioInterruption.observe { [weak self] began in
            guard began else { return }
            self?.stopRecording()
            self?.stopPlayback()
        }
    }

    /// Startet die Aufnahme (fragt beim ersten Mal nach dem Mikrofon).
    func startRecording(in folder: URL, for context: TakeContext) async {
        guard status != .recording else { return }
        stopPlayback()
        switch capture.permission {
        case .granted: begin(in: folder, context)
        case .denied: status = .denied
        default:
            if await capture.askPermission() { begin(in: folder, context) } else { status = .denied }
        }
    }

    /// Länge der laufenden Aufnahme.
    func length(at time: Date) -> Double { stillLength ?? recordingStarted.map { max(0, time.timeIntervalSince($0)) } ?? 0 }

    /// Nur für Bildschirmfotos: Eine angehaltene Zahl.
    @ObservationIgnored private var stillLength: Double?

    #if DEBUG
    /// Bildschirmfoto „nimmt gerade auf“ ohne Mikrofon.
    func pretend(seconds: Double) {
        stillLength = seconds
        recordingStarted = Date()
        status = .recording
    }
    #endif

    /// Verweigert oder gescheitert: Beim nächsten Schritt weicht der Hinweis.
    func clearProblem() { if status == .denied || status == .failed { status = .idle } }

    /// Beendet die Aufnahme und übergibt sie an `onTake`. Unter einer Sekunde war es ein Versehen: nichts behalten.
    @discardableResult
    func stopRecording() -> Take? {
        guard status == .recording, let pending else { return nil }
        let seconds = capture.seconds
        capture.stop()
        self.pending = nil
        status = .idle
        recordingStarted = nil
        stoppedAt = Date()
        KeepAwake.set(.recording, false)
        guard seconds >= 1 else {
            try? FileManager.default.removeItem(at: pending.url)
            return nil
        }
        let take = Take(date: CoreClock.now, pieceID: pending.context.pieceID, sectionID: pending.context.sectionID, bpm: pending.context.bpm,
                        fileName: pending.url.lastPathComponent, seconds: seconds)
        onTake?(take)
        return take
    }

    /// Eine Aufnahme abspielen oder anhalten.
    func play(_ take: Take, in folder: URL) {
        if playingID == take.id {
            stopPlayback()
        } else {
            play([take], in: folder)
        }
    }

    /// Mehrere Aufnahmen direkt nacheinander, zum Vergleichen.
    func play(_ takes: [Take], in folder: URL) {
        stopPlayback()
        guard status != .recording else { return }
        self.folder = folder
        playFailed = false
        queue = takes
        playNext()
    }

    func stopPlayback() {
        finish.onFinish = nil
        player?.stop()
        player = nil
        playingID = nil
        queue = []
    }

    /// Alles beenden. Eine laufende Aufnahme wird gesichert, nicht verworfen.
    func stopAll() {
        stopRecording()
        stopPlayback()
    }

    private func playNext() {
        guard let folder, !queue.isEmpty else {
            stopPlayback()
            return
        }
        let take = queue.removeFirst()
        AudioSessionHelper.activate(recording: false)
        guard let player = try? AVAudioPlayer(contentsOf: folder.appendingPathComponent(take.fileName)), player.play() else {
            playFailed = true
            playNext()
            return
        }
        finish.onFinish = { [weak self] in Task { @MainActor in self?.playNext() } }
        player.delegate = finish
        self.player = player
        playingID = take.id
    }

    private func begin(in folder: URL, _ context: TakeContext) {
        try? FileManager.default.createDirectory(at: folder, withIntermediateDirectories: true)
        let url = folder.appendingPathComponent("\(UUID().uuidString).m4a")
        do {
            try capture.start(url)
            pending = (url, context)
            recordingStarted = Date()
            status = .recording
            KeepAwake.set(.recording, true)
        } catch {
            status = .failed
        }
    }
}

/// Meldet das Ende der Wiedergabe (AVAudioPlayer braucht einen NSObject-Delegate).
final class PlaybackFinish: NSObject, AVAudioPlayerDelegate {
    var onFinish: (() -> Void)?

    func audioPlayerDidFinishPlaying(_ player: AVAudioPlayer, successfully flag: Bool) {
        onFinish?()
    }
}

/// Lautstärke-Verlauf einer Aufnahme als wenige Balken (0 bis 1): zeigt, wo es gleichmäßig war und wo es stockte.
enum TakeWave {
    static func bars(_ url: URL, count: Int = 55) -> [Float] {
        guard let file = try? AVAudioFile(forReading: url), file.length > 0, count > 0 else { return [] }
        let total = AVAudioFrameCount(file.length)
        let part = max(1, total / AVAudioFrameCount(count))
        guard let buffer = AVAudioPCMBuffer(pcmFormat: file.processingFormat, frameCapacity: part) else { return [] }
        var levels: [Float] = []
        while levels.count < count, file.framePosition < file.length {
            buffer.frameLength = 0
            guard (try? file.read(into: buffer, frameCount: part)) != nil, buffer.frameLength > 0, let data = buffer.floatChannelData?[0] else { break }
            levels.append(level(UnsafeBufferPointer(start: data, count: Int(buffer.frameLength))))
        }
        return normalized(levels)
    }

    static func level(_ samples: UnsafeBufferPointer<Float>) -> Float {
        guard !samples.isEmpty else { return 0 }
        var sum: Float = 0
        for value in samples { sum += value * value }
        return (sum / Float(samples.count)).squareRoot()
    }

    static func normalized(_ levels: [Float]) -> [Float] {
        guard let peak = levels.max(), peak > 0 else { return levels.map { _ in 0 } }
        return levels.map { $0 / peak }
    }
}
