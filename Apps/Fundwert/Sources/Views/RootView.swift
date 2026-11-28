import SwiftUI
import SwiftData
import PhotoCore

struct RootView: View {
    @Environment(CoreServices.self) private var core
    @Environment(BadgeStore.self) private var badges
    @Environment(\.modelContext) private var context
    @State private var tab = "discover"
    @State private var showScan = false
    /// Verlangter Preis am Flohmarkt-Stand für die nächste Einschätzung (0 = normale Einschätzung).
    @State private var askingPrice: Double = 0
    /// Bereich „Möbel“: eigener Dienst mit Rezept `furniture` (gleiche Abos, gleiche Gratis-Einschätzungen).
    @State private var furnitureCore: CoreServices?
    @State private var showFurniture = false
    @State private var furnitureRequest = ScanRequest()

    var body: some View {
        TabShell(
            tabs: [
                ShellTab(id: "discover", title: T("tab.discover"), systemImage: "sparkle.magnifyingglass") {
                    DiscoverView(onScan: startScan, onFlea: { tab = "flea" }, onCollection: { tab = "collection" }, onFurniture: { startFurniture() })
                },
                ShellTab(id: "collection", title: T("tab.collection"), systemImage: "building.columns") {
                    CollectionView(onScan: startScan, onFurniture: { startFurniture() })
                },
                ShellTab(id: "flea", title: T("tab.flea"), systemImage: "cart") {
                    FleaMarketView(onCheck: { price in
                        askingPrice = price
                        showScan = true
                    })
                },
                ShellTab(id: "profile", title: T("tab.profile"), systemImage: "person.crop.circle") {
                    ProfileScreen()
                }
            ],
            selection: $tab,
            scanLabel: T("scan.button"),
            onScan: startScan
        )
        .badgeCelebration(store: badges)
        .onAppear {
            if let start = ScreenshotSupport.startTab { tab = start }
            ScreenshotSupport.seedIfRequested(context: context, badges: badges)
            ScreenshotSupport.seedPieces(context: context)
        }
        .fullScreenCover(isPresented: $showScan, onDismiss: { askingPrice = 0 }) {
            ScanFlowView<AntiqueAnalysis, FindResultView>(
                config: AppRecipe.scanConfig(answers: OnboardingStore.load(), askingPrice: askingPrice),
                countsAsScan: { $0.isUsable },
                onClose: { showScan = false }
            ) { scan in
                FindResultView(
                    image: scan.image, analysis: Valuation.stabilized(scan.output), isDemo: scan.isDemo,
                    askingPrice: askingPrice,
                    onRetake: scan.retake,
                    onDone: { destination in
                        if let destination { tab = destination }
                        scan.close()
                    }
                )
            }
        }
        .fullScreenCover(isPresented: $showFurniture, onDismiss: { furnitureRequest.knownFacts = "" }) {
            if let furnitureCore {
                ScanFlowView<FurnitureAppraisal, AppraisalResultView>(
                    config: FurnitureRecipe.scanConfig(answers: OnboardingStore.load(), knownFacts: furnitureRequest.knownFacts),
                    countsAsScan: { $0.isUsable },
                    onClose: { showFurniture = false }
                ) { scan in
                    AppraisalResultView(
                        images: scan.images, analysis: scan.output, isDemo: scan.isDemo,
                        onRetake: scan.retake,
                        onDone: { saved in
                            if saved { UserDefaults.standard.set("furniture", forKey: "fundwert.collectionMode"); tab = "collection" }
                            scan.close()
                        }
                    )
                }
                .environment(furnitureCore)
                .environment(furnitureRequest)
            }
        }
        .reviewPrompt(core: core, isBusy: showScan || showFurniture)
        .onChange(of: core.wantsImmediateScan, initial: true) { _, wants in
            guard wants else { return }
            core.wantsImmediateScan = false
            if ScreenshotSupport.furnitureShot { startFurniture(); return }
            if ScreenshotSupport.fleaShot { askingPrice = 45 }
            showScan = true
        }
    }

    /// Möbel-Bereich öffnen. Ohne Gratis-Einschätzung und ohne Abo zuerst die Bezahlseite der App.
    private func startFurniture(knownFacts: String = "") {
        guard core.gate.canScan else {
            core.isPaywallPresented = true
            return
        }
        let service = FurnitureRecipe.makeCore()
        furnitureCore = service
        furnitureRequest.knownFacts = knownFacts
        Task {
            await service.purchases.refreshEntitlements()
            showFurniture = true
        }
    }

    private func startScan() {
        askingPrice = 0
        showScan = true
    }
}

/// Nur für automatische Bildschirmfotos in der CI (`-seedDemo YES -startTab collection`).
@MainActor
enum ScreenshotSupport {
    static var startTab: String? { UserDefaults.standard.string(forKey: "startTab") }
    /// `-fleaShot YES`: Demo-Ergebnis im Flohmarkt-Modus (mit Preis am Stand) zeigen.
    static var fleaShot: Bool { UserDefaults.standard.bool(forKey: "fleaShot") }
    /// `-furnitureShot YES`: Demo-Ergebnis im Bereich Möbel zeigen.
    static var furnitureShot: Bool { UserDefaults.standard.bool(forKey: "furnitureShot") }

    /// Zwei Beispiel-Möbel aus `DemoPiece.json` (erfundene Stücke, keine echten Hersteller).
    static func seedPieces(context: ModelContext) {
        guard UserDefaults.standard.bool(forKey: "seedDemo"),
              ((try? context.fetchCount(FetchDescriptor<Piece>())) ?? 0) == 0,
              let url = Bundle.main.url(forResource: "DemoPiece", withExtension: "json"),
              let data = try? Data(contentsOf: url),
              let demo = try? JSONDecoder().decode(FurnitureAppraisal.self, from: data) else { return }
        let first = Piece(analysis: demo, photo: nil, photoCount: 3)
        first.width = 160; first.height = 78; first.depth = 45
        context.insert(first)
        var chair = demo
        chair.piece.title = T("mw.seed.chair")
        let second = Piece(analysis: chair, photo: nil, photoCount: 1)
        second.decision = .refresh
        second.createdAt = Calendar.current.date(byAdding: .day, value: -4, to: .now) ?? .now
        context.insert(second)
        try? context.save()
    }

    static func seedIfRequested(context: ModelContext, badges: BadgeStore) {
        let defaults = UserDefaults.standard
        guard defaults.bool(forKey: "seedDemo"),
              ((try? context.fetchCount(FetchDescriptor<Find>())) ?? 0) == 0,
              let url = Bundle.main.url(forResource: "DemoFind", withExtension: "json"),
              let data = try? Data(contentsOf: url),
              let demo = try? JSONDecoder().decode(AntiqueAnalysis.self, from: data) else { return }
        for (index, sample) in Sample.all.enumerated() {
            var analysis = demo
            analysis.object.title = sample.title
            analysis.object.category = sample.category
            analysis.period = Period(label: sample.period, yearFrom: sample.from, yearTo: sample.to, confidence: "medium")
            analysis.value = PriceEstimate(low: sample.low, typical: sample.typical, high: sample.high, currency: demo.value.currency)
            let find = Find(analysis: analysis, photo: nil, askingPrice: sample.asking)
            find.createdAt = Calendar.current.date(byAdding: .day, value: -index * 3, to: .now) ?? .now
            find.paidPrice = sample.paid
            find.inCollection = sample.asking <= 0 || sample.paid > 0
            find.checked = Set(analysis.checklist.prefix(sample.checked).map(\.id))
            if index == 0 && defaults.bool(forKey: "shotAsk") {
                find.questions = [PieceQuestion(question: T("ask.s.clean"), answer: T("sample.answer"), date: .now)]
            }
            find.decision = sample.decision
            if sample.decision != nil { find.stage = .decided }
            context.insert(find)
        }
        try? context.save()
        let all = (try? context.fetch(FetchDescriptor<Find>())) ?? []
        Achievements.evaluate(finds: all, badges: badges)
        badges.justUnlocked = nil
    }
}

/// Beispiel-Stücke für Bildschirmfotos.
private struct Sample {
    var title: String
    var category: String
    var period: String
    var from: Int
    var to: Int
    var low: Double
    var typical: Double
    var high: Double
    var asking: Double = 0
    var paid: Double = 0
    var checked: Int = 0
    var decision: FindDecision? = nil

    static let all: [Sample] = [
        Sample(title: T("sample.1"), category: "porcelain_ceramics", period: T("sample.1.p"), from: 1880, to: 1900, low: 180, typical: 260, high: 380, checked: 3),
        Sample(title: T("sample.2"), category: "furniture", period: T("sample.2.p"), from: 1825, to: 1840, low: 220, typical: 320, high: 450, checked: 1),
        Sample(title: T("sample.3"), category: "silver_metal", period: T("sample.3.p"), from: 1900, to: 1910, low: 300, typical: 420, high: 600, checked: 4, decision: .insure),
        Sample(title: T("sample.4"), category: "clock_watch", period: T("sample.4.p"), from: 1950, to: 1960, low: 40, typical: 70, high: 110, asking: 15, paid: 15),
        Sample(title: T("sample.5"), category: "print_graphic", period: T("sample.5.p"), from: 1915, to: 1925, low: 60, typical: 110, high: 180, checked: 2),
        Sample(title: T("sample.6"), category: "toy", period: T("sample.6.p"), from: 1950, to: 1959, low: 90, typical: 150, high: 240, asking: 25, paid: 25, checked: 1),
        Sample(title: T("sample.7"), category: "glass", period: T("sample.7.p"), from: 1890, to: 1910, low: 50, typical: 80, high: 140, asking: 60)
    ]
}
