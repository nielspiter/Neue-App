import Foundation

/// Was die zuletzt geholte Shop-Seite ins Formular eingetragen hat. Steht in einem Feld noch genau das, hat der Nutzer es nicht geändert.
struct PageFill: Equatable {
    var url = "", title = "", shop = "", price = "", shipping = ""

    /// Vor dem Abruf einer anderen Adresse: Was unverändert von der vorigen Seite stammt, wird leer, eigene Eingaben bleiben.
    func cleared(_ now: PageFill) -> PageFill {
        func own(_ value: String, _ page: String) -> String { !page.isEmpty && value == page ? "" : value }
        return PageFill(title: own(now.title, title), shop: own(now.shop, shop), price: own(now.price, price), shipping: own(now.shipping, shipping))
    }

    /// Name nach der Wahl einer Ausführung: ersetzt wird nur, was leer ist oder von der Seite stammt.
    func named(_ now: String, variant: String) -> String {
        !variant.isEmpty && (now.trimmingCharacters(in: .whitespaces).isEmpty || now == title) ? variant : now
    }

    /// Der Preis zählt nur als „Shop-Seite“, wenn er unverändert von genau dieser Seite kommt.
    func isPagePrice(_ value: String, link: String) -> Bool { !price.isEmpty && value == price && link == url }
}

/// Der Stand des Formulars „Preis bewachen“ und was daraus wird. Ohne Oberfläche, damit sich der ganze Weg bis zum Sichern prüfen lässt.
struct Eingabe: Equatable {
    var title = ""
    var shop = ""
    var link = "" {
        didSet {
            // Vor dem Formular galt der Hinweis der vorigen Eingabe. „Kein Link gefunden.“ gilt nie länger als die Eingabe, zu der es gehört.
            if link != oldValue, !hasDraft || message == T("add.link.missing") { message = "" }
        }
    }
    var price = ""
    /// Bis eine Seite etwas anderes sagt: die Währung des iPhones.
    var currency = Currencies.device
    /// Währung, die die Shop-Seite genannt hat.
    var pageCurrency: String?
    var shipping = ""
    var target = ""
    var targetEdited = false
    /// Zuletzt automatisch vorgeschlagener Wunschpreis (Eingaben des Nutzers davon unterscheiden).
    var autoTarget = ""
    var message = ""
    /// Die Meldung ist ein Hinweis, kein Fehler: Textfarbe statt Warnfarbe.
    var messageIsNote = false
    /// Felder erst zeigen, wenn es etwas zu prüfen gibt (nach dem Auslesen) oder beim Weg „Von Hand“.
    var hasDraft = false
    /// Es wurde fotografiert: „Neues Foto“ bleibt in Reichweite, auch wenn darauf kein Preis zu erkennen war.
    var hadPhoto = false
    /// Preis, den das Auslesen des Fotos eingetragen hat.
    var photoPrice = ""
    /// Ausführungen der geholten Seite, solange keine gewählt ist.
    var varianten: [PriceParser.Variant] = []
    /// Alle Ausführungen der geholten Seite, auch nach der Wahl: So lässt sie sich noch ändern.
    var angebot: [PriceParser.Variant] = []
    /// Der Nutzer trägt den Preis lieber selbst ein, statt eine Ausführung zu wählen.
    var selbst = false
    var variantKey = ""
    var inStock: Bool?
    /// Was die zuletzt geholte Seite eingetragen hat (vom Nutzer geänderter Preis oder Versand zählt als eigener).
    var filled = PageFill()
    /// Wann diese Seite geladen wurde. Nur das zählt als Prüfung, nicht das Anlegen der Wache.
    var fetchedAt: Date?
    /// Was die geholte Seite der Prüfung entgegensetzt, geschrieben wie in `ShopLink.error`. Leer: nichts.
    var befund = ""

    /// Die eingetippte Adresse in der Form, in der sie geholt und gespeichert wird.
    var adresse: String? { PriceRules.normalizedURL(link)?.absoluteString }
    /// Die Seite war nicht zu erreichen: noch einmal versuchen lassen.
    var offline: Bool { befund == "network" }
    var hatPreis: Bool { PriceParser.number(price) != nil }
    /// Was die Wache aus diesem Formular gleich nach dem Sichern als `Watch.befund` hat. Zum Befund der Seite kommt die Währung: Steht der
    /// Preis in einer anderen als der des Shops, vergleicht die App nichts.
    var pruefstand: String { befund.isEmpty && hatPreis && pageCurrency != nil && pageCurrency != currency ? "currency" : befund }
    /// Die geholte Seite nannte einen Preis für genau diese Ausführung. Ohne Netz ist es offen, dann versucht es die App später.
    var lesbar: Bool { offline || (fetchedAt != nil && pruefstand.isEmpty) }
    var abschluss: AddWatchView.Abschluss { .von(link: link, geholt: filled.url, hatEntwurf: hasDraft, lesbar: lesbar, hatPreis: hatPreis) }

    /// Die Seite nennt mehrere Ausführungen: Im Reiter Link ist das die einzige Frage, das übrige Formular wartet.
    func fragtAusfuehrung(_ way: AddWatchView.Way) -> Bool { way == .link && !varianten.isEmpty && !selbst && abschluss != .linkFehlt }

    /// Der eine volle Knopf unter dem Formular.
    func schritt(_ way: AddWatchView.Way) -> AddWatchView.Abschluss {
        fragtAusfuehrung(way) && abschluss != .holen ? .ausfuehrung : abschluss
    }

    /// Steht unter „Preis merken“: warum die App diesen Preis danach nicht selbst prüft. Sonst nichts.
    var ungeprueft: String? {
        guard abschluss == .merken else { return nil }
        switch pruefstand {
        case "variants": return T("add.unchecked.variants")
        case "currency": return T("add.unchecked.currency", pageCurrency ?? "")
        default: return T("add.unchecked")
        }
    }
    var zeigtMeldung: Bool { !message.isEmpty || !varianten.isEmpty }
    /// „Bitte selbst eintragen“ ist getan: Der Preis steht da, und unter ihm oder dem Knopf steht, dass die App ihn nicht prüft.
    var hinweisErledigt: Bool { abschluss == .merken && [T("add.linkNoPrice"), T("add.fromPrice")].contains(message) }
    /// Die gewählte Ausführung, solange noch der Link dieser Seite im Feld steht.
    var gewaehlt: PriceParser.Variant? {
        guard varianten.isEmpty, befund.isEmpty, adresse == filled.url else { return nil }
        return angebot.first { $0.key == variantKey }
    }

    /// Es steht schon etwas da, das beim Schließen verloren ginge.
    var begonnen: Bool {
        hasDraft || targetEdited || ![title, shop, link, price, shipping].allSatisfy { $0.trimmingCharacters(in: .whitespaces).isEmpty }
    }

    /// Preis heute plus Versand (Grundlage für den Vorschlag).
    var totalToday: Double? { PriceRules.total(price: PriceParser.number(price), shipping: PriceRules.shippingValue(shipping)) }

    /// Im Feld steht ein anderer Link als der geholte: Preis, Name und Laden von dort gelten für ihn nicht. `tippt`: Er wird gerade
    /// eingegeben und ist vielleicht noch keiner.
    func andereSeite(tippt: Bool = false) -> Bool {
        guard hasDraft, !filled.url.isEmpty else { return false }
        return tippt && !link.trimmingCharacters(in: .whitespaces).isEmpty ? adresse != filled.url : abschluss == .holen
    }

    /// Was davon zu zeigen ist: nur, was auch nach dem Holen bliebe. Der alte Stand bleibt gemerkt und kommt mit dem alten Link zurück.
    func sicht(tippt: Bool = false) -> Eingabe {
        guard andereSeite(tippt: tippt) else { return self }
        var s = self
        s.leavePage()
        if s.shop.isEmpty, let host = PriceRules.normalizedURL(link)?.host() { s.shop = PriceRules.shortHost(host) }
        return s
    }

    /// Die Meldung sagt etwas über die geholte Seite, nicht über den neuen Link.
    var giltNurDort: Bool {
        message.isEmpty || ["add.linkNoPrice", "add.fromPrice", "add.newPage", "status.error.network", "status.error.variants"].contains { T($0) == message }
    }

    /// Der Satz über dem Formular. Steht die Frage nach der Ausführung schon als Überschrift da, wiederholt er sie nicht.
    func meldungstext(fragt: Bool) -> String? {
        let frage = T("status.error.variants")
        if fragt { return message.isEmpty || message == frage ? nil : message }
        return message.isEmpty ? frage : message
    }

    /// Steht im Feld Versand etwas, das kein Betrag ist, ginge es beim Sichern still verloren.
    var versandGrund: String? {
        let leer = shipping.trimmingCharacters(in: .whitespaces).isEmpty
        return leer || PriceRules.shippingValue(shipping) != nil ? nil : T("target.unreadable")
    }

    /// Dasselbe im Feld Wunschpreis, das ohne Preis dasteht. Mit Preis gilt statt etwas Unlesbarem der gezeigte Vorschlag.
    var wunschGrund: String? {
        guard totalToday == nil else { return nil }
        let wunsch = Wunsch(target, heute: nil, bisher: nil)
        return [.null, .unlesbar].contains(wunsch.stand) ? wunsch.satz(currency) : nil
    }

    /// Kommt der Preis später von der Seite, darf er noch fehlen. Kann die App sie nicht lesen, muss er dastehen.
    /// Mit Link geht es auch ohne Namen: Den nennt die Seite, bis dahin steht überall der Shop.
    var canSave: Bool {
        guard versandGrund == nil, wunschGrund == nil else { return false }
        guard adresse != nil || !title.trimmingCharacters(in: .whitespaces).isEmpty else { return false }
        return hatPreis || (adresse != nil && abschluss != .preisFehlt)
    }

    mutating func sage(_ text: String, hinweis: Bool = false) {
        message = text
        messageIsNote = hinweis
    }

    /// Der Vorschlag gilt immer für genau den Preis, der dasteht. Ohne Preis gibt es keinen: Sonst bliebe beim Löschen der Vorschlag der
    /// letzten Ziffer stehen.
    mutating func suggestTarget() {
        guard !targetEdited else { return }
        autoTarget = totalToday.map { PriceRules.suggestedTarget($0).editable } ?? ""
        target = autoTarget
    }

    /// Im Preisfeld getippt oder gelöscht. Wer bei mehreren Ausführungen einen Preis einträgt, hat sich entschieden.
    mutating func preisGetippt() {
        if !price.isEmpty, !varianten.isEmpty { selbst = true }
        suggestTarget()
    }

    /// Der Nutzer legt den Wunschpreis selbst fest; leert er ihn, gilt wieder der Vorschlag.
    mutating func setzeWunsch(_ text: String) {
        target = text
        targetEdited = !text.trimmingCharacters(in: .whitespaces).isEmpty
    }

    /// Aus dem Blatt „Wunschpreis“ oder an der Goldlinie gesichert. Wer den Vorschlag so lässt, hat keinen eigenen Preis: Er folgt weiter dem
    /// Preis, auch bei einer anderen Ausführung.
    mutating func sichereWunsch(_ neu: Double?) {
        let vorschlag = totalToday.map(PriceRules.suggestedTarget)
        if let neu, vorschlag.map({ abs($0 - neu) < 0.005 }) != true { return setzeWunsch(neu.editable) }
        setzeWunsch("")
        suggestTarget()
    }

    /// Ein Bild aus der Mediathek. Lässt es sich nicht laden, etwa weil es nur in iCloud liegt, sagt es die Meldung.
    mutating func bild(_ daten: Data?) -> Data? {
        if daten == nil { sage(T("add.failed")) }
        return daten
    }

    /// Was auf dem Foto stand. Der alte Vorschlag gehörte zum alten Preis.
    mutating func gelesen(_ r: TagReading) {
        hasDraft = true
        title = r.title
        shop = r.shop
        price = r.price.editable
        photoPrice = price
        if let code = Currencies.code(r.currency) { currency = code }
        if !r.url.isEmpty, link.isEmpty { link = r.url }
        preisGetippt()
    }

    // MARK: Seite holen

    /// Vor dem Laden: Eine andere Adresse ist ein anderes Produkt. Zurück kommt, ob es eine neue Seite ist und ob ein selbst
    /// getippter Preis dasteht, den sie gleich ersetzt.
    mutating func beginne(_ url: URL) -> (neueSeite: Bool, eigenerPreis: Bool) {
        let neueSeite = !filled.url.isEmpty && filled.url != url.absoluteString
        let eigenerPreis = neueSeite && !price.isEmpty && price != filled.price
        sage("")
        link = AddWatchView.kurz(url)
        if neueSeite { leavePage() }
        filled.url = url.absoluteString
        fetchedAt = nil
        varianten = []
        angebot = []
        selbst = false
        befund = ""
        if shop.isEmpty, let host = url.host() {
            shop = PriceRules.shortHost(host)
            filled.shop = shop
        }
        return (neueSeite, eigenerPreis)
    }

    mutating func geholt(_ found: PriceParser.Found, um zeit: Date = Date()) {
        fetchedAt = zeit
        hasDraft = true
        if title.isEmpty || title == filled.title, let t = found.title {
            title = PriceParser.decodeEntities(t)
            filled.title = title
        }
        if found.needsChoice {
            varianten = found.variants
            angebot = found.variants
            // Ein schon eingetragener Preis bleibt sichtbar.
            selbst = !price.isEmpty
            befund = "variants"
            sage(T("status.error.variants"), hinweis: true)
            return
        }
        variantKey = found.variantKey
        if found.isFromPrice {
            // Ein „ab“-Preis gehört vielleicht zu einer anderen Ausführung: nicht übernehmen, eintragen lassen.
            befund = "from"
            adopt(found.currency)
            sage(T("add.fromPrice"), hinweis: true)
        } else {
            take(price: found.price, currency: found.currency, shipping: found.shipping, stock: found.inStock)
        }
    }

    mutating func gescheitert(_ fehler: PriceFetcher.Failure) {
        hasDraft = true
        befund = fehler.code
        // Dass die Seite keinen Preis nennt, ist kein Fehler des Nutzers.
        if offline { sage(T("status.error.network")) } else { sage(T("add.linkNoPrice"), hinweis: true) }
    }

    mutating func waehle(_ v: PriceParser.Variant) {
        variantKey = v.key
        varianten = []
        befund = ""
        // Der Versand einer vorher gewählten Ausführung gilt nicht für diese.
        if !filled.shipping.isEmpty, shipping == filled.shipping {
            shipping = ""
            filled.shipping = ""
        }
        take(price: v.price, currency: v.currency, shipping: v.shipping, stock: v.inStock)
        let name = filled.named(title, variant: v.name)
        if name != title {
            title = name
            filled.title = name
        }
        sage("")
    }

    /// Was die vorige Seite eingetragen hat, geht, was der Nutzer geschrieben hat, bleibt.
    private mutating func leavePage() {
        let left = filled.cleared(PageFill(title: title, shop: shop, price: price, shipping: shipping))
        if left.price.isEmpty, let pageCurrency, pageCurrency == currency { currency = Currencies.device }
        title = left.title
        shop = left.shop
        price = left.price
        shipping = left.shipping
        if !targetEdited {
            autoTarget = ""
            target = ""
        }
        pageCurrency = nil
        variantKey = ""
        inStock = nil
        filled = PageFill()
        suggestTarget()
    }

    private mutating func adopt(_ raw: String?) {
        pageCurrency = Currencies.code(raw)
        if let pageCurrency { currency = pageCurrency }
    }

    /// Gelesene Werte in die Felder übernehmen.
    private mutating func take(price value: Double, currency code: String?, shipping ship: Double?, stock: Bool?) {
        price = value.editable
        filled.price = price
        adopt(code)
        if shipping.isEmpty || shipping == filled.shipping, let ship {
            shipping = ship.editable
            filled.shipping = shipping
        }
        inStock = stock
        suggestTarget()
    }

    // MARK: Sichern

    /// Die Wache aus diesem Formular. Ohne `lastCheck` sieht die App gleich danach selbst auf der Seite nach.
    func wache(_ way: AddWatchView.Way) -> Watch {
        let p = PriceParser.number(price), url = adresse ?? ""
        let samePage = !filled.url.isEmpty && url == filled.url
        // Stellt der Nutzer Preis oder Währung um, ist es seine Angabe und nicht mehr die der Seite.
        let fromPage = befund.isEmpty && filled.isPagePrice(price, link: url) && (pageCurrency == nil || pageCurrency == currency)
        // Im Reiter Foto kann jetzt auch ein getippter Preis stehen, ohne dass es ein Foto gab.
        let fromPhoto = (way == .photo && hadPhoto) || (!photoPrice.isEmpty && price == photoPrice)
        // Ohne Angabe heißt der Laden wie der Shop im Link. So hat die Wache auch ohne Produktnamen immer einen Namen.
        let laden = shop.trimmingCharacters(in: .whitespaces)
        let w = Watch(title: title.trimmingCharacters(in: .whitespaces), shop: laden.isEmpty ? URL(string: url)?.host().map(PriceRules.shortHost) ?? "" : laden,
                      urlString: url, currency: currency, price: p,
                      source: fromPage ? .web : fromPhoto ? .photo : .manual,
                      targetPrice: PriceParser.number(target), shipping: PriceRules.shippingValue(shipping))
        w.shippingFromShop = samePage && !filled.shipping.isEmpty && shipping == filled.shipping
        guard samePage, !w.links.isEmpty else { return w }
        // Ausführung und Befund gehören zur Seite, egal woher der Preis kommt.
        w.links[0].variantKey = variantKey
        w.links[0].error = befund
        // Die Währung des Shops steht fest, auch wenn der Nutzer in einer anderen rechnet: Die Wache fragt dann gleich danach.
        if p != nil { w.links[0].currency = pageCurrency }
        if let fetchedAt, p != nil, fromPage || befund == "from" {
            w.lastCheck = fetchedAt
            w.links[0].inStock = inStock
            w.links[0].checkedAt = fetchedAt
            w.links[0].readAt = fromPage ? fetchedAt : nil
        }
        return w
    }
}

/// Das Blatt „Wunschpreis“: was die Ziffern im Feld bedeuten, welcher Satz darunter steht und was der Knopf tut.
struct Wunsch: Equatable {
    enum Stand: Equatable {
        /// So viel fehlt noch, genau der Preis von heute, oder der liegt schon so viel darunter.
        case fehlt(Double), gleich, darunter(Double)
        /// Gültig, aber es gibt noch keinen Preis zum Vergleichen.
        case ohnePreis
        /// Leeres Feld: Der bisherige fällt weg, es gab keinen, oder es gilt der Vorschlag (beim Anlegen).
        case entfernt, keiner, vorschlag(Double)
        case null, unlesbar
    }

    /// Was gesichert wird. `nil`: keiner, beim Anlegen der Vorschlag.
    let ziel: Double?
    let stand: Stand

    init(_ text: String, heute: Double?, bisher: Double?, vorschlag: Double? = nil) {
        // Weniger als ein Cent ist kein Preis.
        if let zahl = PriceParser.number(text), zahl >= 0.005 {
            ziel = zahl
            guard let heute, let rest = PriceRules.gap(current: heute, target: zahl) else {
                stand = .ohnePreis
                return
            }
            stand = rest > 0 ? .fehlt(rest) : zahl - heute < 0.005 ? .gleich : .darunter(zahl - heute)
            return
        }
        ziel = nil
        if text.trimmingCharacters(in: .whitespaces).isEmpty {
            stand = vorschlag.map(Stand.vorschlag) ?? (bisher == nil ? .keiner : .entfernt)
        } else {
            let ziffern = text.filter(\.isNumber)
            stand = ziffern.isEmpty || (ziffern.contains { $0 != "0" } && PriceParser.number(text) == nil) ? .unlesbar : .null
        }
    }

    /// Lässt sich das so sichern?
    var gueltig: Bool { ![.keiner, .null, .unlesbar].contains(stand) }

    var knopf: String {
        switch stand {
        case .entfernt: return T("target.remove")
        case .vorschlag: return T("target.suggest.take")
        default: return T("action.save")
        }
    }

    func satz(_ currency: String) -> String? {
        switch stand {
        case .fehlt(let rest): return ziel.map { GapLine.sentence(gap: rest, target: $0, currency: currency) }
        case .gleich: return T("target.same")
        case .darunter(let betrag): return T("target.below", betrag.money(currency))
        case .ohnePreis: return nil
        case .entfernt: return T("target.clear")
        case .keiner: return T("target.none")
        case .vorschlag(let betrag): return T("target.suggest", betrag.money(currency))
        case .null: return T("target.zero")
        case .unlesbar: return T("target.unreadable")
        }
    }
}
