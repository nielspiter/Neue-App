import Foundation

/// Paket WW-0006 (Bauplan WW-5): Vorschau „wie für Käufer“, nur hinter `NewSurface.isOn`.
/// Das Modell wird allein aus `HandoverPayload` gebaut, also aus genau den Daten, die beim Teilen übergeben werden.
/// Es erfindet nichts dazu: Titel, Text, Foto und Plattform sind die des Payloads, unverändert.
struct ListingPreview: Equatable {
    let platform: ListingPlatform
    let title: String
    /// Inseratstext wie geteilt (Preis- und Versandzeile stehen darin).
    let text: String
    let photo: Data?
    let gaps: [PlatformGap]
    /// Nur zur Anzeige hervorgehoben; der Preis selbst steht schon im Text des Payloads.
    let priceText: String?

    init(payload: HandoverPayload, priceText: String? = nil) {
        platform = payload.platform
        title = payload.title
        text = payload.text
        photo = payload.photo
        gaps = payload.gaps
        self.priceText = priceText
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
}
