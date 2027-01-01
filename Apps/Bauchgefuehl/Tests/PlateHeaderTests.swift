import SwiftUI
import XCTest
import PhotoCore
@testable import Bauchgefuehl

/// Neue Gestaltung des Foto-Ergebnisses: Kopf mit Teller und die Seite, wenn das Foto kein Urteil hergibt.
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

    /// Der Teller hält Abstand zur Uhr und zu den Tasten, nimmt höchstens ein Drittel der Seite und lässt dem Namen Platz.
    func testHeaderIsLowAndClearOfTheButtons() {
        let phones: [(width: CGFloat, height: CGFloat, top: CGFloat, bottom: CGFloat)] = [
            (375, 647, 20, 0), (375, 728, 50, 34), (393, 759, 59, 34), (420, 810, 68, 34), (440, 860, 62, 34)
        ]
        for phone in phones {
            let name = "\(phone.width) × \(phone.height)"
            let plate: CGFloat = PlateSize.plate(phone.height)
            let plateTop: CGFloat = phone.top + 52 + PlateSize.air(phone.top) - PlateSize.rise
            XCTAssertGreaterThanOrEqual(plateTop - PlateSize.ring, phone.top + (phone.top < 30 ? 10 : 0), name)
            let page: CGFloat = phone.top + phone.height + phone.bottom
            XCTAssertLessThanOrEqual(plateTop + plate + PlateSize.ring, page / 3, name)
            // Zwei runde Tasten, je 44 breit, 8 dazwischen.
            let buttonsLeft: CGFloat = phone.width - Pass.side - 96
            XCTAssertGreaterThan(buttonsLeft - PlateSize.plateRight(plate), 20, name)
            XCTAssertGreaterThan(phone.width - Pass.side - PlateSize.plateRight(plate) - PlateSize.gap, 140, name)
        }
        XCTAssertEqual(PlateSize.air(0), 0, "noch nicht gemessen")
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
                        "result.note.doubt", "result.note.limits", "disclaimer.noMedication"] {
                XCTAssertFalse((texts[key] ?? "").isEmpty, "\(code): \(key)")
            }
            XCTAssertTrue(texts["result.check.done"]?.contains("?") == true, "\(code): eine Frage, keine Feststellung")
            // Der neue Hinweis beginnt wörtlich wie der bisherige: Schätzung, kann sich irren.
            let old = try XCTUnwrap(texts["result.estimate.note"]?.components(separatedBy: ". ").first, code)
            XCTAssertTrue(texts["result.note.doubt"]?.hasPrefix(old) == true, code)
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
