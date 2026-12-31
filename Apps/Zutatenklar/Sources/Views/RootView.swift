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
    /// Der angefangenen Prüfung fehlt noch das Siegel: erst Liste, dann Siegel.
    @State private var wantsSeal = false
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
                    LexiconView(query: $lexiconQuery, onScan: startScan)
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
            if let word = ScreenshotSupport.lexiconWord { lexiconQuery = word }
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
            .shotScreen("karte-" + ShotScreen.product(check.productName), layer: .cover)
        }
        .fullScreenCover(item: $shotCheck) { check in
            NavigationStack {
                CheckDetailView(check: check, onScan: {}, onRest: { _ in })
                    .toolbar {
                        ZKBarItem(placement: .topBarLeading) {
                            Button { shotCheck = nil } label: { ZKRoundLabel(symbol: "xmark") }
                                .buttonStyle(.plain)
                                .accessibilityLabel(T("common.close"))
                        }
                    }
            }
        }
        .fullScreenCover(isPresented: $showScan) {
            if ScanService.canScan(configured: core.analysis.proxy.isConfigured) {
                scanFlow.shotScreen("foto", layer: .cover)
                    .onAppear {
                        let config = AppRecipe.scanConfig(rest: restOf != nil, of: restOf?.reading, seal: restOf != nil && wantsSeal)
                        ScanSpeech.say(ScanSpeech.camera(tip: config.tips.first))
                    }
            } else {
                ScanUnavailableView { showScan = false }
            }
        }
        .environment(\.photographSeal, { photographSeal($0) })
        .reviewPrompt(core: core, isBusy: showScan)
        .onChange(of: core.wantsImmediateScan, initial: true) { _, wants in
            guard wants else { return }
            core.wantsImmediateScan = false
            startScan()
        }
    }

    private var scanFlow: some View {
        ScanFlowView(
            config: AppRecipe.scanConfig(rest: restOf != nil, of: restOf?.reading, seal: restOf != nil && wantsSeal),
            countsAsScan: { $0.cleaned.isUsable },
            onClose: {
                showScan = false
                restOf = nil
            }
        ) { (scan: ScanResult<LabelReading>) in
            let reading = scan.isDemo ? ScreenshotSupport.reading(scan.output.cleaned) : scan.output.cleaned.fromPhotos(scan.images.count)
            ScanResultScreen(
                image: ScreenshotSupport.ownPhoto ?? scan.image, reading: reading, isDemo: scan.isDemo,
                continuing: restOf,
                onRetake: {
                    restOf = RestPhoto.pending(restOf, after: reading)
                    scan.retake()
                },
                onRest: { check in
                    wantsSeal = false
                    restOf = check
                    scan.retake()
                },
                onDone: { scan.close() }
            )
            .environment(\.photographSeal, { check in
                wantsSeal = true
                restOf = check
                scan.retake()
            })
        }
    }

    static let tabIDs: Set<String> = ["check", "shelf", "lexicon", "profile"]

    private func startScan() {
        restOf = nil
        wantsSeal = false
        showScan = true
    }

    private func photographSeal(_ check: Check) {
        wantsSeal = true
        restOf = check
        showScan = true
    }

    private func photographRest(_ check: Check) {
        wantsSeal = false
        restOf = check
        showScan = true
    }
}

/// Der Auswertungsdienst ist nicht eingerichtet: Das steht da, bevor jemand fotografiert. Nichts wird verschickt, nichts gezählt.
struct ScanUnavailableView: View {
    let onClose: () -> Void

    var body: some View {
        ScrollView {
            EmptyStateView(systemImage: "camera.badge.ellipsis", title: T("scan.off.title"), message: T("scan.off.d"),
                           actionTitle: T("common.close"), action: onClose)
                .padding(.top, 80)
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .background(ZKStyle.page.ignoresSafeArea())
    }
}

/// Nur für automatische Bildschirmfotos in der CI (`-seedDemo YES -startTab shelf`).
@MainActor
enum ScreenshotSupport {
    static var startTab: String? { UserDefaults.standard.string(forKey: "startTab") }

    /// `-shotLexicon Baobab`: dieses Wort ist im Lexikon schon eingetippt.
    static var lexiconWord: String? {
        #if DEBUG
        return UserDefaults.standard.string(forKey: "shotLexicon")
        #else
        return nil
        #endif
    }

    /// `-shotScan YES -shotResult none`: Auf dem Foto ist keine Zutatenliste, nur die Vorderseite einer Packung.
    private static var showsNoList: Bool {
        #if DEBUG
        let defaults = UserDefaults.standard
        return defaults.bool(forKey: "shotScan") && defaults.string(forKey: "shotResult") == "none"
        #else
        return false
        #endif
    }

    static func reading(_ sample: LabelReading) -> LabelReading {
        guard showsNoList else { return sample }
        var copy = sample
        copy.isIngredientList = false
        copy.photoTip = ""
        return copy
    }

    static var ownPhoto: UIImage? { showsNoList ? photoData("pack-muesli").flatMap { UIImage(data: $0) } : nil }

    /// Ein erfundenes Beispiel-Produkt. `days` = Tage zurück; Zutaten stehen je Sprache in `DemoIngredients.json`.
    struct Sample {
        let key: String
        let days: Int
        var kept = false
        /// Vor so vielen Tagen beim Hersteller gefragt.
        var asked: Int?
        var answered = false
        var complete = true
        var onList = false
        var done = false
    }

    static let samples = [
        Sample(key: "fruchtgummi", days: 1, kept: true, asked: 1),
        Sample(key: "muesli", days: 2, complete: false),
        Sample(key: "kekse", days: 3, kept: true, onList: true),
        Sample(key: "joghurt", days: 6, kept: true, onList: true),
        Sample(key: "pizza", days: 10),
        Sample(key: "riegel", days: 15, kept: true, asked: 14, answered: true, onList: true),
        Sample(key: "bruehe", days: 22, kept: true, onList: true, done: true)
    ]

    /// Mit Beispielen im Verlauf sind entsprechend viele Gratis-Prüfungen verbraucht; sonst gilt immer der echte Stand.
    static func freeScansLeft(_ gate: AccessGate) -> Int {
        guard UserDefaults.standard.bool(forKey: "seedDemo") else { return gate.freeScansLeft }
        return min(gate.freeScansLeft, max(1, gate.freeScans - samples.count))
    }

    /// `-seedDemo YES` ersetzt immer, was da ist: Die Bildschirmfotos laufen nacheinander im selben Simulator, und jedes Bild
    /// soll seine eigenen Beispiele in seiner Sprache zeigen.
    static func seedIfRequested(context: ModelContext, badges: BadgeStore) {
        guard UserDefaults.standard.bool(forKey: "seedDemo"), let demo = DemoData.reading() else { return }
        seed(context: context, demo: demo)
        Achievements.evaluate(context: context, badges: badges)
        badges.justUnlocked = nil
    }

    static func seed(context: ModelContext, demo: LabelReading, now: Date = .now) {
        ProfileScreen.deleteChecks(in: context)
        for sample in samples {
            var reading = demo
            if sample.key != "fruchtgummi" { reading = DemoData.reading(sample.key, complete: sample.complete) }
            reading.product = ProductInfo(name: DemoData.title(sample.key), brand: DemoData.title("marke"), labelLanguage: AppLanguageChoice.current)
            let check = Check(reading: reading, photo: photoData("pack-\(sample.key)"))
            // Die ganze Liste auf einem Foto gibt es nur auf Deutsch; sonst gilt die bisherige Ansicht.
            if sample.key == "fruchtgummi", AppLanguageChoice.current == "de" { check.labelPhoto = scanPhoto() }
            check.date = daysAgo(sample.days, now)
            check.onShelf = sample.kept
            check.onList = sample.onList
            check.listDone = sample.done
            check.askedMakerAt = sample.asked.map { daysAgo($0, now) }
            check.makerAnswered = sample.answered
            if sample.answered, let e471 = reading.ingredients.first(where: { Lexicon.shared.match($0)?.e == "E471" }) {
                check.overrides = [Rules.key(e471): Override(source: .plant, alcoholFree: true)]
            }
            context.insert(check)
        }
        try? context.save()
    }

    private static func daysAgo(_ days: Int, _ now: Date) -> Date {
        Calendar.current.date(byAdding: .day, value: -days, to: now) ?? now
    }

    /// `-openCheck pizza`: öffnet das Ergebnis eines Beispiel-Produkts direkt (Bildschirmfotos "passt nicht" usw.).
    static func checkToOpen(context: ModelContext, key argument: String = "openCheck") -> Check? {
        guard let key = UserDefaults.standard.string(forKey: argument), samples.contains(where: { $0.key == key }) else { return nil }
        let name = DemoData.title(key)
        let all = (try? context.fetch(FetchDescriptor<Check>())) ?? []
        return all.first { $0.productName == name }
    }

    /// Beispielfoto der ganzen Packungsrückseite.
    static func scanPhoto() -> Data? {
        guard let url = Bundle.main.url(forResource: "demo-scan", withExtension: "jpg") else { return nil }
        return try? Data(contentsOf: url)
    }

    /// Freigestelltes Beispielbild aus `Resources/DemoPhotos` (Herkunft in LIZENZEN.md).
    static func photoData(_ name: String) -> Data? {
        guard let url = Bundle.main.url(forResource: name, withExtension: "png") else { return nil }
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

    /// Name eines Beispiel-Produkts (Schlüssel wie in `ScreenshotSupport`, „marke“ für die Marke) in der App-Sprache.
    static func title(_ key: String) -> String {
        let names: [String: [String: String]] = table("DemoNames")
        return names[AppLanguageChoice.current]?[key] ?? names["de"]?[key] ?? key
    }

    /// Zutaten eines Beispiel-Produkts in der App-Sprache.
    static func ingredients(_ key: String) -> [String] {
        let lists: [String: [String: [String]]] = table("DemoIngredients")
        return lists[AppLanguageChoice.current]?[key] ?? lists["de"]?[key] ?? []
    }

    /// Gelesenes Etikett eines Beispiel-Produkts.
    static func reading(_ key: String, complete: Bool = true) -> LabelReading {
        let printed = ingredients(key)
        return LabelReading(isIngredientList: true, readable: complete ? .full : .partial,
                            product: ProductInfo(name: title(key), brand: title("marke"), labelLanguage: AppLanguageChoice.current),
                            rawText: printed.joined(separator: ", ") + (complete ? "" : " …"),
                            ingredients: printed.map { guess($0) }, seals: [], mayContain: [], photoTip: complete ? "" : T("demo.partial.tip"))
    }

    /// Foto der Beispiel-Zutatenliste in der App-Sprache und wo darauf „Gelatine“ steht (Anteile der Bildgröße, dazu die
    /// Neigung der Zeile in Grad, an den Bildpunkten gemessen von `tools/make_demo_photos.py`).
    static func labelPhoto(_ language: String = AppLanguageChoice.current) -> (image: UIImage, mark: CGRect, angle: Double)? {
        let marks: [String: [Double]] = table("DemoMarks")
        guard let mark = marks[language], mark.count == 5,
              let url = Bundle.main.url(forResource: "etikett-\(language)", withExtension: "jpg"),
              let data = try? Data(contentsOf: url), let image = UIImage(data: data) else { return nil }
        let place = CGRect(x: mark[0], y: mark[1], width: mark[2], height: mark[3])
        return (image: image, mark: place, angle: mark[4])
    }

    private static func table<Content: Decodable>(_ name: String) -> [String: Content] {
        guard let url = Bundle.main.url(forResource: name, withExtension: "json"), let data = try? Data(contentsOf: url) else { return [:] }
        return (try? JSONDecoder().decode([String: Content].self, from: data)) ?? [:]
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
