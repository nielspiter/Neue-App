import Foundation
import PhotoCore

// MARK: Versandkosten nach Paketgröße (Soll-Tabelle „Was nach Gebühren und Versand bleibt“)

/// Paketgröße eines Teils. Der Verkäufer wählt sie; die App schlägt nur vor (nie stillschweigend übernommen).
enum ParcelSize: String, CaseIterable, Identifiable {
    case unset = "", small, medium, parcel, pickup

    var id: String { rawValue }

    /// Was der Verkäufer wählen kann.
    static let choices: [ParcelSize] = [.small, .medium, .parcel, .pickup]

    var title: String { T("parcel.\(self == .unset ? "unset" : rawValue)") }
}

/// Eine Zeile der Porto-Tabelle: nachgeschlagen, nicht geschätzt (Messlatte Nr. 38).
struct PostageRate: Equatable {
    let carrier: String
    let product: String
    /// Höchstgewicht in kg.
    let maxWeightKg: Int
    /// Höchstmaße in cm, z. B. „35 × 25 × 10“ (Hermes: längste plus kürzeste Seite).
    let maxSize: String
    /// Preis in Euro, online frankiert, Versand innerhalb Deutschlands.
    let price: Double
    /// Angekündigte Änderung: neuer Preis ab diesem Tag („2027-01-01“). `nil` = keine bekannt.
    var nextPrice: Double? = nil
    var nextFrom: String? = nil
    /// Mit Sendungsverfolgung und Haftung.
    var tracked: Bool = false

    var name: String { "\(carrier) \(product)" }

    /// Preis am Stichtag (berücksichtigt eine angekündigte Änderung).
    func price(on date: Date) -> Double {
        guard let nextPrice, let nextFrom, Postage.day(date) >= nextFrom else { return price }
        return nextPrice
    }

    /// Angekündigte Änderung, die am Stichtag noch bevorsteht.
    func upcoming(on date: Date) -> (price: Double, from: Date)? {
        guard let nextPrice, let nextFrom, Postage.day(date) < nextFrom, let from = Postage.date(nextFrom) else { return nil }
        return (nextPrice, from)
    }
}

/// Typische Porto-Preise für Privatkunden in Deutschland, online frankiert, Versand im Inland.
///
/// Quelle und Stand (nachgeschlagen am 30.11.2026):
/// - DHL: dhl.de, „Paket und Päckchen deutschlandweit versenden“
///   (https://www.dhl.de/de/privatkunden/pakete-versenden/deutschlandweit-versenden/paket-und-paeckchen.html).
///   Päckchen S 4,19 €, Päckchen M 5,19 €, Paket 2 kg 6,19 €, Paket 5 kg 7,69 €.
///   Ab 1.1.2027 laut Pressemitteilung der DHL Group vom 13.11.2026: Päckchen S online 4,49 €, die anderen
///   Online-Preise bleiben.
/// - Hermes: Preise seit 2.3.2026 laut onlinemarktplatz.de (Bericht über die Preisliste), nicht auf myhermes.de
///   selbst gegengelesen. Nur als Vergleich gezeigt, nie in der Rechnung. Vor dem Start prüfen.
///
/// Vor jeder Veröffentlichung prüfen und `asOf` anpassen (wie `Marketplaces.feesAsOf`).
enum Postage {
    /// Stand der Tabelle (Monat/Jahr), steht in der App neben jedem Porto.
    static let asOf = "11/2026"
    /// Quelle, steht in der App neben jedem Porto.
    static let source = "dhl.de"
    static let hermesSource = "onlinemarktplatz.de"

    static let dhlSmall = PostageRate(carrier: "DHL", product: "Päckchen S", maxWeightKg: 2, maxSize: "35 × 25 × 10",
                                      price: 4.19, nextPrice: 4.49, nextFrom: "2027-01-01")
    static let dhlMedium = PostageRate(carrier: "DHL", product: "Päckchen M", maxWeightKg: 2, maxSize: "60 × 30 × 15", price: 5.19)
    static let dhlParcel2 = PostageRate(carrier: "DHL", product: "Paket 2 kg", maxWeightKg: 2, maxSize: "60 × 30 × 15", price: 6.19, tracked: true)
    static let dhlParcel5 = PostageRate(carrier: "DHL", product: "Paket 5 kg", maxWeightKg: 5, maxSize: "120 × 60 × 60", price: 7.69, tracked: true)

    /// Hermes, online gebucht, Zustellung an die Haustür (längste plus kürzeste Seite: 50 cm bzw. 80 cm).
    static let hermesSmall = PostageRate(carrier: "Hermes", product: "S-Paket", maxWeightKg: 25, maxSize: "50", price: 5.79, tracked: true)
    static let hermesMedium = PostageRate(carrier: "Hermes", product: "M-Paket", maxWeightKg: 25, maxSize: "80", price: 6.99, tracked: true)

    /// Die ganze Tabelle (für Tests und den Steckbrief).
    static let table: [PostageRate] = [dhlSmall, dhlMedium, dhlParcel2, dhlParcel5, hermesSmall, hermesMedium]

    /// Porto, mit dem die App für eine Paketgröße rechnet (DHL). `nil` = kein Porto (Abholung) oder noch nicht gewählt.
    static func rate(for size: ParcelSize) -> PostageRate? {
        switch size {
        case .small: return dhlSmall
        case .medium: return dhlMedium
        case .parcel: return dhlParcel5
        case .pickup, .unset: return nil
        }
    }

    /// Vergleichbares Hermes-Paket, nur als Hinweis.
    static func hermesRate(for size: ParcelSize) -> PostageRate? {
        switch size {
        case .small: return hermesSmall
        case .medium: return hermesMedium
        case .parcel, .pickup, .unset: return nil
        }
    }

    private static var calendar: Calendar {
        var calendar = Calendar(identifier: .gregorian)
        calendar.timeZone = TimeZone(identifier: "Europe/Berlin") ?? .current
        return calendar
    }

    /// Tag als „2027-01-01“ (deutsche Zeit), zum Vergleich mit `nextFrom`.
    static func day(_ date: Date) -> String {
        let parts = calendar.dateComponents([.year, .month, .day], from: date)
        return String(format: "%04d-%02d-%02d", parts.year ?? 0, parts.month ?? 0, parts.day ?? 0)
    }

    static func date(_ day: String) -> Date? {
        let numbers = day.split(separator: "-").compactMap { Int($0) }
        guard numbers.count == 3 else { return nil }
        return calendar.date(from: DateComponents(year: numbers[0], month: numbers[1], day: numbers[2], hour: 12))
    }
}

/// Was der Verkäufer zum Versand eines Teils festgelegt hat.
struct ShippingSelection: Equatable {
    /// Gewählte Paketgröße; `.unset` = noch nicht gewählt (dann rechnet die App mit keinem Porto).
    var size: ParcelSize = .unset
    /// „Versand inklusive“: Der Verkäufer trägt das Porto (nur wo die Plattform das zulässt).
    var included = false
}

/// Wer das Porto trägt und wie viel, für eine Plattform.
struct ShippingPlan: Equatable {
    let size: ParcelSize
    let rate: PostageRate?
    /// Porto laut Tabelle am Stichtag; `nil` bei Abholung oder ohne gewählte Größe.
    let postage: Double?
    /// Porto, das vom Erlös abgeht („Versand inklusive“); `nil` = der Verkäufer trägt keins.
    let sellerPays: Double?
    /// Porto, das der Käufer zusätzlich zum Preis zahlt; `nil` = keins oder die Plattform rechnet es selbst ab.
    let buyerPays: Double?
    /// Die Plattform rechnet den Versand selbst mit dem Käufer ab (Vinted).
    let platformHandles: Bool
    /// Angekündigte Preisänderung für diese Größe.
    let upcoming: (price: Double, from: Date)?

    static func == (lhs: ShippingPlan, rhs: ShippingPlan) -> Bool {
        lhs.size == rhs.size && lhs.rate == rhs.rate && lhs.postage == rhs.postage && lhs.sellerPays == rhs.sellerPays
            && lhs.buyerPays == rhs.buyerPays && lhs.platformHandles == rhs.platformHandles
            && lhs.upcoming?.price == rhs.upcoming?.price && lhs.upcoming?.from == rhs.upcoming?.from
    }
}

extension ListingPlatform {
    /// Auf Vinted wählt der Käufer den Versand und zahlt ihn an Vinted; „Versand inklusive“ gibt es dort nicht.
    /// Bei Kleinanzeigen und eBay legt der Verkäufer fest, ob der Käufer das Porto zusätzlich zahlt oder ob es im Preis steckt.
    var sellerMayIncludeShipping: Bool { self != .vinted }
}

extension ClosetItem {
    /// Versand-Angaben des Teils (gespeichert in `parcelSize` und `shippingIncluded`).
    var shippingSelection: ShippingSelection {
        get { ShippingSelection(size: ParcelSize(rawValue: parcelSize) ?? .unset, included: shippingIncluded) }
        set {
            parcelSize = newValue.size.rawValue
            shippingIncluded = newValue.included
        }
    }
}

extension Selling {
    /// Vorschlag für die Paketgröße aus der Art des Teils. Nur ein Vorschlag: gerechnet wird erst, wenn der Verkäufer wählt.
    /// - Parameter profile: Versandart aus dem Profil; „Nur Abholung“ schlägt Abholung vor.
    static func suggestedParcel(itemGroup: String?, category: String, title: String = "", profile: ShippingChoice = .unset) -> ParcelSize {
        if profile == .pickup { return .pickup }
        switch itemGroup ?? "" {
        case "tshirt_top", "shirt_blouse", "dress_skirt", "small_accessory", "kids", "sportswear": return .small
        case "knitwear", "jeans_trousers", "vest", "blazer_suit", "sneakers_shoes", "bag", "kids_outerwear": return .medium
        case "jacket_coat", "boots": return .parcel
        case "other": return .unset
        default: break
        }
        // Ohne Gruppe (ältere Antwort, Beispiel): nach dem Namen. Reihenfolge zählt („Sweatshirt“ ist kein „Shirt“).
        let name = (category + " " + title).lowercased()
        let large = ["stiefel", "boot", "mantel", "jacke", "parka", "anorak", "coat", "jacket"]
        let middle = ["schuh", "sneaker", "shoe", "loafer", "pumps", "sandal", "pullover", "strick", "sweat", "hoodie", "cardigan", "knit",
                      "jeans", "hose", "trouser", "pants", "sakko", "blazer", "weste", "tasche", "bag", "rucksack", "backpack"]
        let little = ["shirt", "top", "bluse", "blouse", "hemd", "rock", "skirt", "kleid", "dress", "tuch", "schal", "scarf", "gürtel", "belt",
                      "mütze", "krawatte", "handschuh", "glove"]
        if large.contains(where: { name.contains($0) }) { return .parcel }
        if middle.contains(where: { name.contains($0) }) { return .medium }
        if little.contains(where: { name.contains($0) }) { return .small }
        return .unset
    }

    static func suggestedParcel(for analysis: ResaleAnalysis, profile: ShippingChoice = .unset) -> ParcelSize {
        suggestedParcel(itemGroup: analysis.itemGroup, category: analysis.item.category, title: analysis.item.title, profile: profile)
    }

    /// Wer das Porto trägt: Auf Vinted der Käufer über die Plattform; sonst der Käufer zusätzlich oder, bei „Versand inklusive“, der Verkäufer.
    static func shippingPlan(_ selection: ShippingSelection, platform: ListingPlatform, on date: Date = .now) -> ShippingPlan {
        let rate = Postage.rate(for: selection.size)
        let postage = rate?.price(on: date)
        let handles = !platform.sellerMayIncludeShipping
        let included = selection.included && !handles
        return ShippingPlan(
            size: selection.size, rate: rate, postage: postage,
            sellerPays: included ? postage : nil,
            buyerPays: handles || included ? nil : postage,
            platformHandles: handles,
            upcoming: rate?.upcoming(on: date)
        )
    }

    /// „Dir bleiben“ mit Versand: Kern-Rechnung (`Marketplace.proceeds`), das Porto geht nur bei „Versand inklusive“ ab.
    static func proceeds(price: Double, platform: ListingPlatform, selection: ShippingSelection, on date: Date = .now) -> Proceeds {
        platform.marketplace.proceeds(price: price, sellerShipping: shippingPlan(selection, platform: platform, on: date).sellerPays)
    }

    /// Betrag mit Cent, sobald er welche hat (Porto 4,19 €), sonst glatt (30 €).
    static func exactMoney(_ value: Double, currency: String = "EUR") -> String {
        Money.format(value, currency: currency, cents: hasCents(value))
    }

    static func hasCents(_ value: Double) -> Bool {
        abs(value - value.rounded()) > 0.004
    }

    /// „Dir bleiben 25,81 €“: wie der Kern-Satz, aber mit Cent, wenn Porto abgeht (sonst wäre die Rechnung nicht nachrechenbar).
    static func proceedsText(_ proceeds: Proceeds, currency: String = "EUR") -> String {
        guard hasCents(proceeds.net), !proceeds.isShippingOpen else { return proceeds.text(currency: currency) }
        return T("proceeds.keep", exactMoney(proceeds.net, currency: currency))
    }

    /// Zeile unter der Rechnung: wer das Porto zahlt, welches Paket, Quelle und Stand. `nil`, solange keine Größe gewählt ist.
    static func shippingNote(_ plan: ShippingPlan, platform: ListingPlatform, currency: String = "EUR") -> String? {
        if plan.size == .pickup { return T("ship.note.pickup") }
        guard let rate = plan.rate, let postage = plan.postage else { return nil }
        let amount = exactMoney(postage, currency: currency)
        var parts: [String] = []
        if plan.platformHandles {
            parts.append(T("ship.note.platform", platform.name, plan.size.title))
        } else if plan.sellerPays != nil {
            parts.append(T("ship.note.included", amount))
        } else {
            parts.append(T("ship.note.buyer", amount))
        }
        parts.append(T("ship.note.rate", rate.name, rate.maxWeightKg, rate.maxSize))
        parts.append(T(rate.tracked ? "ship.note.tracked" : "ship.note.untracked"))
        parts.append(T("ship.note.source", Postage.source, Postage.asOf))
        if let next = plan.upcoming {
            parts.append(T("ship.note.next", next.from.formatted(date: .numeric, time: .omitted), exactMoney(next.price, currency: currency)))
        }
        return parts.joined(separator: " ")
    }

    /// Vergleich mit Hermes (nur Hinweis, nie in der Rechnung). `nil` ohne vergleichbares Paket.
    static func hermesNote(for size: ParcelSize, currency: String = "EUR") -> String? {
        guard let rate = Postage.hermesRate(for: size) else { return nil }
        return T("ship.note.hermes", rate.product, exactMoney(rate.price, currency: currency), Postage.hermesSource)
    }

    /// Zeile im Inserat. `nil`, solange keine Größe gewählt ist (dann gilt die Versandart aus dem Profil).
    static func parcelListingLine(_ plan: ShippingPlan, choice: ShippingChoice = .unset, currency: String = "EUR") -> String? {
        if plan.size == .pickup { return T("listing.f.shipping.pickup") }
        guard let rate = plan.rate, let postage = plan.postage else { return nil }
        let amount = exactMoney(postage, currency: currency)
        var line: String
        if plan.platformHandles {
            line = T("listing.f.parcel.platform", plan.size.title)
        } else if plan.sellerPays != nil {
            line = T("listing.f.parcel.included", rate.name)
        } else {
            line = T("listing.f.parcel.buyer", amount, rate.name)
        }
        if choice == .both { line += T("listing.f.parcel.pickupToo") }
        return line
    }

    /// Eintrag im Auswahl-Menü: „Päckchen S · 4,19 €“.
    static func parcelMenuTitle(_ size: ParcelSize, on date: Date = .now, currency: String = "EUR") -> String {
        guard let rate = Postage.rate(for: size) else { return size.title }
        return size.title + " · " + exactMoney(rate.price(on: date), currency: currency)
    }
}
