import SwiftUI
import SwiftData
import UserNotifications
import PhotoCore

@main
struct BriefklarApp: App {
    @State private var core: CoreServices
    @State private var badges = BadgeStore(badges: AppRecipe.badges)
    @AppStorage(AppLang.key) private var language = ""

    @MainActor init() {
        PostFont.styleBars()
        UNUserNotificationCenter.current().delegate = OpenAppReminders.shared
        // Nur für das Bildschirmfoto der Schwärz-Vorschau (`-shotRedact YES -qaPhoto demo-scan.jpg`):
        // Zustimmung als gegeben setzen und den Foto-Ablauf sofort öffnen, damit die Vorschau erscheint.
        #if DEBUG
        let redactShot = UserDefaults.standard.bool(forKey: "shotRedact")
        #else
        let redactShot = false
        #endif
        if redactShot { AIConsent.give(for: AppRecipe.config.aiService) }
        let services = AppRecipe.makeCore()
        #if DEBUG
        // `-shotUnavailable YES`: die Meldung ohne Dienst fotografieren.
        let unavailableShot = UserDefaults.standard.bool(forKey: "shotUnavailable")
        #else
        let unavailableShot = false
        #endif
        if redactShot || unavailableShot { services.wantsImmediateScan = true }
        StaleResults.prune()
        // Nach dem Anlegen der Dienste: Der Kern setzt dort seine Texte auf den Stand der iPhone-Sprache.
        AppLang.applyToCore()
        _core = State(initialValue: services)
    }

    /// Beispiel-Ergebnis für den Demo-Modus. Der Brief ist immer eine Woche alt, damit Beispiel und Bildschirmfotos nicht
    /// mit der Zeit „überfällig“ werden. Die Erklärung kommt in der Sprache der App, der Brief bleibt deutsch.
    static func demoData() -> Data? {
        guard let url = Bundle.main.url(forResource: "DemoLetter", withExtension: "json"),
              let data = try? Data(contentsOf: url) else { return nil }
        guard var analysis = try? JSONDecoder().decode(LetterAnalysis.self, from: data) else { return data }
        if let letterDate = Calendar.current.date(byAdding: .day, value: -7, to: .now) {
            let printed = "20.11.2026"
            analysis.letterDate = Letters.dayString(letterDate)
            let german = AppLang.printedDay(letterDate)
            analysis.reply.body = analysis.reply.body.replacingOccurrences(of: printed, with: german)
        }
        analysis.useAppLanguage()
        return (try? JSONEncoder().encode(analysis)) ?? data
    }

    var body: some Scene {
        WindowGroup {
            AppRoot()
            .environment(core)
            .environment(badges)
            .environment(\.theme, AppRecipe.theme)
            // Auch der Foto-Ablauf des Kerns zeigt diese Bezahlseite.
            .environment(\.paywallPage, { close in AnyView(BriefPaywall(onClose: close)) })
            .environment(\.font, Font.post(.body))
            .environment(\.locale, AppLang.locale)
            // Bis gut zur doppelten Größe; darüber zerfielen auch kurze Wörter in Bruchstücke.
            .dynamicTypeSize(...DynamicTypeSize.accessibility3)
            .modifier(DayWatcher())
            .onChange(of: language) { _, _ in
                AppLang.applyToCore()
                core.paywall = AppRecipe.paywall
            }
        }
        .modelContainer(for: LetterCase.self)
    }
}

/// Ist die App gerade offen, zeigt iOS eine fällige Mitteilung nur, wenn die App es ausdrücklich will. Sonst ginge die Erinnerung verloren.
final class OpenAppReminders: NSObject, UNUserNotificationCenterDelegate {
    /// Die Mitteilungszentrale hält ihren Delegaten nicht fest.
    static let shared = OpenAppReminders()

    func userNotificationCenter(_ center: UNUserNotificationCenter, willPresent notification: UNNotification,
                                withCompletionHandler completionHandler: @escaping (UNNotificationPresentationOptions) -> Void) {
        completionHandler([.banner, .list, .sound])
    }
}

/// Räumt beim Start alte Ergebnisse weg. Briefklar hebt keine Antworten mehr zum Wiederverwenden auf (`reusesAnswers: false`);
/// der Kern leert den Speicher beim Start, das hier bleibt als zweite Sicherung.
enum StaleResults {
    static let maxAge: TimeInterval = 14 * 24 * 3600

    static var folder: URL? {
        FileManager.default.urls(for: .applicationSupportDirectory, in: .userDomainMask).first?
            .appendingPathComponent("PhotoCoreResults", isDirectory: true)
    }

    static func prune(in folder: URL? = folder, now: Date = .now) {
        guard let folder, let files = try? FileManager.default.contentsOfDirectory(at: folder, includingPropertiesForKeys: [.contentModificationDateKey]) else { return }
        for file in files where file.pathExtension == "json" {
            let changed = (try? file.resourceValues(forKeys: [.contentModificationDateKey]))?.contentModificationDate ?? .distantPast
            if now.timeIntervalSince(changed) >= maxAge { try? FileManager.default.removeItem(at: file) }
        }
    }
}

/// Einstieg, danach der Hauptbereich; darüber die Bezahlseite.
struct AppRoot: View {
    @Environment(CoreServices.self) private var core
    @AppStorage(AppRoot.stageKey) private var stage = 0
    @State private var deleteFailed = false

    /// Schlüssel und Werte wie im Kern (0 = Begrüßung, 2 = fertig), damit `core.resetOnboarding()` wirkt.
    static let stageKey = "core.stage"

    var body: some View {
        @Bindable var core = core
        Group {
            if stage == 2 {
                RootView().transition(.opacity)
            } else {
                WelcomeView {
                    core.wantsImmediateScan = true
                    withAnimation(.easeInOut) { stage = 2 }
                }
                .transition(.opacity)
            }
        }
        .tint(Palette.ink)
        .onReceive(NotificationCenter.default.publisher(for: AllData.didFail)) { _ in
            Task { @MainActor in
                // Erst wenn die Rückfrage zu ist und die Begrüßung steht.
                try? await Task.sleep(for: .milliseconds(700))
                deleteFailed = true
            }
        }
        .alert(T("delete.failed"), isPresented: $deleteFailed) {
            Button(T("common.ok"), role: .cancel) {}
        } message: {
            Text(T("delete.failed.body"))
        }
        .fullScreenCover(isPresented: $core.isPaywallPresented) {
            BriefPaywall { core.isPaywallPresented = false }
                .environment(core)
                .environment(\.locale, AppLang.locale)
                .dynamicTypeSize(...DynamicTypeSize.accessibility3)
        }
    }
}
