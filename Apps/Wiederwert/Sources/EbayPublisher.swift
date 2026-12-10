import Foundation

// Paket WW-0100 (auf WW-0081, WW-0085, WW-0093): ein Tipp „Bei eBay veröffentlichen“. Reiner Ablauf ohne Netz:
// Zeichen bei Bedarf erneuern → Fotos hochladen → Anlegen, Angebot, Veröffentlichen (`EbaySell`) → Anzeige am Teil.
// UNGEPRÜFT BIS SANDBOX: Antworten der eBay-Schnittstellen (Media API, Sell Inventory) sind nach Dokumentation nachgebildet,
// nicht am echten Konto geprüft. Ohne eBay-Schlüssel bleibt alles unsichtbar (`EbayConnect.state`).

/// Lädt ein Foto zu eBay hoch und gibt die Bild-Adresse bei eBay zurück. Austauschbar für Tests.
protocol EbayImageUploader {
    func hostImage(_ jpeg: Data, token: String) async throws -> String
}

enum EbayPublisher {
    /// eBay nimmt höchstens 24 Bilder; Wiederwert hat je Teil höchstens 10.
    static let maxImages = ItemPhotos.maxPhotos

    enum Outcome: Equatable {
        case notConnected
        case needsPrice
        case photoFailed
        case failed(EbaySell.Step, status: Int)
        case published(listingID: String, url: URL)
    }

    /// Adresse der Anzeige bei eBay.de (feste Form, nur die Nummer).
    static func listingURL(_ listingID: String) -> URL? { URL(string: "https://www.ebay.de/itm/\(listingID)") }

    /// Gültiges Zugriffs-Zeichen: das vorhandene, sonst erneuert (und gespeichert über `save`).
    static func accessToken(_ token: EbayConnect.Token?, now: Date, exchange: EbayConnect.Exchange,
                            save: (EbayConnect.Token) -> Void) async -> String? {
        guard let token, token.connected(now: now) else { return nil }
        if token.accessValid(now: now) { return token.accessToken }
        guard let renewed = try? await exchange.refreshed(token, now: now) else { return nil }
        save(renewed)
        return renewed.accessToken
    }

    /// Ganzer Ablauf für ein Teil. `photos`: Fotos in Reihenfolge (Hauptfoto zuerst).
    static func publish(facts: BoerseItemFacts?, itemID: UUID, photos: [Data], quantity: Int, token: String?,
                        uploader: EbayImageUploader, line: EbaySell.Line) async -> Outcome {
        guard let token, !token.isEmpty else { return .notConnected }
        guard let facts, (facts.price ?? 0) > 0 else { return .needsPrice }
        var urls: [String] = []
        for photo in photos.prefix(maxImages) {
            guard let url = try? await uploader.hostImage(photo, token: token) else { return .photoFailed }
            urls.append(url)
        }
        switch await EbaySell.publish(facts: facts, itemID: itemID, quantity: quantity, imageURLs: urls, token: token, line: line) {
        case .published(_, let listingID):
            guard let url = listingURL(listingID) else { return .failed(.publish, status: 0) }
            return .published(listingID: listingID, url: url)
        case .needsPrice: return .needsPrice
        case .notAvailable: return .notConnected
        case .failed(let step, let status): return .failed(step, status: status)
        }
    }

    /// Ergebnis am Teil festhalten: Anzeige mit Nummer und Link, Häkchen „eingestellt“ bei eBay.
    static func record(_ outcome: Outcome, on item: ClosetItem, now: Date) {
        guard case .published(let listingID, let url) = outcome else { return }
        // WW-0194: von eBay selbst bestätigt (Schnittstelle), darum Herkunft „laut eBay“.
        item.listings = BoerseListings.setting(item.listings, .ebay, status: .listed, now: now, externalID: listingID, url: url,
                                               origin: .boerse)
        item.listedBoersenRaw = BoerseListed.setting(item.listedBoersenRaw, .ebay, listed: true)
    }
}
