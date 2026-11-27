import SwiftUI
import SwiftData
import PhotoCore

struct RootView: View {
    @Environment(CoreServices.self) private var core
    @Environment(PlanStore.self) private var planStore
    @Environment(BadgeStore.self) private var badges
    @Environment(\.modelContext) private var context
    @Query(sort: \Meal.date, order: .reverse) private var meals: [Meal]

    @State private var tab = "today"
    @State private var showScan = false
    @State private var showQuickAdd = false

    private var todayTotals: Nutrients { meals.on(.now).totals }

    var body: some View {
        TabShell(
            tabs: [
                ShellTab(id: "today", title: T("tab.today"), systemImage: "house") {
                    TodayView(onScan: { showScan = true }, onQuickAdd: { showQuickAdd = true })
                },
                ShellTab(id: "diary", title: T("tab.diary"), systemImage: "book.closed") {
                    DiaryView(onScan: { showScan = true })
                },
                ShellTab(id: "progress", title: T("tab.progress"), systemImage: "chart.line.uptrend.xyaxis") {
                    ProgressScreen()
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
            ScanFlowView<MealAnalysis, MealResultView>(
                config: Recipe.scanConfig(
                    remainingKcal: (planStore.plan?.kcalTarget ?? 2500) - todayTotals.kcal,
                    remainingProtein: (planStore.plan?.proteinTarget ?? 120) - todayTotals.protein
                ),
                onClose: { showScan = false }
            ) { image, analysis, isDemo, close in
                MealResultView(image: image, analysis: analysis, isDemo: isDemo, onDone: close)
            }
        }
        .sheet(isPresented: $showQuickAdd) {
            QuickAddView()
        }
        .onAppear {
            ScreenshotSupport.seedIfRequested(context: context, planStore: planStore, badges: badges)
            if let start = ScreenshotSupport.startTab { tab = start }
            if ScreenshotSupport.showPaywall { core.isPaywallPresented = true }
        }
    }
}
