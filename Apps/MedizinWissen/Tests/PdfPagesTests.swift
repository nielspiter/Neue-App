import XCTest
import PDFKit
@testable import MedizinWissen
@testable import PhotoCore

/// PDF aus „Dateien“: Auswahl, Umwandlung auf dem iPhone und derselbe Schwärz- und Zustimmungsweg wie beim Foto.
final class PdfPagesTests: XCTestCase {
    private static let a4 = CGRect(x: 0, y: 0, width: 595, height: 842)

    /// PDF mit einer Zeile je Seite, groß genug für die Texterkennung.
    private func pdf(_ lines: [String], bounds: CGRect = PdfPagesTests.a4) -> Data {
        UIGraphicsPDFRenderer(bounds: bounds).pdfData { context in
            for line in lines {
                context.beginPage()
                (line as NSString).draw(at: CGPoint(x: 50, y: 90), withAttributes: [.font: UIFont.systemFont(ofSize: 26), .foregroundColor: UIColor.black])
            }
        }
    }

    /// Helligkeit einer Stelle (Anteile des Bildes), 0 = schwarz, 1 = weiß.
    private func brightness(_ image: UIImage, _ x: CGFloat, _ y: CGFloat) throws -> Double {
        let source = try XCTUnwrap(image.cgImage)
        var pixel = [UInt8](repeating: 0, count: 4)
        let context = try XCTUnwrap(CGContext(data: &pixel, width: 1, height: 1, bitsPerComponent: 8, bytesPerRow: 4, space: CGColorSpaceCreateDeviceRGB(),
                                              bitmapInfo: CGImageAlphaInfo.premultipliedLast.rawValue))
        let width = CGFloat(source.width), height = CGFloat(source.height)
        context.draw(source, in: CGRect(x: -x * width, y: -(1 - y) * height, width: width, height: height))
        return Double(Int(pixel[0]) + Int(pixel[1]) + Int(pixel[2])) / (3 * 255)
    }

    func testChosenPagesOfALongPDFBecomeReadableImages() async throws {
        let pages = try PdfPages(data: pdf((1...20).map { "Blutdruck Kapitel \($0 + 100)" }))
        XCTAssertEqual(pages.count, 20)

        var selection = PdfSelection()
        for page in [18, 2, 6, 11] { selection.toggle(page) }
        XCTAssertEqual(selection.pages, [2, 6, 11, 18], "Reihenfolge des PDFs")
        selection.toggle(0)
        XCTAssertEqual(selection.pages.count, 4, "höchstens vier Seiten je Durchgang")

        for page in selection.pages {
            let rendered = await pages.image(page)
            let image = try XCTUnwrap(rendered)
            XCTAssertEqual(max(image.size.width, image.size.height), 2048, accuracy: 2)
            XCTAssertEqual(image.size.height / image.size.width, Self.a4.height / Self.a4.width, accuracy: 0.02)
            XCTAssertEqual(image.scale, 1)
            // Dieselbe Suche, die im Ergebnis die Belegstelle auf der Seite findet.
            let jpeg = try XCTUnwrap(image.jpegData(compressionQuality: 0.9))
            let places = await SourceFinder.find("Kapitel \(page + 101)", in: jpeg)
            XCTAssertFalse(places.isEmpty, "Seite \(page + 1) ist lesbar und hat eine Belegstelle")
        }
        let outside = await pages.image(20)
        XCTAssertNil(outside)
    }

    func testPatientLineOnAPDFPageIsCoveredLikeOnAPhoto() async throws {
        let config = try XCTUnwrap(AppRecipe.scanConfig(fromPDF: true).redaction)
        let pages = try PdfPages(data: pdf(["Patient: Erika Beispiel", "Hypertonie ab 140/90 mmHg"]))
        let first = await pages.image(0)
        let second = await pages.image(1)
        let covered = await Redaction.suggestions(for: try XCTUnwrap(first), config: config)
        let open = await Redaction.suggestions(for: try XCTUnwrap(second), config: config)
        XCTAssertFalse(covered.isEmpty)
        XCTAssertTrue(open.isEmpty)
    }

    /// Nur die Prüfung auf Unschärfe entfällt; Zustimmung und Schwärzen bleiben.
    func testPDFUsesTheSameConsentAndRedaction() throws {
        let photo = AppRecipe.scanConfig()
        let pdf = AppRecipe.scanConfig(fromPDF: true)
        XCTAssertEqual(pdf.consentNote, T("scan.consent"))
        XCTAssertEqual(pdf.consentNote, photo.consentNote)
        XCTAssertEqual(pdf.redaction?.keywords, PatientFields.keywords)
        XCTAssertEqual(pdf.redaction?.searchedTopShare, 1)
        XCTAssertNotNil(pdf.redaction?.confirmRemoval)
        XCTAssertEqual(pdf.isFreeOfCharge, photo.isFreeOfCharge)
        XCTAssertTrue(photo.checksPhotoQuality)
        XCTAssertFalse(pdf.checksPhotoQuality)
    }

    /// Ein Balken, den jemand im PDF als Anmerkung gesetzt hat, bleibt im Bild ein Balken.
    func testCoveringAnnotationStaysOnTheImage() async throws {
        let document = try XCTUnwrap(PDFDocument(data: pdf(["Patient: Erika Beispiel"])))
        let page = try XCTUnwrap(document.page(at: 0))
        // PDF zählt von unten: Der Balken liegt über der Zeile bei 90 bis 125 Punkten von oben.
        let bar = PDFAnnotation(bounds: CGRect(x: 40, y: 842 - 130, width: 400, height: 45), forType: .square, withProperties: nil)
        bar.color = .black
        bar.interiorColor = .black
        page.addAnnotation(bar)
        let pages = try PdfPages(data: try XCTUnwrap(document.dataRepresentation()))
        let rendered = await pages.image(0)
        let image = try XCTUnwrap(rendered)
        XCTAssertLessThan(try brightness(image, 0.4, 108.0 / 842), 0.2)
        XCTAssertGreaterThan(try brightness(image, 0.4, 0.6), 0.9)
    }

    func testBrokenAndLockedFilesAreRefused() throws {
        XCTAssertThrowsError(try PdfPages(data: Data("kein PDF".utf8))) { XCTAssertEqual($0 as? PdfPages.Failure, .unreadable) }
        let document = try XCTUnwrap(PDFDocument(data: pdf(["Seite"])))
        let url = FileManager.default.temporaryDirectory.appendingPathComponent("\(UUID().uuidString).pdf")
        defer { try? FileManager.default.removeItem(at: url) }
        XCTAssertTrue(document.write(to: url, withOptions: [.userPasswordOption: "geheim", .ownerPasswordOption: "geheim"]))
        XCTAssertThrowsError(try PdfPages(data: Data(contentsOf: url))) { XCTAssertEqual($0 as? PdfPages.Failure, .locked) }
    }

    /// „Abbrechen“ während des Umwandelns: Es kommen keine Seiten mehr an. Ohne Abbruch kommen alle, eine fehlende ist ein Fehler.
    func testCancelStopsTheConversion() async throws {
        let pages = try PdfPages(data: pdf(["Eins", "Zwei", "Drei", "Vier"]))
        let work = Task { () throws -> Int in
            // Wartet bis zum Abbruch, damit er sicher vor der ersten Seite kommt.
            while !Task.isCancelled { await Task.yield() }
            return try await pages.images([0, 1, 2, 3]).count
        }
        work.cancel()
        do {
            let count = try await work.value
            XCTFail("\(count) Seiten trotz Abbruch")
        } catch {
            XCTAssertTrue(error is CancellationError)
        }

        let all = try await pages.images([1, 3])
        XCTAssertEqual(all.count, 2)
        do {
            _ = try await pages.images([0, 9])
            XCTFail("fehlende Seite still weggelassen")
        } catch {
            XCTAssertEqual(error as? PdfPages.Failure, .unreadable)
        }
    }

    /// „Neu aufnehmen“ nach einem PDF öffnet die Kamera: Diese Fotos werden wieder auf Unschärfe und Dunkelheit geprüft.
    func testCameraPhotoAfterAPDFIsChecked() {
        let page = UIImage()
        XCTAssertTrue(ScriptScanView.isPDF([page], pagesTaken: false))
        XCTAssertFalse(ScriptScanView.isPDF([page], pagesTaken: true))
        XCTAssertFalse(ScriptScanView.isPDF([], pagesTaken: false))
        XCTAssertFalse(AppRecipe.scanConfig(fromPDF: ScriptScanView.isPDF([page], pagesTaken: false)).checksPhotoQuality)
        XCTAssertTrue(AppRecipe.scanConfig(fromPDF: ScriptScanView.isPDF([page], pagesTaken: true)).checksPhotoQuality)
    }

    func testSelectionTogglesOff() {
        var selection = PdfSelection()
        selection.toggle(3)
        XCTAssertTrue(selection.contains(3))
        selection.toggle(3)
        XCTAssertEqual(selection, PdfSelection())
    }
}
