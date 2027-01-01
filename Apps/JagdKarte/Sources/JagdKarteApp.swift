import SwiftUI
import SwiftData
import PhotoCore

@main
struct JagdKarteApp: App {
    @State private var core = JagdKarteApp.services()
    @State private var wind = WindStore()
    @State private var location = LocationProvider()
    @State private var net = NetState()
    @State private var sittings = SittingLog()
    @AppStorage(LanguageChoice.storageKey) private var language = ""
    @Environment(\.scenePhase) private var scenePhase

    /// Dienste des Kerns mit allen Texten in der gewählten Sprache.
    @MainActor
    private static func services() -> CoreServices {
        ScreenshotSupport.prepare()
        OpenAppReminders.start()
        LanguageChoice.syncCore()
        let core = CoreServices(config: AppRecipe.config, paywall: AppRecipe.paywall)
        // Die App zeigt ihre eigene Bezahlseite (`PremiumView`, geöffnet über `MapFocus`), nie die des Kerns.
        core.isPaywallPresented = false
        return core
    }

    var body: some Scene {
        WindowGroup {
            StartView()
                .modifier(DuskLook())
                .environment(core)
                .environment(wind)
                .environment(location)
                .environment(net)
                .environment(sittings)
                .environment(\.theme, AppRecipe.theme)
                // Schrift wächst bis zur größten Stufe mit; die Obergrenzen in `JKType` halten Wörter ganz.
                .environment(\.locale, LanguageChoice.locale)
                // Auch die Datumsräder zeigen den gregorianischen Kalender.
                .environment(\.calendar, LanguageChoice.calendar(device: .autoupdatingCurrent))
                .id(language)
                .onChange(of: language) { _, _ in core = Self.services() }
                // Prüfung 22.12. (P1): beim Zurückkehren und alle 10 Minuten alten Wind verwerfen und Apple Wetter neu fragen.
                .onChange(of: scenePhase) { _, phase in
                    if phase == .active { Task { await refreshWind() } }
                }
                // Netz wieder da: den Wind nicht erst nach zehn Minuten holen.
                .onChange(of: net.isOnline) { _, online in
                    if online { Task { await refreshWind() } }
                }
                .task {
                    while !Task.isCancelled {
                        try? await Task.sleep(for: .seconds(600))
                        await refreshWind()
                    }
                }
        }
        .modelContainer(for: [Revier.self, Facility.self, Harvest.self, Sighting.self])
    }

    @MainActor
    private func refreshWind() async {
        wind.revalidate()
        if let place = wind.lastPlace { await wind.refresh(at: place) }  // nur Reviermitte, nie der eigene Standort
    }
}

/// Einstieg: eigene Begrüßung, dann die Einstiegsseite und die App über den Kern.
struct StartView: View {
    /// Schlüssel, unter dem der Kern den Stand des Einstiegs merkt (0 Begrüßung, 1 Einstiegsseite, 2 App). `resetOnboarding()` löscht ihn (Test).
    static let stageKey = "core.stage"
    @AppStorage(StartView.stageKey) private var stage = 0

    var body: some View {
        if stage == 0 {
            WelcomeView { stage = 1 }
        } else {
            CoreRoot(
                questions: AppRecipe.questions,
                finishTitle: T("q.finish"),
                onAnswers: { _ in },
                plan: { _, next in PlanView(onContinue: next) },
                main: { RootView() }
            )
        }
    }
}
