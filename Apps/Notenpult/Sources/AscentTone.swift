import AudioToolbox
import Foundation

/// Der kurze Ton beim Aufstieg: Jede Stufe der Tempotreppe klingt einen Schritt der Tonleiter höher. Er läuft als Systemton und schweigt
/// darum, wenn das iPhone stumm geschaltet ist; eine eigene Einstellung braucht es nicht.
@MainActor
enum AscentTone {
    private static var sound: SystemSoundID = 0

    /// Tonhöhe der Stufe in Hertz: C-Dur ab c2, nach drei Oktaven wieder von vorn, damit es nie schrill wird.
    nonisolated static func frequency(_ step: Int) -> Double {
        let place = max(0, step) % 21
        let steps = [0, 2, 4, 5, 7, 9, 11][place % 7] + 12 * (place / 7)
        return 523.25 * pow(2, Double(steps) / 12)
    }

    static func play(step: Int) {
        let url = FileManager.default.temporaryDirectory.appendingPathComponent("stufe.wav")
        guard (try? wave(step).write(to: url)) != nil else { return }
        if sound != 0 { AudioServicesDisposeSystemSoundID(sound) }
        sound = 0
        guard AudioServicesCreateSystemSoundID(url as CFURL, &sound) == kAudioServicesNoError else { return }
        AudioServicesPlaySystemSound(sound)
    }

    /// Weicher Anschlag, der in gut einer Drittelsekunde verklingt.
    nonisolated static func wave(_ step: Int, rate: Int = 22_050) -> Data {
        let pitch = frequency(step)
        return DemoSound.file((0..<rate * 2 / 5).map { frame -> Int16 in
            let time = Double(frame) / Double(rate)
            let angle: Double = 2 * Double.pi * pitch * time
            let tone: Double = sin(angle) + 0.25 * sin(2 * angle)
            let loudness: Double = min(1, time / 0.006) * exp(-time * 11) * 9_000
            return Int16(tone * loudness)
        }, rate: rate)
    }
}
