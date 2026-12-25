import Foundation
import SwiftData

/// Einstellungen des Weckers, solange sie bearbeitet werden. Erst `save` ändert, was gilt; Schließen verwirft sie.
struct AlarmDraft: Equatable {
    var hour = 7
    var minute = 0
    var window = 20
    var sound = AlarmSound.bells.rawValue
    var snooze = 9
    var vibrate = true

    init() {}

    init(_ defaults: UserDefaults) {
        func number(_ key: String, _ fallback: Int) -> Int { defaults.object(forKey: key) == nil ? fallback : defaults.integer(forKey: key) }
        hour = number(AlarmSettings.hourKey, hour)
        minute = number(AlarmSettings.minuteKey, minute)
        window = number(AlarmSettings.windowKey, window)
        sound = defaults.string(forKey: AlarmSettings.soundKey) ?? sound
        snooze = number(AlarmSettings.snoozeKey, snooze)
        vibrate = defaults.object(forKey: AlarmSettings.vibrateKey) == nil ? true : defaults.bool(forKey: AlarmSettings.vibrateKey)
    }

    /// Für die laufende Nacht: beginnt mit der Zeit, die gerade gestellt ist.
    init(_ defaults: UserDefaults, running alarm: Date, calendar: Calendar = .current) {
        self.init(defaults)
        let parts = calendar.dateComponents([.hour, .minute], from: alarm)
        hour = parts.hour ?? hour
        minute = parts.minute ?? minute
    }

    func save(_ defaults: UserDefaults = .standard) {
        defaults.set(hour, forKey: AlarmSettings.hourKey)
        defaults.set(minute, forKey: AlarmSettings.minuteKey)
        defaults.set(window, forKey: AlarmSettings.windowKey)
        defaults.set(sound, forKey: AlarmSettings.soundKey)
        defaults.set(snooze, forKey: AlarmSettings.snoozeKey)
        defaults.set(vibrate, forKey: AlarmSettings.vibrateKey)
    }

    var minutesOfDay: Int { hour * 60 + minute }
    var clock: String { SleepMath.clockLabel(minutesOfDay: minutesOfDay) }

    func alarm(after now: Date, calendar: Calendar = .current) -> Date {
        AlarmPlan.nextAlarm(hour: hour, minute: minute, after: now, calendar: calendar)
    }
}

/// Beginnt eine Nacht oder ändert ihre Weckzeit. Der Wecker läuft schon mit dem Tippen, nicht erst, wenn der Nachtbildschirm
/// zu sehen ist: Wer das iPhone sofort sperrt, wird trotzdem geweckt.
@MainActor
enum NightStart {
    /// `nil` = es läuft schon eine Nacht (doppelter Tipp).
    @discardableResult
    static func begin(in context: ModelContext, engine: AlarmEngine, withAlarm: Bool,
                      defaults: UserDefaults = .standard, now: Date = .now) -> Night? {
        guard !engine.isRunning else { return nil }
        let draft = AlarmDraft(defaults)
        let alarm = withAlarm ? draft.alarm(after: ShotClock.now(now)) : nil
        let window = withAlarm ? draft.window : 0
        engine.start(alarm: alarm, windowMinutes: window, now: now)
        let night = Night(bedtime: now, alarmTime: alarm, windowMinutes: window, notes: EveningDraft.take(defaults, now: now))
        context.insert(night)
        try? context.save()
        return night
    }

    /// „Ändern“ nach dem Stellen: neue Weckzeit für diese Nacht, sie behält ihren Beginn.
    static func change(_ night: Night, to draft: AlarmDraft, in context: ModelContext, engine: AlarmEngine, now: Date = .now) {
        let alarm = draft.alarm(after: ShotClock.now(now))
        engine.change(alarm: alarm, windowMinutes: draft.window, now: now)
        night.alarmTime = alarm
        night.windowMinutes = draft.window
        try? context.save()
    }
}

/// Abends von selbst dunkel, damit der Bildschirm im Schlafzimmer nicht blendet. Abschaltbar unter „Ich“.
enum EveningLook {
    /// Von 20 bis 6 Uhr.
    static let from = 20, until = 6

    static func isEvening(_ date: Date, calendar: Calendar = .current) -> Bool {
        let hour = calendar.component(.hour, from: date)
        return hour >= from || hour < until
    }

    static func isDark(isOn: Bool, now: Date, calendar: Calendar = .current) -> Bool {
        #if DEBUG
        // Bildschirmfotos hängen nicht von der Uhrzeit des Rechners ab; `-shotEveningDark YES` zeigt den Abend.
        if UserDefaults.standard.object(forKey: "shotStage") != nil { return isOn && UserDefaults.standard.bool(forKey: "shotEveningDark") }
        #endif
        return isOn && isEvening(now, calendar: calendar)
    }
}
