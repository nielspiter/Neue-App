import SwiftUI
import SwiftData
import PhotoCore

/// Beispiele der App (Begrüßung, Vorführmodus) und Zustände für automatische Bildschirmfotos (`-seedDemo YES -startTab value`).
@MainActor
enum ScreenshotSupport {
    static var startTab: String? { UserDefaults.standard.string(forKey: "startTab") }
    static var sheet: String? { UserDefaults.standard.string(forKey: "shotSheet") }
    /// Ergebnis mit offenem Blatt „Angaben ändern“ bzw. schon abgelegt.
    static var showsCorrection: Bool { isOn("shotEdit") }
    static var showsFiled: Bool { isOn("shotFiled") }
    /// Lange Seiten von unten zeigen (`-shotEnd YES`).
    static var showsEnd: Bool { isOn("shotEnd") }
    /// Nutzer ohne Abo, der alle Gratis-Bestimmungen verbraucht hat (`-shotFreeUsed YES`).
    static var showsFreeUsed: Bool { isOn("shotFreeUsed") }
    /// Offene Nahansicht (`-shotInspect corners`) oder offene Messung (`-shotMeasure YES`).
    static var inspectionPart: InspectionPart? { UserDefaults.standard.string(forKey: "shotInspect").flatMap { InspectionPart(rawValue: $0) } }
    static var showsMeasure: Bool { isOn("shotMeasure") }
    static var isShotScan: Bool { isOn("shotScan") }

    private static func isOn(_ key: String) -> Bool { UserDefaults.standard.bool(forKey: key) }

    /// Abbuchungstag des Beispiel-Nutzers im Profil; nur in Testfassungen mit Beispieldaten und Testzugang.
    static var samplePayment: Date? {
        #if DEBUG
        guard isOn("seedDemo"), isOn("core.devUnlock") else { return nil }
        return Calendar.current.nextDate(after: .now, matching: DateComponents(month: 7, day: 8), matchingPolicy: .nextTime)
        #else
        return nil
        #endif
    }

    /// Gemessener Rand der Beispielkarte sample-1.jpg (54 und 42 von 945 Pixeln, 46 und 50 von 1.320).
    static let demoGuides = CenteringGuides(left: 54.0 / 945, right: 42.0 / 945, top: 46.0 / 1_320, bottom: 50.0 / 1_320)

    /// Freie Sätze der Beispiele in der Sprache der App.
    static func localized(_ analysis: CardAnalysis) -> CardAnalysis {
        var copy = analysis
        copy.condition.flaws = [T("demo.flaw")]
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

    /// Beispiel-Marktpreis im Vorführmodus; die Quelle heißt sichtbar „Beispiel-Datenbank“.
    static var demoQuote: LiveQuote { quote(96, at: .now) }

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

    static var demoCut: CardCut? {
        guard let card = photo("sample-1").flatMap({ UIImage(data: $0) }) else { return nil }
        return CardCut(card: card, corners: demoCorners.compactMap { UIImage(data: $0) })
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
    }

    /// Erfundene Karten mit selbst erstellten Bildern: keine echten Karten, keine Marken. Neueste zuerst.
    static let samples: [Sample] = [
        Sample(image: 1, name: "Pharos Ignis", number: "112/180", holo: true, paid: 60, storage: "toploader", market: 96),
        Sample(image: 6, name: "Mons Albus", number: "116/180", holo: true, market: 34),
        Sample(image: 3, name: "N° 9 Rookie", set: "Liga 96/97", number: "45", game: "sports", paid: 35, own: 43),
        Sample(image: 5, name: "Crystallum", number: "113/180", grade: "excellent", paid: 4, storage: "binder", market: 7),
        Sample(image: 7, name: "Vulcanus", number: "110/180", quantity: 4, storage: "binder", market: 2.2),
        Sample(image: 4, name: "Ventus Viridis", number: "117/180", quantity: 3, storage: "binder", market: 1.4),
        Sample(image: 2, name: "Lacus Stella", number: "114/180", storage: "binder"),
        Sample(image: 8, name: "Flammula", number: "109/180", quantity: 2, storage: "binder"),
        Sample(image: 9, name: "N° 1", set: "Liga 98/99", number: "12", game: "sports", grade: "good", storage: "binder", isOpen: true)
    ]

    /// Karten des Nutzers ohne Abo auf der Bezahlseite, neueste zuerst.
    static let freeSampleNames = ["Crystallum", "Flammula", "N° 1", "N° 9 Rookie"]

    /// Marktwert der vier Karten mit Verlauf (heute 54 €) vor fünf bis null Monaten.
    static let monthlyShares: [Double] = [48, 49.5, 49.2, 52, 51.4, 54].map { $0 / 54 }

    /// Setzt für Bildschirmfotos genau die Beispieldaten ein. Vorhandene Stücke werden ersetzt, damit zwei Fotos
    /// hintereinander nie gemischte Daten zeigen. In der Fassung für den App Store geschieht hier nichts.
    static func seedIfRequested(context: ModelContext, badges: BadgeStore) {
        #if DEBUG
        guard isOn("seedDemo") || isOn("shotEmpty") else { return }
        seed(isOn("shotEmpty") ? [] : showsFreeUsed ? freeSamples : samples, context: context, badges: badges)
        #endif
    }

    static var freeSamples: [Sample] { freeSampleNames.compactMap { name in samples.first { $0.name == name } } }

    /// Ohne Karten bleibt die Sammlung ganz leer, sonst liegt auch die Beispielmünze darin.
    static func seed(_ chosen: [Sample], context: ModelContext, badges: BadgeStore) {
        for card in (try? context.fetch(FetchDescriptor<CollectedCard>())) ?? [] { context.delete(card) }
        for coin in (try? context.fetch(FetchDescriptor<CollectedCoin>())) ?? [] { context.delete(coin) }
        badges.reset()
        defer { try? context.save() }
        guard !chosen.isEmpty, let demo = demoAnalysis else { return }
        for (index, sample) in chosen.enumerated() {
            insert(sample, index: index, demo: demo, context: context)
        }
        if let analysis = demoCoin {
            let coin = CollectedCoin(analysis: localized(analysis), photo: photo("demo-coin"))
            coin.createdAt = Date(timeIntervalSinceNow: -5 * 86_400)
            coin.ownPrice = 9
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
        analysis.searchQuery = ""
        // Ohne Schätzung: Die App zeigt keine.
        analysis.price = PriceEstimate(low: 0, typical: 0, high: 0, currency: "EUR")
        if sample.isOpen {
            analysis.identificationConfidence = "low"
            analysis.alternatives = [CardCandidate(name: sample.name, setName: sample.set, number: "72", variant: T("demo.variant"))]
        }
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
        card.forTrade = ["Vulcanus", "Ventus Viridis"].contains(sample.name)
        card.identityConfirmed = !sample.isOpen
        if sample.market > 0 {
            // Die Hauptkarte ist gerade erst dazugekommen; die anderen haben einen Verlauf aus derselben Beispiel-Quelle.
            let months = isMain ? 1 : monthlyShares.count
            for (offset, share) in monthlyShares.suffix(months).enumerated() {
                let monthsAgo = months - 1 - offset
                let date = monthsAgo == 0 ? Date(timeIntervalSinceNow: -60)
                    : Calendar.current.date(byAdding: .month, value: -monthsAgo, to: .now) ?? .now
                card.apply(quote(sample.market * share, at: date))
            }
        }
        if sample.own > 0 {
            card.ownPrice = sample.own
            card.ownPriceAt = Date(timeIntervalSinceNow: -2 * 86_400)
        }
        context.insert(card)
    }
}
