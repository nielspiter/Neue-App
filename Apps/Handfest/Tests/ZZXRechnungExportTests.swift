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
        XCTAssertEqual(samples.count, 23)
    }

    /// Legt jede Datei, die die App herausgeben würde, als Anhang in den Prüflauf (Beispiele und zugelassene Grenzfälle).
    /// Daraus prüft `qa/amtlich-pruefen.sh` mit dem amtlichen Prüfprogramm der KoSIT.
    func testAttachEveryEInvoiceFile() {
        let allowed = EInvoiceCases.edgeCases().filter { $0.gaps.isEmpty }
        let files = EInvoiceCases.all().map { ($0.name, $0.xml) } + allowed.map { ("grenzfall-" + $0.sample.name, $0.sample.xml) }
        for (name, xml) in files {
            let attachment = XCTAttachment(data: Data(xml.utf8), uniformTypeIdentifier: "public.xml")
            attachment.name = name + ".xml"
            attachment.lifetime = .keepAlways
            add(attachment)
        }
    }

    /// Kein Grün bei einer Datei, die die Prüfliste sperrt: weder geht die XRechnung mit noch ist die Liste vollständig.
    func testBlockedCasesNeverShowGreen() {
        for edge in EInvoiceCases.edgeCases() where !edge.gaps.isEmpty {
            var doc = edge.sample.document
            doc.wantsEInvoice = true
            let checks = Checklist.check(doc, company: edge.sample.company)
            // „Nummer doppelt“ weiß nur der Speicher; ohne die übrigen Nummern sieht die Liste sie nicht.
            guard !edge.gaps.contains(.number) else { continue }
            let now = SendSituation(doc: doc, checks: checks)
            XCTAssertFalse(now.shareXML, edge.sample.name)
            XCTAssertFalse(now.checks.allSatisfy(\.ok), edge.sample.name)
            XCTAssertTrue(now.isBlocked, edge.sample.name)
        }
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
