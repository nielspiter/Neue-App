import Foundation

// Paket WW-0070 (Einstell-Assistent Etappe 1a): gemeinsames Datenmodell „Börse“.
// Grundlage für Etappe 1b (WW-0071, Kopier-Knöpfe Feld für Feld): Name, Land, Feld-Reihenfolge, Wörter der Börse für
// Zustand, Versand und Preisart, App-Link und Web-Link. Quelle: docs/branche/zugang2/Wiederwert-assistent-schnittstellen.md
// (Teil C.1, D.2) auf cznay1. eBay ist hier eine Börse wie die anderen (Weg 1): keine Verbindung, keine Anmeldung.
// Vinted, Kleinanzeigen und eBay nutzen die schon vorhandene `ListingPlatform` (Gebühren, Porto, Einstell-Adresse) mit;
// Flinkanzeigen (WW-0089), willhaben, Ricardo und tutti gibt es dort (noch) nicht, sie stehen nur hier.
//
// Ehrlichkeit: Was nicht sicher belegt ist, steht in `unverified` und im Kommentar als
// „unbelegt, vor Start am Gerät prüfen“. Unbekannte Wörter bleiben `nil` statt erfunden; die Kopier-Knöpfe (WW-0071)
// zeigen dann den eigenen Text der App und nicht ein vermeintliches Börsen-Wort.

/// Land, nach dem die Börsen vorausgewählt werden (Region des iPhones).
enum BoerseCountry: String, CaseIterable, Identifiable {
    case de, at, ch

    var id: String { rawValue }
    var name: String {
        switch self {
        case .de: return T("boerse.country.de")
        case .at: return T("boerse.country.at")
        case .ch: return T("boerse.country.ch")
        }
    }

    /// Region des iPhones (z. B. „DE“, „AT“, „CH“) zum Land; andere Regionen oder keine: `nil`.
    static func from(region: String?) -> BoerseCountry? {
        guard let region else { return nil }
        return BoerseCountry(rawValue: region.lowercased())
    }

    /// Land dieses iPhones; außerhalb von DE, AT, CH gilt Deutschland (die App ist auf Deutschland ausgelegt).
    static var current: BoerseCountry { from(region: Locale.current.region?.identifier) ?? .de }
}

/// Ein Feld im Formular der Börse. Die Reihenfolge je Börse steht in `Boerse.fields`.
enum BoerseField: String, CaseIterable {
    case photos, title, category, description, brand, size, condition, color, price, priceKind, shipping, parcelSize, location
}

/// Angaben einer Börse, die noch nicht sicher belegt sind. Vor dem Start im Gerätetest W-12 prüfen.
enum BoerseFact: String, CaseIterable {
    /// Reihenfolge der Felder im Formular.
    case fieldOrder
    /// Wörter für den Zustand.
    case conditionWords
    /// Wörter für Versand und Abholung.
    case shippingWords
    /// Wörter für Verhandlungsbasis, Festpreis, verschenken.
    case priceWords
    /// Öffnet `appLink` die Seite „Artikel einstellen“ in der App der Börse?
    case appLink
    /// Ist die Börse in jedem genannten Land vertreten?
    case countries
}

/// Wörter, wie die Börse sie in ihren Auswahllisten zeigt. `nil` = nicht belegt (nicht erfunden).
struct BoerseWords: Equatable {
    /// Zustandsstufe der App (`ItemCondition.grade`: new_with_tags, very_good, good, fair, poor) → Wort der Börse.
    /// Fehlt eine Stufe, gibt es dafür kein belegtes Gegenstück; der Nutzer wählt dann selbst.
    var condition: [String: String] = [:]
    /// Versand möglich.
    var shipping: String?
    /// Nur Abholung.
    var pickup: String?
    /// Verhandlungsbasis.
    var negotiable: String?
    /// Festpreis.
    var fixedPrice: String?
    /// Zu verschenken.
    var giveaway: String?

    /// Wort der Börse für eine Zustandsstufe der App; `nil` = nicht belegt.
    func conditionWord(grade: String) -> String? { condition[grade] }

    /// Wort der Börse für die Preisart; `nil` = nicht belegt oder keine Preisart.
    func priceWord(_ kind: PriceKind?) -> String? {
        switch kind {
        case .negotiable?: return negotiable
        case .fixed?: return fixedPrice
        case .giveaway?: return giveaway
        case nil: return nil
        }
    }

    /// Wort der Börse für Versand ja/nein; `nil` = nicht belegt oder nicht gewählt.
    func shippingWord(ships: Bool?) -> String? {
        switch ships {
        case true?: return shipping
        case false?: return pickup
        case nil: return nil
        }
    }
}

/// Eine Börse, bei der der Nutzer selbst einstellt (Weg 1: vorbereiten, kopieren, Börsen-App öffnen).
struct Boerse: Identifiable, Equatable {
    /// Feste Kennung; bei Vinted, Kleinanzeigen und eBay gleich `ListingPlatform.rawValue`.
    enum ID: String, CaseIterable {
        case kleinanzeigen, vinted, ebay, flinkanzeigen, willhaben, ricardo, tutti
    }

    let id: ID
    let name: String
    /// Länder, in denen die Börse angeboten wird (für die Auswahl; die Vorauswahl steht in `preselected(for:)`).
    let countries: [BoerseCountry]
    /// Felder in der Reihenfolge des Formulars der Börse (Grundlage der Kopier-Knöpfe in WW-0071).
    let fields: [BoerseField]
    let words: BoerseWords
    /// App-Link: universeller Link. Ist die App der Börse installiert, öffnet sie ihn; sonst öffnet dieselbe Adresse
    /// die Webseite. Nur feste Adressen, nie Daten des Verkäufers.
    let appLink: URL
    /// Web-Link: Startseite der Börse im Browser.
    let webLink: URL
    /// Eintrag der Börsen-App im App Store (Hinweis, wenn die App fehlt); `nil` = Adresse nicht belegt.
    let appStoreLink: URL?
    /// Was noch nicht belegt ist (vor Start am Gerät prüfen).
    let unverified: Set<BoerseFact>

    /// Vorhandene Plattform der App (Gebühren, Porto, Inseratstext), falls es sie gibt.
    var platform: ListingPlatform? { ListingPlatform(rawValue: id.rawValue) }

    /// Alle Börsen in fester Reihenfolge (so stehen sie auch in der Auswahl).
    static let all: [Boerse] = [kleinanzeigen, vinted, ebay, flinkanzeigen, willhaben, ricardo, tutti]

    static func find(_ id: ID) -> Boerse { all.first { $0.id == id }! }

    /// Vorauswahl je Land (Paket WW-0070, Teil D.2): DE Kleinanzeigen, Vinted, eBay; AT willhaben, Vinted, eBay;
    /// CH Ricardo, tutti, Vinted.
    static func preselected(for country: BoerseCountry) -> [ID] {
        switch country {
        case .de: return [.kleinanzeigen, .vinted, .ebay]
        case .at: return [.willhaben, .vinted, .ebay]
        case .ch: return [.ricardo, .tutti, .vinted]
        }
    }

    /// Reihenfolge in der Auswahl: zuerst die Börsen des Landes (wie vorausgewählt), dann die übrigen.
    static func offered(for country: BoerseCountry) -> [Boerse] {
        let first = preselected(for: country)
        return first.map(find) + all.filter { !first.contains($0.id) }
    }

    // MARK: Die Börsen

    /// Kleinanzeigen (DE). App-Store-Eintrag belegt (Quelle A11). „VB“, „Festpreis“ und „Zu verschenken“ belegt
    /// (Bauplan, Offene Punkte Nr. 3; so auch `PriceKind.showsInText`).
    static let kleinanzeigen = Boerse(
        id: .kleinanzeigen, name: "Kleinanzeigen", countries: [.de],
        // Reihenfolge unbelegt, vor Start am Gerät prüfen.
        fields: [.photos, .title, .category, .price, .priceKind, .description, .condition, .shipping, .location],
        words: BoerseWords(
            // Zustandswörter unbelegt, vor Start am Gerät prüfen („Neu“, „Sehr gut“, „Gut“, „In Ordnung“, „Defekt“).
            // „Stark getragen“ (poor) hat kein sicheres Gegenstück: bleibt frei.
            condition: ["new_with_tags": "Neu", "very_good": "Sehr gut", "good": "Gut", "fair": "In Ordnung"],
            // Versandwörter unbelegt, vor Start am Gerät prüfen.
            shipping: "Versand möglich", pickup: "Nur Abholung",
            negotiable: "VB", fixedPrice: "Festpreis", giveaway: "Zu verschenken"),
        appLink: ListingPlatform.kleinanzeigen.sellURL,
        webLink: URL(string: "https://www.kleinanzeigen.de")!,
        appStoreLink: URL(string: "https://apps.apple.com/de/app/id382596778"),
        unverified: [.fieldOrder, .conditionWords, .shippingWords, .appLink])

    /// Vinted (DE, AT, CH). „Sehr gut“ als Zustandswort belegt (Teil C.1); die übrigen Wörter aus Kenntnis der Börse.
    static let vinted = Boerse(
        id: .vinted, name: "Vinted", countries: [.de, .at, .ch],
        // Reihenfolge nach der Hilfeseite „Uploading step by step“ (Quelle A13), unbelegt, vor Start am Gerät prüfen.
        fields: [.photos, .title, .description, .category, .brand, .size, .condition, .color, .price, .parcelSize],
        words: BoerseWords(
            // „Neu mit Etikett“, „Gut“, „Zufriedenstellend“: unbelegt, vor Start am Gerät prüfen.
            // „Neu ohne Etikett“ hat keine Stufe in der App; „Stark getragen“ (poor) bleibt frei.
            condition: ["new_with_tags": "Neu mit Etikett", "very_good": "Sehr gut", "good": "Gut", "fair": "Zufriedenstellend"]),
            // Versand: Vinted versendet immer, ein Auswahlfeld dafür ist nicht belegt. VB/Festpreis: nicht belegt
            // (Bauplan, Offene Punkte Nr. 3). Darum ohne Wörter.
        appLink: ListingPlatform.vinted.sellURL,
        webLink: URL(string: "https://www.vinted.de")!,
        // App-Store-Eintrag unbelegt, vor Start am Gerät prüfen.
        appStoreLink: nil,
        // Vinted in der Schweiz: unbelegt, vor Start am Gerät prüfen (Vorauswahl CH laut Paket WW-0070).
        unverified: [.fieldOrder, .conditionWords, .shippingWords, .priceWords, .appLink, .countries])

    /// eBay (DE, AT, CH), hier nur als Börse wie die anderen (Weg 1), ohne Konto-Verbindung.
    static let ebay = Boerse(
        id: .ebay, name: "eBay", countries: [.de, .at, .ch],
        // Reihenfolge unbelegt, vor Start am Gerät prüfen.
        fields: [.photos, .title, .category, .condition, .brand, .size, .description, .price, .shipping],
        // Zustandswörter hängen bei eBay von der Kategorie ab; Versand- und Preiswörter unbelegt: ohne Wörter.
        words: BoerseWords(),
        appLink: ListingPlatform.ebay.sellURL,
        // ebay.at und ebay.ch gibt es; eine Adresse je Land ist für Etappe 1a nicht nötig (ein eBay-Konto gilt überall).
        webLink: URL(string: "https://www.ebay.de")!,
        appStoreLink: nil,
        unverified: [.fieldOrder, .conditionWords, .shippingWords, .priceWords, .appLink])

    /// willhaben (AT).
    /// WW-0089: Flinkanzeigen (DE), vierte Börse der Deutschland-Fassung (Entscheidung Niels 7.12.: Kleinanzeigen, eBay,
    /// Flinkanzeigen, Vinted). Wählbar, aber nicht vorausgewählt, bis die Anbindung geprüft ist. Belegt ist nur, dass es
    /// eine allgemeine Kleinanzeigen-Seite ist (GIGA, „5 Alternativen zu Kleinanzeigen“, abgerufen 7.12.2026); Formular,
    /// Wörter, App und Länder sind unbelegt, darum alles in `unverified` und keine Börsen-Wörter (Kopier-Knöpfe zeigen
    /// den eigenen Text von Wiederwert). Adresse nur die feste Startseite.
    static let flinkanzeigen = Boerse(
        id: .flinkanzeigen, name: "Flinkanzeigen", countries: [.de],
        // Reihenfolge unbelegt (wie Kleinanzeigen angenommen), vor Start am Gerät prüfen.
        fields: [.photos, .title, .category, .price, .description, .condition, .shipping, .location],
        words: BoerseWords(),
        appLink: URL(string: "https://www.flinkanzeigen.de")!,
        webLink: URL(string: "https://www.flinkanzeigen.de")!,
        appStoreLink: nil,
        unverified: [.fieldOrder, .conditionWords, .shippingWords, .priceWords, .appLink, .countries])

    static let willhaben = Boerse(
        id: .willhaben, name: "willhaben", countries: [.at],
        // Reihenfolge unbelegt, vor Start am Gerät prüfen.
        fields: [.photos, .title, .category, .condition, .description, .price, .shipping, .location],
        // Alle Wörter unbelegt, vor Start am Gerät prüfen: ohne Wörter.
        words: BoerseWords(),
        // Adresse der Seite „Anzeige aufgeben“ unbelegt: bis zur Prüfung die Startseite (öffnet die App, falls sie
        // diese Adresse übernimmt; vor Start am Gerät prüfen).
        appLink: URL(string: "https://www.willhaben.at")!,
        webLink: URL(string: "https://www.willhaben.at")!,
        appStoreLink: nil,
        unverified: [.fieldOrder, .conditionWords, .shippingWords, .priceWords, .appLink])

    /// Ricardo (CH).
    static let ricardo = Boerse(
        id: .ricardo, name: "Ricardo", countries: [.ch],
        // Reihenfolge unbelegt, vor Start am Gerät prüfen.
        fields: [.photos, .title, .category, .condition, .description, .price, .shipping],
        // Alle Wörter unbelegt, vor Start am Gerät prüfen: ohne Wörter.
        words: BoerseWords(),
        // Adresse der Seite „Verkaufen“ unbelegt: bis zur Prüfung die Startseite.
        appLink: URL(string: "https://www.ricardo.ch")!,
        webLink: URL(string: "https://www.ricardo.ch")!,
        appStoreLink: nil,
        unverified: [.fieldOrder, .conditionWords, .shippingWords, .priceWords, .appLink])

    /// tutti.ch (CH).
    static let tutti = Boerse(
        id: .tutti, name: "tutti.ch", countries: [.ch],
        // Reihenfolge unbelegt, vor Start am Gerät prüfen.
        fields: [.photos, .title, .category, .description, .price, .location, .shipping],
        // Alle Wörter unbelegt, vor Start am Gerät prüfen: ohne Wörter.
        words: BoerseWords(),
        // Adresse der Seite „Inserieren“ unbelegt: bis zur Prüfung die Startseite.
        appLink: URL(string: "https://www.tutti.ch")!,
        webLink: URL(string: "https://www.tutti.ch")!,
        appStoreLink: nil,
        unverified: [.fieldOrder, .conditionWords, .shippingWords, .priceWords, .appLink])
}
