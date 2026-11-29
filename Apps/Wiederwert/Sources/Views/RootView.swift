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
                ShellTab(id: "home", title: T("tab.stack"), systemImage: "square.stack.3d.up.fill") {
                    StackView(onScan: { showScan = true })
                },
                ShellTab(id: "items", title: T("tab.items"), systemImage: "hanger") {
                    ItemsView(onScan: { showScan = true })
                },
                ShellTab(id: "earnings", title: T("tab.earnings"), systemImage: "banknote") {
                    EarningsView(onScan: { showScan = true })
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
            ScanFlowView<ResaleAnalysis, ItemResultView>(
                config: AppRecipe.scanConfig(answers: OnboardingStore.load()),
                countsAsScan: { $0.isUsable },
                rejection: { output in
                    output.isUsable ? nil : ScanRejection(title: T("result.none.title"), tip: output.note.isEmpty ? T("result.none.body") : output.note)
                },
                onClose: { showScan = false }
            ) { scan in
                ItemResultView(
                    image: scan.image, analysis: scan.output, isDemo: scan.isDemo,
                    onRetake: scan.retake,
                    canReanalyze: scan.canReanalyze,
                    onCorrect: scan.reanalyze,
                    onDone: { saved in
                        if saved { tab = "home" }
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
              ((try? context.fetchCount(FetchDescriptor<ClosetItem>())) ?? 0) == 0,
              let url = Bundle.main.url(forResource: "DemoItem", withExtension: "json"),
              let data = try? Data(contentsOf: url),
              let demo = try? JSONDecoder().decode(ResaleAnalysis.self, from: data) else { return }
        let samples: [(String, String, Double, SaleStage, Double)] = [
            ("Levi's 501 Jeans", "Levi's", 28, .listed, 0),
            ("Patagonia Fleecejacke", "Patagonia", 55, .priced, 0),
            ("Adidas Samba Sneaker", "Adidas", 45, .done, 42),
            ("COS Wollmantel", "COS", 70, .done, 64),
            ("Zara Blazer", "Zara", 18, .valued, 0)
        ]
        for (index, sample) in samples.enumerated() {
            var analysis = demo
            analysis.item.title = sample.0
            analysis.item.brand = sample.1
            analysis.listing.title = sample.0
            let factor = sample.2 / max(demo.price.typical, 1)
            analysis.price = PriceEstimate(low: demo.price.low * factor, typical: sample.2, high: demo.price.high * factor, currency: demo.price.currency)
            analysis.markets = demo.markets.map {
                MarketQuote(marketplace: $0.marketplace, low: $0.low * factor, typical: $0.typical * factor, high: $0.high * factor, sellDays: $0.sellDays, note: $0.note)
            }
            let item = ClosetItem(analysis: analysis, photo: nil, strategy: .fair)
            item.createdAt = Calendar.current.date(byAdding: .day, value: -index * 2, to: .now) ?? .now
            item.stage = sample.3
            if sample.3 >= .priced { item.askingPrice = Money.roundedToFriendly(sample.2 * 1.1) }
            if sample.3 >= .listed { item.listedAt = item.createdAt }
            if sample.3 >= .priced { item.listingReadyAt = item.createdAt }
            if sample.3.isSold {
                item.soldPrice = sample.4
                item.soldAt = item.createdAt
                item.shippedAt = item.createdAt
            }
            context.insert(item)
        }
        try? context.save()
        let all = (try? context.fetch(FetchDescriptor<ClosetItem>())) ?? []
        Achievements.evaluate(items: all, badges: badges)
        badges.justUnlocked = nil
    }
}
