import XCTest
@testable import Handfest

/// Schreibt die Beispiel-E-Rechnungen ins Protokoll des Prüflaufs, je eine Zeile `XRECHNUNG-EXPORT <name> <base64>`.
/// Die Prüfung gegen das amtliche Regelwerk läuft vorher als Bauschritt (`qa/e-rechnung-pruefen.sh`) und lässt den Lauf
/// scheitern, wenn eine Datei ungültig ist; hier wird zusätzlich festgehalten, was im Simulator wirklich herauskommt.
@MainActor
final class ZZXRechnungExportTests: XCTestCase {
    func testEmitSampleEInvoices() {
        let samples = EInvoiceCases.all()
        for sample in samples {
            print("XRECHNUNG-EXPORT \(sample.name) \(Data(sample.xml.utf8).base64EncodedString())")
        }
        XCTAssertEqual(samples.count, 13)
    }
}
