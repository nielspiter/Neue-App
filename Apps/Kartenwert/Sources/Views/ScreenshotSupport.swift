import SwiftUI
import SwiftData
import PhotoCore

/// Beispiele der App (Begrüßung) und Zustände für automatische Bildschirmfotos (`-seedDemo YES -startTab value`).
@MainActor
enum ScreenshotSupport {
    static var startTab: String? { UserDefaults.standard.string(forKey: "startTab") }
    static var sheet: String? { UserDefaults.standard.string(forKey: "shotSheet") }
    /// Ergebnis mit offenem Blatt „Angaben ändern“ bzw. schon abgelegt.
    static var showsCorrection: Bool { isOn("shotEdit") }
    static var showsFiled: Bool { isOn("shotFiled") }
    /// Lange Seiten von unten zeigen (`-shotEnd YES`).
    /// Nach dem Entfernen: die Leiste „Rückgängig“ (`-shotRemoved YES`); sie bleibt für das Foto stehen.
    static var showsRemoved: Bool { isOn("shotRemoved") }
    static var showsEnd: Bool { isOn("shotEnd") }
    /// Nutzer ohne Abo, der alle Gratis-Bestimmungen verbraucht hat (`-shotFreeUsed YES`).
    static var showsFreeUsed: Bool { isOn("shotFreeUsed") }
    /// Offene Nahansicht (`-shotInspect corners`) oder offene Messung (`-shotMeasure YES`).
    static var inspectionPart: InspectionPart? { UserDefaults.standard.string(forKey: "shotInspect").flatMap { InspectionPart(rawValue: $0) } }
    static var showsMeasure: Bool { isOn("shotMeasure") }
    /// Nahansicht mit offener Wahl des Zustands (`-shotGrades YES`).
    static var showsGrades: Bool { isOn("shotGrades") }
    /// Beispielkarte mit eigenem Preis und danach geändertem Zustand (`-shotPriceAsk YES`), mit auffälligem Foto (`-shotDoubt YES`) oder
    /// danach geprüft (`-shotChecked YES`).
    private static var asksForPrice: Bool { isOn("shotPriceAsk") }
    private static var showsChecked: Bool { isOn("shotChecked") }
    private static var showsDoubt: Bool { isOn("shotDoubt") || showsChecked }
    /// Ergebnis ohne Marktpreis (`-shotScan YES -shotNoPrice YES`) und Nachsehen ohne eindeutigen Preis (`-shotSheet lookup -shotNoMatch YES`).
    static var showsNoPrice: Bool { isOn("shotNoPrice") }
    static var showsNoMatch: Bool { isOn("shotNoMatch") }
    static var isShotScan: Bool { isOn("shotScan") }
    /// Das Lesen der Karte bleibt stehen (`-shotScan YES -shotReading YES`).
    static var showsReading: Bool { isOn("shotReading") }

    /// Eine Antwort, die so lange auf sich warten lässt, bis das Lesen fotografiert ist.
    struct HeldAnswer: Decodable {
        init(from decoder: Decoder) throws { Thread.sleep(forTimeInterval: 90) }
    }

    /// In der Fassung für den App Store sind alle Schalter aus.
    private static func isOn(_ key: String) -> Bool {
        #if DEBUG
        return UserDefaults.standard.bool(forKey: key)
        #else
        return false
        #endif
    }

    /// Beispiel-Antwort für das automatische Ergebnis-Bildschirmfoto. Sonst immer `nil`: Zu einem eigenen Foto erscheint nie eine
    /// erfundene Karte, nichts lässt sich ablegen, und keine Gratis-Auswertung wird verbraucht.
    static func demoResult(isShot: Bool, kind: String?) -> Data? {
        #if DEBUG
        guard isShot else { return nil }
        let name = kind == ItemKind.coin.rawValue ? "DemoCoin" : "DemoCard"
        return Bundle.main.url(forResource: name, withExtension: "json").flatMap { try? Data(contentsOf: $0) }
        #else
        return nil
        #endif
    }

    /// Abbuchungstag des Beispiel-Nutzers im Profil; nur in Testfassungen mit Beispieldaten und Testzugang.
    static var samplePayment: Date? {
        #if DEBUG
        guard isOn("seedDemo"), isOn("core.devUnlock") else { return nil }
        return AppLang.calendar().nextDate(after: .now, matching: DateComponents(month: 7, day: 8), matchingPolicy: .nextTime)
        #else
        return nil
        #endif
    }

    /// Gemessener Rand der Beispielkarte sample-1.jpg (54 und 42 von 945 Pixeln, 46 und 50 von 1.320).
    static let demoGuides = CenteringGuides(left: 54.0 / 945, right: 42.0 / 945, top: 46.0 / 1_320, bottom: 50.0 / 1_320)

    /// Freie Sätze der Beispiele in der Sprache der App.
    static func localized(_ analysis: CardAnalysis) -> CardAnalysis {
        var copy = analysis
        copy.condition.flaws = []
        if showsNoPrice {
            // Für diese Art Karte gibt es keine freie Preis-Datenbank.
            copy.card.name = "Milo Tarven"
            copy.card.nameEn = ""
            copy.card.game = CardGame.sports.rawValue
            copy.card.setName = "Liga 96/97"
            copy.card.setCode = ""
            copy.card.number = "45"
            copy.card.variant = ""
            copy.card.rarity = ""
            copy.condition.grade = "excellent"
            copy.condition.corners = 8
            copy.condition.edges = 8
            copy.searchQuery = ""
            copy.price = PriceEstimate(low: 0, typical: 0, high: 0, currency: "EUR")
        }
        return copy
    }

    static func localized(_ analysis: CoinAnalysis) -> CoinAnalysis {
        var copy = analysis
        copy.coin.country = T("demo.coin.country")
        copy.condition.wear = T("demo.coin.wear")
        copy.condition.scratches = ""
        copy.condition.toning = ""
        return copy
    }

    /// Beispiel-Marktpreis auf Bildschirmfotos; die Quelle heißt sichtbar „Beispiel-Datenbank“.
    static var demoQuote: LiveQuote { quote(58, at: .now) }

    private static func quote(_ price: Double, at date: Date) -> LiveQuote {
        LiveQuote(trend: price, currency: "EUR", source: T("demo.source"), fetchedAt: date, asOf: date, low: price * 0.95, high: price * 1.0625)
    }

    static var demoAnalysis: CardAnalysis? { decode("DemoCard") }
    static var demoCoin: CoinAnalysis? { decode("DemoCoin") }

    private static func decode<Value: Decodable>(_ name: String) -> Value? {
        guard let url = Bundle.main.url(forResource: name, withExtension: "json"), let data = try? Data(contentsOf: url) else { return nil }
        return try? JSONDecoder().decode(Value.self, from: data)
    }

    /// Selbst erstelltes Beispielbild (Resources/DemoPhotos).
    static func photo(_ name: String) -> Data? {
        let url = Bundle.main.url(forResource: name, withExtension: "jpg") ?? Bundle.main.url(forResource: name, withExtension: "png")
        return url.flatMap { try? Data(contentsOf: $0) }
    }

    /// Nahaufnahmen der vier Ecken von sample-1.jpg auf dem Tisch.
    static var demoCorners: [Data] { (0..<4).compactMap { photo("corner-\($0)") } }

    /// Die Karte von demo-scan.jpg ohne Tisch, ohne Marktpreis die Karte „Milo Tarven“.
    static var demoCut: CardCut? {
        guard let card = photo(showsNoPrice ? "sample-1" : "sample-7").flatMap({ UIImage(data: $0) }) else { return nil }
        return CardCut(card: card, corners: [])
    }

    struct Sample {
        var image: Int
        var name: String
        var set = "Solara"
        var number: String
        var game = "other"
        var holo = false
        var grade = "near_mint"
        var quantity = 1
        var paid: Double = 0
        var storage = "sleeve"
        var market: Double = 0
        var own: Double = 0
        var isOpen = false
        /// Preis am Anfang des Verlaufs im Verhältnis zu heute; `nil` = wie `monthlyShares`.
        var start: Double?
    }

    /// Erfundene Karten mit selbst erstellten Bildern: keine echten Karten, keine Marken. Neueste zuerst.
    /// Zwei Serien: gezeichnete Figuren (Solara) und eine Fußballkarte mit Foto (Liga); den Spieler gibt es nicht. Jede Seite zeigt genau diese Stücke.
    /// Zusammen mit der Münze 229 €, acht Stück. Die Bezahlseite zeigt genau diese fünf Bestimmungen.
    static let samples: [Sample] = [
        Sample(image: 7, name: "Vulcanus", number: "110/180", holo: true, market: 58),
        Sample(image: 2, name: "Lepus Magus", number: "114/180", quantity: 2, paid: 15, market: 21),
        Sample(image: 1, name: "Milo Tarven", set: "Liga 96/97", number: "45", game: "sports", grade: "excellent", paid: 60, storage: "toploader", market: 96),
        Sample(image: 3, name: "Pharos Ignis", number: "112/180", holo: true, quantity: 3, storage: "binder", market: 9)
    ]

    /// Wertseite mit gestiegenen und gefallenen Preisen und mehr als drei bewegten Karten (`-shotMoves YES`). Die letzten vier ohne Foto.
    static let movingSamples: [Sample] = [
        Sample(image: 7, name: "Vulcanus", number: "110/180", holo: true, market: 58),
        Sample(image: 2, name: "Lepus Magus", number: "114/180", quantity: 2, paid: 15, market: 21, start: 50.0 / 42),
        Sample(image: 1, name: "Milo Tarven", set: "Liga 96/97", number: "45", game: "sports", grade: "excellent", paid: 60, storage: "toploader", market: 96, start: 80.0 / 96),
        Sample(image: 3, name: "Pharos Ignis", number: "112/180", holo: true, quantity: 3, storage: "binder", market: 9, start: 21.0 / 27),
        Sample(image: 0, name: "Mons Albus", number: "98/180", market: 14, start: 12.0 / 14),
        Sample(image: 0, name: "Lacus Stella", number: "101/180", market: 11, start: 13.0 / 11),
        Sample(image: 0, name: "Ventus Boreas", number: "77/180", market: 18, start: 15.0 / 18),
        Sample(image: 0, name: "Silva Nocturna", number: "64/180", market: 12, start: 11.0 / 12)
    ]

    /// Karte mit offener Ausgabe, nur für das Bildschirmfoto dieser Seite.
    static let openSample = Sample(image: 9, name: "N° 1", set: "Liga 98/99", number: "12", game: "sports", grade: "played", storage: "binder", isOpen: true)

    /// Wo auf sample-9.jpg die 12 steht.
    static let openNumberSpot = CGRect(x: 0.05, y: 0.91, width: 0.085, height: 0.052)

    /// Marktwert der drei Karten mit Verlauf (heute 165 €) vor fünf bis null Monaten.
    static let monthlyShares: [Double] = [148, 151, 150, 158, 157, 165].map { $0 / 165 }

    /// Setzt für Bildschirmfotos genau die Beispieldaten ein. Vorhandene Stücke werden ersetzt, damit zwei Fotos
    /// hintereinander nie gemischte Daten zeigen. In der Fassung für den App Store geschieht hier nichts.
    static func seedIfRequested(context: ModelContext, badges: BadgeStore) {
        #if DEBUG
        guard isOn("seedDemo") || isOn("shotEmpty") else { return }
        let extra = sheet == "edition" ? [openSample] : []
        // Ein einziges Stück ohne Verlauf (`-shotFew YES`).
        let isFew = isOn("shotFew")
        let chosen = isFew ? Array(samples.prefix(1)) : (isOn("shotMoves") ? movingSamples : samples)
        seed(isOn("shotEmpty") ? [] : chosen + extra, hasCoin: !isFew, context: context, badges: badges)
        #endif
    }

    /// Ohne Karten bleibt die Sammlung ganz leer, sonst liegt auch die Beispielmünze darin.
    static func seed(_ chosen: [Sample], hasCoin: Bool = true, context: ModelContext, badges: BadgeStore) {
        for card in (try? context.fetch(FetchDescriptor<CollectedCard>())) ?? [] { context.delete(card) }
        for coin in (try? context.fetch(FetchDescriptor<CollectedCoin>())) ?? [] { context.delete(coin) }
        badges.reset()
        defer { try? context.save() }
        guard !chosen.isEmpty, let demo = demoAnalysis else { return }
        for (index, sample) in chosen.enumerated() {
            insert(sample, index: index, demo: demo, context: context)
        }
        if hasCoin, let analysis = demoCoin {
            let coin = CollectedCoin(analysis: localized(analysis), photo: photo("demo-coin"))
            coin.createdAt = Date(timeIntervalSinceNow: -7 * 86_400)
            coin.ownPrice = 6
            coin.ownPriceAt = coin.createdAt
            context.insert(coin)
        }
        try? context.save()
        let all = (try? context.fetch(FetchDescriptor<CollectedCard>())) ?? []
        Achievements.evaluate(cards: all, badges: badges)
        badges.justUnlocked = nil
    }

    private static func insert(_ sample: Sample, index: Int, demo: CardAnalysis, context: ModelContext) {
        let isMain = sample.image == 1
        var analysis = demo
        analysis.card.name = sample.name
        analysis.card.nameEn = ""
        analysis.card.game = sample.game
        analysis.card.setName = sample.set
        analysis.card.number = sample.number
        analysis.card.variant = sample.holo ? "Holo" : ""
        analysis.condition.grade = sample.grade
        analysis.condition.flaws = isMain ? [T("demo.flaw")] : []
        // Die hellen Stellen an Ecke und Kante sind auf der Nahaufnahme deutlich zu sehen, darum „sehr gut“ und keine 9.
        if isMain {
            analysis.condition.corners = 8
            analysis.condition.edges = 8
        }
        analysis.searchQuery = ""
        // Ohne Schätzung: Die App zeigt keine.
        analysis.price = PriceEstimate(low: 0, typical: 0, high: 0, currency: "EUR")
        if sample.isOpen {
            analysis.identificationConfidence = "low"
            analysis.alternatives = [CardCandidate(name: sample.name, setName: sample.set, number: "72", variant: T("demo.variant"))]
        }
        if isMain, showsDoubt { analysis.authenticity = Authenticity(concerns: true, note: "") }
        let card = CollectedCard(analysis: analysis, photo: photo("sample-\(sample.image)"))
        card.largePhoto = card.photo
        if isMain {
            card.centering = demoGuides
            card.cornerPhotos = demoCorners
        }
        card.createdAt = Date(timeIntervalSinceNow: -Double(index * 3) * 86_400)
        card.quantity = sample.quantity
        card.purchasePrice = sample.paid
        card.storage = sample.storage
        card.isFavorite = isMain
        card.forTrade = ["Lepus Magus", "Pharos Ignis"].contains(sample.name)
        card.identityConfirmed = !sample.isOpen
        if sample.market > 0 {
            // Die neueste Karte ist gerade erst dazugekommen; die anderen haben einen Verlauf aus derselben Beispiel-Quelle.
            let months = index == 0 ? 1 : monthlyShares.count
            let steps = Double(monthlyShares.count - 1)
            let own: [Double]? = sample.start.map { start in monthlyShares.indices.map { start + (1 - start) * Double($0) / steps } }
            for (offset, share) in (own ?? monthlyShares).suffix(months).enumerated() {
                let monthsAgo = months - 1 - offset
                let date = monthsAgo == 0 ? Date(timeIntervalSinceNow: -60)
                    : AppLang.calendar().date(byAdding: .month, value: -monthsAgo, to: .now) ?? .now
                card.apply(quote(sample.market * share, at: date))
            }
        }
        if sample.own > 0 {
            card.ownPrice = sample.own
            card.ownPriceAt = Date(timeIntervalSinceNow: -2 * 86_400)
        }
        if isMain, showsChecked { card.checkedAt = card.createdAt }
        if isMain, asksForPrice {
            card.setOwnPrice(110)
            card.update(to: analysis.with(facts: analysis.card, grade: "played"))
        }
        context.insert(card)
    }
}
