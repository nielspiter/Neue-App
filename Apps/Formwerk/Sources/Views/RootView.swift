import SwiftUI
import SwiftData
import PhotoCore

struct RootView: View {
    @Environment(CoreServices.self) private var core
    @Environment(PlanStore.self) private var planStore
    @Environment(BadgeStore.self) private var badges
    @Environment(\.modelContext) private var context
    @Query(sort: \CheckIn.date, order: .reverse) private var checkIns: [CheckIn]

    @State private var tab = "home"
    @State private var showScan = false
    @State private var confirmEarly = false

    var body: some View {
        TabShell(
            tabs: [
                ShellTab(id: "home", title: T("tab.home"), systemImage: "figure.stand") {
                    HomeView(onCheckIn: requestScan, onCompare: { tab = "compare" })
                },
                ShellTab(id: "compare", title: T("tab.compare"), systemImage: "rectangle.split.2x1") {
                    CompareView(onCheckIn: requestScan)
                },
                ShellTab(id: "progress", title: T("tab.progress"), systemImage: "chart.xyaxis.line") {
                    ProgressScreen(onCheckIn: requestScan)
                },
                ShellTab(id: "profile", title: T("tab.profile"), systemImage: "person.crop.circle") {
                    ProfileScreen()
                }
            ],
            selection: $tab,
            scanLabel: T("scan.button"),
            onScan: requestScan
        )
        .badgeCelebration(store: badges)
        .confirmationDialog(T("early.title"), isPresented: $confirmEarly, titleVisibility: .visible) {
            Button(T("early.go")) { showScan = true }
            Button(T("common.cancel"), role: .cancel) {}
        } message: {
            Text(T("early.body"))
        }
        .fullScreenCover(isPresented: $showScan) {
            ScanFlowView<PhysiqueAnalysis, CheckInResultView>(
                config: AppRecipe.scanConfig(plan: planStore.plan, previous: checkIns.first),
                countsAsScan: { $0.isUsable },
                onClose: { showScan = false }
            ) { scan in
                CheckInResultView(images: scan.images, analysis: scan.output, isDemo: scan.isDemo,
                                  onDone: scan.close, onRetake: scan.retake,
                                  canReanalyze: scan.canReanalyze, reanalyze: scan.reanalyze)
            }
        }
        .reviewPrompt(core: core, isBusy: showScan)
        // Öffnet den Analyse-Ablauf für Bildschirmfotos (`-shotScan YES`).
        .onChange(of: core.wantsImmediateScan, initial: true) { _, wants in
            guard wants else { return }
            core.wantsImmediateScan = false
            showScan = true
        }
        .onAppear {
            ScreenshotSupport.seedIfRequested(context: context, planStore: planStore, badges: badges)
            if let start = ScreenshotSupport.startTab { tab = start }
        }
    }

    /// Ein Check-in wenige Tage nach dem letzten zeigt kaum Veränderung: kurz nachfragen, nicht verbieten.
    private func requestScan() {
        if CheckInMath.isTooSoon(last: checkIns.first?.date) {
            confirmEarly = true
        } else {
            showScan = true
        }
    }
}
