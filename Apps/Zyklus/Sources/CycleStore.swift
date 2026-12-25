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

    init() {
        settings = CycleSettings.load()
        plan = ReminderPlan.load()
        today = CycleMath.day(.now)
    }

    /// Tag und Zeitzone übernehmen, Einträge geraderücken, offene Periode fortführen.
    func refreshDay(in context: ModelContext) {
        CycleMath.refreshCalendar()
        Diary.realign(in: context)
        let now = CycleMath.day(.now)
        if now != today { today = now }
        if !settings.paused {
            Diary.continueOpenPeriod(today: now, usualPeriod: settings.usualPeriod, in: context)
        }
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
        ReminderPlan.removeAll()
        SharedFile.removeAll()
        badges.reset()
        settings = CycleSettings()
        plan = ReminderPlan()
        tab = "today"
        deepTabs = []
        let defaults = UserDefaults.standard
        for key in [CycleSettings.key, ReminderPlan.key, AppLanguageChoice.storageKey] { defaults.removeObject(forKey: key) }
        core.resetOnboarding()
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
