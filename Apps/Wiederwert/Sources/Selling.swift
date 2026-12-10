import Foundation
import PhotoCore

/// Rechenlogik rund um den Verkauf (ohne Oberfläche, damit sie sich gut testen lässt).
enum Selling {
    /// Preis-Schätzung für den gewählten Marktplatz; ohne passenden Eintrag die allgemeine Schätzung.
    static func estimate(for analysis: ResaleAnalysis, marketplace: String) -> PriceEstimate {
        let currency = analysis.price.normalized.currency
        if let quote = analysis.markets.first(where: { $0.marketplace == marketplace }) {
            let estimate = quote.estimate(currency: currency)
            if !estimate.isZero { return estimate }
        }
        return analysis.price.normalized
    }

    /// Marktplätze in sinnvoller Reihenfolge: der empfohlene zuerst, dann nach Preis.
    static func orderedMarkets(_ analysis: ResaleAnalysis) -> [MarketQuote] {
        analysis.markets.sorted { lhs, rhs in
            let lhsBest = lhs.marketplace == analysis.bestMarket, rhsBest = rhs.marketplace == analysis.bestMarket
            if lhsBest != rhsBest { return lhsBest }
            return lhs.typical > rhs.typical
        }
    }

    /// Kennzahlen für Start und Einnahmen.
    struct Summary: Equatable {
        /// Summe der bestätigten Inseratspreise aller noch nicht verkauften Teile (keine Schätzung).
        var openValue: Double = 0
        var openCount: Int = 0
        var earned: Double = 0
        var soldCount: Int = 0
        var listedCount: Int = 0

        var averageSale: Double { soldCount > 0 ? earned / Double(soldCount) : 0 }
    }

    static func summary(of items: [ClosetItem], newSurface: Bool = NewSurface.isOn) -> Summary {
        var result = Summary()
        for item in items {
            if item.stage.isSold {
                result.soldCount += 1
                result.earned += item.soldPrice
            } else {
                result.openCount += 1
                if item.stage == .listed { result.listedCount += 1 }
                // Dieselbe Regel wie „Bestätigte Inseratspreise“ im Stapel: nur Preise, die der Verkäufer gesetzt hat.
                if let entry = stackPrice(of: item) { result.openValue += entry.price * Double(ItemQuantity.units(of: item, newSurface: newSurface)) }
            }
        }
        return result
    }

    /// Das Teil, bei dem als Nächstes etwas zu tun ist: am weitesten fortgeschritten, bei Gleichstand das neueste.
    static func nextUp(_ items: [ClosetItem]) -> ClosetItem? {
        items.filter { $0.stage != .done }.max { lhs, rhs in
            if lhs.stage != rhs.stage { return lhs.stage < rhs.stage }
            return lhs.createdAt < rhs.createdAt
        }
    }

    /// Währungszeichen für die Eingabe, z. B. "€".
    static func symbol(for currency: String) -> String {
        switch currency {
        case "EUR": return "€"
        case "USD", "CAD", "AUD": return "$"
        case "GBP": return "£"
        default: return currency
        }
    }

    /// Adresse zum Einstellen eines Inserats beim Marktplatz.
    static func sellURL(for marketplace: String) -> URL? {
        switch marketplace {
        case "vinted": return URL(string: "https://www.vinted.de/items/new")
        case "kleinanzeigen": return URL(string: "https://www.kleinanzeigen.de")
        case "ebay": return URL(string: "https://www.ebay.de/sl/sell")
        default: return nil
        }
    }
}

/// Klares Urteil, ob sich das Einstellen lohnt (Soll V3).
enum SellVerdict: String, Equatable {
    /// Lohnt sich: einzeln einstellen.
    case worthIt
    /// Kleiner Betrag: lieber mit anderen Teilen als Paket.
    case bundle
    /// Kaum Erlös: spenden, verschenken oder ins große Paket.
    case donate

    /// Ab welchem realistischen Preis (in Euro bzw. Landeswährung) sich ein Teil einzeln lohnt.
    static let singleThreshold: Double = 12
    static let bundleThreshold: Double = 5

    static func judge(_ analysis: ResaleAnalysis) -> SellVerdict {
        let typical = analysis.price.normalized.typical
        if typical >= singleThreshold { return .worthIt }
        if typical >= bundleThreshold { return .bundle }
        return .donate
    }

    var title: String { T("verdict.\(rawValue)") }
    var detail: String { T("verdict.\(rawValue).d") }
    /// Eine Zeile unter der Orientierung, ohne Symbol (Urteil 3, Punkt 4).
    var line: String { T("verdict.line.\(rawValue)") }
    var systemImage: String {
        switch self {
        case .worthIt: return "hand.thumbsup"
        case .bundle: return "shippingbox.fill"
        case .donate: return "heart.fill"
        }
    }
}

extension Selling {
    /// Marken, die auf Second-Hand-Plattformen häufig gefälscht angeboten werden (Soll V4).
    /// Bei diesen Marken zeigt die App immer einen festen Hinweis, denn Echtheit lässt sich per Foto nicht prüfen.
    static let oftenFaked: [String] = [
        "louis vuitton", "gucci", "chanel", "prada", "hermès", "hermes", "dior", "balenciaga", "fendi",
        "saint laurent", "ysl", "burberry", "moncler", "canada goose", "stone island", "off-white",
        "supreme", "bape", "rolex", "cartier", "goyard", "bottega veneta", "celine", "versace",
        "golden goose", "air jordan", "jordan", "yeezy", "arc'teryx", "the north face"
    ]

    static func isOftenFaked(brand: String, title: String = "") -> Bool {
        let haystack = (brand + " " + title).lowercased()
        return oftenFaked.contains { haystack.contains($0) }
    }

    /// Wie sicher ist die Schätzung insgesamt? Marke unsicher oder Zustand nicht gut beurteilbar → niedriger.
    static func confidence(of analysis: ResaleAnalysis) -> Confidence {
        var level = Confidence(analysis.brandConfidence).level
        if analysis.item.brand.isEmpty { level = min(level, 2) }
        if !analysis.note.isEmpty { level -= 1 }
        // Ehrlich bleiben (Gegenprüfung 28.11.: dasselbe Foto streute bis 75 %): „Recht sicher" nur, wenn die Marke
        // vom Etikett stammt, nichts auf Echtheit geprüft werden muss und die Spanne eng ist.
        let spread = analysis.price.low > 0 ? analysis.price.high / analysis.price.low : 99
        if spread > 1.8 || analysis.needsAuthenticityCheck || analysis.materialBasis == "unknown" && analysis.brandClues?.isEmpty != false {
            level = min(level, 2)
        }
        switch max(level, 1) {
        case 3...: return .high
        case 2: return .medium
        default: return .low
        }
    }

    /// WW-0156 (A7/A8/A12): Sicherheitsstufe für einen Preis aus der Orientierung, mit dem Grund, der die Stufe wirklich
    /// erklärt (Echtheit, breite Spanne, Hinweis, Marke). Höchstens „mittel“: Die Orientierung traf an neuen Teilen
    /// 6 von 20 (SOLL, Messung); „recht sicher“ stünde an keinem Preis ehrlich.
    static func priceConfidence(of analysis: ResaleAnalysis) -> (Confidence, String) {
        let base = confidence(of: analysis)
        let spread = analysis.price.low > 0 ? analysis.price.high / analysis.price.low : 99
        let reason: String
        if analysis.needsAuthenticityCheck {
            reason = T("confidence.reason.authenticity")
        } else if spread > 1.8 {
            reason = T("confidence.reason.wide")
        } else if !analysis.note.isEmpty {
            reason = T("confidence.reason.note")
        } else if analysis.item.brand.isEmpty || analysis.brandConfidence == "low" {
            // WW-0161: Bestimmt die Marke die Stufe, nennt der Grund die Marke (vor dem Material).
            reason = confidenceReason(of: analysis)
        } else if analysis.materialBasis == "unknown" && analysis.brandClues?.isEmpty != false {
            // WW-0159: Das senkt die Stufe; der Grund muss es sagen (nicht „Marke am Etikett gut lesbar“).
            reason = T("confidence.reason.material")
        } else if base == .high {
            reason = T("confidence.reason.rough")
        } else {
            reason = confidenceReason(of: analysis)
        }
        return (base == .high ? .medium : base, reason)
    }

    /// Kurzer Grund für die Sicherheitsstufe, in Worten.
    static func confidenceReason(of analysis: ResaleAnalysis) -> String {
        if analysis.brandConfidence == "high" && !analysis.item.brand.isEmpty { return T("confidence.reason.label") }
        if analysis.item.brand.isEmpty { return T("confidence.reason.nobrand") }
        return T("confidence.reason.brandunsure")
    }
}

extension Selling {
    /// "weil"-Zeile zum Preis: woraus die Schätzung entsteht (Soll A8).
    static func priceReason(of analysis: ResaleAnalysis) -> String {
        // Konkrete Begründung der KI für genau dieses Teil, sonst die allgemeine Zeile.
        if let reason = analysis.priceReason?.trimmingCharacters(in: .whitespacesAndNewlines), !reason.isEmpty { return reason }
        var parts: [String] = []
        parts.append(analysis.item.brand.isEmpty ? T("reason.nobrand") : T("reason.brand", analysis.item.brand))
        parts.append(T("reason.condition", analysis.condition.title))
        let flaws = analysis.condition.flaws.count
        if flaws == 1, let flaw = analysis.condition.flaws.first {
            parts.append(T("reason.flaw.one", flaw))
        } else {
            parts.append(flaws == 0 ? T("reason.noflaws") : T("reason.flaws", flaws))
        }
        return parts.joined(separator: ", ")
    }
}

// MARK: Geprüftes Inserat (Pilot: vom Stapel zum einstellbaren Inserat, docs/KOMPROMISS.md)

/// Plattform, für die das Inserat zugeschnitten wird.
enum ListingPlatform: String, CaseIterable, Identifiable {
    case vinted, kleinanzeigen, ebay

    var id: String { rawValue }

    /// Seite „Artikel einstellen“ der Plattform. Öffnet die App der Plattform, wenn sie installiert ist (universeller Link).
    var sellURL: URL {
        switch self {
        case .vinted: return URL(string: "https://www.vinted.de/items/new")!
        case .kleinanzeigen: return URL(string: "https://www.kleinanzeigen.de/p-anzeige-aufgeben.html")!
        case .ebay: return URL(string: "https://www.ebay.de/sl/sell")!
        }
    }

    /// Gebühren, Porto-Regel und Links der Plattform aus dem Kern.
    var marketplace: Marketplace {
        switch self {
        case .vinted: return Marketplaces.vinted
        case .kleinanzeigen: return Marketplaces.kleinanzeigen
        case .ebay: return Marketplaces.ebay
        }
    }

    var name: String {
        switch self {
        case .vinted: return "Vinted"
        case .kleinanzeigen: return "Kleinanzeigen"
        case .ebay: return "eBay"
        }
    }

    /// Vorsichtige Titellänge: eBay erlaubt 80 Zeichen, sonst kurz halten.
    var titleLimit: Int { self == .ebay ? 80 : 60 }

    /// Suchwörter mit # sind nur auf Vinted üblich.
    var usesHashtags: Bool { self == .vinted }
}

/// Versand oder Abholung, vom Verkäufer gewählt (wird nie von der KI angenommen).
enum ShippingChoice: String, CaseIterable, Identifiable {
    case unset = "", ship, pickup, both
    var id: String { rawValue }
    var title: String { T("shipping.\(self == .unset ? "unset" : rawValue)") }
    var listingLine: String { T("listing.f.shipping.\(rawValue)") }
}

/// Eine Angabe, die der Verkäufer vor dem Kopieren bestätigt.
struct CheckedFact: Identifiable, Hashable {
    var id: String
    var label: String
    var value: String
    /// Woran die KI die Angabe erkannt hat („Etikett innen“) oder „nicht erkennbar“; `nil` = keine Angabe der KI.
    var hint: String? = nil
    /// Unsicher (keine Fundstelle im Foto oder Marke unsicher): nie über den Sammel-Knopf bestätigt, nur einzeln.
    var isUnsure: Bool = false
    /// Nur ein Hinweis („Material wird nicht genannt“): kein Haken, kommt nicht ins Inserat.
    var isInfo: Bool = false
}

extension Selling {
    /// Schalter im Profil: Preis-Schätzung zeigen (an) oder nur das geprüfte Inserat (aus).
    static let showPriceKey = "wiederwert.showPrice"
    /// Zuletzt genutzte Plattform (vorausgewählt beim nächsten Teil).
    static let lastPlatformKey = "wiederwert.lastPlatform"
    /// Versandart, die der Verkäufer einmal festlegt.
    static let shippingKey = "wiederwert.shipping"

    static var shipping: ShippingChoice {
        ShippingChoice(rawValue: UserDefaults.standard.string(forKey: shippingKey) ?? "") ?? .unset
    }

    /// Vorausgewählte Plattform: die zuletzt genutzte, sonst die Empfehlung der Auswertung, sonst Vinted.
    static func preselectedPlatform(lastUsed: String, recommended: String) -> ListingPlatform {
        ListingPlatform(rawValue: lastUsed) ?? ListingPlatform(rawValue: recommended) ?? .vinted
    }

    /// Angaben, die vor dem Inserat bestätigt werden müssen (Sperrfehler: erfundene Marke, Material oder Zustand).
    static func factsToConfirm(_ analysis: ResaleAnalysis) -> [CheckedFact] {
        let item = analysis.item
        let kind = safeKind(analysis)
        var facts: [CheckedFact] = [
            // Art des Teils zuerst (Gegenprüfung 28.11.: falsch benannte Teile müssen beim Bestätigen auffallen).
            CheckedFact(id: "kind", label: T("check.kind"), value: kind, hint: hint(analysis.evidence?.kind)),
            clean(item.brand).isEmpty
                ? CheckedFact(id: "brand", label: T("check.brand"), value: T("check.noBrand"), isInfo: true)
                : CheckedFact(id: "brand", label: T("check.brand"), value: clean(item.brand), hint: hint(analysis.evidence?.brand),
                              isUnsure: !isBacked(item.brand, analysis.evidence?.brand) || analysis.brandConfidence == "low")
        ]
        if !clean(item.size).isEmpty {
            facts.append(CheckedFact(id: "size", label: T("check.size"), value: clean(item.size), hint: hint(analysis.evidence?.size),
                                     isUnsure: !isBacked(item.size, analysis.evidence?.size)))
        }
        facts.append(clean(item.material).isEmpty
            ? CheckedFact(id: "material", label: T("check.material"), value: T("check.noMaterial"), isInfo: true)
            : CheckedFact(id: "material", label: T("check.material"), value: clean(item.material), hint: hint(analysis.evidence?.material),
                          isUnsure: !materialHasBasis(analysis)))
        let flaws = analysis.condition.flaws.map(clean).filter { !$0.isEmpty }
        let condition = ([analysis.condition.title] + flaws).joined(separator: ", ")
        facts.append(CheckedFact(id: "condition", label: T("check.condition"), value: condition))
        // WW-0276: Bei Geräten die Funktion, nur einzeln angetippt (sonst „Funktion nicht geprüft“ im Inserat).
        if let function = functionFact(analysis) { facts.append(function) }
        return facts
    }

    /// Was der Sammel-Knopf bestätigt: alle sicheren Angaben. Unsichere nur, wenn der Verkäufer sie einzeln angetippt hat.
    static func bulkConfirm(_ analysis: ResaleAnalysis, alreadyConfirmed: Set<String>) -> Set<String> {
        alreadyConfirmed.union(factsToConfirm(analysis).filter { !$0.isUnsure && !$0.isInfo }.map(\.id))
    }

    /// Angaben, die vor dem Kopieren abgehakt sein müssen (sichere; unsichere sind freiwillig, Hinweise zählen nicht).
    static func requiredFacts(_ analysis: ResaleAnalysis) -> [CheckedFact] {
        factsToConfirm(analysis).filter { !$0.isUnsure && !$0.isInfo }
    }

    /// Bestätigungszeile über dem Sammel-Knopf: was mit einem Tipp bestätigt wird
    /// („Strickpullover · Lindholm Strick · Sehr gut, Leichte Knötchen an den Ärmeln“).
    /// Der Mangel gehört dazu (Astra 4, E2): Wer den Zustand bestätigt, bestätigt ihn mit seinen Mängeln.
    static func bulkSummary(_ analysis: ResaleAnalysis) -> String {
        requiredFacts(analysis).map(\.value).joined(separator: " · ")
    }

    /// Sichtbarer Hinweis zu einer Angabe; leer heißt „nicht erkennbar“. `nil`, wenn die KI (ältere Antwort) nichts geliefert hat.
    static func hint(_ raw: String?) -> String? {
        guard let raw else { return nil }
        let value = clean(raw)
        return value.isEmpty ? T("evidence.none") : T("evidence.from", value)
    }

    /// Titel und Text für eine Plattform. Die Angaben-Liste stammt nur aus bestätigten, nicht leeren Feldern.
    /// `price` ist `nil`, wenn die Preis-Schätzung ausgeschaltet ist; dann steht kein Preis im Inserat.
    static func listing(_ analysis: ResaleAnalysis, for platform: ListingPlatform, price: Double?, shipping: ShippingChoice = .unset,
                        confirmed: Set<String> = [], parcelLine: String? = nil, priceKind: PriceKind? = nil,
                        categoryLine: String? = nil, titleOverride: String? = nil,
                        dimensionsLine: String? = nil, useVariant: Bool = NewSurface.isOn,
                        signature: String = NewSurface.isOn ? ListingSignature.current() : "",
                        carrier: String = "") -> (title: String, text: String) {
        // WW-0090 (nur neue Oberfläche): eigene Fassung der KI für diesen Marktplatz, sonst wie bisher `listing`.
        // Danach greifen dieselben Regeln (Belegregel, Titel-Länge, Angaben-Liste) wie für `listing`.
        let analysis = useVariant ? ListingVariants.applied(analysis, for: platform) : analysis
        let unsure = Set(factsToConfirm(analysis).filter(\.isUnsure).map(\.id))
        /// Unsichere Angabe nur, wenn der Verkäufer sie einzeln bestätigt hat; sonst wie bisher nur mit Fundstelle.
        func include(_ id: String, _ value: String, _ evidence: String?) -> Bool {
            unsure.contains(id) ? confirmed.contains(id) && !clean(value).isEmpty : isBacked(value, evidence)
        }
        let item = analysis.item
        // Eine Belegregel für jede Ausgabe: Titel, Text und Suchwörter nennen nur belegte oder bestätigte Angaben.
        // WW-0041: Ein vom Verkäufer geänderter Titel des Teils (`StackItemEdit`) ersetzt den Vorschlag, bleibt aber unter der Belegregel.
        let ownTitle = titleOverride.flatMap { clean($0).isEmpty ? nil : $0 }
        let base = ownTitle ?? (clean(analysis.listing.title).isEmpty ? item.title : analysis.listing.title)
        // WW-0276: Nur der Vorschlag der KI wird auf „funktioniert“ geprüft, nie ein eigener Titel des Verkäufers.
        let title = shorten(safeTitle(analysis, title: base, confirmed: confirmed, checksFunction: ownTitle == nil),
                            to: platform.titleLimit)
        var lines: [String] = []
        if !clean(item.category).isEmpty { lines.append(T("listing.f.kind", safeKind(analysis, confirmed: confirmed))) }
        // WW-0011: Kategorie der Plattform (`PlatformCategory.listingLine`), nur mit neuer Oberfläche; ohne Pfad keine Zeile.
        if let categoryLine, !categoryLine.isEmpty { lines.append(categoryLine) }
        // Nur belegte Angaben als Tatsache: Sagt die KI „nicht erkennbar“, bleibt die Angabe weg (bis der Verkäufer sie einträgt).
        if include("brand", item.brand, analysis.evidence?.brand) { lines.append(T("listing.f.brand", clean(item.brand))) }
        if include("size", item.size, analysis.evidence?.size) { lines.append(T("listing.f.size", clean(item.size))) }
        if include("material", item.material, analysis.evidence?.material) { lines.append(T("listing.f.material", clean(item.material))) }
        // DA-Z2-0012: Maße nur, wenn der Verkäufer sie eingetragen hat (Belegregel: nie geschätzt).
        if let dimensionsLine, !dimensionsLine.isEmpty { lines.append(dimensionsLine) }
        lines.append(T("listing.f.condition", analysis.condition.title))
        var flaws = analysis.condition.flaws.map(clean).filter { !$0.isEmpty }
        // WW-0276: Eigener Mangel zur Funktion („funktioniert nicht / Mangel“) steht wie die anderen Mängel in der Zeile.
        if let functionFlaw = functionFlawText(analysis, confirmed: confirmed),
           !flaws.contains(where: { $0.lowercased() == functionFlaw.lowercased() }) {
            flaws.append(functionFlaw)
        }
        if !flaws.isEmpty { lines.append(T("listing.f.flaws", flaws.joined(separator: ", "))) }
        // WW-0276: „Funktion nicht geprüft“ bei Geräten ohne Bestätigung, fester Sicherheitshinweis bei Kindersitz und Helm.
        lines.append(contentsOf: functionSafetyLines(analysis, confirmed: confirmed))
        // Gewählte Paketgröße (Shipping.swift) geht vor der allgemeinen Versandart aus dem Profil.
        if let parcelLine, !parcelLine.isEmpty { lines.append(parcelLine) } else if shipping != .unset { lines.append(shipping.listingLine) }
        // WW-0201: Versanddienst aus den festen Angaben der Börse (z. B. „Versand mit DHL“), nur wenn versendet wird.
        if let carrierLine = CarrierLine.text(carrier: carrier, shipping: shipping) { lines.append(carrierLine) }
        // WW-0005: Ohne Preisart genau wie bisher „Preis: 30 €“; mit Preisart nur im Kleinanzeigen-Text (`PriceKind`).
        if let priceLine = PriceKind.listingLine(price: price, kind: priceKind, platform: platform,
                                                 currency: analysis.price.normalized.currency) {
            lines.append(priceLine)
        }
        var blocks = [withPrivateSale(safeDescription(analysis, confirmed: confirmed)), lines.joined(separator: "\n")]
        if platform.usesHashtags {
            blocks.append(safeHashtags(analysis, confirmed: confirmed).map { "#" + $0.replacingOccurrences(of: " ", with: "") }.joined(separator: " "))
        }
        // WW-0094: „Deine Handschrift“ als letzter Absatz (nur neue Oberfläche; ohne gespeicherten Satz nichts).
        return (title, ListingSignature.appended(to: blocks.filter { !$0.isEmpty }.joined(separator: "\n\n"), signature: signature))
    }

    /// „Privatverkauf“ gehört in jeden Inseratstext (W-A): Fehlt der Hinweis in der Beschreibung (oder ist sie leer),
    /// hängt die App ihn als eigenen Satz an. Steht er schon da (deutsch oder englisch), bleibt der Text unverändert.
    static func withPrivateSale(_ description: String) -> String {
        let text = clean(description)
        guard !mentionsPrivateSale(text) else { return text }
        return text.isEmpty ? T("listing.privateSale") : text + " " + T("listing.privateSale")
    }

    /// Nennt der Text den Privatverkauf schon? Dieselbe Wortliste steht im Nachbau des Vermittler-Tests (proxy/test/export_text.ts).
    static func mentionsPrivateSale(_ text: String) -> Bool {
        let lower = text.lowercased()
        return ["privatverkauf", "privater verkauf", "von privat", "private sale", "private seller"].contains { lower.contains($0) }
    }

    /// Angabe vorhanden und nicht als „nicht erkennbar“ markiert. Ältere Antworten ohne Hinweis gelten als belegt.
    static func isBacked(_ value: String, _ evidence: String?) -> Bool {
        guard !clean(value).isEmpty else { return false }
        guard let evidence else { return true }
        return !clean(evidence).isEmpty
    }

    /// Nachrechenbar: „30 € − 0 € Gebühr − Porto zahlt der Käufer = 30 €“; unbekanntes Porto heißt „noch offen“, nie 0.
    static func proceedsCalculation(_ proceeds: Proceeds, platform: String, currency: String = "EUR") -> String {
        // Mit Cent, sobald ein Betrag welche hat (Porto 4,19 €): sonst ginge die Rechnung nicht auf.
        let cents = [proceeds.price, proceeds.fee, proceeds.sellerShipping ?? 0, proceeds.net].contains { abs($0 - $0.rounded()) > 0.004 }
        func money(_ value: Double) -> String { Money.format(value, currency: currency, cents: cents) }
        let shipping: String
        if let own = proceeds.sellerShipping {
            shipping = own == 0 ? T("proceeds.shipping.buyer") : T("proceeds.shipping.own", money(own))
        } else {
            shipping = T("proceeds.shipping.open")
        }
        return T("proceeds.calc", money(proceeds.price), money(proceeds.fee), shipping, money(proceeds.net), platform, Marketplaces.feesAsOf)
    }

    /// Messlatte Nr. 37: Ein nicht bestätigter Preis erscheint in keiner Folgeansicht als sicher.
    /// Bestätigt ist nur ein Inseratspreis, den der Verkäufer gesetzt hat; sonst „ca.“ vor der Schätzung.
    static func priceText(_ price: Double?, confirmed: Bool, currency: String = "EUR") -> String? {
        guard let price, price > 0 else { return nil }
        let amount = Money.format(price, currency: currency)
        return confirmed ? amount : T("price.approx", amount)
    }

    /// Summe für Stapel und Einnahmen: „ca.“, sobald ein Teil nur geschätzt ist. Teile ohne Preis (Wert unklar) zählen nicht.
    static func sumText(_ prices: [(price: Double, confirmed: Bool)], currency: String = "EUR") -> String? {
        let valid = prices.filter { $0.price > 0 }
        guard !valid.isEmpty else { return nil }
        return priceText(valid.map(\.price).reduce(0, +), confirmed: valid.allSatisfy(\.confirmed), currency: currency)
    }

    /// Preis eines Teils im Stapel mit Angabe, ob der Verkäufer ihn gesetzt hat.
    /// Nr. 38: Nur ein vom Verkäufer gesetzter und bestätigter Preis steht als einzelne Zahl. Übernommene Orientierung
    /// und Tabellenwerte zählen nicht (Teil gilt als „Preis offen“, Anzeige als Spanne mit „etwa“).
    static func stackPrice(of item: ClosetItem) -> (price: Double, confirmed: Bool)? {
        // „Bewusst ohne Preis“ zählt nie, auch wenn noch eine alte Zahl am Teil hängt.
        guard item.askingPrice > 0, item.origin.isConfirmed, item.origin != PriceOrigin.none else { return nil }
        return (item.askingPrice, true)
    }

    /// Grobe Spanne eines Teils als „etwa 22–40 €“ (Herkunft: Orientierungstabelle).
    static func orientationRangeText(of item: ClosetItem) -> String? {
        item.analysis.flatMap { orientationRangeText($0) }
    }

    static func orientationRangeText(_ analysis: ResaleAnalysis) -> String? {
        let estimate = analysis.price.normalized
        guard estimate.high > 0 else { return nil }
        return T("result.orientation.range", EstimateRange.text(low: estimate.low, high: estimate.high) { Money.format($0, currency: estimate.currency) })
    }

    /// Ein-Tipp-Preis aus der groben Orientierung: Mitte der Spanne, glatt gerundet.
    static func orientationPrice(_ analysis: ResaleAnalysis) -> Double? {
        let estimate = analysis.price.normalized
        guard estimate.high > 0 else { return nil }
        return Money.roundedToFriendly((estimate.low + estimate.high) / 2)
    }

    /// Suche nach verkauften Vergleichsartikeln: nur belegte Angaben (Marke, Modell mit Fundstelle, Art, Größe).
    static func soldSearchQuery(_ analysis: ResaleAnalysis, confirmed: Set<String> = []) -> String {
        let item = analysis.item
        var parts: [String] = []
        if backing(analysis, confirmed: confirmed).brand { parts.append(clean(item.brand)) }
        let model = clean(analysis.knownModel ?? "")
        if !model.isEmpty, !clean(analysis.evidence?.model ?? "").isEmpty {
            // „Levi's 501“ enthält die Marke schon: dann nur das Modell.
            if let brand = parts.first, model.localizedCaseInsensitiveContains(brand) { parts = [model] } else { parts.append(model) }
        }
        // Art ohne unbelegtes Material („Lederschuhe“ → „Schuhe“), damit die Suche nichts behauptet.
        if !clean(item.category).isEmpty { parts.append(safeKind(analysis, confirmed: confirmed)) }
        if isBacked(item.size, analysis.evidence?.size) { parts.append(clean(item.size)) }
        let query = parts.filter { !$0.isEmpty }.joined(separator: " ")
        if !query.isEmpty { return query }
        return safeTitle(analysis, title: analysis.searchQuery.isEmpty ? item.title : analysis.searchQuery, confirmed: confirmed)
    }

    /// Eigene Verkäufe ähnlicher Teile (gleiche Marke, sonst gleiche Art) als eigener Richtwert, neueste zuerst.
    static func ownComparables(for analysis: ResaleAnalysis, in items: [ClosetItem], limit: Int = 3) -> [Double] {
        let sold = items.filter { $0.soldPrice > 0 }.sorted { ($0.soldAt ?? .distantPast) > ($1.soldAt ?? .distantPast) }
        let brand = clean(analysis.item.brand)
        let kind = clean(analysis.item.category)
        let sameBrand = brand.isEmpty ? [] : sold.filter { $0.brand.caseInsensitiveCompare(brand) == .orderedSame }
        let matches = sameBrand.isEmpty
            ? (kind.isEmpty ? [] : sold.filter { $0.analysis.map { clean($0.item.category).caseInsensitiveCompare(kind) == .orderedSame } ?? false })
            : sameBrand
        return matches.prefix(limit).map(\.soldPrice)
    }

    /// Eingetippter Preis („24,50“, „24 €“) als Zahl; `nil`, wenn leer oder nicht größer null.
    static func parsePrice(_ text: String) -> Double? {
        let cleaned = text.replacingOccurrences(of: ",", with: ".").filter { $0.isNumber || $0 == "." }
        guard let value = Double(cleaned), value > 0 else { return nil }
        return value
    }

    /// Satz zur Herkunft der Zahl, passend zu diesem Ergebnis.
    static func priceSourceNote(of analysis: ResaleAnalysis) -> String {
        analysis.priceSource == "table" ? T("result.source.table") : T("result.source.model")
    }

    /// Kürzt an einer Wortgrenze, ohne Auslassungszeichen (Plattformen zählen jedes Zeichen).
    static func shorten(_ text: String, to limit: Int) -> String {
        guard text.count > limit else { return text }
        let cut = String(text.prefix(limit))
        if let space = cut.lastIndex(of: " "), cut.distance(from: cut.startIndex, to: space) > limit / 2 {
            return String(cut[..<space])
        }
        return cut
    }

    private static func clean(_ value: String) -> String {
        value.trimmingCharacters(in: .whitespacesAndNewlines)
    }
}

// MARK: Stapel (Haupteinstieg Pilot: mehrere Teile nacheinander, je Teil Angaben bestätigen, Inserate mit Status)

/// Stand eines Teils im Stapel.
enum StackStatus: Int, CaseIterable, Identifiable {
    /// Bewertet, Angaben noch nicht bestätigt.
    case toCheck
    /// Angaben bestätigt, Inserat kopiert, noch nicht online.
    case ready
    /// Inserat ist online.
    case online
    /// Verkauft oder abgeschlossen.
    case sold

    var id: Int { rawValue }
    /// WW-0028: In der neuen Oberfläche heißt „ready“ nicht „Inserat fertig“, sondern wie die Seite nach der Übergabe
    /// („Übergeben, noch nicht online“): Es kann bei der Plattform noch eine Angabe fehlen.
    var title: String { (self == .ready && NewSurface.isOn ? T("stack.status.ready.new") : T("stack.status.\(self)")) }
    var systemImage: String {
        switch self {
        case .toCheck: return "checklist"
        case .ready: return "doc.on.clipboard.fill"
        case .online: return "megaphone.fill"
        case .sold: return "checkmark.seal.fill"
        }
    }
}

struct StackGroup: Identifiable {
    var status: StackStatus
    var items: [ClosetItem]
    var id: Int { status.rawValue }
}

/// Die eine nächste Aufgabe eines Teils im Stapel (Astra 4, E9: je Zeile genau eine Aufgabe).
enum StackTask: String, CaseIterable {
    /// Angaben noch nicht bestätigt.
    case checkFacts
    /// Preis nur aus der Orientierung übernommen: selbst festlegen oder bewusst ohne Preis weiter.
    case setPrice
    /// Angaben bestätigt, Inserat noch nicht übergeben.
    case handOver
    /// Übergeben, aber noch nicht als online bestätigt.
    case putOnline
    /// In Wiederwert fertig und übergeben, aber eine Pflichtangabe der Plattform (Preis, Größe) fehlt im Inserat:
    /// Der Verkäufer ergänzt sie dort selbst (W-13). Die Zeile nennt sie über `Selling.taskTitle(of:)`.
    case completeAtPlatform
    /// Online: auf den Käufer warten, dann den Verkauf eintragen.
    case enterSale
    /// Verkauft, noch nicht verschickt.
    case ship

    var title: String { T("stack.task.\(rawValue)") }
    /// Auf einen Käufer zu warten ist keine Aufgabe, die jetzt jemanden braucht.
    var needsYou: Bool { self != .enterSale }
}

extension Selling {
    static func stackStatus(stage: SaleStage, listingReadyAt: Date?) -> StackStatus {
        if stage.isSold { return .sold }
        if stage == .listed { return .online }
        return listingReadyAt == nil ? .toCheck : .ready
    }

    /// Nr. 37: Ein Teil mit unbestätigtem Preis ist nicht „Inserat fertig“, sondern gehört zu den noch zu prüfenden.
    /// Mit ausgeschalteter Preisanzeige (`showPrice` false) steht kein Preis im Inserat: dann ist ein offener Preis keine Aufgabe.
    /// „Bewusst ohne Preis“ (`PriceOrigin.none`) hängt nie in „zu prüfen“.
    static func stackStatus(of item: ClosetItem, showPrice: Bool = true) -> StackStatus {
        let status = stackStatus(stage: item.stage, listingReadyAt: item.listingReadyAt)
        return status == .ready && showPrice && priceUnconfirmed(item) ? .toCheck : status
    }

    /// Preis steht, ist aber nur aus der Orientierung übernommen (Nr. 37). Nie bei „bewusst ohne Preis“.
    static func priceUnconfirmed(_ item: ClosetItem) -> Bool {
        item.askingPrice > 0 && PriceOrigin(rawValue: item.priceOrigin) == .orientation
    }

    /// Name des Stands für Zeile und Kopf: „Inserat fertig“ erst, wenn auch der Preis bestätigt ist.
    static func stackTitle(of item: ClosetItem, showPrice: Bool = true) -> String {
        let status = stackStatus(of: item, showPrice: showPrice)
        if status == .toCheck, showPrice, priceUnconfirmed(item) { return T("stack.status.ready.priceOpen") }
        return status.title
    }

    /// Teile je Stand, neueste zuerst innerhalb eines Stands.
    static func stack(_ items: [ClosetItem], showPrice: Bool = true) -> [StackGroup] {
        StackStatus.allCases.compactMap { status in
            let group = items.filter { stackStatus(of: $0, showPrice: showPrice) == status }.sorted { $0.createdAt > $1.createdAt }
            return group.isEmpty ? nil : StackGroup(status: status, items: group)
        }
    }

    // MARK: Stapel als Arbeitsliste (Astra 4, E9)

    /// Reine Regel für die nächste Aufgabe. `priceOpen`: Preis nur aus der Orientierung und die Preisanzeige ist an.
    static func nextTask(stage: SaleStage, listingReadyAt: Date?, factsConfirmed: Bool, priceOpen: Bool) -> StackTask? {
        switch stage {
        case .done: return nil
        case .sold: return .ship
        case .listed: return .enterSale
        case .valued, .priced:
            if listingReadyAt == nil && !factsConfirmed { return .checkFacts }
            if priceOpen { return .setPrice }
            return listingReadyAt == nil ? .handOver : .putOnline
        }
    }

    /// Alle Pflicht-Angaben am Teil bestätigt (oder das Inserat wurde schon kopiert bzw. übergeben).
    static func factsConfirmed(_ item: ClosetItem) -> Bool {
        if item.listingReadyAt != nil { return true }
        guard let analysis = item.analysis else { return false }
        let confirmed = item.confirmedFacts
        return requiredFacts(analysis).allSatisfy { confirmed.contains($0.id) }
    }

    static func nextTask(of item: ClosetItem, showPrice: Bool = true) -> StackTask? {
        // W-13: Fehlt im übergebenen Inserat eine Pflichtangabe der Plattform, ist die Übergabe nicht vollständig.
        nextTask(stage: item.stage, listingReadyAt: item.listingReadyAt, factsConfirmed: factsConfirmed(item),
                 priceOpen: showPrice && priceUnconfirmed(item), platformGaps: !platformGaps(of: item, showPrice: showPrice).isEmpty)
    }

    /// Teile, die jetzt jemanden brauchen, in der Reihenfolge der Liste: erst „zu prüfen“, dann „Inserat fertig“,
    /// dann Verkauftes, das noch verschickt werden muss; je Stand das neueste zuerst.
    static func needingYou(_ items: [ClosetItem], showPrice: Bool = true) -> [ClosetItem] {
        items.filter { nextTask(of: $0, showPrice: showPrice)?.needsYou == true }.sorted { lhs, rhs in
            let left = stackStatus(of: lhs, showPrice: showPrice).rawValue, right = stackStatus(of: rhs, showPrice: showPrice).rawValue
            if left != right { return left < right }
            return lhs.createdAt > rhs.createdAt
        }
    }

    /// Das nächste offene Teil nach dem gerade bearbeiteten (für „Nächstes offenes Teil“).
    static func nextOpen(_ items: [ClosetItem], after current: ClosetItem? = nil, showPrice: Bool = true) -> ClosetItem? {
        needingYou(items, showPrice: showPrice).first { $0.id != current?.id }
    }

    /// „Bestätigte Inseratspreise“: Summe nur der Preise, die der Verkäufer gesetzt hat (own, chosen, lastSale),
    /// über die noch nicht verkauften Teile. Orientierung zählt nie, „ohne Preis“ zählt 0.
    static func confirmedListingSum(_ items: [ClosetItem], newSurface: Bool = NewSurface.isOn) -> Double {
        items.filter { !$0.stage.isSold }.compactMap { item in
            stackPrice(of: item).map { $0.price * Double(ItemQuantity.units(of: item, newSurface: newSurface)) }
        }.reduce(0, +)
    }

    /// Preis, der ins Inserat darf: nur ein bestätigter, und nur wenn die Preisanzeige an ist.
    /// Ausschalten löscht nichts: Der Preis bleibt am Teil und erscheint wieder, sobald die Anzeige an ist.
    static func inseratPrice(of item: ClosetItem, showPrice: Bool) -> Double? {
        showPrice ? stackPrice(of: item)?.price : nil
    }

    /// WW-0005: Preisart eines Teils fürs Inserat, aus derselben gespeicherten Wahl wie in der Ergebnis-Ansicht
    /// (`PriceStep.listingKind`). Ohne Schalter oder ohne Preisanzeige `nil`: Text wie bisher.
    static func inseratPriceKind(of item: ClosetItem, showPrice: Bool, newSurface: Bool = NewSurface.isOn) -> PriceKind? {
        let decision = PriceDecision(askingPrice: item.askingPrice, origin: item.origin, kind: item.priceKind)
        return PriceStep.listingKind(decision, showPrice: showPrice, enabled: newSurface)
    }

    /// „Ohne Preis übergeben“: eine bewusste Wahl (`PriceOrigin.none`). Ein früher selbst gesetzter Preis bleibt stehen
    /// (dann ändert sich nichts); nur eine ungeprüft übernommene Orientierung wird verworfen, sie war nie der eigene Preis.
    static func handOverWithoutPrice(_ item: ClosetItem) {
        guard stackPrice(of: item) == nil else { return }
        item.askingPrice = 0
        item.priceOrigin = PriceOrigin.none.rawValue
    }

    /// Der eine Inseratspreis eines Vorgangs: gleiche Rechnung wie im Verkaufs-Fahrplan (Sperrfehler „Preis weicht ab“).
    static func listingPrice(_ analysis: ResaleAnalysis, marketplace: String, strategy: PriceStrategy) -> Double {
        estimate(for: analysis, marketplace: marketplace).listingPrice(for: strategy)
    }

    static func listingPrice(of item: ClosetItem) -> Double? {
        if item.askingPrice > 0 { return item.askingPrice }
        guard let analysis = item.analysis else { return nil }
        return listingPrice(analysis, marketplace: item.marketplace, strategy: item.strategy)
    }
}

// MARK: Verhandeln und Liste (Vorlagen-Blatt Nr. 22, 28)

extension Selling {
    /// Spielraum zum Handeln, nur aus dem eigenen Preis (W-A2): rund 10 % darunter, glatt gerundet.
    /// Keine Zahl aus der groben Orientierung. `nil`, wenn kein eigener Preis da ist oder kein Betrag darunter herauskommt.
    static func haggleFloor(ownPrice: Double) -> Double? {
        guard ownPrice > 1 else { return nil }
        var floor = Money.roundedToFriendly(ownPrice * 0.9)
        if floor >= ownPrice { floor = (ownPrice * 0.9).rounded(.down) }
        return floor > 0 && floor < ownPrice ? floor : nil
    }

    /// „Stell für 30 € ein. Faustregel zum Handeln: Angebote ab etwa 27 € annehmen …“ Nur mit bestätigtem eigenem Preis.
    static func haggleText(ownPrice: Double?, currency: String = "EUR") -> String? {
        guard let ownPrice, let floor = haggleFloor(ownPrice: ownPrice) else { return nil }
        return T("result.haggle", Money.format(ownPrice, currency: currency), Money.format(floor, currency: currency))
    }

    /// Alle Teile als Tabelle (CSV, Semikolon, für Excel und Numbers). Auch ohne Abo.
    static func csv(_ items: [ClosetItem]) -> String {
        let header = [T("csv.title"), T("csv.brand"), T("csv.platform"), T("csv.status"), T("csv.asking"), T("csv.sold"), T("csv.date"),
                      T("csv.condition"), T("csv.flaws")]
        let rows = items.map { item -> [String] in
            let analysis = item.analysis
            // Dieselbe Belegregel wie im Inserat: Name und Marke nur belegt oder bestätigt; der Mangel bleibt immer dabei.
            return [safeTitle(of: item), safeBrand(of: item), ListingPlatform(rawValue: item.marketplace)?.name ?? item.marketplace,
             stackTitle(of: item),
             stackPrice(of: item).map { String(format: "%.2f", $0.price) } ?? "",
             item.soldPrice > 0 ? String(format: "%.2f", item.soldPrice) : "",
             item.createdAt.formatted(date: .numeric, time: .omitted),
             analysis?.condition.title ?? "",
             flawsText(analysis)]
        }
        return ([header] + rows).map { $0.map(csvField).joined(separator: ";") }.joined(separator: "\n")
    }

    private static func csvField(_ value: String) -> String {
        guard value.contains(";") || value.contains("\"") || value.contains("\n") else { return value }
        return "\"" + value.replacingOccurrences(of: "\"", with: "\"\"") + "\""
    }
}

// MARK: Ladenhüter, eigene Änderungen am Inserat (Vorlagen-Blatt Vendly)

extension Selling {
    static let staleDays = 14
    /// Erinnerung an Ladenhüter: nur auf Wunsch (Schalter im Profil), nie von selbst. Standard: aus.
    static let staleReminderKey = "wiederwert.staleReminder"
    static func staleReminderID(for itemID: UUID) -> String { "stale-\(itemID.uuidString)" }

    /// WW-0256: Betrag zum Bearbeiten, ohne Rundung (12,50 bleibt 12,50; ganze Beträge ohne Nachkommastellen).
    static func editablePrice(_ value: Double, locale: Locale = .current) -> String {
        if value == value.rounded() { return String(Int(value)) }
        let text = String(format: "%.2f", value)
        return (locale.decimalSeparator ?? ".") == "," ? text.replacingOccurrences(of: ".", with: ",") : text
    }

    /// WW-0256 (Ehrlichkeit, ab Werk): Die Erinnerung „hat noch keinen Käufer“ absagen, sobald sie nicht mehr stimmt
    /// (verkauft, gelöscht, nicht mehr online). Vorher kam sie auch nach dem Verkauf.
    static func cancelStaleReminder(for itemID: UUID, cancel: ([String]) -> Void = { Reminders.cancel($0) }) {
        cancel([staleReminderID(for: itemID)])
    }
    static func staleReminderWanted(_ defaults: UserDefaults = .standard) -> Bool { defaults.bool(forKey: staleReminderKey) }

    /// WW-0257 (N-1, nur Vorschau „Nach dem Übergeben“): Die Mitteilung „Seit 14 Tagen online“ kommt 14 Tage nach dem Tag,
    /// an dem die Sache online ging (`listedAt`), um 18 Uhr; nicht 14 Tage nach dem letzten Tippen. So stimmt ihr Text auch,
    /// wenn eine zweite Börse dazukommt oder ein Verkauf zurückgenommen wird. Liegt der Zeitpunkt schon hinter uns: `nil`
    /// (keine Mitteilung; der Hinweis in der App nennt dann die echten Tage).
    static func staleReminderDate(listedAt: Date?, now: Date = .now, calendar: Calendar = .current) -> Date? {
        guard let listedAt, let day = calendar.date(byAdding: .day, value: staleDays, to: listedAt),
              let date = calendar.date(bySettingHour: 18, minute: 0, second: 0, of: day), date > now else { return nil }
        return date
    }

    /// WW-0257 (N-1): Ganze Tage seit „online“ für den Ladenhüter-Hinweis in der App (Kalendertage wie in den Einnahmen).
    static func staleDaysOnline(listedAt: Date?, now: Date = .now, calendar: Calendar = .current) -> Int? {
        EarningsLedger.daysOnline(listedAt: listedAt, now: now, calendar: calendar)
    }

    /// Vorschlag zum Preissenken, wenn ein Teil seit mindestens 14 Tagen online ist; nie unter dem schnellen Preis.
    static func staleSuggestion(stage: SaleStage, listedAt: Date?, askingPrice: Double, quickPrice: Double, now: Date = .now) -> Double? {
        guard stage == .listed, let listedAt, askingPrice > 0,
              let days = Calendar.current.dateComponents([.day], from: listedAt, to: now).day, days >= staleDays else { return nil }
        let lower = max(Money.roundedToFriendly(askingPrice * 0.85), Money.roundedToFriendly(quickPrice))
        return lower < askingPrice ? lower : nil
    }

    static func staleSuggestion(of item: ClosetItem, now: Date = .now) -> Double? {
        let quick = item.analysis.map { estimate(for: $0, marketplace: item.marketplace).price(for: .quick) } ?? 0
        return staleSuggestion(stage: item.stage, listedAt: item.listedAt, askingPrice: item.askingPrice, quickPrice: quick, now: now)
    }

    /// WW-0014: Mängel gehen im Inserat-Text nicht verloren, auch nicht durch eigene Textänderungen.
    /// Steht ein bestätigter Mangel (Angabe „Zustand“ samt Mängeln ist bestätigt, `confirmed` enthält "condition") nicht im Text,
    /// hängt diese Funktion eine Zeile „Mängel: …“ / „Flaws: …“ nur mit den fehlenden an. Nichts Unbestätigtes kommt hinzu;
    /// ohne Bestätigung oder ohne Schalter bleibt der Text unverändert.
    static func ensuringFlaws(in text: String, analysis: ResaleAnalysis?, confirmed: Set<String>, newSurface: Bool = NewSurface.isOn) -> String {
        guard newSurface, confirmed.contains("condition"), let analysis else { return text }
        let flaws = analysis.condition.flaws.map(clean).filter { !$0.isEmpty }
        let lower = text.lowercased()
        let missing = flaws.filter { !lower.contains($0.lowercased()) }
        guard !missing.isEmpty else { return text }
        let line = T("listing.f.flaws", missing.joined(separator: ", "))
        return text.isEmpty ? line : text + "\n" + line
    }

    /// Titel und Text mit den eigenen Änderungen des Verkäufers (je Plattform), sonst der Entwurf.
    static func applying(_ edits: [String: String], to listing: (title: String, text: String), platform: ListingPlatform) -> (title: String, text: String) {
        (edits["\(platform.rawValue).title"] ?? listing.title, edits["\(platform.rawValue).text"] ?? listing.text)
    }
}

// MARK: Wochen-Rückblick (Vorlage Vendly „Deine Woche“)

struct WeekReview: Equatable {
    var added = 0
    var listed = 0
    var sold = 0
    var earned: Double = 0
}

extension Selling {
    /// Was in den letzten 7 Tagen passiert ist.
    static func week(_ items: [ClosetItem], now: Date = .now) -> WeekReview {
        week(entries: items.map { ($0.createdAt, $0.listedAt, $0.soldAt, $0.soldPrice) }, now: now)
    }

    static func week(entries: [(created: Date, listed: Date?, sold: Date?, soldPrice: Double)], now: Date = .now) -> WeekReview {
        let start = now.addingTimeInterval(-7 * 24 * 3600)
        var review = WeekReview()
        for entry in entries {
            if entry.created >= start { review.added += 1 }
            if let listed = entry.listed, listed >= start { review.listed += 1 }
            if let sold = entry.sold, sold >= start { review.sold += 1; review.earned += entry.soldPrice }
        }
        return review
    }
}



// MARK: Angebot prüfen (Bereich aus Kaufradar, Entscheidung des Inhabers 28.11.)

/// Urteil über ein fremdes Angebot: verlangter Preis gegen einen belegten Vergleichspreis (verkaufte Artikel, vom Nutzer eingetragen).
/// Gegen die grobe Tabelle gibt es kein Urteil (Eichung Runde 3: sie traf einzelne Teile selten).
enum BargainVerdict: String, Codable {
    case great, fair, pricey, tooHigh

    var title: String { T("bargain.verdict.\(rawValue)") }
    var systemImage: String {
        switch self {
        case .great: return "hand.thumbsup.fill"
        case .fair: return "checkmark.circle.fill"
        case .pricey: return "exclamationmark.circle.fill"
        case .tooHigh: return "xmark.octagon.fill"
        }
    }
}

/// Eine gespeicherte Prüfung (nur auf dem Gerät, ohne Foto). `verdict` nur mit Vergleichspreis.
struct BargainCheck: Codable, Identifiable, Equatable {
    var id = UUID()
    var title: String
    var asking: Double
    var estimate: PriceEstimate
    var verdict: BargainVerdict?
    var offer: Double
    var date: Date
    /// Vergleichspreis aus verkauften Artikeln, den der Nutzer nachgesehen hat. `nil` = keiner, dann kein Urteil.
    var comparison: Double? = nil
}

extension Selling {
    /// Urteil nur gegen einen belegten Vergleichspreis: bis 80 % günstig, bis 100 % fair, bis 120 % eher teuer, darüber zu teuer.
    static func bargainVerdict(asking: Double, comparison: Double?) -> BargainVerdict? {
        guard let comparison, comparison > 0, asking > 0 else { return nil }
        let ratio = asking / comparison
        if ratio <= 0.8 { return .great }
        if ratio <= 1.0 { return .fair }
        if ratio <= 1.2 { return .pricey }
        return .tooHigh
    }

    /// Gegenangebot: reine Rechnung, etwa 15 % unter dem verlangten Preis; mit Vergleichspreis nie darüber.
    static func counterOffer(asking: Double, comparison: Double?) -> Double {
        guard asking > 0 else { return 0 }
        var target = asking * 0.85
        if let comparison, comparison > 0 { target = min(target, comparison) }
        return min(Money.roundedToFriendly(target), asking)
    }

    /// Spielraum beim Weiterverkauf (Vergleichspreis minus Kaufpreis); `nil` ohne Vergleichspreis.
    static func resaleMargin(asking: Double, comparison: Double?) -> Double? {
        guard let comparison, comparison > 0 else { return nil }
        return comparison - asking
    }

    /// Abstand zum Vergleichspreis in Worten („5 € über dem Vergleichspreis“).
    static func bargainDelta(asking: Double, comparison: Double, currency: String = "EUR") -> String {
        let diff = asking - comparison
        if abs(diff) < 0.5 { return T("bargain.delta.same") }
        return T(diff > 0 ? "bargain.delta.above" : "bargain.delta.below", Money.format(abs(diff), currency: currency))
    }

    static let bargainHistoryKey = "wiederwert.bargains"

    static func loadBargains(_ defaults: UserDefaults = .standard) -> [BargainCheck] {
        guard let data = defaults.data(forKey: bargainHistoryKey) else { return [] }
        return (try? JSONDecoder().decode([BargainCheck].self, from: data)) ?? []
    }

    static func saveBargain(_ check: BargainCheck, _ defaults: UserDefaults = .standard) {
        let all = Array(([check] + loadBargains(defaults).filter { $0.id != check.id }).prefix(50))
        if let data = try? JSONEncoder().encode(all) { defaults.set(data, forKey: bargainHistoryKey) }
    }
}


// MARK: Verlauf über die Zeit (Sammlung mit Verlauf, Vorlage Vendly/Bidstitch)

struct MonthEarning: Identifiable, Equatable {
    var id: Date { month }
    let month: Date
    let earned: Double
    let sold: Int
}

extension Selling {
    /// Einnahmen je Monat, die letzten `months` Monate inklusive des laufenden, älteste zuerst.
    static func monthly(sales: [(date: Date, price: Double)], months: Int = 6, now: Date = .now, calendar: Calendar = .current) -> [MonthEarning] {
        guard let current = calendar.date(from: calendar.dateComponents([.year, .month], from: now)) else { return [] }
        return (0..<months).reversed().compactMap { back -> MonthEarning? in
            guard let start = calendar.date(byAdding: .month, value: -back, to: current),
                  let end = calendar.date(byAdding: .month, value: 1, to: start) else { return nil }
            let inMonth = sales.filter { $0.date >= start && $0.date < end }
            return MonthEarning(month: start, earned: inMonth.reduce(0) { $0 + $1.price }, sold: inMonth.count)
        }
    }

    static func monthly(_ items: [ClosetItem], months: Int = 6, now: Date = .now) -> [MonthEarning] {
        monthly(sales: items.compactMap { item in item.soldAt.map { ($0, item.soldPrice) } }, months: months, now: now)
    }
}


// MARK: Agent B: Verkaufen und Drumherum (Preissenkung, Orientierung gegen Erlös, Saison, Erlös über die Zeit)

/// Wie gut die grobe Orientierung zu den eigenen, eingetragenen Verkäufen passte.
struct OrientationAccuracy: Equatable {
    /// Verkäufe mit Orientierung und eingetragenem Erlös.
    var total: Int
    /// Davon innerhalb der Spanne (Grenzen zählen mit).
    var inRange: Int
    /// Erlös minus Mitte der Spanne, im Schnitt. Positiv = über der Mitte.
    var averageDelta: Double
}

/// Ein Punkt der Kurve „Erlös über die Zeit“ (aufaddiert).
struct EarningPoint: Identifiable, Equatable {
    var id: Int
    let date: Date
    let total: Double
}

/// Zeit im Jahr, in der bestimmte Teile gut passen.
enum SaleSeason: String, CaseIterable {
    case autumn, spring, summer, gifts

    func isActive(month: Int) -> Bool {
        switch self {
        case .autumn: return (9...11).contains(month)
        case .spring: return (2...4).contains(month)
        case .summer: return (4...6).contains(month)
        case .gifts: return (11...12).contains(month)
        }
    }

    /// Schlagwörter Deutsch und Englisch, klein geschrieben. Geprüft wird je Wort aus Art und Titel.
    var keywords: [String] {
        switch self {
        case .autumn:
            return ["jacke", "jacket", "mantel", "mäntel", "coat", "parka", "strick", "knit", "pullover", "sweater", "cardigan",
                    "stiefel", "boots", "schal", "scarf", "scarves", "mütze", "beanie", "handschuh", "glove"]
        case .spring:
            return ["übergangsjacke", "windbreaker", "regenjacke", "trenchcoat", "sneaker", "trainers"]
        case .summer:
            return ["kleid", "dress", "shorts", "sandale", "sandal", "bikini", "badeanzug", "badehose", "badeshorts",
                    "swimsuit", "swimwear", "sonnenbrille", "sunglasses"]
        case .gifts:
            return ["tasche", "bag", "uhr", "watch", "schmuck", "jewel", "kette", "necklace", "armband", "bracelet",
                    "ohrring", "earring", "geldbörse", "portemonnaie", "wallet", "gürtel", "belt", "schal", "scarf",
                    "tuch", "parfum", "perfume"]
        }
    }

    var title: String { T("season.\(rawValue).title") }

    /// WW-0079 (Niels' Video 7.12., 00:21): „Zeit für Geschenke“ war unklar; in der neuen Oberfläche ohne Karte.
    func showsCard(surfaceOn: Bool) -> Bool { !(surfaceOn && self == .gifts) }
    var systemImage: String {
        switch self {
        case .autumn: return "leaf.fill"
        case .spring: return "cloud.sun.fill"
        case .summer: return "sun.max.fill"
        case .gifts: return "gift.fill"
        }
    }
}

/// Hinweis im Stapel: Diese noch nicht verkauften Teile passen gerade zur Saison.
struct SeasonHint {
    let season: SaleSeason
    let items: [ClosetItem]
}

extension Selling {
    // MARK: Preissenkung

    /// Vorschlag für den gesenkten Preis: etwa 10 % weniger, nie unter dem unteren Ende der Orientierung.
    static func priceDropSuggestion(askingPrice: Double, floor: Double) -> Double {
        Money.roundedToFriendly(max(askingPrice * 0.9, floor))
    }

    /// Betrag für den Satz „Senke den Preis auf etwa …“: nur, wenn der Vorschlag wirklich unter dem eigenen Preis liegt.
    /// Liegt der eigene Preis schon am oder unter dem unteren Ende der Orientierung, gibt es keinen Betrag (`nil`).
    static func priceDropTarget(askingPrice: Double, floor: Double) -> Double? {
        guard askingPrice > 0 else { return nil }
        let suggestion = priceDropSuggestion(askingPrice: askingPrice, floor: floor)
        return suggestion < askingPrice ? suggestion : nil
    }

    /// Fertige Nachricht an Interessenten. `nil`, solange der Verkäufer den neuen Preis nicht selbst eingestellt hat.
    static func priceDropMessage(title: String, price: Double?, currency: String = "EUR") -> String? {
        guard let price, price > 0 else { return nil }
        let name = title.trimmingCharacters(in: .whitespacesAndNewlines)
        let amount = Money.format(price, currency: currency)
        return name.isEmpty ? T("plan.drop.message.noTitle", amount) : T("plan.drop.message", name, amount)
    }

    // MARK: Orientierung gegen echten Erlös

    static func orientationAccuracy(sales: [(low: Double, high: Double, sold: Double)]) -> OrientationAccuracy? {
        let valid = sales.filter { $0.sold > 0 && $0.high > 0 && $0.low <= $0.high }
        guard !valid.isEmpty else { return nil }
        let inRange = valid.filter { $0.sold >= $0.low && $0.sold <= $0.high }.count
        let delta = valid.reduce(0.0) { $0 + ($1.sold - ($1.low + $1.high) / 2) } / Double(valid.count)
        return OrientationAccuracy(total: valid.count, inRange: inRange, averageDelta: delta)
    }

    /// Nur verkaufte Teile mit Auswertung und eingetragenem Erlös. Verglichen wird mit der allgemeinen Spanne des Teils.
    static func orientationAccuracy(_ items: [ClosetItem]) -> OrientationAccuracy? {
        orientationAccuracy(sales: items.compactMap { item -> (low: Double, high: Double, sold: Double)? in
            guard item.stage.isSold, item.soldPrice > 0, let estimate = item.analysis?.price.normalized, estimate.high > 0 else { return nil }
            return (estimate.low, estimate.high, item.soldPrice)
        })
    }

    /// Zwei Sätze für die Karte: wie viele in der Spanne lagen und der Abstand zur Mitte in ganzen Euro mit „etwa“.
    static func accuracyText(_ accuracy: OrientationAccuracy, currency: String = "EUR") -> (headline: String, detail: String) {
        let single = accuracy.total == 1
        let headline = single
            ? T(accuracy.inRange == 1 ? "accuracy.one.in" : "accuracy.one.out")
            : T("accuracy.inRange", accuracy.inRange, accuracy.total)
        let whole = accuracy.averageDelta.rounded()
        let detail: String
        if abs(whole) < 1 {
            detail = T(single ? "accuracy.one.middle" : "accuracy.delta.middle")
        } else {
            let key = (single ? "accuracy.one." : "accuracy.delta.") + (whole > 0 ? "above" : "below")
            detail = T(key, Money.format(abs(whole), currency: currency))
        }
        return (headline, detail)
    }

    // MARK: Erlös über die Zeit

    /// Aufaddierter Erlös, ältester Verkauf zuerst. Nur Verkäufe mit Betrag.
    static func cumulativeEarnings(sales: [(date: Date, price: Double)]) -> [EarningPoint] {
        var total = 0.0
        return sales.filter { $0.price > 0 }.sorted { $0.date < $1.date }.enumerated().map { index, sale -> EarningPoint in
            total += sale.price
            return EarningPoint(id: index, date: sale.date, total: total)
        }
    }

    static func cumulativeEarnings(_ items: [ClosetItem]) -> [EarningPoint] {
        cumulativeEarnings(sales: items.compactMap { item -> (date: Date, price: Double)? in
            guard item.stage.isSold, let date = item.soldAt else { return nil }
            return (date, item.soldPrice)
        })
    }

    // MARK: Saison

    /// Passt der Text (Art und Titel) zur Saison? Geprüft wird je Wort: gleich, am Wortende („Wollmantel“)
    /// oder, bei längeren Schlagwörtern, am Wortanfang („Stiefeletten“). „Kleidung“ zählt nicht als „Kleid“.
    static func seasonMatches(_ season: SaleSeason, text: String) -> Bool {
        let words = text.lowercased().split { !$0.isLetter }.map(String.init).filter { !$0.hasPrefix("kleidung") }
        return words.contains { word in
            season.keywords.contains { key in
                word == key || word.hasSuffix(key) || (key.count > 3 && word.hasPrefix(key))
            }
        }
    }

    /// Die Saison, zu der gerade die meisten noch nicht verkauften Teile passen. `nil`, wenn nichts passt.
    static func seasonHint(_ items: [ClosetItem], on date: Date = .now, calendar: Calendar = .current) -> SeasonHint? {
        let month = calendar.component(.month, from: date)
        let open = items.filter { !$0.stage.isSold }.map { item -> (item: ClosetItem, text: String, giftable: Bool) in
            let analysis = item.analysis
            let giftable = analysis?.tagsAttached == true || analysis?.condition.grade == "new_with_tags"
            return (item, item.title + " " + (analysis?.item.category ?? ""), giftable)
        }
        var best: SeasonHint?
        for season in SaleSeason.allCases where season.isActive(month: month) {
            let matching = open.filter { ($0.giftable && season == .gifts) || seasonMatches(season, text: $0.text) }.map { $0.item }
            if !matching.isEmpty, matching.count > (best?.items.count ?? 0) {
                best = SeasonHint(season: season, items: matching)
            }
        }
        return best
    }

    static func seasonText(_ hint: SeasonHint) -> String {
        hint.items.count == 1 ? T("season.hint.one") : T("season.hint.many", hint.items.count)
    }
}

// MARK: Agent H: Eine Belegregel für jede Ausgabe (Astra 4, E2; Anforderung Nr. 2)

/// Was an einem Teil als belegt oder vom Verkäufer bestätigt gilt. Nur das darf in Titel, Stapelzeile,
/// Suchbegriff, Tabelle und Plattformtexten stehen.
struct FactBacking: Equatable {
    /// Materialgruppen (z. B. "leather"), die für das ganze Teil belegt oder bestätigt sind.
    var materials: Set<String> = []
    var brand = false
    var size = false
}

/// Ein Material mit seinen Schreibweisen (Deutsch und Englisch, klein geschrieben).
private struct MaterialTerm {
    let group: String
    /// Ganze Wörter („Leder“, „leather“).
    let stems: [String]
    /// Wortenden („Echtleder“, „Schurwolle“). Nur wo kein anderes Wort so endet („kleinen“ ist kein Leinen).
    var suffixes: [String] = []
    /// Wortanfänge deutscher Zusammensetzungen („Lederschuhe“, „Wollpullover“).
    var prefixes: [String] = []
    /// Nur als ganzes Wort und nur im passenden Zusammenhang (englisch „down“).
    var exact: [String] = []
}

/// Ergebnis für ein Wort: bleibt, wird gekürzt („Lederschuhe“ → „Schuhe“) oder entfällt.
private enum WordFix: Equatable {
    case keep
    case replace(String)
    case drop
}

extension Selling {
    /// Reihenfolge zählt: das genauere Material zuerst („Kunstleder“ vor „Leder“, „Baumwolle“ vor „Wolle“).
    private static let materialTerms: [MaterialTerm] = [
        MaterialTerm(group: "fauxLeather", stems: ["kunstleder", "lederimitat", "veganleder", "pleather"], prefixes: ["kunstleder"]),
        MaterialTerm(group: "suede", stems: ["wildleder", "veloursleder", "rauleder", "rauhleder", "suede"],
                     prefixes: ["wildleder", "veloursleder", "rauleder", "rauhleder"]),
        MaterialTerm(group: "nubuck", stems: ["nubukleder", "nubuk", "nubuck"], prefixes: ["nubuk"]),
        MaterialTerm(group: "leather", stems: ["leder", "leather", "lederne", "lederner", "ledernen", "ledernes", "ledernem"],
                     suffixes: ["leder", "leather"], prefixes: ["leder"]),
        MaterialTerm(group: "cotton", stems: ["baumwolle", "cotton"], suffixes: ["baumwolle"], prefixes: ["baumwoll"]),
        MaterialTerm(group: "cashmere", stems: ["kaschmir", "cashmere"], prefixes: ["kaschmir", "cashmere"]),
        MaterialTerm(group: "merino", stems: ["merino"], prefixes: ["merino"]),
        MaterialTerm(group: "mohair", stems: ["mohair"], prefixes: ["mohair"]),
        MaterialTerm(group: "alpaca", stems: ["alpaka", "alpaca"], prefixes: ["alpaka"]),
        MaterialTerm(group: "angora", stems: ["angora"], prefixes: ["angora"]),
        MaterialTerm(group: "wool", stems: ["wolle", "wool", "woolen", "woollen", "wollene", "wollener", "wollenen", "wollenes", "wollenem"],
                     suffixes: ["wolle", "wool"], prefixes: ["woll"]),
        MaterialTerm(group: "silk", stems: ["seide", "silk", "seidene", "seidener", "seidenen", "seidenes", "seidenem"],
                     suffixes: ["seide", "silk"], prefixes: ["seiden"]),
        MaterialTerm(group: "down", stems: ["daune", "daunen"], suffixes: ["daune", "daunen"], prefixes: ["daunen"], exact: ["down"]),
        MaterialTerm(group: "fur", stems: ["pelz", "fur"], suffixes: ["pelz"], prefixes: ["pelz"]),
        MaterialTerm(group: "linen", stems: ["leinen", "linen", "leinene", "leinener", "leinenen", "leinenes"], prefixes: ["leinen"])
    ]

    /// Wörter, die wie ein Material anfangen, aber keins sind (Marken, Verben).
    private static let materialLookalikes: Set<String> = [
        "seidensticker", "woolrich", "woolworth", "woolworths", "wollten", "wolltest", "wolltet", "wollend", "lederer"
    ]
    /// Englisch „down“ ist nur vor diesen Wörtern die Daune („down jacket“), sonst ein Alltagswort („button-down“).
    private static let downFollowers: Set<String> = ["jacket", "coat", "vest", "parka", "filled", "puffer", "feather", "feathers", "gilet"]
    /// Verstärker vor einem Material, die mit ihm entfallen („aus echtem Leder“, „100 % Wolle“).
    private static let materialModifiers: Set<String> = [
        "echt", "echte", "echtes", "echtem", "echter", "echten", "rein", "reine", "reines", "reinem", "reiner", "reinen", "pur", "pure",
        "genuine", "real", "faux", "vegan", "veganes", "veganem", "weiches", "weichem", "feine", "feines", "feinem", "feiner",
        "prozent", "percent", "vermutlich", "probably", "wohl"
    ]
    /// Bindewörter, die vor einem gestrichenen Material nicht allein stehen bleiben.
    private static let danglingConnectors: Set<String> = ["aus", "in", "mit", "und", "oder", "of", "from", "with", "and", "or", "made", "&", "+"]
    /// Teile eines Kleidungsstücks: „Ledersohle“ belegt nur die Sohle, nicht den ganzen Schuh.
    private static let materialPartWords: [String] = [
        "sohle", "sohlen", "futter", "kragen", "besatz", "besätze", "einsatz", "einsätze", "patch", "patches", "knopf", "knöpfe",
        "riemen", "applikation", "applikationen", "detail", "details", "sole", "soles", "lining", "lined", "collar", "trim", "trims",
        "strap", "straps", "label", "etikett", "aufnäher", "paspel", "bündchen", "cuffs"
    ]
    /// Wörter, die das ganze Teil meinen, auch wenn daneben ein Teil genannt ist („Obermaterial Leder, Sohle Gummi“).
    private static let materialWholeWords: [String] = ["obermaterial", "oberstoff", "außen", "aussen", "hauptmaterial", "upper", "outer", "shell"]

    /// Material mit Grundlage: vom Etikett gelesen (oder ältere Antwort ohne diese Auskunft, aber mit Fundstelle).
    /// „Nur vom Aussehen“ (`material_basis` "visual") reicht nicht.
    static func materialHasBasis(_ analysis: ResaleAnalysis) -> Bool {
        guard isBacked(analysis.item.material, analysis.evidence?.material) else { return false }
        return analysis.materialBasis == nil || analysis.materialBasis == "label"
    }

    /// Was an diesem Teil belegt oder bestätigt ist. `confirmed`: Angaben, die der Verkäufer selbst angetippt hat.
    static func backing(_ analysis: ResaleAnalysis, confirmed: Set<String> = []) -> FactBacking {
        let item = analysis.item
        var result = FactBacking()
        result.brand = !clean(item.brand).isEmpty
            && (confirmed.contains("brand") || (isBacked(item.brand, analysis.evidence?.brand) && analysis.brandConfidence != "low"))
        result.size = !clean(item.size).isEmpty && (confirmed.contains("size") || isBacked(item.size, analysis.evidence?.size))
        if !clean(item.material).isEmpty, confirmed.contains("material") || materialHasBasis(analysis) {
            result.materials = materialGroups(in: item.material)
        }
        return result
    }

    /// Materialgruppen, die ein Material-Text für das ganze Teil nennt. „Ledersohle“ oder „Futter: Seide“ zählen nicht.
    static func materialGroups(in material: String) -> Set<String> {
        var text = " " + material.lowercased() + " "
        for connector in [" mit ", " with ", " und ", " and ", " sowie "] { text = text.replacingOccurrences(of: connector, with: ",") }
        var groups: Set<String> = []
        for segment in text.split(whereSeparator: { ",;/\n".contains($0) }) {
            let words = segment.split { !$0.isLetter }.map(String.init)
            let namesPart = words.contains { word in materialPartWords.contains { word.hasSuffix($0) } }
            let namesWhole = words.contains { word in materialWholeWords.contains { word.hasPrefix($0) } }
            if namesPart && !namesWhole { continue }
            for word in words {
                if let group = materialGroup(of: word) { groups.insert(group) }
            }
        }
        // Wildleder und Nubuk sind Leder.
        if groups.contains("suede") || groups.contains("nubuck") { groups.insert("leather") }
        return groups
    }

    /// Gruppe eines Material-Worts („schurwolle“ → "wool", „wollmischung“ → "wool"); `nil`, wenn es kein Material nennt.
    private static func materialGroup(of lower: String) -> String? {
        guard lower.count >= 3, !materialLookalikes.contains(lower) else { return nil }
        for term in materialTerms {
            if term.stems.contains(lower) || term.exact.contains(lower) { return term.group }
            if term.suffixes.contains(where: { lower.hasSuffix($0) }) { return term.group }
            if term.prefixes.contains(where: { lower.hasPrefix($0) }) { return term.group }
        }
        return nil
    }

    /// Prüft ein einzelnes Wort (nur Buchstaben). `next`: das folgende Wort, klein geschrieben.
    private static func fixMaterial(in word: String, backed: Set<String>, next: String) -> WordFix {
        let lower = word.lowercased()
        guard lower.count >= 3, !materialLookalikes.contains(lower) else { return .keep }
        for term in materialTerms {
            if term.exact.contains(lower) {
                if backed.contains(term.group) || !downFollowers.contains(next) { return .keep }
                return .drop
            }
            if term.stems.contains(lower) || term.suffixes.contains(where: { lower.hasSuffix($0) }) {
                return backed.contains(term.group) ? .keep : .drop
            }
            if let prefix = term.prefixes.first(where: { lower.hasPrefix($0) && lower.count - $0.count >= 3 }) {
                if backed.contains(term.group) { return .keep }
                // „Lederschuhe“ → „Schuhe“; der Rest wird noch einmal geprüft („Merinowolle“ → nichts).
                let rest = String(word.dropFirst(prefix.count))
                let upper = word.first?.isUppercase == true
                switch fixMaterial(in: rest, backed: backed, next: next) {
                case .drop: return .drop
                case .replace(let inner): return .replace(upper ? capitalizedFirst(inner) : inner)
                case .keep: return .replace(upper ? capitalizedFirst(rest) : rest)
                }
            }
        }
        return .keep
    }

    private static func capitalizedFirst(_ text: String) -> String {
        guard let first = text.first else { return text }
        return String(first).uppercased() + text.dropFirst()
    }

    private static func letters(of token: String) -> String {
        token.trimmingCharacters(in: CharacterSet.letters.inverted)
    }

    /// Streicht unbelegte Materialwörter aus einem Text. `dropped`: Es ist ein ganzes Materialwort entfallen
    /// (nicht nur ein Wortteil gekürzt); in einem Satz bleibt dann eine Lücke.
    /// `protected`: Wörter, die nie angefasst werden (belegte Marke, wörtlich belegte Wörter wie „Ledersohle“).
    private static func scrubMaterial(_ text: String, backed: Set<String>, protected: Set<String>) -> (text: String, dropped: Bool) {
        let tokens = text.split(whereSeparator: { $0 == " " || $0 == "\n" || $0 == "\t" }).map(String.init)
        var out: [String] = []
        var dropped = false
        for (index, token) in tokens.enumerated() {
            let next = index + 1 < tokens.count ? letters(of: tokens[index + 1]).lowercased() : ""
            let separator: Character? = token.contains("-") ? "-" : (token.contains("/") ? "/" : nil)
            let parts: [String]
            if let separator { parts = token.split(separator: separator).map(String.init) } else { parts = [token] }
            guard !parts.isEmpty else { out.append(token); continue }
            var kept: [String] = []
            for part in parts {
                let word = letters(of: part)
                if word.isEmpty || protected.contains(word.lowercased()) { kept.append(part); continue }
                switch fixMaterial(in: word, backed: backed, next: next) {
                case .keep: kept.append(part)
                case .replace(let shorter): kept.append(part.replacingOccurrences(of: word, with: shorter))
                case .drop: dropped = true
                }
            }
            if kept.isEmpty {
                // Verstärker und Bindewort davor mit streichen: „aus echtem Leder“, „100 % Wolle“.
                while let last = out.last, isModifier(last) { out.removeLast() }
                if let last = out.last, danglingConnectors.contains(last.lowercased()) {
                    out.removeLast()
                    if ["of", "from"].contains(last.lowercased()), out.last?.lowercased() == "made" { out.removeLast() }
                }
            } else {
                out.append(kept.joined(separator: separator.map { String($0) } ?? ""))
            }
        }
        return (out.joined(separator: " "), dropped)
    }

    private static func isModifier(_ token: String) -> Bool {
        let word = letters(of: token).lowercased()
        if word.isEmpty { return token.contains("%") || token.allSatisfy { $0.isNumber } }
        return materialModifiers.contains(word)
    }

    /// Entfernt einen Begriff als ganzes Wort (Groß/Klein egal), z. B. eine unbelegte Marke.
    private static func removing(_ phrase: String, from text: String) -> String {
        let needle = clean(phrase)
        guard needle.count >= 2 else { return text }
        let pattern = "(?i)(?<![\\p{L}\\p{N}])" + NSRegularExpression.escapedPattern(for: needle) + "(?![\\p{L}\\p{N}])"
        return text.replacingOccurrences(of: pattern, with: " ", options: .regularExpression)
    }

    /// Räumt nach dem Streichen auf: keine doppelten Leerzeichen, kein Bindewort oder Satzzeichen am Rand, großer Anfang.
    private static func tidy(_ text: String) -> String {
        var words = text.split(separator: " ").map(String.init)
        let edge = CharacterSet(charactersIn: " ,;:-–/·|&+")
        while let first = words.first, danglingConnectors.contains(first.lowercased()) || first.trimmingCharacters(in: edge).isEmpty { words.removeFirst() }
        while let last = words.last, danglingConnectors.contains(last.lowercased()) || last.trimmingCharacters(in: edge).isEmpty { words.removeLast() }
        let joined = words.joined(separator: " ").replacingOccurrences(of: " ,", with: ",").trimmingCharacters(in: edge)
        return capitalizedFirst(joined)
    }

    /// Wörter, die wörtlich belegt sind, obwohl sie ein Material enthalten: Zusammensetzungen aus Fundstelle oder
    /// Material-Angabe („Ledersohle“). Ein bloßes „Leder“ in der Fundstelle belegt nichts.
    private static func literalWords(_ analysis: ResaleAnalysis, confirmed: Set<String>) -> Set<String> {
        var sources = [analysis.evidence?.kind ?? "", analysis.evidence?.material ?? ""]
        if confirmed.contains("material") || materialHasBasis(analysis) { sources.append(analysis.item.material) }
        var words: Set<String> = []
        for source in sources {
            for word in source.lowercased().split(whereSeparator: { !$0.isLetter }).map(String.init) {
                // Nur Teile des Kleidungsstücks („Ledersohle“, „Seidenfutter“); „Lederjacke“ in der Fundstelle belegt kein Leder.
                if case .replace(let rest) = fixMaterial(in: word, backed: [], next: ""),
                   materialPartWords.contains(where: { rest.lowercased().hasSuffix($0) }) {
                    words.insert(word)
                }
            }
        }
        return words
    }

    /// Wörter, die beim Säubern nicht angefasst werden: wörtlich Belegtes und die belegte Marke („Woolrich“).
    private static func protectedWords(_ analysis: ResaleAnalysis, backing: FactBacking, confirmed: Set<String>) -> Set<String> {
        var words = literalWords(analysis, confirmed: confirmed)
        if backing.brand {
            words.formUnion(analysis.item.brand.lowercased().split(whereSeparator: { !$0.isLetter }).map(String.init))
        }
        return words
    }

    /// Die zentrale Regel als reine Funktion: Titel ohne unbelegtes Material, ohne unbelegte Marke, ohne unbelegte Größe.
    /// „Braune Lederschuhe“ ohne belegtes Obermaterial wird „Braune Schuhe“, „Lederjacke“ wird „Jacke“.
    /// - Parameters:
    ///   - brand, size: Werte der Auswertung; sie entfallen aus dem Titel, wenn `backing` sie nicht deckt.
    ///   - protected: Wörter, die wörtlich belegt sind (klein geschrieben), z. B. „ledersohle“.
    ///   - fallback: steht, wenn nichts übrig bleibt (z. B. die Art des Teils).
    static func safeTitle(_ title: String, brand: String = "", size: String = "", backing: FactBacking,
                          protected: Set<String> = [], fallback: String = "") -> String {
        var text = clean(title)
        if !backing.brand { text = removing(brand, from: text) }
        if !backing.size {
            text = text.replacingOccurrences(of: "(?i)(?<![\\p{L}])(gr\\.\\s*|(größe|groesse|size)[:.]?\\s+)[\\p{L}\\p{N}/]+", with: " ", options: .regularExpression)
            text = removing(size, from: text)
        }
        let result = tidy(scrubMaterial(text, backed: backing.materials, protected: protected).text)
        if result.contains(where: { $0.isLetter }) { return result }
        let other = clean(fallback)
        return other.isEmpty ? T("title.fallback") : other
    }

    /// Titel eines ausgewerteten Teils nach der Belegregel. `title`: ein anderer Ausgangstext (Inserat-Titel, Suchbegriff);
    /// ohne Angabe der Name des Teils. `confirmed`: vom Verkäufer bestätigte Angaben ("material", "brand", "size").
    /// `checksFunction`: WW-0276, `false` für einen eigenen Titel des Verkäufers (bleibt ohne Funktions-Prüfung).
    static func safeTitle(_ analysis: ResaleAnalysis, title: String? = nil, confirmed: Set<String> = [],
                          checksFunction: Bool = true) -> String {
        let backing = Selling.backing(analysis, confirmed: confirmed)
        // WW-0276: „voll funktionsfähig“ im Titel der KI nur, wenn der Verkäufer die Funktion eines Geräts bestätigt hat.
        let source = title ?? analysis.item.title
        let checked = checksFunction && checksFunctionClaims(analysis, confirmed: confirmed)
            ? removingFunctionClaims(fromTitle: source) : source
        return safeTitle(checked, brand: analysis.item.brand, size: analysis.item.size, backing: backing,
                         protected: protectedWords(analysis, backing: backing, confirmed: confirmed),
                         fallback: safeKind(analysis, confirmed: confirmed))
    }

    /// Name eines gespeicherten Teils für Stapel, Fahrplan, Tabelle und Nachrichten. Bestätigt der Verkäufer das Material
    /// später am Teil, steht es wieder im Namen.
    static func safeTitle(of item: ClosetItem) -> String {
        guard let analysis = item.analysis else {
            return safeTitle(item.title, backing: FactBacking(materials: [], brand: true, size: true))
        }
        let stored = clean(item.title)
        // WW-0276: Ein eigener Titel des Verkäufers wird nie auf „funktioniert“ geprüft, nur der Vorschlag.
        let suggested = stored.isEmpty || isSuggestedTitle(stored, analysis: analysis)
        let base = suggested ? analysis.item.title : stored
        return safeTitle(analysis, title: base, confirmed: item.confirmedFacts, checksFunction: suggested)
    }

    /// Art des Teils ohne unbelegtes Material („Lederschuhe“ → „Schuhe“); ohne Art der gesäuberte Name.
    static func safeKind(_ analysis: ResaleAnalysis, confirmed: Set<String> = []) -> String {
        let backing = Selling.backing(analysis, confirmed: confirmed)
        let protected = protectedWords(analysis, backing: backing, confirmed: confirmed)
        let source = clean(analysis.item.category).isEmpty ? analysis.item.title : analysis.item.category
        return safeTitle(source, brand: analysis.item.brand, size: analysis.item.size, backing: backing, protected: protected)
    }

    /// Marke nur, wenn sie belegt oder bestätigt ist; sonst leer.
    static func safeBrand(_ analysis: ResaleAnalysis, confirmed: Set<String> = []) -> String {
        backing(analysis, confirmed: confirmed).brand ? clean(analysis.item.brand) : ""
    }

    static func safeBrand(of item: ClosetItem) -> String {
        guard let analysis = item.analysis else { return clean(item.brand) }
        return safeBrand(analysis, confirmed: item.confirmedFacts)
    }

    /// Beschreibung für das Inserat nach derselben Regel: Sätze mit unbelegter Marke oder unbelegtem Material entfallen,
    /// Zusammensetzungen werden gekürzt („Lederschuhe“ → „Schuhe“). Mängel stehen ohnehin in eigener Zeile darunter.
    static func safeDescription(_ analysis: ResaleAnalysis, confirmed: Set<String> = []) -> String {
        let backing = Selling.backing(analysis, confirmed: confirmed)
        let protected = protectedWords(analysis, backing: backing, confirmed: confirmed)
        let brand = clean(analysis.item.brand)
        let text = clean(analysis.listing.description)
        var sentences: [String] = []
        text.enumerateSubstrings(in: text.startIndex..<text.endIndex, options: .bySentences) { sentence, _, _, _ in
            if let sentence { sentences.append(sentence) }
        }
        // WW-0276: „funktioniert“ bei einem Gerät nur mit Bestätigung des Verkäufers. Es entfällt nur der behauptende
        // Satzteil; Mängel, Verneinungen und Einschränkungen im selben Satz bleiben. Ohne Gerät bleibt jeder Satz, wie er ist.
        let checksFunction = checksFunctionClaims(analysis, confirmed: confirmed)
        let kept = sentences.compactMap { sentence -> String? in
            if !backing.brand, brand.count >= 2, removing(brand, from: sentence) != sentence { return nil }
            let checked = checksFunction ? removingFunctionClaims(fromSentence: sentence).text : sentence
            if checked.isEmpty { return nil }
            let scrubbed = scrubMaterial(checked, backed: backing.materials, protected: protected)
            return scrubbed.dropped ? nil : capitalizedFirst(scrubbed.text)
        }
        return kept.filter { !$0.isEmpty }.joined(separator: " ")
    }

    /// Suchwörter ohne unbelegtes Material und ohne unbelegte Marke („#wolle“ nur mit belegter Wolle).
    static func safeHashtags(_ analysis: ResaleAnalysis, confirmed: Set<String> = []) -> [String] {
        let backing = Selling.backing(analysis, confirmed: confirmed)
        let brand = clean(analysis.item.brand).lowercased().replacingOccurrences(of: " ", with: "")
        return analysis.listing.hashtags.filter { tag in
            let plain = tag.lowercased().replacingOccurrences(of: " ", with: "").replacingOccurrences(of: "#", with: "")
            if !backing.brand, !brand.isEmpty, plain.contains(brand) { return false }
            if dropsFunctionHashtag(plain, analysis: analysis, confirmed: confirmed) { return false }
            return fixMaterial(in: plain, backed: backing.materials, next: "") == .keep
        }
    }

    /// Mängel eines Teils als eine Zeile („Leichte Knötchen an den Ärmeln“); leer ohne Mangel.
    static func flawsText(_ analysis: ResaleAnalysis?) -> String {
        (analysis?.condition.flaws ?? []).map(clean).filter { !$0.isEmpty }.joined(separator: ", ")
    }
}

// MARK: Agent K: Übergabe ohne Reste (W-12), „bei der Plattform ergänzen“ (W-13), gescheiterte Auswertung (W-14)

/// Pflichtangabe einer Plattform, die im übergebenen Inserat fehlt. Wiederwert benennt sie und erfindet sie nicht.
enum PlatformGap: String, CaseIterable {
    case price, size
    var name: String { T("gap.\(rawValue)") }
}

extension ListingPlatform {
    /// Angaben, ohne die sich auf der Plattform kein Inserat veröffentlichen lässt. Vorsichtig gehalten:
    /// Der Preis ist überall Pflicht; die Größe verlangen Vinted und eBay bei Kleidung und Schuhen,
    /// bei Kleinanzeigen ist sie freiwillig (Stand 11/2026, im Gerätetest gegenprüfen, APP.md).
    var requiredFields: [PlatformGap] { self == .kleinanzeigen ? [.price] : [.price, .size] }
}

/// Alles, was bei einer Übergabe das Gerät verlässt (Teilen-Menü, Zwischenablage). Gebaut aus genau einem Teil.
struct HandoverPayload: Equatable {
    let itemID: UUID
    let platform: ListingPlatform
    let title: String
    let text: String
    /// Das Foto dieses Teils für die Übergabe: das Original, oder das freigestellte Bild, wenn der Verkäufer es gewählt hat.
    let photo: Data?
    /// Pflichtangaben der Plattform, die in diesem Inserat fehlen.
    let gaps: [PlatformGap]

    /// Zu wem ein kopierter Text gehört: Teil und Plattform.
    var owner: String { Selling.clipboardOwner(itemID: itemID, platform: platform) }
    /// Text für das Teilen-Menü und die Zwischenablage: Titel, Leerzeile, Beschreibung.
    var shareText: String { title + "\n\n" + text }
    /// Erst ohne Lücke ist die Übergabe vollständig.
    var isComplete: Bool { gaps.isEmpty }
}

/// Merkzettel (nur im Arbeitsspeicher): Was hat Wiederwert zuletzt selbst in die Zwischenablage gelegt, und für wen?
struct ClipboardNote: Equatable {
    var owner: String
    /// Zählerstand der Zwischenablage direkt nach dem eigenen Kopieren.
    var changeCount: Int
}

/// Ergebnis einer Auswertung aus Sicht der App (W-14).
enum ScanVerdict: Equatable {
    /// Brauchbar: Teil erkannt, Name und Inseratstext vorhanden.
    case usable
    /// Kein verkaufbares Teil erkannt oder kein Wert bestimmbar (wie bisher `isUsable == false`).
    case notSellable
    /// Die Antwort kam an, taugt aber nicht für ein Inserat (kein Name oder kein Text).
    case incomplete
}

extension Selling {
    // MARK: W-12: Kein Feld vom vorigen Teil

    static func clipboardOwner(itemID: UUID, platform: ListingPlatform) -> String {
        itemID.uuidString + "|" + platform.rawValue
    }

    /// Der Inhalt einer Übergabe, gebaut nur aus diesem einen Teil. Eigene Änderungen am Text (`edits`) zählen nur,
    /// wenn sie zu diesem Teil gehören (`editsOwner`): Ein Entwurf des vorigen Teils kann so nie hineingeraten.
    /// `confirmed`: Stand der Haken in der Ansicht; ohne Angabe gilt, was am Teil gespeichert ist.
    /// `newSurface`: WW-0005, die gespeicherte Preisart zählt nur mit eingeschaltetem Schalter (sonst Text wie bisher);
    /// ebenso WW-0011, die Kategorie der Plattform im Text.
    static func handoverPayload(for item: ClosetItem, platform: ListingPlatform, showPrice: Bool = true, confirmed: Set<String>? = nil,
                                edits: [String: String] = [:], editsOwner: UUID? = nil,
                                shipping: ShippingChoice = Selling.shipping, newSurface: Bool = NewSurface.isOn,
                                carrier: String = "", signature: String? = nil) -> HandoverPayload? {
        guard let analysis = item.analysis else { return nil }
        let facts = confirmed ?? item.confirmedFacts
        let price = inseratPrice(of: item, showPrice: showPrice)
        let kind = inseratPriceKind(of: item, showPrice: showPrice, newSurface: newSurface)
        let draft = listing(analysis, for: platform, price: price, shipping: shipping, confirmed: facts,
                            parcelLine: parcelListingLine(shippingPlan(item.shippingSelection, platform: platform), choice: shipping),
                            priceKind: kind,
                            categoryLine: newSurface ? PlatformCategory.listingLine(analysis, confirmed: facts, platform: platform) : nil,
                            titleOverride: newSurface ? StackItemEdit.customTitle(of: item) : nil,
                            dimensionsLine: newSurface ? ItemDimensions.line(of: item) : nil,
                            signature: signature ?? (newSurface ? ListingSignature.current() : ""),
                            carrier: newSurface ? carrier : "")
        let own = editsOwner == item.id ? edits : [:]
        var result = applying(own, to: draft, platform: platform)
        result.text = ensuringFlaws(in: result.text, analysis: analysis, confirmed: facts, newSurface: newSurface)
        result.text = ensuringFunctionSafety(in: result.text, analysis: analysis, confirmed: facts)
        return HandoverPayload(itemID: item.id, platform: platform, title: result.title, text: result.text, photo: item.handoverPhoto,
                               gaps: platformGaps(platform: platform, hasPrice: price != nil || PriceKind.coversPrice(kind, on: platform),
                                                  needsSize: needsSize(analysis),
                                                  hasSize: backing(analysis, confirmed: facts).size))
    }

    /// Liegt in der Zwischenablage noch ein Text, den Wiederwert für ein anderes Teil oder eine andere Plattform
    /// hineingelegt hat? Dann wird sie beim Öffnen des neuen Teils geleert. Hat inzwischen jemand anderes etwas kopiert
    /// (der Zählerstand ist weitergelaufen), bleibt sie unberührt. Gelesen wird die Zwischenablage dafür nie.
    static func clipboardIsStale(note: ClipboardNote?, currentOwner: String, changeCount: Int) -> Bool {
        guard let note else { return false }
        return note.owner != currentOwner && note.changeCount == changeCount
    }

    // MARK: W-13: In Wiederwert fertig, Angabe bei der Plattform ergänzen

    /// Gruppen der Preistabelle, bei denen eine Größe zum Inserat gehört (Kleidung und Schuhe; nicht Taschen, Kleines, Sonstiges).
    static let sizedGroups: Set<String> = [
        "tshirt_top", "shirt_blouse", "knitwear", "jeans_trousers", "dress_skirt", "jacket_coat", "vest", "blazer_suit",
        "sportswear", "sneakers_shoes", "boots", "kids", "kids_outerwear"
    ]

    /// Braucht dieses Teil eine Größe? Nach der Gruppe der Auswertung; ältere Antworten ohne Gruppe nur bei
    /// eindeutigen Wörtern für Kleidung und Schuhe. Im Zweifel nein: lieber nichts fordern, was es nicht braucht.
    static func needsSize(_ analysis: ResaleAnalysis) -> Bool {
        if let group = analysis.itemGroup, !group.isEmpty { return sizedGroups.contains(group) }
        guard analysis.isFashionItem else { return false }
        let text = (analysis.item.category + " " + analysis.item.title).lowercased()
        let words = ["pullover", "pulli", "strick", "jacke", "mantel", "hose", "jeans", "kleid", "rock", "hemd", "bluse", "shirt",
                     "sakko", "blazer", "weste", "schuh", "sneaker", "stiefel", "sweater", "jacket", "coat", "trousers", "dress",
                     "skirt", "shoe", "boot"]
        return words.contains { text.contains($0) }
    }

    /// Reine Regel: Welche Pflichtangaben der Plattform fehlen im Inserat?
    static func platformGaps(platform: ListingPlatform, hasPrice: Bool, needsSize: Bool, hasSize: Bool) -> [PlatformGap] {
        platform.requiredFields.filter { field in
            switch field {
            case .price: return !hasPrice
            case .size: return needsSize && !hasSize
            }
        }
    }

    /// Plattform, an die das Teil übergeben wurde (oder die empfohlene); unbekannte Kennungen fallen auf Vinted zurück.
    static func handoverPlatform(of item: ClosetItem) -> ListingPlatform {
        ListingPlatform(rawValue: item.marketplace) ?? .vinted
    }

    /// Fehlende Pflichtangaben eines Teils. Der Preis fehlt, wenn keiner im Inserat steht: bewusst ohne Preis
    /// (`PriceOrigin.none`), nur Orientierung oder ausgeschaltete Preisanzeige. Die Größe fehlt, wenn sie weder
    /// belegt noch vom Verkäufer bestätigt ist (dann steht sie auch nicht im Text).
    static func platformGaps(of item: ClosetItem, platform: ListingPlatform? = nil, showPrice: Bool = true) -> [PlatformGap] {
        guard let analysis = item.analysis else { return [] }
        return platformGaps(platform: platform ?? handoverPlatform(of: item),
                            hasPrice: inseratPrice(of: item, showPrice: showPrice) != nil,
                            needsSize: needsSize(analysis),
                            hasSize: backing(analysis, confirmed: item.confirmedFacts).size)
    }

    /// „Preis“, „Größe“ oder „Preis und Größe“.
    static func gapText(_ gaps: [PlatformGap]) -> String {
        gaps.map(\.name).joined(separator: " " + T("gap.and") + " ")
    }

    /// Wie `nextTask(stage:listingReadyAt:factsConfirmed:priceOpen:)`, dazu W-13: Nach der Übergabe heißt die Aufgabe
    /// „bei der Plattform ergänzen“, solange dort eine Pflichtangabe fehlt. Das Teil geht nicht zurück zu „Angaben prüfen“,
    /// und online ist es weiterhin erst, wenn der Verkäufer das bestätigt.
    static func nextTask(stage: SaleStage, listingReadyAt: Date?, factsConfirmed: Bool, priceOpen: Bool, platformGaps: Bool) -> StackTask? {
        let task = nextTask(stage: stage, listingReadyAt: listingReadyAt, factsConfirmed: factsConfirmed, priceOpen: priceOpen)
        return task == .putOnline && platformGaps ? .completeAtPlatform : task
    }

    /// Wartet das Teil auf eine Angabe bei der Plattform? (Zustand „In Wiederwert fertig, … ergänzen“.)
    static func awaitsPlatform(_ item: ClosetItem, showPrice: Bool = true) -> Bool {
        nextTask(of: item, showPrice: showPrice) == .completeAtPlatform
    }

    /// Die Übergabe zählt erst als vollständig, wenn das Inserat übergeben ist und keine Pflichtangabe fehlt.
    static func handoverComplete(_ item: ClosetItem, showPrice: Bool = true) -> Bool {
        item.listingReadyAt != nil && !(showPrice && priceUnconfirmed(item)) && platformGaps(of: item, showPrice: showPrice).isEmpty
    }

    /// Aufgabe einer Stapelzeile in Worten: wie `StackTask.title`, nur dass die fehlende Angabe und die Plattform
    /// genannt werden („Preis bei Vinted ergänzen“).
    static func taskTitle(of item: ClosetItem, showPrice: Bool = true) -> String? {
        guard let task = nextTask(of: item, showPrice: showPrice) else { return nil }
        guard task == .completeAtPlatform else { return task.title }
        return T("stack.task.completeAtPlatform.named", gapText(platformGaps(of: item, showPrice: showPrice)), handoverPlatform(of: item).name)
    }

    /// Name des Zustands für den Kopf am Teil: „In Wiederwert fertig. Preis bei Vinted ergänzen.“
    static func platformStateText(of item: ClosetItem, showPrice: Bool = true) -> String? {
        guard awaitsPlatform(item, showPrice: showPrice) else { return nil }
        return T("stack.state.atPlatform", gapText(platformGaps(of: item, showPrice: showPrice)), handoverPlatform(of: item).name)
    }

    /// Offen (Messlatte Nr. 37) ist ein Teil in „Angaben prüfen“ und eines, dessen Übergabe noch nicht vollständig ist.
    static func isOpenInStack(_ item: ClosetItem, showPrice: Bool = true) -> Bool {
        stackStatus(of: item, showPrice: showPrice) == .toCheck || awaitsPlatform(item, showPrice: showPrice)
    }

    /// Abschnitte der Stapelliste: wie `stack`, nur dass „Inserat fertig“ geteilt ist in Teile, die noch auf eine
    /// Angabe bei der Plattform warten (zuerst), und wirklich fertige Inserate.
    static func stackSections(_ items: [ClosetItem], showPrice: Bool = true) -> [StackSection] {
        stack(items, showPrice: showPrice).flatMap { group -> [StackSection] in
            guard group.status == .ready else { return [StackSection(status: group.status, atPlatform: false, items: group.items)] }
            let waiting = group.items.filter { awaitsPlatform($0, showPrice: showPrice) }
            let complete = group.items.filter { !awaitsPlatform($0, showPrice: showPrice) }
            return [StackSection(status: .ready, atPlatform: true, items: waiting), StackSection(status: .ready, atPlatform: false, items: complete)]
                .filter { !$0.items.isEmpty }
        }
    }

    // MARK: W-14: Gescheiterte oder unbrauchbare Auswertung

    /// Taugt die Antwort für einen Entwurf? Geprüft wird, was später ausgegeben würde: Name und Text nach der Belegregel.
    static func scanVerdict(_ analysis: ResaleAnalysis) -> ScanVerdict {
        guard analysis.isUsable else { return .notSellable }
        let name = safeTitle(analysis).trimmingCharacters(in: .whitespacesAndNewlines)
        let text = listing(analysis, for: .vinted, price: nil).text.trimmingCharacters(in: .whitespacesAndNewlines)
        let described = !clean(analysis.listing.description).isEmpty || !clean(analysis.item.category).isEmpty
        return name.isEmpty || text.isEmpty || !described ? .incomplete : .usable
    }

    /// Zählt diese Auswertung als Gratis-Teil? Nur ein brauchbares, echtes Ergebnis. Nie ein Beispiel-Ergebnis
    /// (Auswertung nicht eingerichtet) und nie eine unbrauchbare Antwort. Fehler (Netz, Guthaben, Dienst) erreichen
    /// diese Stelle gar nicht: Der Kern zeigt dann die Fehlerseite und zählt nichts.
    static func countsAsFreeItem(_ analysis: ResaleAnalysis, isDemo: Bool) -> Bool {
        !isDemo && scanVerdict(analysis) == .usable
    }

    /// Darf aus dieser Auswertung ein Teil im Stapel werden? Nur aus einem brauchbaren Ergebnis.
    static func mayStore(_ analysis: ResaleAnalysis) -> Bool { scanVerdict(analysis) == .usable }
}

/// Ein Abschnitt der Stapelliste.
struct StackSection: Identifiable {
    var status: StackStatus
    /// „In Wiederwert fertig, bei der Plattform ergänzen“.
    var atPlatform: Bool
    var items: [ClosetItem]
    var id: Int { status.rawValue * 2 + (atPlatform ? 0 : 1) }
    var title: String { atPlatform ? T("stack.section.atPlatform") : status.title }
}

/// WW-0201: Zeile „Versand mit <Dienst>“ aus den festen Angaben je Börse (WW-0195). Nur bei Versand (nicht bei „nur
/// Abholung“ oder ohne Angabe), nur mit eingetragenem Dienst.
enum CarrierLine {
    static func text(carrier: String, shipping: ShippingChoice) -> String? {
        let name = carrier.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !name.isEmpty, shipping == .ship || shipping == .both else { return nil }
        return T("listing.f.carrier", name)
    }
}
