import SwiftUI
import SwiftData
import PhotoCore

struct RootView: View {
    @Environment(CoreServices.self) private var core
    @Environment(TargetsStore.self) private var targetsStore
    @Environment(BadgeStore.self) private var badges
    @Environment(\.modelContext) private var context
    @Query private var plates: [Plate]
    @Query private var logs: [SupplementLog]

    @State private var tab = "week"
    @State private var showScan = false

    private var focus: [Nutrient] {
        WeekStatus.compute(entries: plates.entries, supplements: logs.taken, targets: targetsStore.current).gaps.map(\.nutrient)
    }

    var body: some View {
        TabShell(
            tabs: [
                ShellTab(id: "week", title: T("tab.week"), systemImage: "circle.grid.3x3") {
                    WeekView(onScan: { showScan = true }, onOpenShopping: { tab = "shop" })
                },
                ShellTab(id: "journey", title: T("tab.journey"), systemImage: "point.topleft.down.to.point.bottomright.curvepath") {
                    JourneyView(onScan: { showScan = true }, onOpenShopping: { tab = "shop" })
                },
                ShellTab(id: "shop", title: T("tab.shop"), systemImage: "cart") {
                    ShoppingView()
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
            ScanFlowView<PlateAnalysis, PlateResultView>(
                config: AppRecipe.scanConfig(focus: focus, supplements: targetsStore.current.supplements),
                countsAsScan: { $0.isFood },
                onClose: { showScan = false }
            ) { scan in
                PlateResultView(image: scan.image, analysis: scan.output, isDemo: scan.isDemo, onDone: scan.close, onRetake: scan.retake)
            }
        }
        .reviewPrompt(core: core, isBusy: showScan)
        .onChange(of: core.wantsImmediateScan, initial: true) { _, wants in
            guard wants else { return }
            core.wantsImmediateScan = false
            showScan = true
        }
        .onAppear {
            ScreenshotSupport.seedIfRequested(context: context, targetsStore: targetsStore, badges: badges)
            if let start = ScreenshotSupport.startTab { tab = start }
        }
    }
}
