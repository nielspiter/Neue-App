import SwiftUI
import SwiftData
import PhotoCore

struct RootView: View {
    @Environment(CoreServices.self) private var core
    @Environment(BadgeStore.self) private var badges
    @Environment(\.modelContext) private var context
    /// Liegt in der App, damit ein Sprachwechsel im Profil nicht zum Start springt.
    @Binding var tab: String
    @State private var showScan = false
    /// Verlangter Preis am Flohmarkt-Stand für die nächste Einschätzung (0 = normale Einschätzung).
    @State private var askingPrice: Double = 0
    /// Kurzer Weg „Marke zeigen“: nur die Unterseite oder Marke fotografieren.
    @State private var markLookup = false
    /// Bereich „Möbel“: eigener Dienst mit Rezept `furniture` (gleiche Abos, gleiche Gratis-Einschätzungen).
    @State private var furnitureCore: CoreServices?
    @State private var showFurniture = false
    @State private var furnitureRequest = ScanRequest()
    /// Faire Grenze im Abo erreicht: Satz dazu (`FairUse`).
    @State private var fairUseMessage: String?
    /// Flohmarkt-Preis prüfen: Werkzeug auf Start (Leitbild: Werkzeugkasten), als eigenes Blatt.
    @State private var showFlea = false
    /// Nachlass aufteilen: eigenes Blatt, ohne KI.
    @State private var showSplit = false

    var body: some View {
        TabShell(
            tabs: [
                ShellTab(id: "discover", title: T("tab.start"), systemImage: "house") {
                    DiscoverView(onScan: startScan, onFlea: { showFlea = true }, onCollection: { tab = "collection" }, onFurniture: { startFurniture() }, onMark: startMark, onSplit: { showSplit = true })
                },
                ShellTab(id: "questions", title: T("tab.questions"), systemImage: "bubble.left.and.text.bubble.right") {
                    QuestionsView(onScan: startScan)
                },
                ShellTab(id: "collection", title: T("tab.collection"), systemImage: "building.columns") {
                    CollectionView(onScan: startScan, onFurniture: { startFurniture() }, onSplit: { showSplit = true })
                },
                ShellTab(id: "profile", title: T("tab.profile"), systemImage: "person.crop.circle") {
                    ProfileScreen()
                }
            ],
            selection: $tab,
            scanLabel: T("scan.button"),
            // Leitbild: Kamera in der Mitte der Leiste, auf allen Seiten gleich (Recipe: shell .quiet).
            labelsAllTabs: true,
            onScan: startScan
        )
        .sheet(isPresented: $showFlea) {
            FleaMarketView(onCheck: { price in
                showFlea = false
                // Erst das Blatt schließen, dann die Kamera oder den Hinweis zur Grenze zeigen (zwei Blätter gleichzeitig gehen nicht).
                DispatchQueue.main.asyncAfter(deadline: .now() + 0.45) {
                    guard allowsAI() else { return }
                    askingPrice = price
                    showScan = true
                }
            })
        }
        .sheet(isPresented: $showSplit) {
            TeilungView(onScan: {
                // Erst das Blatt schließen, dann die Kamera öffnen.
                DispatchQueue.main.asyncAfter(deadline: .now() + 0.6) { startScan() }
            })
        }
        .badgeCelebration(store: badges)
        .alert(T("fair.title"), isPresented: Binding(get: { fairUseMessage != nil }, set: { if !$0 { fairUseMessage = nil } })) {
            Button(T("fair.ok"), role: .cancel) {}
        } message: {
            Text(fairUseMessage ?? "")
        }
        .onAppear {
            if let start = ScreenshotSupport.startTab {
                if start == "flea" { showFlea = true } else if start == "split" { showSplit = true } else { tab = start }
            }
            ScreenshotSupport.resetSeedIfLanguageChanged(context: context)
            ScreenshotSupport.seedIfRequested(context: context, badges: badges)
            ScreenshotSupport.seedPieces(context: context)
            ScreenshotSupport.seedHeirs(context: context)
        }
        .fullScreenCover(isPresented: $showScan, onDismiss: { askingPrice = 0; markLookup = false }) {
            ScanFlowView<AntiqueAnalysis, FindResultView>(
                config: AppRecipe.scanConfig(answers: OnboardingStore.load(), askingPrice: askingPrice, markLookup: markLookup),
                countsAsScan: { output in
                    // Auch eine erkannte Marke ohne Wert ist ein Ergebnis und zählt.
                    let usable = output.isShowable
                    if usable { FairUse.recordIfSubscribed(core) }
                    return usable
                },
                onClose: { showScan = false }
            ) { scan in
                FindResultView(
                    image: scan.image, analysis: Valuation.stabilized(scan.output), isDemo: scan.isDemo,
                    askingPrice: askingPrice,
                    markLookup: markLookup,
                    onRetake: scan.retake,
                    onDone: { destination in
                        if destination == "flea" {
                            tab = "discover"
                            DispatchQueue.main.asyncAfter(deadline: .now() + 0.6) { showFlea = true }
                        } else if let destination { tab = destination }
                        scan.close()
                    }
                )
            }
        }
        .fullScreenCover(isPresented: $showFurniture, onDismiss: { furnitureRequest.knownFacts = "" }) {
            if let furnitureCore {
                ScanFlowView<FurnitureAppraisal, AppraisalResultView>(
                    config: FurnitureRecipe.scanConfig(answers: OnboardingStore.load(), knownFacts: furnitureRequest.knownFacts),
                    countsAsScan: { output in
                    let usable = output.isUsable
                    if usable { FairUse.recordIfSubscribed(core) }
                    return usable
                },
                    onClose: { showFurniture = false }
                ) { scan in
                    AppraisalResultView(
                        images: scan.images, analysis: scan.output, isDemo: scan.isDemo,
                        onRetake: scan.retake,
                        onDone: { saved in
                            if saved { UserDefaults.standard.set("furniture", forKey: "fundwert.collectionMode"); tab = "collection" }
                            scan.close()
                        }
                    )
                }
                .environment(furnitureCore)
                .environment(furnitureRequest)
            }
        }
        // Knöpfe und Systemteile wachsen bis zu einer Größe, bei der lange Wörter noch in eine Zeile passen.
        .dynamicTypeSize(...DynamicTypeSize.accessibility2)
        .reviewPrompt(core: core, isBusy: showScan || showFurniture || showFlea || showSplit)
        .onChange(of: core.wantsImmediateScan, initial: true) { _, wants in
            guard wants else { return }
            core.wantsImmediateScan = false
            if ScreenshotSupport.furnitureShot { startFurniture(); return }
            if ScreenshotSupport.fleaShot { askingPrice = 45 }
            showScan = true
        }
    }

    /// Möbel-Bereich öffnen. Ohne Gratis-Einschätzung und ohne Abo zuerst die Bezahlseite der App.
    private func startFurniture(knownFacts: String = "") {
        guard allowsAI() else { return }
        guard core.gate.canScan else {
            core.isPaywallPresented = true
            return
        }
        // Derselbe Dienst wie für Fundstücke (das Rezept steht in `scanConfig`), damit Abo und Gratis-Zähler überall sofort stimmen.
        // Nur für Beispiel-Ergebnisse braucht der Bereich einen eigenen, weil dort das Möbel-Beispiel drinsteckt.
        furnitureCore = core.analysis.isDemo ? FurnitureRecipe.makeCore() : core
        furnitureRequest.knownFacts = knownFacts
        showFurniture = true
    }

    /// Faire Grenze im Abo: bei Erreichen ein ruhiger Satz statt Kamera, kein Kaufhinweis.
    private func allowsAI() -> Bool {
        if let message = FairUse.blockedMessage(core) {
            fairUseMessage = message
            return false
        }
        return true
    }

    private func startScan() {
        guard allowsAI() else { return }
        askingPrice = 0
        markLookup = false
        showScan = true
    }

    private func startMark() {
        guard allowsAI() else { return }
        askingPrice = 0
        markLookup = true
        showScan = true
    }
}

/// Nur für automatische Bildschirmfotos in der CI (`-seedDemo YES -startTab collection`).
@MainActor
enum ScreenshotSupport {
    static var startTab: String? { UserDefaults.standard.string(forKey: "startTab") }
    /// `-fleaShot YES`: Demo-Ergebnis im Flohmarkt-Modus (mit Preis am Stand) zeigen.
    static var fleaShot: Bool { UserDefaults.standard.bool(forKey: "fleaShot") }
    /// `-furnitureShot YES`: Demo-Ergebnis im Bereich Möbel zeigen.
    static var furnitureShot: Bool { UserDefaults.standard.bool(forKey: "furnitureShot") }

    /// `-shotRows YES`: erste Zeile unter dem Ergebnis aufgeklappt.
    static var opensRows: Bool { UserDefaults.standard.bool(forKey: "shotRows") }

    /// Beispieldatei aus Resources/DemoPhotos.
    static func demoData(_ name: String, _ ext: String) -> Data? {
        let url = Bundle.main.url(forResource: name, withExtension: ext)
            ?? Bundle.main.url(forResource: name, withExtension: ext, subdirectory: "DemoPhotos")
        return url.flatMap { try? Data(contentsOf: $0) }
    }

    /// Zwei Beispiel-Möbel aus `DemoPiece.json` (erfundene Stücke, keine echten Hersteller).
    /// Freies Beispielfoto (gemeinfrei, Herkunft in Resources/DemoPhotos/LIZENZEN.md).
    static func demoPhoto(_ name: String) -> Data? {
        demoData(name, "jpg")
    }

    /// Nur im Foto-Modus: Der Simulator behält die Daten zwischen den Bildern. Wechselt die Sprache, werden die Beispiele
    /// gelöscht und in der neuen Sprache neu angelegt (sonst zeigen z. B. französische Bilder deutsche Stücke).
    static func resetSeedIfLanguageChanged(context: ModelContext) {
        let defaults = UserDefaults.standard
        guard defaults.bool(forKey: "seedDemo") else { return }
        let key = "fundwert.seedLanguage"
        // `-shotEmpty YES`: leerer Start; danach werden die Beispiele wieder angelegt.
        let wanted = defaults.bool(forKey: "shotEmpty") ? "" : FundLanguage.effective
        guard (defaults.string(forKey: key) ?? "-") != wanted else { return }
        try? context.delete(model: Find.self)
        try? context.delete(model: Piece.self)
        try? context.delete(model: Heir.self)
        try? context.save()
        defaults.set(wanted, forKey: key)
    }

    static func seedPieces(context: ModelContext) {
        guard UserDefaults.standard.bool(forKey: "seedDemo"), !UserDefaults.standard.bool(forKey: "shotEmpty"),
              ((try? context.fetchCount(FetchDescriptor<Piece>())) ?? 0) == 0,
              let url = FundLanguage.resource("DemoPiece", "json"),
              let data = try? Data(contentsOf: url),
              let demo = try? JSONDecoder().decode(FurnitureAppraisal.self, from: data) else { return }
        // Nur Stücke mit echtem freiem Foto (keine leeren Flächen in Bildschirmfotos).
        var chair = demo
        chair.piece.title = T("mw.seed.chair")
        let second = Piece(analysis: chair, photo: demoPhoto("demo-stuhl"), photoCount: 1)
        second.decision = .refresh
        second.createdAt = Calendar.current.date(byAdding: .day, value: -4, to: .now) ?? .now
        context.insert(second)
        try? context.save()
    }

    /// Drei erfundene Personen für das Bildschirmfoto „Aufteilen“ (`-shotSplit YES`), mit Wünschen und einer ersten Zuteilung.
    static func seedHeirs(context: ModelContext) {
        let defaults = UserDefaults.standard
        guard defaults.bool(forKey: "seedDemo"), defaults.bool(forKey: "shotSplit"),
              ((try? context.fetchCount(FetchDescriptor<Heir>())) ?? 0) == 0 else { return }
        let names = ["Anna", "Jonas", "Marie"]
        var people: [Heir] = []
        for (index, name) in names.enumerated() {
            let heir = Heir(name: name)
            heir.createdAt = Date(timeIntervalSinceReferenceDate: Double(index))
            context.insert(heir)
            people.append(heir)
        }
        let finds = (try? context.fetch(FetchDescriptor<Find>(sortBy: [SortDescriptor(\Find.createdAt, order: .reverse)]))) ?? []
        for (index, find) in finds.enumerated() where index < people.count {
            find.wishRaw = people[index].id.uuidString
            if index < 2 { find.heirRaw = people[index].id.uuidString }
        }
        try? context.save()
    }

    static func seedIfRequested(context: ModelContext, badges: BadgeStore) {
        let defaults = UserDefaults.standard
        guard defaults.bool(forKey: "seedDemo"), !defaults.bool(forKey: "shotEmpty"),
              ((try? context.fetchCount(FetchDescriptor<Find>())) ?? 0) == 0,
              let url = FundLanguage.resource("DemoFind", "json"),
              let data = try? Data(contentsOf: url),
              let demo = try? JSONDecoder().decode(AntiqueAnalysis.self, from: data) else { return }
        for (index, sample) in Sample.all.enumerated() {
            var analysis = demo
            analysis.object.title = sample.title
            analysis.damageSpots = index == 0 ? demo.damageSpots : nil
            analysis.valueByCondition = index == 0 ? demo.valueByCondition : nil
            analysis.object.category = sample.category
            // Beispiele erben sonst die Meissen-Marke der Demo; ohne Beleg keine Marke und kein Hersteller.
            analysis.object.maker = ""
            analysis.object.style = ""
            analysis.marks = []
            analysis.alternatives = []
            analysis.period = Period(label: sample.period, yearFrom: sample.from, yearTo: sample.to, confidence: "medium")
            analysis.value = PriceEstimate(low: sample.low, typical: sample.typical, high: sample.high, currency: demo.value.currency)
            let find = Find(analysis: analysis, photo: sample.photo.flatMap(demoPhoto), askingPrice: sample.asking)
            find.createdAt = Calendar.current.date(byAdding: .day, value: -index * 3, to: .now) ?? .now
            find.paidPrice = sample.paid
            find.inCollection = sample.asking <= 0 || sample.paid > 0
            find.checked = Set(analysis.checklist.prefix(sample.checked).map(\.id))
            if index == 0 && defaults.bool(forKey: "shotAsk") {
                find.questions = [PieceQuestion(question: T("ask.s.clean"), answer: T("sample.answer"), date: .now)]
            }
            // Zwei Regale, damit die Auswahl über der Sammlung auf den Bildschirmfotos zu sehen ist.
            if index < 3 { find.shelf = index == 1 ? T("sample.shelf.attic") : T("sample.shelf.living") }
            find.decision = sample.decision
            if sample.decision != nil { find.stage = .decided }
            context.insert(find)
        }
        try? context.save()
        let all = (try? context.fetch(FetchDescriptor<Find>())) ?? []
        Achievements.evaluate(finds: all, badges: badges)
        badges.justUnlocked = nil
    }
}

/// Beispiel-Stücke für Bildschirmfotos.
private struct Sample {
    var title: String
    var category: String
    var period: String
    var from: Int
    var to: Int
    var low: Double
    var typical: Double
    var high: Double
    var asking: Double = 0
    var paid: Double = 0
    var checked: Int = 0
    var decision: FindDecision? = nil
    /// Freies Beispielfoto aus Resources/DemoPhotos (nur Demo und Bildschirmfotos), siehe LIZENZEN.md dort.
    var photo: String? = nil

    /// Nur Stücke mit echtem freiem Foto (keine Farbflächen in Bildschirmfotos).
    static let all: [Sample] = [
        Sample(title: T("sample.1"), category: "porcelain_ceramics", period: T("sample.1.p"), from: 1870, to: 1900, low: 150, typical: 250, high: 400, checked: 3, photo: "demo-vase"),
        Sample(title: T("sample.2"), category: "furniture", period: T("sample.2.p"), from: 1965, to: 1980, low: 60, typical: 90, high: 150, checked: 1, photo: "demo-stuhl"),
        Sample(title: T("sample.4"), category: "clock_watch", period: T("sample.4.p"), from: 1970, to: 1990, low: 15, typical: 25, high: 40, asking: 15, paid: 15, photo: "demo-uhr")
    ]
}
