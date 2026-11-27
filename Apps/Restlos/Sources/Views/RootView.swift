import SwiftUI
import SwiftData
import PhotoCore

struct RootView: View {
    @Environment(CoreServices.self) private var core
    @Environment(BadgeStore.self) private var badges
    @Environment(\.modelContext) private var context
    @State private var tab = "home"
    @State private var showScan = false

    var body: some View {
        TabShell(
            tabs: [
                ShellTab(id: "home", title: T("tab.home"), systemImage: "house") {
                    HomeView(onScan: { showScan = true })
                },
                ShellTab(id: "recipes", title: T("tab.recipes"), systemImage: "book") {
                    SavedRecipesView(onScan: { showScan = true })
                },
                ShellTab(id: "progress", title: T("tab.progress"), systemImage: "leaf") {
                    ProgressScreen(onScan: { showScan = true })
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
        .onAppear { seedForScreenshots() }
        .fullScreenCover(isPresented: $showScan) {
            ScanFlowView<FridgeAnalysis, FridgeResultView>(
                config: AppRecipe.scanConfig(answers: OnboardingStore.load()),
                countsAsScan: { $0.isFoodScene && !$0.recipes.isEmpty },
                onClose: { showScan = false }
            ) { scan in
                FridgeResultView(image: scan.image, analysis: scan.output, isDemo: scan.isDemo, onRetake: scan.retake, onDone: { tabAfter in
                    if let tabAfter { tab = tabAfter }
                    scan.close()
                })
            }
        }
        .reviewPrompt(core: core, isBusy: showScan)
        .onChange(of: core.wantsImmediateScan, initial: true) { _, wants in
            guard wants else { return }
            core.wantsImmediateScan = false
            showScan = true
        }
    }

    /// Nur für automatische Bildschirmfotos in der CI (`-seedDemo YES -startTab progress`).
    private func seedForScreenshots() {
        let defaults = UserDefaults.standard
        if let start = defaults.string(forKey: "startTab") { tab = start }
        guard defaults.bool(forKey: "seedDemo"),
              ((try? context.fetchCount(FetchDescriptor<SavedRecipe>())) ?? 0) == 0,
              let url = Bundle.main.url(forResource: "DemoFridge", withExtension: "json"),
              let data = try? Data(contentsOf: url),
              let demo = try? JSONDecoder().decode(FridgeAnalysis.self, from: data) else { return }
        for (index, idea) in demo.recipes.enumerated() {
            let recipe = SavedRecipe(idea: idea, photo: nil)
            recipe.savedAt = Calendar.current.date(byAdding: .day, value: -index, to: .now) ?? .now
            if index > 0 { recipe.cookedAt = recipe.savedAt }
            context.insert(recipe)
        }
        try? context.save()
        Achievements.evaluate(context: context, badges: badges)
        badges.justUnlocked = nil
    }
}
