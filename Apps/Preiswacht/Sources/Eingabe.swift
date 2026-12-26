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
    /// Ausführungen der geholten Seite, solange keine gewählt ist: Das Blatt lässt sich damit wieder öffnen.
    var varianten: [PriceParser.Variant] = []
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
    /// Die geholte Seite nannte einen Preis für genau diese Ausführung. Ohne Netz ist es offen, dann versucht es die App später.
    var lesbar: Bool { offline || (fetchedAt != nil && befund.isEmpty) }
    var abschluss: AddWatchView.Abschluss { .von(link: link, geholt: filled.url, hatEntwurf: hasDraft, lesbar: lesbar) }
    var zeigtMeldung: Bool { !message.isEmpty || !varianten.isEmpty }

    /// Preis heute plus Versand (Grundlage für den Vorschlag).
    var totalToday: Double? { PriceRules.total(price: PriceParser.number(price), shipping: PriceRules.shippingValue(shipping)) }

    /// Kommt der Preis später von der Seite, darf er noch fehlen. Kann die App sie nicht lesen, muss er dastehen.
    var canSave: Bool {
        guard !title.trimmingCharacters(in: .whitespaces).isEmpty else { return false }
        return PriceParser.number(price) != nil || (adresse != nil && abschluss != .merken)
    }

    mutating func sage(_ text: String, hinweis: Bool = false) {
        message = text
        messageIsNote = hinweis
    }

    mutating func suggestTarget() {
        guard !targetEdited, let t = totalToday else { return }
        autoTarget = PriceRules.suggestedTarget(t).editable
        target = autoTarget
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
        let w = Watch(title: title.trimmingCharacters(in: .whitespaces), shop: shop.trimmingCharacters(in: .whitespaces),
                      urlString: url, currency: currency, price: p,
                      source: fromPage ? .web : fromPhoto ? .photo : .manual,
                      targetPrice: PriceParser.number(target), shipping: PriceRules.shippingValue(shipping))
        w.shippingFromShop = samePage && !filled.shipping.isEmpty && shipping == filled.shipping
        guard samePage, !w.links.isEmpty else { return w }
        // Ausführung und Befund gehören zur Seite, egal woher der Preis kommt.
        w.links[0].variantKey = variantKey
        w.links[0].error = befund
        if let fetchedAt, p != nil, fromPage || befund == "from" {
            w.lastCheck = fetchedAt
            w.links[0].inStock = inStock
            w.links[0].checkedAt = fetchedAt
            w.links[0].readAt = fromPage ? fetchedAt : nil
            w.links[0].currency = pageCurrency
        }
        return w
    }
}
