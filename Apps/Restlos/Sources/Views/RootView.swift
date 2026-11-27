import SwiftUI
import SwiftData
import PhotoCore

struct RootView: View {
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
        .fullScreenCover(isPresented: $showScan) {
            ScanFlowView<FridgeAnalysis, FridgeResultView>(
                config: AppRecipe.scanConfig(answers: OnboardingStore.load()),
                onClose: { showScan = false }
            ) { image, analysis, isDemo, close in
                FridgeResultView(image: image, analysis: analysis, isDemo: isDemo, onDone: { tabAfter in
                    if let tabAfter { tab = tabAfter }
                    close()
                })
            }
        }
    }
}
