import SwiftUI
import PhotoCore
import UserNotifications

@main
struct NotenpultApp: App {
    @UIApplicationDelegateAdaptor(PultDelegate.self) private var delegate
    @State private var core: CoreServices
    @State private var store = PieceStore()
    @State private var metronome = Metronome()
    @State private var tuner = TunerEngine()
    @State private var recorder = TakeRecorder()
    /// Gewählte Sprache (Profil → Sprache); ein Wechsel zeichnet alles neu.
    @AppStorage(AppSprache.key) private var language = ""
    @AppStorage(Aussehen.key) private var appearance = 0

    init() {
        AppSprache.applyToCore()
        let demo = Bundle.main.url(forResource: "DemoSheetMusic", withExtension: "json").flatMap { try? Data(contentsOf: $0) }
        UNUserNotificationCenter.current().delegate = OpenAppReminders.shared
        _core = State(initialValue: CoreServices(config: AppRecipe.config, paywall: AppRecipe.paywall, demoResult: demo))
    }

    var body: some Scene {
        WindowGroup {
            // Vor dem Neuaufbau nach einem Sprachwechsel.
            let _ = AppSprache.applyToCore()
            AppWurzel()
                .environment(core)
                .environment(store)
                .environment(metronome)
                .environment(tuner)
                .environment(recorder)
                .environment(\.theme, AppRecipe.theme)
                .environment(\.locale, AppSprache.locale)
                // Auch die Datumswähler des iPhones zählen gregorianisch.
                .environment(\.calendar, TextLanguage.calendar)
                .tint(Stil.accent)
                .preferredColorScheme(Aussehen.scheme(appearance))
                .id(language)
                .onChange(of: language) { _, _ in
                    core.paywall = AppRecipe.paywall
                    Task { await PracticeReminder.refresh() }
                }
        }
    }
}

/// Eigener Einstieg, dann der Hauptbereich. Ersetzt `CoreRoot` des Kerns, weil Fragen und Bezahlseite hier eigene sind;
/// der Stand liegt im selben Schlüssel, damit niemand die Einrichtung ein zweites Mal sieht.
struct AppWurzel: View {
    @Environment(CoreServices.self) private var core
    /// 0 und 1 = Einrichtung noch offen, 2 = fertig.
    @AppStorage("core.stage") private var stage = 0

    var body: some View {
        @Bindable var core = core
        Group {
            if stage < 2 {
                Einstieg { withAnimation(.easeInOut(duration: 0.25)) { stage = 2 } }
            } else {
                RootView()
            }
        }
        .fullScreenCover(isPresented: $core.isPaywallPresented) {
            Bezahlseite { core.isPaywallPresented = false }
        }
    }
}

/// Fällige Erinnerungen auch zeigen, wenn die App gerade offen ist: iOS verschluckt sie sonst. Ohne Ton, damit keine Aufnahme gestört wird.
final class OpenAppReminders: NSObject, UNUserNotificationCenterDelegate {
    static let shared = OpenAppReminders()

    func userNotificationCenter(_ center: UNUserNotificationCenter, willPresent notification: UNNotification,
                                withCompletionHandler completionHandler: @escaping (UNNotificationPresentationOptions) -> Void) {
        completionHandler([.banner, .list])
    }
}
