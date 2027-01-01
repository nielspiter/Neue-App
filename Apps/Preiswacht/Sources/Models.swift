import Foundation
import SwiftData
import PhotoCore

/// Ein Messpunkt der Preistreppe (SOLL.md P4). Woher der Preis kam, steht dabei, damit der Nutzer Fehler erkennt (P7).
struct PriceMark: Codable, Hashable, Identifiable {
    enum Source: String, Codable {
        case web, photo, manual
        var label: String {
            switch self {
            case .web: return T("source.web")
            case .photo: return T("source.photo")
            case .manual: return T("source.manual")
            }
        }
    }
    var id = UUID()
    var date: Date
    var price: Double
    var source: Source
    /// Versand, der zu dieser Messung gehörte; festgehalten, sobald ein anderer gilt (`WatchService.settle`). `nil`: Es gilt der heutige,
    /// auch bei Daten aus älteren Fassungen.
    var shipping: Double? = nil
}

/// Ein Shop, in dem dasselbe Produkt angeboten wird (SOLL.md P2). Merkt sich den zuletzt gelesenen Stand dieser Seite.
struct ShopLink: Codable, Hashable, Identifiable {
    var id = UUID()
    var urlString: String
    var shop: String = ""
    var price: Double?
    var shipping: Double?
    /// `nil` = der Shop sagt nichts zur Lieferbarkeit.
    var inStock: Bool?
    /// Wann zuletzt ein Preis gelesen wurde.
    var readAt: Date?
    var checkedAt: Date?
    var error: String = ""
    /// Gewählte Variante der Seite (Artikelnummer), leer = Seite hat nur eine.
    var variantKey: String = ""
    /// Währung, die die Seite nennt (`nil` = keine Angabe, gilt als Währung der Wache).
    var currency: String? = nil

    var url: URL? { PriceRules.normalizedURL(urlString) }
    var displayShop: String { shop.isEmpty ? (url?.host().map(PriceRules.shortHost) ?? "") : shop }

    /// Gründe, die von der Seite selbst kommen. Sie gelten, bis die Seite wieder gelesen wurde.
    static let vonDerSeite: Set<String> = ["variants", "from", "noPrice", "blocked"]

    /// Ein Versuch ohne Preis. Ohne Netz hat die App nichts Neues erfahren, ein bekannter Grund bleibt also stehen.
    mutating func gescheitert(_ grund: String) {
        if grund != "network" || !Self.vonDerSeite.contains(error) { error = grund }
    }
}

/// Ein bewachtes Produkt (SOLL.md P1–P6). Alles nur auf dem iPhone (SwiftData).
@Model
final class Watch {
    var uuid: UUID = UUID()
    var title: String = ""
    /// Laden oder Shop als Text (Domain oder Name), nie ein Logo.
    var shop: String = ""
    var urlString: String = ""
    var currency: String = "EUR"
    var targetPrice: Double?
    /// Versandkosten (optional, `nil` = unbekannt). Wunschpreis-Vergleich und Anzeige rechnen Preis + Versand.
    var shipping: Double?
    /// Der Versand kam von der Shop-Seite (dann wechselt er mit dem Shop), nicht vom Nutzer.
    var shippingFromShop: Bool = false
    /// Alle Shops zu diesem Produkt. `urlString`/`shop` zeigen immer auf den derzeit günstigsten.
    var links: [ShopLink] = []
    var createdAt: Date = Date()
    var marks: [PriceMark] = []
    var lastCheck: Date?
    /// Nur noch für Wachen aus älteren Fassungen ohne Shop-Liste. Was gerade gilt, sagt `befund`.
    var lastError: String = ""
    /// Zuletzt gemeldeter Preis, damit derselbe Treffer nicht zweimal meldet.
    var notifiedPrice: Double?
    // Nachkauf-Wache (P6)
    var purchasedAt: Date?
    var purchasePrice: Double?
    var deadline: Date?
    /// Zeitzone, in der gekauft wurde. Kauftag und Frist gelten dort, egal wo das iPhone gerade ist. `nil` bei Käufen aus älteren Fassungen.
    var purchaseZone: String?
    var archived: Bool = false

    init(title: String, shop: String, urlString: String = "", currency: String = "EUR", price: Double?,
         source: PriceMark.Source, targetPrice: Double? = nil, shipping: Double? = nil, now: Date = Date()) {
        self.uuid = UUID()
        self.title = title
        self.shop = shop
        self.urlString = urlString
        self.currency = currency
        self.createdAt = now
        self.shipping = shipping
        if let price { marks = [PriceMark(date: now, price: price, source: source)] }
        if PriceRules.normalizedURL(urlString) != nil {
            links = [ShopLink(urlString: urlString, shop: shop, price: source == .web ? price : nil, shipping: source == .web ? shipping : nil,
                              readAt: source == .web && price != nil ? now : nil)]
        }
        self.targetPrice = targetPrice ?? PriceRules.total(price: price, shipping: shipping).map(PriceRules.suggestedTarget)
    }

    var url: URL? { PriceRules.normalizedURL(urlString) }
    var sortedMarks: [PriceMark] { marks.sorted { $0.date < $1.date } }
    var current: Double? { sortedMarks.last?.price }
    var lowest: Double? { marks.map(\.price).min() }
    /// Aktueller Preis plus Versand: Grundlage für Wunschpreis-Vergleich, Abstand und Pegel.
    var currentTotal: Double? { sortedMarks.last.map(mitVersand) }
    /// Preis einer Messung mit dem Versand, der damals galt: Wechselt später der Shop, ändert sich ihre Zahl nicht mehr.
    func mitVersand(_ m: PriceMark) -> Double { m.price + max(0, m.shipping ?? shipping ?? 0) }
    /// Was heute zu einem Preis dazukommt: Der Wunschpreis meint den Preis mit Versand, der bezahlte Preis nach dem Kauf nicht.
    var aufschlag: Double { isPurchased ? 0 : max(0, shipping ?? 0) }
    /// So steht eine Messung da: vor dem Kauf mit ihrem Versand, danach ohne.
    func betrag(_ m: PriceMark) -> Double { isPurchased ? m.price : m.price + max(0, m.shipping ?? aufschlag) }
    /// Kennzahlen aus den Messpunkten (Durchschnitt, Tiefster, Höchster), jede so gerechnet, wie sie dasteht.
    var stats: PriceRules.Stats? {
        PriceRules.stats(marks.map { m in
            var gezeigt = m
            gezeigt.price = betrag(m)
            return gezeigt
        })
    }
    var isPurchased: Bool { purchasedAt != nil }
    /// Shop, auf den `url` gerade zeigt.
    var currentLink: ShopLink? { links.first { $0.urlString == urlString } }
    /// Der günstigste Shop meldet „nicht lieferbar“.
    var isSoldOut: Bool { currentLink?.inStock == false }
    /// Wann zuletzt irgendein Shop gelesen wurde. Von da an wird gerechnet, nicht ab jetzt: So nennt der Knopf immer den Shop,
    /// dessen Preis groß dasteht, auch wenn seitdem nichts mehr geprüft wurde.
    private var stand: Date { links.compactMap(\.readAt).max() ?? .distantPast }

    /// Die eine Regel, ob der Preis eines Shops zählt, für Treppe, Alarm, Reihenfolge und Knopf: gelesen, eindeutig, in der Währung
    /// der Wache und nicht älter als drei Tage.
    func zaehlt(_ link: ShopLink, um zeit: Date) -> Bool {
        link.price != nil && !["variants", "from"].contains(link.error) && sameCurrency(link)
            && zeit.timeIntervalSince(link.readAt ?? .distantPast) < PriceRules.linkFreshness
    }

    /// Shops nach Gesamtpreis, günstigster lieferbarer oben. Was nicht mehr zählt, steht darunter.
    var rankedLinks: [ShopLink] {
        let stand = self.stand
        return links.sorted { a, b in
            let za = zaehlt(a, um: stand), zb = zaehlt(b, um: stand)
            if za != zb { return za }
            // Andere Währung: Die Zahlen sind nicht vergleichbar, also ans Ende.
            if sameCurrency(a) != sameCurrency(b) { return sameCurrency(a) }
            let sa = a.inStock != false, sb = b.inStock != false
            if (a.price != nil) != (b.price != nil) { return a.price != nil }
            if sa != sb { return sa }
            return (linkTotal(a) ?? .infinity) < (linkTotal(b) ?? .infinity)
        }
    }

    /// Nur Shops in der Währung der Wache zählen für „günstigster“, Treppe und Alarm.
    func sameCurrency(_ link: ShopLink) -> Bool { link.currency == nil || link.currency == currency }

    /// Preis plus Versand in einem Shop. Ein vom Nutzer eingetragener Versand gilt für alle Shops.
    func linkTotal(_ link: ShopLink) -> Double? {
        // Eigener Versand steht in der Währung der Wache und zählt nur dort.
        let own = shipping != nil && !shippingFromShop && sameCurrency(link)
        return PriceRules.total(price: link.price, shipping: own ? shipping : link.shipping)
    }

    /// Vorschlag für den bezahlten Preis, wenn in diesem Shop gekauft wurde: dessen gelesener Preis, sonst der letzte bekannte.
    /// Rechnet der Shop in einer anderen Währung, passt der bekannte Preis nicht: leer.
    func paidSuggestion(in link: ShopLink?) -> String {
        if let price = link?.price { return price.editable }
        guard link.map(sameCurrency) ?? true else { return "" }
        return current?.editable ?? ""
    }

    /// Was beim Öffnen von „Gekauft“ schon im Feld steht: der zuletzt bekannte Preis. Rechnet der Shop anders als die Wache, nur dessen
    /// eigener Preis, sonst nichts: 99 € sind keine 99 CHF.
    var paidAtOpening: String {
        currentLink.map(sameCurrency) ?? true ? (current?.editable ?? "") : paidSuggestion(in: currentLink)
    }

    /// Die Währung ist wählbar, solange kein Shop-Preis mit eigener Währung in der Treppe steht.
    var canChangeCurrency: Bool {
        !marks.contains { $0.source == .web } || links.allSatisfy { $0.currency == nil } || shopsLeftCurrency
    }

    /// In der Treppe stehen Shop-Preise, aber kein verbliebener Shop rechnet noch in dieser Währung (Shopwechsel).
    /// Dann hilft kein Umdeuten: Mit der neuen Währung beginnt die Treppe neu.
    var shopsLeftCurrency: Bool {
        !isPurchased && !links.isEmpty && marks.contains { $0.source == .web } && !links.contains(where: sameCurrency)
    }

    /// Andere Währung. Eigene Preise behalten ihre Zahl (nur die Auszeichnung war falsch); nach einem Shopwechsel wird neu gemessen.
    func changeCurrency(to code: String) {
        guard code != currency else { return }
        if shopsLeftCurrency { restart(in: code) } else {
            currency = code
            notifiedPrice = nil
        }
    }

    /// Alles, was in der alten Währung steht, fällt weg.
    func restart(in code: String) {
        marks = []
        targetPrice = nil
        shipping = nil
        shippingFromShop = false
        notifiedPrice = nil
        lastCheck = nil
        currency = code
    }

    /// Alle gelesenen Shops nennen dieselbe andere Währung als die Wache: Dann ist wohl der eigene Preis falsch ausgezeichnet.
    var suggestedCurrency: String? {
        let read = Set(links.compactMap(\.currency))
        guard canChangeCurrency, !marks.isEmpty || targetPrice != nil else { return nil }
        // Kein Shop zählt mehr: auch bei mehreren fremden Währungen fragen, zuerst die des ersten Shops.
        if shopsLeftCurrency { return links.first?.currency }
        guard read.count == 1, let code = read.first, code != currency else { return nil }
        return code
    }

    /// Ein Kauf, der vorher nicht bewacht wurde.
    static func purchase(title: String, shop: String, link: String, paid: Double, currency: String, date: Date, days: Int) -> Watch {
        let url = PriceRules.normalizedURL(link)
        let w = Watch(title: title, shop: shop.isEmpty ? (url?.host().map(PriceRules.shortHost) ?? "") : shop,
                      urlString: url?.absoluteString ?? "", currency: currency, price: paid, source: .manual, now: date)
        w.purchasedAt = date
        w.purchasePrice = paid
        w.deadline = deadline(from: date, days: days)
        w.purchaseZone = TimeZone.current.identifier
        return w
    }

    /// Wachen aus älteren Fassungen haben nur `urlString`: einmal in die Shop-Liste übernehmen.
    func adoptLegacyLink() {
        guard links.isEmpty, url != nil else { return }
        links = [ShopLink(urlString: urlString, shop: shop, error: lastError)]
    }

    /// Was die App an diesem Shop hindert: nichts (""), sein letzter Fehler oder die fremde Währung.
    func zustand(_ link: ShopLink) -> String {
        sameCurrency(link) || ShopLink.vonDerSeite.contains(link.error) ? link.error : "currency"
    }

    /// Die eine Stelle, an der steht, ob die App diese Wache selbst prüft. Abgeleitet aus allen Shops, unabhängig von deren Reihenfolge:
    /// Ein lesbarer Shop genügt, danach zählt einer, der nur ohne Netz war, sonst der Grund, bei dem der Nutzer am meisten tun kann.
    var befund: String {
        guard !links.isEmpty else { return url == nil ? "" : lastError }
        let alle = Set(links.map { zustand($0) })
        return ["", "network", "variants", "from", "noPrice", "blocked", "currency"].first { alle.contains($0) } ?? "network"
    }

    /// Gewählte Ausführung eines Shops. Damit ist die Frage beantwortet; gelesen wird sie bei der nächsten Prüfung.
    func waehle(_ variant: String, for link: UUID) {
        guard let i = links.firstIndex(where: { $0.id == link }) else { return }
        links[i].variantKey = variant
        links[i].error = ""
    }

    /// Weiteren Shop hinzufügen. `false`, wenn der Link ungültig ist oder schon in der Liste steht.
    @discardableResult
    func addLink(_ text: String) -> Bool {
        guard let new = PriceRules.normalizedURL(text) else { return false }
        adoptLegacyLink()
        guard !links.contains(where: { $0.urlString == new.absoluteString }) else { return false }
        links.append(ShopLink(urlString: new.absoluteString, shop: new.host().map(PriceRules.shortHost) ?? ""))
        if links.count == 1 { urlString = new.absoluteString }
        return true
    }

    /// Fügt einen eingegebenen Link hinzu. Zurück kommt, was dagegen spricht: kein Link, oder er steht schon in der Liste.
    func nimmLink(_ text: String) -> String? {
        if addLink(text) { return nil }
        return T(PriceRules.normalizedURL(text) == nil ? "add.link.missing" : "shops.known")
    }

    /// Versand von Hand; leer löscht ihn. Zurück kommt, was dagegen spricht: Dann bleibt der bisherige.
    func nimmVersand(_ text: String) -> String? {
        let betrag = PriceRules.shippingValue(text)
        guard betrag != nil || text.trimmingCharacters(in: .whitespaces).isEmpty else { return T("target.unreadable") }
        // Der eigene Versand gilt für alle Shops, also auch für jede frühere Messung.
        if betrag != shipping { for i in marks.indices { marks[i].shipping = nil } }
        shipping = betrag
        shippingFromShop = false
        notifiedPrice = nil
        return nil
    }

    /// Ein leerer Name geht nur, wenn dafür der Shop dasteht.
    func kannHeissen(_ text: String) -> Bool { !text.trimmingCharacters(in: .whitespaces).isEmpty || !displayShop.isEmpty }

    func benenne(_ text: String) {
        if kannHeissen(text) { title = text.trimmingCharacters(in: .whitespaces) }
    }

    func removeLink(_ id: UUID) {
        // Ohne Produktnamen heißt die Wache wie ihr Shop, auch wenn sein Link gleich weg ist.
        if title.isEmpty, shop.isEmpty { shop = displayShop }
        links.removeAll { $0.id == id }
        if !links.contains(where: { $0.urlString == urlString }) {
            let next = rankedLinks.first
            urlString = next?.urlString ?? ""
            if let next { shop = next.displayShop }
        }
    }

    var displayShop: String { shop.isEmpty ? (url?.host().map(PriceRules.shortHost) ?? "") : shop }

    /// Der günstigste lieferbare Shop in der Währung der Wache.
    private var bestLink: ShopLink? {
        let stand = self.stand
        return rankedLinks.first { zaehlt($0, um: stand) && $0.inStock != false }
    }

    /// Wohin der Knopf führt: der günstigste Shop, sonst der bisherige.
    var shopURL: URL? { bestLink?.url ?? url }
    /// Name genau dieses Shops.
    var shopName: String { bestLink?.displayShop ?? displayShop }
    /// „Zu shop-c.example“; ohne Namen „Zum Shop“.
    var shopButton: String { shopName.isEmpty ? T("hit.shop") : T("hit.shopNamed", shopName) }

    /// „Für 75 € zu shop-c.example“: nur, wenn der Laden und sein Preis bekannt sind und es wirklich dieser Preis ist.
    var shopButtonMitPreis: String? {
        guard !shopName.isEmpty, let total = currentTotal, let current, let link = currentLink, link.id == bestLink?.id,
              let gelesen = link.price, abs(gelesen - current) < 0.005 else { return nil }
        return T("hit.shopPrice", total.money(currency), shopName)
    }

    /// Messung löschen. Die letzte verbliebene bleibt; zurück kommt die gelöschte, damit sie sich wiederherstellen lässt.
    func removeMark(_ id: UUID) -> PriceMark? {
        guard marks.count > 1, let i = marks.firstIndex(where: { $0.id == id }) else { return nil }
        return marks.remove(at: i)
    }

    /// Gelöschte Messung wieder einsetzen: Die Zeit bestimmt ihre Stelle.
    func restoreMark(_ mark: PriceMark) {
        guard !marks.contains(where: { $0.id == mark.id }) else { return }
        marks.append(mark)
    }

    /// Gelöschte Messung und der Stand gleich danach. Ändert sich inzwischen etwas anderes (neuer Preis, andere Währung, Kauf),
    /// passt sie nicht mehr hinein, und das Rückgängig fällt weg.
    struct RemovedMark: Equatable {
        let mark: PriceMark
        let currency: String
        let purchased: Bool
        let shipping: Double?
        let left: Set<UUID>
    }

    func take(_ id: UUID) -> RemovedMark? {
        removeMark(id).map { RemovedMark(mark: $0, currency: currency, purchased: isPurchased, shipping: shipping, left: Set(marks.map(\.id))) }
    }

    func canUndo(_ gone: RemovedMark) -> Bool {
        currency == gone.currency && isPurchased == gone.purchased && shipping == gone.shipping && Set(marks.map(\.id)) == gone.left
    }

    /// `false`, wenn die Messung nicht mehr passt; dann bleibt alles, wie es ist.
    @discardableResult
    func undo(_ gone: RemovedMark) -> Bool {
        guard canUndo(gone) else { return false }
        restoreMark(gone.mark)
        return true
    }

    /// Derselbe Kalendertag wie am Ort des Kaufs, als Mittag am jetzigen Ort. So steht überall derselbe Tag, auch in Tokio nach einem
    /// Kauf in Los Angeles. Ohne gemerkte Zeitzone unverändert.
    func purchaseDay(_ date: Date, calendar: Calendar = TextLanguage.calendar) -> Date {
        guard let zone = purchaseZone.flatMap(TimeZone.init(identifier:)) else { return date }
        var there = calendar
        there.timeZone = zone
        var parts = there.dateComponents([.era, .year, .month, .day], from: date)
        parts.hour = 12
        return calendar.date(from: parts) ?? date
    }

    /// Letzter Tag der Frist, gezählt am Ort des Kaufs.
    func deadlineDay(_ calendar: Calendar = TextLanguage.calendar) -> Date? { deadline.map { purchaseDay($0, calendar: calendar) } }

    /// Mittags am letzten Tag der Frist: So bleibt es in jeder Zeitzone in der Nähe derselbe Tag.
    static func deadline(from date: Date, days: Int, calendar: Calendar = TextLanguage.calendar) -> Date? {
        calendar.date(byAdding: .day, value: days, to: date).flatMap { calendar.date(bySettingHour: 12, minute: 0, second: 0, of: $0) }
    }

    /// Vorletzter zu letzter Preis: fällt, steigt oder gleich.
    var trend: PriceRules.Trend {
        let m = sortedMarks
        guard m.count >= 2 else { return .flat }
        return PriceRules.trend(from: m[m.count - 2].price, to: m[m.count - 1].price)
    }

    func add(price: Double, source: PriceMark.Source, at date: Date = Date()) {
        marks.append(PriceMark(date: date, price: price, source: source))
        if marks.count > 400 { marks = Array(sortedMarks.suffix(400)) }
    }
}

/// Regeln ohne Seiteneffekte (testbar).
enum PriceRules {
    enum Trend: Equatable { case down, up, flat }

    /// Gratis-Wachen ohne Abo (SOLL.md 8).
    static let freeWatches = 3
    /// Standard-Frist der Nachkauf-Wache in Tagen (14 Tage Widerruf im Online-Handel).
    static let defaultDeadlineDays = 14
    /// Kein Abruf derselben Seite öfter als einmal pro Stunde (SOLL.md 10, Annahme).
    static let minInterval: TimeInterval = 3600

    static func canAdd(activeCount: Int, hasAccess: Bool) -> Bool { hasAccess || activeCount < freeWatches }

    /// Vorschlag für den Wunschpreis: 10 % unter dem aktuellen Preis, auf ganze Euro abgerundet (bei kleinen Preisen auf 10 Cent).
    static func suggestedTarget(_ price: Double) -> Double {
        let raw = price * 0.9
        return raw >= 20 ? raw.rounded(.down) : (raw * 10).rounded(.down) / 10
    }

    static func trend(from a: Double, to b: Double) -> Trend {
        if b < a - 0.004 { return .down }
        if b > a + 0.004 { return .up }
        return .flat
    }

    /// Preis plus Versand (eine Stelle für alle Vergleiche). Ohne Versandangabe nur der Preis.
    static func total(price: Double?, shipping: Double?) -> Double? {
        guard let price else { return nil }
        return price + max(0, shipping ?? 0)
    }

    /// So heißt „kostet nichts“ in den acht Sprachen der App, ohne Akzente geschrieben. Jede gilt überall: Das Wort steht oft im Shop.
    private static let kostenlos: Set<String> = [
        "frei", "gratis", "kostenlos", "kostenfrei", "umsonst", "versandkostenfrei", "versandfrei", "portofrei", "free",
        "gratuit", "gratuite", "offert", "offerte", "gratuito", "gratuita", "kosteloos", "darmowa", "darmowy", "darmowe", "darmo", "bezplatna", "bezplatny", "bezplatnie",
    ]
    /// Was daneben stehen darf, ohne den Sinn zu ändern („Free shipping“, „Livraison gratuite“).
    private static let versandwort: Set<String> = [
        "versand", "lieferung", "shipping", "delivery", "livraison", "port", "envio", "entrega", "spedizione", "consegna", "portes", "frete",
        "verzending", "levering", "bezorging", "wysylka", "dostawa", "za",
    ]

    /// Versand aus dem Eingabefeld: leer = unbekannt (`nil`), „0“ und „frei“ = versandkostenfrei.
    static func shippingValue(_ text: String) -> Double? {
        let t = text.trimmingCharacters(in: .whitespaces)
        let worte = t.folding(options: [.caseInsensitive, .diacriticInsensitive], locale: Locale(identifier: "en_US")).lowercased()
            .replacingOccurrences(of: "ł", with: "l").split { !$0.isLetter }.map(String.init)
        let digits = t.filter(\.isNumber)
        if worte.contains(where: { kostenlos.contains($0) }) {
            // „frei ab 50 €“ und „nicht frei“ sagen etwas anderes: lieber nachfragen als raten.
            let eindeutig = worte.allSatisfy { kostenlos.contains($0) || versandwort.contains($0) || $0 == "eur" }
            return eindeutig && digits.allSatisfy { $0 == "0" } ? 0 : nil
        }
        if let v = PriceParser.number(t) { return v }
        return !digits.isEmpty && digits.allSatisfy { $0 == "0" } ? 0 : nil
    }

    /// Wunschpreis „x % unter heute“, auf Cent gerundet (Schnellknöpfe −5/−10/−15 %).
    static func target(from price: Double, percentOff: Double) -> Double {
        ((price * (1 - percentOff)) * 100).rounded() / 100
    }

    /// Kennzahlen der Preistreppe (gegen Schein-Rabatte).
    struct Stats: Equatable {
        var average: Double
        var lowest: Double
        var lowestDate: Date
        var highest: Double
        var count: Int
    }

    static func stats(_ marks: [PriceMark]) -> Stats? {
        guard !marks.isEmpty else { return nil }
        let sorted = marks.sorted { $0.date < $1.date }
        let prices = sorted.map(\.price)
        let minPrice = prices.min() ?? sorted[0].price
        // Bei gleichem Tiefstpreis zählt der jüngste Messpunkt („Tiefster vor X Tagen“).
        let low = sorted.last(where: { $0.price == minPrice }) ?? sorted[0]
        return Stats(average: prices.reduce(0, +) / Double(prices.count), lowest: low.price, lowestDate: low.date,
                     highest: prices.max() ?? low.price, count: prices.count)
    }

    /// Abweichung vom Durchschnitt als Anteil (−0,12 = 12 % darunter). `nil` ohne Durchschnitt.
    static func deviation(current: Double?, average: Double) -> Double? {
        guard let current, average > 0 else { return nil }
        return (current - average) / average
    }

    /// Ganze Kalendertage seit einem Datum (0 = heute).
    static func daysSince(_ date: Date, now: Date = Date(), calendar: Calendar = TextLanguage.calendar) -> Int {
        max(0, calendar.dateComponents([.day], from: calendar.startOfDay(for: date), to: calendar.startOfDay(for: now)).day ?? 0)
    }

    /// Messpunkte für einen Zeitraum der Preistreppe. Der letzte Preis vor dem Beginn wird als Startstufe am Beginn eingesetzt,
    /// damit die Treppe nicht in der Luft anfängt.
    static func marks(_ sorted: [PriceMark], since start: Date?) -> [PriceMark] {
        guard let start else { return sorted }
        var out = sorted.filter { $0.date >= start }
        if let before = sorted.last(where: { $0.date < start }) {
            out.insert(PriceMark(id: before.id, date: start, price: before.price, source: before.source, shipping: before.shipping), at: 0)
        }
        return out
    }

    /// Wie weit der Preis noch über dem Wunschpreis liegt (0 = erreicht). `nil` ohne Preis oder Ziel.
    static func gap(current: Double?, target: Double?) -> Double? {
        guard let current, let target else { return nil }
        // Halbe Cent sind Rechenreste, kein Abstand („noch 0,00 €“).
        return current - target < 0.005 ? 0 : current - target
    }

    /// Was in der Liste neben einer Wache steht: höchstens eine Aussage.
    enum Status: Equatable { case soldOut, hint(String), currency(String), reached, left(Double), none }

    static func status(_ w: Watch) -> Status {
        if w.isSoldOut { return .soldOut }
        // Ohne gewählte Ausführung wird nie geprüft. Beim „ab“-Preis zählt der selbst eingetragene Preis weiter.
        let befund = w.befund
        if befund == "variants" || (befund == "from" && w.current == nil) { return .hint(befund) }
        if let code = w.suggestedCurrency { return .currency(code) }
        if let gap = PriceRules.gap(current: w.currentTotal, target: w.targetPrice) {
            if gap == 0 { return .reached }
            // Der Shop lässt sich nicht mehr lesen: Das ist wichtiger als der alte Abstand. Ohne Netz bleibt er stehen.
            return ["blocked", "noPrice"].contains(befund) ? .hint(befund) : .left(gap)
        }
        return befund.isEmpty ? .none : .hint(befund)
    }

    /// Anteil für die Pegellatte: 1 = am Ziel, 0 = mindestens 50 % über dem Ziel.
    static func fill(current: Double?, target: Double?) -> Double {
        guard let current, let target, target > 0 else { return 0 }
        if current <= target { return 1 }
        let over = (current - target) / target
        return max(0, min(1, 1 - over / 0.5))
    }

    enum Alert: Equatable {
        case reached(price: Double)
        case droppedAfterPurchase(price: Double, saving: Double)
    }

    /// Soll gemeldet werden? Nur bei neuem, niedrigerem Preis als beim letzten Treffer.
    static func alert(for watch: Watch, newPrice: Double, now: Date = Date(), calendar: Calendar = TextLanguage.calendar) -> Alert? {
        if let last = watch.notifiedPrice, newPrice >= last - 0.004 { return nil }
        if watch.isPurchased {
            guard let paid = watch.purchasePrice, newPrice < paid - 0.004 else { return nil }
            // Der letzte Fristtag zählt ganz, nicht nur bis zur Uhrzeit des Kaufs.
            if let deadline = watch.deadlineDay(calendar), daysLeft(until: deadline, now: now, calendar: calendar) < 0 { return nil }
            return .droppedAfterPurchase(price: newPrice, saving: paid - newPrice)
        }
        // Wunschpreis gilt für Preis + Versand.
        guard let target = watch.targetPrice, let sum = PriceRules.total(price: newPrice, shipping: watch.shipping),
              sum <= target + 0.004 else { return nil }
        return .reached(price: sum)
    }

    /// Liegt der Preis über dem Ziel (Wunschpreis bzw. bezahlter Preis)?
    static func isAboveGoal(_ watch: Watch, price: Double) -> Bool {
        if watch.isPurchased { return watch.purchasePrice.map { price >= $0 - 0.004 } ?? false }
        guard let target = watch.targetPrice, let sum = total(price: price, shipping: watch.shipping) else { return false }
        return sum > target + 0.004
    }

    /// Verbleibende ganze Tage bis zur Frist (0 = heute, negativ = vorbei).
    static func daysLeft(until deadline: Date, now: Date = Date(), calendar: Calendar = TextLanguage.calendar) -> Int {
        calendar.dateComponents([.day], from: calendar.startOfDay(for: now), to: calendar.startOfDay(for: deadline)).day ?? 0
    }

    /// So lange zählt ein gelesener Shop-Preis, wenn die Seite danach nicht mehr erreichbar ist.
    static let linkFreshness: TimeInterval = 3 * 86_400

    /// Wie viele Wachen gerade ihren Preis haben, für die Zahl am Reiter: dieselbe Frage wie Titel und Zeile.
    static func treffer(_ watches: [Watch]) -> Int { watches.filter { !$0.archived && !$0.isPurchased && status($0) == .reached }.count }

    /// Reihenfolge auf dem Start: echte Treffer zuerst, dann der kleinste Abstand in Geld; ohne Ziel oder Preis ans Ende.
    static func closestFirst(_ a: Watch, _ b: Watch) -> Bool {
        let ta = status(a) == .reached, tb = status(b) == .reached
        if ta != tb { return ta }
        let ga = gap(current: a.currentTotal, target: a.targetPrice) ?? .infinity
        let gb = gap(current: b.currentTotal, target: b.targetPrice) ?? .infinity
        return ga == gb ? a.createdAt > b.createdAt : ga < gb
    }

    static func isDue(lastCheck: Date?, now: Date = Date()) -> Bool {
        guard let lastCheck else { return true }
        return now.timeIntervalSince(lastCheck) >= minInterval
    }

    /// Link aus der Eingabe (auch ohne https://, auch aus geteiltem Text mit Link darin). Immer verschlüsselt: iOS sperrt http.
    static func normalizedURL(_ text: String) -> URL? {
        let trimmed = text.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !trimmed.isEmpty else { return nil }
        if let detector = try? NSDataDetector(types: NSTextCheckingResult.CheckingType.link.rawValue),
           let match = detector.firstMatch(in: trimmed, range: NSRange(trimmed.startIndex..., in: trimmed)),
           let url = match.url, let scheme = url.scheme?.lowercased(), scheme == "https" || scheme == "http" {
            return secure(url)
        }
        // Eine Adresse ohne Anfang, deren Endung iOS nicht kennt („laden.example/p/1“).
        guard trimmed.range(of: #"^[\p{L}\d-]+(\.[\p{L}\d-]+)*\.\p{L}{2,}(:\d+)?([/?#]\S*)?$"#, options: .regularExpression) != nil else { return nil }
        return URL(string: "https://" + trimmed)
    }

    private static func secure(_ url: URL) -> URL {
        guard url.scheme?.lowercased() == "http", var parts = URLComponents(url: url, resolvingAgainstBaseURL: false) else { return url }
        parts.scheme = "https"
        if parts.port == 80 { parts.port = nil }
        return parts.url ?? url
    }

    /// Fehlertext zur letzten Prüfung.
    static func errorText(_ code: String) -> String {
        switch code {
        case "noPrice": return T("status.error.noPrice")
        case "blocked": return T("status.error.blocked")
        case "variants": return T("status.error.variants")
        case "from": return T("status.error.from")
        case "currency": return T("row.currency")
        default: return T("status.error.network")
        }
    }

    /// „www.mediamarkt.de“ → „mediamarkt.de“.
    static func shortHost(_ host: String) -> String {
        host.hasPrefix("www.") ? String(host.dropFirst(4)) : host
    }
}

/// Währungen für die Auswahl am Preisfeld.
enum Currencies {
    static let common = ["EUR", "CHF", "GBP", "PLN", "USD", "SEK", "DKK", "NOK", "CZK", "HUF", "RON", "BRL", "CAD", "AUD"]

    /// Währung der iPhone-Region.
    static var device: String { Locale.current.currency?.identifier ?? "EUR" }

    /// Die Liste, mit der gerade geltenden Währung an erster Stelle, falls sie sonst fehlte.
    static func choices(including code: String) -> [String] { common.contains(code) ? common : [code] + common }

    static func name(_ code: String) -> String {
        guard let name = AppLang.locale.localizedString(forCurrencyCode: code) else { return code }
        return code + " · " + name
    }

    /// Angabe einer Seite → dreistelliges Kürzel. Unklares („$“, „kr“) bleibt unbekannt.
    static func code(_ raw: String?) -> String? {
        guard let text = raw?.trimmingCharacters(in: .whitespacesAndNewlines), !text.isEmpty else { return nil }
        switch text.lowercased() {
        case "€": return "EUR"
        case "£": return "GBP"
        case "zł", "zl": return "PLN"
        case "fr.", "sfr.": return "CHF"
        default: break
        }
        let upper = text.uppercased()
        return upper.count == 3 && upper.allSatisfy { $0.isASCII && $0.isLetter } ? upper : nil
    }
}

/// Gelöscht? Nach dem Löschen darf niemand mehr Felder lesen oder schreiben (SwiftData stürzt sonst ab).
/// Ein Eintrag, der noch nie gespeichert war, gilt nicht als gelöscht: Seine Felder lassen sich lesen.
extension PersistentModel {
    var isGone: Bool { isDeleted || (modelContext == nil && persistentModelID.storeIdentifier != nil) }
}
