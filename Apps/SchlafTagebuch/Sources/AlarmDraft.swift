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

    /// `keepsTime` = `false`: Ton und Fenster merken, die gewohnte Weckzeit aber lassen.
    func save(_ defaults: UserDefaults = .standard, keepsTime: Bool = true) {
        if keepsTime {
            defaults.set(hour, forKey: AlarmSettings.hourKey)
            defaults.set(minute, forKey: AlarmSettings.minuteKey)
        }
        defaults.set(window, forKey: AlarmSettings.windowKey)
        defaults.set(sound, forKey: AlarmSettings.soundKey)
        defaults.set(snooze, forKey: AlarmSettings.snoozeKey)
        defaults.set(vibrate, forKey: AlarmSettings.vibrateKey)
    }

    /// Tagsüber für höchstens vier Stunden gestellt: ein Wecker für den Mittagsschlaf. Er soll nicht zur neuen Weckzeit für morgens werden.
    func isForNap(now: Date, calendar: Calendar = .current) -> Bool {
        SleepKind.suggested(bed: now, wake: alarm(after: now, calendar: calendar), calendar: calendar) == .nap
    }

    var minutesOfDay: Int { hour * 60 + minute }
    var clock: String { SleepMath.clockLabel(minutesOfDay: minutesOfDay) }

    func alarm(after now: Date, calendar: Calendar = .current) -> Date {
        AlarmPlan.nextAlarm(hour: hour, minute: minute, after: now, calendar: calendar)
    }
}

/// Vom Stellen bis zum Aufstehen. Stellen und „Gute Nacht“ sind zwei Schritte: Der Wecker läuft ab dem Stellen, die Bettzeit zählt
/// erst ab „Gute Nacht“. Wer es vergisst, wird trotzdem geweckt und morgens nach der Bettzeit gefragt.
@MainActor
enum NightStart {
    /// So lange nach dem Stellen beginnt ein Tipp keine Nacht: Dieselbe Sonne ist erst „Wecker stellen“, dann „Gute Nacht“.
    static let tapLock: TimeInterval = 1

    /// Stellt den Wecker. Es entsteht noch keine Nacht. `false` = es läuft schon etwas.
    @discardableResult
    static func set(_ chosen: AlarmDraft? = nil, engine: AlarmEngine, defaults: UserDefaults = .standard, now: Date = .now) -> Bool {
        guard !engine.isRunning else { return false }
        let draft = chosen ?? AlarmDraft(defaults)
        engine.set(alarm: draft.alarm(after: ShotClock.now(now)), windowMinutes: draft.window, now: now)
        return true
    }

    /// „Gute Nacht“. `nil` = kein Wecker gestellt, Nacht läuft schon oder der Tipp kam zu schnell nach dem Stellen.
    @discardableResult
    static func begin(in context: ModelContext, engine: AlarmEngine, defaults: UserDefaults = .standard, now: Date = .now) -> Night? {
        if let set = NightState.load()?.setAt, now >= set, now.timeIntervalSince(set) < tapLock { return nil }
        guard engine.beginNight(now: now) else { return nil }
        return insert(Night(bedtime: now, alarmTime: engine.goal, windowMinutes: engine.currentWindow,
                            notes: evening(defaults, bed: now, wake: engine.goal)), into: context)
    }

    /// Abend-Notizen gehören zur Nacht: Ein Mittagsschlaf lässt sie liegen.
    private static func evening(_ defaults: UserDefaults, bed: Date, wake: Date?, calendar: Calendar = .current) -> [EveningNote] {
        if let wake, SleepKind.suggested(bed: bed, wake: wake, calendar: calendar) == .nap { return [] }
        return EveningDraft.take(defaults, now: bed)
    }

    /// „Nacht ohne Wecker“: nur, wenn keiner gestellt ist.
    @discardableResult
    static func beginWithoutAlarm(in context: ModelContext, engine: AlarmEngine, defaults: UserDefaults = .standard, now: Date = .now) -> Night? {
        guard !engine.isRunning else { return nil }
        engine.start(alarm: nil, windowMinutes: 0, now: now)
        return insert(Night(bedtime: now, notes: EveningDraft.take(defaults, now: now)), into: context)
    }

    /// „Noch nicht im Bett“: Die Nacht verschwindet, der Wecker bleibt, die Notizen warten wieder auf den Abend.
    static func backToSet(_ night: Night, in context: ModelContext, engine: AlarmEngine, defaults: UserDefaults = .standard, now: Date = .now) {
        guard engine.hasNight, !engine.hasRung else { return }
        let notes = Set(night.notes)
        if !notes.isEmpty { defaults.set(EveningDraft.encode(notes, now: now), forKey: AlarmSettings.eveningKey) }
        context.delete(night)
        try? context.save()
        engine.backToSet()
    }

    /// Aufgestanden, ohne dass „Gute Nacht“ getippt war: Die Nacht kommt ins Tagebuch, ihre Bettzeit ist nur ein Vorschlag und offen.
    /// Tagsüber gestellt ist es ein Mittagsschlaf, ebenfalls nur als Vorschlag. `isGuess`: Niemand hat „Aufstehen“ getippt, auch die Aufstehzeit
    /// ist dann nur vermutet. `nil` = es war nichts gestellt oder die Nacht hatte begonnen.
    @discardableResult
    static func wake(in context: ModelContext, engine: AlarmEngine, defaults: UserDefaults = .standard, now: Date = .now,
                     isGuess: Bool = false, calendar: Calendar = .current) -> Night? {
        guard let state = NightState.load(), state.isOnlySet, let alarm = state.alarm else { return nil }
        let goal = state.goal ?? alarm
        let wake = state.stoppedAt ?? NightRecovery.wakeTime(now: now, alarm: alarm)
        // Räumt auch Mitteilungen und den System-Wecker weg.
        engine.stop()
        let need = defaults.object(forKey: SleepPlan.needKey) == nil ? 450 : defaults.integer(forKey: SleepPlan.needKey)
        let bed = suggestedBedtime(setAt: state.setAt, goal: goal, wake: wake, need: need, calendar: calendar)
        let isNap = SleepKind.suggested(bed: bed, wake: wake, calendar: calendar) == .nap
        let night = Night(bedtime: bed, alarmTime: goal, windowMinutes: state.window,
                          notes: isNap ? [] : EveningDraft.take(defaults, now: wake))
        night.bedZoneID = calendar.timeZone.identifier
        night.getUp(at: wake, isGuess: state.stoppedAt == nil && (isGuess || wake != now), zone: calendar.timeZone)
        night.bedtimeIsOpen = true
        return insert(night, into: context)
    }

    /// Wer zwischen 20 und 4 Uhr stellt oder tagsüber für höchstens vier Stunden, legt sich meist gerade hin. Sonst gilt der Schlafplan, gelegt auf die Nacht vor dem Aufstehen.
    static func suggestedBedtime(setAt: Date?, goal: Date, wake: Date, need: Int, calendar: Calendar = .current) -> Date {
        if let setAt, setAt < wake, wake.timeIntervalSince(setAt) < 14 * 3600 {
            let hour = calendar.component(.hour, from: setAt)
            if hour >= 20 || hour < 4 || SleepKind.suggested(bed: setAt, wake: goal, calendar: calendar) == .nap { return setAt }
        }
        let minutes = SleepPlan.bedtime(wakeMinutes: SleepMath.minutesOfDay(goal, calendar: calendar), needMinutes: need)
        return AlarmPlan.lastTime(hour: minutes / 60, minute: minutes % 60, before: wake, calendar: calendar)
    }

    /// Die begonnene Nacht ohne Aufstehzeit. Fehlt sie im Tagebuch, obwohl der Wecker eine kennt (App im selben Augenblick beendet),
    /// entsteht sie neu: Sonst ginge mit ihr auch der gestellte Wecker verloren.
    static func openNights(in context: ModelContext) -> [Night] {
        let open = FetchDescriptor<Night>(predicate: #Predicate { $0.wakeTime == nil }, sortBy: [SortDescriptor(\.bedtime, order: .reverse)])
        let nights = (try? context.fetch(open)) ?? []
        guard nights.isEmpty, let state = NightState.load(), let began = state.startedAt else { return nights }
        return [insert(Night(bedtime: began, alarmTime: state.goal ?? state.alarm, windowMinutes: state.window), into: context)]
    }

    /// „Ändern“ nach dem Stellen: neue Weckzeit. Eine begonnene Nacht behält ihren Beginn.
    static func change(_ night: Night?, to draft: AlarmDraft, in context: ModelContext, engine: AlarmEngine, now: Date = .now) {
        let alarm = draft.alarm(after: ShotClock.now(now))
        engine.change(alarm: alarm, windowMinutes: draft.window, now: now)
        guard let night else { return }
        night.alarmTime = alarm
        night.windowMinutes = draft.window
        try? context.save()
    }

    /// „Nicht eintragen“: Der Vorschlag wird nie Teil des Tagebuchs.
    static func decline(_ night: Night, in context: ModelContext) {
        context.delete(night)
        try? context.save()
    }

    private static func insert(_ night: Night, into context: ModelContext) -> Night {
        if night.bedZoneID.isEmpty { night.bedZoneID = TimeZone.current.identifier }
        context.insert(night)
        try? context.save()
        return night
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
