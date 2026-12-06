import Foundation
import PhotoCore

/// Paket WW-0006 (Bauplan WW-5): Vorschau „wie für Käufer“, nur hinter `NewSurface.isOn`.
/// Das Modell wird allein aus `HandoverPayload` gebaut, also aus genau den Daten, die beim Teilen übergeben werden.
/// Es erfindet nichts dazu: Titel, Text, Foto und Plattform sind die des Payloads, unverändert.
struct ListingPreview: Equatable {
    let platform: ListingPlatform
    let title: String
    /// Inseratstext wie geteilt (Preis- und Versandzeile stehen darin).
    let text: String
    let photo: Data?
    /// WW-0040: alle Fotos, die mitgehen (das erste ist `photo`); Vorschau und Teilen zeigen dieselbe Liste.
    let photos: [Data]
    let gaps: [PlatformGap]
    /// Nur zur Anzeige hervorgehoben; der Preis selbst steht schon im Text des Payloads.
    let priceText: String?
    /// WW-0015: kurzer Gebührenhinweis dieser Plattform, nur aus `PriceStep.keepLine` („Dir bleiben“); `nil` = keiner.
    let feeNote: String?

    init(payload: HandoverPayload, priceText: String? = nil, feeNote: String? = nil, morePhotos: [Data] = []) {
        platform = payload.platform
        title = payload.title
        text = payload.text
        photo = payload.photo
        photos = ListingPreview.allPhotos(main: payload.photo, more: morePhotos)
        gaps = payload.gaps
        self.priceText = priceText
        self.feeNote = feeNote
    }

    /// Hauptfoto zuerst, danach die weiteren, höchstens `ResultForm.maxPhotos`. Ohne Hauptfoto gibt es keine Fotos.
    static func allPhotos(main: Data?, more: [Data]) -> [Data] {
        guard let main else { return [] }
        return Array(([main] + more).prefix(ResultForm.maxPhotos))
    }

    /// Derselbe Text wie `HandoverPayload.shareText`.
    var shareText: String { title + "\n\n" + text }

    /// Zeigt die Vorschau genau den Inhalt dieser Übergabe?
    func matches(_ payload: HandoverPayload) -> Bool {
        platform == payload.platform && title == payload.title && text == payload.text
            && photo == payload.photo && gaps == payload.gaps
    }

    /// Vorschau nur mit eingeschalteter neuer Oberfläche und nur, wenn es einen Inhalt zum Zeigen gibt.
    /// Sonst teilt der Knopf wie bisher direkt.
    static func opens(surfaceOn: Bool, hasPayload: Bool) -> Bool { surfaceOn && hasPayload }

    /// WW-0015: Gebührenhinweis je Plattform. Keine eigene Rechnung: derselbe Wert wie „Dir bleiben“ (`PriceStep.keepLine`),
    /// mit Stand der Gebühren. Ohne bestätigten Preis (Messlatte Nr. 37) steht nur der neutrale Satz, nie ein Betrag;
    /// bei „ohne Preis“ oder ausgeblendetem Preis steht nichts (Nr. 38: keine Scheinzahl).
    static func feeNote(decision: PriceDecision?, platform: ListingPlatform, selection: ShippingSelection,
                        currency: String = "EUR", showPrice: Bool = true) -> String? {
        guard showPrice else { return nil }
        if let keep = PriceStep.keepLine(decision, platform: platform, selection: selection, currency: currency) {
            return T("preview.fee", keep.text, Marketplaces.feesAsOf)
        }
        return PriceStep.isOpen(decision) ? T("check.proceeds.afterConfirm") : nil
    }
}
