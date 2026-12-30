import Foundation
import SwiftData
import PhotoCore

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
    init(_ defaults: UserDefaults, running alarm: Date, calendar: Calendar = TextLanguage.calendar) {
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

    /// In weniger als vier Stunden: meist ein Schläfchen, egal zu welcher Uhrzeit. Er soll nicht zur gewohnten Weckzeit werden.
    func isForNap(now: Date, calendar: Calendar = TextLanguage.calendar) -> Bool {
        alarm(after: now, calendar: calendar).timeIntervalSince(now) < SleepDays.long
    }

    /// Wird diese Zeit zur gewohnten Weckzeit? Ein kurzer Wecker nie, außer jemand stellt ihn nachts (0 bis 5 Uhr) an zwei Tagen gleich,
    /// etwa nach einer Spätschicht.
    func becomesHabit(_ defaults: UserDefaults = .standard, now: Date, calendar: Calendar = TextLanguage.calendar) -> Bool {
        guard isForNap(now: now, calendar: calendar) else { return true }
        guard calendar.component(.hour, from: now) < 5 else { return false }
        let last = (defaults.string(forKey: AlarmSettings.shortKey) ?? "").split(separator: "|").compactMap { Double($0) }
        let isSame = last.count == 2 && Int(last[0]) == minutesOfDay
        // Am selben Abend zweimal gestellt ist noch keine Gewohnheit.
        if isSame, now.timeIntervalSince1970 - last[1] < 12 * 3600 { return false }
        defaults.set("\(minutesOfDay)|\(Int(now.timeIntervalSince1970))", forKey: AlarmSettings.shortKey)
        return isSame
    }

    var minutesOfDay: Int { hour * 60 + minute }
    var clock: String { SleepMath.clockLabel(minutesOfDay: minutesOfDay) }

    func alarm(after now: Date, calendar: Calendar = TextLanguage.calendar) -> Date {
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
                            notes: EveningDraft.take(defaults, now: now)), into: context)
    }

    /// Aufgestanden aus einer begonnenen Nacht. Erst jetzt steht fest, ob es ein Schläfchen war: Dann warten die Abend-Notizen auf die Nacht.
    static func getUp(_ night: Night, at wake: Date, isGuess: Bool, in context: ModelContext, defaults: UserDefaults = .standard) {
        night.getUp(at: wake, isGuess: isGuess)
        if isNap(night, in: context) {
            putBack(night.notes, writtenAt: night.bedtime, defaults: defaults)
            night.notes = []
        } else {
            takeNotesFromNaps(for: night, in: context)
        }
        DiaryStore.save(context)
    }

    /// Abends eingenickt, dann ins Bett: Erst mit der Nacht wird der erste Schlaf zum Schläfchen. Die Notizen des Abends gehören der Nacht.
    private static func takeNotesFromNaps(for night: Night, in context: ModelContext, calendar: Calendar = TextLanguage.calendar) {
        guard night.notes.isEmpty else { return }
        let all = ((try? context.fetch(FetchDescriptor<Night>())) ?? []).filter { $0.id != night.id } + [night]
        let naps = all.napIDs, day = SleepDays.day(night.facts, calendar)
        let evening = all.first { other in
            naps.contains(other.id) && !other.notes.isEmpty && other.bedtime < night.bedtime && SleepDays.day(other.facts, calendar) == day
        }
        guard let evening else { return }
        night.notes = evening.notes
        evening.notes = []
    }

    /// „Nacht abbrechen“. Misslingt das Löschen, bleibt sie stehen, aber ohne Weckzeit: Der abgebrochene Wecker darf nicht wiederkommen.
    static func discard(_ night: Night, in context: ModelContext) {
        guard !DiaryStore.remove([night], in: context) else { return }
        night.alarmTime = nil
        DiaryStore.shared.hasFailed = true
    }

    /// Schläfchen neben den Einträgen, die schon im Tagebuch stehen.
    static func isNap(_ night: Night, in context: ModelContext) -> Bool {
        let others = ((try? context.fetch(FetchDescriptor<Night>())) ?? []).filter { $0.id != night.id }
        return SleepDays.naps(others.map(\.facts) + [night.facts]).last ?? false
    }

    /// Notizen zurück auf den Zettel für den Abend. Sie gelten so lange, wie sie ohne diesen Eintrag gegolten hätten; ein neuer Zettel geht vor.
    private static func putBack(_ notes: [EveningNote], writtenAt date: Date, defaults: UserDefaults) {
        guard !notes.isEmpty, EveningDraft.notes(from: defaults.string(forKey: AlarmSettings.eveningKey) ?? "").isEmpty else { return }
        defaults.set(EveningDraft.encode(Set(notes), now: date), forKey: AlarmSettings.eveningKey)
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
        let notes = night.notes
        guard DiaryStore.remove([night], in: context) else {
            DiaryStore.shared.hasFailed = true
            return
        }
        putBack(notes, writtenAt: now, defaults: defaults)
        engine.backToSet()
    }

    /// Aufgestanden, ohne dass „Gute Nacht“ getippt war: Die Nacht kommt ins Tagebuch, ihre Bettzeit ist nur ein Vorschlag und offen.
    /// Auch ein Schläfchen ist nur ein Vorschlag. `isGuess`: Niemand hat „Aufstehen“ getippt, auch die Aufstehzeit
    /// ist dann nur vermutet. `nil` = es war nichts gestellt oder die Nacht hatte begonnen.
    @discardableResult
    static func wake(in context: ModelContext, engine: AlarmEngine, defaults: UserDefaults = .standard, now: Date = .now,
                     isGuess: Bool = false, calendar: Calendar = TextLanguage.calendar) -> Night? {
        guard let state = NightState.load(), state.isOnlySet, let alarm = state.alarm else { return nil }
        let goal = state.goal ?? alarm
        let wake = state.stoppedAt ?? NightRecovery.wakeTime(now: now, alarm: alarm)
        // Räumt auch Mitteilungen und den System-Wecker weg.
        engine.stop()
        let need = defaults.object(forKey: SleepPlan.needKey) == nil ? 450 : defaults.integer(forKey: SleepPlan.needKey)
        let bed = suggestedBedtime(setAt: state.setAt, goal: goal, wake: wake, need: need, calendar: calendar)
        let night = Night(bedtime: bed, alarmTime: goal, windowMinutes: state.window)
        night.bedZoneID = calendar.timeZone.identifier
        night.getUp(at: wake, isGuess: state.stoppedAt == nil && (isGuess || wake != now), zone: calendar.timeZone)
        night.bedtimeIsOpen = true
        if !isNap(night, in: context) {
            night.notes = EveningDraft.take(defaults, now: wake)
            takeNotesFromNaps(for: night, in: context, calendar: calendar)
        }
        return insert(night, into: context)
    }

    /// Wer zwischen 20 und 4 Uhr stellt oder ab 6 Uhr für weniger als vier Stunden, legt sich meist gerade hin. Sonst gilt der Schlafplan, gelegt auf die Nacht vor dem Aufstehen.
    static func suggestedBedtime(setAt: Date?, goal: Date, wake: Date, need: Int, calendar: Calendar = TextLanguage.calendar) -> Date {
        if let setAt, setAt < wake, wake.timeIntervalSince(setAt) < 14 * 3600 {
            let hour = calendar.component(.hour, from: setAt)
            if hour >= 20 || hour < 4 || (hour >= 6 && goal.timeIntervalSince(setAt) < SleepDays.long) { return setAt }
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
        DiaryStore.save(context)
    }

    /// „Nicht eintragen“, nach der Rückfrage: Der Vorschlag verschwindet, die Abend-Notizen nicht. `false` = misslungen, alles steht noch da.
    @discardableResult
    static func decline(_ night: Night, in context: ModelContext, defaults: UserDefaults = .standard) -> Bool {
        let notes = night.notes, bed = night.bedtime
        guard DiaryStore.remove([night], in: context) else { return false }
        putBack(notes, writtenAt: bed, defaults: defaults)
        return true
    }

    private static func insert(_ night: Night, into context: ModelContext) -> Night {
        if night.bedZoneID.isEmpty { night.bedZoneID = TimeZone.current.identifier }
        context.insert(night)
        DiaryStore.save(context)
        return night
    }
}

/// Abends von selbst dunkel, damit der Bildschirm im Schlafzimmer nicht blendet. Abschaltbar unter „Ich“.
enum EveningLook {
    /// Von 20 bis 6 Uhr.
    static let from = 20, until = 6

    static func isEvening(_ date: Date, calendar: Calendar = TextLanguage.calendar) -> Bool {
        let hour = calendar.component(.hour, from: date)
        return hour >= from || hour < until
    }

    static func isDark(isOn: Bool, now: Date, calendar: Calendar = TextLanguage.calendar) -> Bool {
        #if DEBUG
        // Bildschirmfotos hängen nicht von der Uhrzeit des Rechners ab; `-shotEveningDark YES` zeigt den Abend.
        if UserDefaults.standard.object(forKey: "shotStage") != nil { return isOn && UserDefaults.standard.bool(forKey: "shotEveningDark") }
        #endif
        return isOn && isEvening(now, calendar: calendar)
    }
}
