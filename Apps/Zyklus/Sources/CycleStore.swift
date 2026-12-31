import SwiftUI
import SwiftData
import PhotoCore

/// Einstellungen, Erinnerungen, gewählter Reiter und der heutige Tag an einer Stelle. Vorher hielt jede Seite ihre eigene
/// Kopie; die überschrieben sich gegenseitig.
@MainActor
@Observable
final class CycleStore {
    var settings: CycleSettings { didSet { if settings != oldValue { settings.save() } } }
    var plan: ReminderPlan { didSet { if plan != oldValue { plan.save() } } }
    var tab = "today"
    /// Reiter, in denen gerade eine Unterseite offen ist: Dort tritt die Menüleiste zurück.
    var deepTabs: Set<String> = []
    /// Eigene Bezahlseite (`CyclePaywall`) statt der des Kerns.
    var showsPaywall = false
    /// Mitternacht des heutigen Tages. Neu beim Öffnen, um Mitternacht und nach einem Wechsel der Zeitzone.
    private(set) var today: Date
    /// Sind Mitteilungen in den iPhone-Einstellungen erlaubt?
    private(set) var notificationsAllowed = false
    /// Etwas ließ sich nicht speichern (Speicher voll): `RootView` sagt es.
    var showsSaveError = false
    /// Der Kalender soll diesen Monat zeigen (Weg zum Nachtragen), danach wieder nil.
    var calendarMonth: Date?
    /// Antwort auf den letzten Eintrag, bis sie geschlossen wird oder sich im Tagebuch wieder etwas ändert.
    var echo: EntryEcho?
    /// Ende-Vermerke liegen außerhalb der Datenbank; dieser Zähler zeichnet die Seiten nach einer Änderung neu.
    private(set) var endChanges = 0

    init() {
        settings = CycleSettings.load()
        plan = ReminderPlan.load()
        today = CycleMath.day(.now)
    }

    /// Tag und Zeitzone übernehmen, Einträge geraderücken. Trägt nichts ein: Ob eine Periode andauert, sagt die Person.
    func refreshDay(in context: ModelContext) {
        CycleMath.refreshCalendar()
        Diary.realign(in: context)
        let now = CycleMath.day(.now)
        if now != today {
            today = now
            echo = nil
        }
        StoreProtection.apply()
    }

    /// Nach einer Änderung im Tagebuch: Seiten neu zeichnen und sagen, wenn sie nicht gespeichert werden konnte.
    /// Rückgabe: gespeichert?
    @discardableResult
    func noteChange() -> Bool {
        endChanges += 1
        echo = nil
        if Diary.didFail { showsSaveError = true }
        return !Diary.didFail
    }

    /// Was die Person zu ihren Perioden gesagt hat (Ende, bestätigte Abstände).
    var facts: CycleFacts {
        _ = endChanges
        var facts = Diary.endFacts
        facts.confirmed = Set(settings.confirmedCycles ?? [])
        facts.usualCycle = settings.usualCycle
        return facts
    }

    func spans(_ logs: [DayLog]) -> [PeriodSpan] { Diary.periodSpans(logs, facts: facts) }

    /// „Der Abstand stimmt“ oder doch nicht.
    func confirmCycle(from start: Date, to next: Date, _ isRight: Bool = true) {
        var keys = settings.confirmedCycles ?? []
        let key = CycleMath.pairKey(start, next)
        keys.removeAll { $0 == key }
        if isRight { keys.append(key) }
        settings.confirmedCycles = keys.isEmpty ? nil : keys
    }

    func refreshPermission() async {
        // Bildschirmfotos: Der Simulator kann die Erlaubnis nicht erteilen, der Stand soll trotzdem stimmen.
        if DemoData.isRequested {
            notificationsAllowed = true
            return
        }
        notificationsAllowed = await Reminders.isAuthorized()
    }

    /// Beim Einschalten einer Erinnerung fragen. Rückgabe: erlaubt?
    func askForPermission() async -> Bool {
        let allowed = await Reminders.requestPermission()
        notificationsAllowed = allowed
        return allowed
    }

    /// Vorausschau mit den aktuellen Einstellungen.
    func forecast(_ spans: [PeriodSpan]) -> Forecast {
        CycleMath.forecast(periods: spans, today: today, usualCycle: settings.usualCycle, usualPeriod: settings.usualPeriod)
    }

    func showsFertile(_ logs: [DayLog]) -> Bool {
        FertileWindow.isShown(settings, plan: plan, lastPill: Diary.lastPill(logs), today: today)
    }

    /// Fruchtbares Fenster, das im Kopf von „Heute“ im Vordergrund steht: nur beim Ziel Kinderwunsch.
    func headlineFertile(_ f: Forecast, _ logs: [DayLog]) -> ClosedRange<Date>? {
        settings.goal == .conceive && showsFertile(logs) ? f.fertile : nil
    }

    /// Fruchtbare Tage sind nur wegen der Pille ausgeblendet.
    func hidesFertileForPill(_ logs: [DayLog]) -> Bool {
        settings.showFertile && FertileWindow.hiddenByPill(plan: plan, lastPill: Diary.lastPill(logs), today: today)
    }

    /// Alles löschen, was die App gespeichert hat: Einträge, Einstellungen, Erinnerungen, Fragebogen mit Geburtsjahr,
    /// Abzeichen, Sprachwahl und Zwischendateien. Danach beginnt die App wieder bei der Begrüßung.
    func eraseEverything(in context: ModelContext, core: CoreServices, badges: BadgeStore) {
        Diary.deleteAll(in: context)
        guard noteChange() else { return }
        ReminderPlan.removeAll()
        SharedFile.removeAll()
        badges.reset()
        settings = CycleSettings()
        plan = ReminderPlan()
        tab = "today"
        deepTabs = []
        let defaults = UserDefaults.standard
        for key in [CycleSettings.key, CycleSettings.damagedKey, ReminderPlan.key, AppLanguageChoice.storageKey, LookVariant.storageKey] { defaults.removeObject(forKey: key) }
        core.resetOnboarding()
    }
}

/// Voller Dateischutz für das Tagebuch: Ist das iPhone gesperrt, lässt sich die Datei nicht lesen.
enum StoreProtection {
    /// Die Datei von SwiftData und ihre beiden Begleiter.
    static let names = ["default.store", "default.store-wal", "default.store-shm"]

    static func apply(in folder: URL? = FileManager.default.urls(for: .applicationSupportDirectory, in: .userDomainMask).first) {
        guard let folder else { return }
        for name in names {
            let path = folder.appendingPathComponent(name).path
            guard FileManager.default.fileExists(atPath: path) else { continue }
            try? FileManager.default.setAttributes([.protectionKey: FileProtectionType.complete], ofItemAtPath: path)
        }
    }
}

/// Datei, die gerade geteilt wird. Sie entsteht erst beim Tippen auf „Teilen“ und wird danach gelöscht.
struct SharedFile: Identifiable, Equatable {
    let url: URL
    var id: String { url.path }

    static var folder: URL { FileManager.default.temporaryDirectory.appendingPathComponent("Teilen", isDirectory: true) }

    static func make(_ data: Data, name: String) -> SharedFile? {
        removeAll()
        let url = folder.appendingPathComponent(name)
        do {
            try FileManager.default.createDirectory(at: folder, withIntermediateDirectories: true)
            try data.write(to: url, options: [.atomic, .completeFileProtection])
            return SharedFile(url: url)
        } catch {
            return nil
        }
    }

    static func removeAll() {
        try? FileManager.default.removeItem(at: folder)
    }
}
