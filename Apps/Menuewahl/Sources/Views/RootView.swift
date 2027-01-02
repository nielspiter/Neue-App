import SwiftUI
import SwiftData
import PhotoCore

struct RootView: View {
    @Environment(CoreServices.self) private var core
    @Environment(BadgeStore.self) private var badges
    @Environment(\.modelContext) private var context
    @AppStorage(Hunger.storageKey) private var hungerRaw = Hunger.normal.rawValue
    /// Nach einem Sprachwechsel wird alles neu gezeichnet; man bleibt auf „Ich“.
    static var tabNachSprachwechsel: String?
    @State private var tab = RootView.tabNachSprachwechsel ?? "table"
    @State private var showScan = false
    @State private var zaehler = Zaehler()
    /// Schalter in der Kamera: Die Karte hat mehr als eine Seite.
    @State private var mehrereSeiten = false
    @State private var showPDF = false
    /// Seiten aus einem PDF, mit denen der nächste Ablauf statt der Kamera beginnt.
    @State private var pdfSeiten: [UIImage] = []
    /// Besuch, den ein neues Foto derselben Karte ersetzt.
    @State private var ersetzt: Visit?
    @Query(sort: \Visit.date, order: .reverse) private var visits: [Visit]

    var body: some View {
        TabShell(
            tabs: [
                ShellTab(id: "table", title: T("tab.table"), systemImage: "fork.knife") {
                    TableView(onScan: { showScan = true }, onPDF: { showPDF = true }, onShowProfile: { tab = "profile" },
                              onShowPlaces: { tab = "places" })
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
        .tellsWhenNotSaved()
        .onAppear {
            Self.tabNachSprachwechsel = nil
            ScreenshotSupport.seedIfRequested(context: context, badges: badges)
            if let start = ScreenshotSupport.startTab { tab = start }
        }
        .fullScreenCover(isPresented: $showScan) {
            if ScanService.canScan(configured: core.analysis.proxy.isConfigured) && !ScreenshotSupport.showsScanOff { scanFlow } else { ScanUnavailableView { showScan = false } }
        }
        .onChange(of: showScan) { _, offen in
            guard offen else {
                // Auch wer ohne Auswertung schließt: Der nächste Ablauf beginnt wieder mit der Kamera.
                pdfSeiten = []
                return
            }
            zaehler = Zaehler()
            ersetzt = nil
            mehrereSeiten = false
        }
        .modifier(KartePDFWahl(istOffen: $showPDF) { pdfSeiten = $0 })
        .onChange(of: pdfSeiten.count) { _, seiten in if seiten > 0 { showScan = true } }
        .reviewPrompt(core: core, isBusy: showScan)
        .onChange(of: core.wantsImmediateScan, initial: true) { _, wants in
            guard wants else { return }
            core.wantsImmediateScan = false
            showScan = true
        }
    }

    private var scanConfig: ScanFlowConfig {
        let config = AppRecipe.scanConfig(answers: OnboardingStore.load(), hunger: Hunger(rawValue: hungerRaw) ?? .normal,
                                          taste: TasteMemory.context(visits: Array(visits.prefix(40))), isRepeat: zaehler.wiederholung,
                                          mehrereSeiten: mehrereSeiten, onMehrereSeiten: { mehrereSeiten.toggle() })
        guard !pdfSeiten.isEmpty else { return config }
        return AppRecipe.ohneFotoPruefung(config) { pdfSeiten = [] }
    }

    private var scanFlow: some View {
        ScanFlowView<MenuAnalysis, MenuResultView>(
            config: scanConfig,
            presetImages: pdfSeiten,
            // Gezählt wird nach der Prüfung am Gerät, mit der Notiz: Passt nichts, kostet die Karte nichts.
            countsWithNote: { zaehler.zaehlt($0.mitNotiz($1), profile: DinerProfile(answers: OnboardingStore.load())) },
            onClose: { showScan = false }
        ) { scan in
            MenuResultView(
                images: ScreenshotSupport.sampleMenu.map { [$0] } ?? scan.images,
                analysis: ScreenshotSupport.mitNotiz(scan.output.cleaned.mitNotiz(scan.userDescription)).respecting(DinerProfile(answers: OnboardingStore.load())), isDemo: scan.isDemo, replaces: ersetzt,
                onRetake: { visit in
                    zaehler.neuesFoto(gezaehlt: visit != nil)
                    if let visit { ersetzt = visit }
                    scan.retake()
                },
                onDone: { picked in
                    if picked { tab = "places" }
                    scan.close()
                }
            )
        }
    }
}

/// Der Dienst ist nicht erreichbar eingerichtet: ehrlich sagen, statt ein Beispiel als eigenes Ergebnis zu zeigen.
struct ScanUnavailableView: View {
    let onClose: () -> Void

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 20) {
                HStack(alignment: .top, spacing: 12) {
                    Seitentitel(titel: T("scan.off.title"), satz: T("scan.off.d"))
                    SchliessenKnopf(action: onClose)
                }
                Tischtuch()
                    .frame(height: 220)
                    .overlay { Teller(durchmesser: 150) { EmptyView() }.accessibilityHidden(true) }
                    .clipShape(RoundedRectangle(cornerRadius: 10, style: .continuous))
                Button(T("common.close"), action: onClose).buttonStyle(.primary)
            }
            .padding(.horizontal, 24)
            .padding(.vertical, 8)
        }
        .seitengrund()
    }
}

/// Nur für automatische Bildschirmfotos in der CI (`-seedDemo YES -startTab places`).
@MainActor
enum ScreenshotSupport {
    static var startTab: String? { UserDefaults.standard.string(forKey: "startTab") }
    /// `-shotScan YES -shotScanOff YES`: die Seite „Zurzeit nicht möglich“.
    static var showsScanOff: Bool { UserDefaults.standard.bool(forKey: "shotScanOff") }

    /// `-shotFreeLeft 0`: „Am Tisch“ (neue Gestaltung) so, als wären noch so viele Karten gratis. Nur die Anzeige, nur in Debug.
    static var freeLeft: Int? {
        #if DEBUG
        return UserDefaults.standard.string(forKey: "shotFreeLeft").flatMap { Int($0) }
        #else
        return nil
        #endif
    }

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
    /// `-shotProfile none` ohne Einschränkung, `-shotProfile pork` kein Schwein, `-shotProfile vegan` vegan und ohne Nüsse.
    static var person: DinerProfile {
        switch UserDefaults.standard.string(forKey: "shotProfile") {
        case "none": return DinerProfile(goal: .lighter, restrictions: [])
        case "pork": return DinerProfile(goal: .lighter, restrictions: [.pork])
        case "vegan": return DinerProfile(goal: .balanced, restrictions: [.vegan, .nuts])
        default: return DinerProfile(goal: .lighter, restrictions: [.nuts], dislikes: [T("demo.mushrooms")])
        }
    }

    /// `-shotNote Nussallergie`: das Beispiel so, als stünde das in der Notiz. Die Beispielfrage nach Nüssen bleibt nur, wenn sie dazu passt.
    static func mitNotiz(_ analysis: MenuAnalysis) -> MenuAnalysis {
        let defaults = UserDefaults.standard
        guard defaults.bool(forKey: "shotScan"), let profil = defaults.string(forKey: "shotProfile") else { return analysis }
        var copy = analysis
        copy.userNote = defaults.string(forKey: "shotNote")
        if profil == "pork" || copy.userNote != "Nussallergie" { copy.allergyQuestion = "" } else { copy.allergyQuestionNames = ["tree_nuts"] }
        return copy
    }

    /// Vor der ersten Ansicht: Das Profil der Beispielperson ersetzt das eigene (`-seedDemo YES`; bei leeren Seiten
    /// `-seedEmpty YES` nur zusammen mit `-shotProfile`).
    static func seedProfileIfRequested() {
        let defaults = UserDefaults.standard
        let isEmptyWithProfile = defaults.bool(forKey: "seedEmpty") && defaults.string(forKey: "shotProfile") != nil
        guard defaults.bool(forKey: "seedDemo") || isEmptyWithProfile else { return }
        var answers = OnboardingStore.load()
        person.apply(to: &answers)
        OnboardingStore.save(answers)
    }

    /// `-seedDemo YES` ersetzt den Bestand durch die Beispielbesuche; `-seedBefore YES` lässt den heutigen weg
    /// (Hauptseite vor dem Essen), `-shotOpen YES` lässt beim heutigen die Wahl offen. Ohne `-seedDemo` bleibt alles, wie es ist.
    static func seedIfRequested(context: ModelContext, badges: BadgeStore) {
        let defaults = UserDefaults.standard
        // `-seedEmpty YES`: leere Seiten, auch wenn vorher Beispiele da waren.
        if defaults.bool(forKey: "seedEmpty") {
            try? context.deleteEach(Visit.self)
            try? context.save()
            badges.reset()
        }
        guard defaults.bool(forKey: "seedDemo"), let data = DemoMenu.data,
              let trattoria = try? JSONDecoder().decode(MenuAnalysis.self, from: data).cleaned else { return }
        try? context.deleteEach(Visit.self)
        badges.reset()
        let isOpen = defaults.bool(forKey: "shotOpen")
        // `-shotSince 30`: nur Besuche, die mindestens so viele Tage her sind (letzte Karte ohne passendes Bild).
        let since = defaults.integer(forKey: "shotSince")
        for sample in samples(trattoria: trattoria) where !(defaults.bool(forKey: "seedBefore") && sample.daysAgo == 0) && sample.daysAgo >= since {
            let isTrattoria = sample.analysis.restaurant.name == trattoria.restaurant.name
            // Nur die Besuche der Trattoria passen zum Beispielbild der Karte.
            let visit = Visit(analysis: sample.analysis, goal: person.goal, photo: isTrattoria ? sampleThumbnail : nil,
                              askedAllergies: isTrattoria ? DemoMenu.askedAllergies : nil)
            visit.date = Calendar.current.date(byAdding: .day, value: -sample.daysAgo, to: CoreClock.now) ?? CoreClock.now
            let isUndecided = isOpen && sample.daysAgo == 0
            if !isUndecided, let rank = sample.rank, let dish = sample.analysis.top.first(where: { $0.rank == rank }) { visit.choose(dish) }
            visit.tasteRaw = sample.liked ? "liked" : ""
            visit.usedWaiterCard = sample.daysAgo == 0 && !isOpen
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
