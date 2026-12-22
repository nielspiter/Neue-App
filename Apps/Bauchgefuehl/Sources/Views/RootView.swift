import SwiftUI
import SwiftData
import PhotoCore

/// Hauptbereich: vier Reiter, solange die Begleitung läuft; danach nur noch die ruhige Abschluss-Seite.
struct RootView: View {
    @AppStorage(PregnancyPhase.key) private var phaseRaw = PregnancyPhase.active.rawValue

    var body: some View {
        let phase = PregnancyPhase(rawValue: phaseRaw) ?? .active
        if phase.isClosed {
            ClosingView(phase: phase)
        } else {
            MainTabs()
        }
    }
}

struct MainTabs: View {
    @Environment(CoreServices.self) private var core
    @Environment(BadgeStore.self) private var badges
    @Environment(\.modelContext) private var context
    @Query private var caffeine: [CaffeineEntry]
    /// Bleibt beim Sprachwechsel im selben Reiter.
    private static var lastTab = "home"
    @State private var tab = MainTabs.lastTab
    @State private var showScan = false
    @State private var opened: FoodCheck?
    @State private var showsShotSheet = false

    var body: some View {
        TabShell(
            tabs: [
                ShellTab(id: "home", title: T("tab.home"), systemImage: "heart.text.square") {
                    HomeView(onScan: { showScan = true }, onOpenCheck: { opened = $0 })
                },
                ShellTab(id: "week", title: T("tab.week"), systemImage: "calendar.day.timeline.left") { WeekView() },
                ShellTab(id: "tools", title: T("tab.tools"), systemImage: "square.grid.2x2") {
                    ToolsView(onScan: { showScan = true }, onOpenCheck: { opened = $0 })
                },
                ShellTab(id: "profile", title: T("tab.profile"), systemImage: "person.crop.circle") { ProfileScreen() }
            ],
            selection: $tab,
            scanLabel: T("scan.button"),
            onScan: { showScan = true }
        )
        .badgeCelebration(store: badges)
        .onAppear {
            if let start = ScreenshotSupport.startTab { tab = start }
            ScreenshotSupport.seedIfRequested(context: context, badges: badges)
            showsShotSheet = ScreenshotSupport.sheet != nil
        }
        .onChange(of: tab) { _, new in MainTabs.lastTab = new }
        .sheet(item: $opened) { CheckDetailSheet(check: $0) }
        .sheet(isPresented: $showsShotSheet) {
            switch ScreenshotSupport.sheet {
            case "end": EndPregnancySheet()
            case "due": DueDateSheet()
            default: NavigationStack { UrgentView() }
            }
        }
        .fullScreenCover(isPresented: $showScan) {
            ScanFlowView<FoodCheckAnalysis, FoodResultView>(
                config: AppRecipe.scanConfig(caffeineToday: Caffeine.total(caffeine)),
                countsAsScan: { $0.isUsable },
                onClose: { showScan = false }
            ) { scan in
                FoodResultView(
                    images: scan.images, analysis: scan.output, isDemo: scan.isDemo,
                    onRetake: scan.retake,
                    onDone: { saved in
                        if saved { tab = "home" }
                        scan.close()
                    },
                    reanalyze: (scan.canReanalyze && !scan.isDemo) ? Optional(scan.reanalyze) : nil,
                    corrected: !scan.corrections.isEmpty
                )
            }
        }
        .reviewPrompt(core: core, isBusy: showScan)
        // Für Bildschirmfotos öffnet der Kern die Kamera direkt.
        .onChange(of: core.wantsImmediateScan, initial: true) { _, wants in
            guard wants else { return }
            core.wantsImmediateScan = false
            showScan = true
        }
    }
}
