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
                ShellTab(id: "home", title: T("tab.home"), systemImage: "rectangle.3.group") {
                    HomeView(onScan: { showScan = true }, onShowItems: { tab = "items" })
                },
                ShellTab(id: "items", title: T("tab.items"), systemImage: "list.bullet.rectangle") {
                    ItemsView(onScan: { showScan = true })
                },
                ShellTab(id: "replies", title: T("tab.replies"), systemImage: "bubble.left.and.bubble.right") {
                    RepliesView()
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
        .fullScreenCover(isPresented: $showScan) {
            ScanFlowView<ListingAnalysis, ResultView>(
                config: AppRecipe.scanConfig(answers: OnboardingStore.load()),
                countsAsScan: { $0.isUsable },
                rejection: { output in
                    output.isUsable ? nil : ScanRejection(title: T("result.none.title"), tip: output.note.isEmpty ? T("result.none.body") : output.note)
                },
                onClose: { showScan = false }
            ) { scan in
                ResultView(
                    images: scan.images, analysis: scan.output, isDemo: scan.isDemo,
                    onRetake: scan.retake,
                    canReanalyze: scan.canReanalyze,
                    onCorrect: scan.reanalyze,
                    onDone: { saved in
                        if saved { tab = "items" }
                        scan.close()
                    }
                )
            }
        }
        .reviewPrompt(core: core, isBusy: showScan)
        .onChange(of: core.wantsImmediateScan, initial: true) { _, wants in
            guard wants else { return }
            core.wantsImmediateScan = false
            showScan = true
        }
    }
}

/// Nur für automatische Bildschirmfotos in der CI (`-seedDemo YES -startTab items`).
@MainActor
enum ScreenshotSupport {
    static var startTab: String? { UserDefaults.standard.string(forKey: "startTab") }

    static func seedIfRequested(context: ModelContext, badges: BadgeStore) {
        let defaults = UserDefaults.standard
        guard defaults.bool(forKey: "seedDemo"),
              ((try? context.fetchCount(FetchDescriptor<SaleItem>())) ?? 0) == 0,
              let url = Bundle.main.url(forResource: "DemoListing", withExtension: "json"),
              let data = try? Data(contentsOf: url),
              let demo = try? JSONDecoder().decode(ListingAnalysis.self, from: data) else { return }
        // (Titel, Art, Preis, Stand, online auf, Tage online, Verkaufspreis)
        let samples: [(String, String, Double, SaleStage, [String], Int, Double)] = [
            ("Sony WH-1000XM4 Kopfhörer", "electronics", 140, .listed, ["ebay", "kleinanzeigen"], 3, 0),
            ("IKEA Poäng Sessel, Birke", "furniture", 45, .listed, ["kleinanzeigen"], 16, 0),
            ("Lego Technic 42115", "kids", 220, .ready, [], 0, 0),
            ("Nintendo Switch OLED", "electronics", 230, .sold, ["ebay", "kleinanzeigen", "vinted"], 2, 225),
            ("Weber Kugelgrill 57 cm", "home", 90, .done, ["kleinanzeigen"], 5, 85)
        ]
        for (index, sample) in samples.enumerated() {
            var analysis = demo
            analysis.item.title = sample.0
            analysis.item.kind = sample.1
            analysis.listings = demo.listings.map { var l = $0; l.title = sample.0; return l }
            let factor = sample.2 / max(demo.askingPrice, 1)
            analysis.price = PriceEstimate(low: demo.price.low * factor, typical: demo.price.typical * factor,
                                           high: demo.price.high * factor, currency: demo.price.currency)
            analysis.askingPrice = sample.2
            analysis.minPrice = demo.minPrice * factor
            let item = SaleItem(analysis: analysis, thumbnail: nil, photoCount: 3)
            item.createdAt = Calendar.current.date(byAdding: .day, value: -(sample.5 + index), to: .now) ?? .now
            item.stage = sample.3
            item.posted = sample.4
            if sample.3 >= .listed { item.listedAt = Calendar.current.date(byAdding: .day, value: -sample.5, to: .now) }
            if sample.3.isSold {
                item.soldPrice = sample.6
                item.soldAt = .now
                item.soldOn = sample.4.first ?? ""
            }
            if sample.3 == .sold { item.removed = ["kleinanzeigen"] }
            if sample.3 == .done { item.doneAt = .now }
            context.insert(item)
        }
        try? context.save()
        let all = (try? context.fetch(FetchDescriptor<SaleItem>())) ?? []
        Achievements.evaluate(items: all, badges: badges)
        badges.justUnlocked = nil
    }
}
