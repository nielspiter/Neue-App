import SwiftUI
import SwiftData
import PhotoCore

struct RootView: View {
    @Environment(CoreServices.self) private var core
    @Environment(BadgeStore.self) private var badges
    @Environment(\.modelContext) private var context
    @State private var tab = "check"
    @State private var showScan = false
    @State private var shotCheck: Check?
    @State private var shotCard: Check?
    @State private var shotList = false
    @State private var lexiconQuery = ""
    /// Angefangene Prüfung, deren Rest als Nächstes fotografiert wird.
    @State private var restOf: Check?
    /// Sprache gewechselt (Profil → Sprache): Menüleiste und alle Reiter neu zeichnen, der gewählte Reiter bleibt.
    @AppStorage(AppLanguageChoice.defaultsKey) private var language = ""

    var body: some View {
        TabShell(
            tabs: [
                // Reihenfolge nach dem Leitbild (LEITBILD.md F1/F7): Prüfen mit Kamera zuerst, Verlauf als zweiter Reiter.
                ShellTab(id: "check", title: T("tab.home"), systemImage: "house") {
                    HomeView(onScan: startScan, onRest: photographRest,
                             onShowShelf: { tab = "shelf" }, onShowProfile: { tab = "profile" })
                },
                ShellTab(id: "shelf", title: T("tab.shelf"), systemImage: "clock.arrow.circlepath") {
                    ShelfView(onScan: startScan, onRest: photographRest)
                },
                ShellTab(id: "lexicon", title: T("tab.lexicon"), systemImage: "books.vertical") {
                    LexiconView(query: $lexiconQuery)
                },
                ShellTab(id: "profile", title: T("tab.profile"), systemImage: "person.crop.circle") {
                    ProfileScreen()
                }
            ],
            selection: $tab,
            scanLabel: T("scan.button"),
            // Die Kamera ist der große Knopf auf „Start“. In der Leiste stehen nur die vier Bereiche.
            hidesScanButtonOn: Self.tabIDs,
            onScan: startScan
        )
        .id(language)
        .badgeCelebration(store: badges)
        .onAppear {
            if let start = ScreenshotSupport.startTab { tab = start }
            ScreenshotSupport.seedIfRequested(context: context, badges: badges)
            shotCheck = ScreenshotSupport.checkToOpen(context: context)
            shotCard = ScreenshotSupport.checkToOpen(context: context, key: "shotCard")
            shotList = UserDefaults.standard.bool(forKey: "shotList")
        }
        .sheet(isPresented: $shotList) { ShoppingListView() }
        .fullScreenCover(item: $shotCard) { check in
            // Bildschirmfoto der Teilen-Karte, genau so, wie sie als Bild verschickt wird.
            ZStack {
                Color(uiColor: .systemGroupedBackground).ignoresSafeArea()
                // Die Karte bringt Rand und Hintergrund selbst mit (Grundstil „Leicht“): genau so, wie sie als Bild verschickt wird.
                ShareCard(check: check, profile: DietProfile.load(), theme: AppRecipe.theme)
            }
        }
        .fullScreenCover(item: $shotCheck) { check in
            NavigationStack {
                CheckDetailView(check: check, onRest: { _ in })
                    .toolbar {
                        ToolbarItem(placement: .cancellationAction) { Button(T("common.close")) { shotCheck = nil } }
                    }
            }
        }
        .fullScreenCover(isPresented: $showScan) {
            ScanFlowView<LabelReading, ScanResultScreen>(
                config: AppRecipe.scanConfig(),
                countsAsScan: { $0.cleaned.isUsable },
                onClose: {
                    showScan = false
                    restOf = nil
                }
            ) { scan in
                ScanResultScreen(
                    image: scan.image, reading: scan.output.cleaned, isDemo: scan.isDemo,
                    continuing: restOf,
                    onRetake: {
                        restOf = nil
                        scan.retake()
                    },
                    onRest: { check in
                        restOf = check
                        scan.retake()
                    },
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

    static let tabIDs: Set<String> = ["check", "shelf", "lexicon", "profile"]

    private func startScan() {
        restOf = nil
        showScan = true
    }

    private func photographRest(_ check: Check) {
        restOf = check
        showScan = true
    }
}

/// Nur für automatische Bildschirmfotos in der CI (`-seedDemo YES -startTab shelf`).
@MainActor
enum ScreenshotSupport {
    static var startTab: String? { UserDefaults.standard.string(forKey: "startTab") }

    static func seedIfRequested(context: ModelContext, badges: BadgeStore) {
        let defaults = UserDefaults.standard
        // Store-Bilder je Sprache (`-reseedDemo YES`): die Bildschirmfotos laufen nacheinander im selben Simulator,
        // darum die Beispiel-Produkte vorher löschen, damit sie in der Sprache dieses Bildes neu entstehen.
        if defaults.bool(forKey: "reseedDemo") {
            try? context.delete(model: Check.self)
            try? context.save()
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
            reading.product = ProductInfo(name: DemoData.name(sample.0) ?? sample.1, brand: DemoData.name("marke") ?? sample.2,
                                          labelLanguage: AppLanguageChoice.current)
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
        guard let german = names[key] else { return nil }
        let name = DemoData.name(key) ?? german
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
    /// Beispiel-Etikett in der App-Sprache (`DemoLabel.<code>.json`, für Store-Bilder je Sprache), sonst das deutsche.
    static func reading() -> LabelReading? {
        let code = AppLanguageChoice.current
        let url = (code == "de" ? nil : Bundle.main.url(forResource: "DemoLabel.\(code)", withExtension: "json"))
            ?? Bundle.main.url(forResource: "DemoLabel", withExtension: "json")
        guard let url, let data = try? Data(contentsOf: url) else { return nil }
        return (try? JSONDecoder().decode(LabelReading.self, from: data))?.cleaned
    }

    /// Name eines Beispiel-Produkts (Schlüssel wie in `ScreenshotSupport`, „marke“ für die Marke) in der App-Sprache; nil = deutsch.
    static func name(_ key: String) -> String? {
        let code = AppLanguageChoice.current
        guard code != "de", let url = Bundle.main.url(forResource: "DemoNames", withExtension: "json"),
              let data = try? Data(contentsOf: url),
              let all = try? JSONDecoder().decode([String: [String: String]].self, from: data) else { return nil }
        return all[code]?[key]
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
