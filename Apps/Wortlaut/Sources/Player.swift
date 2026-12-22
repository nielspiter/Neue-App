import AVFoundation
import Observation

/// Spielt die Tondatei eines Gesprächs ab; die Abschrift folgt der Zeit.
@MainActor
@Observable
final class Player {
    private(set) var isPlaying = false
    private(set) var currentTime: Double = 0
    private(set) var duration: Double = 0
    private(set) var rate: Float = 1
    private var player: AVAudioPlayer?
    private var timer: Timer?

    /// Alle Abspieler anhalten (eine Aufnahme beginnt).
    static let stopAll = Notification.Name("wortlaut.player.stopAll")
    static let rates: [Float] = [1, 1.25, 1.5, 2]

    private var loadedURL: URL?

    func load(_ url: URL?, fallbackDuration: Double) {
        if player != nil, url == loadedURL { return }
        loadedURL = url
        duration = fallbackDuration
        guard let url, FileManager.default.fileExists(atPath: url.path),
              let player = try? AVAudioPlayer(contentsOf: url) else { return }
        player.enableRate = true
        player.prepareToPlay()
        self.player = player
        duration = player.duration
    }

    /// Beispiel-Gespräche für Bildschirmfotos haben keinen Ton; die Bedienung soll dort trotzdem normal aussehen.
    var hasAudio: Bool { player != nil || UserDefaults.standard.bool(forKey: "seedDemo") }

    func toggle() {
        guard let player else { return }
        if player.isPlaying {
            player.pause()
            isPlaying = false
            stopTimer()
        } else {
            try? AVAudioSession.sharedInstance().setCategory(.playback, mode: .spokenAudio)
            try? AVAudioSession.sharedInstance().setActive(true)
            player.currentTime = currentTime
            player.rate = rate
            player.play()
            isPlaying = true
            startTimer()
        }
    }

    func seek(to seconds: Double) {
        let target = max(0, min(seconds, duration))
        player?.currentTime = target
        currentTime = target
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
        if !player.isPlaying {
            isPlaying = false
            stopTimer()
        }
    }
}
