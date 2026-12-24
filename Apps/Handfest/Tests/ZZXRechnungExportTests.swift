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
        XCTAssertEqual(samples.count, 17)
    }

    /// Der Bauschritt legt seinen Beleg ins Testpaket. Fehlt er, lief die Prüfung nicht, und der Lauf wird rot.
    func testOfficialRuleCheckRanBeforeTheseTests() throws {
        let url = try XCTUnwrap(Bundle(for: Self.self).url(forResource: "e-rechnung-pruefung", withExtension: "txt"))
        let report = try String(contentsOf: url, encoding: .utf8)
        print(report)
        try XCTSkipIf(report.hasPrefix("JAVA FEHLT"), "Kein Java auf diesem Mac: Die amtliche Prüfung der E-Rechnungen lief nicht, sie muss auf GitHub laufen.")
        for sample in EInvoiceCases.all() { XCTAssertTrue(report.contains("\(sample.name) gültig"), sample.name) }
        for edge in EInvoiceCases.edgeCases() {
            XCTAssertTrue(report.contains("grenzfall-\(edge.sample.name) " + (edge.gaps.isEmpty ? "gültig" : "gesperrt")), edge.sample.name)
        }
    }
}
