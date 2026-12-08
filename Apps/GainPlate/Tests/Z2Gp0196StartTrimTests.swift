import XCTest
import PhotoCore
@testable import GainPlate

/// GP-0196 (Masterplan Nr. 1, E4; Messlatte A18): Einstieg in Stufe 2 ohne Seiten, deren Antworten nichts bewirken.
final class Z2Gp0196StartTrimTests: XCTestCase {
    private func answers() -> OnboardingAnswers {
        OnboardingAnswers(values: [
            "goal": NewQuestionnaire.buildRaw, "sex": "male", "birthYear": "1995", "height": "180", "weight": "70",
            "activity": "medium", "trainingDays": "4", "edHistory": "no", "target": "75"
        ])
    }

    func testRuleOnlyInStage2() {
        XCTAssertTrue(Z2StartTrim.enabled)
        XCTAssertTrue(Z2StartTrim.hides(stage2: true))
        XCTAssertFalse(Z2StartTrim.hides(stage2: false))
        XCTAssertFalse(Z2StartTrim.hides(stage2: true, enabled: false))
    }

    func testPagesHiddenWhenTrimmed() {
        let a = answers()
        XCTAssertFalse(NewQuestionnaire.otherAppsPage(trimmed: { true }).isVisible(a))
        XCTAssertFalse(NewQuestionnaire.hurdlesPage(trimmed: { true }).isVisible(a))
        XCTAssertFalse(Z2StartExtras.sourcePage(active: { true }, trimmed: { true }).isVisible(a))
        XCTAssertTrue(NewQuestionnaire.otherAppsPage(trimmed: { false }).isVisible(a))
    }

    /// Die Antworten ändern den Plan nicht (darum dürfen die Seiten entfallen).
    func testAnswersDoNotChangeThePlan() {
        let base = answers()
        var with = base
        with[NewQuestionnaire.otherAppsID] = "yes"
        with[NewQuestionnaire.hurdlesID] = "time,appetite"
        with[Z2StartExtras.sourceID] = "friends"
        let now = Date(timeIntervalSince1970: 1_800_000_000)
        let a = P8Questionnaire.adjust(GainPlan.make(from: NewQuestionnaire.planAnswers(base), now: now), answers: base)
        let b = P8Questionnaire.adjust(GainPlan.make(from: NewQuestionnaire.planAnswers(with), now: now), answers: with)
        XCTAssertEqual(a, b)
    }

    /// Keine Quelldatei liest die Antworten (außer Fragebogen, Rücksetzen und Bildschirmfoto-Hilfen).
    func testNoSourceReadsTheAnswers() throws {
        let root = URL(fileURLWithPath: #filePath).deletingLastPathComponent().deletingLastPathComponent()
            .appendingPathComponent("Sources")
        guard let walker = FileManager.default.enumerator(at: root, includingPropertiesForKeys: nil) else { return XCTFail() }
        let allowed: Set<String> = ["NewQuestionnaire.swift", "Z2StartExtras.swift", "Z2StartTrim.swift"]
        for case let url as URL in walker where url.pathExtension == "swift" && !allowed.contains(url.lastPathComponent) {
            let text = try String(contentsOf: url, encoding: .utf8)
            for needle in ["otherAppsID", "hurdlesID", "sourceID"] {
                XCTAssertFalse(text.contains(needle), "\(url.lastPathComponent) liest \(needle)")
            }
        }
    }

    func testOtherPagesStay() {
        let ids = NewQuestionnaire.questions.map(\.id)
        for id in ["goal", "sex", "birthYear", "height", "weight", "activity", "trainingDays", "edHistory",
                   NewQuestionnaire.dietID, NewQuestionnaire.wishesID] {
            XCTAssertTrue(ids.contains(id), id)
        }
    }
}
