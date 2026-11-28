import SwiftUI
import SwiftData
import PhotoCore

struct RootView: View {
    @Environment(CoreServices.self) private var core
    @Environment(BadgeStore.self) private var badges
    @Environment(\.modelContext) private var context
    @Query(sort: \Space.createdAt, order: .reverse) private var spaces: [Space]
    @State private var tab = "home"
    @State private var showScan = false
    /// Gesetzt = die Kamera nimmt das Nachher-Foto dieses Raums auf.
    @State private var afterFor: Space?
    /// Raum, dessen nächster Block gerade läuft.
    @State private var timerSpace: Space?
    @State private var pendingTimer: Space?
    /// Zustimmung, bevor das erste Foto an den KI-Dienst geht (Apple 5.1.2).
    @AppStorage("leichtraum.aiConsent") private var consent = false
    @State private var showConsent = false
    @State private var consentFor: Space?

    var body: some View {
        TabShell(
            tabs: [
                ShellTab(id: "home", title: T("tab.home"), systemImage: "sun.max") {
                    HomeView(onScan: newScan, onStart: startTimer, onAfter: afterScan)
                },
                ShellTab(id: "spaces", title: T("tab.spaces"), systemImage: "square.grid.2x2") {
                    SpacesView(onScan: newScan, onStart: startTimer, onAfter: afterScan)
                },
                ShellTab(id: "progress", title: T("tab.progress"), systemImage: "wind") {
                    ProgressScreen(onScan: newScan, onStartNext: startNext, onAfter: afterScan)
                },
                ShellTab(id: "profile", title: T("tab.profile"), systemImage: "person.crop.circle") {
                    ProfileScreen()
                }
            ],
            selection: $tab,
            scanLabel: T("scan.title"),
            onScan: newScan
        )
        .badgeCelebration(store: badges)
        .onAppear {
            let seed = ScreenshotSeed.run(context: context, badges: badges)
            if let start = seed.tab { tab = start }
            if let space = seed.timer { timerSpace = space }
        }
        .fullScreenCover(isPresented: $showScan, onDismiss: {
            afterFor = nil
            if let pendingTimer { timerSpace = pendingTimer; self.pendingTimer = nil }
        }) {
            let target = afterFor
            ScanFlowView<DeclutterPlan, PlanResultView>(
                config: AppRecipe.scanConfig(answers: OnboardingStore.load(), after: target),
                // Unbrauchbare Fotos und Nachher-Fotos kosten keine Gratis-Analyse.
                countsAsScan: { target == nil && $0.isUsable },
                onClose: { showScan = false }
            ) { scan in
                PlanResultView(image: scan.image, plan: scan.output, isDemo: scan.isDemo, afterFor: target,
                               onRetake: scan.retake, onDone: { exit in
                    switch exit {
                    case .close: break
                    case .openSpace: tab = target == nil ? "spaces" : "progress"
                    case .startSession(let space): pendingTimer = space; tab = "home"
                    }
                    scan.close()
                })
            }
        }
        .sheet(item: $timerSpace) { space in
            if let task = space.nextTask {
                FocusTimerView(space: space, task: task)
            }
        }
        .sheet(isPresented: $showConsent) {
            ConsentView(onAgree: {
                consent = true
                showConsent = false
                let target = consentFor
                DispatchQueue.main.asyncAfter(deadline: .now() + 0.4) { openCamera(after: target) }
            }, onCancel: { showConsent = false })
            .presentationDetents([.large])
        }
        .reviewPrompt(core: core, isBusy: showScan || timerSpace != nil)
        .onChange(of: core.wantsImmediateScan, initial: true) { _, wants in
            guard wants else { return }
            core.wantsImmediateScan = false
            newScan()
        }
    }

    private func newScan() { requestCamera(after: nil) }

    private func afterScan(_ space: Space) { requestCamera(after: space) }

    private func requestCamera(after space: Space?) {
        // Bildschirmfotos der CI zeigen das Beispiel-Ergebnis ohne Zustimmungs-Seite.
        if consent || UserDefaults.standard.bool(forKey: "shotScan") {
            openCamera(after: space)
        } else {
            consentFor = space
            showConsent = true
        }
    }

    private func openCamera(after space: Space?) {
        afterFor = space
        showScan = true
    }

    private func startTimer(_ space: Space) {
        guard space.nextTask != nil else { return }
        timerSpace = space
    }

    private func startNext() {
        if let space = spaces.first(where: { !$0.isFinished && $0.nextTask != nil }) {
            startTimer(space)
        } else {
            newScan()
        }
    }
}
