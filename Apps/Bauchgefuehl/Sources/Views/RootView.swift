import SwiftUI
import SwiftData
import PhotoCore

struct RootView: View {
    @Environment(CoreServices.self) private var core
    @Environment(BadgeStore.self) private var badges
    @Environment(\.modelContext) private var context
    @Query private var caffeine: [CaffeineEntry]
    @State private var tab = "home"
    @State private var showScan = false
    @State private var opened: FoodCheck?

    var body: some View {
        TabShell(
            tabs: [
                ShellTab(id: "home", title: T("tab.home"), systemImage: "heart.text.square") {
                    HomeView(
                        onScan: { showScan = true },
                        onShowHistory: { tab = "history" },
                        onShowLexicon: { tab = "lexicon" },
                        onShowProfile: { tab = "profile" },
                        onOpen: { opened = $0 }
                    )
                },
                ShellTab(id: "lexicon", title: T("tab.lexicon"), systemImage: "book.closed") {
                    LexiconView(onScan: { showScan = true })
                },
                ShellTab(id: "history", title: T("tab.history"), systemImage: "clock.arrow.circlepath") {
                    HistoryView(onScan: { showScan = true }, onOpen: { opened = $0 })
                },
                ShellTab(id: "profile", title: T("tab.profile"), systemImage: "person.crop.circle") {
                    ProfileScreen()
                }
            ],
            selection: $tab,
            scanLabel: T("scan.button"),
            onScan: { showScan = true }
        )
        .badgeCelebration(store: badges)
        .onAppear {
            if let start = ScreenshotSupport.startTab { tab = start }
            ScreenshotSupport.seedIfRequested(context: context, badges: badges)
        }
        .sheet(item: $opened) { CheckDetailSheet(check: $0) }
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
        // Öffnet die Kamera direkt nach der Begrüßung (Einstieg mit Foto) und für Bildschirmfotos.
        .onChange(of: core.wantsImmediateScan, initial: true) { _, wants in
            guard wants else { return }
            core.wantsImmediateScan = false
            showScan = true
        }
    }
}
