import SwiftUI
import SwiftData
import PhotoCore

struct RootView: View {
    /// Leeres Bild für die Auswertung einer beschriebenen Mahlzeit (der Vermittler braucht ein Bild; die KI ignoriert es).
    static let textPlaceholder = ImagePrep.placeholder(color: .white, size: CGSize(width: 64, height: 64))

    @Environment(CoreServices.self) private var core
    @Environment(PlanStore.self) private var planStore
    @Environment(BadgeStore.self) private var badges
    @Environment(\.modelContext) private var context
    @Query(sort: \KetoMeal.date, order: .reverse) private var meals: [KetoMeal]

    @State private var tab = "today"
    @State private var showScan = false
    @State private var showManual = false
    @State private var showDescribe = false
    /// Gesetzt, wenn eine Mahlzeit mit Worten statt mit Foto ausgewertet wird.
    @State private var mealText: String?

    private var todayCarbs: Double { meals.on(.now).totals.netCarbs }

    var body: some View {
        TabShell(
            tabs: [
                ShellTab(id: "today", title: T("tab.today"), systemImage: "sun.max") {
                    TodayView(onScan: { mealText = nil; showScan = true }, onManual: { showManual = true },
                              onDescribe: { showDescribe = true })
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
                config: Recipe.scanConfig(remainingNetCarbs: planStore.budget - todayCarbs, plan: planStore.plan, mealText: mealText),
                presetImages: mealText == nil ? [] : [Self.textPlaceholder],
                countsAsScan: { $0.isFood },
                onClose: { showScan = false; mealText = nil }
            ) { scan in
                KetoResultView(image: scan.image, analysis: scan.output, isDemo: scan.isDemo, isDescribed: mealText != nil,
                               onDone: scan.close, onRetake: scan.retake,
                               onCorrect: scan.canReanalyze ? scan.reanalyze : nil)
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
        .sheet(isPresented: $showDescribe, onDismiss: {
            // Erst nach dem Schließen des Blatts die Auswertung öffnen, sonst verschluckt SwiftUI sie.
            if mealText != nil { showScan = true }
        }) {
            DescribeMealSheet { text in
                mealText = text
                showDescribe = false
            }
        }
        .onAppear {
            ScreenshotSupport.seedIfRequested(context: context, planStore: planStore, badges: badges)
            if let start = ScreenshotSupport.startTab { tab = start }
        }
    }
}
