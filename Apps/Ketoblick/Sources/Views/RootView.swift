import SwiftUI
import SwiftData
import PhotoCore

struct RootView: View {
    @Environment(CoreServices.self) private var core
    @Environment(PlanStore.self) private var planStore
    @Environment(BadgeStore.self) private var badges
    @Environment(\.modelContext) private var context
    @Query(sort: \KetoMeal.date, order: .reverse) private var meals: [KetoMeal]

    @State private var tab = "today"
    @State private var showScan = false
    @State private var showManual = false

    private var todayCarbs: Double { meals.on(.now).totals.netCarbs }

    var body: some View {
        TabShell(
            tabs: [
                ShellTab(id: "today", title: T("tab.today"), systemImage: "sun.max") {
                    TodayView(onScan: { showScan = true }, onManual: { showManual = true })
                },
                ShellTab(id: "week", title: T("tab.week"), systemImage: "chart.bar") {
                    WeekView(onScan: { showScan = true })
                },
                ShellTab(id: "journey", title: T("tab.journey"), systemImage: "flag.checkered") {
                    JourneyView(onScan: { showScan = true })
                },
                ShellTab(id: "profile", title: T("tab.profile"), systemImage: "person.crop.circle") {
                    ProfileScreen()
                }
            ],
            selection: $tab,
            scanLabel: T("scan.title"),
            onScan: { showScan = true }
        )
        .badgeCelebration(store: badges)
        .fullScreenCover(isPresented: $showScan) {
            ScanFlowView<KetoAnalysis, KetoResultView>(
                config: Recipe.scanConfig(remainingNetCarbs: planStore.budget - todayCarbs, plan: planStore.plan),
                countsAsScan: { $0.isFood },
                onClose: { showScan = false }
            ) { scan in
                KetoResultView(image: scan.image, analysis: scan.output, isDemo: scan.isDemo, onDone: scan.close, onRetake: scan.retake)
            }
        }
        .reviewPrompt(core: core, isBusy: showScan || showManual)
        .onChange(of: core.wantsImmediateScan, initial: true) { _, wants in
            guard wants else { return }
            core.wantsImmediateScan = false
            showScan = true
        }
        .sheet(isPresented: $showManual) {
            ManualAddSheet()
        }
        .onAppear {
            ScreenshotSupport.seedIfRequested(context: context, planStore: planStore, badges: badges)
            if let start = ScreenshotSupport.startTab { tab = start }
        }
    }
}
