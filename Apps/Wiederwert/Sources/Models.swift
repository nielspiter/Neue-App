import Foundation
import SwiftData
import PhotoCore

/// Antwort der KI (Format im Proxy unter recipes/resale.ts).
struct ResaleAnalysis: Codable, Equatable {
    var isFashionItem: Bool
    var item: ItemFacts
    var brandConfidence: String
    var condition: Condition
    var price: PriceEstimate
    var markets: [MarketQuote]
    var bestMarket: String
    var listing: ListingText
    var tips: [String]
    var searchQuery: String
    var note: String
    // Neu seit Rezept-Stand 28.11. (optional, damit ältere Antworten weiter lesbar sind).
    var brandClues: [String]? = nil
    var materialBasis: String? = nil
    var tagsAttached: Bool? = nil
    /// Nur ein Ausschnitt (Stoff, Mangel, Etikett) zu sehen, kein Foto vom ganzen Teil.
    var closeUp: Bool? = nil
    var luxurySuspected: Bool? = nil
    var newPrice: Double? = nil
    var notable: String? = nil
    var askingPriceSeen: Double? = nil
    var priceReason: String? = nil
    var evidence: FactEvidence? = nil
    /// Herkunft der Zahl: "table" (feste Tabelle), "model" (Schätzung der KI), "unclear" (Wert unklar). `nil` = ältere Antwort.
    var priceSource: String? = nil
    /// Bekannte Modellreihe, nur mit Fundstelle im Foto (evidence.model). Hebt den Preis nicht, dient der Suche nach Vergleichsverkäufen.
    var knownModel: String? = nil
    /// Gruppe des Teils aus der Preistabelle (z. B. "jacket_coat"); dient nur dem Vorschlag der Paketgröße. `nil` = ältere Antwort.
    var itemGroup: String? = nil
    /// WW-0090: eigene Fassung von Titel und Text je Marktplatz (Schlüssel wie `ListingPlatform.rawValue`). `nil` = ältere Antwort.
    var listingVariants: [String: ListingVariant]? = nil
    /// Zustandsstufe, für die der Preis geschätzt wurde, wenn der Verkäufer danach eine andere gewählt hat (nur lokal, FM1).
    /// `nil` = der Preis gilt für `condition.grade`.
    var pricedGrade: String? = nil

    enum CodingKeys: String, CodingKey {
        case isFashionItem = "is_fashion_item", item, brandConfidence = "brand_confidence", condition, price, markets
        case bestMarket = "best_market", listing, tips, searchQuery = "search_query", note
        case brandClues = "brand_clues", materialBasis = "material_basis", tagsAttached = "tags_attached", closeUp = "close_up"
        case luxurySuspected = "luxury_suspected", newPrice = "new_price", notable, askingPriceSeen = "asking_price_seen", priceReason = "price_reason", evidence, priceSource = "price_source", knownModel = "known_model"
        case itemGroup = "item_group", listingVariants = "listing_variants", pricedGrade = "priced_grade"
    }

    /// Echtheit prüfen lassen, bevor verkauft wird.
    var needsAuthenticityCheck: Bool { luxurySuspected == true }

    /// Brauchbar heißt: Kleidungsstück erkannt und ein Preis größer null. Selbst ausgefüllte Teile haben keine Schätzung und sind
    /// trotzdem vollständig (`ManualItem`).
    var isUsable: Bool { isFashionItem && (!price.isZero || isOwnEntry) }
}

/// Woran die KI jede Angabe erkannt hat (leer = nicht erkennbar).
struct FactEvidence: Codable, Equatable {
    var kind: String?
    var brand: String?
    var size: String?
    var material: String?
    var model: String?
}

struct ItemFacts: Codable, Equatable {
    var title: String
    var brand: String
    var category: String
    var size: String
    var color: String
    var material: String
    var audience: String
}

struct Condition: Codable, Equatable {
    var grade: String
    var flaws: [String]
    var summary: String

    /// 1 (stark getragen) bis 5 (neu mit Etikett).
    var stars: Int {
        switch grade {
        case "new_with_tags": return 5
        case "very_good": return 4
        case "good": return 3
        case "fair": return 2
        default: return 1
        }
    }

    var title: String { T("condition.\(["new_with_tags", "very_good", "good", "fair", "poor"].contains(grade) ? grade : "good")") }
}

/// WW-0090: Titel und Text für einen Marktplatz (gleiche Belegregel wie `listing`, im Vermittler schon geprüft).
struct ListingVariant: Codable, Equatable {
    var title: String
    var description: String
    /// WW-0116: Kategorie-Vorschlag der KI für diese Börse (unbelegt); fehlt bei älteren Antworten.
    var category: String? = nil
}

struct ListingText: Codable, Equatable {
    var title: String
    var description: String
    var hashtags: [String]

    /// Text zum Einfügen in ein Inserat.
    var fullText: String {
        let tags = hashtags.map { "#" + $0.replacingOccurrences(of: " ", with: "") }.joined(separator: " ")
        return [description, tags].filter { !$0.isEmpty }.joined(separator: "\n\n")
    }
}

/// Wie weit der Verkauf eines Teils ist.
enum SaleStage: Int, CaseIterable, Comparable {
    /// Bewertet, Preis noch nicht festgelegt.
    case valued = 0
    /// Preis festgelegt, Inserat noch nicht online.
    case priced = 1
    /// Inserat ist online.
    case listed = 2
    /// Verkauft, noch nicht verschickt.
    case sold = 3
    /// Verschickt bzw. übergeben: abgeschlossen.
    case done = 4

    static func < (lhs: SaleStage, rhs: SaleStage) -> Bool { lhs.rawValue < rhs.rawValue }

    var isSold: Bool { self >= .sold }
}

/// Herkunft des Inseratspreises.
enum PriceOrigin: String {
    /// own: eingetippt; orientation: alt, ungeprüft übernommen (nur Altbestand/Belegbild, bleibt offen);
    /// chosen: Mitte der Orientierung bewusst mit einem Tipp als eigenen Preis gesetzt (Astra 4, E5);
    /// lastSale: wie ein eigener Verkauf; none: bewusst ohne Preis weiter (Teil hängt nicht in „zu prüfen“).
    case own, orientation, chosen, lastSale, none

    /// Ein aus der Orientierung übernommener Preis ist nicht bestätigt.
    var isConfirmed: Bool { self != .orientation }
    var label: String { T("result.ownPrice.origin.\(rawValue)") }
}

/// Ein Kleidungsstück mit Bewertung und Verkaufs-Fahrplan. Liegt nur auf dem iPhone.
@Model
final class ClosetItem {
    var id: UUID = UUID()
    var createdAt: Date = Date()
    var title: String = ""
    var brand: String = ""
    var analysisData: Data?
    /// Das Originalfoto des Teils. Es bleibt immer gespeichert, auch wenn ein freigestelltes Bild dazukommt (W-A9).
    @Attribute(.externalStorage) var photo: Data?
    /// Freigestelltes Bild aus dem Fotostudio: nur zusätzlich, nie anstelle des Originals.
    @Attribute(.externalStorage) var studioPhoto: Data?
    /// Der Verkäufer hat das freigestellte Bild für die Übergabe gewählt. Standard: das Original.
    var useStudioPhoto: Bool = false
    /// DA-Z2-0013: zugeschnittene Fassung des Originals, nur zusätzlich (W-A9). `nil` = nicht zugeschnitten; Zurücksetzen löscht sie.
    @Attribute(.externalStorage) var croppedPhoto: Data?
    var stageRaw: Int = 0
    var strategyRaw: String = "fair"
    /// Preis, zu dem das Teil inseriert wird.
    var askingPrice: Double = 0
    /// Woher der Inseratspreis kommt (`PriceOrigin`): leer oder "own" = vom Verkäufer eingetippt, "orientation" = aus grober
    /// Orientierung übernommen (bleibt in der App als ungefähr gekennzeichnet, Messlatte Nr. 37), "lastSale" = wie ein eigener Verkauf.
    var priceOrigin: String = ""
    /// Gewählter Marktplatz (Kennung wie "vinted").
    var marketplace: String = ""
    var listedAt: Date?
    var soldAt: Date?
    var soldPrice: Double = 0
    var shippedAt: Date?
    /// Zeitpunkt, an dem das vom Verkäufer bestätigte Inserat zum ersten Mal kopiert wurde (Pilot-Messung, nur lokal).
    var listingReadyAt: Date?
    /// Paketgröße, die der Verkäufer gewählt hat (`ParcelSize`); leer = noch nicht gewählt.
    var parcelSize: String = ""
    /// „Versand inklusive“: Der Verkäufer trägt das Porto (nur Kleinanzeigen und eBay).
    var shippingIncluded: Bool = false
    /// Angaben, die der Verkäufer am Teil bestätigt hat (Kennungen wie "kind", "material"), mit Komma getrennt.
    /// Nur damit darf eine unsichere Angabe (Material, Marke) im Titel und in der Stapelzeile stehen (Astra 4, E2).
    var confirmedFactsRaw: String = ""
    /// WW-0005: Preisart (`PriceKind`: fixed, negotiable, giveaway); leer = keine (ältere Teile, Text wie bisher).
    var priceKindRaw: String = ""
    /// DA-Z2-0012: Menge (gleiche Teile mehrfach). Standard 1; ältere Teile bleiben bei 1. Zählt nur mit `NewSurface.isOn`.
    var quantity: Int = 1
    /// DA-Z2-0012: Maße in cm, nur vom Verkäufer eingetragen; 0 = nicht angegeben (nie geschätzt).
    var lengthCm: Double = 0
    var widthCm: Double = 0
    var heightCm: Double = 0
    /// DA-Z2-0011: Einkaufspreis, freiwillig, nur lokal am Teil (0 = nicht eingetragen). Geht nie in eine Anfrage, ein Inserat oder die CSV;
    /// er speist nur den Gewinn unter Einnahmen (`EarningsPeriods`).
    var purchasePrice: Double = 0
    /// DA-Z2-0014: Plattformen, auf denen das Teil beim Verkauf zusätzlich noch online war (Kennungen wie "ebay", mit Komma getrennt).
    /// Nur lokal; mit Standardwert, damit ältere Daten ohne Verlust weiterlaufen (leichte Migration).
    var onlinePlatformsRaw: String = ""
    /// Plattform, auf der verkauft wurde (leer = nicht angegeben, dann gilt `marketplace`).
    var soldPlatformRaw: String = ""
    /// Plattformen, bei denen der Verkäufer „dort gelöscht“ abgehakt hat.
    var removedPlatformsRaw: String = ""
    /// WW-0071: Börsen, bei denen der Verkäufer „eingestellt“ abgehakt hat (Kennungen `Boerse.ID`, mit Komma getrennt).
    /// Nur lokal; mit Standardwert, damit ältere Daten ohne Verlust weiterlaufen (leichte Migration wie WW-0062).
    var listedBoersenRaw: String = ""
    /// WW-0085: Anzeigen je Börse (`BoerseListing`) als ein Block; `nil` = noch keine gespeichert (ältere Teile: abgeleitet).
    /// Nur lokal; mit Standardwert (leichte Migration wie WW-0062).
    var listingsData: Data? = nil
    /// WW-0077: alle Fotos der Aufnahme (bis 10, verkleinert auf 2048 Pixel, `ItemPhotos`), als ein Block. `nil` = keine
    /// gespeichert (ältere Teile, alte Oberfläche). Nur lokal; mit Standardwert (leichte Migration wie WW-0062).
    @Attribute(.externalStorage) var scanPhotosData: Data? = nil

    /// WW-0110: leeres Teil zum Einlesen einer Sicherung; alle Felder schreibt danach `StackBackup.Item.write(to:)`.
    init(restoringID id: UUID) {
        self.id = id
    }

    init(analysis: ResaleAnalysis, photo: Data?, strategy: PriceStrategy) {
        // Belegregel: Schon der gespeicherte Name nennt kein unbelegtes Material und keine unbelegte Marke.
        self.title = Selling.safeTitle(analysis)
        self.brand = analysis.item.brand
        self.analysisData = try? JSONEncoder().encode(analysis)
        self.photo = photo
        self.strategyRaw = strategy.rawValue
        self.marketplace = analysis.bestMarket
    }

    var analysis: ResaleAnalysis? {
        analysisData.flatMap { try? JSONDecoder().decode(ResaleAnalysis.self, from: $0) }
    }

    var stage: SaleStage {
        get { SaleStage(rawValue: stageRaw) ?? .valued }
        set { stageRaw = newValue.rawValue }
    }

    var strategy: PriceStrategy {
        get { PriceStrategy(rawValue: strategyRaw) ?? .fair }
        set { strategyRaw = newValue.rawValue }
    }

    var confirmedFacts: Set<String> {
        get { Set(confirmedFactsRaw.split(separator: ",").map(String.init)) }
        set { confirmedFactsRaw = newValue.sorted().joined(separator: ",") }
    }

    /// Foto für die Übergabe: das Original, außer der Verkäufer hat das freigestellte Bild gewählt (und es gibt eines).
    /// Mit Zuschnitt (DA-Z2-0013) die zugeschnittene Fassung statt des Originals; das freigestellte Bild geht vor.
    var handoverPhoto: Data? { useStudioPhoto ? (studioPhoto ?? croppedPhoto ?? photo) : (croppedPhoto ?? photo) }

    /// Herkunft des Inseratspreises; leer (ältere Teile) zählt als eingetippt.
    var origin: PriceOrigin { PriceOrigin(rawValue: priceOrigin) ?? .own }
}
