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
    /// Womit das Blatt „Ohne Foto“ aufgeht.
    @State private var sheetStep = NoPhotoSheet.Step.choose
    /// Foto oder beschriebene Mahlzeit, die gerade ausgewertet wird.
    @State private var session = EntrySession()
    /// Nach dem Schließen der Auswertung „Selbst eintragen“ öffnen.
    @State private var opensManual = false

    private var todayCarbs: Double { meals.on(.now).totals.netCarbs }

    var body: some View {
        tabs
            .badgeCelebration(store: badges)
            // An anderer Stelle weitergemacht: „Rückgängig“ hat ausgedient.
            .onChange(of: tab) { _, _ in UndoCenter.shared.clear() }
            .fullScreenCover(isPresented: $showScan, onDismiss: scanClosed) { scanPage }
            .reviewPrompt(core: core, isBusy: showScan || showNoPhoto)
            .onChange(of: core.wantsImmediateScan, initial: true) { _, wants in
                guard wants else { return }
                core.wantsImmediateScan = false
                scan()
            }
            .sheet(isPresented: $showNoPhoto, onDismiss: {
                // Erst nach dem Schließen des Blatts die Auswertung öffnen, sonst verschluckt SwiftUI sie.
                if session.isDescribed { showScan = true }
            }) {
                NoPhotoSheet(step: sheetStep, draft: session.draft ?? "", problem: session.problem, canDescribe: canAnalyze) { text in
                    session.describe(text)
                    showNoPhoto = false
                }
            }
            .onAppear {
                ScreenshotSupport.seedIfRequested(context: context, planStore: planStore, badges: badges)
                if let start = ScreenshotSupport.startTab { tab = start }
                if ScreenshotSupport.showsManual { manual() }
            }
            // Ein Tag zählt erst, wenn er vorbei ist: beim Öffnen am nächsten Morgen nachsehen.
            .onChange(of: scenePhase) { _, phase in
                guard phase == .active else { return }
                DayClock.shared.refresh()
                Achievements.evaluate(context: context, badges: badges, planStore: planStore)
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

    private var canAnalyze: Bool {
        Availability.canAnalyze(hasAddress: core.analysis.proxy.isConfigured, isDemo: core.analysis.isDemo)
    }

    @ViewBuilder
    private var scanPage: some View {
        if canAnalyze || ScreenshotSupport.showsCamera {
            scanFlow
        } else {
            UnavailableView(onManual: openManual, onClose: { showScan = false })
        }
    }

    private var scanFlow: some View {
        ScanFlowView<KetoAnalysis, KetoResultView>(
            config: Recipe.scanConfig(remainingNetCarbs: (planStore.limit ?? 0) - todayCarbs, plan: planStore.plan, mealText: session.text,
                                      onStart: { session.isWaiting = true }),
            presetImages: session.isDescribed ? [Self.textPlaceholder] : [],
            countsAsScan: { $0.checked().isUsable },
            onFailure: { failure in
                // Der Kern böte hier ein neues Foto an; bei einer beschriebenen Mahlzeit geht es zurück zum Satz.
                guard session.isDescribed else { return }
                if case .analysis(let error) = failure.reason { describeAgain(error.localizedDescription) } else { describeAgain() }
            },
            onClose: { showScan = false }
        ) { scan in
            KetoResultView(image: scan.image, analysis: scan.output.checked(avoiding: OnboardingStore.load().list("avoid"), allowsSwaps: planStore.allowsSwaps),
                           eaten: meals.on(.now), limit: planStore.limit, allowsLess: planStore.allowsLess,
                           isDemo: scan.isDemo, isDescribed: session.isDescribed,
                           onDone: scan.close, onRetake: session.isDescribed ? { describeAgain() } : scan.retake, onManual: openManual,
                           onCorrect: scan.canReanalyze ? scan.reanalyze : nil, onShown: { session.isWaiting = false })
        }
        .overlay {
            if session.isWaiting, let text = session.text { EstimatingView(text: text) { describeAgain() } }
        }
    }

    private func scan() {
        session.startPhoto()
        showScan = true
    }

    private func noPhoto() {
        session.startSheet()
        sheetStep = .choose
        showNoPhoto = true
    }

    private func manual() {
        session.startSheet()
        sheetStep = .manual
        showNoPhoto = true
    }

    private func openManual() {
        opensManual = true
        showScan = false
    }

    private func describeAgain(_ problem: String? = nil) {
        session.describeAgain(problem: problem)
        showScan = false
    }

    /// Erst nach dem Schließen der Auswertung das nächste Blatt öffnen, sonst verschluckt SwiftUI es.
    private func scanClosed() {
        if opensManual {
            opensManual = false
            manual()
        } else if session.reopensSheet {
            sheetStep = .describe
            showNoPhoto = true
        }
    }
}
