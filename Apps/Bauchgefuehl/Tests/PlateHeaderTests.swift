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
        XCTAssertEqual(PlateSize.plate(810), 240)
        XCTAssertEqual(PlateSize.plate(2000), 264)
    }

    /// Außen berührt der Bauch genau den Ring des Tellers, bei „Passt“ umschließt er ihn. Unten läuft er am Seitenrand aus,
    /// oben bleibt er neben der Uhr.
    func testPlateStaysBesideTheBelly() {
        let phones: [(width: CGFloat, height: CGFloat, top: CGFloat)] = [(375, 647, 20), (375, 728, 50), (393, 759, 59), (420, 810, 68)]
        for phone in phones {
            let outside: CGFloat = PlateSize.plate(phone.height)
            for isInside in [false, true] {
                let plate: CGFloat = isInside ? PlateSize.inside(outside) : outside
                let belly = ResultBelly(isInside: isInside, plate: plate, topInset: phone.top + 52)
                let name = "\(phone.width) × \(phone.height), innen \(isInside)"
                let widest: CGFloat = belly.x(atY: belly.apexY, width: phone.width)
                let edge: CGFloat = isInside ? 20 + plate : phone.width - 20 - plate
                XCTAssertEqual(widest, isInside ? edge + 30 : edge - 5, accuracy: 0.5, name)
                XCTAssertLessThan(widest, phone.width, name)
                XCTAssertLessThan(belly.x(atY: belly.apexY + plate / 2 + belly.room + 14, width: phone.width), 0, name)
                if phone.top > 40 { XCTAssertLessThan(belly.x(atY: phone.top - 20, width: phone.width), 56, name) }
            }
        }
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
