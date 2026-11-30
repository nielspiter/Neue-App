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
        /// Realistischer Wert aller noch nicht verkauften Teile.
        var openValue: Double = 0
        var openCount: Int = 0
        var earned: Double = 0
        var soldCount: Int = 0
        var listedCount: Int = 0

        var averageSale: Double { soldCount > 0 ? earned / Double(soldCount) : 0 }
    }

    static func summary(of items: [ClosetItem]) -> Summary {
        var result = Summary()
        for item in items {
            if item.stage.isSold {
                result.soldCount += 1
                result.earned += item.soldPrice
            } else {
                result.openCount += 1
                if item.stage == .listed { result.listedCount += 1 }
                // Dieselbe Regel wie „Wert im Stapel“: Inseratspreis, sonst der Einstellpreis der gewählten Strategie.
                if let price = listingPrice(of: item) { result.openValue += price }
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
        let kind = clean(item.category).isEmpty ? clean(item.title) : clean(item.category)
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
                          isUnsure: !isBacked(item.material, analysis.evidence?.material)))
        let flaws = analysis.condition.flaws.map(clean).filter { !$0.isEmpty }
        let condition = ([analysis.condition.title] + flaws).joined(separator: ", ")
        facts.append(CheckedFact(id: "condition", label: T("check.condition"), value: condition))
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

    /// Kurzzeile über dem Sammel-Knopf: was mit einem Tipp bestätigt wird („Strickpullover · Lindholm Strick · Sehr gut“).
    static func bulkSummary(_ analysis: ResaleAnalysis) -> String {
        requiredFacts(analysis).map { $0.id == "condition" ? analysis.condition.title : $0.value }.joined(separator: " · ")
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
                        confirmed: Set<String> = [], parcelLine: String? = nil) -> (title: String, text: String) {
        let unsure = Set(factsToConfirm(analysis).filter(\.isUnsure).map(\.id))
        /// Unsichere Angabe nur, wenn der Verkäufer sie einzeln bestätigt hat; sonst wie bisher nur mit Fundstelle.
        func include(_ id: String, _ value: String, _ evidence: String?) -> Bool {
            unsure.contains(id) ? confirmed.contains(id) && !clean(value).isEmpty : isBacked(value, evidence)
        }
        let item = analysis.item
        let title = shorten(clean(analysis.listing.title).isEmpty ? clean(item.title) : clean(analysis.listing.title), to: platform.titleLimit)
        var lines: [String] = []
        if !clean(item.category).isEmpty { lines.append(T("listing.f.kind", clean(item.category))) }
        // Nur belegte Angaben als Tatsache: Sagt die KI „nicht erkennbar“, bleibt die Angabe weg (bis der Verkäufer sie einträgt).
        if include("brand", item.brand, analysis.evidence?.brand) { lines.append(T("listing.f.brand", clean(item.brand))) }
        if include("size", item.size, analysis.evidence?.size) { lines.append(T("listing.f.size", clean(item.size))) }
        if include("material", item.material, analysis.evidence?.material) { lines.append(T("listing.f.material", clean(item.material))) }
        lines.append(T("listing.f.condition", analysis.condition.title))
        let flaws = analysis.condition.flaws.map(clean).filter { !$0.isEmpty }
        if !flaws.isEmpty { lines.append(T("listing.f.flaws", flaws.joined(separator: ", "))) }
        // Gewählte Paketgröße (Shipping.swift) geht vor der allgemeinen Versandart aus dem Profil.
        if let parcelLine, !parcelLine.isEmpty { lines.append(parcelLine) } else if shipping != .unset { lines.append(shipping.listingLine) }
        if let price, price > 0 {
            lines.append(T("listing.f.price", Money.format(price, currency: analysis.price.normalized.currency)))
        }
        var blocks = [clean(analysis.listing.description), lines.joined(separator: "\n")]
        if platform.usesHashtags {
            blocks.append(analysis.listing.hashtags.map { "#" + $0.replacingOccurrences(of: " ", with: "") }.joined(separator: " "))
        }
        return (title, blocks.filter { !$0.isEmpty }.joined(separator: "\n\n"))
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
        guard item.askingPrice > 0, (PriceOrigin(rawValue: item.priceOrigin) ?? .own).isConfirmed else { return nil }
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
    static func soldSearchQuery(_ analysis: ResaleAnalysis) -> String {
        let item = analysis.item
        var parts: [String] = []
        if isBacked(item.brand, analysis.evidence?.brand) { parts.append(clean(item.brand)) }
        let model = clean(analysis.knownModel ?? "")
        if !model.isEmpty, !clean(analysis.evidence?.model ?? "").isEmpty {
            // „Levi's 501“ enthält die Marke schon: dann nur das Modell.
            if let brand = parts.first, model.localizedCaseInsensitiveContains(brand) { parts = [model] } else { parts.append(model) }
        }
        if !clean(item.category).isEmpty { parts.append(clean(item.category)) }
        if isBacked(item.size, analysis.evidence?.size) { parts.append(clean(item.size)) }
        let query = parts.filter { !$0.isEmpty }.joined(separator: " ")
        if !query.isEmpty { return query }
        return analysis.searchQuery.isEmpty ? item.title : analysis.searchQuery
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
    var title: String { T("stack.status.\(self)") }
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

extension Selling {
    static func stackStatus(stage: SaleStage, listingReadyAt: Date?) -> StackStatus {
        if stage.isSold { return .sold }
        if stage == .listed { return .online }
        return listingReadyAt == nil ? .toCheck : .ready
    }

    /// Nr. 37: Ein Teil mit unbestätigtem Preis ist nicht „Inserat fertig“, sondern gehört zu den noch zu prüfenden.
    static func stackStatus(of item: ClosetItem) -> StackStatus {
        let status = stackStatus(stage: item.stage, listingReadyAt: item.listingReadyAt)
        return status == .ready && priceUnconfirmed(item) ? .toCheck : status
    }

    /// Preis steht, ist aber nur aus der Orientierung übernommen (Nr. 37).
    static func priceUnconfirmed(_ item: ClosetItem) -> Bool {
        item.askingPrice > 0 && PriceOrigin(rawValue: item.priceOrigin) == .orientation
    }

    /// Name des Stands für Zeile und Kopf: „Inserat fertig“ erst, wenn auch der Preis bestätigt ist.
    static func stackTitle(of item: ClosetItem) -> String {
        let status = stackStatus(of: item)
        if status == .toCheck, priceUnconfirmed(item) { return T("stack.status.ready.priceOpen") }
        return status.title
    }

    /// Teile je Stand, neueste zuerst innerhalb eines Stands.
    static func stack(_ items: [ClosetItem]) -> [StackGroup] {
        StackStatus.allCases.compactMap { status in
            let group = items.filter { stackStatus(of: $0) == status }.sorted { $0.createdAt > $1.createdAt }
            return group.isEmpty ? nil : StackGroup(status: status, items: group)
        }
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
    /// Untergrenze zum Annehmen von Angeboten: der Zielpreis der gewählten Geduld, glatt gerundet, nie über dem Inseratspreis.
    static func acceptFrom(_ analysis: ResaleAnalysis, marketplace: String, strategy: PriceStrategy) -> Double {
        let estimate = estimate(for: analysis, marketplace: marketplace)
        let floor = Money.roundedToFriendly(estimate.price(for: strategy))
        return min(floor, estimate.listingPrice(for: strategy))
    }

    /// Alle Teile als Tabelle (CSV, Semikolon, für Excel und Numbers). Auch ohne Abo.
    static func csv(_ items: [ClosetItem]) -> String {
        let header = [T("csv.title"), T("csv.brand"), T("csv.platform"), T("csv.status"), T("csv.asking"), T("csv.sold"), T("csv.date")]
        let rows = items.map { item -> [String] in
            [item.title, item.brand, ListingPlatform(rawValue: item.marketplace)?.name ?? item.marketplace,
             stackTitle(of: item),
             stackPrice(of: item).map { String(format: "%.2f", $0.price) } ?? "",
             item.soldPrice > 0 ? String(format: "%.2f", item.soldPrice) : "",
             item.createdAt.formatted(date: .numeric, time: .omitted)]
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
