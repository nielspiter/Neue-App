import SwiftUI
import SwiftData
import PhotoCore

/// Ein Block, der gerade offen ist. Hält die Aufgabe fest, auch wenn sie danach nicht mehr die nächste ist.
struct TimerJob: Identifiable {
    let id = UUID()
    let space: Space
    let task: PlanTask
    /// Gesetzt = ein Block, der schon lief, als die App beendet wurde.
    var run: TimerRun?
}

struct RootView: View {
    @Environment(CoreServices.self) private var core
    @Environment(BadgeStore.self) private var badges
    @Environment(\.modelContext) private var context
    @Query(sort: \Space.createdAt, order: .reverse) private var spaces: [Space]
    @AppStorage(DailyReminder.onKey) private var reminder = false
    @AppStorage(DailyReminder.hourKey) private var reminderHour = 18
    @State private var tab = "home"
    @State private var showScan = false
    /// Gesetzt = die Kamera nimmt das Nachher-Foto dieses Raums auf.
    @State private var afterFor: Space?
    @State private var job: TimerJob?
    /// Block, der beginnt, sobald die Kamera zu ist.
    @State private var pendingJob: TimerJob?
    /// Nachher-Foto aufgenommen: Jetzt gehen beide Fotos zusammen in die Auswertung.
    @State private var shots = AfterShots()
    @State private var showsNoService = false
    /// Gerade ist ein erster Plan entstanden: Ist die Kamera zu, kommt einmal das Angebot.
    @State private var offerIsDue = false
    @State private var showsOffer = false
    /// Raum, dessen vorhandenes Nachher-Foto ersetzt werden soll.
    @State private var replacing: Space?

    var body: some View {
        VStack(spacing: 0) {
            TabView(selection: $tab) {
                HomeView(isCovered: job != nil || showScan || showsOffer, onScan: newScan, onStart: startTimer, onAfter: afterScan)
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
            #if DEBUG
            if UserDefaults.standard.bool(forKey: "shotNoService") { showsNoService = true }
            if UserDefaults.standard.object(forKey: "shotStage") != nil { return }
            #endif
            resumeTimer()
        }
        .fullScreenCover(isPresented: $showScan, onDismiss: {
            afterFor = nil
            shots.reset()
            if offerIsDue, FirstOffer.claim(hasAccess: core.purchases.hasAccess, hasProducts: !core.purchases.products.isEmpty) {
                showsOffer = true
            } else {
                startPendingJob()
            }
            offerIsDue = false
        }) {
            scanFlow(afterFor)
        }
        // Erst das Angebot, dann die Aufgabe: „Jetzt nicht“ führt direkt zu ihr.
        .fullScreenCover(isPresented: $showsOffer, onDismiss: startPendingJob) {
            LeichtPaywall(onClose: { showsOffer = false }, isEarly: true).tint(Style.ink)
        }
        .fullScreenCover(item: $job) { FocusTimerView(space: $0.space, task: $0.task, run: $0.run) }
        .fullScreenCover(isPresented: $showsNoService) { NoServicePage().tint(Style.ink) }
        .confirmationDialog(T("after.replace.title", replacing?.name ?? ""), isPresented: Binding(get: { replacing != nil }, set: { if !$0 { replacing = nil } }),
                            titleVisibility: .visible, presenting: replacing) { space in
            Button(T("space.after.again")) { openCamera(after: space) }
            Button(T("task.add.cancel"), role: .cancel) {}
        }
        // Neues „Warum“, neue oder erledigte Aufgaben: Die tägliche Erinnerung bekommt den passenden Text.
        .task(id: reminderKey) { await DailyReminder.sync(reminderKey) }
        .reviewPrompt(core: core, isBusy: showScan || showsOffer || job != nil)
        .onChange(of: core.wantsImmediateScan, initial: true) { _, wants in
            guard wants else { return }
            core.wantsImmediateScan = false
            #if DEBUG
            // Nur für Bildschirmfotos: `-shotAfter YES` macht aus dem Beispiel das Nachher-Foto der Zimmerecke.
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

    private func afterScan(_ space: Space) {
        // Ein vorhandenes Nachher-Foto wird nie ungefragt ersetzt.
        if space.afterPhoto != nil { replacing = space } else { openCamera(after: space) }
    }

    private func openCamera(after space: Space?) {
        guard ServiceGate.isOpen(core.config.proxy) else { showsNoService = true; return }
        shots.reset()
        afterFor = space
        showScan = true
    }

    /// Ein neues Foto läuft wie im Kern. Ein Nachher-Foto läuft in zwei Schritten: Kamera, dann beide Fotos zusammen auswerten.
    @ViewBuilder private func scanFlow(_ target: Space?) -> some View {
        let config = AppRecipe.scanConfig(answers: OnboardingStore.load(), after: target)
        if let target, let before = PhotoStore.sharp(target.beforePhoto) {
            if shots.images.isEmpty {
                ScanFlowView<DeclutterPlan, PlanResultView>(
                    config: config,
                    countsAsScan: { _ in false },
                    // Die Auswertung mit nur einem Foto wird angehalten, bevor sie beginnt; gleich danach gehen beide Fotos los.
                    handOff: withBefore(before),
                    onClose: { if shots.shouldClose() { showScan = false } }
                ) { result($0, target) }
            } else {
                ScanFlowView<DeclutterPlan, PlanResultView>(
                    config: shots.isRunning ? config : Self.checked(config), presetImages: shots.images,
                    countsAsScan: { _ in false },
                    // Nach „Abbrechen“ oder „Neues Foto“ öffnet der Ablauf seine Kamera: Auch dieses Foto geht nur zusammen mit dem Vorher-Foto hinaus.
                    handOff: shots.isRunning ? withBefore(before) : nil,
                    onClose: { if shots.shouldClose() { showScan = false } }
                ) { result($0, target) }
                .id(shots.round)
                // Der Ablauf hat die beiden Fotos beim Erscheinen schon losgeschickt.
                .onAppear { shots.isRunning = true }
            }
        } else {
            ScanFlowView<DeclutterPlan, PlanResultView>(
                config: config,
                // Unbrauchbare Fotos und Nachher-Fotos kosten kein Gratis-Foto.
                countsAsScan: { target == nil && $0.isUsable },
                onClose: { showScan = false }
            ) { result($0, target) }
        }
    }

    private func withBefore(_ before: UIImage) -> (PendingScan<DeclutterPlan>) -> Void {
        { pending in
            pending.cancel()
            shots.take(pending.images, before: before)
        }
    }

    /// Das Nachher-Foto ist schon geprüft, das Vorher-Foto wurde damals angenommen.
    private static func checked(_ config: ScanFlowConfig) -> ScanFlowConfig {
        var config = config
        config.checksPhotoQuality = false
        return config
    }

    private func result(_ scan: ScanResult<DeclutterPlan>, _ target: Space?) -> PlanResultView {
        PlanResultView(image: scan.image, plan: scan.output, isDemo: scan.isDemo, photos: scan.images.count, afterFor: target,
                       onRetake: { if shots.images.isEmpty { scan.retake() } else { shots.reset() } }, onDone: { exit in
            if case .close = exit {} else if target == nil { offerIsDue = true }
            switch exit {
            case .close: break
            case .openSpace: tab = "spaces"
            case .startSession(let space): pendingJob = nextJob(space); tab = "home"
            }
            scan.close()
        })
    }

    private func startPendingJob() {
        guard let next = pendingJob else { return }
        pendingJob = nil
        job = next
    }

    private var reminderKey: DailyReminder.Key {
        DailyReminder.Key(isOn: reminder, hour: reminderHour, goal: OnboardingStore.load()["goal"], hasTask: DailyReminder.hasTask(spaces))
    }

    /// Lief beim Beenden der App ein Block, geht er weiter.
    private func resumeTimer() {
        guard job == nil, let run = TimerRun.load() else { return }
        if let found = run.find(in: spaces) { job = TimerJob(space: found.space, task: found.task, run: run) } else { TimerRun.clear() }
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
