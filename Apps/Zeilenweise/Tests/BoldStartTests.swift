import PhotoCore
import SwiftUI
import XCTest
@testable import Zeilenweise

/// Neue Gestaltung (`LookVariant.bold`): die leere Mappe und die Seite, die noch nicht in der Mappe liegt.
@MainActor
final class BoldStartTests: XCTestCase {
    private func draft(edits: PageEdits = PageEdits(), photos: Int = 1, missing: Int = 0) throws -> PageDraft {
        let reading = try XCTUnwrap(Samples.reading("wilhelm"))
        return PageDraft(id: "test", reading: reading, language: "en", edits: edits, pages: Array(repeating: Data([1]), count: photos), missing: missing)
    }

    func testFactsComeFromTheDraft() throws {
        let page = try draft()
        let facts = DraftFacts(page, limit: 6)
        XCTAssertEqual(facts.lineCount, page.reading.lines.count)
        XCTAssertEqual(facts.firstLines.map(\.id), page.reading.lines.prefix(6).map(\.id))
        XCTAssertEqual(DraftFacts(page, limit: 3).firstLines.count, 3)
        XCTAssertEqual(facts.openWords, page.reading.lines.flatMap(\.uncertainWords).count)
        XCTAssertGreaterThan(facts.openWords, 0)
        XCTAssertTrue(facts.caption.contains("\(facts.lineCount)"))
        XCTAssertTrue(facts.caption.hasPrefix(page.reading.approximateYear))
    }

    /// Ein schon entschiedenes Wort zählt nicht mehr als offen.
    func testDecidedWordsAreNotOpen() throws {
        let before = try draft()
        let line = try XCTUnwrap(before.reading.lines.first { !$0.uncertainWords.isEmpty })
        var page = PageText(before.reading, baseLanguage: "en")
        page.choose("Meister", line: line, word: line.uncertainWords[0])
        let after = try draft(edits: page.edits)
        XCTAssertEqual(DraftFacts(after, limit: 6).openWords, DraftFacts(before, limit: 6).openWords - 1)
    }

    /// Ohne Foto gibt es keinen Streifen, statt einer leeren Fläche.
    func testNoStripWithoutPhoto() throws {
        let page = try draft(photos: 0, missing: 1)
        XCTAssertTrue(DraftFacts(page, limit: 6).firstLines.isEmpty)
    }

    func testStartShowsTheSentenceTheAppReallyReads() throws {
        for source in Samples.sources(target: "en") {
            XCTAssertFalse(FolderStart.sentence(of: source).isEmpty, source.id)
        }
    }

    func testEmptyFolderCanBeDrawn() throws {
        for size in [DynamicTypeSize.large, .accessibility5] {
            let view = FolderStart(samples: Samples.sources(target: "en")) { _ in }
                .environment(\.dynamicTypeSize, size)
                .frame(width: 375)
            XCTAssertNotNil(ImageRenderer(content: view).uiImage)
        }
    }
}
