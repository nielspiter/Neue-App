import SwiftUI
import SwiftData
import PhotoCore

/// Ein Block, der gerade offen ist. Hält die Aufgabe fest, auch wenn sie danach nicht mehr die nächste ist.
struct TimerJob: Identifiable {
    let id = UUID()
    let space: Space
    let task: PlanTask
}

struct RootView: View {
    @Environment(CoreServices.self) private var core
    @Environment(BadgeStore.self) private var badges
    @Environment(\.modelContext) private var context
    @Query(sort: \Space.createdAt, order: .reverse) private var spaces: [Space]
    @State private var tab = "home"
    @State private var showScan = false
    /// Gesetzt = die Kamera nimmt das Nachher-Foto dieses Raums auf.
    @State private var afterFor: Space?
    @State private var job: TimerJob?
    /// Block, der beginnt, sobald die Kamera zu ist.
    @State private var pendingJob: TimerJob?

    var body: some View {
        VStack(spacing: 0) {
            TabView(selection: $tab) {
                HomeView(isCovered: job != nil || showScan, onScan: newScan, onStart: startTimer, onAfter: afterScan)
                    .tag("home")
                    .toolbar(.hidden, for: .tabBar)
                SpacesView(onScan: newScan, onStart: startTimer, onAfter: afterScan)
                    .tag("spaces")
                    .toolbar(.hidden, for: .tabBar)
                GoneView(onScan: newScan, onStartNext: startNext, onAfter: afterScan)
                    .tag("progress")
                    .toolbar(.hidden, for: .tabBar)
                MeView()
                    .tag("profile")
                    .toolbar(.hidden, for: .tabBar)
            }
            TabBar(selection: $tab)
        }
        .ignoresSafeArea(.keyboard, edges: .bottom)
        .background(Style.page.ignoresSafeArea())
        .tint(Style.ink)
        .badgeCelebration(store: badges)
        .onAppear {
            let seed = ScreenshotSeed.run(context: context, badges: badges, core: core)
            if let start = seed.tab { tab = start }
            if let space = seed.timer { startTimer(space) }
        }
        .fullScreenCover(isPresented: $showScan, onDismiss: {
            afterFor = nil
            if let pendingJob { job = pendingJob; self.pendingJob = nil }
        }) {
            let target = afterFor
            ScanFlowView<DeclutterPlan, PlanResultView>(
                config: AppRecipe.scanConfig(answers: OnboardingStore.load(), after: target),
                // Unbrauchbare Fotos und Nachher-Fotos kosten kein Gratis-Foto.
                countsAsScan: { target == nil && $0.isUsable },
                onClose: { showScan = false }
            ) { scan in
                PlanResultView(image: scan.image, plan: scan.output, isDemo: scan.isDemo, afterFor: target,
                               onRetake: scan.retake, onDone: { exit in
                    switch exit {
                    case .close: break
                    case .openSpace: tab = "spaces"
                    case .startSession(let space): pendingJob = nextJob(space); tab = "home"
                    }
                    scan.close()
                })
            }
        }
        .fullScreenCover(item: $job) { FocusTimerView(space: $0.space, task: $0.task) }
        .reviewPrompt(core: core, isBusy: showScan || job != nil)
        .onChange(of: core.wantsImmediateScan, initial: true) { _, wants in
            guard wants else { return }
            core.wantsImmediateScan = false
            #if DEBUG
            // Nur für Bildschirmfotos: `-shotAfter YES` macht aus dem Beispiel das Nachher-Foto des Kleiderschranks.
            if UserDefaults.standard.bool(forKey: "shotAfter") {
                _ = ScreenshotSeed.run(context: context, badges: badges, core: core)
                let all = (try? context.fetch(FetchDescriptor<Space>())) ?? []
                if let open = all.first(where: { !$0.isFinished }) { afterScan(open); return }
            }
            #endif
            newScan()
        }
    }

    // Die Zustimmung zur KI-Auswertung zeigt der Kern vor dem ersten Foto.
    private func newScan() { openCamera(after: nil) }

    private func afterScan(_ space: Space) { openCamera(after: space) }

    private func openCamera(after space: Space?) {
        afterFor = space
        showScan = true
    }

    private func nextJob(_ space: Space) -> TimerJob? {
        space.nextTask.map { TimerJob(space: space, task: $0) }
    }

    private func startTimer(_ space: Space) { job = nextJob(space) }

    private func startNext() {
        if let space = spaces.first(where: { !$0.isFinished && $0.nextTask != nil }) {
            startTimer(space)
        } else {
            newScan()
        }
    }
}
