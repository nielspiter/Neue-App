import SwiftUI
import SwiftData
import PhotoCore

struct RootView: View {
    @Environment(CoreServices.self) private var core
    @Environment(PlanStore.self) private var planStore
    @Environment(BadgeStore.self) private var badges
    @Environment(\.modelContext) private var context
    @Query(sort: \HairCheck.date, order: .reverse) private var checks: [HairCheck]
    @Query(sort: \Treatment.start) private var treatments: [Treatment]
    @Query private var logs: [CareLog]

    @State private var tab = "today"
    @State private var showGuide = false
    @State private var openCameraAfterGuide = false
    @State private var showScan = false

    var body: some View {
        TabShell(
            tabs: [
                ShellTab(id: "today", title: T("tab.today"), systemImage: "sun.horizon") {
                    TodayView(onCheck: requestScan, onTimeline: { tab = "timeline" })
                },
                ShellTab(id: "timeline", title: T("tab.timeline"), systemImage: "square.2.layers.3d") {
                    TimelineScreen(onCheck: requestScan)
                },
                ShellTab(id: "plan", title: T("tab.plan"), systemImage: "map") {
                    PlanScreen(onCheck: requestScan)
                },
                ShellTab(id: "profile", title: T("tab.profile"), systemImage: "person.crop.circle") {
                    ProfileScreen()
                }
            ],
            selection: $tab,
            scanLabel: T("scan.button"),
            labelsAllTabs: true,
            onScan: requestScan
        )
        .badgeCelebration(store: badges)
        // Vor jedem Check: Aufnahme wie beim letzten Mal (gleiches Licht, gleiche Perspektive).
        .sheet(isPresented: $showGuide, onDismiss: {
            if openCameraAfterGuide {
                openCameraAfterGuide = false
                showScan = true
            }
        }) {
            CaptureGuideSheet(last: checks.first) {
                openCameraAfterGuide = true
                showGuide = false
            }
            .presentationDetents([.large])
        }
        .fullScreenCover(isPresented: $showScan) {
            ScanFlowView<HairAnalysis, HairResultView>(
                config: AppRecipe.scanConfig(plan: planStore.plan, previous: checks.latestReliable, treatments: treatments),
                countsAsScan: { $0.isUsable },
                onClose: { showScan = false }
            ) { scan in
                HairResultView(images: scan.images, analysis: scan.output, isDemo: scan.isDemo,
                               canAsk: scan.canReanalyze, onAsk: scan.reanalyze,
                               onDone: scan.close, onRetake: scan.retake)
            }
        }
        .reviewPrompt(core: core, isBusy: showScan || showGuide)
        // Öffnet den Analyse-Ablauf für Bildschirmfotos (`-shotScan YES`).
        .onChange(of: core.wantsImmediateScan, initial: true) { _, wants in
            guard wants else { return }
            core.wantsImmediateScan = false
            showScan = true
        }
        .onAppear {
            ScreenshotSupport.seedIfRequested(context: context, planStore: planStore, badges: badges)
            if let start = ScreenshotSupport.startTab { tab = start }
            if ScreenshotSupport.showGuide { showGuide = true }
            // Bildschirmfoto der Kamera (`-shotCamera YES`): Zustimmungs-Seite überspringen, Kamera mit Wasserwaage zeigen.
            if ScreenshotSupport.showCamera { core.giveAIConsent() }
            // Abend-Erinnerungen für die nächsten 7 Tage nachplanen (heute nur, wenn noch nichts abgehakt ist).
            if CareReminder.isEnabled {
                let doneToday = logs.contains { Calendar.current.isDateInToday($0.date) }
                Task { await CareReminder.refresh(doneToday: doneToday) }
            }
        }
    }

    private func requestScan() {
        showGuide = true
    }
}
