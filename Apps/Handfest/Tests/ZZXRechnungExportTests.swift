import XCTest
@testable import Handfest

/// Schreibt drei Beispiel-E-Rechnungen ins Protokoll des Prüflaufs, damit sie außerhalb mit einem offiziellen Prüfprogramm
/// (Mustang/KoSIT, EN 16931 + XRechnung 3.0) geprüft werden können. Je Rechnung genau eine Zeile:
/// `XRECHNUNG-EXPORT <name> <base64>`. Der Name „ZZ…“ sorgt dafür, dass die Klasse zuletzt läuft und die Zeilen
/// in den letzten 120 Zeilen des CI-Protokolls stehen.
final class ZZXRechnungExportTests: XCTestCase {
    private func date(_ y: Int, _ m: Int, _ d: Int) -> Date {
        var c = DateComponents(); c.year = y; c.month = m; c.day = d; c.hour = 12
        c.timeZone = TimeZone(identifier: "Europe/Berlin")
        return Calendar(identifier: .gregorian).date(from: c)!
    }

    private func company(smallBusiness: Bool = false) -> Company {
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

    private func customer() -> Party {
        var p = Party(name: "Hausverwaltung Berg & Söhne", street: "Am Markt 1", postcode: "80333", city: "München")
        p.email = "rechnung@berg-soehne.example"
        return p
    }

    private func items() -> [LineItem] {
        [
            LineItem(title: "Wand spachteln und streichen", quantityMilli: 42_500, unit: .squareMetre, unitPriceCents: 1_890),
            LineItem(title: "Anfahrt", quantityMilli: 1_000, unit: .lumpSum, unitPriceCents: 3_500),
            LineItem(title: "Fachbuch", quantityMilli: 1_000, unit: .piece, unitPriceCents: 2_000, tax: .reduced)
        ]
    }

    private func emit(_ name: String, _ xml: String) {
        print("XRECHNUNG-EXPORT \(name) \(Data(xml.utf8).base64EncodedString())")
    }

    func testEmitSampleEInvoices() {
        var standard = BillingDocument(kind: .invoice, number: "RE-2026-014", issueDate: date(2026, 12, 14))
        standard.serviceDate = date(2026, 12, 10)
        standard.dueDate = date(2026, 12, 28)
        standard.buyerReference = "Auftrag 77"
        standard.customer = customer()
        standard.items = items()
        emit("standard", XRechnungCII.xml(for: standard, company: company()))

        var discounted = standard
        discounted.number = "RE-2026-015"
        discounted.discountBasisPoints = 300
        discounted.payments = [Payment(date: date(2026, 12, 15), amountCents: 20_000)]
        emit("rabatt-teilzahlung", XRechnungCII.xml(for: discounted, company: company()))

        var small = standard
        small.number = "RE-2026-016"
        small.items = Array(items().prefix(2))
        emit("kleinunternehmer", XRechnungCII.xml(for: small, company: company(smallBusiness: true)))

        var storno = standard
        storno.number = "RE-2026-017"
        storno.issueDate = date(2026, 12, 20)
        storno.dueDate = date(2026, 12, 20)
        storno.cancelsNumber = "RE-2026-014"
        emit("storno", XRechnungCII.xml(for: storno, company: company()))
        XCTAssertFalse(standard.items.isEmpty)
    }
}
