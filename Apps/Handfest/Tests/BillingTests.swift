import XCTest
@testable import Handfest

final class BillingTests: XCTestCase {
    private func date(_ y: Int, _ m: Int, _ d: Int) -> Date {
        var c = DateComponents(); c.year = y; c.month = m; c.day = d; c.hour = 12
        c.timeZone = TimeZone(identifier: "Europe/Berlin")
        return Calendar(identifier: .gregorian).date(from: c)!
    }

    private func company() -> Company {
        var c = Company()
        c.party = Party(name: "Malerbetrieb Kraus", contactPerson: "Jonas Kraus", street: "Hauptstr. 4", postcode: "80331",
                        city: "München", email: "info@maler-kraus.example", phone: "089 123456", vatID: "DE123456789")
        c.iban = "DE02 1203 0000 0000 2020 51"
        return c
    }

    private func invoice() -> BillingDocument {
        var d = BillingDocument(kind: .invoice, number: "RE-2026-014", issueDate: date(2026, 12, 14))
        d.serviceDate = date(2026, 12, 10)
        d.dueDate = date(2026, 12, 28)
        d.buyerReference = "Auftrag 77"
        d.customer = Party(name: "Hausverwaltung Berg & Söhne", street: "Am Markt 1", postcode: "80333", city: "München",
                           email: "rechnung@berg-soehne.example")  // Pflicht der XRechnung (Prüfbericht P1)
        d.items = [
            LineItem(title: "Wand spachteln und streichen", quantityMilli: 42_500, unit: .squareMetre, unitPriceCents: 1_890),
            LineItem(title: "Anfahrt", quantityMilli: 1_000, unit: .lumpSum, unitPriceCents: 3_500),
            LineItem(title: "Fachbuch", quantityMilli: 1_000, unit: .piece, unitPriceCents: 2_000, tax: .reduced)
        ]
        return d
    }

    func testRoundingAndTotals() {
        var d = invoice()
        XCTAssertEqual(d.items[0].netCents, 80_325) // 42,5 × 18,90 = 803,25
        let t = d.totals
        XCTAssertEqual(t.lineNetCents, 80_325 + 3_500 + 2_000)
        XCTAssertEqual(t.breakdown.map(\.rate), [.full, .reduced])
        XCTAssertEqual(t.breakdown[0].taxCents, 15_927) // 838,25 × 19 % = 159,2675
        XCTAssertEqual(t.breakdown[1].taxCents, 140)
        XCTAssertEqual(t.grossCents, t.taxBasisCents + t.taxCents)
        d.discountBasisPoints = 500
        let r = d.totals
        XCTAssertEqual(r.breakdown[0].allowanceCents, 4_191) // 5 % von 838,25 = 41,9125
        XCTAssertEqual(r.taxBasisCents, r.lineNetCents - r.allowanceCents)
    }

    func testSuggestionsDoNotCountUntilAccepted() {
        var d = invoice()
        let before = d.totals.grossCents
        d.items.append(LineItem(title: "KI: Silikonfuge", unitPriceCents: 9_000, isSuggestion: true))
        XCTAssertEqual(d.totals.grossCents, before)
        XCTAssertFalse(Checklist.readyForPDF(d, company: company()))
        XCTAssertFalse(XRechnungCII.xml(for: d, company: company()).contains("Silikonfuge"))
    }

    func testMoneyText() {
        XCTAssertEqual(Money.germanText(123_456_789), "1.234.567,89")
        XCTAssertEqual(Money.germanText(-5), "-0,05")
        XCTAssertEqual(Money.xml(80_325), "803.25")
        XCTAssertEqual(Money.quantityXML(42_500), "42.500")
        XCTAssertEqual(Money.roundDiv(-15, 10), -2)
    }

    func testNumberingNeverReusesGaps() {
        XCTAssertEqual(Numbering.next(prefix: "RE", year: 2026, existing: ["RE-2026-001", "RE-2026-003", "AN-2026-009"]), "RE-2026-004")
        XCTAssertEqual(Numbering.next(prefix: "RE", year: 2027, existing: ["RE-2026-003"]), "RE-2027-001")
    }

    func testOfferConvertsInOneStep() {
        var offer = invoice()
        offer.kind = .offer
        offer.items.append(LineItem(title: "Vorschlag", unitPriceCents: 100, isSuggestion: true))
        let inv = Conversion.invoice(from: offer, number: "RE-2026-015", date: date(2026, 12, 20), paymentDays: 14)
        XCTAssertEqual(inv.kind, .invoice)
        XCTAssertEqual(inv.convertedFrom, offer.id)
        XCTAssertEqual(inv.items.count, 3)
        XCTAssertNotEqual(inv.id, offer.id)
        XCTAssertNotNil(inv.dueDate)
    }

    func testStatus() {
        var d = invoice()
        XCTAssertEqual(DocumentStatus.of(d, today: date(2026, 12, 15)), .draft)
        d.sentAt = date(2026, 12, 14)
        XCTAssertEqual(DocumentStatus.of(d, today: date(2026, 12, 15)), .sent)
        XCTAssertEqual(DocumentStatus.of(d, today: date(2027, 1, 5)), .overdue)
        d.payments = [Payment(date: date(2026, 12, 20), amountCents: 10_000)]
        XCTAssertEqual(DocumentStatus.of(d, today: date(2026, 12, 21)), .partlyPaid)
        d.payments.append(Payment(date: date(2026, 12, 21), amountCents: d.totals.dueCents))
        XCTAssertEqual(DocumentStatus.of(d, today: date(2026, 12, 22)), .paid)
    }

    func testChecklistForEInvoice() {
        var d = invoice()
        XCTAssertTrue(Checklist.readyForEInvoice(d, company: company()))
        d.buyerReference = ""
        XCTAssertTrue(Checklist.readyForPDF(d, company: company()))
        XCTAssertFalse(Checklist.readyForEInvoice(d, company: company()))
        var small = company(); small.isSmallBusiness = true
        XCTAssertFalse(Checklist.readyForPDF(invoice(), company: small)) // § 19-Hinweis fehlt
    }

    func testXRechnungContainsMandatoryFields() {
        let xml = XRechnungCII.xml(for: invoice(), company: company())
        for needle in [
            "urn:xeinkauf.de:kosit:xrechnung_3.0", "<ram:ID>RE-2026-014</ram:ID>", "<ram:TypeCode>380</ram:TypeCode>",
            "<udt:DateTimeString format=\"102\">20261214</udt:DateTimeString>", "<ram:BuyerReference>Auftrag 77</ram:BuyerReference>",
            "schemeID=\"EM\"", "schemeID=\"VA\">DE123456789", "Berg &amp; Söhne", "unitCode=\"MTK\">42.500",
            "<ram:IBANID>DE02120300000000202051</ram:IBANID>", "<ram:RateApplicablePercent>7</ram:RateApplicablePercent>",
            "<ram:DuePayableAmount>", "currencyID=\"EUR\""
        ] {
            XCTAssertTrue(xml.contains(needle), needle)
        }
        XCTAssertEqual(xml.components(separatedBy: "<ram:IncludedSupplyChainTradeLineItem>").count - 1, 3)
    }

    func testSmallBusinessUsesExemptCategory() {
        var c = company(); c.isSmallBusiness = true
        // Die Sätze gleicht der Speicher an (P11); die XML übernimmt sie nur, damit sie nie vom PDF abweicht.
        var doc = invoice(); doc.applyTaxStatus(of: c)
        let xml = XRechnungCII.xml(for: doc, company: c)
        XCTAssertTrue(xml.contains("<ram:CategoryCode>E</ram:CategoryCode>"))
        XCTAssertTrue(xml.contains("§ 19 UStG"))
        XCTAssertFalse(xml.contains("<ram:CategoryCode>S</ram:CategoryCode>"))
        // BR-CO-26 (gefunden mit dem Prüfprogramm Mustang 2.27, 16.12.2026): ohne USt-IdNr. eine Verkäufer-Kennung.
        var noVAT = company(); noVAT.isSmallBusiness = true; noVAT.party.vatID = ""; noVAT.party.taxNumber = "143/123/45678"
        let xml2 = XRechnungCII.xml(for: doc, company: noVAT)
        XCTAssertTrue(xml2.contains("<ram:SellerTradeParty><ram:ID>143/123/45678</ram:ID>") || xml2.contains("<ram:ID>143/123/45678</ram:ID>"))
    }

    func testEInvoiceSuggestedOnlyForBusinessCustomers() {
        var d = invoice()
        XCTAssertTrue(EInvoiceDefault.suggested(for: d))      // Käuferreferenz vorhanden
        d.buyerReference = ""
        XCTAssertFalse(EInvoiceDefault.suggested(for: d))     // Privatkunde ohne Kennung
        d.customer.vatID = "DE999999999"
        XCTAssertTrue(EInvoiceDefault.suggested(for: d))
        d.wantsEInvoice = false
        XCTAssertEqual(d.wantsEInvoice ?? EInvoiceDefault.suggested(for: d), false)
    }

    func testGiroCodePayloadFollowsEPC() {
        let text = GiroCode.payload(name: "Malerbetrieb Kraus", iban: "DE02 1203 0000 0000 2020 51", bic: "",
                                    amountCents: 123_405, reference: "RE-2026-014")
        XCTAssertEqual(text, "BCD\n002\n1\nSCT\n\nMalerbetrieb Kraus\nDE02120300000000202051\nEUR1234.05\n\n\nRE-2026-014")
        XCTAssertNil(GiroCode.payload(name: "X", iban: "", bic: "", amountCents: 100, reference: "R"))
        XCTAssertNil(GiroCode.payload(name: "X", iban: "DE02", bic: "", amountCents: 0, reference: "R"))
        XCTAssertNotNil(GiroCode.payload(for: invoice(), company: company()))
    }


    func testCSVExportListsInvoicesOfYear() {
        var d = invoice(); d.customer.name = "Berg; Söhne"
        var other = invoice(); other.number = "RE-2025-001"; other.issueDate = date(2025, 3, 1)
        d.sentAt = d.issueDate; other.sentAt = other.issueDate  // nur Gesendetes steht in der Tabelle
        let csv = CSVExport.invoices([d, other], year: 2026)
        let lines = csv.components(separatedBy: "\r\n").filter { !$0.isEmpty }
        XCTAssertEqual(lines.count, 2)                       // Kopfzeile + eine Rechnung
        XCTAssertTrue(lines[1].hasPrefix("RE-2026-014;"))
        XCTAssertTrue(lines[1].contains("\"Berg; Söhne\""))
        XCTAssertEqual(lines[0].components(separatedBy: ";").count, lines[1].replacingOccurrences(of: "\"Berg; Söhne\"", with: "X").components(separatedBy: ";").count)
        XCTAssertEqual(CSVExport.years([d, other]), [2026, 2025])
    }
}

