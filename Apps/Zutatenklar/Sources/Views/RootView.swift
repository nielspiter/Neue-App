import SwiftUI
import SwiftData
import PhotoCore

struct RootView: View {
    @Environment(CoreServices.self) private var core
    @Environment(BadgeStore.self) private var badges
    @Environment(\.modelContext) private var context
    @State private var tab = "check"
    @State private var showScan = false
    @State private var showCap = false
    @State private var shotCheck: Check?
    @State private var shotCard: Check?
    @State private var shotList = false
    @State private var lexiconQuery = ""

    var body: some View {
        TabShell(
            tabs: [
                ShellTab(id: "check", title: T("tab.check"), systemImage: "text.viewfinder") {
                    HomeView(onScan: startScan, onLookup: { query in
                        lexiconQuery = query
                        tab = "lexicon"
                    }, onShowShelf: { tab = "shelf" }, onShowProfile: { tab = "profile" })
                },
                ShellTab(id: "lexicon", title: T("tab.lexicon"), systemImage: "books.vertical") {
                    LexiconView(query: $lexiconQuery)
                },
                ShellTab(id: "shelf", title: T("tab.shelf"), systemImage: "square.grid.3x2") {
                    ShelfView(onScan: startScan)
                },
                ShellTab(id: "profile", title: T("tab.profile"), systemImage: "person.crop.circle") {
                    ProfileScreen()
                }
            ],
            selection: $tab,
            scanLabel: T("scan.button"),
            // Auf "Prüfen" steht schon die große Karte "Zutaten prüfen": kein doppelter Knopf.
            hidesScanButtonOn: ["check", "shelf"],
            onScan: startScan
        )
        .badgeCelebration(store: badges)
        .onAppear {
            if let start = ScreenshotSupport.startTab { tab = start }
            ScreenshotSupport.seedIfRequested(context: context, badges: badges)
            shotCheck = ScreenshotSupport.checkToOpen(context: context)
            shotCard = ScreenshotSupport.checkToOpen(context: context, key: "shotCard")
            shotList = UserDefaults.standard.bool(forKey: "shotList")
            showCap = CheckGate.shotDailyCap
        }
        .sheet(isPresented: $shotList) { ShoppingListView() }
        .sheet(isPresented: $showCap) {
            DailyCapSheet(onLexicon: { showCap = false; tab = "lexicon" }, onShelf: { showCap = false; tab = "shelf" })
                .presentationDetents([.medium])
        }
        .fullScreenCover(item: $shotCard) { check in
            // Bildschirmfoto der Teilen-Karte, genau so, wie sie als Bild verschickt wird.
            ZStack {
                Color(uiColor: .systemGroupedBackground).ignoresSafeArea()
                ShareCard(check: check, profile: DietProfile.load(), theme: AppRecipe.theme)
                    .clipShape(RoundedRectangle(cornerRadius: 16, style: .continuous))
                    .shadow(color: .black.opacity(0.12), radius: 16, y: 6)
            }
        }
        .fullScreenCover(item: $shotCheck) { check in
            NavigationStack {
                CheckDetailView(check: check)
                    .toolbar {
                        ToolbarItem(placement: .cancellationAction) { Button(T("common.close")) { shotCheck = nil } }
                    }
            }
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
            startScan()
        }
    }

    /// Faire Tagesgrenze vor der Kamera prüfen. Ohne Test und Abo sperrt der Kern die Kamera selbst (`freeScans: 0`).
    private func startScan() {
        if core.purchases.hasAccess, CheckGate.start(usedToday: CheckQuota.standard.usedToday()) == .dailyCapReached {
            showCap = true
        } else {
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
        // `-shotEmpty YES`: leere Zustände fotografieren. Der Simulator behält Daten zwischen den Bildern, darum leeren.
        if defaults.bool(forKey: "shotEmpty") {
            try? context.delete(model: Check.self)
            try? context.save()
            return
        }
        guard defaults.bool(forKey: "seedDemo"),
              ((try? context.fetchCount(FetchDescriptor<Check>())) ?? 0) == 0,
              let demo = DemoData.reading() else { return }
        // Erfundene Beispiel-Produkte: Schlüssel (Bild, -openCheck), Name, Marke, Tage zurück, Zutaten (gedruckt),
        // im Regal, gefragt, beantwortet, ganz gelesen.
        let samples: [(String, String, String, Int, [String], Bool, Bool, Bool, Bool)] = [
            ("fruchtgummi", "Waldbeer-Fruchtgummi", "Beispielmarke", 0, [], true, true, false, true),
            ("muesli", "Nuss-Müsliriegel", "Beispielmarke", 1, ["Haferflocken", "Haselnüsse", "Glukosesirup", "Honig", "Zucker"], false, false, false, false),
            ("kekse", "Haferkekse Zimt", "Beispielmarke", 2, ["Haferflocken", "Weizenmehl", "Zucker", "Palmfett", "Zimt", "Backtriebmittel: Natron", "Salz"], true, false, false, true),
            ("joghurt", "Rahmjoghurt Vanille", "Beispielmarke", 5, ["Joghurt", "Sahne", "Zucker", "Vanilleextrakt", "Aroma", "Verdickungsmittel: Pektin"], true, false, false, true),
            ("pizza", "Salami-Pizza", "Beispielmarke", 9, ["Weizenmehl", "Tomaten", "Käse", "Salami (Schweinefleisch, Speck, Salz)", "Hefe", "Olivenöl"], false, false, false, true),
            ("riegel", "Schoko-Riegel", "Beispielmarke", 14, ["Zucker", "Kakaobutter", "Vollmilchpulver", "Emulgator: Mono- und Diglyceride von Speisefettsäuren", "Lecithine (Soja)", "Aroma"], true, true, true, true),
            ("bruehe", "Gemüsebrühe", "Beispielmarke", 21, ["Salz", "Maltodextrin", "Gemüse (Karotten, Sellerie, Lauch)", "Hefeextrakt", "Sonnenblumenöl", "Kurkuma"], true, false, false, true)
        ]
        for sample in samples {
            var reading = demo
            reading.product = ProductInfo(name: sample.1, brand: sample.2, labelLanguage: "de")
            if !sample.4.isEmpty {
                reading.ingredients = sample.4.map { DemoData.guess($0) }
                reading.rawText = sample.4.joined(separator: ", ") + (sample.8 ? "" : " …")
                reading.seals = []
                reading.mayContain = []
            }
            if !sample.8 {
                reading.readable = .partial
                reading.photoTip = T("demo.partial.tip")
            }
            let check = Check(reading: reading, photo: photoData("pack-\(sample.0)"))
            check.date = Calendar.current.date(byAdding: .day, value: -sample.3, to: .now) ?? .now
            check.onShelf = sample.5
            // Einkaufsliste für das Bildschirmfoto: drei Produkte, eines schon abgehakt.
            check.onList = ["kekse", "joghurt", "riegel", "bruehe"].contains(sample.0)
            check.listDone = sample.0 == "bruehe"
            if sample.6 { check.askedMakerAt = Calendar.current.date(byAdding: .day, value: -1, to: check.date) }
            if sample.7 {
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

    /// `-openCheck pizza`: öffnet das Ergebnis eines Beispiel-Produkts direkt (Bildschirmfotos "passt nicht" usw.).
    static func checkToOpen(context: ModelContext, key argument: String = "openCheck") -> Check? {
        guard let key = UserDefaults.standard.string(forKey: argument), !key.isEmpty else { return nil }
        let names = ["fruchtgummi": "Waldbeer-Fruchtgummi", "muesli": "Nuss-Müsliriegel", "kekse": "Haferkekse Zimt",
                     "joghurt": "Rahmjoghurt Vanille", "pizza": "Salami-Pizza", "riegel": "Schoko-Riegel", "bruehe": "Gemüsebrühe"]
        guard let name = names[key] else { return nil }
        let all = (try? context.fetch(FetchDescriptor<Check>())) ?? []
        return all.first { $0.productName == name }
    }

    /// Selbst gezeichnetes Beispielbild aus `Resources/DemoPhotos` (Herkunft in LIZENZEN.md).
    static func photoData(_ name: String) -> Data? {
        guard let url = Bundle.main.url(forResource: name, withExtension: "jpg") else { return nil }
        return try? Data(contentsOf: url)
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
