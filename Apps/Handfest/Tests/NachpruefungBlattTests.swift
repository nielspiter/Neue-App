import PDFKit
import PhotoCore
import XCTest
@testable import Handfest

/// Wächter zur Nachprüfung vom 28.12.2026: was im fertigen PDF steht (N3 bis N5, K7, K8), was ohne KI-Adresse geschieht (N1),
/// das Datenblatt (N2) und die Sammel-Ausgabe (K5).
@MainActor
final class NachpruefungBlattTests: XCTestCase {
    private typealias Cases = EInvoiceCases

    override func setUp() async throws { LanguageSettings.shared.select(.de) }  // Vergleich mit den deutschen Texten
    override func tearDown() async throws {
        LanguageSettings.shared.select(.system)
        SharedFiles.removeAll()
    }

    /// Der Text im PDF; Zeilenwechsel und geschützte Leerzeichen zählen nicht.
    private func text(_ doc: BillingDocument, _ company: Company) throws -> String {
        let pdf = try XCTUnwrap(PDFDocument(data: DocumentPDF.data(for: doc, company: company)))
        return try XCTUnwrap(pdf.string).components(separatedBy: .whitespacesAndNewlines).filter { !$0.isEmpty }.joined(separator: " ")
    }

    private func text(_ name: String) throws -> String {
        let sample = try XCTUnwrap(Cases.all().first { $0.name == name })
        return try text(sample.document, sample.company)
    }

    // MARK: N1 und N2

    func testOwnPhotoNeverGetsTheSampleResult() async throws {
        let suite = "handfest.tests.ohne-ki"
        let defaults = try XCTUnwrap(UserDefaults(suiteName: suite))
        defer { defaults.removePersistentDomain(forName: suite) }
        XCTAssertNil(AppRecipe.demoResult(defaults: defaults))
        XCTAssertNil(AppRecipe.makeCore(defaults: defaults).analysis.demoResult)
        let client = AnalysisClient(appID: AppRecipe.config.id, proxy: ProxyConfig(baseURL: nil, sharedSecret: ""),
                                    demoResult: AppRecipe.demoResult(defaults: defaults))
        XCTAssertFalse(client.isDemo)
        do {
            _ = try await client.analyze(RepairAnalysis.self, imagesJPEG: [Data([1])], context: [:])
            XCTFail("ohne KI-Adresse darf kein Ergebnis kommen")
        } catch {
            XCTAssertEqual(error as? AnalysisError, .notConfigured)
        }
    }

    func testPrivacyManifestNamesFileDates() throws {
        let url = try XCTUnwrap(Bundle.main.url(forResource: "PrivacyInfo", withExtension: "xcprivacy"))
        let manifest = try XCTUnwrap(PropertyListSerialization.propertyList(from: Data(contentsOf: url), format: nil) as? [String: Any])
        let types = try XCTUnwrap(manifest["NSPrivacyAccessedAPITypes"] as? [[String: Any]])
        let files = types.first { $0["NSPrivacyAccessedAPIType"] as? String == "NSPrivacyAccessedAPICategoryFileTimestamp" }
        XCTAssertEqual(files?["NSPrivacyAccessedAPITypeReasons"] as? [String], ["C617.1"])
    }

    // MARK: N3 bis N5, K7: im PDF

    func testPDFNamesSkonto() throws {
        let text = try text("skonto")
        for part in ["11.12.2026", "2 % Skonto", "4,28 €", "209,92 €", "214,20"] { XCTAssertTrue(text.contains(part), part) }
        XCTAssertFalse(try self.text("standard").contains("Skonto"))
        XCTAssertFalse(try self.text("storno-skonto").contains("Skonto"))
    }

    func testPDFShowsZeroRateWithItsReason() throws {
        let text = try text("schlussrechnung-null-prozent")
        for part in ["MwSt. 19 %", "MwSt. 0 %", "§ 12 Abs. 3 UStG"] { XCTAssertTrue(text.contains(part), part) }
        XCTAssertTrue(try self.text("par13b").contains("Ohne MwSt. (§ 13b UStG)"))
    }

    func testPDFSaysThatTheWorkIsStillToCome() throws {
        let store = Cases.store()
        let offer = Cases.document(.offer, in: store, items: Cases.simpleItems())
        let partial = try XCTUnwrap(store.partialInvoice(from: offer.id, basisPoints: 3_000, date: Cases.date(2026, 12, 2)))
        let text = try text(partial, store.company)
        XCTAssertTrue(text.contains("noch nicht erbracht"))
        XCTAssertFalse(text.contains(T("pdf.serviceDate")))
    }

    func testPDFNamesTheServicePeriod() throws {
        let text = try text("null-prozent-zeitraum")
        for part in [T("pdf.servicePeriod"), "23.11.2026", "27.11.2026"] { XCTAssertTrue(text.contains(part), part) }
    }

    // MARK: K8 Lange Texte

    /// Eine Position, höher als eine Seite, und eine sehr lange Notiz: Jedes Wort bleibt im PDF, nichts läuft unten hinaus.
    func testVeryLongTextsFlowOverPages() throws {
        let store = Cases.store()
        var doc = Cases.document(.invoice, in: store, items: Cases.simpleItems())
        doc.items[0].detail = (1...900).map { "Wort\($0)" }.joined(separator: " ")
        doc.note = (1...900).map { "Satz\($0)" }.joined(separator: " ")
        let pdf = try XCTUnwrap(PDFDocument(data: DocumentPDF.data(for: doc, company: store.company)))
        XCTAssertGreaterThan(pdf.pageCount, 2)
        XCTAssertLessThan(pdf.pageCount, 12)
        let words = Set(try XCTUnwrap(pdf.string).components(separatedBy: .whitespacesAndNewlines))
        let missing = (1...900).flatMap { ["Wort\($0)", "Satz\($0)"] }.filter { !words.contains($0) }
        XCTAssertEqual(missing, [])
    }

    func testSplitKeepsEveryCharacter() {
        func parts(_ value: String, _ limit: Int) -> [String] {
            var rest = value, result: [String] = [], isFresh = false
            while !rest.isEmpty, result.count < 100 {
                let part = LetterPDF.split(rest, breaksWords: isFresh) { $0.count <= limit }
                result.append(part.head)
                rest = part.tail
                isFresh = true
            }
            return result
        }
        XCTAssertEqual(parts("eins zwei drei", 9), ["eins zwei", "drei"])
        XCTAssertEqual(parts("kurz", 9), ["kurz"])
        XCTAssertEqual(parts("abcdefgh", 3), ["", "abc", "def", "gh"], "ein zu langes Wort wird erst auf der leeren Seite getrennt")
        XCTAssertEqual(parts("ab", 0), ["", "a", "b"], "es geht immer weiter")
    }

    // MARK: K5 Alles sichern und löschen

    func testArchiveHoldsEveryIssuedInvoiceAndNoDraft() throws {
        let store = Cases.store()
        var ids: [UUID] = []
        defer {
            for id in ids {
                if let kept = SentArchive.directory?.appendingPathComponent(id.uuidString) { try? FileManager.default.removeItem(at: kept) }
            }
        }
        XCTAssertNil(InvoiceArchive.write(from: store), "ohne Rechnung keine leere Datei")
        for number in ["2026/17", "2026-17", "2026/18"] {
            var doc = Cases.document(.invoice, in: store, items: Cases.simpleItems())
            doc.number = number
            store.save(doc)
            ids.append(doc.id)
            if number != "2026/18" { store.markSent(doc.id, date: Cases.date(2026, 12, 1)) }
        }
        XCTAssertEqual(InvoiceArchive.documents(in: store).map(\.number), ["2026-17", "2026/17"])
        let files = try XCTUnwrap(InvoiceArchive.files(from: store))
        XCTAssertEqual(files.filter { $0.pathExtension == "pdf" }.count, 2)
        XCTAssertEqual(Set(files.map(\.lastPathComponent)).count, files.count, "gleiche Namen überschreiben sich nicht")
        XCTAssertFalse(files.contains { $0.lastPathComponent.hasSuffix("2026-18.pdf") })
        let zip = try XCTUnwrap(InvoiceArchive.write(from: store))
        XCTAssertEqual(zip.lastPathComponent, "Rechnungen.zip")
        XCTAssertEqual(try Data(contentsOf: zip).prefix(2), Data("PK".utf8))
    }

    func testDeletingNamesTheLastInvoiceNumber() {
        let store = Cases.store()
        XCTAssertNil(store.lastInvoiceNumber)
        let doc = Cases.document(.invoice, in: store, items: Cases.simpleItems())
        XCTAssertNil(store.lastInvoiceNumber, "ein Entwurf ist noch nicht vergeben")
        store.markSent(doc.id, date: Cases.date(2026, 12, 1))
        let message = CoreTexts.texts(for: "de", lastNumber: store.lastInvoiceNumber)["settings.delete.message"] ?? ""
        XCTAssertTrue(message.contains(doc.number))
        XCTAssertEqual(CoreTexts.texts(for: "de")["settings.delete.message"], T("delete.message"))
    }
}
