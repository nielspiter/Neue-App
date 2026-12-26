import SwiftUI
import SwiftData
import PhotoCore

struct RootView: View {
    @Environment(CoreServices.self) private var core
    @Environment(BadgeStore.self) private var badges
    @Environment(\.modelContext) private var context
    @AppStorage(Hunger.storageKey) private var hungerRaw = Hunger.normal.rawValue
    @State private var tab = "table"
    @State private var showScan = false
    @Query(sort: \Visit.date, order: .reverse) private var visits: [Visit]

    var body: some View {
        TabShell(
            tabs: [
                ShellTab(id: "table", title: T("tab.table"), systemImage: "fork.knife") {
                    TableView(onScan: { showScan = true }, onShowProfile: { tab = "profile" })
                },
                ShellTab(id: "places", title: T("tab.places"), systemImage: "mappin.and.ellipse") {
                    PlacesView(onScan: { showScan = true })
                },
                ShellTab(id: "record", title: T("tab.record"), systemImage: "chart.bar") {
                    RecordView(onScan: { showScan = true })
                },
                ShellTab(id: "profile", title: T("tab.profile"), systemImage: "person") {
                    ProfileScreen()
                }
            ],
            selection: $tab,
            scanLabel: T("scan.button"),
            // Kein schwebender Kamera-Knopf: „Am Tisch“ führt groß zur Kamera, die leeren Seiten haben einen eigenen Knopf.
            hidesScanButtonOn: ["table", "places", "record", "profile"],
            reservesBarInStacks: true,
            onScan: { showScan = true }
        )
        .badgeCelebration(store: badges)
        .onAppear {
            ScreenshotSupport.seedIfRequested(context: context, badges: badges)
            if let start = ScreenshotSupport.startTab { tab = start }
        }
        .fullScreenCover(isPresented: $showScan) {
            ScanFlowView<MenuAnalysis, MenuResultView>(
                config: AppRecipe.scanConfig(answers: OnboardingStore.load(), hunger: Hunger(rawValue: hungerRaw) ?? .normal,
                                            taste: TasteMemory.context(visits: Array(visits.prefix(40)))),
                countsAsScan: { $0.isUsable },
                onClose: { showScan = false }
            ) { scan in
                MenuResultView(
                    image: ScreenshotSupport.sampleMenu ?? scan.image, analysis: scan.output.cleaned.respecting(DinerProfile(answers: OnboardingStore.load())), isDemo: scan.isDemo,
                    onRetake: scan.retake,
                    onDone: { picked in
                        if picked { tab = "places" }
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

/// Nur für automatische Bildschirmfotos in der CI (`-seedDemo YES -startTab places`).
@MainActor
enum ScreenshotSupport {
    static var startTab: String? { UserDefaults.standard.string(forKey: "startTab") }

    /// Selbst erzeugtes Beispielfoto der Karte „Trattoria da Lucia“ (Resources/Samples/LIZENZEN.md),
    /// nur bei automatischen Bildschirmfotos statt des einfarbigen Platzhalters.
    static var sampleMenu: UIImage? {
        guard UserDefaults.standard.bool(forKey: "shotScan") else { return nil }
        return Bundle.main.url(forResource: "menu-1", withExtension: "jpg").flatMap { UIImage(contentsOfFile: $0.path) }
    }

    private static var sampleThumbnail: Data? {
        Bundle.main.url(forResource: "menu-1", withExtension: "jpg")
            .flatMap { UIImage(contentsOfFile: $0.path) }
            .flatMap { ImagePrep.thumbnailJPEG($0) }
    }

    /// Profil der Beispielperson (nur Bildschirmfotos).
    static let person = DinerProfile(goal: .lighter, restrictions: [.nuts], dislikes: [T("demo.mushrooms")])

    /// Vor der ersten Ansicht: Das Profil der Beispielperson ersetzt das eigene (`-seedDemo YES`).
    static func seedProfileIfRequested() {
        guard UserDefaults.standard.bool(forKey: "seedDemo") else { return }
        var answers = OnboardingStore.load()
        person.apply(to: &answers)
        OnboardingStore.save(answers)
    }

    /// `-seedDemo YES` ersetzt den Bestand durch die Beispielbesuche; `-seedBefore YES` lässt den heutigen weg
    /// (Hauptseite vor dem Essen). Ohne `-seedDemo` bleibt alles, wie es ist.
    static func seedIfRequested(context: ModelContext, badges: BadgeStore) {
        let defaults = UserDefaults.standard
        guard defaults.bool(forKey: "seedDemo"), let data = DemoMenu.data,
              let trattoria = try? JSONDecoder().decode(MenuAnalysis.self, from: data).cleaned else { return }
        try? context.deleteEach(Visit.self)
        badges.reset()
        for sample in samples(trattoria: trattoria) where !(defaults.bool(forKey: "seedBefore") && sample.daysAgo == 0) {
            let isTrattoria = sample.analysis.restaurant.name == trattoria.restaurant.name
            // Nur die Besuche der Trattoria passen zum Beispielbild der Karte.
            let visit = Visit(analysis: sample.analysis, goal: person.goal, photo: isTrattoria ? sampleThumbnail : nil,
                              askedAllergies: isTrattoria ? DemoMenu.askedAllergies : nil)
            visit.date = Calendar.current.date(byAdding: .day, value: -sample.daysAgo, to: CoreClock.now) ?? CoreClock.now
            if let rank = sample.rank, let dish = sample.analysis.top.first(where: { $0.rank == rank }) { visit.choose(dish) }
            visit.tasteRaw = sample.liked ? "liked" : ""
            visit.usedWaiterCard = sample.daysAgo == 0
            context.insert(visit)
        }
        try? context.save()
        Achievements.evaluate(context: context, badges: badges)
        badges.justUnlocked = nil
    }

    struct Sample {
        let analysis: MenuAnalysis
        let daysAgo: Int
        let rank: Int?
        var liked = false
    }

    /// Erfundene Restaurants, jedes mit eigenen Gerichten.
    static func samples(trattoria: MenuAnalysis) -> [Sample] {
        [
            Sample(analysis: trattoria, daysAgo: 0, rank: 1),
            Sample(analysis: menu("Levante Küche", "demo.cuisine.levant", [("demo.falafel", "Falafel with rice", 13.5, 82, 480, 640)]), daysAgo: 3, rank: 1, liked: true),
            Sample(analysis: menu("Café am Markt", "demo.cuisine.cafe", [("demo.chicken", "Chicken & avocado", 14.9, 88, 440, 580)]), daysAgo: 7, rank: 1),
            Sample(analysis: trattoria, daysAgo: 20, rank: 3, liked: true),
            Sample(analysis: menu("Saigon Kitchen", "demo.cuisine.vietnamese", [("demo.friedrice", "Cơm chiên trứng", 11.9, 61, 720, 950)]), daysAgo: 27, rank: 1),
            Sample(analysis: menu("Burger Werk", "demo.cuisine.burger", [
                ("demo.chickenburger", "Chicken Burger", 12.9, 72, 560, 740), ("demo.veggieburger", "Veggie Burger", 11.9, 66, 540, 720)
            ]), daysAgo: 34, rank: nil)
        ]
    }

    private static func menu(_ name: String, _ cuisine: String,
                             _ dishes: [(key: String, original: String, price: Double, fit: Int, low: Int, high: Int)]) -> MenuAnalysis {
        let top = dishes.enumerated().map { index, item in
            TopDish(rank: index + 1, dish: T(item.key), originalName: item.original, price: item.price, fitScore: item.fit, why: "", tags: [],
                    kcalLow: item.low, kcalHigh: item.high, protein: "medium", orderTips: [], orderPhrase: "", orderPhraseTranslation: "",
                    watchOut: [], shortName: T(item.key))
        }
        return MenuAnalysis(isMenu: true, restaurant: RestaurantInfo(name: name, cuisine: T(cuisine), menuLanguage: "de"), currency: "EUR",
                            top: top, avoid: [], allergenNote: "", tip: "", dishesRead: dishes.map { $0.original })
    }
}
