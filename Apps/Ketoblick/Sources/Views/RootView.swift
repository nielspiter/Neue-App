import SwiftUI
import SwiftData
import PhotoCore

/// Hauptbereich: Heute, Verlauf, Ich. Fotografieren und „Ohne Foto“ stehen fest unter der Dose.
struct RootView: View {
    /// Leeres Bild für die Auswertung einer beschriebenen Mahlzeit (der Vermittler braucht ein Bild; die KI ignoriert es).
    static let textPlaceholder = ImagePrep.placeholder(color: .white, size: CGSize(width: 64, height: 64))

    @Environment(CoreServices.self) private var core
    @Environment(PlanStore.self) private var planStore
    @Environment(BadgeStore.self) private var badges
    @Environment(\.modelContext) private var context
    @Environment(\.scenePhase) private var scenePhase
    @Query(sort: \KetoMeal.date, order: .reverse) private var meals: [KetoMeal]

    @State private var tab = "today"
    @State private var showScan = false
    @State private var showNoPhoto = false
    /// Gesetzt, wenn eine Mahlzeit mit Worten statt mit Foto ausgewertet wird.
    @State private var mealText: String?

    private var todayCarbs: Double { meals.on(.now).totals.netCarbs }

    var body: some View {
        tabs
            .badgeCelebration(store: badges)
            .fullScreenCover(isPresented: $showScan) { scanFlow }
            .reviewPrompt(core: core, isBusy: showScan || showNoPhoto)
            .onChange(of: core.wantsImmediateScan, initial: true) { _, wants in
                guard wants else { return }
                core.wantsImmediateScan = false
                scan()
            }
            .sheet(isPresented: $showNoPhoto, onDismiss: {
                // Erst nach dem Schließen des Blatts die Auswertung öffnen, sonst verschluckt SwiftUI sie.
                if mealText != nil { showScan = true }
            }) {
                NoPhotoSheet { text in
                    mealText = text
                    showNoPhoto = false
                }
            }
            .onAppear {
                ScreenshotSupport.seedIfRequested(context: context, planStore: planStore, badges: badges)
                if let start = ScreenshotSupport.startTab { tab = start }
            }
            // Ein Tag zählt erst, wenn er vorbei ist: beim Öffnen am nächsten Morgen nachsehen.
            .onChange(of: scenePhase) { _, phase in
                if phase == .active { Achievements.evaluate(context: context, badges: badges, budget: planStore.budget) }
            }
    }

    private var tabs: some View {
        TabView(selection: $tab) {
            TodayView(onScan: scan, onNoPhoto: noPhoto)
                .tint(Tone.ink)
                .tabItem { Label(T("tab.today"), systemImage: "sidebar.left") }
                .tag("today")
            WeekView(onScan: scan, onNoPhoto: noPhoto)
                .tint(Tone.ink)
                .tabItem { Label(T("tab.week"), systemImage: "rectangle.grid.1x2") }
                .tag("week")
            ProfileScreen()
                .tint(Tone.ink)
                .tabItem { Label(T("tab.profile"), systemImage: "person") }
                .tag("profile")
        }
        .tint(Tone.text)
    }

    private var scanFlow: some View {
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

    private func scan() {
        mealText = nil
        showScan = true
    }

    private func noPhoto() {
        mealText = nil
        showNoPhoto = true
    }
}
