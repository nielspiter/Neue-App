import AVFoundation
import Foundation
import Observation
import UIKit

// MARK: - Tonhöhe → Notenname (reine Rechnung)

struct NoteReading: Equatable {
    /// MIDI-Nummer der nächsten Note (A4 = 69).
    var midi: Int
    /// Abweichung von dieser Note in Cent (−50 bis +50).
    var cents: Double
    var frequency: Double
}

enum NoteMath {
    static let defaultA4 = 440.0
    static let a4Range = 430.0...450.0

    /// Nächste Note und Abweichung in Cent für eine Frequenz, bezogen auf den Kammerton `a4`.
    static func reading(frequency: Double, a4: Double = defaultA4) -> NoteReading? {
        guard frequency > 0, a4 > 0, frequency.isFinite else { return nil }
        let exact = 69 + 12 * log2(frequency / a4)
        let midi = Int(exact.rounded())
        return NoteReading(midi: midi, cents: (exact - Double(midi)) * 100, frequency: frequency)
    }

    static func frequency(midi: Int, a4: Double = defaultA4) -> Double {
        a4 * pow(2, Double(midi - 69) / 12)
    }

    /// Notennamen je Sprache: Deutsch und Polnisch mit H (B = H♭), Niederländisch mit Bes/B,
    /// Französisch, Spanisch, Italienisch und Portugiesisch mit Do-Re-Mi, Englisch mit Buchstaben.
    enum NameSystem: Equatable {
        case german, dutch, english, solfegeFrench, solfege
    }

    static func system(for language: String) -> NameSystem {
        switch language {
        case "de", "pl": return .german
        case "nl": return .dutch
        case "fr": return .solfegeFrench
        case "es", "it", "pt": return .solfege
        default: return .english
        }
    }

    static func names(_ system: NameSystem) -> [String] {
        switch system {
        case .german: return ["C", "Cis", "D", "Es", "E", "F", "Fis", "G", "Gis", "A", "B", "H"]
        case .dutch: return ["C", "Cis", "D", "Es", "E", "F", "Fis", "G", "Gis", "A", "Bes", "B"]
        case .english: return ["C", "C♯", "D", "E♭", "E", "F", "F♯", "G", "A♭", "A", "B♭", "B"]
        case .solfegeFrench: return ["Do", "Do♯", "Ré", "Mi♭", "Mi", "Fa", "Fa♯", "Sol", "La♭", "La", "Si♭", "Si"]
        case .solfege: return ["Do", "Do♯", "Re", "Mi♭", "Mi", "Fa", "Fa♯", "Sol", "La♭", "La", "Si♭", "Si"]
        }
    }

    /// Name ohne Oktave, z. B. „H“ oder „Si“.
    static func name(midi: Int, system: NameSystem) -> String {
        let pitchClass = ((midi % 12) + 12) % 12
        return names(system)[pitchClass]
    }

    /// Oktave in wissenschaftlicher Zählung (A4 = Kammerton, C4 = eingestrichenes C).
    static func octave(midi: Int) -> Int {
        Int((Double(midi) / 12).rounded(.down)) - 1
    }
}

// MARK: - Tonhöhe erkennen (YIN-Verfahren, reine Rechnung)

enum PitchDetector {
    /// Grundfrequenz eines Ausschnitts nach dem YIN-Verfahren (de Cheveigné & Kawahara 2002), vereinfacht:
    /// Differenzfunktion, normierte Summe, erste Stelle unter der Schwelle, Feinstellung per Parabel.
    /// `nil` bei Stille oder ohne klare Tonhöhe.
    static func detect(_ samples: [Float], sampleRate: Double, minFrequency: Double = 30, maxFrequency: Double = 2000,
                       threshold: Float = 0.15, silence: Float = 0.01) -> Double? {
        let count = samples.count
        guard count >= 64, sampleRate > 0 else { return nil }
        var energy: Float = 0
        for value in samples { energy += value * value }
        guard (energy / Float(count)).squareRoot() >= silence else { return nil }

        let window = count / 2
        let tauMin = max(2, Int(sampleRate / maxFrequency))
        let tauMax = min(window - 1, Int(sampleRate / minFrequency))
        guard tauMax > tauMin + 2 else { return nil }

        var difference = [Float](repeating: 0, count: tauMax + 1)
        samples.withUnsafeBufferPointer { x in
            for tau in 1...tauMax {
                var sum: Float = 0
                for j in 0..<window {
                    let delta = x[j] - x[j + tau]
                    sum += delta * delta
                }
                difference[tau] = sum
            }
        }

        var normalized = [Float](repeating: 1, count: tauMax + 1)
        var running: Float = 0
        for tau in 1...tauMax {
            running += difference[tau]
            normalized[tau] = running > 0 ? difference[tau] * Float(tau) / running : 1
        }

        var chosen: Int?
        var tau = tauMin
        while tau <= tauMax {
            if normalized[tau] < threshold {
                while tau + 1 <= tauMax && normalized[tau + 1] < normalized[tau] { tau += 1 }
                chosen = tau
                break
            }
            tau += 1
        }
        guard let best = chosen else { return nil }

        var refined = Double(best)
        if best > 1 && best < tauMax {
            let left = Double(normalized[best - 1]), middle = Double(normalized[best]), right = Double(normalized[best + 1])
            let denominator = left - 2 * middle + right
            if abs(denominator) > 1e-9 { refined += 0.5 * (left - right) / denominator }
        }
        guard refined > 0 else { return nil }
        let frequency = sampleRate / refined
        return (minFrequency...maxFrequency).contains(frequency) ? frequency : nil
    }
}

// MARK: - Stimmgerät (Mikrofon, alles auf dem Gerät)

@MainActor
@Observable
final class TunerEngine {
    enum Status: Equatable { case idle, listening, denied, unavailable }

    private(set) var status: Status = .idle
    private(set) var reading: NoteReading?
    /// Kammerton (Standard 440 Hz), im Profil und im Stimmgerät einstellbar.
    var a4: Double = TunerEngine.storedA4

    nonisolated static let a4Key = "tuner.a4"

    static var storedA4: Double {
        let value = UserDefaults.standard.double(forKey: a4Key)
        return NoteMath.a4Range.contains(value) ? value : NoteMath.defaultA4
    }

    @ObservationIgnored private var engine: AVAudioEngine?
    @ObservationIgnored private var lastHeard = Date.distantPast
    @ObservationIgnored private var interruption: NSObjectProtocol?
    /// Durch einen Anruf angehalten: danach von selbst weiterhören.
    @ObservationIgnored private var wasInterrupted = false
    @ObservationIgnored private var background: NSObjectProtocol?

    init() {
        // Ton im Hintergrund gehört dem Metronom und einer Aufnahme. Das Stimmgerät lässt das Mikrofon sofort los, wenn die App
        // nach hinten geht oder der Bildschirm gesperrt wird; beim Zurückkommen startet die offene Seite es wieder.
        background = NotificationCenter.default.addObserver(forName: UIApplication.didEnterBackgroundNotification, object: nil, queue: .main) { [weak self] _ in
            MainActor.assumeIsolated {
                self?.wasInterrupted = false
                self?.stop()
            }
        }
        interruption = AudioInterruption.observe { [weak self] began in
            guard let self else { return }
            if began {
                self.wasInterrupted = self.status == .listening
                self.stop()
            } else if self.wasInterrupted {
                self.wasInterrupted = false
                self.start()
            }
        }
    }

    func setA4(_ value: Double) {
        a4 = min(max(value, NoteMath.a4Range.lowerBound), NoteMath.a4Range.upperBound)
        UserDefaults.standard.set(a4, forKey: Self.a4Key)
    }

    func start() {
        guard status != .listening else { return }
        // Bildschirmfotos (`-shotOpen tuner`): Beispiel-Anzeige (A, 4 Cent hoch) ohne Mikrofon-Abfrage, damit die
        // Systemabfrage nicht über den folgenden Fotos stehen bleibt. Im normalen Betrieb fragt erst das Öffnen des Stimmgeräts.
        // `-shotHertz 0` zeigt die Seite ohne Ton, jede andere Zahl diesen Ton.
        let values = UserDefaults.standard
        if values.string(forKey: "shotOpen") == "tuner" || values.string(forKey: "shotTool") == "tune" {
            status = .listening
            KeepAwake.set(.tuner, true)
            let hertz = values.object(forKey: "shotHertz") == nil ? a4 * pow(2, 4.0 / 1200) : values.double(forKey: "shotHertz")
            reading = NoteMath.reading(frequency: hertz, a4: a4)
            return
        }
        switch AVAudioApplication.shared.recordPermission {
        case .granted:
            begin()
        case .denied:
            status = .denied
        default:
            AVAudioApplication.requestRecordPermission { granted in
                Task { @MainActor [weak self] in
                    guard let self else { return }
                    if granted { self.begin() } else { self.status = .denied }
                }
            }
        }
    }

    func stop() {
        engine?.inputNode.removeTap(onBus: 0)
        engine?.stop()
        engine = nil
        if status == .listening { status = .idle }
        reading = nil
        KeepAwake.set(.tuner, false)
    }

    private func begin() {
        // Die Frage nach dem Mikrofon kann zweimal beantwortet ankommen: nur einmal zuhören.
        guard status != .listening, UIApplication.shared.applicationState != .background else { return }
        AudioSessionHelper.activate(recording: true)
        let engine = AVAudioEngine()
        let input = engine.inputNode
        let format = input.outputFormat(forBus: 0)
        guard format.sampleRate > 0, format.channelCount > 0 else {
            status = .unavailable
            return
        }
        input.installTap(onBus: 0, bufferSize: 4096, format: format, block: Self.makeTap(sampleRate: format.sampleRate) { frequency in
            Task { @MainActor in self.heard(frequency) }
        })
        do {
            try engine.start()
            self.engine = engine
            status = .listening
            KeepAwake.set(.tuner, true)
        } catch {
            input.removeTap(onBus: 0)
            status = .unavailable
        }
    }

    private func heard(_ frequency: Double?) {
        guard status == .listening else { return }
        if let frequency, let next = NoteMath.reading(frequency: frequency, a4: a4) {
            reading = next
            lastHeard = Date()
        } else if Date().timeIntervalSince(lastHeard) > 1.2 {
            // Kurz halten, damit die Anzeige zwischen zwei Tönen nicht flackert.
            reading = nil
        }
    }

    /// Der Abgriff läuft auf dem Audio-Faden, deshalb außerhalb des Hauptakteurs gebaut.
    nonisolated private static func makeTap(sampleRate: Double, report: @escaping @Sendable (Double?) -> Void) -> AVAudioNodeTapBlock {
        { buffer, _ in
            guard let channel = buffer.floatChannelData?[0] else { return }
            let samples = Array(UnsafeBufferPointer(start: channel, count: Int(buffer.frameLength)))
            report(PitchDetector.detect(samples, sampleRate: sampleRate))
        }
    }
}

/// Gemeinsame Einstellung der Audio-Sitzung: nur Wiedergabe (Metronom) oder Wiedergabe und Aufnahme (Stimmgerät, Aufnahme).
enum AudioSessionHelper {
    static func activate(recording: Bool) {
        let session = AVAudioSession.sharedInstance()
        do {
            if recording {
                if session.category != .playAndRecord {
                    try session.setCategory(.playAndRecord, mode: .default, options: [.defaultToSpeaker, .allowBluetoothA2DP])
                }
            } else if session.category != .playAndRecord && session.category != .playback {
                try session.setCategory(.playback, mode: .default, options: [.mixWithOthers])
            }
            try session.setActive(true)
        } catch {
            // Ohne Audio-Sitzung bleibt das Werkzeug still; die Ansicht zeigt den Zustand.
        }
    }
}
