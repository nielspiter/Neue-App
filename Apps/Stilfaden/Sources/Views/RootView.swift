import SwiftUI
import SwiftData
import PhotoCore

struct RootView: View {
    @Environment(CoreServices.self) private var core
    @Environment(BadgeStore.self) private var badges
    @Environment(\.modelContext) private var context
    @Query private var garments: [Garment]
    @State private var tab = "today"
    @State private var showScan = false
    @State private var scanMode: AppRecipe.Mode = .outfit
    @AppStorage("stilfaden.occasion") private var occasionRaw = ""
    @AppStorage("stilfaden.weather") private var weatherRaw = Weather.mild.rawValue

    private var occasion: Occasion { Occasion(rawValue: occasionRaw) ?? AppRecipe.defaultOccasion(OnboardingStore.load()) }
    private var weather: Weather { Weather(rawValue: weatherRaw) ?? .mild }

    var body: some View {
        TabShell(
            tabs: [
                ShellTab(id: "today", title: T("tab.today"), systemImage: "sun.horizon") {
                    TodayView(onCheckOutfit: { open(.outfit) }, onAddPiece: { open(.piece) }, onOpenCloset: { tab = "closet" },
                              onBuyCheck: { open(.buy) })
                },
                ShellTab(id: "closet", title: T("tab.closet"), systemImage: "square.grid.2x2") {
                    ClosetView(onAddPiece: { open(.piece) })
                },
                ShellTab(id: "balance", title: T("tab.balance"), systemImage: "chart.bar.xaxis") {
                    BalanceView(onCheckOutfit: { open(.outfit) }, onAddPiece: { open(.piece) }, onGo: { tab = $0 })
                },
                ShellTab(id: "profile", title: T("tab.profile"), systemImage: "person.crop.circle") {
                    ProfileScreen()
                }
            ],
            selection: $tab,
            scanLabel: T("scan.title"),
            onScan: { open(.outfit) }
        )
        .badgeCelebration(store: badges)
        .onAppear { seedForScreenshots() }
        .fullScreenCover(isPresented: $showScan) {
            ScanFlowView<OutfitAnalysis, OutfitResultView>(
                config: scanConfig,
                countsAsScan: { $0.isUsable },
                onClose: { showScan = false }
            ) { scan in
                OutfitResultView(
                    image: scan.image, images: scan.images, analysis: scan.output, requestContext: scanConfig.context(), isDemo: scan.isDemo,
                    isPiece: scanMode != .outfit, occasion: occasion,
                    onRetake: scan.retake,
                    isBuy: scanMode == .buy,
                    onDone: { tabAfter in
                        if let tabAfter { tab = tabAfter }
                        scan.close()
                    }
                )
            }
        }
        .reviewPrompt(core: core, isBusy: showScan)
        .onChange(of: core.wantsImmediateScan, initial: true) { _, wants in
            guard wants else { return }
            core.wantsImmediateScan = false
            open(.outfit)
        }
    }

    private var scanConfig: ScanFlowConfig {
        AppRecipe.scanConfig(
            mode: scanMode, answers: OnboardingStore.load(), occasion: occasion, weather: weather,
            wardrobe: garments.sorted { $0.wearCount > $1.wearCount }.map(\.name)
        )
    }

    private func open(_ mode: AppRecipe.Mode) {
        scanMode = mode
        showScan = true
    }

    /// Nur für automatische Bildschirmfotos in der CI (`-seedDemo YES -startTab closet`).
    private func seedForScreenshots() {
        let defaults = UserDefaults.standard
        if let start = defaults.string(forKey: "startTab") { tab = start }
        guard defaults.bool(forKey: "seedDemo") else { return }
        Wardrobe.seedDemo(context: context, badges: badges)
    }
}
