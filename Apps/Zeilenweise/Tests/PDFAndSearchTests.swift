import XCTest
import PDFKit
import SwiftData
@testable import Zeilenweise
import PhotoCore

final class PDFAndSearchTests: XCTestCase {
    // MARK: FM1 – PDF aus „Dateien“

    private func pdf(pages: Int) throws -> URL {
        let bounds = CGRect(x: 0, y: 0, width: 300, height: 400)
        let data = UIGraphicsPDFRenderer(bounds: bounds).pdfData { context in
            for number in 1...pages {
                context.beginPage()
                ("Seite \(number)" as NSString).draw(at: CGPoint(x: 40, y: 40), withAttributes: [.font: UIFont.systemFont(ofSize: 30)])
            }
        }
        let url = FileManager.default.temporaryDirectory.appendingPathComponent(UUID().uuidString + ".pdf")
        try data.write(to: url)
        addTeardownBlock { try? FileManager.default.removeItem(at: url) }
        return url
    }

    func testTwoPagePDFGivesTwoPageImages() throws {
        let found = try XCTUnwrap(PDFPages.read(pdf(pages: 2)))
        XCTAssertEqual(found.images.count, 2)
        XCTAssertEqual(found.total, 2)
        XCTAssertFalse(found.isCut)
        for image in found.images {
            XCTAssertEqual(image.size.width / image.size.height, 0.75, accuracy: 0.02, "Seitenverhältnis bleibt")
            XCTAssertGreaterThan(image.size.height * image.scale, 1500, "scharf genug für kleine Schrift")
        }
    }

    func testLongPDFIsCutAndSaysSo() throws {
        let found = try XCTUnwrap(PDFPages.read(pdf(pages: 6)))
        XCTAssertEqual(found.images.count, PDFPages.limit)
        XCTAssertTrue(found.isCut)
        let message = ScanScreen.message(for: found)
        XCTAssertTrue(message.contains(T("folder.pages", 6)))
        XCTAssertTrue(message.contains(T("scan.pdf.first", 4)))
    }

    func testBrokenFileGivesNothing() throws {
        let url = FileManager.default.temporaryDirectory.appendingPathComponent(UUID().uuidString + ".pdf")
        try Data("kein PDF".utf8).write(to: url)
        defer { try? FileManager.default.removeItem(at: url) }
        XCTAssertNil(PDFPages.read(url))
    }

    /// Mit PDF gilt derselbe Ablauf: gleiche Angaben an die KI, gleiche Prüfung, gleiche Zählung, nur ein Eingang mehr.
    func testPDFEntryChangesNothingElse() {
        let plain = AppRecipe.scanConfig(), withPDF = AppRecipe.scanConfig(onPDF: {})
        XCTAssertNil(plain.alternateEntry)
        XCTAssertEqual(withPDF.alternateEntry?.title, T("scan.pdf"))
        XCTAssertEqual(plain.context(), withPDF.context())
        XCTAssertEqual(plain.consentNote, withPDF.consentNote)
        XCTAssertTrue(withPDF.checksPhotoQuality)
        XCTAssertFalse(withPDF.isFreeOfCharge)
        XCTAssertNil(withPDF.recipeID)
    }

    // MARK: FM2 – Mappe durchsuchen

    private func demo() throws -> HandwritingReading {
        let url = try XCTUnwrap(Bundle(for: Self.self).url(forResource: "DemoReading", withExtension: "json")
            ?? Bundle.main.url(forResource: "DemoReading", withExtension: "json"))
        return try JSONDecoder().decode(HandwritingReading.self, from: Data(contentsOf: url))
    }

    private func source(_ id: String, _ reading: HandwritingReading, edits: PageEdits = PageEdits()) -> PageSource {
        PageSource(id: id, title: reading.title, page: PageText(reading, edits: edits, baseLanguage: "en")) { [] }
    }

    func testWordFromTheThirdLineFindsTheLetter() throws {
        let reading = try demo()
        let empty = try JSONDecoder().decode(HandwritingReading.self, from: Data(#"{"title":"Rezept","lines":[{"page":1,"line":1,"original":"Mehl","modern":"Mehl","translation":"flour"}]}"#.utf8))
        let pages = [source("brief", reading), source("rezept", empty)]
        let line = reading.lines[2]
        for text in [line.original, line.modern, line.translation] {
            let words: [String] = text.split(whereSeparator: { !$0.isLetter }).map { String($0) }
            let word: String = try XCTUnwrap(words.max { $0.count < $1.count })
            XCTAssertEqual(FolderSearch.matches(word.uppercased(), in: pages).map(\.id), ["brief"], word)
            XCTAssertEqual(FolderSearch.matches(word.lowercased(), in: pages).map(\.id), ["brief"], word)
        }
        XCTAssertEqual(FolderSearch.matches("FLOUR", in: pages).map(\.id), ["rezept"])
        XCTAssertEqual(FolderSearch.matches("  ", in: pages).count, 2)
        XCTAssertTrue(FolderSearch.matches("gibtesnicht", in: pages).isEmpty)
        XCTAssertTrue(FolderSearch.matches("Mehl gibtesnicht", in: pages).isEmpty, "Jedes Wort muss vorkommen")
    }

    func testNamesPlacesAndOwnCorrectionsAreFound() throws {
        let json = #"{"title":"Taufe","lines":[{"page":1,"line":1,"original":"Heister","modern":"Heister","translation":""}],"people":[{"name":"Anna Müller","role":"","uncertain":false}],"events":[{"kind":"baptism","person":"Anna","date":"1829","place":"Aarau","quote":"","uncertain":false}]}"#
        let reading = try JSONDecoder().decode(HandwritingReading.self, from: Data(json.utf8))
        var edits = PageEdits()
        edits.lines[reading.lines[0].id] = LineEdit(original: "Meiſter", modern: "Meister")
        let pages = [source("a", reading, edits: edits)]
        for query in ["müller", "Muller", "aarau", "meister"] { XCTAssertEqual(FolderSearch.matches(query, in: pages).count, 1, query) }
        XCTAssertTrue(FolderSearch.matches("heister", in: pages).isEmpty, "Verbessertes zählt, nicht der Lesefehler")
    }
}
