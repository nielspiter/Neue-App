import SwiftUI
import SwiftData
import UIKit
import PhotoCore

@main
struct KartenwertApp: App {
    @State private var core: CoreServices
    @State private var badges = BadgeStore(badges: AppRecipe.badges)
    /// Offener Reiter. Liegt hier, damit ein Sprachwechsel im Profil nicht zurück zum Start springt.
    @State private var tab = "start"
    @AppStorage(AppLang.key) private var languageRaw = ""
    @AppStorage(WelcomePage.seenKey) private var hasSeenWelcome = false
    /// Fortschritt des Kerns (`CoreRoot`): 0 = Fragen, `Intro.done` = in der App.
    @AppStorage("core.stage") private var coreStage = 0

    init() {
        OpenAppReminders.start()
        // Vor dem ersten Zeichnen: Texte des Kerns in der hier gewählten Sprache.
        CoreText.apply(language: AppLang.choice())
        // Die App zeichnet ihre Menüleiste selbst (`KWShell`). Die leere von iOS blitzte sonst auf, bis ein Reiter sie ausgeblendet hat.
        UITabBar.appearance().isHidden = true
        // Ein Beispiel-Ergebnis gibt es nur für automatische Bildschirmfotos. Ohne eingerichtete Auswertung sagt die App das.
        let demo = ScreenshotSupport.demoResult(isShot: ScreenshotSupport.isShotScan, kind: UserDefaults.standard.string(forKey: ItemKind.storageKey))
        _core = State(initialValue: CoreServices(config: AppRecipe.config, paywall: AppRecipe.paywall, demoResult: demo))
    }

    var body: some Scene {
        WindowGroup {
            Group {
                if coreStage == 0, !hasSeenWelcome {
                    // Ohne Fragen direkt zum ersten Foto. Sie helfen nur der Erkennung und stehen im Profil unter „Hilfe“.
                    WelcomePage {
                        core.wantsImmediateScan = true
                        withAnimation(.easeInOut) {
                            hasSeenWelcome = true
                            coreStage = Intro.done
                        }
                    }
                    .transition(.opacity)
                } else {
                    CoreRoot(
                        questions: AppRecipe.questions,
                        finishTitle: T("q.finish"),
                        onAnswers: { _ in },
                        // Bei diesem Einstieg gibt es keine Plan-Seite: Nach der Begrüßung kommt sofort das erste Foto.
                        plan: { _, next in Color.clear.onAppear(perform: next) },
                        // Systemknöpfe neutral statt Akzent. Muss innen sitzen, weil `CoreRoot` selbst den Akzent setzt.
                        main: { RootView(tab: $tab).id(languageRaw).tint(KWStyle.fg) }
                    )
                }
            }
            .environment(\.locale, AppLang.locale)
            // Auch die Datumsauswahl zeigt den gregorianischen Kalender.
            .environment(\.calendar, AppLang.calendar(device: .autoupdatingCurrent))
            .environment(core)
            .environment(badges)
            .environment(\.theme, AppRecipe.theme)
            .environment(\.paywallPage, PaywallPage { close in CardPaywall(onClose: close) })
            .dynamicTypeSize(...KWStyle.largestText)
            .onChange(of: languageRaw) { _, _ in
                CoreText.apply(language: AppLang.choice(), overrides: AppRecipe.coreTexts)
                core.paywall = AppRecipe.paywall
                badges = BadgeStore(badges: AppRecipe.badges)
            }
        }
        .modelContainer(for: [CollectedCard.self, CollectedCoin.self])
    }
}
