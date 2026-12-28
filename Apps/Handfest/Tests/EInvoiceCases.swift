import Foundation
#if !EINVOICE_GENERATOR
@testable import Handfest
#endif

/// Beispiel-E-Rechnungen für die Prüfung gegen das amtliche Regelwerk (KoSIT: EN 16931 + XRechnung 3.0.2).
/// Dieselbe Datei nutzen die Tests der App und `qa/e-rechnung-pruefen.sh`, das bei jedem Testlauf mitläuft und den
/// Lauf abbricht, sobald eine Datei die Prüfung nicht besteht. Die Fälle entstehen mit dem echten Speicher der App
/// (Umwandeln, Abschlag, Storno), nicht mit nachgebauten Dokumenten. Alle Namen und Nummern sind erfunden.
@MainActor
enum EInvoiceCases {
    struct Sample {
        var name: String
        var document: BillingDocument
        var company: Company
        var xml: String { XRechnungCII.xml(for: document, company: company) }
    }

    static func date(_ y: Int, _ m: Int, _ d: Int) -> Date {
        var c = DateComponents(); c.year = y; c.month = m; c.day = d; c.hour = 12
        c.timeZone = TimeZone(identifier: "Europe/Berlin")
        return Calendar(identifier: .gregorian).date(from: c)!
    }

    static func company(smallBusiness: Bool = false) -> Company {
        var c = Company()
        c.party = Party(name: "Malerbetrieb Kraus", contactPerson: "Jonas Kraus", street: "Hauptstr. 4", postcode: "80331",
                        city: "München", email: "info@maler-kraus.example", phone: "089 123456",
                        vatID: smallBusiness ? "" : "DE123456789")
        c.party.taxNumber = "143/123/45678"
        c.iban = "DE02 1203 0000 0000 2020 51"
        c.bic = "BYLADEM1001"
        c.isSmallBusiness = smallBusiness
        return c
    }

    static func customer() -> Party {
        var p = Party(name: "Hausverwaltung Berg & Söhne", street: "Am Markt 1", postcode: "80333", city: "München")
        p.email = "rechnung@berg-soehne.example"
        return p
    }

    static func items() -> [LineItem] {
        [
            LineItem(title: "Wand spachteln und streichen", quantityMilli: 42_500, unit: .squareMetre, unitPriceCents: 1_890),
            LineItem(title: "Anfahrt", quantityMilli: 1_000, unit: .lumpSum, unitPriceCents: 3_500),
            LineItem(title: "Fachbuch", quantityMilli: 1_000, unit: .piece, unitPriceCents: 2_000, tax: .reduced)
        ]
    }

    /// 180,00 € netto zu 19 % = 34,20 € Steuer = 214,20 € brutto (das Rechenbeispiel der Tests).
    static func simpleItems(tax: TaxRate = .full) -> [LineItem] {
        [LineItem(title: "Türen lackieren", quantityMilli: 2_000, unit: .piece, unitPriceCents: 9_000, tax: tax)]
    }

    static func store(_ company: Company? = nil) -> BillingStore {
        let store = BillingStore(fileURL: nil)
        store.saveCompany(company ?? EInvoiceCases.company())
        return store
    }

    static func document(_ kind: DocumentKind, in store: BillingStore, items: [LineItem], day: Int = 1) -> BillingDocument {
        var doc = store.draft(kind, date: date(2026, 12, day))
        doc.customer = customer()
        doc.buyerReference = "Auftrag 77"
        doc.items = items
        store.save(doc)
        return doc
    }

    private static func sample(_ name: String, _ id: UUID, in store: BillingStore) -> Sample {
        let doc = store.document(id)!
        return Sample(name: name, document: doc, company: store.issuer(for: doc))
    }

    static func all() -> [Sample] {
        var result: [Sample] = []

        // 1 Zwei Steuersätze
        do {
            let s = store()
            let d = document(.invoice, in: s, items: items())
            result.append(sample("standard", d.id, in: s))
            // 2 Storno dazu
            s.markSent(d.id, date: date(2026, 12, 1))
            let storno = s.cancel(d.id, date: date(2026, 12, 20))!
            result.append(sample("storno", storno.id, in: s))
        }
        // 3 Rabatt und Teilzahlung
        do {
            let s = store()
            var d = document(.invoice, in: s, items: items())
            d.discountBasisPoints = 300
            d.payments = [Payment(date: date(2026, 12, 15), amountCents: 20_000)]
            s.save(d)
            result.append(sample("rabatt-teilzahlung", d.id, in: s))
        }
        // 4 Kleinunternehmer (§ 19 UStG), ohne USt-IdNr.
        do {
            let s = store(company(smallBusiness: true))
            let d = document(.invoice, in: s, items: Array(items().prefix(2)))
            result.append(sample("kleinunternehmer", d.id, in: s))
        }
        // 5 E-Mail des Kunden fehlte und wurde über die Prüfliste ergänzt
        do {
            let s = store()
            var d = document(.invoice, in: s, items: items())
            d.customer.email = ""
            s.save(d)
            d.customer.email = " rechnung@berg-soehne.example "
            s.save(d)
            result.append(sample("kunden-email-ergaenzt", d.id, in: s))
        }
        // 6 § 13b: Steuerschuldnerschaft des Kunden, USt-IdNr. mit Leerzeichen und klein getippt; 7 Storno dazu
        do {
            let s = store()
            var d = document(.invoice, in: s, items: simpleItems(tax: .reverseCharge))
            d.customer.vatID = "de 987 654 321"
            d.addNote(T(TaxNote.reverseCharge.textKey))
            s.save(d)
            result.append(sample("par13b", d.id, in: s))
            s.markSent(d.id, date: date(2026, 12, 1))
            result.append(sample("storno-par13b", s.cancel(d.id, date: date(2026, 12, 20))!.id, in: s))
        }
        // 8 Abschlag 30 %, 9 Schlussrechnung mit diesem Abschlag, 10 Storno der Schlussrechnung
        do {
            let s = store()
            let offer = document(.offer, in: s, items: simpleItems())
            let partial = s.partialInvoice(from: offer.id, basisPoints: 3_000, date: date(2026, 12, 2))!
            s.markSent(partial.id, date: date(2026, 12, 2))
            result.append(sample("abschlag", partial.id, in: s))
            let final = s.convertToInvoice(offer.id, date: date(2026, 12, 16))!
            result.append(sample("schlussrechnung", final.id, in: s))
            s.markSent(final.id, date: date(2026, 12, 16))
            result.append(sample("storno-schlussrechnung", s.cancel(final.id, date: date(2026, 12, 20))!.id, in: s))
        }
        // 11 Zwei Abschläge, zwei Steuersätze, Rabatt, Teilzahlung auf die Schlussrechnung
        do {
            let s = store()
            var offer = document(.offer, in: s, items: items())
            offer.discountBasisPoints = 250
            s.save(offer)
            for (points, day) in [(3_000, 2), (2_000, 9)] {
                let partial = s.partialInvoice(from: offer.id, basisPoints: points, date: date(2026, 12, day))!
                s.markSent(partial.id, date: date(2026, 12, day))
            }
            let final = s.convertToInvoice(offer.id, date: date(2026, 12, 16))!
            s.addPayment(Payment(date: date(2026, 12, 18), amountCents: 10_000), to: final.id)
            result.append(sample("schlussrechnung-zwei-abschlaege", final.id, in: s))
        }
        // 12 Schlussrechnung mit Abschlag nach § 13b
        do {
            let s = store()
            var offer = document(.offer, in: s, items: simpleItems(tax: .reverseCharge))
            offer.customer.vatID = "DE987654321"
            offer.note = T(TaxNote.reverseCharge.textKey)
            s.save(offer)
            let partial = s.partialInvoice(from: offer.id, basisPoints: 5_000, date: date(2026, 12, 2))!
            s.markSent(partial.id, date: date(2026, 12, 2))
            result.append(sample("schlussrechnung-par13b", s.convertToInvoice(offer.id, date: date(2026, 12, 16))!.id, in: s))
        }
        // 13 Abzug als eigene Position mit negativem Preis, Sonder- und Steuerzeichen im Text
        do {
            let s = store()
            var d = document(.invoice, in: s, items: items() + [
                LineItem(title: "Nachlass <Farbe & Lack>", detail: "Zeile 1\nZeile 2\u{000B}", unitPriceCents: -5_000)
            ])
            d.note = "Danke für den \"Auftrag\" & bis bald \u{0008}"
            s.save(d)
            result.append(sample("abzug-sonderzeichen", d.id, in: s))
        }
        // 14 Schlussrechnung storniert und als neue Rechnung kopiert: zieht den Abschlag weiter ab
        do {
            let s = store()
            let offer = document(.offer, in: s, items: simpleItems())
            let partial = s.partialInvoice(from: offer.id, basisPoints: 3_000, date: date(2026, 12, 2))!
            s.markSent(partial.id, date: date(2026, 12, 2))
            let final = s.convertToInvoice(offer.id, date: date(2026, 12, 5))!
            s.markSent(final.id, date: date(2026, 12, 5))
            _ = s.cancel(final.id, date: date(2026, 12, 6))
            result.append(sample("kopie-schlussrechnung", s.duplicate(final.id, date: date(2026, 12, 7))!.id, in: s))
        }
        // 15 Abschlag noch mit 19 %, danach Kleinunternehmer; 16 umgekehrt
        for small in [false, true] {
            let s = store(company(smallBusiness: small))
            let offer = document(.offer, in: s, items: simpleItems())
            let partial = s.partialInvoice(from: offer.id, basisPoints: 3_000, date: date(2026, 12, 2))!
            s.markSent(partial.id, date: date(2026, 12, 2))
            s.saveCompany(company(smallBusiness: !small))
            let final = s.convertToInvoice(offer.id, date: date(2027, 1, 5))!
            result.append(sample(small ? "abschlag-vor-regelbesteuerung" : "abschlag-vor-kleinunternehmer", final.id, in: s))
        }
        // 17 Kunde in Österreich mit seiner USt-IdNr.
        do {
            let s = store()
            var d = document(.invoice, in: s, items: simpleItems())
            d.customer = Party(name: "Bau Huber GmbH", street: "Ring 7", postcode: "5020", city: "Salzburg", countryCode: "AT",
                               email: "rechnung@huber.example", vatID: "ATU12345678")
            s.save(d)
            result.append(sample("kunde-oesterreich", d.id, in: s))
        }
        // 18 Skonto 2 % bei 10 Tagen, 19 Storno dazu
        do {
            let s = store()
            var d = document(.invoice, in: s, items: simpleItems())
            d.skonto = Skonto(basisPoints: 200, days: 10)
            s.save(d)
            result.append(sample("skonto", d.id, in: s))
            s.markSent(d.id, date: date(2026, 12, 1))
            result.append(sample("storno-skonto", s.cancel(d.id, date: date(2026, 12, 20))!.id, in: s))
        }
        // 20 Schlussrechnung nach einem Abschlag vor der Arbeit, mit 2,5 % Skonto auf den Rest; 21 Storno dieses Abschlags
        do {
            let s = store()
            let offer = document(.offer, in: s, items: simpleItems())
            let partial = s.partialInvoice(from: offer.id, basisPoints: 3_000, date: date(2026, 12, 2))!
            s.markSent(partial.id, date: date(2026, 12, 2))
            var final = s.convertToInvoice(offer.id, date: date(2026, 12, 16))!
            final.skonto = Skonto(basisPoints: 250, days: 7)
            s.save(final)
            result.append(sample("schlussrechnung-skonto", final.id, in: s))
            result.append(sample("storno-abschlag", s.cancel(partial.id, date: date(2026, 12, 17))!.id, in: s))
        }
        // 22 Nur 0 % (Photovoltaik), über mehrere Tage; 23 0 % mit Abschlag und 19 % gemischt
        do {
            let s = store()
            var d = document(.invoice, in: s, items: simpleItems(tax: .zero))
            d.serviceDate = date(2026, 11, 23)
            d.serviceEnd = date(2026, 11, 27)
            s.save(d)
            result.append(sample("null-prozent-zeitraum", d.id, in: s))
            let offer = document(.offer, in: s, items: simpleItems(tax: .zero) + simpleItems())
            let partial = s.partialInvoice(from: offer.id, basisPoints: 3_000, date: date(2026, 12, 2))!
            s.markSent(partial.id, date: date(2026, 12, 2))
            result.append(sample("schlussrechnung-null-prozent", s.convertToInvoice(offer.id, date: date(2026, 12, 16))!.id, in: s))
        }
        return result
    }

    /// Eigenwillige Eingaben (Grenzfälle der Vorprüfung): Jede ist entweder gültig oder wird von der Prüfliste gesperrt.
    struct EdgeCase {
        var sample: Sample
        /// Was die Prüfliste beanstandet; leer = darf raus und muss dann gültig sein.
        var gaps: [ChecklistItem.Key]
    }

    static func edgeCases() -> [EdgeCase] {
        let s = store()
        var result: [EdgeCase] = []
        func add(_ name: String, _ items: [LineItem], _ change: (inout BillingDocument) -> Void = { _ in }) {
            var doc = document(.invoice, in: s, items: items)
            change(&doc)
            s.save(doc)
            let gaps = s.checks(for: s.document(doc.id)!).filter { !$0.ok }.map(\.key)
            result.append(EdgeCase(sample: sample(name, doc.id, in: s), gaps: gaps))
        }
        add("ustid-unbekanntes-land", simpleItems()) { $0.customer.vatID = "XX12345678" }
        add("ustid-mit-text", simpleItems()) { $0.customer.vatID = "USt-IdNr. DE123456789" }
        add("ustid-frankreich", simpleItems()) { $0.customer.vatID = "FR12345678901" }
        add("ustid-griechenland", simpleItems()) { $0.customer.vatID = "EL123456789" }
        add("titel-nur-steuerzeichen", [LineItem(title: "\u{0008}", unitPriceCents: 100)])
        add("titel-unsichtbar", [LineItem(title: "\u{200B}\u{00A0}", unitPriceCents: 100)])
        add("titel-sonderzeichen", [LineItem(title: "Tür 🚪 \u{2028} ok", detail: "a\r\nb", unitPriceCents: 100)])
        add("ort-nur-steuerzeichen", simpleItems()) { $0.customer.city = "\u{0007}" }
        add("kunde-nur-steuerzeichen", simpleItems()) { $0.customer.name = "\u{0007}" }
        add("land-unbekannt", simpleItems()) { $0.customer.countryCode = "" }
        add("referenz-unsichtbar", simpleItems()) { $0.buyerReference = "\u{200B}" }
        add("rabatt-hebt-sich-auf", [LineItem(title: "a", unitPriceCents: 10_000), LineItem(title: "b", unitPriceCents: -10_000, tax: .reduced)]) {
            $0.discountBasisPoints = 500
        }
        add("rabatt-teils-negativ", [LineItem(title: "a", unitPriceCents: 10_000), LineItem(title: "b", unitPriceCents: -2_000, tax: .reduced)]) {
            $0.discountBasisPoints = 500
        }
        add("nullbetrag", [LineItem(title: "Kulanz", unitPriceCents: 0)])
        add("menge-null", [LineItem(title: "Kulanz", quantityMilli: 0, unitPriceCents: 500)])
        add("nur-gutschrift", [LineItem(title: "Gutschrift", unitPriceCents: -5_000)])
        add("photovoltaik", [LineItem(title: "PV-Anlage", unitPriceCents: 1_000_000, tax: .zero), LineItem(title: "b", unitPriceCents: 2_000)])
        add("par13b-gemischt", simpleItems(tax: .reverseCharge) + simpleItems()) {
            $0.customer.vatID = "DE987654321"
            $0.note = "§ 13b"
        }
        add("krumme-mengen", [LineItem(title: "a", quantityMilli: 333, unitPriceCents: 333), LineItem(title: "b", quantityMilli: 1, unitPriceCents: 4_999),
                              LineItem(title: "c", quantityMilli: 7_777, unitPriceCents: 1, tax: .reduced)]) { $0.discountBasisPoints = 700 }
        add("zu-viel-bezahlt", simpleItems()) { $0.payments = [Payment(date: date(2026, 12, 3), amountCents: 30_000)] }
        add("faellig-vor-datum", simpleItems()) { $0.dueDate = date(2026, 1, 1) }
        add("skonto-krumm", items()) { $0.skonto = Skonto(basisPoints: 1, days: 1) }
        add("skonto-null", simpleItems()) { $0.skonto = Skonto(basisPoints: 0, days: 10) }
        add("skonto-nach-zahlungsziel", simpleItems()) { $0.skonto = Skonto(basisPoints: 200, days: 30) }
        add("skonto-bei-gutschrift", [LineItem(title: "Gutschrift", unitPriceCents: -5_000)]) { $0.skonto = Skonto() }
        add("skonto-in-der-notiz", simpleItems()) { $0.note = "2 % Skonto bei Zahlung innerhalb von 10 Tagen.\n#SKONTO#" }
        add("zeitraum-rueckwaerts", simpleItems()) { $0.serviceEnd = date(2026, 11, 1) }
        add("zeitraum-ein-tag", simpleItems()) { $0.serviceEnd = $0.serviceDate }
        add("ohne-leistungsdatum", simpleItems()) { $0.serviceDate = nil }
        add("nummer-doppelt-mit-leerzeichen", simpleItems()) { $0.number = s.documents[0].number + " " }
        return result
    }
}
