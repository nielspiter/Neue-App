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
        XCTAssertEqual(PlateSize.plate(810), 196)
        XCTAssertEqual(PlateSize.plate(2000), 200)
    }

    /// Außen berührt der Bauch genau den Ring des Tellers, bei „Passt“ reicht er um ihn herum. Der Kopf bleibt unter der Uhr,
    /// neben den Tasten und nimmt höchstens ein Drittel der Seite.
    func testHeaderIsLowAndClearOfTheButtons() {
        let phones: [(width: CGFloat, height: CGFloat, top: CGFloat, bottom: CGFloat)] = [
            (375, 647, 20, 0), (375, 728, 50, 34), (393, 759, 59, 34), (420, 810, 68, 34), (440, 860, 62, 34)
        ]
        for phone in phones {
            let plate: CGFloat = PlateSize.plate(phone.height)
            for isInside in [false, true] {
                let belly = ResultBelly(isInside: isInside, plate: plate, top: phone.top + 52 - PlateSize.rise)
                let name = "\(phone.width) × \(phone.height), innen \(isInside)"
                let left: CGFloat = belly.plateX(width: phone.width)
                let apex: CGFloat = belly.apexX(width: phone.width)
                XCTAssertEqual(apex, isInside ? left + plate + 17 : left - 5, accuracy: 0.5, name)
                let box: CGRect = belly.path(in: CGRect(x: 0, y: 0, width: phone.width, height: 400)).boundingRect
                XCTAssertEqual(box.maxX, apex, accuracy: 0.5, name)
                XCTAssertGreaterThanOrEqual(box.minY, phone.top, name)
                let page: CGFloat = phone.top + phone.height + phone.bottom
                XCTAssertLessThanOrEqual(box.maxY, page / 3, name)
                // Linke runde Taste: 44 breit, 72 vom rechten Rand.
                let dx: CGFloat = phone.width - 94 - (left + plate / 2)
                let dy: CGFloat = belly.apexY - (phone.top + 24)
                XCTAssertGreaterThan((dx * dx + dy * dy).squareRoot(), plate / 2 + PlateSize.ring + 22 + 6, name)
            }
        }
    }

    /// Ohne feste Leiste beginnt Verschobenes erst unter dem Home-Balken; über einer Leiste genügt der Anfang eines Blocks.
    func testListStartsWholeOrBelowThePage() {
        XCTAssertEqual(WholeBlocks.tops([700, 200, 50], viewport: 800, next: 834).tops, [0, 834, 1034])
        XCTAssertEqual(WholeBlocks.tops([800, 200], viewport: 800, next: 834).tops, [0, 834], "Beginnt nie im Streifen am Home-Balken")
        XCTAssertEqual(WholeBlocks.tops([600, 200], viewport: 800, next: 834).tops, [0, 600])
        XCTAssertEqual(WholeBlocks.tops([650, 200], viewport: 800, peek: 130).tops, [0, 650])
        XCTAssertEqual(WholeBlocks.tops([700, 200], viewport: 800, peek: 130).tops, [0, 800])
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
