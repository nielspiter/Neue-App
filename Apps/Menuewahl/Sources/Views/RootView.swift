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
                    TableView(onScan: { showScan = true }, onShowPlaces: { tab = "places" })
                },
                ShellTab(id: "places", title: T("tab.places"), systemImage: "mappin.and.ellipse") {
                    PlacesView(onScan: { showScan = true })
                },
                ShellTab(id: "record", title: T("tab.record"), systemImage: "chart.bar.xaxis") {
                    RecordView(onScan: { showScan = true })
                },
                ShellTab(id: "profile", title: T("tab.profile"), systemImage: "person.crop.circle") {
                    ProfileScreen()
                }
            ],
            selection: $tab,
            scanLabel: T("scan.button"),
            hidesScanButtonOn: ["table"],
            onScan: { showScan = true }
        )
        .badgeCelebration(store: badges)
        .onAppear {
            if let start = ScreenshotSupport.startTab { tab = start }
            ScreenshotSupport.seedIfRequested(context: context, badges: badges)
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

    static func seedIfRequested(context: ModelContext, badges: BadgeStore) {
        let defaults = UserDefaults.standard
        guard defaults.bool(forKey: "seedDemo"),
              ((try? context.fetchCount(FetchDescriptor<Visit>())) ?? 0) == 0,
              let url = Bundle.main.url(forResource: "DemoMenu", withExtension: "json"),
              let data = try? Data(contentsOf: url),
              let demo = try? JSONDecoder().decode(MenuAnalysis.self, from: data).cleaned else { return }
        // Erfundene Beispiel-Restaurants: Name, Küche, Sprache, Tage zurück, gewählter Rang, Passung.
        let samples: [(String, String, String, Int, Int?, Int, Bool)] = [
            ("Trattoria da Lucia", "Italienisch", "it", 1, 1, 91, true),
            ("Saigon Kitchen", "Vietnamesisch", "de", 4, 1, 88, false),
            ("Brauhaus am Markt", "Deutsch", "de", 8, 2, 74, false),
            ("Trattoria da Lucia", "Italienisch", "it", 15, 2, 84, false),
            ("Taverna Mykonos", "Griechisch", "de", 22, 3, 68, false),
            ("Burger Werk", "Burger", "de", 29, nil, 0, false)
        ]
        let goal = DinerProfile(answers: OnboardingStore.load()).goal
        for sample in samples {
            var analysis = demo
            analysis.restaurant = RestaurantInfo(name: sample.0, cuisine: sample.1, menuLanguage: sample.2)
            // Nur die Besuche der Trattoria passen zum Beispielfoto der Karte.
            let visit = Visit(analysis: analysis, goal: goal, photo: sample.0 == demo.restaurant.name ? sampleThumbnail : nil)
            visit.date = Calendar.current.date(byAdding: .day, value: -sample.3, to: .now) ?? .now
            if let rank = sample.4, let dish = analysis.top.first(where: { $0.rank == rank }) {
                visit.choose(dish)
                visit.chosenFit = sample.5
            }
            visit.usedWaiterCard = sample.6
            context.insert(visit)
        }
        try? context.save()
        Achievements.evaluate(context: context, badges: badges)
        badges.justUnlocked = nil
    }
}
