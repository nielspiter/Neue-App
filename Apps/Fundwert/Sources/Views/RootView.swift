import SwiftUI
import SwiftData
import PhotoCore

/// Hauptbereich: vier Reiter, die Kamera und die Blätter „Preis prüfen“ und „Unter Erben aufteilen“.
struct RootView: View {
    /// Was die Kamera gerade aufnimmt. Umgeschaltet wird mit den Wörtern unter dem Bild.
    enum Aufnahme: String { case moebel, stueck, marke }

    @Environment(CoreServices.self) private var core
    @Environment(BadgeStore.self) private var badges
    @Environment(\.modelContext) private var context
    /// Liegt in der App, damit ein Sprachwechsel im Profil nicht zum Start springt.
    @Binding var tab: String
    @State private var showScan = false
    @State private var aufnahme = Aufnahme.stueck
    /// Verlangter Preis am Flohmarkt-Stand für die nächste Einschätzung (0 = normale Einschätzung).
    @State private var askingPrice: Double = 0
    /// Am Stand: nach dem Stück auch die Marke fotografieren, bevor ausgewertet wird.
    @State private var mitMarke = false
    /// Nur für Beispiel-Ergebnisse: Dienst mit dem Möbel-Beispiel. Sonst läuft der Bereich Möbel über den Dienst der App (gleiches Abo,
    /// gleiche Gratis-Einschätzungen).
    @State private var furnitureDemo: CoreServices?
    @State private var furnitureRequest = ScanRequest()
    /// Faire Grenze im Abo erreicht: Satz dazu (`FairUse`).
    @State private var fairUseMessage: String?
    /// Preis am Stand prüfen, als eigenes Blatt.
    @State private var showFlea = false
    /// Nachlass aufteilen: eigenes Blatt, ohne KI.
    @State private var showSplit = false
    /// Nach dem Schließen des Ergebnisses folgt einmal das Angebot (`Erstangebot`).
    @State private var angebotDanach = false
    /// Schon geöffnete Seiten. Sie bleiben beim Wechsel stehen, wo man war.
    @State private var besucht: Set<String> = []
    @Environment(\.dynamicTypeSize) private var typeSize

    var body: some View {
        VStack(spacing: 0) {
            seiten
            Leiste(auswahl: $tab)
        }
        .background(Inv.paper.ignoresSafeArea())
        .ignoresSafeArea(.keyboard, edges: .bottom)
        .sheet(isPresented: $showFlea) {
            FleaMarketView(onCheck: { price in
                showFlea = false
                // Erst das Blatt schließen, dann die Kamera oder den Hinweis zur Grenze zeigen (zwei Blätter gleichzeitig gehen nicht).
                DispatchQueue.main.asyncAfter(deadline: .now() + 0.45) { oeffne(.stueck, preis: price) }
            })
        }
        .sheet(isPresented: $showSplit) {
            TeilungView(onScan: {
                // Erst das Blatt schließen, dann die Kamera öffnen.
                DispatchQueue.main.asyncAfter(deadline: .now() + 0.6) { oeffne(.stueck) }
            })
        }
        .badgeCelebration(store: badges)
        .alert(T("fair.title"), isPresented: Binding(get: { fairUseMessage != nil }, set: { if !$0 { fairUseMessage = nil } })) {
            Button(T("fair.ok"), role: .cancel) {}
        } message: {
            Text(fairUseMessage ?? "")
        }
        .fullScreenCover(isPresented: $showScan, onDismiss: scanBeendet) { kamera }
        .onAppear(perform: prepare)
        .reviewPrompt(core: core, isBusy: showScan || showFlea || showSplit)
        .onChange(of: core.wantsImmediateScan, initial: true) { _, wants in
            guard wants else { return }
            core.wantsImmediateScan = false
            if ScreenshotSupport.furnitureShot { oeffne(.moebel) } else { oeffne(.stueck, preis: ScreenshotSupport.fleaShot ? 45 : 0) }
        }
    }

    static let reiter = Leiste.reiter.map(\.id)

    /// Eigener Wechsel statt `TabView`: Dessen Systemleiste war zwar ausgeblendet, stand ab iOS 26 aber manchmal trotzdem als leere Kapsel
    /// über unserer Leiste, und ein Wechsel gleich nach dem Start blieb ohne Wirkung.
    private var seiten: some View {
        ZStack {
            ForEach(Self.reiter.filter { $0 == tab || besucht.contains($0) }, id: \.self) { id in
                let vorn = id == tab
                seite(id)
                    .opacity(vorn ? 1 : 0)
                    .allowsHitTesting(vorn)
                    .accessibilityHidden(!vorn)
                    .zIndex(vorn ? 1 : 0)
            }
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .onChange(of: tab, initial: true) { alt, neu in
            besucht.formUnion([alt, neu])
            // Die Tastatur gehört zur alten Seite.
            if alt != neu { UIApplication.shared.sendAction(#selector(UIResponder.resignFirstResponder), to: nil, from: nil, for: nil) }
        }
    }

    @ViewBuilder
    private func seite(_ id: String) -> some View {
        switch id {
        case "questions": QuestionsView(onScan: { oeffne(.stueck) })
        case "collection": CollectionView(onScan: { oeffne(.stueck) }, onFurniture: { oeffne(.moebel) }, onSplit: { showSplit = true })
        case "profile": ProfileScreen()
        default: DiscoverView(onScan: { oeffne(.stueck) }, onFlea: { showFlea = true })
        }
    }

    private func prepare() {
        // Frühere Fassungen haben ohne Adresse des KI-Dienstes Beispiele wie eigene Stücke gesichert.
        Beispiel.markiere(context: context)
        ScreenshotSupport.resetSeedIfChanged(context: context)
        ScreenshotSupport.seedIfRequested(context: context, badges: badges)
        ScreenshotSupport.seedPieces(context: context)
        ScreenshotSupport.seedHeirs(context: context)
        // Erst wenn die Beispiele liegen, die gewünschte Seite öffnen; ein Blatt erst, wenn der Start steht, sonst verschluckt iOS es.
        guard let start = ScreenshotSupport.startTab else { return }
        if Self.reiter.contains(start) { tab = start }
        guard ["flea", "split"].contains(start) else { return }
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.6) {
            if start == "flea" { showFlea = true } else { showSplit = true }
        }
    }

    // MARK: Kamera

    /// Eigene Seite zur Zustimmung vor der ersten Kamera. Wann sie kommt, entspricht dem Kern (`ScanFlowView`), der sonst seine eigene zeigte:
    /// Ohne freie Einschätzung steht die Bezahlseite davor.
    private var brauchtZustimmung: Bool {
        let defaults = UserDefaults.standard
        let foto = (defaults.bool(forKey: "shotScan") && !defaults.bool(forKey: "shotConsent")) || defaults.bool(forKey: "shotCameraPreview")
            || defaults.string(forKey: "shotCamera") == "denied"
        return !core.hasAIConsent && core.gate.canScan && !foto
    }

    /// Kamera öffnen; mit Abo gilt die faire Grenze. Ohne freie Einschätzung zeigt der Foto-Ablauf zuerst die Bezahlseite.
    private func oeffne(_ was: Aufnahme, preis: Double = 0) {
        // Erreichte Grenze im Abo: ein ruhiger Satz statt Kamera, kein Kaufhinweis.
        if let message = FairUse.blockedMessage(core) {
            fairUseMessage = message
            return
        }
        askingPrice = preis
        waehle(was)
        showScan = true
    }

    private func waehle(_ was: Aufnahme) {
        if was == .moebel, core.analysis.isDemo, furnitureDemo == nil { furnitureDemo = FurnitureRecipe.makeCore() }
        aufnahme = was
    }

    /// Umschalter unter dem Bild. Am Stand geht es um dieses eine Stück und seinen Preis: Dort wählt er nur, ob die Marke mit aufs Foto soll.
    private var modes: [CaptureFace.Mode] {
        guard askingPrice <= 0 else {
            return [
                CaptureFace.Mode(title: T("cam.one"), isOn: !mitMarke) { mitMarke = false },
                CaptureFace.Mode(title: T("cam.withMark"), isOn: mitMarke) { mitMarke = true }
            ]
        }
        return [
            CaptureFace.Mode(title: T("collection.furniture"), isOn: aufnahme == .moebel) { waehle(.moebel) },
            CaptureFace.Mode(title: T("cam.piece"), isOn: aufnahme == .stueck) { waehle(.stueck) },
            CaptureFace.Mode(title: T("cam.mark"), isOn: aufnahme == .marke) { waehle(.marke) }
        ]
    }

    private func scanBeendet() {
        askingPrice = 0
        mitMarke = false
        furnitureRequest.knownFacts = ""
        if angebotDanach {
            angebotDanach = false
            core.isPaywallPresented = true
        }
    }

    @ViewBuilder
    private var kamera: some View {
        if brauchtZustimmung {
            ZustimmungView(hinweis: aufnahme == .moebel ? T("mw.consent.note") : nil, onAgree: {
                core.giveAIConsent()
                // Nur bei Beispiel-Ergebnissen hat der Bereich Möbel einen eigenen Dienst; die Zustimmung gilt für beide.
                furnitureDemo?.giveAIConsent()
            }, onDecline: { showScan = false })
        } else {
            Group {
                switch aufnahme {
                case .moebel: moebelScan
                case .stueck: fundScan(marke: false)
                case .marke: fundScan(marke: true)
                }
            }
            // Der Kern setzt den Satz zum Datenschutz unter dem Auslöser in seiner kleinsten Schrift (11 pt). Eine Stufe größer sind es 13 pt;
            // das Ergebnis behält die Schriftgröße des iPhones.
            .dynamicTypeSize(max(typeSize, .xLarge))
        }
    }

    private func fundScan(marke: Bool) -> some View {
        ScanFlowView(
            config: AppRecipe.scanConfig(answers: OnboardingStore.load(), askingPrice: askingPrice, markLookup: marke, withMark: mitMarke, modes: modes),
            countsAsScan: { output in
                // Auch eine erkannte Marke ohne Wert ist ein Ergebnis und zählt.
                let usable = output.isShowable && !core.analysis.isDemo
                if usable { FairUse.recordIfSubscribed(core) }
                return usable
            },
            onClose: { showScan = false }
        ) { (scan: ScanResult<AntiqueAnalysis>) in
            let stand = scan.isDemo && askingPrice > 0 ? ScreenshotSupport.standbeispiel : nil
            FindResultView(
                images: stand.map { [$0.image] } ?? scan.images, analysis: stand?.analysis ?? ScreenshotSupport.ergebnis(Valuation.stabilized(scan.output), isDemo: scan.isDemo),
                isDemo: scan.isDemo,
                askingPrice: askingPrice,
                markLookup: marke,
                onRetake: scan.retake,
                onDone: { destination in
                    if Erstangebot.faellig(gesichert: destination == "collection" && !scan.isDemo, hatZugang: core.purchases.hasAccess) {
                        angebotDanach = true
                    }
                    if destination == "flea" {
                        tab = "discover"
                        DispatchQueue.main.asyncAfter(deadline: .now() + 0.6) { showFlea = true }
                    } else if let destination { tab = destination }
                    scan.close()
                }
            )
            .dynamicTypeSize(typeSize)
        }
    }

    private var moebelScan: some View {
        ScanFlowView(
            config: FurnitureRecipe.scanConfig(answers: OnboardingStore.load(), knownFacts: furnitureRequest.knownFacts, modes: modes),
            countsAsScan: { output in
                let usable = output.isUsable && !core.analysis.isDemo
                if usable { FairUse.recordIfSubscribed(core) }
                return usable
            },
            onClose: { showScan = false }
        ) { (scan: ScanResult<FurnitureAppraisal>) in
            AppraisalResultView(
                images: scan.images, analysis: Valuation.stabilized(scan.output), isDemo: scan.isDemo,
                onRetake: scan.retake,
                onDone: { saved in
                    if saved { UserDefaults.standard.set("furniture", forKey: "fundwert.collectionMode"); tab = "collection" }
                    scan.close()
                }
            )
            .dynamicTypeSize(typeSize)
        }
        .environment(core.analysis.isDemo ? furnitureDemo ?? core : core)
        .environment(furnitureRequest)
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

    /// Beispielbild (Herkunft in Resources/DemoPhotos/LIZENZEN.md).
    static func demoPhoto(_ name: String) -> Data? {
        demoData(name, "jpg")
    }

    /// Stand der Beispiele: Ändert sich an ihnen etwas, werden alte Beispiele beim nächsten Bild ersetzt.
    private static let seedVersion = "10"

    /// Nur im Foto-Modus: Der Simulator behält die Daten zwischen den Bildern. Passen Sprache, Aufteilung oder Stand nicht mehr, werden die
    /// Beispiele gelöscht und neu angelegt (sonst zeigen z. B. französische Bilder deutsche Stücke).
    static func resetSeedIfChanged(context: ModelContext) {
        let defaults = UserDefaults.standard
        guard defaults.bool(forKey: "seedDemo") else { return }
        let key = "fundwert.seedLanguage"
        // `-shotEmpty YES`: leerer Start; danach werden die Beispiele wieder angelegt.
        let wanted = defaults.bool(forKey: "shotEmpty") ? ""
            : [seedVersion, FundLanguage.effective, defaults.string(forKey: "shotSplit") ?? "", defaults.string(forKey: "shotAsk") ?? "",
               defaults.string(forKey: "shotCase") ?? ""].joined(separator: "|")
        guard (defaults.string(forKey: key) ?? "-") != wanted else { return }
        try? context.deleteEach(Find.self)
        try? context.deleteEach(Piece.self)
        try? context.deleteEach(Heir.self)
        try? context.save()
        // Sortierung, Regal und Gruppen aus früheren Bildern nicht mitnehmen.
        ["fundwert.sort", "fundwert.shelf", "fundwert.group", "fundwert.shelfRead"].forEach { defaults.removeObject(forKey: $0) }
        Bildlager.leeren()
        defaults.set(wanted, forKey: key)
    }

    static func seedPieces(context: ModelContext) {
        guard UserDefaults.standard.bool(forKey: "seedDemo"), !UserDefaults.standard.bool(forKey: "shotEmpty"),
              ((try? context.fetchCount(FetchDescriptor<Piece>())) ?? 0) == 0,
              let url = FundLanguage.resource("DemoPiece", "json"),
              let data = try? Data(contentsOf: url),
              let demo = try? JSONDecoder().decode(FurnitureAppraisal.self, from: data) else { return }
        // Nur Stücke mit Beispielbild (keine leeren Flächen in Bildschirmfotos).
        var chair = demo
        chair.piece.title = T("mw.seed.chair")
        let second = Piece(analysis: chair, photo: demoPhoto("demo-stuhl"), photoCount: 1)
        // Kurzer Name wie bei den Fundstücken; die ganze Bestimmung steht im Stück.
        second.title = Beispielstueck.stuhl.titel
        second.decision = .refresh
        second.createdAt = Calendar.current.date(byAdding: .day, value: -10, to: .now) ?? .now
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

    /// Was in den Beispieldaten nur für die Vase gilt (Material, Schaden, Prüfliste, Gründe), nicht bei den anderen Stücken behaupten.
    private static func ohneVase(_ analysis: inout AntiqueAnalysis) {
        analysis.object.material = ""
        analysis.condition = ObjectCondition(grade: "good", damages: [], summary: "")
        analysis.checklist = []
        analysis.authenticitySignals = []
        analysis.careTips = []
        analysis.searchQuery = analysis.object.title
        analysis.appraisal.reason = ""
        analysis.selling.note = ""
        analysis.identification = nil
        analysis.valueBasis = nil
        analysis.dealerPrice = nil
        analysis.periodReason = nil
    }

    /// Auswertung eines Beispielstücks auf Grundlage der Beispieldatei; nur die Vase behält deren Einzelheiten.
    private static func auswertung(_ demo: AntiqueAnalysis, _ stueck: Beispielstueck) -> AntiqueAnalysis {
        var analysis = demo
        let vase = stueck == .vase
        analysis.object.title = stueck.name
        analysis.damageSpots = vase ? demo.damageSpots : nil
        analysis.valueByCondition = vase ? demo.valueByCondition : nil
        analysis.object.category = stueck.art
        // Ohne Beleg keine Marke und kein Hersteller.
        analysis.object.maker = ""
        analysis.object.style = ""
        analysis.marks = []
        analysis.alternatives = []
        if !vase { ohneVase(&analysis) }
        analysis.period = Period(label: stueck.zeit, yearFrom: stueck.jahre.von, yearTo: stueck.jahre.bis, confidence: "medium")
        analysis.value = stueck.spanne
        return analysis
    }

    private static func demoAuswertung() -> AntiqueAnalysis? {
        guard let url = FundLanguage.resource("DemoFind", "json"), let data = try? Data(contentsOf: url) else { return nil }
        return try? JSONDecoder().decode(AntiqueAnalysis.self, from: data)
    }

    /// `-fleaShot YES`: Am Stand liegt der Krug, nicht noch einmal die Vase. Von der Prüfliste gilt für ihn nur die Marke auf dem Boden.
    static var standbeispiel: (image: UIImage, analysis: AntiqueAnalysis)? {
        guard fleaShot, let demo = demoAuswertung(), let image = demoPhoto("demo-krug").flatMap({ UIImage(data: $0) }) else { return nil }
        var analysis = auswertung(demo, .krug)
        analysis.checklist = demo.checklist.filter { $0.id == "maker_mark" }
        return (image, analysis)
    }

    /// `-shotCase clear`: Ergebnis und Stück mit dem Hinweis „Vor dem Verkauf klären“, `cleared`: im Stück aufgehoben; `open`: ein zugeteiltes Stück ohne Wert;
    /// `example`: gesichertes Beispiel einer früheren Fassung.
    private static var shotCase: String { UserDefaults.standard.string(forKey: "shotCase") ?? "" }

    /// `-shotCase undetermined`: das Beispiel als „noch nicht bestimmt“, `single`: ohne Spannen je Zustand, `unclear`: Wert unklar,
    /// `long`: sehr langer Name, sonst wie `mitKlaerung`. Nur für das Ergebnis, nicht für die Sammlung.
    static func ergebnis(_ analysis: AntiqueAnalysis, isDemo: Bool) -> AntiqueAnalysis {
        guard isDemo else { return analysis }
        var result = analysis
        switch shotCase {
        case "undetermined":
            result.identification = Identification(confidence: Certainty.low.rawValue, reason: analysis.identification?.reason ?? "")
        case "single":
            result.valueByCondition = nil
        case "unclear":
            result.valueConfidence = Certainty.low.rawValue
        case "long":
            result.object.title = [analysis.object.title, analysis.object.material, analysis.object.style].joined(separator: ", ")
        default:
            return mitKlaerung(analysis, isDemo: isDemo)
        }
        return result
    }

    static func mitKlaerung(_ analysis: AntiqueAnalysis, isDemo: Bool) -> AntiqueAnalysis {
        guard isDemo, ["clear", "cleared"].contains(shotCase) else { return analysis }
        var result = analysis
        // Passend zum Foto: ein altes Gefäß ohne bekannte Zeit kann ein Bodenfund sein. Geschützte Arten gibt es an einer Vase nicht.
        result.clarify = [Klaerung.culture.rawValue]
        result.object.title = Beispielstueck.vase.titel
        result.object.style = ""
        result.period = Period(label: "", yearFrom: 0, yearTo: 0, confidence: Certainty.low.rawValue)
        result.periodReason = nil
        result.valueBasis = nil
        return result
    }

    static func seedIfRequested(context: ModelContext, badges: BadgeStore) {
        let defaults = UserDefaults.standard
        guard defaults.bool(forKey: "seedDemo"), !defaults.bool(forKey: "shotEmpty"),
              ((try? context.fetchCount(FetchDescriptor<Find>())) ?? 0) == 0,
              let demo = demoAuswertung() else { return }
        for (index, sample) in Sample.liste.enumerated() {
            let piece = sample.stueck
            var analysis = mitKlaerung(auswertung(demo, piece), isDemo: index == 0)
            if index == 1, shotCase == "open" { analysis.valueConfidence = Certainty.low.rawValue }
            let find = Find(analysis: analysis, photo: demoPhoto("demo-\(piece.rawValue)"), askingPrice: sample.asking)
            find.createdAt = Calendar.current.date(byAdding: .day, value: -index * 3, to: .now) ?? .now
            // Kurzer Name, wie ihn sich ein Besitzer gibt; die ganze Bestimmung steht im Stück.
            find.title = piece.titel
            find.paidPrice = sample.paid
            find.inCollection = sample.asking <= 0 || sample.paid > 0
            find.checked = Set(analysis.checklist.prefix(sample.checked).map(\.id))
            if piece == .vase && defaults.bool(forKey: "shotAsk") {
                find.questions = [PieceQuestion(question: T("ask.s.clean"), answer: T("sample.answer"), date: .now)]
            }
            // Zwei Regale, damit die Auswahl über der Sammlung auf den Bildschirmfotos zu sehen ist.
            if index < 3 { find.shelf = index == 1 ? T("sample.shelf.attic") : T("sample.shelf.living") }
            find.decision = sample.decision
            find.beispiel = index == 0 && shotCase == "example"
            if index == 0, shotCase == "cleared" { find.klaerungRaw = Klaerung.freigabe(.gefragt, Klaerung.gefunden(find)) }
            if sample.decision != nil { find.stage = .decided }
            context.insert(find)
        }
        try? context.save()
        let all = (try? context.fetch(FetchDescriptor<Find>())) ?? []
        Achievements.evaluate(finds: all, badges: badges)
        badges.justUnlocked = nil
    }
}

/// Beispiel-Stücke für Bildschirmfotos, das jüngste zuerst. Name, Zeit, Preis und Bild kommen aus `Beispielstueck`.
private struct Sample {
    var stueck: Beispielstueck
    var asking: Double = 0
    var paid: Double = 0
    var checked: Int = 0
    var decision: FindDecision?

    /// Der Stuhl steht bei den Möbeln (`seedPieces`).
    /// Vorn stehen drei Stücke, deren Größen zueinander passen: Vase, Krug, Spielzeugauto.
    static var liste: [Sample] {
        let vase = Sample(stueck: .vase, checked: 3), krug = Sample(stueck: .krug), auto = Sample(stueck: .auto)
        let lampe = Sample(stueck: .lampe), kamera = Sample(stueck: .kamera)
        let uhr = Sample(stueck: .uhr, asking: 40, paid: 40)
        // „Aufteilen“ behält seine Reihenfolge: Dort hängen Wünsche und Zuteilung an ihr.
        if UserDefaults.standard.bool(forKey: "shotSplit") { return [krug, lampe, auto, kamera, vase, uhr] }
        return [vase, krug, auto, lampe, kamera, uhr]
    }
}
