import SwiftUI
import SwiftData
import PhotoCore
import UserNotifications

@main
struct FundwertApp: App {
    @State private var core = AppRecipe.makeCore()
    @State private var badges = FundwertApp.makeBadges()
    @State private var tab = "discover"
    /// Gewählte Sprache. Ein Wechsel erzeugt Dienste, Bezahlseite und Auszeichnungen neu, damit alles sofort die neue Sprache spricht.
    @AppStorage(FundLanguage.key) private var language = ""
    /// Sprache, für die `core` und `badges` gebaut sind; zeichnet die Bildschirme nach dem Wechsel neu.
    @State private var builtFor = FundLanguage.selected

    init() {
        UNUserNotificationCenter.current().delegate = OpenAppReminders.shared
    }

    static func makeBadges() -> BadgeStore { BadgeStore(badges: AppRecipe.badges + FurnitureRecipe.badges) }

    var body: some Scene {
        WindowGroup {
            AppRoot(tab: $tab, builtFor: builtFor)
                .environment(core)
                .environment(badges)
                .environment(\.theme, AppRecipe.theme)
                .environment(\.locale, FundLanguage.locale)
                // Auch der Foto-Ablauf des Kerns zeigt die Bezahlseite dieser App.
                .environment(\.paywallPage, { close in AnyView(FundPaywall(onClose: close)) })
                // Knöpfe und Systemteile wachsen bis zu einer Größe, bei der lange Wörter noch in eine Zeile passen.
                .dynamicTypeSize(...DynamicTypeSize.accessibility2)
                #if DEBUG
                .task { Bildschirm.verkleinern() }
                #endif
                .onChange(of: language) { _, new in
                    core = AppRecipe.makeCore()
                    badges = Self.makeBadges()
                    builtFor = new
                    let purchases = core.purchases
                    Task { await purchases.refreshEntitlements() }
                }
        }
        .modelContainer(for: [Find.self, Piece.self, Heir.self])
    }
}

/// Zeigt eine fällige Erinnerung auch, wenn die App gerade offen ist. Ohne das verschluckt iOS sie.
final class OpenAppReminders: NSObject, UNUserNotificationCenterDelegate {
    /// Die Mitteilungszentrale hält ihren Delegaten nicht fest.
    static let shared = OpenAppReminders()

    func userNotificationCenter(_ center: UNUserNotificationCenter, willPresent notification: UNNotification,
                                withCompletionHandler completionHandler: @escaping (UNNotificationPresentationOptions) -> Void) {
        completionHandler([.banner, .list, .sound])
    }
}

/// Einstieg: Begrüßung mit einer Frage, danach der Hauptbereich; darüber die Bezahlseite.
struct AppRoot: View {
    @Environment(CoreServices.self) private var core
    @AppStorage(AppRoot.stageKey) private var stage = 0
    @Binding var tab: String
    let builtFor: String

    /// Schlüssel und Werte wie im Kern (0 = Begrüßung, 2 = fertig), damit `core.resetOnboarding()` wirkt.
    static let stageKey = "core.stage"

    var body: some View {
        @Bindable var core = core
        Group {
            if stage == 2 {
                RootView(tab: $tab).id(builtFor).transition(.opacity)
            } else {
                WelcomeView {
                    // Nach der Begrüßung öffnet sich direkt die Kamera.
                    core.wantsImmediateScan = true
                    withAnimation(.easeInOut) { stage = 2 }
                }
                .transition(.opacity)
            }
        }
        .tint(Inv.stamp)
        .fullScreenCover(isPresented: $core.isPaywallPresented) {
            FundPaywall { core.isPaywallPresented = false }
                .environment(core)
                .dynamicTypeSize(...DynamicTypeSize.accessibility2)
        }
    }
}
