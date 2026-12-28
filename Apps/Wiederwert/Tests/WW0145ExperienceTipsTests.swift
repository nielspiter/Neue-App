import XCTest
@testable import Wiederwert

/// WW-0145 (Messlatte A18): Die Erfahrung steuert die Tipps im Ergebnis. Seit FM3 ohne Frage im Erststart: beim ersten Teil offen.
final class WW0145ExperienceTipsTests: XCTestCase {
    func testTippsOffenNachErfahrung() {
        XCTAssertTrue(SellerExperience.tipsOpen(.beginner))
        XCTAssertTrue(SellerExperience.tipsOpen(.sometimes))
        XCTAssertFalse(SellerExperience.tipsOpen(.regular))
        XCTAssertFalse(SellerExperience.tipsOpen(.pro))
        XCTAssertFalse(SellerExperience.tipsOpen(nil), "ohne Antwort wie bisher")
    }

    func testGrundlagenNurBeimErstenMal() {
        XCTAssertEqual(SellerExperience.basics(.beginner).count, 3)
        for other in [SellerExperience.sometimes, .regular, .pro] { XCTAssertTrue(SellerExperience.basics(other).isEmpty) }
        XCTAssertTrue(SellerExperience.basics(nil).isEmpty)
        let tips = SellerExperience.tips(["A", "A"], experience: .beginner)
        XCTAssertEqual(tips.first, "A")
        XCTAssertEqual(tips.count, 4, "keine Doppelten")
        XCTAssertEqual(SellerExperience.tips(["A"], experience: .pro), ["A"])
    }

    /// FM3: Ohne Antwort sind die Tipps beim ersten Teil offen, danach zu; eine frühere Antwort gilt immer.
    func testOhneFrageBeimErstenTeilOffen() {
        XCTAssertTrue(SellerExperience.tipsOpen(SellerExperience.effective(nil, isFirstItem: true)))
        XCTAssertFalse(SellerExperience.tipsOpen(SellerExperience.effective(nil, isFirstItem: false)))
        for answer in SellerExperience.allCases {
            XCTAssertEqual(SellerExperience.effective(answer, isFirstItem: true), answer)
            XCTAssertEqual(SellerExperience.effective(answer, isFirstItem: false), answer)
        }
    }

    func testGrundlagenHabenTexte() {
        for key in ["tips.basic.light", "tips.basic.flaws", "tips.basic.ship"] { XCTAssertNotEqual(T(key), key, key) }
    }

    func testErgebnisNutztErfahrung() throws {
        let file = URL(fileURLWithPath: #filePath).deletingLastPathComponent().deletingLastPathComponent()
            .appendingPathComponent("Sources/Views/ItemResultView.swift")
        let source = try String(contentsOf: file, encoding: .utf8)
        XCTAssertTrue(source.contains("DisclosureGroup(isExpanded: $tipsOpen)"))
        XCTAssertTrue(source.contains("SellerExperience.tips(analysis.tips, experience: experience)"))
        XCTAssertTrue(source.contains("SellerExperience.effective(experience, isFirstItem: allItems.isEmpty)"))
    }
}
