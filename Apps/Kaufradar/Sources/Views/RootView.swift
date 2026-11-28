import SwiftUI
import SwiftData
import PhotoCore

struct RootView: View {
    @Environment(CoreServices.self) private var core
    @Environment(BadgeStore.self) private var badges
    @Environment(\.modelContext) private var context
    @State private var tab = "radar"
    @State private var showScan = false

    var body: some View {
        TabShell(
            tabs: [
                ShellTab(id: "radar", title: T("tab.radar"), systemImage: "scope") {
                    RadarHomeView(onScan: { showScan = true }, onShowList: { tab = "watch" })
                },
                ShellTab(id: "watch", title: T("tab.watch"), systemImage: "bookmark") {
                    WatchlistView(onScan: { showScan = true })
                },
                ShellTab(id: "balance", title: T("tab.balance"), systemImage: "chart.bar.xaxis") {
                    BalanceView(onScan: { showScan = true })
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
            ScanFlowView<BargainAnalysis, CheckResultView>(
                config: AppRecipe.scanConfig(answers: OnboardingStore.load()),
                countsAsScan: { $0.isUsable },
                onClose: { showScan = false }
            ) { scan in
                CheckResultView(
                    image: scan.image, analysis: scan.output, isDemo: scan.isDemo,
                    onRetake: scan.retake,
                    onDone: { saved in
                        if saved { tab = "watch" }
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

/// Nur für automatische Bildschirmfotos in der CI (`-seedDemo YES -startTab watch`).
@MainActor
enum ScreenshotSupport {
    static var startTab: String? { UserDefaults.standard.string(forKey: "startTab") }

    static func seedIfRequested(context: ModelContext, badges: BadgeStore) {
        let defaults = UserDefaults.standard
        guard defaults.bool(forKey: "seedDemo"),
              ((try? context.fetchCount(FetchDescriptor<Find>())) ?? 0) == 0,
              let url = Bundle.main.url(forResource: "DemoOffer", withExtension: "json"),
              let data = try? Data(contentsOf: url),
              let demo = try? JSONDecoder().decode(BargainAnalysis.self, from: data) else { return }
        // Titel, Marktwert (realistisch), verlangt, Stand, bezahlt, verkauft
        let samples: [(String, Double, Double, FindStatus, Double, Double)] = [
            (T("seed.1"), 115, 120, .negotiating, 0, 0),
            (T("seed.2"), 60, 35, .watching, 0, 0),
            (T("seed.3"), 140, 180, .watching, 0, 0),
            (T("seed.4"), 90, 70, .resold, 60, 95),
            (T("seed.5"), 45, 40, .kept, 30, 0),
            (T("seed.6"), 220, 200, .kept, 170, 0)
        ]
        for (index, sample) in samples.enumerated() {
            var analysis = demo
            analysis.item.title = sample.0
            let factor = sample.1 / max(demo.market.typical, 1)
            analysis.market = PriceEstimate(low: demo.market.low * factor, typical: sample.1, high: demo.market.high * factor, currency: demo.market.currency)
            analysis.resale = demo.resale.map {
                MarketQuote(marketplace: $0.marketplace, low: $0.low * factor, typical: $0.typical * factor, high: $0.high * factor, sellDays: $0.sellDays, note: $0.note)
            }
            let find = Find(analysis: analysis, photo: nil, askingPrice: sample.2,
                            offerPrice: Deal.openingOffer(asking: sample.2, market: analysis.market))
            find.createdAt = Calendar.current.date(byAdding: .day, value: -index * 3, to: .now) ?? .now
            find.status = sample.3
            if sample.3.isBought {
                find.paidPrice = sample.4
                find.boughtAt = find.createdAt
            }
            if sample.3 == .resold {
                find.soldPrice = sample.5
                find.soldAt = find.createdAt
            }
            context.insert(find)
        }
        try? context.save()
        let all = (try? context.fetch(FetchDescriptor<Find>())) ?? []
        Achievements.evaluate(finds: all, badges: badges)
        badges.justUnlocked = nil
    }
}
