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
    @State private var showQuick = false
    /// „Ohne Foto“ an der Kamera: Das Eingabe-Blatt öffnet sich, sobald die Kamera zu ist.
    @State private var quickAfterScan = false

    private var focus: [Nutrient] {
        WeekStatus.compute(entries: plates.entries, supplements: logs.taken, targets: targetsStore.current).gaps.map(\.nutrient)
    }

    private var scanConfig: ScanFlowConfig {
        var config = AppRecipe.scanConfig(focus: focus, supplements: targetsStore.current.supplements)
        config.alternateEntry = AlternateEntry(title: T("quick.title")) {
            quickAfterScan = true
            showScan = false
        }
        return config
    }

    /// Erst die Zustimmung, dann Kamera und Auswertung des Kerns.
    @ViewBuilder
    private var scan: some View {
        if PlateConsent.isNeeded(core) {
            PlateConsent(onAgree: { withAnimation { core.giveAIConsent() } }, onDecline: { showScan = false })
        } else {
            ScanFlowView<PlateAnalysis, PlateResultView>(
                config: scanConfig,
                countsAsScan: { $0.isFood },
                onClose: { showScan = false }
            ) { scan in
                PlateResultView(image: scan.image, analysis: scan.output, isDemo: scan.isDemo,
                                focusSquare: scan.focusSquare, onDone: scan.close, onRetake: scan.retake)
            }
        }
    }

    var body: some View {
        TabShell(
            tabs: [
                ShellTab(id: "week", title: T("tab.week"), systemImage: "chart.pie") {
                    WeekView(onScan: { showScan = true }, onOpenShopping: { tab = "shop" })
                },
                ShellTab(id: "journey", title: T("tab.journey"), systemImage: "circle.grid.2x2") {
                    JourneyView(onScan: { showScan = true }, onOpenShopping: { tab = "shop" })
                },
                ShellTab(id: "shop", title: T("tab.shop"), systemImage: "bag") {
                    ShoppingView()
                },
                ShellTab(id: "profile", title: T("tab.profile"), systemImage: "person") {
                    ProfileScreen()
                }
            ],
            selection: $tab,
            scanLabel: T("next.scan"),
            // Fotografieren steht groß auf der Woche; ein zweiter schwebender Knopf wäre doppelt.
            hidesScanButtonOn: ["week", "journey", "shop", "profile"],
            reservesBarInStacks: true,
            onScan: { showScan = true }
        )
        .badgeCelebration(store: badges)
        .fullScreenCover(isPresented: $showScan, onDismiss: {
            guard quickAfterScan else { return }
            quickAfterScan = false
            showQuick = true
        }) {
            scan
        }
        .sheet(isPresented: $showQuick) { QuickEntryView() }
        .reviewPrompt(core: core, isBusy: showScan || showQuick)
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
