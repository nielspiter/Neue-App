import AVFoundation
import Observation
import SwiftUI

/// Spielt die Tondatei eines Gesprächs ab; die Abschrift folgt der Zeit.
@MainActor
@Observable
final class Player {
    private(set) var isPlaying = false
    private(set) var currentTime: Double = 0
    private(set) var duration: Double = 0
    private(set) var rate: Float = 1
    /// Das iPhone hat das Abspielen abgelehnt, etwa während eines Telefonats. Die Ansicht sagt es und setzt es zurück.
    var didNotStart = false
    private var player: AVAudioPlayer?
    private var timer: Timer?

    /// Alle Abspieler anhalten (eine Aufnahme beginnt).
    static let stopAll = Notification.Name("wortlaut.player.stopAll")
    static let rates: [Float] = [1, 1.25, 1.5, 2]

    private var loadedURL: URL?
    /// Ende des Absatzes, wenn nur er zu hören sein soll.
    private var stopsAt: Double?

    func load(_ url: URL?, fallbackDuration: Double) {
        if player != nil, url == loadedURL { return }
        loadedURL = url
        duration = fallbackDuration
        #if DEBUG
        // Bildschirmfoto der laufenden Wiedergabe: Beispiel-Gespräche haben keinen Ton.
        if UserDefaults.standard.bool(forKey: "shotPlaying") { isPlaying = true; currentTime = 222 }
        #endif
        guard let url, FileManager.default.fileExists(atPath: url.path),
              let player = try? AVAudioPlayer(contentsOf: url) else { return }
        player.enableRate = true
        player.prepareToPlay()
        self.player = player
        duration = player.duration
    }

    /// Beispiel-Gespräche für Bildschirmfotos haben keinen Ton; die Bedienung soll dort trotzdem normal aussehen.
    var hasAudio: Bool { player != nil || UserDefaults.standard.bool(forKey: "seedDemo") }

    /// Es läuft nur eine einzelne Stelle (`play(from:until:)`), nicht das ganze Gespräch.
    var playsPassage: Bool { isPlaying && stopsAt != nil }

    func toggle() {
        stopsAt = nil
        guard let player else { return }
        if player.isPlaying {
            player.pause()
            isPlaying = false
            stopTimer()
        } else {
            start(player)
        }
    }

    /// Spielt nur eine Stelle (ein Absatz in „Wer spricht?“).
    func play(from start: Double, until end: Double) {
        guard let player else { return }
        seek(to: start)
        stopsAt = max(start + 1, end)
        if !player.isPlaying { self.start(player) }
    }

    private func start(_ player: AVAudioPlayer) {
        try? AVAudioSession.sharedInstance().setCategory(.playback, mode: .spokenAudio)
        try? AVAudioSession.sharedInstance().setActive(true)
        player.currentTime = currentTime
        player.rate = rate
        guard player.play() else {
            stopsAt = nil
            didNotStart = true
            return
        }
        isPlaying = true
        startTimer()
    }

    func seek(to seconds: Double) {
        let target = max(0, min(seconds, duration))
        player?.currentTime = target
        currentTime = target
        stopsAt = nil
    }

    /// Merkt die Stelle nur vor (beim Blättern): Abspielen beginnt dort.
    func cue(to seconds: Double) {
        guard !isPlaying else { return }
        currentTime = max(0, min(seconds, duration))
    }

    func pause() {
        guard isPlaying else { return }
        player?.pause()
        isPlaying = false
        stopTimer()
    }

    func skip(_ delta: Double) { seek(to: currentTime + delta) }

    func cycleRate() {
        let index = Self.rates.firstIndex(of: rate) ?? 0
        rate = Self.rates[(index + 1) % Self.rates.count]
        player?.rate = rate
    }

    /// „1,25×“ in der Schreibweise der App-Sprache.
    static func rateText(_ rate: Float) -> String {
        Double(rate).formatted(.number.precision(.fractionLength(0...2)).locale(AppLanguageChoice.locale)) + "×"
    }

    func stop() {
        player?.stop()
        isPlaying = false
        stopTimer()
    }

    private func startTimer() {
        stopTimer()
        timer = Timer.scheduledTimer(withTimeInterval: 0.2, repeats: true) { [weak self] _ in
            Task { @MainActor in self?.tick() }
        }
    }

    private func stopTimer() {
        timer?.invalidate()
        timer = nil
    }

    private func tick() {
        guard let player else { return }
        currentTime = player.currentTime
        if let stopsAt, currentTime >= stopsAt { pause(); self.stopsAt = nil }
        if !player.isPlaying {
            isPlaying = false
            stopTimer()
        }
    }
}

/// Sagt, wenn ein Tipp auf „Abspielen“ nichts bewirkt hat.
struct PlayFailureAlert: ViewModifier {
    let player: Player
    /// Liegt ein Blatt mit demselben Abspieler darüber, meldet es dort.
    var isCovered = false

    func body(content: Content) -> some View {
        content.alert(T("player.failed"), isPresented: Binding(get: { player.didNotStart && !isCovered }, set: { if !$0 { player.didNotStart = false } })) {
            Button(T("common.ok")) {}
        }
    }
}
