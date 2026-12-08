import Foundation

// Paket WW-0093 (Vorarbeit zu WW-0081, Weg 2: eBay über die offizielle Sell-Schnittstelle). Nur Bausteine ohne Oberfläche:
// Anfragen aus einem Teil bauen (Inventory Item, Offer, Publish), Zustands-Tabelle, Ablauf über eine austauschbare Leitung.
// Es gibt hier KEINE echte Leitung ins Netz und keine Schlüssel: Ohne Zeichen (Token) und Leitung ist das Ergebnis ehrlich
// „eBay noch nicht verfügbar“. Anmeldung (OAuth), Code-Tausch über den Vermittler und die Oberfläche folgen in WW-0081.
// Grundlage: docs/branche/zugang2/Wiederwert-assistent-schnittstellen.md (Teil C.2, D.2) und
// docs/branche/zugang2/Wiederwert-weitergabe-automatisch.md (WW-0080) auf cznay1.
//
// Ehrlichkeit: Titel und Text kommen aus `BoerseItemFacts` (Belegregel wie beim Kopier-Assistenten). Marke und Größe gehen
// nur mit, wenn sie belegt oder bestätigt sind. Was an der eBay-Seite nicht belegt ist (Zustands-Werte für Kleidung,
// Namen der Merkmale auf EBAY_DE), steht in `unverified` und muss vor dem Start in der Sandbox geprüft werden.

enum EbaySell {
    static let marketplaceID = "EBAY_DE"
    static let contentLanguage = "de-DE"
    /// eBay erlaubt höchstens 80 Zeichen im Titel.
    static let titleLimit = 80
    static let basePath = "/sell/inventory/v1"

    /// Noch nicht belegt; vor dem Start in der eBay-Sandbox prüfen.
    static let unverified: Set<String> = ["conditionValues", "aspectNames", "categoryRequired", "businessPolicies"]

    /// Artikelnummer des Verkäufers (SKU, höchstens 50 Zeichen): fest je Teil, damit ein zweites Senden dasselbe Angebot
    /// ersetzt statt ein zweites anzulegen.
    static func sku(for itemID: UUID) -> String {
        "WW" + itemID.uuidString.replacingOccurrences(of: "-", with: "")
    }

    /// Zustandsstufe der App → Zustandswert der Inventory API (Kleidung). Unbelegt (`conditionValues`): eBay nennt für
    /// Kleidung „Neu mit Etikett“, „Gebraucht – hervorragend“, „Gebraucht – gut“, „Gebraucht – akzeptabel“; die genaue
    /// Zuordnung zu den Werten ist vor dem Start zu prüfen. `nil` = keine sichere Entsprechung, der Nutzer wählt selbst.
    static func condition(grade: String) -> String? {
        switch grade {
        case "new_with_tags": return "NEW"
        case "very_good": return "PRE_OWNED_EXCELLENT"
        case "good": return "USED_EXCELLENT"
        case "fair": return "PRE_OWNED_FAIR"
        default: return nil
        }
    }

    // MARK: Inhalte der Anfragen

    struct Price: Encodable, Equatable {
        let value: String
        let currency: String
    }

    struct InventoryItem: Encodable, Equatable {
        struct Product: Encodable, Equatable {
            let title: String
            let description: String
            let aspects: [String: [String]]
            let imageUrls: [String]
        }
        struct Availability: Encodable, Equatable {
            struct ShipTo: Encodable, Equatable { let quantity: Int }
            let shipToLocationAvailability: ShipTo
        }
        let product: Product
        let condition: String?
        let conditionDescription: String?
        let availability: Availability
    }

    struct Offer: Encodable, Equatable {
        struct PricingSummary: Encodable, Equatable { let price: Price }
        let sku: String
        let marketplaceId: String
        let format: String
        let availableQuantity: Int
        let categoryId: String?
        let listingDescription: String
        let pricingSummary: PricingSummary
    }

    /// Preis als Text mit Punkt und zwei Stellen, wie eBay ihn erwartet („12.50“).
    static func priceText(_ price: Double) -> String {
        let cents = Int((price * 100).rounded())
        return String(format: "%d.%02d", cents / 100, cents % 100)
    }

    static func inventoryItem(facts: BoerseItemFacts, quantity: Int, imageURLs: [String]) -> InventoryItem {
        var aspects: [String: [String]] = [:]
        // Namen der Merkmale auf EBAY_DE unbelegt (`aspectNames`).
        if !facts.brand.isEmpty { aspects["Marke"] = [facts.brand] }
        if !facts.size.isEmpty { aspects["Größe"] = [facts.size] }
        let title = String(facts.title.trimmingCharacters(in: .whitespacesAndNewlines).prefix(titleLimit))
        return InventoryItem(
            product: .init(title: title, description: facts.description, aspects: aspects, imageUrls: imageURLs),
            condition: condition(grade: facts.conditionGrade),
            conditionDescription: condition(grade: facts.conditionGrade) == "NEW" ? nil : facts.conditionText,
            availability: .init(shipToLocationAvailability: .init(quantity: max(quantity, 1))))
    }

    /// Angebot zum Festpreis; ohne eigenen Preis gibt es keins (`nil`): eBay verlangt einen Preis.
    static func offer(sku: String, facts: BoerseItemFacts, quantity: Int, currency: String = "EUR", categoryID: String?) -> Offer? {
        guard let price = facts.price, price > 0 else { return nil }
        return Offer(sku: sku, marketplaceId: marketplaceID, format: "FIXED_PRICE", availableQuantity: max(quantity, 1),
                     categoryId: categoryID, listingDescription: facts.description,
                     pricingSummary: .init(price: Price(value: priceText(price), currency: currency)))
    }

    // MARK: Ablauf

    struct Request: Equatable {
        let method: String
        let path: String
        let body: Data?
        var headers: [String: String] { ["Content-Type": "application/json", "Content-Language": EbaySell.contentLanguage] }
    }

    /// Austauschbare Leitung. In dieser Fassung gibt es nur die Attrappe der Tests; die echte kommt mit WW-0081.
    protocol Line {
        func send(_ request: Request, token: String) async throws -> (status: Int, body: Data)
    }

    enum Step: String, Equatable { case inventoryItem, offer, publish }

    enum Outcome: Equatable {
        /// Keine Verbindung (kein Zeichen oder keine Leitung): ehrlich „eBay noch nicht verfügbar“.
        case notAvailable
        /// Kein eigener Preis: eBay braucht einen.
        case needsPrice
        /// Ein Schritt ist gescheitert (Status der Antwort, 0 = keine Antwort).
        case failed(Step, status: Int)
        /// Veröffentlicht, mit Angebots- und Anzeigen-Kennung von eBay.
        case published(offerID: String, listingID: String)
    }

    /// Anlegen → Angebot → Veröffentlichen. Wird nur aufgerufen, wenn der Nutzer selbst „Bei eBay veröffentlichen“ tippt
    /// (Oberfläche in WW-0081); dieser Baustein entscheidet nichts von selbst.
    static func publish(facts: BoerseItemFacts, itemID: UUID, quantity: Int = 1, imageURLs: [String] = [],
                        categoryID: String? = nil, token: String?, line: Line?) async -> Outcome {
        guard let token, !token.isEmpty, let line else { return .notAvailable }
        let sku = sku(for: itemID)
        guard let offer = offer(sku: sku, facts: facts, quantity: quantity, categoryID: categoryID) else { return .needsPrice }
        let encoder = JSONEncoder()
        encoder.outputFormatting = [.sortedKeys]
        var step = Step.inventoryItem
        do {
            let item = try encoder.encode(inventoryItem(facts: facts, quantity: quantity, imageURLs: imageURLs))
            let put = try await line.send(Request(method: "PUT", path: "\(basePath)/inventory_item/\(sku)", body: item), token: token)
            guard (200..<300).contains(put.status) else { return .failed(.inventoryItem, status: put.status) }
            step = .offer
            let created = try await line.send(Request(method: "POST", path: "\(basePath)/offer", body: try encoder.encode(offer)),
                                              token: token)
            guard (200..<300).contains(created.status), let offerID = value("offerId", in: created.body) else {
                return .failed(.offer, status: created.status)
            }
            step = .publish
            let published = try await line.send(Request(method: "POST", path: "\(basePath)/offer/\(offerID)/publish", body: nil),
                                                 token: token)
            guard (200..<300).contains(published.status), let listingID = value("listingId", in: published.body) else {
                return .failed(.publish, status: published.status)
            }
            return .published(offerID: offerID, listingID: listingID)
        } catch {
            return .failed(step, status: 0)
        }
    }

    private static func value(_ key: String, in body: Data) -> String? {
        (try? JSONSerialization.jsonObject(with: body) as? [String: Any])?[key] as? String
    }
}
