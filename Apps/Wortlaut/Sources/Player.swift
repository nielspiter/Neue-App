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

    var hasAudio: Bool { player != nil }

    func toggle() {
        guard let player else { return }
        if player.isPlaying {
            player.pause()
            isPlaying = false
            stopTimer()
        } else {
            try? AVAudioSession.sharedInstance().setCategory(.playback, mode: .spokenAudio)
            try? AVAudioSession.sharedInstance().setActive(true)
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
