import Foundation
import AVFoundation
import UserNotifications
import Observation

/// Einstellungen des Weckers (nur auf dem iPhone, UserDefaults).
enum AlarmSettings {
    static let hourKey = "nacht.alarm.hour"
    static let minuteKey = "nacht.alarm.minute"
    static let windowKey = "nacht.alarm.window"
    static let enabledKey = "nacht.alarm.enabled"
    static let snoozeKey = "nacht.alarm.snooze"
    static let reminderKey = "nacht.reminder.enabled"
    static let reminderHourKey = "nacht.reminder.hour"
    static let reminderMinuteKey = "nacht.reminder.minute"

    /// Fenster, die man wählen kann (Minuten). 0 = ohne sanften Anlauf, klingelt genau zur Weckzeit.
    static let windows = [0, 10, 20, 30]
}

/// Der Wecker. Solange die Nacht läuft, bleibt die App mit einem stillen Ton wach (Hintergrund-Audio); im Fenster
/// beginnt der eigene Glockenton leise und wird bis zur Weckzeit voll laut. Als Sicherung plant die App zusätzlich
/// Mitteilungen mit Ton zur Weckzeit und ab iOS 26 einen System-Wecker (SystemAlarm), falls die App beendet wurde.
@MainActor
@Observable
final class AlarmEngine {
    enum State: Equatable {
        case idle
        case sleeping(alarm: Date?, window: Int)
        case ringing(alarm: Date)
    }

    private(set) var state: State = .idle
    private(set) var startedAt: Date?

    private var silence: AVAudioPlayer?
    private var chime: AVAudioPlayer?
    private var timer: Timer?

    static let backupIDs = ["nacht.alarm.backup.0", "nacht.alarm.backup.1", "nacht.alarm.backup.2"]

    var isRunning: Bool { state != .idle }

    /// Nacht beginnen. `alarm == nil`: ohne Wecker (nur Tagebuch).
    func start(alarm: Date?, windowMinutes: Int, now: Date = .now) {
        startedAt = now
        state = .sleeping(alarm: alarm, window: windowMinutes)
        // Ohne Wecker bleibt die App nicht wach: Hintergrund-Audio nur, wenn morgens wirklich ein Ton kommt (Apple 2.5.4).
        guard let alarm else { return }
        configureSession()
        silence = player(resource: "stille", volume: 0.0)
        silence?.play()
        scheduleBackup(at: alarm)
        startTimer()
    }

    /// Schlummern: Ton aus, in `minutes` Minuten wieder (kurzer Anlauf von zwei Minuten).
    func snooze(minutes: Int, now: Date = .now) {
        chime?.stop()
        let next = now.addingTimeInterval(Double(minutes) * 60)
        state = .sleeping(alarm: next, window: min(2, minutes))
        Self.cancelBackup()
        scheduleBackup(at: next)
    }

    /// Wecker aus und Nacht beenden. Gibt den Beginn der Nacht zurück.
    @discardableResult
    func stop() -> Date? {
        timer?.invalidate()
        timer = nil
        chime?.stop()
        silence?.stop()
        chime = nil
        silence = nil
        Self.cancelBackup()
        try? AVAudioSession.sharedInstance().setActive(false, options: .notifyOthersOnDeactivation)
        let began = startedAt
        state = .idle
        startedAt = nil
        return began
    }

    /// Ton kurz anspielen (Einstellungen), höchstens drei Sekunden.
    func preview() {
        configureSession()
        let sample = player(resource: "morgenglocken", volume: 0.6)
        chime = sample
        sample?.play()
        Task { [weak self] in
            try? await Task.sleep(nanoseconds: 3_000_000_000)
            if self?.state == .idle { self?.chime?.stop() }
        }
    }

    // MARK: Ablauf in der Nacht

    private func startTimer() {
        timer?.invalidate()
        let timer = Timer(timeInterval: 5, repeats: true) { [weak self] _ in
            Task { @MainActor in self?.tick(now: .now) }
        }
        RunLoop.main.add(timer, forMode: .common)
        self.timer = timer
        tick(now: .now)
    }

    func tick(now: Date) {
        switch state {
        case .idle:
            return
        case let .sleeping(alarm, window):
            guard let alarm, AlarmPlan.isRinging(at: now, alarm: alarm, windowMinutes: window) else { return }
            if chime == nil || chime?.isPlaying == false {
                chime = player(resource: "morgenglocken", volume: 0)
                chime?.numberOfLoops = -1
                chime?.play()
            }
            chime?.volume = AlarmPlan.volume(at: now, alarm: alarm, windowMinutes: window)
            if now >= alarm { state = .ringing(alarm: alarm) }
        case .ringing:
            chime?.volume = 1
            if chime?.isPlaying == false { chime?.play() }
        }
    }

    // MARK: Ton

    private func configureSession() {
        let session = AVAudioSession.sharedInstance()
        try? session.setCategory(.playback, mode: .default, options: [])
        try? session.setActive(true)
    }

    private func player(resource: String, volume: Float) -> AVAudioPlayer? {
        guard let url = Bundle.main.url(forResource: resource, withExtension: "wav"),
              let player = try? AVAudioPlayer(contentsOf: url) else { return nil }
        player.numberOfLoops = -1
        player.volume = volume
        player.prepareToPlay()
        return player
    }

    // MARK: Sicherung über Mitteilungen

    private func scheduleBackup(at alarm: Date) {
        let center = UNUserNotificationCenter.current()
        for (index, id) in Self.backupIDs.enumerated() {
            let content = UNMutableNotificationContent()
            content.title = T("alarm.backup.title")
            content.body = T("alarm.backup.body")
            content.sound = UNNotificationSound(named: UNNotificationSoundName("morgenglocken.wav"))
            content.interruptionLevel = .timeSensitive
            let date = alarm.addingTimeInterval(Double(index) * 120)
            let parts = Calendar.current.dateComponents([.year, .month, .day, .hour, .minute, .second], from: date)
            let request = UNNotificationRequest(identifier: id, content: content,
                                                trigger: UNCalendarNotificationTrigger(dateMatching: parts, repeats: false))
            center.add(request)
        }
        #if canImport(AlarmKit)
        if #available(iOS 26.0, *) {
            Task { await SystemAlarm.schedule(at: alarm.addingTimeInterval(60)) }
        }
        #endif
    }

    static func cancelBackup() {
        let center = UNUserNotificationCenter.current()
        center.removePendingNotificationRequests(withIdentifiers: backupIDs)
        center.removeDeliveredNotifications(withIdentifiers: backupIDs)
        #if canImport(AlarmKit)
        if #available(iOS 26.0, *) { SystemAlarm.cancel() }
        #endif
    }
}
