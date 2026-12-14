import AVFoundation
import Foundation
import Observation

/// Aufnahme eines Durchgangs und Wiedergabe zum Vergleich. Dateien liegen im App-Ordner und verlassen das iPhone nie.
@MainActor
@Observable
final class TakeRecorder {
    enum Status: Equatable { case idle, recording, denied, failed }

    private(set) var status: Status = .idle
    /// Aufnahme, die gerade abgespielt wird.
    private(set) var playingID: UUID?
    private(set) var recordingStarted: Date?

    @ObservationIgnored private var recorder: AVAudioRecorder?
    @ObservationIgnored private var player: AVAudioPlayer?
    @ObservationIgnored private var pendingURL: URL?
    private let finish = PlaybackFinish()

    /// Startet die Aufnahme (fragt beim ersten Mal nach dem Mikrofon).
    func startRecording(in folder: URL) {
        guard status != .recording else { return }
        stopPlayback()
        switch AVAudioApplication.shared.recordPermission {
        case .granted:
            begin(in: folder)
        case .denied:
            status = .denied
        default:
            AVAudioApplication.requestRecordPermission { granted in
                Task { @MainActor in
                    if granted { self.begin(in: folder) } else { self.status = .denied }
                }
            }
        }
    }

    /// Beendet die Aufnahme und gibt Dateiname und Länge zurück (`nil`, wenn nichts aufgenommen wurde).
    func stopRecording() -> (fileName: String, seconds: Double)? {
        guard status == .recording, let recorder, let url = pendingURL else { return nil }
        let seconds = recorder.currentTime
        recorder.stop()
        self.recorder = nil
        pendingURL = nil
        status = .idle
        recordingStarted = nil
        guard seconds >= 1 else {
            try? FileManager.default.removeItem(at: url)
            return nil
        }
        return (url.lastPathComponent, seconds)
    }

    func play(_ take: Take, in folder: URL) {
        if playingID == take.id {
            stopPlayback()
            return
        }
        stopPlayback()
        AudioSessionHelper.activate(recording: false)
        let url = folder.appendingPathComponent(take.fileName)
        guard let player = try? AVAudioPlayer(contentsOf: url) else { return }
        finish.onFinish = {
            Task { @MainActor in self.stopPlayback() }
        }
        player.delegate = finish
        player.play()
        self.player = player
        playingID = take.id
    }

    func stopPlayback() {
        player?.stop()
        player = nil
        playingID = nil
    }

    func stopAll() {
        _ = stopRecording()
        stopPlayback()
    }

    private func begin(in folder: URL) {
        AudioSessionHelper.activate(recording: true)
        try? FileManager.default.createDirectory(at: folder, withIntermediateDirectories: true)
        let url = folder.appendingPathComponent("\(UUID().uuidString).m4a")
        let settings: [String: Any] = [
            AVFormatIDKey: Int(kAudioFormatMPEG4AAC),
            AVSampleRateKey: 44_100,
            AVNumberOfChannelsKey: 1,
            AVEncoderAudioQualityKey: AVAudioQuality.high.rawValue
        ]
        do {
            let recorder = try AVAudioRecorder(url: url, settings: settings)
            guard recorder.record() else {
                status = .failed
                return
            }
            self.recorder = recorder
            pendingURL = url
            recordingStarted = Date()
            status = .recording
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
