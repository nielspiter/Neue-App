import SwiftUI
import SwiftData
import PhotoCore

/// Was der Nutzer von überall starten kann (Plus oben rechts, Zeilen auf „Heute“).
enum StartAction: String, Identifiable {
    case checkOutfit, addPiece, buyCheck, series, manual, build
    var id: String { rawValue }
}

/// Vier Bereiche in der normalen iPhone-Leiste. Alles Neue beginnt am Plus oben rechts.
struct RootView: View {
    @Environment(CoreServices.self) private var core
    @Environment(BadgeStore.self) private var badges
    @Environment(\.modelContext) private var context
    @Query private var garments: [Garment]
    @AppStorage(DayChoice.occasionKey) private var occasionRaw = ""
    @AppStorage(DayChoice.weatherKey) private var weatherRaw = Weather.mild.rawValue
    @State private var tab = "today"
    @State private var showScan = false
    @State private var showSeries = false
    @State private var sheet: StartAction?
    @State private var scanMode: AppRecipe.Mode = .outfit
    /// Auswahl im Schrank; die Bilanz öffnet ihn mit „Lange nicht getragen“.
    @State private var closetFilter: ClosetView.Filter = .all
    @State private var noService = false

    private var occasion: Occasion { DayChoice.occasion(occasionRaw) }
    private var weather: Weather { Weather(rawValue: weatherRaw) ?? .mild }

    var body: some View {
        // Alle vier Zeichen als Linie: Das iPhone füllt sonst nur die, die es gefüllt gibt.
        TabView(selection: $tab) {
            TodayView(start: start, openCloset: { tab = "closet" })
                .quietTabBar()
                .undoBar()
                .tabItem { Label(T("tab.today"), systemImage: "tshirt").environment(\.symbolVariants, .none) }.tag("today")
            ClosetView(filter: $closetFilter, start: start)
                .quietTabBar()
                .undoBar()
                .tabItem { Label(T("tab.closet"), systemImage: "hanger").environment(\.symbolVariants, .none) }.tag("closet")
            BalanceView(start: start, openToday: { tab = "today" }, openResting: {
                closetFilter = .resting
                tab = "closet"
            })
                .quietTabBar()
                .undoBar()
                .tabItem { Label(T("tab.balance"), systemImage: "calendar").environment(\.symbolVariants, .none) }.tag("balance")
            ProfileView(onDeleted: { tab = "today" })
                .quietTabBar()
                .undoBar()
                .tabItem { Label(T("tab.profile"), systemImage: "person").environment(\.symbolVariants, .none) }.tag("profile")
        }
        .tint(Tone.ink)
        // An anderer Stelle weitergemacht: Das Angebot „Zurücknehmen“ hat ausgedient.
        .onChange(of: tab) { _, _ in UndoCenter.shared.clear() }
        .badgeCelebration(store: badges)
        .onAppear(perform: prepareShots)
        // Eine abgebrochene Serie macht beim nächsten Start weiter.
        .task { await SeriesWorker.shared.run(context: context, badges: badges) }
        .sheet(item: $sheet) { action in
            if action == .build { BuildOutfitView() } else { ManualGarmentView() }
        }
        .fullScreenCover(isPresented: $showSeries) { SeriesCaptureView() }
        .fullScreenCover(isPresented: $showScan) { scanFlow }
        .alert(T("service.none.title"), isPresented: $noService) {
            Button(T("common.close"), role: .cancel) {}
        } message: { Text(T("service.none.body")) }
        .reviewPrompt(core: core, isBusy: showScan)
        .onChange(of: core.wantsImmediateScan, initial: true) { _, wants in
            guard wants else { return }
            core.wantsImmediateScan = false
            start(UserDefaults.standard.string(forKey: "shotMode") == "buy" ? .buyCheck : .checkOutfit)
        }
    }

    private var scanFlow: some View {
        ScanFlowView<OutfitAnalysis, OutfitResultView>(
            config: scanConfig,
            countsAsScan: { $0.isUsable },
            onClose: { showScan = false }
        ) { scan in
            let sample = scan.isDemo && scanMode == .buy ? DemoPurchase.shown(scan.output) : DemoSeveral.shown(scan.output, image: scan.image, isDemo: scan.isDemo)
            OutfitResultView(
                image: sample?.image ?? scan.image, images: scan.images, analysis: sample?.analysis ?? scan.output, requestContext: scanConfig.context(),
                isDemo: scan.isDemo, mode: scanMode, occasion: occasion,
                onRetake: scan.retake,
                onDone: { next in
                    if let next { tab = next }
                    scan.close()
                }
            )
        }
    }

    private var scanConfig: ScanFlowConfig {
        AppRecipe.scanConfig(
            mode: scanMode, answers: OnboardingStore.load(), occasion: occasion, weather: weather,
            wardrobe: WardrobeContext.order(garments.map {
                .init(name: $0.name, category: $0.category, wears: $0.wearCount, since: $0.lastWorn ?? $0.addedAt)
            })
        )
    }

    /// Ist ein KI-Dienst eingerichtet (oder zeigt die Testfassung ihr Beispiel)?
    private var canCheck: Bool { AppRecipe.canCheck(core.analysis) }

    private func start(_ action: StartAction) {
        UndoCenter.shared.clear()
        // Ohne Dienst gleich sagen, dass Prüfen gerade nicht geht, statt erst nach Foto und Zustimmung.
        if [.checkOutfit, .addPiece, .buyCheck].contains(action), !canCheck {
            noService = true
            return
        }
        switch action {
        case .checkOutfit: scanMode = .outfit; showScan = true
        case .addPiece: scanMode = .piece; showScan = true
        case .buyCheck: scanMode = .buy; showScan = true
        case .series: showSeries = true
        case .manual, .build: sheet = action
        }
    }

    /// Nur für automatische Bildschirmfotos in der CI (`-seedDemo YES -startTab closet -shotOpen build`).
    private func prepareShots() {
        let defaults = UserDefaults.standard
        if let first = defaults.string(forKey: "startTab") { tab = first }
        #if DEBUG
        if defaults.bool(forKey: "seedDemo") {
            Wardrobe.seedDemo(context: context, badges: badges, wornToday: defaults.bool(forKey: "seedWorn"))
            Wardrobe.seedExtras(defaults.string(forKey: "seedExtra") ?? "", context: context, defaults: defaults)
            // Eines der drei Gratis-Fotos ist im Beispiel schon verbraucht.
            if core.gate.freeScansLeft == core.config.freeScans { core.gate.recordSuccessfulScan() }
        }
        #endif
        switch defaults.string(forKey: "shotOpen") {
        case "build": sheet = .build
        case "manual": sheet = .manual
        case "series": showSeries = true
        default: break
        }
    }
}

/// Anlass und Wetter, die „Heute“ benutzt.
enum DayChoice {
    static let occasionKey = "stilfaden.occasion"
    static let weatherKey = "stilfaden.weather"
    /// Wann das Wetter zuletzt gewählt oder bestätigt wurde (Sekunden seit 1970, 0 = nie).
    static let weatherDayKey = "stilfaden.weather.day"

    /// Älter als ein Tag oder nie gewählt: „Heute“ fragt einmal nach, statt im Januar mit „Mild“ vom Oktober zu rechnen.
    static func weatherIsOld(_ stamp: Double, now: Date = .now) -> Bool {
        stamp <= 0 || OutfitPlanner.calendarDays(from: Date(timeIntervalSince1970: stamp), to: now) > 1
    }

    static func occasion(_ raw: String) -> Occasion { Occasion(rawValue: raw) ?? AppRecipe.defaultOccasion(OnboardingStore.load()) }
}

/// Das Plus oben rechts: alles, was neu dazukommt.
struct PlusMenu<Extra: View>: View {
    let start: (StartAction) -> Void
    /// Was eine Seite darunter noch anbietet („Heute“ in der neuen Gestaltung).
    @ViewBuilder var extra: () -> Extra

    var body: some View {
        Menu {
            Section {
                Button { start(.checkOutfit) } label: { Label(T("add.check"), systemImage: "camera") }
                Button { start(.buyCheck) } label: { Label(T("add.buy"), systemImage: "bag") }
            }
            Section(T("add.pieces")) {
                Button { start(.addPiece) } label: { Label(T("add.photo"), systemImage: "camera.viewfinder") }
                Button { start(.series) } label: { Label(T("add.series"), systemImage: "square.stack") }
                Button { start(.manual) } label: { Label(T("add.manual"), systemImage: "square.and.pencil") }
            }
            extra()
        } label: {
            RoundSymbol(systemImage: "plus")
        }
        .accessibilityLabel(T("add.title"))
    }
}

extension PlusMenu where Extra == EmptyView {
    init(start: @escaping (StartAction) -> Void) { self.init(start: start) { EmptyView() } }
}
