import SwiftUI
import PhotoCore

@main
struct PendelplanApp: App {
    @Environment(\.scenePhase) private var scenePhase
    @State private var core: CoreServices
    @State private var store: DataStore
    @State private var lock = AppLock()
    /// Sprache aus dem Profil; jede Änderung baut die Oberfläche sofort in der neuen Sprache neu auf.
    @AppStorage(LanguageSettings.storageKey) private var language = ""

    init() {
        let demo = Bundle.main.url(forResource: "DemoDocument", withExtension: "json").flatMap { try? Data(contentsOf: $0) }
        _core = State(initialValue: CoreServices(config: AppRecipe.config, paywall: AppRecipe.paywall, demoResult: demo))
        let store = DataStore()
        ScreenshotSupport.seedIfRequested(store)
        _store = State(initialValue: store)
    }

    var body: some Scene {
        WindowGroup {
            ZStack {
                CoreRoot(
                    questions: AppRecipe.questions,
                    finishTitle: T("q.finish"),
                    onAnswers: { answers in
                        store.update { $0.state = answers["state"].flatMap(GermanState.init(rawValue:)) }
                    },
                    plan: { _, next in
                        PlanWizard(isOnboarding: true, onDone: next)
                    },
                    main: { RootView() }
                )
                .id(language)
                if lock.isLocked {
                    LockScreen()
                        .transition(.opacity)
                }
            }
            .environment(core)
            .environment(store)
            .environment(lock)
            .environment(\.theme, AppRecipe.theme)
            .environment(\.locale, LanguageSettings.locale)
            .onChange(of: language) { _, _ in
                core.paywall = AppRecipe.paywall
            }
            .onChange(of: scenePhase) { _, phase in
                if phase == .background { lock.lockIfEnabled() }
            }
        }
    }
}

/// Sperrbildschirm der App-Sperre.
struct LockScreen: View {
    @Environment(AppLock.self) private var lock

    var body: some View {
        VStack(spacing: 20) {
            Spacer()
            Image(systemName: "lock")
                .font(.system(size: 40, weight: .semibold))
                .foregroundStyle(Style.ink)
                .accessibilityHidden(true)
            Text(Brand.name)
                .font(Style.head(.title))
                .foregroundStyle(Style.ink)
            Text(T("lock.locked"))
                .font(Style.text(.body))
                .foregroundStyle(Style.mute)
                .multilineTextAlignment(.center)
            Button(T(AppLock.biometryKey)) {
                Task { await lock.unlock() }
            }
            .buttonStyle(BlockButtonStyle())
            .padding(.horizontal, 32)
            Spacer()
        }
        .padding()
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .timecardBackground()
        .task { await lock.unlock() }
    }
}
