import SwiftUI
import UserNotifications
import PhotoCore

@main
struct HausakteApp: App {
    @State private var core = AppRecipe.core()
    @State private var store: DocStore
    @State private var nav: AppNav
    /// Sprachauswahl unter „Ich“: Wechsel zeichnet die ganze App neu, ohne Neustart. Reiter und Papier bleiben (`nav`).
    @AppStorage(AppLang.key) private var language = ""
    private let notifications: NotificationOpener

    init() {
        let store = DocStore(), nav = AppNav()
        _store = State(initialValue: store)
        _nav = State(initialValue: nav)
        // Vor dem Ende des Starts setzen, sonst geht der Tipp auf eine Mitteilung bei beendeter App verloren.
        notifications = NotificationOpener { id in nav.openPaper(id, in: store) }
        UNUserNotificationCenter.current().delegate = notifications
        Typo.styleSystemBars()
    }

    var body: some Scene {
        WindowGroup {
            AppRoot()
                .environment(core)
                .environment(store)
                .environment(nav)
                .environment(\.theme, AppRecipe.theme)
                .environment(\.locale, AppLang.locale)
                .dynamicTypeSize(...Typo.largest)
                .id(language)
                .onOpenURL { nav.receive($0) }
        }
    }
}

/// Einstieg: Begrüßung, danach der Hauptbereich; darüber die Bezahlseite. Eigene Fassung statt `CoreRoot`, weil der Kern
/// seine Texte in der iPhone-Sprache zeigt (nicht in der hier gewählten) und dort von Foto-Auswertungen spricht, die es
/// in Folenda nicht gibt.
struct AppRoot: View {
    @Environment(CoreServices.self) private var core
    @Environment(DocStore.self) private var store
    @Environment(AppNav.self) private var nav
    @AppStorage(AppRoot.stageKey) private var stage = 0
    @AppStorage(Prefs.appearanceKey) private var appearance = 0

    /// Schlüssel und Werte wie im Kern (0 = Begrüßung, 2 = fertig), damit `core.resetOnboarding()` wirkt.
    static let stageKey = "core.stage"

    var body: some View {
        @Bindable var core = core
        Group {
            if stage == 2 {
                RootView(nav: nav).transition(.opacity)
            } else {
                WelcomeView { scan in
                    if scan { core.wantsImmediateScan = true }
                    withAnimation(.easeInOut) { stage = 2 }
                }
                .transition(.opacity)
            }
        }
        .tint(Palette.tab)
        .preferredColorScheme(appearance == 1 ? .light : appearance == 2 ? .dark : nil)
        .fullScreenCover(isPresented: $core.isPaywallPresented) {
            FullAccessView { core.isPaywallPresented = false }
                .environment(core)
                .environment(store)
                .environment(\.locale, AppLang.locale)
                .dynamicTypeSize(...Typo.largest)
        }
    }
}

/// Tipp auf eine Erinnerung öffnet das Papier, um das es geht. Ist Folenda gerade offen, erscheint die Mitteilung trotzdem.
final class NotificationOpener: NSObject, UNUserNotificationCenterDelegate {
    private let openPaper: @MainActor (UUID) -> Void

    init(openPaper: @escaping @MainActor (UUID) -> Void) { self.openPaper = openPaper }

    /// Papier zu einer Mitteilung von `ReminderPlanner`; `nil` bei allen anderen.
    static func docID(_ identifier: String) -> UUID? {
        guard identifier.hasPrefix(ReminderPlanner.prefix) else { return nil }
        return UUID(uuidString: String(identifier.dropFirst(ReminderPlanner.prefix.count)))
    }

    func userNotificationCenter(_ center: UNUserNotificationCenter, didReceive response: UNNotificationResponse,
                                withCompletionHandler completionHandler: @escaping () -> Void) {
        let id = Self.docID(response.notification.request.identifier)
        Task { @MainActor in
            if let id { openPaper(id) }
            completionHandler()
        }
    }

    func userNotificationCenter(_ center: UNUserNotificationCenter, willPresent notification: UNNotification,
                                withCompletionHandler completionHandler: @escaping (UNNotificationPresentationOptions) -> Void) {
        completionHandler([.banner, .list, .sound])
    }
}

/// Einstellungen der App (nur lokal, UserDefaults).
enum Prefs {
    static let remindersKey = "akte.reminders"
    static let lockKey = "akte.lock"
    static let appearanceKey = "akte.appearance"
    /// Antwort der Begrüßung („Was legen Sie zuerst ab?“): Mappe für das erste Papier, falls sein Text nichts verrät.
    static let firstFolderKey = "akte.firstFolder"

    static func reset(_ defaults: UserDefaults = .standard) {
        [remindersKey, lockKey, appearanceKey, firstFolderKey, AppLang.key, LookVariant.storageKey].forEach { defaults.removeObject(forKey: $0) }
    }

    static func firstFolder(_ defaults: UserDefaults = .standard) -> Folder? {
        defaults.string(forKey: firstFolderKey).flatMap(Folder.init(rawValue:))
    }
}

/// Navigation zwischen den Reitern (SOLL.md P1: Akte · Fristen · [Scannen] · Notfallmappe · Ich).
@MainActor
@Observable
final class AppNav {
    enum Tab: String, CaseIterable { case archive, deadlines, emergency, me }
    var tab: Tab = .archive
    /// Papier, das als Deckblatt geöffnet werden soll (aus Start, Fristen, Suche).
    var openDoc: Doc?
    /// Scannen oder Einlesen von überall starten.
    enum Request { case scan, photos, files }
    var request: Request?
    /// Das Papier, das in einer Mappe fehlt und gerade gescannt wird. Hilft beim Ablegen, wenn der Text nichts verrät.
    var expected: DocKind?
    /// Mappe, aus der heraus gescannt wird („Weiteres Papier hinzufügen“). Gilt wie `expected` nur ohne Hinweis im Text.
    var hint: Folder?

    /// Dateien aus „Teilen“ oder „Öffnen mit“, die noch auf das Ablegen warten (`RootView` nimmt eine nach der anderen).
    var incoming: [URL] = []
    /// Offene Blätter, Eingaben und Rückfragen (`holdsIncoming`): Eine ankommende Datei darf nichts davon wegwerfen und wartet.
    private(set) var holds: Set<UUID> = []

    func hold(_ id: UUID, _ isOn: Bool) {
        if isOn { holds.insert(id) } else { holds.remove(id) }
    }

    /// Weder ein Papier noch ein anderes Blatt ist offen: Platz für den Laufzettel.
    var hasRoom: Bool { openDoc == nil && holds.isEmpty }

    /// Eine Datei aus einer anderen App. Ein Papier, das nur angesehen wird, macht Platz für die Ablegen-Seite.
    func receive(_ url: URL) {
        guard url.isFileURL, !incoming.contains(url) else { return }
        incoming.append(url)
        if holds.isEmpty { openDoc = nil }
    }

    /// „Scannen“ an der Lücke in einer Mappe.
    func scanMissing(_ kind: DocKind) {
        expected = kind
        request = .scan
    }

    /// Weiteres Papier für diese Mappe.
    func scan(into folder: Folder) {
        hint = folder
        request = .scan
    }

    /// Ob Erinnerungen wirklich kommen: eine Quelle für alle Seiten. `nil` = noch nicht bekannt, dann steht nirgends etwas dazu.
    private(set) var reminders: ReminderStatus?

    func refreshReminders() async { reminders = await ReminderStatus.current() }

    /// Der eine Schritt, damit Erinnerungen kommen: Schalter an, um Erlaubnis bitten oder in die iPhone-Einstellungen.
    func enableReminders(store: DocStore, openSettings: () -> Void) async {
        reminders = await ReminderPlanner.enable(reminders ?? .notAsked, store: store, openSettings: openSettings)
    }

    func turnOffReminders(store: DocStore) async {
        UserDefaults.standard.set(false, forKey: Prefs.remindersKey)
        reminders = .off
        await ReminderPlanner.refresh(store: store)
    }

    /// Nach einer neuen Frist um Erlaubnis bitten und planen.
    func askForReminders(store: DocStore) async {
        await ReminderPlanner.askAndPlan(store: store)
        await refreshReminders()
    }

    /// Heute, 0 Uhr. Ansichten mit Resttagen lesen diesen Wert, damit sie sich nach Mitternacht neu zeichnen.
    private(set) var today = Calendar.current.startOfDay(for: AppClock.now)

    func refreshDay(now: Date = AppClock.now) {
        let day = Calendar.current.startOfDay(for: now)
        if day != today { today = day }
    }

    /// Papier zu einer Erinnerung öffnen. Gibt es das Papier nicht mehr, bleibt es bei „Fristen“.
    func openPaper(_ id: UUID, in store: DocStore) {
        if store.isUnreadable { store.reload() }
        tab = .deadlines
        openDoc = store.docs.first { $0.id == id }
    }
}
