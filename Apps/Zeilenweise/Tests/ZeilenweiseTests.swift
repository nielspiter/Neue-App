import XCTest
import UIKit
@testable import Zeilenweise

final class ZeilenweiseTests: XCTestCase {
    private func demo() throws -> HandwritingReading {
        let url = try XCTUnwrap(Bundle(for: Self.self).url(forResource: "DemoReading", withExtension: "json")
            ?? Bundle.main.url(forResource: "DemoReading", withExtension: "json"))
        return try JSONDecoder().decode(HandwritingReading.self, from: Data(contentsOf: url))
    }

    func testDemoDecodesWithLinesPeopleAndEvents() throws {
        let reading = try demo()
        XCTAssertTrue(reading.isUsable)
        XCTAssertEqual(reading.lines.count, 9)
        XCTAssertEqual(reading.counts.sure, 6)
        XCTAssertEqual(reading.counts.unsure, 2)
        XCTAssertEqual(reading.counts.illegible, 1)
        XCTAssertEqual(reading.mainPerson, "Heinrich Hansen")
        XCTAssertFalse(reading.events.isEmpty)
        XCTAssertEqual(reading.lines[3].uncertainWords.first?.readings.count, 2)
    }

    func testHalfAnswerStillDecodes() throws {
        // Zahlen als Kommazahl, Lage vertauscht, fehlende Felder: nichts darf die Lesung kosten.
        let json = #"{"title":"X","lines":[{"page":1.0,"line":2.0,"top":0.5,"bottom":0.4,"original":"a","modern":"b"}]}"#
        let reading = try JSONDecoder().decode(HandwritingReading.self, from: Data(json.utf8))
        XCTAssertEqual(reading.lines.first?.line, 2)
        XCTAssertEqual(reading.lines.first?.legibility, .unsure)
        let line = try XCTUnwrap(reading.lines.first)
        XCTAssertLessThan(line.top, line.bottom)
        XCTAssertTrue(reading.isUsable)
    }

    func testEmptyResultIsNotUsable() throws {
        let reading = try JSONDecoder().decode(HandwritingReading.self, from: Data(#"{"is_handwriting":false,"lines":[]}"#.utf8))
        XCTAssertFalse(reading.isUsable)
    }

    func testClampGivesMinimumStripHeight() {
        let (top, bottom) = LineGeometry.clamp(top: 0.5, bottom: 0.5)
        XCTAssertGreaterThanOrEqual(bottom - top, 0.05)
        let (t2, b2) = LineGeometry.clamp(top: -1, bottom: 3)
        XCTAssertEqual(t2, 0)
        XCTAssertEqual(b2, 1)
    }

    func testStripCutsTheRightHeight() throws {
        let image = UIGraphicsImageRenderer(size: CGSize(width: 100, height: 1000)).image { ctx in
            UIColor.white.setFill(); ctx.fill(CGRect(x: 0, y: 0, width: 100, height: 1000))
        }
        let strip = try XCTUnwrap(LineGeometry.strip(of: image, top: 0.2, bottom: 0.3, margin: 0))
        let pixels = strip.size.height * strip.scale
        XCTAssertEqual(pixels, 100 * image.scale, accuracy: 2 * image.scale)
    }

    func testChosenReadingReplacesWord() throws {
        let reading = try demo()
        let line = reading.lines[3]
        let word = try XCTUnwrap(line.uncertainWords.first)
        var page = PageText(reading, baseLanguage: "en")
        XCTAssertEqual(page.modern(line), line.modern)
        page.choose("Paradiesplatz", line: line, word: word)
        XCTAssertTrue(page.modern(line).contains("Paradiesplatz"))
        XCTAssertTrue(page.original(line).contains("Paradiesplatz"))
        XCTAssertFalse(page.modern(line).contains("Paradeplatz"))
    }

    func testDisplayDateKeepsPartialDates() {
        XCTAssertEqual(Genealogy.displayDate("1868"), "1868")
        XCTAssertEqual(Genealogy.displayDate("um 1870"), "um 1870")
        XCTAssertNotEqual(Genealogy.displayDate("1843-03-14"), "1843-03-14")
        XCTAssertEqual(Genealogy.displayDate("1843-02-30"), "1843-02-30", "Ein verlesener Tag rutscht nicht still weiter")
    }

    func testGlossaryFindsSpellingsAndLatin() {
        XCTAssertGreaterThanOrEqual(Glossary.all.count, 40)
        XCTAssertEqual(Glossary.entry(for: "Hüfner")?.term, "Hufner")
        XCTAssertEqual(Glossary.entry(for: "colonus")?.term, "Hufner")
        XCTAssertEqual(Glossary.search("schwind").first?.term, "Auszehrung")
        XCTAssertTrue(Glossary.used(in: ["Das Brod ist knapp, sagte der Hufner."]).contains("Hufner"))
        for entry in Glossary.all {
            XCTAssertFalse(entry.meaningText("de").isEmpty, entry.term)
            for lang in AppLang.codes {
                XCTAssertNotNil(entry.meaning[lang], "\(entry.term) \(lang)")
                XCTAssertNotNil(entry.today[lang], "\(entry.term) \(lang)")
            }
            XCTAssertTrue(Glossary.categories.contains(entry.cat), entry.term)
        }
    }

    func testEveryLanguageHasAllKeys() throws {
        let base = try XCTUnwrap(Bundle.main.path(forResource: "de", ofType: "lproj").flatMap(Bundle.init(path:)))
        let keys = ["tab.home", "scan.title", "me.target", "reading.honest", "folder.facts"]
        for code in AppLang.codes {
            let bundle = try XCTUnwrap(Bundle.main.path(forResource: code, ofType: "lproj").flatMap(Bundle.init(path:)), code)
            for key in keys {
                let text = bundle.localizedString(forKey: key, value: "§", table: nil)
                XCTAssertNotEqual(text, "§", "\(code): \(key)")
            }
        }
        XCTAssertEqual(base.localizedString(forKey: "tab.home", value: nil, table: nil), "Lesen")
    }

    func testLanguageChoiceSwitchesTextsImmediately() {
        let before = UserDefaults.standard.string(forKey: AppLang.key)
        defer { AppLang.choose(before ?? AppLang.system) }
        AppLang.choose("pl")
        XCTAssertEqual(AppLang.effective, "pl")
        let polish = T("tab.me")
        AppLang.choose("de")
        XCTAssertEqual(T("tab.me"), "Ich")
        XCTAssertNotEqual(polish, "Ich")
        AppLang.choose("xx")
        XCTAssertEqual(AppLang.chosen, AppLang.system)
    }

    /// Der Start zeigt genau die Zeile, an der es weitergeht.
    func testHomeShowsTheLineToContinueAt() throws {
        let lines = try demo().lines
        XCTAssertEqual(SavedDocument.current(in: lines, page: 1, line: 4)?.line, 4)
        XCTAssertEqual(SavedDocument.current(in: lines, page: 1, line: 1)?.line, 1)
        XCTAssertEqual(SavedDocument.current(in: lines, page: 1, line: 99)?.line, 9)
        XCTAssertTrue(HomeView.continueTitle(lines[3], pages: 1).contains("4"))
    }

    func testPersonMatchingDoesNotGuess() {
        XCTAssertTrue(Genealogy.matches("Johann Friedrich Hansen", "hansen"))
        XCTAssertFalse(Genealogy.matches("", "hansen"))
        XCTAssertFalse(Genealogy.matches("Petersen", "hansen"))
        XCTAssertFalse(Genealogy.matches("Johanna Petersen", "anna"))
        XCTAssertTrue(Genealogy.matches("Anna Petersen", "anna"))
    }
}
