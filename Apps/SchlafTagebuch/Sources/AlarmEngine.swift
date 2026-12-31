import Foundation
import AVFoundation
import AudioToolbox
import UserNotifications
import Observation
import PhotoCore

/// Einstellungen des Weckers (nur auf dem iPhone, UserDefaults).
enum AlarmSettings {
    static let hourKey = "nacht.alarm.hour"
    static let minuteKey = "nacht.alarm.minute"
    static let windowKey = "nacht.alarm.window"
    /// Früherer Schalter „Wecker an“. Wird nicht mehr gelesen, nur beim Löschen aller Daten entfernt.
    static let legacyEnabledKey = "nacht.alarm.enabled"
    static let snoozeKey = "nacht.alarm.snooze"
    static let soundKey = "nacht.alarm.sound"
    static let vibrateKey = "nacht.alarm.vibrate"
    /// Zuletzt nachts gestellter kurzer Wecker (`AlarmDraft.becomesHabit`).
    static let shortKey = "nacht.alarm.short"
    static let reminderKey = "nacht.reminder.enabled"
    static let reminderHourKey = "nacht.reminder.hour"
    static let reminderMinuteKey = "nacht.reminder.minute"
    /// Vorschlag (Minuten ab Mitternacht), zu dem zuletzt entschieden wurde; erst ein anderer wird wieder angeboten.
    static let reminderBasisKey = "nacht.reminder.basis"
    /// Abend-Notizen für die kommende Nacht (`EveningDraft`).
    static let eveningKey = "nacht.evening.draft"
    /// Eigene Abend-Notizen zur Auswahl (`OwnNotes`).
    static let ownNotesKey = "nacht.notes.own"
    /// Schalter „Abends dunkel“ (`EveningLook`); ohne Eintrag an.
    static let autoDarkKey = "nacht.autoDark"

    /// Längstes sanftes Fenster in Minuten. 0 = ohne sanften Anlauf, klingelt genau zur Weckzeit.
    static let maxWindow = 40

    static let all = [hourKey, minuteKey, windowKey, legacyEnabledKey, snoozeKey, soundKey, vibrateKey, shortKey,
                      reminderKey, reminderHourKey, reminderMinuteKey, reminderBasisKey, eveningKey, ownNotesKey, autoDarkKey]
}

/// Die Wecktöne, alle selbst erzeugt und unter 30 Sekunden (sonst spielt iOS bei Mitteilungen den Standardton).
enum AlarmSound: String, CaseIterable, Identifiable {
    case bells = "morgenglocken", bowl = "klangschale", wood = "holzklang"

    var id: String { rawValue }
    var fileName: String { rawValue + ".wav" }

    var title: String {
        switch self {
        case .bells: return T("sound.bells")
        case .bowl: return T("sound.bowl")
        case .wood: return T("sound.wood")
        }
    }

    static var chosen: AlarmSound {
        AlarmSound(rawValue: UserDefaults.standard.string(forKey: AlarmSettings.soundKey) ?? "") ?? .bells
    }
}

/// Stand des gestellten Weckers und der laufenden Nacht außerhalb des Arbeitsspeichers. So geht nichts verloren, wenn iOS die App
/// beendet, und die Tasten des System-Weckers wirken auch ohne offene App. Neue Felder sind immer optional: Eine Nacht, die beim
/// Update läuft, muss lesbar bleiben.
struct NightState: Codable, Equatable {
    /// Beginn der Nacht („Gute Nacht“). `nil` = der Wecker ist gestellt, die Nacht hat noch nicht begonnen.
    var startedAt: Date?
    var alarm: Date?
    var window: Int
    /// Gesetzt, wenn am System-Wecker „Aufstehen“ getippt wurde.
    var stoppedAt: Date?
    /// Wann der Wecker gestellt wurde.
    var setAt: Date?
    /// Gestellte Weckzeit ohne Schlummern; fehlt sie, gilt `alarm`.
    var goal: Date?
    /// Es hat schon geklingelt: Ab dann gehört der Bildschirm dem Morgen, auch während des Schlummerns.
    var hasRung: Bool?

    /// Gestellt, aber noch nicht „Gute Nacht“ getippt.
    var isOnlySet: Bool { startedAt == nil && alarm != nil }

    static let key = "nacht.running"

    static func load(_ defaults: UserDefaults = .standard) -> NightState? {
        defaults.data(forKey: key).flatMap { try? JSONDecoder().decode(NightState.self, from: $0) }
    }

    func save(_ defaults: UserDefaults = .standard) {
        if let data = try? JSONEncoder().encode(self) { defaults.set(data, forKey: Self.key) }
    }

    static func clear(_ defaults: UserDefaults = .standard) { defaults.removeObject(forKey: key) }
}

/// Sicherung, falls iOS die App beendet: stellen und abbestellen. Austauschbar, damit Tests sehen, was wirklich geplant wird.
struct AlarmBackup {
    /// Stellt die Sicherung zur Weckzeit und liefert, was iOS angenommen hat. `isCurrent` = `false`: Die Planung ist überholt.
    var schedule: @MainActor (_ alarm: Date, _ isCurrent: @escaping @MainActor () -> Bool) async -> AlarmEngine.Safety
    var cancel: @MainActor () -> Void
    /// Darf der Ersatzwecker des iPhones gestellt werden?
    var allowsSystem: @MainActor () -> Bool = { false }

    static let live = AlarmBackup(
        schedule: { alarm, isCurrent in
            // Erst fragen, dann planen: Ohne Erlaubnis verwirft iOS die Mitteilung.
            var result = AlarmEngine.Safety()
            result.system = await SystemWake.schedule(at: alarm)
            if isCurrent(), await Reminders.requestPermission(), isCurrent() {
                result.notification = await AlarmEngine.scheduleNotifications(at: alarm)
            }
            return result
        },
        cancel: {
            let center = UNUserNotificationCenter.current()
            center.removePendingNotificationRequests(withIdentifiers: AlarmEngine.backupIDs)
            center.removeDeliveredNotifications(withIdentifiers: AlarmEngine.backupIDs)
            SystemWake.cancel()
        },
        allowsSystem: { SystemWake.permission == .allowed }
    )
}

/// Der Wecker. Er läuft ab dem Stellen, auch wenn „Gute Nacht“ erst später oder nie getippt wird. Solange er läuft, bleibt die App
/// mit einem stillen Ton wach (Hintergrund-Audio); im Fenster beginnt der Weckton leise und wird bis zur Weckzeit voll laut.
/// Falls iOS die App beendet, sichern zwei Wege ab:
/// ab iOS 26 der System-Wecker (SystemAlarm, eine Minute nach der Weckzeit), sonst Mitteilungen mit Ton.
@MainActor
@Observable
final class AlarmEngine {
    static let shared = AlarmEngine()

    /// Nur in Tests `nil`: dann ohne Systemabfragen und ohne echte Planung.
    private let backup: AlarmBackup?

    init(plansBackups: Bool = true) { backup = plansBackups ? AlarmBackup.live : nil }

    init(backup: AlarmBackup) { self.backup = backup }

    enum State: Equatable {
        case idle
        case sleeping(alarm: Date?, window: Int)
        case ringing(alarm: Date)
    }

    /// Was wirklich gestellt ist (nach dem Planen bei iOS nachgefragt), nicht was gewünscht war.
    struct Safety: Equatable {
        var checked = false
        var system: Date?
        var notification: Date?
        var isEmpty: Bool { system == nil && notification == nil }
    }

    private(set) var state: State = .idle
    /// Beginn der Nacht; `nil`, solange der Wecker nur gestellt ist.
    private(set) var startedAt: Date?
    /// Gestellte Weckzeit ohne Schlummern.
    private(set) var goal: Date?
    /// Der Weckton ist gerade dran (sanftes Fenster oder danach).
    private(set) var rings = false
    /// Seit dem Stellen hat es mindestens einmal geklingelt.
    private(set) var hasRung = false
    private(set) var safety = Safety()
    /// iPhone so leise gestellt, dass der Ton der App nicht weckt.
    private(set) var volumeTooLow = false
    /// Ton geht an Kopfhörer oder einen anderen Lautsprecher statt ans iPhone.
    private(set) var playsElsewhere = false

    private var silence: AVAudioPlayer?
    private var chime: AVAudioPlayer?
    private var timer: Timer?
    private var observers: [NSObjectProtocol] = []
    /// Zählt bei jedem Stellen, Schlummern und Beenden hoch: Ein überholtes Planen räumt hinter sich auf.
    private var plan = 0
    /// Planungen laufen nacheinander: Sonst könnte eine überholte nach der neuen fertig werden und einen falschen Wecker stehen lassen.
    @ObservationIgnored private var arming: Task<Void, Never>?

    static let backupIDs = (0..<6).map { "nacht.alarm.backup.\($0)" }
    /// Minuten nach der Weckzeit, zu denen Mitteilungen mit Ton kommen.
    static let backupMinutes = [0, 1, 2, 4, 6, 10]
    static let testID = "nacht.alarm.test"
    /// Unter dieser Lautstärke warnt der Nachtbildschirm.
    static let quietBelow: Float = 0.35

    /// Wecker gestellt oder Nacht begonnen.
    var isRunning: Bool { state != .idle }
    /// Wecker gestellt, die Nacht hat noch nicht begonnen.
    var isSet: Bool { isRunning && currentAlarm != nil && startedAt == nil }
    /// „Gute Nacht“ getippt.
    var hasNight: Bool { isRunning && startedAt != nil }

    /// Weckzeit, die gerade gilt (nach dem Schlummern die neue).
    var currentAlarm: Date? {
        switch state {
        case .idle: return nil
        case let .sleeping(alarm, _): return alarm
        case let .ringing(alarm): return alarm
        }
    }

    var currentWindow: Int {
        if case let .sleeping(_, window) = state { return window }
        return NightState.load()?.window ?? 0
    }

    /// Wecker stellen, ohne dass die Nacht beginnt. Stiller Ton, Zeitgeber und Ersatzwecker laufen ab hier: Eine schlafende App
    /// kann sich nicht selbst wecken.
    func set(alarm: Date, windowMinutes: Int, now: Date = .now) {
        run(NightState(startedAt: nil, alarm: alarm, window: AlarmPlan.effectiveWindow(windowMinutes, alarm: alarm, now: now),
                       setAt: now, goal: alarm))
    }

    /// „Gute Nacht“: Die Nacht beginnt, der gestellte Wecker bleibt derselbe. Der Ersatzwecker wird nicht neu geplant, die Weckzeit
    /// hat sich nicht geändert. `false` = nicht gestellt, schon begonnen oder es klingelt schon.
    @discardableResult
    func beginNight(now: Date = .now) -> Bool {
        guard isSet, !rings, let alarm = currentAlarm, var night = NightState.load() else { return false }
        night.startedAt = now
        night.window = AlarmPlan.effectiveWindow(night.window, alarm: alarm, now: now)
        startedAt = now
        state = .sleeping(alarm: alarm, window: night.window)
        night.save()
        keepAwake()
        secureAgain()
        return true
    }

    /// „Noch nicht im Bett“: Die Nacht ist weg, der Wecker und seine Sicherung bleiben, wie sie sind.
    func backToSet() {
        guard hasNight, !hasRung, currentAlarm != nil, var night = NightState.load() else { return }
        night.startedAt = nil
        startedAt = nil
        night.save()
    }

    /// Hat iOS beim Stellen keine Sicherung angenommen, noch einmal versuchen (die Erlaubnis kann inzwischen da sein). Ebenso, wenn bisher nur
    /// Mitteilungen stehen und der Ersatzwecker jetzt erlaubt ist.
    func secureAgain() {
        guard case let .sleeping(alarm, _) = state, let alarm, safety.checked, let backup,
              safety.isEmpty || (safety.system == nil && backup.allowsSystem()) else { return }
        plan += 1
        safety = Safety()
        arm(at: alarm)
    }

    /// Stellen und Nacht zugleich beginnen. `alarm == nil`: ohne Wecker (nur Tagebuch).
    func start(alarm: Date?, windowMinutes: Int, now: Date = .now) {
        let window = alarm.map { AlarmPlan.effectiveWindow(windowMinutes, alarm: $0, now: now) } ?? 0
        run(NightState(startedAt: now, alarm: alarm, window: window, setAt: alarm == nil ? nil : now, goal: alarm))
    }

    /// Nach einem Neustart der App weitermachen, mit oder ohne begonnene Nacht.
    func resume(_ night: NightState) { run(night) }

    private func run(_ night: NightState) {
        // Ein noch laufender Probeton darf nicht in die Nacht hineinklingen.
        chime?.stop()
        chime = nil
        startedAt = night.startedAt
        goal = night.goal ?? night.alarm
        rings = false
        hasRung = night.hasRung ?? false
        state = .sleeping(alarm: night.alarm, window: night.window)
        night.save()
        plan += 1
        safety = Safety()
        // Ohne Wecker bleibt die App nicht wach: Hintergrund-Audio nur, wenn morgens wirklich ein Ton kommt (Apple 2.5.4).
        guard let alarm = night.alarm else { return }
        observeAudio()
        keepAwake()
        startTimer()
        arm(at: alarm)
    }

    /// Gestellte Weckzeit ändern, vor oder in der Nacht. Der Beginn der Nacht bleibt; Ton und Sicherung werden neu gestellt.
    func change(alarm: Date, windowMinutes: Int, now: Date = .now) {
        guard isRunning, var night = NightState.load() else { return }
        cancelBackups()
        night.alarm = alarm
        night.goal = alarm
        night.window = AlarmPlan.effectiveWindow(windowMinutes, alarm: alarm, now: now)
        run(night)
    }

    /// Schlummern: Ton aus, in `minutes` Minuten wieder, aber nie vor der gestellten Weckzeit (`AlarmPlan.snoozeEnd`).
    /// Der Ersatzwecker zieht mit um.
    func snooze(minutes: Int, now: Date = .now) {
        guard var night = NightState.load() else { return }
        chime?.stop()
        chime = nil
        rings = false
        let next = AlarmPlan.snoozeEnd(now: now, minutes: minutes, alarm: night.alarm)
        night.goal = night.goal ?? night.alarm
        night.hasRung = true
        hasRung = true
        night.alarm = next
        night.window = AlarmPlan.snoozeWindow(minutes: minutes, window: night.window)
        night.save()
        plan += 1
        safety = Safety()
        cancelBackups()
        if isRunning {
            state = .sleeping(alarm: next, window: night.window)
            // Nach 30 Minuten Klingeln ist auch der stille Ton aus: Ab jetzt wird er wieder gebraucht.
            keepAwake()
        }
        arm(at: next)
    }

    /// Wecker aus und Nacht beenden. Gibt den Beginn der Nacht zurück, wenn eine begonnen hatte.
    @discardableResult
    func stop() -> Date? {
        plan += 1
        timer?.invalidate()
        timer = nil
        chime?.stop()
        silence?.stop()
        chime = nil
        silence = nil
        observers.forEach { NotificationCenter.default.removeObserver($0) }
        observers = []
        cancelBackups()
        if state != .idle {
            try? AVAudioSession.sharedInstance().setActive(false, options: .notifyOthersOnDeactivation)
        }
        let began = startedAt
        state = .idle
        startedAt = nil
        goal = nil
        rings = false
        hasRung = false
        safety = Safety()
        NightState.clear()
        return began
    }

    // MARK: Tasten des System-Weckers (laufen auch ohne offene App)

    /// „Aufstehen“ am System-Wecker: Ton aus, Zeitpunkt merken. Die Nacht schließt der Nachtbildschirm oder der nächste Start.
    func systemStop(now: Date = .now) {
        guard var night = NightState.load() else { return }
        _ = stop()
        night.stoppedAt = now
        night.save()
        NotificationCenter.default.post(name: Self.stoppedBySystem, object: self, userInfo: [Self.stoppedAtKey: now])
    }

    func systemSnooze(now: Date = .now) {
        let stored = UserDefaults.standard.integer(forKey: AlarmSettings.snoozeKey)
        snooze(minutes: stored > 0 ? stored : 9, now: now)
    }

    /// Absender ist der Wecker selbst, der Zeitpunkt steht unter `stoppedAtKey`.
    static let stoppedBySystem = Notification.Name("nacht.stoppedBySystem")
    static let stoppedAtKey = "at"

    // MARK: Anhören

    /// Ton kurz anspielen (Einstellungen), höchstens vier Sekunden. Geht auch bei gestelltem Wecker, nur nicht, während er klingelt.
    /// Der stille Ton läuft daneben weiter.
    func preview(_ sound: AlarmSound) {
        guard !rings else { return }
        chime?.stop()
        activateSession()
        let sample = player(sound.rawValue, volume: 0.6)
        chime = sample
        sample?.play()
        Task { [weak self] in
            try? await Task.sleep(nanoseconds: 4_000_000_000)
            guard let self, !self.rings, self.chime === sample else { return }
            self.chime?.stop()
            self.chime = nil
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
        guard state != .idle else { return }
        checkOutput()
        if let alarm = currentAlarm, now >= AlarmPlan.silentAfter(alarm: alarm) {
            // Auch wenn die App über den Wecker hinweg angehalten war: Der Bildschirm gehört jetzt dem Morgen.
            startRinging()
            state = .ringing(alarm: alarm)
            fallSilent()
            return
        }
        // Nach Anruf, Siri oder dem Wecker einer anderen App steht der stille Ton: wieder anwerfen, sonst schläft die App ein.
        if silence?.isPlaying != true { keepAwake() }
        if case let .sleeping(alarm, window) = state {
            guard let alarm, AlarmPlan.isRinging(at: now, alarm: alarm, windowMinutes: window) else { return }
            startRinging()
            ring(volume: AlarmPlan.volume(at: now, alarm: alarm, windowMinutes: window))
            if now >= alarm { state = .ringing(alarm: alarm) }
        } else {
            ring(volume: 1)
            if UserDefaults.standard.object(forKey: AlarmSettings.vibrateKey) as? Bool ?? true {
                AudioServicesPlaySystemSound(kSystemSoundID_Vibrate)
            }
        }
    }

    /// Niemand ist da: Nach 30 Minuten enden der Weckton und der stille Ton, sonst liefe der Akku weiter leer. Der Bildschirm zum Aufstehen bleibt.
    private func fallSilent() {
        chime?.stop()
        guard silence?.isPlaying == true else { return }
        silence?.stop()
        try? AVAudioSession.sharedInstance().setActive(false, options: .notifyOthersOnDeactivation)
    }

    /// Der erste Ton: Eine laufende Hörprobe weicht dem gewählten Weckton.
    private func startRinging() {
        guard !rings else { return }
        chime?.stop()
        chime = nil
        rings = true
        guard !hasRung else { return }
        hasRung = true
        if var night = NightState.load() {
            night.hasRung = true
            night.save()
        }
    }

    private func ring(volume: Float) {
        if chime == nil {
            // Läuft noch ein Hörbuch, wird es beim Wecken leiser.
            try? AVAudioSession.sharedInstance().setCategory(.playback, mode: .default, options: [.duckOthers])
            chime = player(AlarmSound.chosen.rawValue, volume: volume)
        }
        if chime?.isPlaying == false { chime?.play() }
        chime?.volume = volume
    }

    /// Klingt der Weckton gerade?
    var isSounding: Bool { chime?.isPlaying == true }
    /// Hält der stille Ton die App wach?
    var isHoldingAwake: Bool { silence?.isPlaying == true }

    // MARK: Ton

    /// Zusammen mit anderen Apps abspielbar: Wer mit einem Hörbuch einschläft, beendet damit nicht unseren Wecker.
    private func activateSession() {
        let session = AVAudioSession.sharedInstance()
        try? session.setCategory(.playback, mode: .default, options: [.mixWithOthers])
        try? session.setActive(true)
    }

    private func keepAwake() {
        activateSession()
        if silence == nil { silence = player("stille", volume: 1) }
        silence?.play()
    }

    private func checkOutput() {
        let session = AVAudioSession.sharedInstance()
        volumeTooLow = session.outputVolume < Self.quietBelow
        playsElsewhere = session.currentRoute.outputs.contains { $0.portType != .builtInSpeaker }
    }

    private func observeAudio() {
        guard observers.isEmpty else { return }
        let center = NotificationCenter.default
        observers.append(center.addObserver(forName: AVAudioSession.interruptionNotification, object: nil, queue: .main) { [weak self] note in
            let raw = note.userInfo?[AVAudioSessionInterruptionTypeKey] as? UInt
            guard raw == AVAudioSession.InterruptionType.ended.rawValue else { return }
            MainActor.assumeIsolated { self?.tick(now: .now) }
        })
        observers.append(center.addObserver(forName: AVAudioSession.routeChangeNotification, object: nil, queue: .main) { [weak self] note in
            // Nur echte Gerätewechsel; das eigene Einschalten des Tons meldet sich hier auch.
            let raw = note.userInfo?[AVAudioSessionRouteChangeReasonKey] as? UInt
            guard raw == AVAudioSession.RouteChangeReason.oldDeviceUnavailable.rawValue
                || raw == AVAudioSession.RouteChangeReason.newDeviceAvailable.rawValue else { return }
            MainActor.assumeIsolated { self?.tick(now: .now) }
        })
        observers.append(center.addObserver(forName: AVAudioSession.mediaServicesWereResetNotification, object: nil, queue: .main) { [weak self] _ in
            MainActor.assumeIsolated {
                self?.silence = nil
                self?.chime = nil
                self?.tick(now: .now)
            }
        })
    }

    private func player(_ resource: String, volume: Float) -> AVAudioPlayer? {
        guard let url = Bundle.main.url(forResource: resource, withExtension: "wav"),
              let player = try? AVAudioPlayer(contentsOf: url) else { return nil }
        player.numberOfLoops = -1
        player.volume = volume
        player.prepareToPlay()
        return player
    }

    // MARK: Sicherung, falls iOS die App beendet

    private func arm(at alarm: Date) {
        guard let backup else { return }
        // Bei automatischen Bildschirmfotos keine Systemabfrage (bliebe auf allen Fotos stehen); gezeigt wird der Normalfall,
        // mit `-shotSafety none` der gestellte Wecker ohne Erlaubnis.
        if UserDefaults.standard.bool(forKey: "seedDemo") {
            let isMissing: Bool = ["none", "open"].contains(UserDefaults.standard.string(forKey: "shotSafety") ?? "")
            safety = Safety(checked: true, system: isMissing ? nil : SystemWake.time(for: alarm), notification: nil)
            return
        }
        let mine = plan
        let previous = arming
        arming = Task {
            await previous?.value
            guard mine == plan else { return }
            var result = await backup.schedule(alarm, { [weak self] in self?.plan == mine })
            guard mine == plan else {
                // Inzwischen aufgestanden, geschlummert oder geändert: alles weg. Die nächste Planung wartet auf diese und stellt neu.
                cancelBackups()
                return
            }
            result.checked = true
            safety = result
        }
    }

    /// Wartet, bis die laufende Planung der Sicherung fertig ist.
    func planningDone() async { await arming?.value }

    /// Plant die Mitteilungen und fragt nach, ob iOS sie angenommen hat.
    static func scheduleNotifications(at alarm: Date, now: Date = .now) async -> Date? {
        let center = UNUserNotificationCenter.current()
        for (id, minutes) in zip(backupIDs, backupMinutes) {
            let date = alarm.addingTimeInterval(Double(minutes) * 60)
            guard date > now else { continue }
            try? await center.add(request(id: id, at: date, title: T("alarm.backup.title"), body: T("alarm.backup.body")))
        }
        let pending = Set(await center.pendingNotificationRequests().map(\.identifier))
        return zip(backupIDs, backupMinutes).first { pending.contains($0.0) }
            .map { alarm.addingTimeInterval(Double($0.1) * 60) }
    }

    static func request(id: String, at date: Date, title: String, body: String) -> UNNotificationRequest {
        let content = UNMutableNotificationContent()
        content.title = title
        content.body = body
        content.sound = UNNotificationSound(named: UNNotificationSoundName(AlarmSound.chosen.fileName))
        // Fester Zeitpunkt wie Weckton und Ersatzwecker: Ohne Zeitzone klingelte die Mitteilung nach einer Reise zu einer anderen Stunde.
        var calendar = Calendar(identifier: .gregorian)
        calendar.timeZone = TimeZone(secondsFromGMT: 0) ?? .current
        var parts = calendar.dateComponents([.year, .month, .day, .hour, .minute, .second], from: date)
        parts.calendar = calendar
        parts.timeZone = calendar.timeZone
        return UNNotificationRequest(identifier: id, content: content,
                                     trigger: UNCalendarNotificationTrigger(dateMatching: parts, repeats: false))
    }

    private func cancelBackups() { backup?.cancel() }

    /// Probe der Sicherung: klingelt in zehn Sekunden, ohne dass die App offen sein muss.
    /// Liefert `false`, wenn weder System-Wecker noch Mitteilung erlaubt sind.
    static func testBackup() async -> Bool {
        let date = Date.now.addingTimeInterval(10)
        if await SystemWake.schedule(at: date, test: true) != nil { return true }
        guard await Reminders.requestPermission() else { return false }
        do {
            try await UNUserNotificationCenter.current().add(request(id: testID, at: date, title: T("facts.test.title"), body: T("facts.test.body")))
            return true
        } catch {
            return false
        }
    }
}

/// Erinnerung an die Schlafenszeit. Der Schalter steht nur auf „an“, wenn iOS die Erinnerung wirklich angenommen hat.
enum BedtimeReminder {
    static let id = "nacht.reminder"

    /// Einschalten: fragt nach der Erlaubnis. `false` = abgelehnt, nichts geplant, Schalter bleibt aus.
    @discardableResult
    static func enable(hour: Int, minute: Int, defaults: UserDefaults = .standard) async -> Bool {
        guard await Reminders.requestPermission() else {
            disable(defaults: defaults)
            return false
        }
        await Reminders.scheduleDaily(id: id, hour: hour, minute: minute, title: T("reminder.title"), body: T("reminder.body"))
        let pending = await UNUserNotificationCenter.current().pendingNotificationRequests().contains { $0.identifier == id }
        // Uhrzeit mitspeichern: Sonst stünde nach dem nächsten Start 0:00 statt der Vorgabe.
        defaults.set(hour, forKey: AlarmSettings.reminderHourKey)
        defaults.set(minute, forKey: AlarmSettings.reminderMinuteKey)
        defaults.set(pending, forKey: AlarmSettings.reminderKey)
        return pending
    }

    static func disable(defaults: UserDefaults = .standard) {
        Reminders.cancel([id])
        defaults.set(false, forKey: AlarmSettings.reminderKey)
    }

    /// Beim Start und nach einem Sprachwechsel: Text erneuern; wurde die Erlaubnis in iOS entzogen, Schalter aus.
    static func refresh(defaults: UserDefaults = .standard) async {
        // Bildschirmfotos zeigen den eingeschalteten Zustand, ohne dass iOS etwas erlaubt hat.
        guard defaults.bool(forKey: AlarmSettings.reminderKey), !defaults.bool(forKey: "seedDemo") else { return }
        guard await Reminders.isAuthorized() else {
            disable(defaults: defaults)
            return
        }
        await enable(hour: defaults.integer(forKey: AlarmSettings.reminderHourKey),
                     minute: defaults.integer(forKey: AlarmSettings.reminderMinuteKey), defaults: defaults)
    }
}
