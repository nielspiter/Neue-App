import SwiftUI
import SwiftData
import PhotoCore

struct RootView: View {
    @Environment(CoreServices.self) private var core
    @Environment(BadgeStore.self) private var badges
    @Environment(\.modelContext) private var context
    @State private var tab = "check"
    @State private var showScan = false
    @State private var lexiconQuery = ""

    var body: some View {
        TabShell(
            tabs: [
                ShellTab(id: "check", title: T("tab.check"), systemImage: "text.viewfinder") {
                    HomeView(onScan: { showScan = true }, onLookup: { query in
                        lexiconQuery = query
                        tab = "lexicon"
                    }, onShowShelf: { tab = "shelf" }, onShowProfile: { tab = "profile" })
                },
                ShellTab(id: "lexicon", title: T("tab.lexicon"), systemImage: "books.vertical") {
                    LexiconView(query: $lexiconQuery)
                },
                ShellTab(id: "shelf", title: T("tab.shelf"), systemImage: "square.grid.3x2") {
                    ShelfView(onScan: { showScan = true })
                },
                ShellTab(id: "profile", title: T("tab.profile"), systemImage: "person.crop.circle") {
                    ProfileScreen()
                }
            ],
            selection: $tab,
            scanLabel: T("scan.button"),
            // Auf "Prüfen" steht schon die große Karte "Zutaten prüfen": kein doppelter Knopf.
            hidesScanButtonOn: ["check"],
            onScan: { showScan = true }
        )
        .badgeCelebration(store: badges)
        .onAppear {
            if let start = ScreenshotSupport.startTab { tab = start }
            ScreenshotSupport.seedIfRequested(context: context, badges: badges)
        }
        .fullScreenCover(isPresented: $showScan) {
            ScanFlowView<LabelReading, ScanResultScreen>(
                config: AppRecipe.scanConfig(),
                countsAsScan: { $0.cleaned.isUsable },
                onClose: { showScan = false }
            ) { scan in
                ScanResultScreen(
                    image: scan.image, reading: scan.output.cleaned, isDemo: scan.isDemo,
                    onRetake: scan.retake,
                    onDone: { toShelf in
                        if toShelf { tab = "shelf" }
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

/// Nur für automatische Bildschirmfotos in der CI (`-seedDemo YES -startTab shelf`).
@MainActor
enum ScreenshotSupport {
    static var startTab: String? { UserDefaults.standard.string(forKey: "startTab") }

    static func seedIfRequested(context: ModelContext, badges: BadgeStore) {
        let defaults = UserDefaults.standard
        guard defaults.bool(forKey: "seedDemo"),
              ((try? context.fetchCount(FetchDescriptor<Check>())) ?? 0) == 0,
              let demo = DemoData.reading() else { return }
        // Erfundene Beispiel-Produkte: Name, Marke, Tage zurück, Zutaten (gedruckt), im Regal, gefragt, beantwortet.
        let samples: [(String, String, Int, [String], Bool, Bool, Bool)] = [
            ("Waldbeer-Fruchtgummi", "Beispielmarke", 0, [], true, true, false),
            ("Haferkekse Zimt", "Beispielmarke", 2, ["Haferflocken", "Weizenmehl", "Zucker", "Palmfett", "Zimt", "Backtriebmittel: Natron", "Salz"], true, false, false),
            ("Rahmjoghurt Vanille", "Beispielmarke", 5, ["Joghurt", "Sahne", "Zucker", "Vanilleextrakt", "Aroma", "Verdickungsmittel: Pektin"], true, false, false),
            ("Salami-Pizza", "Beispielmarke", 9, ["Weizenmehl", "Tomaten", "Käse", "Salami (Schweinefleisch, Speck, Salz)", "Hefe", "Olivenöl"], false, false, false),
            ("Schoko-Riegel", "Beispielmarke", 14, ["Zucker", "Kakaobutter", "Vollmilchpulver", "Emulgator: Mono- und Diglyceride von Speisefettsäuren", "Lecithine (Soja)", "Aroma"], true, true, true),
            ("Gemüsebrühe", "Beispielmarke", 21, ["Salz", "Maltodextrin", "Gemüse (Karotten, Sellerie, Lauch)", "Hefeextrakt", "Sonnenblumenöl", "Kurkuma"], true, false, false)
        ]
        for sample in samples {
            var reading = demo
            reading.product = ProductInfo(name: sample.0, brand: sample.1, labelLanguage: "de")
            if !sample.3.isEmpty {
                reading.ingredients = sample.3.map { DemoData.guess($0) }
                reading.rawText = sample.3.joined(separator: ", ")
                reading.seals = []
                reading.mayContain = []
            }
            let check = Check(reading: reading, photo: nil)
            check.date = Calendar.current.date(byAdding: .day, value: -sample.2, to: .now) ?? .now
            check.onShelf = sample.4
            if sample.5 { check.askedMakerAt = Calendar.current.date(byAdding: .day, value: -1, to: check.date) }
            if sample.6 {
                check.makerAnswered = true
                if let e471 = reading.ingredients.first(where: { Lexicon.shared.match($0)?.e == "E471" }) {
                    check.overrides = [Rules.key(e471): Override(source: .plant, alcoholFree: true)]
                }
            }
            context.insert(check)
        }
        try? context.save()
        Achievements.evaluate(context: context, badges: badges)
        badges.justUnlocked = nil
    }
}

/// Beispiel-Etikett für den Demo-Modus und die Bildschirmfotos.
enum DemoData {
    static func reading() -> LabelReading? {
        guard let url = Bundle.main.url(forResource: "DemoLabel", withExtension: "json"),
              let data = try? Data(contentsOf: url) else { return nil }
        return (try? JSONDecoder().decode(LabelReading.self, from: data))?.cleaned
    }

    /// Für Beispiel-Produkte: Herkunft wie die KI sie liefern würde (grob nach der Tabelle).
    static func guess(_ printed: String) -> ReadIngredient {
        var item = ReadIngredient.typed(printed)
        if let entry = Lexicon.shared.entry(forText: printed) {
            item.eNumber = entry.e
            item.source = entry.origins.count == 1 ? entry.origins[0] : .unknown
            item.sourceStated = entry.origins.count == 1
        } else {
            item.source = .plant
            item.sourceStated = true
        }
        return item
    }
}
