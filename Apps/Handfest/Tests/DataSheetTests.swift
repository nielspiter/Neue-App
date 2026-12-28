import XCTest
import PhotoCore
@testable import Handfest

/// Datenblatt-Prüfung (Messlatte Nr. 11, APP.md „Datenblatt“): Zur KI geht bei „Aus Foto“ nur der feste Satz zum Gewerk,
/// nie Kunden-, Rechnungs- oder Firmendaten. Nicht übernommene KI-Vorschläge erscheinen in keinem Dokument und keiner Ausgabe.
final class DataSheetTests: XCTestCase {
    func testPhotoContextOnlyContainsAllowedFields() {
        let answers = OnboardingAnswers(values: ["trade": "plumbing", "smallBusiness": "yes", "clients": "business"])
        let context = AppRecipe.context(answers: answers)
        XCTAssertTrue(Set(context.keys).isSubset(of: ["skill", "tools"]), "Nur Gewerk und fester Satz laut Datenblatt: \(context.keys)")
        for value in context.values {
            XCTAssertFalse(value.contains("@"), "keine Mailadresse")
            XCTAssertFalse(value.contains("DE"), "keine IBAN oder USt-IdNr.")
        }
    }

    func testSuggestionsNeverReachOutputs() {
        var doc = BillingDocument(kind: .invoice, number: "RE-2026-020", issueDate: Date(timeIntervalSince1970: 1_797_000_000))
        doc.customer = Party(name: "Kunde")
        doc.items = [
            LineItem(title: "Übernommen", unitPriceCents: 10_000),
            LineItem(title: "VORSCHLAG-NICHT-UEBERNOMMEN", unitPriceCents: 99_900, isSuggestion: true)
        ]
        var company = Company(); company.party = Party(name: "Firma"); company.iban = "DE02120300000000202051"
        let year = Calendar.current.component(.year, from: doc.issueDate)

        doc.sentAt = doc.issueDate  // nur Gesendetes steht in der Tabelle
        let csv = CSVExport.invoices([doc], year: year)
        XCTAssertTrue(csv.contains("RE-2026-020"))
        XCTAssertFalse(csv.contains("999,00"), "Vorschlag nicht in der Summe der CSV")
        XCTAssertFalse(XRechnungCII.xml(for: doc, company: company).contains("VORSCHLAG-NICHT-UEBERNOMMEN"))
        XCTAssertFalse(GiroCode.payload(for: doc, company: company)?.contains("1099.00") ?? false, "Zahlcode nur über Übernommenes")
        XCTAssertEqual(doc.totals.lineNetCents, 10_000)
    }
}
