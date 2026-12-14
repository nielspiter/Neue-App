import AVFoundation
import Foundation
import Observation

/// Klick des Metronoms, selbst erzeugt (keine Audiodatei): kurzer Sinus mit schnell abfallender Hüllkurve.
/// Schlag 1 jedes Takts ist höher und lauter.
enum ClickSound {
    static let sampleRate = 44_100.0
    static let accentFrequency = 1_760.0
    static let beatFrequency = 1_175.0
    static let clickSeconds = 0.035

    /// Ein ganzer Takt als Abtastwerte: `beats` Schläge im Abstand von 60/bpm Sekunden, Klick am Anfang jedes Schlags.
    static func bar(bpm: Int, beats: Int, sampleRate: Double = sampleRate) -> [Float] {
        let bpm = TempoLadder.clamp(bpm)
        let beats = min(max(beats, 1), 16)
        let framesPerBeat = Int((sampleRate * 60 / Double(bpm)).rounded())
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

/// Metronom über AVAudioEngine: ein Takt wird als Puffer erzeugt und in Schleife gespielt (genaues Timing
/// ohne Zeitgeber). Die Schlag-Anzeige in der Ansicht folgt einem Zeitgeber und ist nur Anzeige.
@MainActor
@Observable
final class Metronome {
    private(set) var bpm = 80
    private(set) var beatsPerBar = 4
    private(set) var isRunning = false
    /// Aktueller Schlag (0 = Schlag 1) für die Anzeige.
    private(set) var beat = 0

    @ObservationIgnored private var engine: AVAudioEngine?
    @ObservationIgnored private var player: AVAudioPlayerNode?
    @ObservationIgnored private var timer: Timer?
    @ObservationIgnored private var startedAt = Date()
    @ObservationIgnored private var tapTempo = TapTempo()
    @ObservationIgnored private var configObserver: NSObjectProtocol?

    func setBpm(_ value: Int) {
        let next = TempoLadder.clamp(value)
        guard next != bpm else { return }
        bpm = next
        if isRunning { restart() }
    }

    func setBeats(_ value: Int) {
        let next = min(max(value, 1), 16)
        guard next != beatsPerBar else { return }
        beatsPerBar = next
        if isRunning { restart() }
    }

    func toggle() { isRunning ? stop() : start() }

    /// Tap-Tempo: Tempo aus den letzten Fingertipps.
    func tap(at time: TimeInterval = ProcessInfo.processInfo.systemUptime) {
        if let measured = tapTempo.tap(at: time) { setBpm(measured) }
    }

    func start() {
        guard !isRunning else { return }
        AudioSessionHelper.activate(recording: false)
        let engine = AVAudioEngine()
        let player = AVAudioPlayerNode()
        guard let format = AVAudioFormat(standardFormatWithSampleRate: ClickSound.sampleRate, channels: 1) else { return }
        engine.attach(player)
        engine.connect(player, to: engine.mainMixerNode, format: format)
        do {
            try engine.start()
        } catch {
            return
        }
        self.engine = engine
        self.player = player
        configObserver = NotificationCenter.default.addObserver(
            forName: .AVAudioEngineConfigurationChange, object: engine, queue: .main
        ) { _ in
            // z. B. Kopfhörer eingesteckt oder Aufnahme gestartet: Klang neu aufsetzen.
            Task { @MainActor in self.recover() }
        }
        isRunning = true
        schedule()
    }

    func stop() {
        timer?.invalidate()
        timer = nil
        player?.stop()
        engine?.stop()
        if let configObserver { NotificationCenter.default.removeObserver(configObserver) }
        configObserver = nil
        player = nil
        engine = nil
        isRunning = false
        beat = 0
    }

    private func restart() {
        guard isRunning, let player else { return }
        player.stop()
        schedule()
    }

    private func recover() {
        guard isRunning else { return }
        stop()
        start()
    }

    private func schedule() {
        guard let engine, let player,
              let format = AVAudioFormat(standardFormatWithSampleRate: ClickSound.sampleRate, channels: 1) else { return }
        let samples = ClickSound.bar(bpm: bpm, beats: beatsPerBar)
        guard let buffer = AVAudioPCMBuffer(pcmFormat: format, frameCapacity: AVAudioFrameCount(samples.count)),
              let channel = buffer.floatChannelData?[0] else { return }
        buffer.frameLength = AVAudioFrameCount(samples.count)
        samples.withUnsafeBufferPointer { source in
            if let base = source.baseAddress { channel.update(from: base, count: samples.count) }
        }
        if !engine.isRunning { try? engine.start() }
        player.scheduleBuffer(buffer, at: nil, options: .loops, completionHandler: nil)
        player.play()
        startedAt = Date()
        beat = 0
        timer?.invalidate()
        let interval = 60.0 / Double(bpm)
        let timer = Timer(timeInterval: interval, repeats: true) { _ in
            Task { @MainActor in self.advance() }
        }
        RunLoop.main.add(timer, forMode: .common)
        self.timer = timer
    }

    private func advance() {
        guard isRunning else { return }
        let elapsed = Date().timeIntervalSince(startedAt)
        let beats = Int((elapsed * Double(bpm) / 60).rounded())
        beat = beats % max(beatsPerBar, 1)
    }
}
