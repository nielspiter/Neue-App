import SwiftUI
import XCTest
import PhotoCore
@testable import Bauchgefuehl

/// Neue Gestaltung des Foto-Ergebnisses: Kopf mit Foto und die Seite, wenn das Foto kein Urteil hergibt.
@MainActor
final class PlateHeaderTests: XCTestCase {
    func testPlateGrowsWithTheScreen() {
        XCTAssertTrue(PlateSize.isSmall(647), "iPhone SE")
        XCTAssertTrue(PlateSize.isSmall(728), "iPhone mini")
        XCTAssertFalse(PlateSize.isSmall(759), "iPhone 16")
        XCTAssertFalse(PlateSize.isSmall(0), "noch nicht gemessen")
        let sizes: [CGFloat] = [647, 728, 759, 810, 860].map { PlateSize.plate($0) }
        XCTAssertEqual(sizes, sizes.sorted())
        XCTAssertEqual(PlateSize.plate(810), 168)
        XCTAssertEqual(PlateSize.plate(2000), 180)
    }

    /// Das Foto führt, lässt aber mindestens 60 % der Seite für Urteil, Frage und Hinweis und ist höher als Uhr, Tasten und Name zusammen.
    func testPhotoLeadsAndLeavesRoomForTheVerdict() {
        let phones: [(height: CGFloat, top: CGFloat)] = [(647, 20), (728, 50), (759, 59), (810, 68), (860, 62)]
        for phone in phones {
            let page: CGFloat = phone.height + phone.top
            let photo: CGFloat = PlateSize.photo(page: page, isSmall: PlateSize.isSmall(phone.height))
            XCTAssertLessThanOrEqual(photo, page * 0.4, "\(phone.height)")
            XCTAssertGreaterThanOrEqual(photo - phone.top, 175, "\(phone.height)")
        }
        XCTAssertLessThanOrEqual(PlateSize.photo(page: 667, isSmall: true), 201, "iPhone SE: Der Hinweis bleibt im ersten Bild")
        XCTAssertEqual(PlateSize.photo(page: 2000, isSmall: false), 320)
        XCTAssertEqual(PlateSize.air(0), 0, "noch nicht gemessen")
    }

    /// Tofu, Curry und Haferbrei sind Vermutungen aus dem Foto, keine Feststellungen.
    func testExamplesSoundLikeGuesses() throws {
        let words: [String: String] = ["de": "wahrscheinlich", "en": "probably", "fr": "probablement", "es": "probablemente",
                                       "it": "probabilmente", "pt": "provavelmente", "nl": "waarschijnlijk", "pl": "prawdopodobnie"]
        for (code, word) in words {
            let path = try XCTUnwrap(Bundle.main.path(forResource: "Localizable", ofType: "strings", inDirectory: nil, forLocalization: code))
            let texts = try XCTUnwrap(NSDictionary(contentsOfFile: path) as? [String: String])
            for key in ["demo.s.tofu.r", "demo.s.curry.r", "demo.s.oats.r"] {
                XCTAssertTrue(texts[key]?.contains(word) == true, "\(code): \(key)")
            }
        }
    }

    /// Ohne feste Leiste beginnt Verschobenes erst unter dem Home-Balken.
    func testListStartsWholeOrBelowThePage() {
        XCTAssertEqual(WholeBlocks.tops([700, 200, 50], viewport: 800, next: 834).tops, [0, 834, 1034])
        XCTAssertEqual(WholeBlocks.tops([800, 200], viewport: 800, next: 834).tops, [0, 834], "Beginnt nie im Streifen am Home-Balken")
        XCTAssertEqual(WholeBlocks.tops([600, 200], viewport: 800, next: 834).tops, [0, 600])
        XCTAssertEqual(WholeBlocks.tops([650, 200], viewport: 800).tops, [0, 800], "Über einer festen Leiste ebenso")
    }

    /// Jede Stufe für die Bildschirmfotos ist wirklich diese Stufe und hat einen Satz, was zu tun ist.
    func testEveryStageShowsItsVerdict() throws {
        let stages: [(key: String, verdict: Verdict, headline: String)] = [
            ("ok", .ok, "verdict.ok"), ("avoid", .avoid, "verdict.avoid"), ("ask", .caution, "act.ask"), ("many", .caution, "act.wait")
        ]
        for stage in stages {
            let analysis = try XCTUnwrap(DemoCheck.result(stage.key))
            let verdict = SafetyRules.finalVerdict(analysis)
            XCTAssertEqual(verdict, stage.verdict, stage.key)
            XCTAssertEqual(ResultHeadline.key(analysis, verdict: verdict), stage.headline, stage.key)
            if verdict != .ok { XCTAssertNotNil(ResultHeadline.todo(analysis, verdict: verdict), stage.key) }
        }
        XCTAssertNil(DemoCheck.result("gibtesnicht"))
    }

    /// Der kurze Satz neben der Frage ist wörtlich der Schutz-Teil des langen.
    func testShortSentenceKeepsTheWarning() throws {
        for code in ["de", "en", "fr", "es", "it", "pt", "nl", "pl"] {
            let path = try XCTUnwrap(Bundle.main.path(forResource: "Localizable", ofType: "strings", inDirectory: nil, forLocalization: code))
            let texts = try XCTUnwrap(NSDictionary(contentsOfFile: path) as? [String: String])
            let short = try XCTUnwrap(texts["todo.answer.short"], code)
            XCTAssertTrue(texts["todo.answer"]?.hasSuffix(short) == true && !short.isEmpty, code)
        }
    }

    /// „Passt“ hat in jeder Sprache einen Schritt zum Selbstprüfen, und der Hinweis nennt jede Grenze.
    func testFittingKeepsEveryLimit() throws {
        for code in ["de", "en", "fr", "es", "it", "pt", "nl", "pl"] {
            let path = try XCTUnwrap(Bundle.main.path(forResource: "Localizable", ofType: "strings", inDirectory: nil, forLocalization: code))
            let texts = try XCTUnwrap(NSDictionary(contentsOfFile: path) as? [String: String])
            for key in ["result.ok.found", "result.ok.found.answered", "result.check.title", "result.check.done", "result.note.limit",
                        "result.note.doubt", "result.note.limits", "result.note.all", "disclaimer.noMedication"] {
                XCTAssertFalse((texts[key] ?? "").isEmpty, "\(code): \(key)")
            }
            XCTAssertTrue(texts["result.check.done"]?.contains("?") == true, "\(code): eine Frage, keine Feststellung")
            // Der neue Hinweis beginnt wörtlich wie der bisherige: Schätzung, kann sich irren.
            let old = try XCTUnwrap(texts["result.estimate.note"]?.components(separatedBy: ". ").first, code)
            XCTAssertTrue(texts["result.note.doubt"]?.hasPrefix(old) == true, code)
            // Der gemeinsame Hinweis lässt keine Grenze weg.
            let all: String = try XCTUnwrap(texts["result.note.all"], code)
            XCTAssertTrue(all.hasPrefix(old), code)
            XCTAssertTrue(all.contains(try XCTUnwrap(texts["result.note.limits"])), code)
            XCTAssertTrue(all.contains(try XCTUnwrap(texts["disclaimer.noMedication"]?.components(separatedBy: ". ").first)), code)
        }
    }

    func testUnreadablePhotoGivesNoVerdictAndCostsNothing() {
        let analysis = DemoCheck.unreadable()
        XCTAssertTrue(analysis.isFood)
        XCTAssertFalse(analysis.isUsable)
        XCTAssertFalse(analysis.isRemedy)
        XCTAssertFalse(analysis.countsAsCheck)
        XCTAssertEqual(SafetyRules.finalVerdict(analysis, caffeineToday: 0, answers: [:]), .unclear)
    }

    func testStepsHaveATextInEveryLanguage() throws {
        for code in ["de", "en", "fr", "es", "it", "pt", "nl", "pl"] {
            let path = try XCTUnwrap(Bundle.main.path(forResource: "Localizable", ofType: "strings", inDirectory: nil, forLocalization: code))
            let texts = try XCTUnwrap(NSDictionary(contentsOfFile: path) as? [String: String])
            for key in UnreadableHelp.steps + ["result.unusable.steps", "todo.ask", "home.lexicon.button"] {
                XCTAssertFalse((texts[key] ?? "").isEmpty, "\(code): \(key)")
            }
        }
    }
}
