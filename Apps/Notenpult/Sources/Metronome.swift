import AVFoundation
import Foundation
import Observation
import UIKit

/// Klick des Metronoms, selbst erzeugt (keine Audiodatei): kurzer Sinus mit schnell abfallender Hüllkurve.
/// Schlag 1 jedes Takts ist höher und lauter.
enum ClickSound {
    static let sampleRate = 44_100.0
    static let accentFrequency = 1_760.0
    static let beatFrequency = 1_175.0
    static let clickSeconds = 0.035

    static func framesPerBeat(_ bpm: Int, sampleRate: Double = sampleRate) -> Int {
        Int((sampleRate * 60 / Double(TempoLadder.clamp(bpm))).rounded())
    }

    /// Ein ganzer Takt als Abtastwerte: `beats` Schläge im Abstand von 60/bpm Sekunden, Klick am Anfang jedes Schlags.
    static func bar(bpm: Int, beats: Int, sampleRate: Double = sampleRate) -> [Float] {
        let beats = min(max(beats, 1), 16)
        let framesPerBeat = Self.framesPerBeat(bpm, sampleRate: sampleRate)
        var samples = [Float](repeating: 0, count: framesPerBeat * beats)
        let clickFrames = min(Int(sampleRate * clickSeconds), framesPerBeat)
        for beat in 0..<beats {
            let isAccent = beat == 0
            let frequency = isAccent ? accentFrequency : beatFrequency
            let volume: Float = isAccent ? 0.9 : 0.55
            let offset = beat * framesPerBeat
            for frame in 0..<clickFrames {
                let time = Double(frame) / sampleRate
                let envelope = Float(exp(-time * 90))
                samples[offset + frame] = volume * envelope * Float(sin(2 * Double.pi * frequency * time))
            }
        }
        return samples
    }
}

/// Hält den Bildschirm an, solange geübt wird, das Metronom läuft oder eine Aufnahme entsteht: Mit dem Instrument in der
/// Hand kann niemand das Display antippen.
@MainActor
enum KeepAwake {
    enum Reason: Hashable { case practice, metronome, recording, tuner }

    private static var reasons: Set<Reason> = []
    static var isOn: Bool { !reasons.isEmpty }

    static func set(_ reason: Reason, _ on: Bool) {
        if on { reasons.insert(reason) } else { reasons.remove(reason) }
        UIApplication.shared.isIdleTimerDisabled = isOn
    }
}

/// Wohin der Takt geht: im Betrieb die Tonausgabe, in Tests ein Zähler.
@MainActor
protocol ClickOutput: AnyObject {
    /// Ausgabe hat sich geändert (Kopfhörer, Aufnahme): neu starten.
    var onReset: (() -> Void)? { get set }
    /// So viele Sekunden der Schleife waren schon zu hören; `nil`, solange nichts klingt.
    var heardSeconds: Double? { get }
    /// Spielt den Takt in Schleife, ab sofort.
    func play(_ bar: [Float]) throws
    func stop()
}

/// Ein Takt als Puffer in Schleife über AVAudioEngine: genaues Timing ohne Zeitgeber.
@MainActor
final class EngineClickOutput: ClickOutput {
    var onReset: (() -> Void)?
    private var engine: AVAudioEngine?
    private var player: AVAudioPlayerNode?
    private var observer: NSObjectProtocol?

    private enum Failure: Error { case format }

    /// Stand der Tonausgabe selbst: gespielte Abtastwerte, dazu die Zeit seit dem letzten Tonblock, ohne den Weg bis zum Lautsprecher
    /// (bei Bluetooth hörbar lang). Kein eigener Zeitgeber, darum läuft das Bild dem Klick nie davon.
    var heardSeconds: Double? {
        guard let player, player.isPlaying, let node = player.lastRenderTime, node.isHostTimeValid,
              let time = player.playerTime(forNodeTime: node), time.sampleRate > 0 else { return nil }
        let block = AVAudioTime.seconds(forHostTime: node.hostTime)
        let since = AVAudioTime.seconds(forHostTime: mach_absolute_time()) - block
        return Double(time.sampleTime) / time.sampleRate + since - AVAudioSession.sharedInstance().outputLatency
    }

    func play(_ bar: [Float]) throws {
        guard let format = AVAudioFormat(standardFormatWithSampleRate: ClickSound.sampleRate, channels: 1),
              let buffer = AVAudioPCMBuffer(pcmFormat: format, frameCapacity: AVAudioFrameCount(bar.count)),
              let channel = buffer.floatChannelData?[0] else { throw Failure.format }
        buffer.frameLength = AVAudioFrameCount(bar.count)
        bar.withUnsafeBufferPointer { source in
            if let base = source.baseAddress { channel.update(from: base, count: bar.count) }
        }
        if engine == nil { try open(format) }
        guard let engine, let player else { throw Failure.format }
        if !engine.isRunning { try engine.start() }
        player.stop()
        player.scheduleBuffer(buffer, at: nil, options: .loops, completionHandler: nil)
        player.play()
    }

    func stop() {
        player?.stop()
        engine?.stop()
        if let observer { NotificationCenter.default.removeObserver(observer) }
        observer = nil
        player = nil
        engine = nil
    }

    private func open(_ format: AVAudioFormat) throws {
        AudioSessionHelper.activate(recording: false)
        let engine = AVAudioEngine()
        let player = AVAudioPlayerNode()
        engine.attach(player)
        engine.connect(player, to: engine.mainMixerNode, format: format)
        try engine.start()
        self.engine = engine
        self.player = player
        observer = NotificationCenter.default.addObserver(forName: .AVAudioEngineConfigurationChange, object: engine, queue: .main) { [weak self] _ in
            Task { @MainActor in self?.onReset?() }
        }
    }
}

/// Wo im Takt der Ton gerade ist.
struct BeatMoment: Equatable {
    /// Schlag, der zuletzt geklickt hat (0 = Schlag 1).
    let beat: Int
    /// Anteil bis zum nächsten Klick (0…1).
    let share: Double
    /// Volle Takte seit „Start“.
    let bar: Int

    init(beat: Int, share: Double, bar: Int = 0) {
        self.beat = beat
        self.share = share
        self.bar = bar
    }

    /// `heard`: gehörte Sekunden. Gerechnet wird mit der Länge eines Schlags in der Schleife, nicht mit dem gerundeten Tempo.
    init(heard: Double, bpm: Int, beats: Int) {
        let seconds = Double(ClickSound.framesPerBeat(bpm)) / ClickSound.sampleRate
        // Vor dem ersten hörbaren Klick wartet die Note auf Schlag 1.
        let position = max(0, heard) / seconds
        beat = Int(position.rounded(.down)) % max(1, beats)
        bar = Int(position.rounded(.down)) / max(1, beats)
        share = position - position.rounded(.down)
    }
}

/// Metronom. Der Klang läuft als Schleife, und die Note auf den Stufen folgt genau diesem Klang (`moment`), nicht einem Zeitgeber.
@MainActor
@Observable
final class Metronome {
    private(set) var bpm = 80
    private(set) var beatsPerBar = 4
    private(set) var isRunning = false
    /// Der Ton ließ sich nicht starten: ehrlich zeigen statt stumm „läuft“.
    private(set) var hasFailed = false
    /// Wann es zuletzt verstummt ist, auch durch einen Anruf im Hintergrund.
    @ObservationIgnored private(set) var stoppedAt: Date?

    @ObservationIgnored private let output: ClickOutput
    /// Nur für Bildschirmfotos: hält das Bild auf einem Schlag an.
    @ObservationIgnored private var still: BeatMoment?
    @ObservationIgnored private var tapTempo = TapTempo()
    @ObservationIgnored private var interruption: NSObjectProtocol?

    init(output: ClickOutput? = nil) {
        self.output = output ?? EngineClickOutput()
        self.output.onReset = { [weak self] in self?.recover() }
        interruption = AudioInterruption.observe { [weak self] began in
            // Anruf oder Wecker: Der Knopf zeigt danach „Start“, weil wirklich nichts mehr klickt.
            if began { self?.stop() }
        }
    }

    /// Wo der Klick jetzt ist; `nil`, solange nichts zu hören ist. Wird bei jedem Bild neu gefragt.
    var moment: BeatMoment? {
        guard isRunning else { return nil }
        if let still { return still }
        return output.heardSeconds.map { BeatMoment(heard: $0, bpm: bpm, beats: beatsPerBar) }
    }

    #if DEBUG
    /// Bildschirmfoto „läuft gerade, Schlag 3“ ohne Ton (`-shotBeat 3`); mit `-shotShare 0.87` mitten im Sprung.
    func freeze(onBeat number: Int, bar: Int = 0) {
        still = BeatMoment(beat: number - 1, share: UserDefaults.standard.double(forKey: "shotShare"), bar: bar)
        isRunning = true
    }
    #endif

    func setBpm(_ value: Int) {
        let next = TempoLadder.clamp(value)
        guard next != bpm else { return }
        bpm = next
        if isRunning { begin() }
    }

    func setBeats(_ value: Int) {
        let next = min(max(value, 1), 16)
        guard next != beatsPerBar else { return }
        beatsPerBar = next
        if isRunning { begin() }
    }

    func toggle() { isRunning ? stop() : start() }

    /// Tap-Tempo: Tempo aus den letzten Fingertipps.
    func tap(at time: TimeInterval = ProcessInfo.processInfo.systemUptime) {
        if let measured = tapTempo.tap(at: time) { setBpm(measured) }
    }

    func start() {
        guard !isRunning else { return }
        begin()
    }

    func stop() {
        if isRunning {
            output.stop()
            stoppedAt = Date()
        }
        isRunning = false
        still = nil
        KeepAwake.set(.metronome, false)
    }

    private func recover() {
        guard isRunning else { return }
        output.stop()
        begin()
    }

    private func begin() {
        do {
            try output.play(ClickSound.bar(bpm: bpm, beats: beatsPerBar))
        } catch {
            output.stop()
            stop()
            hasFailed = true
            return
        }
        hasFailed = false
        isRunning = true
        KeepAwake.set(.metronome, true)
    }
}

/// Unterbrechung des Tons durch Anruf, Wecker oder eine andere App.
enum AudioInterruption {
    /// Ruft mit `true` beim Beginn und mit `false` am Ende auf, auf dem Hauptfaden.
    @MainActor
    static func observe(_ report: @escaping @MainActor (Bool) -> Void) -> NSObjectProtocol {
        NotificationCenter.default.addObserver(forName: AVAudioSession.interruptionNotification, object: nil, queue: .main) { note in
            guard let raw = note.userInfo?[AVAudioSessionInterruptionTypeKey] as? UInt,
                  let kind = AVAudioSession.InterruptionType(rawValue: raw) else { return }
            MainActor.assumeIsolated { report(kind == .began) }
        }
    }
}
