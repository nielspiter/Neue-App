import SwiftUI
import SwiftData
import PhotoCore

// Bildfolgen echter Aufgaben (Lücken-Bericht 3.12.2026, Pflicht Nr. 3; Vorbild: GainPlate `TaskScreenshots.swift`).
// Je Aufgabe eine Folge mit demselben Datenbestand, vom Einstieg bis zum Rücksprung. Die Szenen heißen 10a–14c
// (`screenshots.txt`), gewählt mit `-taskShot <Szene>`; Drehbuch: `docs/qualitaet/wiederwert-bildfolgen.md`.
// Jede Szene setzt den Bestand zuerst auf den Beispielstand zurück (`start` = nur das) und bringt ihn dann in den Zustand „nach dem Tipp“,
// damit die Folge auch bei wiederholten Aufnahmen auf demselben Simulator gleich bleibt. Ohne `-seedDemo YES` und im
// normalen Betrieb ohne Wirkung.

/// Was eine Szene braucht. Reine Beschreibung ohne Oberfläche, damit sie testbar ist.
struct TaskScene: Equatable {
    enum Opens: Equatable { case nothing, item, plan }

    /// Das Teil aus dem Beispielfoto liegt zusätzlich im Stapel, schon geteilt („Im Stapel abgelegt. Noch nicht online.“).
    var addsSharedItem = false
    /// Eigener Preis dieses Teils; `nil` = bewusst ohne Preis geteilt.
    var sharedPrice: Double?
    /// Dieses Teil ist vom Verkäufer als online bestätigt.
    var sharedOnline = false
    /// Das Teil, das im Beispielbestand online ist, ist als verkauft eingetragen.
    var sellsListed = false
    /// Die Prüfung des Beispielfotos steht unter „Zuletzt geprüft“.
    var savesBargain = false
    /// Was der Stapel beim Start öffnet.
    var opens: Opens = .nothing
    /// Ergebnis-Ansicht im Stand direkt nach dem Teilen.
    var showsShared = false
    /// Im Fahrplan liegt das Blatt „Für wie viel hast du verkauft?“ offen.
    var showsSoldSheet = false

    /// Preis des Beispiel-Teils in Aufgabe a und Erlös in Aufgabe c, Angebot und Vergleich in Aufgabe d.
    static let ownPrice: Double = 30
    /// Größe, die der Verkäufer im Ergebnis eingetippt hat (`-shotSize M`); damit fehlt der Plattform nur noch, was die Folge zeigt.
    static let typedSize = "M"
    static let soldPrice: Double = 26
    static let bargainAsking: Double = 45
    static let bargainComparison: Double = 38

    static let names: [String] = [
        "start",
        "a-shared", "a-stack", "a-item",
        "b-shared", "b-stack", "b-item", "b-online", "b-online-item",
        "c-item", "c-plan", "c-sheet", "c-sold", "c-earnings",
        "d-saved"
    ]

    static func named(_ name: String?) -> TaskScene? {
        guard let name else { return nil }
        switch name {
        // Ausgangsstand jeder Folge: der unveränderte Beispielbestand.
        case "start": return TaskScene()
        // a) Teil fotografieren, mit Preis teilen, zurück im Stapel.
        case "a-shared": return TaskScene(showsShared: true)
        case "a-stack": return TaskScene(addsSharedItem: true, sharedPrice: ownPrice)
        case "a-item": return TaskScene(addsSharedItem: true, sharedPrice: ownPrice, opens: .item)
        // b) Ohne Preis teilen, Preis bei der Plattform ergänzen, „Ja, ist online“.
        case "b-shared": return TaskScene(showsShared: true)
        case "b-stack": return TaskScene(addsSharedItem: true)
        case "b-item": return TaskScene(addsSharedItem: true, opens: .item)
        case "b-online": return TaskScene(addsSharedItem: true, sharedOnline: true)
        case "b-online-item": return TaskScene(addsSharedItem: true, sharedOnline: true, opens: .item)
        // c) Verkauf eintragen und in den Einnahmen wiederfinden.
        case "c-item": return TaskScene(opens: .item)
        case "c-plan": return TaskScene(opens: .plan)
        case "c-sheet": return TaskScene(opens: .plan, showsSoldSheet: true)
        case "c-sold": return TaskScene(sellsListed: true, opens: .plan)
        case "c-earnings": return TaskScene(sellsListed: true)
        // d) Angebot prüfen und unter „Zuletzt geprüft“ wiederfinden.
        case "d-saved": return TaskScene(savesBargain: true)
        default: return nil
        }
    }
}

/// Merker (bleibt über Starts): Die letzte Aufnahme hat den Bestand verändert, der nächste Start räumt auf.
private let taskShotDirtyKey = "wiederwert.taskShotDirty"

@MainActor
enum TaskShots {
    /// `-taskShot <Szene>`; Namen in `TaskScene.names`.
    nonisolated static var sceneName: String? { UserDefaults.standard.string(forKey: "taskShot") }
    nonisolated static var scene: TaskScene? {
        guard UserDefaults.standard.bool(forKey: "seedDemo") else { return nil }
        return TaskScene.named(sceneName)
    }

    nonisolated static var showsShared: Bool { scene?.showsShared == true }
    nonisolated static var showsSoldSheet: Bool { scene?.showsSoldSheet == true }
    nonisolated static var opensPlan: Bool { scene?.opens == .plan }
    /// Betrag im Blatt „Für wie viel hast du verkauft?“.
    nonisolated static var soldPriceText: String { Selling.editablePrice(soldPrice) }
    /// Mit `-shotCents YES` ein Erlös mit Cent.
    nonisolated static var soldPrice: Double { TaskScene.soldPrice + (UserDefaults.standard.bool(forKey: "shotCents") ? 0.5 : 0) }
    /// Am geöffneten Teil zur Übergabe scrollen (dort steht „Ist das Inserat online?“).
    nonisolated static var itemScroll: String? { scene?.opens == .item ? "handover" : nil }

    private static var didApply = false
    private static var targetID: UUID?

    private nonisolated static func demoAnalysis() -> ResaleAnalysis? {
        guard let url = Bundle.main.url(forResource: "DemoItem", withExtension: "json"),
              let data = try? Data(contentsOf: url) else { return nil }
        return try? JSONDecoder().decode(ResaleAnalysis.self, from: data)
    }

    /// Beim App-Start, vor der ersten Ansicht (`WiederwertApp.init`): Ist eine Szene gewählt oder war die letzte Aufnahme
    /// eine, wird der Bestand geleert; `ScreenshotSupport.seedIfRequested` legt danach den Beispielbestand neu an.
    /// So früh, damit keine Ansicht ein Teil öffnet, das gleich darauf gelöscht wird.
    nonisolated static func prepareStart() {
        let defaults = UserDefaults.standard
        // Belegbilder der leeren Zustände (`-shotEmpty YES`, ohne `-seedDemo`; Leitfaden Frage 25): Bestand und gemerkte
        // Prüfungen leeren, damit Stapel, „Angebot prüfen“ und Einnahmen so aussehen wie beim ersten Start.
        // Der Merker sorgt dafür, dass die nächste Aufnahme mit Beispielbestand wieder sauber beginnt.
        if defaults.bool(forKey: "shotEmpty"), !defaults.bool(forKey: "seedDemo") {
            if let container = try? ModelContainer(for: ClosetItem.self) {
                let context = ModelContext(container)
                let all: [ClosetItem] = (try? context.fetch(FetchDescriptor<ClosetItem>())) ?? []
                for item in all { context.delete(item) }
                try? context.save()
            }
            defaults.removeObject(forKey: Selling.bargainHistoryKey)
            defaults.set(true, forKey: taskShotDirtyKey)
            return
        }
        guard defaults.bool(forKey: "seedDemo") else { return }
        let wanted: TaskScene? = TaskScene.named(sceneName)
        guard wanted != nil || defaults.bool(forKey: taskShotDirtyKey) else { return }
        defaults.set(wanted != nil, forKey: taskShotDirtyKey)
        // Derselbe Speicher wie `.modelContainer(for: ClosetItem.self)`; dieser Zugriff endet, bevor die App ihren öffnet.
        if let container = try? ModelContainer(for: ClosetItem.self) {
            let context = ModelContext(container)
            let all: [ClosetItem] = (try? context.fetch(FetchDescriptor<ClosetItem>())) ?? []
            for item in all { context.delete(item) }
            try? context.save()
        }
        // Die gemerkte Prüfung aus Aufgabe d steht nur in Szene `d-saved` unter „Zuletzt geprüft“.
        guard let demo = demoAnalysis() else { return }
        let title: String = Selling.safeTitle(demo)
        let kept: [BargainCheck] = Selling.loadBargains().filter { !($0.title == title && $0.asking == TaskScene.bargainAsking) }
        if let data = try? JSONEncoder().encode(kept) { defaults.set(data, forKey: Selling.bargainHistoryKey) }
        guard wanted?.savesBargain == true else { return }
        Selling.saveBargain(BargainCheck(
            title: title, asking: TaskScene.bargainAsking, estimate: demo.price.normalized,
            verdict: Selling.bargainVerdict(asking: TaskScene.bargainAsking, comparison: TaskScene.bargainComparison),
            offer: Selling.counterOffer(asking: TaskScene.bargainAsking, comparison: TaskScene.bargainComparison),
            date: .now, comparison: TaskScene.bargainComparison
        ))
    }

    /// `-shotMonths YES` (mit `-seedDemo YES`, Leitfaden Frage 20): Verkäufe über mehrere Monate mit Monaten ohne Verkauf,
    /// für die Monatsbalken der Einnahmen. Die beiden verkauften Teile rücken vier und zwei Monate zurück, der Pullover
    /// wird jetzt verkauft: Verkäufe vor 4, 2 und 0 Monaten, Lücken vor 5, 3 und 1 Monat. Der Merker sorgt dafür, dass
    /// der nächste Start den Beispielbestand wieder sauber anlegt.
    private static func spreadSalesIfRequested(context: ModelContext) {
        let defaults = UserDefaults.standard
        guard defaults.bool(forKey: "seedDemo"), defaults.bool(forKey: "shotMonths") else { return }
        defaults.set(true, forKey: taskShotDirtyKey)
        let all: [ClosetItem] = (try? context.fetch(FetchDescriptor<ClosetItem>())) ?? []
        let sold: [ClosetItem] = all.filter { $0.stage.isSold }.sorted { ($0.soldAt ?? .distantPast) < ($1.soldAt ?? .distantPast) }
        for (index, item) in sold.enumerated() {
            let back: Int = index == 0 ? -4 : -2
            item.soldAt = Calendar.app.date(byAdding: .month, value: back, to: .now) ?? .now
        }
        if let listed = all.first(where: { $0.stage == .listed }) {
            listed.soldPrice = TaskScene.soldPrice
            listed.soldAt = .now
            listed.stage = .sold
        }
        try? context.save()
    }

    /// `-shotSales YES` (mit `-seedDemo YES`): genug Verkäufe für die Monatssäulen (sieben in vier Monaten).
    private static func addSalesIfRequested(context: ModelContext) {
        let defaults = UserDefaults.standard
        guard defaults.bool(forKey: "seedDemo"), defaults.bool(forKey: "shotSales") else { return }
        defaults.set(true, forKey: taskShotDirtyKey)
        let all: [ClosetItem] = (try? context.fetch(FetchDescriptor<ClosetItem>())) ?? []
        guard let pattern = all.first(where: { $0.stage.isSold }), let analysis = pattern.analysis else { return }
        for (back, price) in [(4, 35.0), (2, 48), (2, 22), (1, 64), (1, 18)] {
            let item = ClosetItem(analysis: analysis, photo: pattern.photo, strategy: .fair)
            item.soldAt = Calendar.app.date(byAdding: .month, value: -back, to: .now)
            item.createdAt = item.soldAt ?? .now
            item.soldPrice = price
            item.soldPlatformRaw = Boerse.ID.vinted.rawValue
            item.stage = .done
            context.insert(item)
        }
        try? context.save()
    }

    /// `-shotOffers list | missing | publish | handed | warning | fields | window | offline` (mit `-seedDemo YES`, neue Oberfläche): Inserate je Börse für zwei Teile, das
    /// Blatt „Veröffentlichen“ oder das Fenster der Börse mit einem nachgebauten Formular.
    nonisolated static var offers: String? {
        let defaults = UserDefaults.standard
        return defaults.bool(forKey: "seedDemo") ? defaults.string(forKey: "shotOffers") : nil
    }

    /// `-shotBoard pick | markets` (mit `-seedDemo YES`): „Bei mehreren Börsen einstellen“, Teile oder Börsen wählen.
    nonisolated static var board: String? {
        let defaults = UserDefaults.standard
        return defaults.bool(forKey: "seedDemo") ? defaults.string(forKey: "shotBoard") : nil
    }

    /// `-shotManual empty | filled`: Seite „Selbst ausfüllen“, leer oder mit Beispiel-Angaben.
    nonisolated static var manual: String? {
        let defaults = UserDefaults.standard
        return defaults.bool(forKey: "seedDemo") ? defaults.string(forKey: "shotManual") : nil
    }

    static func manualPhotos() -> [UIImage] { ["show-stuhl", "sample-2"].compactMap { samplePhoto($0).flatMap(UIImage.init(data:)) } }

    static func sampleManual(photos: [UIImage]) -> ManualItem {
        ManualItem(photos: photos, title: "Küchenstuhl aus Holz", text: "Stabil, mit leichten Kratzern an der Lehne. Nur Abholung.",
                   grade: "good", price: "25")
    }

    private static func createOffersIfRequested(context: ModelContext) {
        guard offers != nil else { return }
        UserDefaults.standard.set(true, forKey: taskShotDirtyKey)
        let all: [ClosetItem] = (try? context.fetch(FetchDescriptor<ClosetItem>(sortBy: [SortDescriptor(\.createdAt, order: .reverse)]))) ?? []
        for item in all.filter({ $0.stage < .listed && $0.analysis != nil }).prefix(stock == nil ? 2 : 1) {
            if item.askingPrice <= 0 || !item.origin.isConfirmed {
                PriceStep.apply(PriceDecision(askingPrice: TaskScene.ownPrice, origin: .own), to: item)
            }
            Video12Offer.create(on: item, boersen: stock == nil ? [.kleinanzeigen, .vinted] : [.kleinanzeigen, .vinted, .ebay], now: .now)
            // `-shotConflict YES`: Bei Kleinanzeigen hat der Nutzer die Preiszeile selbst umgeschrieben.
            if UserDefaults.standard.bool(forKey: "shotConflict") {
                var own = BoerseDraft()
                own.overrides[BoerseField.description.rawValue] = "Warmer Pullover, kaum getragen.\nPreis 25 € inkl. Versand"
                item.setDraft(own, on: .kleinanzeigen, now: .now)
            }
            // Zweites Inserat der Reihe: Das erste ist schon online (Haken nur bei wirklich Eingestelltem).
            if UserDefaults.standard.integer(forKey: "shotPosition") > 0 { item.recordListed(.kleinanzeigen, listed: true, now: .now) }
            // `-shotHanded YES`: Fenster von Vinted mit „Noch nicht“ geschlossen.
            if UserDefaults.standard.bool(forKey: "shotHanded") {
                for id in [Boerse.ID.kleinanzeigen, .vinted, .ebay] { item.recordHandedOver(id, now: .now, values: [:], via: .window) }
                item.listingReadyAt = .now
            }
            // `-shotHandedApp YES`: an die App von Vinted übergeben, sonst nirgends.
            if UserDefaults.standard.bool(forKey: "shotHandedApp") {
                item.listings = item.listings.filter { $0.boerse == .vinted }
                item.recordHandedOver(.vinted, now: .now, values: [:], via: .app)
                item.listingReadyAt = .now
            }
            // `-shotComplete YES`: Nichts fehlt mehr, der Knopf heißt „Veröffentlichen (3)“.
            if UserDefaults.standard.bool(forKey: "shotComplete") || UserDefaults.standard.bool(forKey: "shotAsk") {
                let boersen: [Boerse.ID] = [.kleinanzeigen, .vinted, .ebay]
                let answers: [(BoerseField, MissingAnswer)] = [
                    (.category, .category(.knit, .men)), (.brand, .without), (.size, .size("M")), (.shipping, .shipping(.both, remember: false)),
                    (.parcelSize, .parcel(.medium)), (.location, .zip("10115", remember: false)),
                ]
                for (field, answer) in answers {
                    MissingFlow.save(answer, for: MissingQuestion(itemID: item.id, field: field, boersen: boersen.filter { Boerse.find($0).fields.contains(field) }),
                                     item: item, showPrice: true)
                }
            }
            // `-shotAsk YES`: überall begonnen, und Etikami weiß nicht, ob es dort steht.
            if UserDefaults.standard.bool(forKey: "shotAsk") {
                for id in [Boerse.ID.kleinanzeigen, .vinted, .ebay] { item.recordHandedOver(id, now: .now, values: [:], via: .app) }
                item.listingReadyAt = .now
            }
        }
        try? context.save()
    }

    /// `-shotStock schaufenster | 1 | 12 | 30 | moebel | geraet | dunkel` (mit `-seedDemo YES`, neue Oberfläche): Bestand wie im
    /// Entwurf „Schaufenster“ (Pullover mit fehlender Größe, Sakko übergeben, Schuhe online, zwei Verkäufe), ein einziges Teil,
    /// viele Teile, ein Möbelstück, ein Gerät oder ein dunkles Foto.
    nonisolated static var stock: String? {
        let defaults = UserDefaults.standard
        return defaults.bool(forKey: "seedDemo") ? defaults.string(forKey: "shotStock") : nil
    }

    static func samplePhoto(_ name: String, dark: Bool = false) -> Data? {
        guard let image = Bundle.main.url(forResource: name, withExtension: "jpg").flatMap({ try? Data(contentsOf: $0) })
            .flatMap(UIImage.init(data:)) else { return nil }
        guard dark else { return ImagePrep.thumbnailJPEG(image) }
        let shaded = UIGraphicsImageRenderer(size: image.size).image { canvas in
            image.draw(at: .zero)
            UIColor.black.withAlphaComponent(0.72).setFill()
            canvas.fill(CGRect(origin: .zero, size: image.size), blendMode: .normal)
        }
        return ImagePrep.thumbnailJPEG(shaded)
    }

    /// Spanne passend zum Beispielpreis.
    static func estimate(around value: Double) -> PriceEstimate {
        PriceEstimate(low: (value * 0.75).rounded(), typical: value, high: (value * 1.3).rounded())
    }

    /// Neue Oberfläche: Jedes Beispielteil heißt auf allen Belegbildern gleich.
    private static func nameSamples(context: ModelContext) {
        guard UserDefaults.standard.bool(forKey: "seedDemo"), NewSurface.isOn else { return }
        let all: [ClosetItem] = (try? context.fetch(FetchDescriptor<ClosetItem>(sortBy: [SortDescriptor(\.createdAt, order: .reverse)]))) ?? []
        // Reihenfolge des Beispielbestands: Pullover, Schuhe, Sneaker, Stiefel, Sakko.
        guard all.count == 5 else { return }
        for (item, name) in zip(all, ["Aran-Pullover", "Schnürschuhe", "Schwarze Sneaker", "Kroko-Stiefel", "Nadelstreifen-Sakko"]) {
            StackItemEdit.applyTitle(FreeSamples.isOn ? FreeSamples.name(name) : name, to: item)
        }
        try? context.save()
    }

    private static func fillStockIfRequested(context: ModelContext) {
        guard let stock else { return }
        UserDefaults.standard.set(true, forKey: taskShotDirtyKey)
        let all: [ClosetItem] = (try? context.fetch(FetchDescriptor<ClosetItem>(sortBy: [SortDescriptor(\.createdAt, order: .reverse)]))) ?? []
        guard all.count == 5 else { return }
        func price(_ item: ClosetItem, _ value: Double) { PriceStep.apply(PriceDecision(askingPrice: value, origin: .own, kind: .negotiable), to: item) }
        func sized(_ item: ClosetItem, _ size: String) {
            if let analysis = item.analysis { item.analysisData = try? JSONEncoder().encode(PriceStep.withSize(analysis, size: size)) }
        }
        let pullover = all[0], shoes = all[1], sneaker = all[2], boots = all[3], jacket = all[4]
        pullover.stage = .priced
        pullover.listedAt = nil
        // Noch nichts übergeben, also auch keine Frage „ist es online?“.
        pullover.listingReadyAt = nil
        price(pullover, 30)
        // `-shotSized YES`: Die Größe steht schon fest, die nächste Frage ist dran.
        if UserDefaults.standard.bool(forKey: "shotSized") { sized(pullover, "M") }
        // `-shotSuggested YES`: Der Preis ist nur vorgeschlagen („Angebot für 30 € erstellen“).
        if UserDefaults.standard.bool(forKey: "shotSuggested") { pullover.priceOrigin = PriceOrigin.orientation.rawValue }
        price(jacket, 40)
        sized(jacket, "52")
        jacket.confirmedFacts = ["size", "condition"]
        jacket.recordHandedOver(.vinted, now: .now, values: [:])
        jacket.listingReadyAt = .now
        price(shoes, 45)
        sized(shoes, "43")
        for id in [Boerse.ID.vinted] {
            shoes.listedBoersenRaw = BoerseListed.setting(shoes.listedBoersenRaw, id, listed: true)
            shoes.recordListed(id, listed: true, now: .now)
        }
        shoes.stage = .listed
        shoes.listedAt = .now
        // `-shotCents YES`: ein Verkauf mit Cent, er muss überall mit Cent stehen.
        let cents = UserDefaults.standard.bool(forKey: "shotCents") ? 0.5 : 0
        for (item, amount, place, back) in [(sneaker, 28.0 + cents, Boerse.ID.kleinanzeigen, 4), (boots, 55.0, Boerse.ID.vinted, 6)] {
            item.soldPrice = amount
            item.soldAt = Calendar.app.date(byAdding: .day, value: -back, to: .now) ?? .now
            item.soldPlatformRaw = place.rawValue
        }
        switch stock {
        case "1":
            for item in all.dropFirst() { context.delete(item) }
        case "12" where !FreeSamples.isOn, "30" where !FreeSamples.isOn:
            // Kopien der offenen und übergebenen Teile mit weiteren Beispielfotos.
            let more: [(String, String, Double)] = [("Taschenuhr", "show-uhr", 120.0), ("Strickschal", "show-strick", 18), ("Küchenstuhl", "show-stuhl", 25),
                        ("Lederstiefel", "sample-4", 65), ("Stoffsneaker", "sample-3", 38), ("Damenuhr", "show-uhr", 48)]
            for index in 0..<((Int(stock) ?? 12) - 3) {
                guard var analysis = shoes.analysis else { break }
                let sample = more[index % more.count]
                analysis.item.title = sample.0
                analysis.item.category = sample.0
                analysis.price = estimate(around: sample.2)
                let item = ClosetItem(analysis: analysis, photo: samplePhoto(sample.1), strategy: .fair)
                item.createdAt = Calendar.app.date(byAdding: .day, value: -20 - index, to: .now) ?? .now
                price(item, sample.2)
                item.confirmedFacts = ["size", "condition"]
                if index % 3 == 0 {
                    item.recordListed(.ebay, listed: true, now: .now)
                    item.stage = .listed
                    item.listedAt = .now
                } else if index % 4 != 0 {
                    item.recordHandedOver(index % 3 == 1 ? .kleinanzeigen : .vinted, now: .now, values: [:])
                }
                item.listingReadyAt = .now
                context.insert(item)
            }
        case "moebel", "geraet":
            let chair = stock == "moebel"
            if var analysis = pullover.analysis {
                analysis.itemGroup = "other"
                let name = chair ? "Küchenstuhl" : "Taschenuhr"
                analysis.item.title = FreeSamples.isOn ? FreeSamples.name(name) : name
                analysis.item.category = chair ? "Stuhl" : "Uhr"
                analysis.item.color = chair ? "Schwarz" : "Gold"
                analysis.condition.flaws = []
                analysis.price = estimate(around: chair ? 25 : 120)
                pullover.analysisData = try? JSONEncoder().encode(analysis)
                pullover.title = analysis.item.title
                pullover.photo = samplePhoto(chair ? "show-stuhl" : "show-uhr")
                price(pullover, chair ? 25 : 120)
                pullover.priceOrigin = PriceOrigin.own.rawValue
            }
        case "dunkel":
            pullover.photo = samplePhoto("sample-1", dark: true)
        default: break
        }
        // `-shotBoard markets`: bei Vinted hat der Pullover einen eigenen Preis.
        if board != nil {
            var own = BoerseDraft()
            own.overrides[BoerseField.price.rawValue] = "28"
            pullover.setDraft(own, on: .vinted, now: .now)
        }
        // `-shotOnline YES`: Der Pullover ist bei Vinted online; `-shotUndone YES`: und doch wieder nicht.
        if UserDefaults.standard.bool(forKey: "shotOnline") {
            sized(pullover, "M")
            pullover.confirmedFacts = ["size", "condition"]
            Video12Offer.create(on: pullover, boersen: [.vinted], now: .now)
            pullover.listedBoersenRaw = BoerseListed.setting(pullover.listedBoersenRaw, .vinted, listed: true)
            pullover.recordListed(.vinted, listed: true, now: .now)
            pullover.stage = .listed
            pullover.listedAt = .now
            if UserDefaults.standard.bool(forKey: "shotUndone") { markNotOnline(pullover, on: .vinted, context: context) }
        }
        try? context.save()
    }

    /// Nachgebautes Formular für das Belegbild (keine echte Seite einer Börse, die verlangt eine Anmeldung).
    nonisolated static let sampleForm = """
    <meta name=viewport content='width=device-width'><style>body{font:17px -apple-system;margin:20px}label{display:block;margin:14px 0 4px}\
    input,textarea,select{width:100%;box-sizing:border-box;font:inherit;padding:10px;border:1px solid #ccc;border-radius:8px}</style>
    <h2>Beispiel-Formular</h2><input type=file multiple accept='image/*'><label for=t>Titel</label><input id=t>
    <label for=b>Beschreibung</label><textarea id=b rows=6></textarea><label for=p>Preis</label><input id=p value='0,00'>
    <label for=k>Kategorie</label><select id=k><option>Bitte wählen</select>
    """

    /// Nach dem Beispielbestand: den Zustand der Szene herstellen.
    static func apply(context: ModelContext) {
        guard !didApply else { return }
        didApply = true
        nameSamples(context: context)
        fillStockIfRequested(context: context)
        FreeSamples.apply(context: context)
        createOffersIfRequested(context: context)
        spreadSalesIfRequested(context: context)
        addSalesIfRequested(context: context)
        guard let scene = Self.scene else { return }
        let all: [ClosetItem] = (try? context.fetch(FetchDescriptor<ClosetItem>())) ?? []
        // Das eine Teil, das im Beispielbestand online ist (der Pullover): Ziel der Aufgabe c.
        let listed: ClosetItem? = all.first { $0.stage == .listed }
        if scene.sellsListed, let listed {
            listed.soldPrice = TaskScene.soldPrice
            listed.soldAt = .now
            listed.stage = .sold
        }
        // Neue Oberfläche: im Blatt „Für wie viel …“ bei zwei Börsen online, verkauft auf der einen, die andere bleibt zu löschen.
        if scene.showsSoldSheet, NewSurface.isOn, let listed {
            for id in [Boerse.ID.kleinanzeigen, .vinted] { listed.listedBoersenRaw = BoerseListed.setting(listed.listedBoersenRaw, id, listed: true) }
        }
        if scene.addsSharedItem, let scanned = demoAnalysis() {
            let demo: ResaleAnalysis = PriceStep.withSize(scanned, size: TaskScene.typedSize)
            // Dasselbe Foto und dieselbe Auswertung wie in den Ergebnis-Bildern (`-shotScan YES`).
            let photo: Data? = Bundle.main.url(forResource: "demo-photo", withExtension: "jpg")
                .flatMap { try? Data(contentsOf: $0) }.flatMap(UIImage.init(data:)).flatMap { ImagePrep.thumbnailJPEG($0) }
            let item = ClosetItem(analysis: demo, photo: photo, strategy: .fair)
            item.confirmedFacts = Selling.bulkConfirm(demo, alreadyConfirmed: [])
            item.marketplace = ListingPlatform.vinted.rawValue
            item.listingReadyAt = .now
            if let price = scene.sharedPrice {
                PriceStep.apply(PriceDecision(askingPrice: price, origin: .own), to: item)
            } else {
                PriceStep.apply(PriceStep.withoutPrice(), to: item)
            }
            if scene.sharedOnline {
                item.stage = .listed
                item.listedAt = .now
            }
            context.insert(item)
            targetID = item.id
        } else {
            targetID = listed?.id
        }
        try? context.save()
    }

    /// Das Teil, das der Stapel für diese Szene öffnet; `nil`, wenn die Szene nichts öffnet oder der Bestand noch nicht steht.
    static func target(in items: [ClosetItem]) -> ClosetItem? {
        guard let scene = Self.scene, scene.opens != .nothing, let wanted = Self.targetID else { return nil }
        return items.first { $0.id == wanted }
    }
}
