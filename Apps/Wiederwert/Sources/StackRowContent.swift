import Foundation
import PhotoCore

/// Paket WW-0008 (Bauplan WW-7): Inhalt einer Stapel-Zeile der nahen Fassung, aufgebaut wie „meine Inserate“:
/// Foto links, Titel, Preis (oder „Preis offen“), Stand und die eine nächste Aufgabe.
/// Rein rechnend aus einem Teil, damit ein Test ihn ohne Oberfläche prüfen kann. Alle Regeln kommen aus `Selling`
/// (Belegregel beim Titel, Nr. 37/38 beim Preis), hier wird nichts neu entschieden.
struct StackRowContent: Equatable {
    let id: UUID
    let photo: Data?
    let title: String
    /// Bestätigter Inseratspreis, beim verkauften Teil der erzielte Erlös, sonst „Preis offen“ oder „Ohne Preis“.
    /// `nil`, wenn die Preisanzeige aus ist (dann steht nirgends ein Preis).
    let price: String?
    /// Der Preis ist noch offen (nur Orientierung oder noch gar keiner): Zeile zeigt „Preis offen“ in Orange.
    let priceOpen: Bool
    /// Stand, z. B. „Inserat fertig“ oder „Online“.
    let status: String
    /// Die eine nächste Aufgabe; `nil`, wenn das Teil abgeschlossen ist.
    let nextTask: String?
    /// Offen (Messlatte Nr. 37): Aufgabe in Orange.
    let isOpen: Bool
    /// „Als verkauft eintragen“ gibt es nur für Teile, die online sind (wie im Verkaufs-Fahrplan).
    let canMarkSold: Bool

    init(item: ClosetItem, showPrice: Bool) {
        id = item.id
        photo = item.photo
        title = Selling.safeTitle(of: item)
        let currency = item.analysis?.price.normalized.currency ?? "EUR"
        let price = Self.priceText(of: item, showPrice: showPrice, currency: currency)
        self.price = price.text
        priceOpen = price.open
        status = Selling.stackTitle(of: item, showPrice: showPrice)
        nextTask = Selling.taskTitle(of: item, showPrice: showPrice)
        isOpen = Selling.isOpenInStack(item, showPrice: showPrice)
        canMarkSold = Self.canMarkSold(item)
    }

    static func canMarkSold(_ item: ClosetItem) -> Bool { item.stage == .listed }

    /// Preiszeile. Eine nur geschätzte Zahl steht hier nie (Nr. 38): dann heißt es „Preis offen“.
    /// WW-0267 (`ownAlways`, nur neuer Ablauf): eigene Angaben (bestätigter Preis, Erlös) auch ohne Preis-Orientierung,
    /// passend zu den Werten der Übersicht; alles aus der Orientierung („Preis offen“, Spannen) weiter nur mit `showPrice`.
    static func priceText(of item: ClosetItem, showPrice: Bool, currency: String,
                          ownAlways: Bool = NewFlow.isOn) -> (text: String?, open: Bool) {
        guard showPrice || ownAlways else { return (nil, false) }
        if item.stage.isSold {
            return item.soldPrice > 0 ? (Money.format(item.soldPrice, currency: currency), false) : (nil, false)
        }
        if let entry = Selling.stackPrice(of: item) {
            return (Money.format(entry.price, currency: currency), false)
        }
        guard showPrice else { return (nil, false) }
        if PriceOrigin(rawValue: item.priceOrigin) == PriceOrigin.none {
            return (T("stack.row.noPrice"), false)
        }
        return (T("stack.row.priceOpen"), true)
    }
}
