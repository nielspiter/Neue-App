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
        AppRecipe.applyLanguage()
        Exports.clear()
        let store = DataStore()
        ScreenshotSupport.seedIfRequested(store)
        _store = State(initialValue: store)
    }

    var body: some Scene {
        WindowGroup {
            CoreRoot(
                questions: AppRecipe.questions,
                finishTitle: T("q.finish"),
                onAnswers: { answers in
                    let state = answers["state"].flatMap(GermanState.init(rawValue:))
                    store.update { $0.state = state }
                },
                plan: { _, next in
                    PlanWizard(isOnboarding: true, onDone: next)
                },
                main: { RootView() }
            )
            .id(language)
            // Bis das eigene Fenster der Sperre steht, deckt derselbe Bildschirm hier schon ab.
            .overlay {
                if lock.isLocked { LockScreen() }
            }
            .environment(core)
            .environment(store)
            .environment(lock)
            .environment(\.theme, AppRecipe.theme)
            .environment(\.locale, LanguageSettings.locale)
            .modifier(StoreAlerts(store: store))
            .onChange(of: language) { _, _ in
                core.paywall = AppRecipe.paywall
                HandoverReminders.sync(store)
            }
            .onChange(of: scenePhase, initial: true) { _, phase in
                lock.phaseChanged(phase)
                if phase == .active {
                    store.loadIfWaiting()
                    store.tick()
                    HandoverReminders.sync(store)
                }
            }
            .onChange(of: reminderKey) { _, _ in HandoverReminders.sync(store) }
            .onReceive(NotificationCenter.default.publisher(for: .NSCalendarDayChanged).receive(on: DispatchQueue.main)) { _ in
                store.tick()
            }
            .task {
                // Jede volle Minute weiterstellen, solange die App offen ist: Um 16:30 wechselt „bei dir“ von selbst.
                while !Task.isCancelled {
                    let seconds = 60 - Date().timeIntervalSince1970.truncatingRemainder(dividingBy: 60)
                    try? await Task.sleep(nanoseconds: UInt64(seconds * 1_000_000_000) + 50_000_000)
                    store.tick()
                }
            }
        }
    }

    /// Alles, was die Übergaben verschiebt; ändert es sich, werden die Erinnerungen neu geplant.
    private var reminderKey: ReminderKey {
        ReminderKey(on: store.data.handoverReminder, plan: store.data.plan, swaps: store.data.swaps,
                    split: store.data.holidaySplit, own: store.data.ownHolidays, state: store.data.state)
    }

    private struct ReminderKey: Equatable {
        var on: Bool?
        var plan: CarePlan?
        var swaps: [SwapRequest]
        var split: HolidaySplit
        var own: [DayRange]
        var state: GermanState?
    }
}

/// Sagt es, wenn Speichern nicht ging oder die Datei beschädigt war, statt still Daten zu verlieren.
private struct StoreAlerts: ViewModifier {
    @Bindable var store: DataStore

    func body(content: Content) -> some View {
        content
            .alert(T("store.failed.title"), isPresented: $store.saveFailed) {
                Button(T("common.ok"), role: .cancel) {}
            } message: {
                Text(T("store.failed.text"))
            }
            .background {
                Color.clear.alert(T("store.damaged.title"), isPresented: $store.foundDamagedFile) {
                    Button(T("common.ok"), role: .cancel) {}
                } message: {
                    Text(T("store.damaged.text"))
                }
            }
    }
}
