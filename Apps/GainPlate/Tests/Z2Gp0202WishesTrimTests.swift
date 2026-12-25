import XCTest
import PhotoCore
@testable import GainPlate

/// GP-0202 (Messlatte A18, zweite Selbstbewertung 8.12. Top 3): Die Seite „Wünsche“ entfällt im Einstieg der Stufe 2.
/// Die Antwort ändert den Plan nicht und wird nur unter „Meine Angaben“ zurückgezeigt, wo sie freiwillig bleibt.
final class Z2Gp0202WishesTrimTests: XCTestCase {
    private func answers() -> OnboardingAnswers {
        OnboardingAnswers(values: [
            "goal": NewQuestionnaire.buildRaw, "sex": "male", "birthYear": "1995", "height": "180", "weight": "70",
            "activity": "medium", "trainingDays": "4", "edHistory": "no", "target": "75"
        ])
    }

    func testHiddenOnlyWhenTrimmed() {
        XCTAssertTrue(Z2StartTrim.pageIDs.contains(NewQuestionnaire.wishesID))
        XCTAssertFalse(NewQuestionnaire.wishesPage(trimmed: { true }).isVisible(answers()))
        XCTAssertTrue(NewQuestionnaire.wishesPage(trimmed: { false }).isVisible(answers()))
        // Die Seite bleibt im Fragebogen (alte Oberfläche, Stufe 1), die Ernährungsform bleibt auch in Stufe 2.
        XCTAssertTrue(NewQuestionnaire.questions.map(\.id).contains(NewQuestionnaire.wishesID))
        XCTAssertFalse(Z2StartTrim.pageIDs.contains(NewQuestionnaire.dietID))
    }

    func testStage2FlagDecidesVisibility() {
        let d = UserDefaults(suiteName: "z2gp0202-" + UUID().uuidString)!
        d.set(true, forKey: NewSurface.defaultsKey)
        d.set(true, forKey: SurfaceStyle.stage2DefaultsKey)
        XCTAssertFalse(NewQuestionnaire.wishesPage(trimmed: { Z2StartTrim.hidesNow(defaults: d) }).isVisible(answers()))
        d.set(false, forKey: SurfaceStyle.stage2DefaultsKey)
        XCTAssertTrue(NewQuestionnaire.wishesPage(trimmed: { Z2StartTrim.hidesNow(defaults: d) }).isVisible(answers()))
    }

    func testAnswerDoesNotChangeThePlan() {
        let base = answers()
        var with = base
        with[NewQuestionnaire.wishesID] = "energy,routine"
        let now = Date(timeIntervalSince1970: 1_800_000_000)
        let a = P8Questionnaire.adjust(GainPlan.make(from: NewQuestionnaire.planAnswers(base), now: now), answers: base)
        let b = P8Questionnaire.adjust(GainPlan.make(from: NewQuestionnaire.planAnswers(with), now: now), answers: with)
        XCTAssertEqual(a, b)
    }

    /// Gelesen wird die Antwort nur vom Fragebogen und von „Meine Angaben“ (dort bleibt sie zum freiwilligen Ausfüllen).
    func testOnlyQuestionnaireAndPersonalDataReadTheAnswer() throws {
        let root = URL(fileURLWithPath: #filePath).deletingLastPathComponent().deletingLastPathComponent()
            .appendingPathComponent("Sources")
        guard let walker = FileManager.default.enumerator(at: root, includingPropertiesForKeys: nil) else { return XCTFail() }
        let allowed: Set<String> = ["NewQuestionnaire.swift", "Z2StartTrim.swift", "NewPersonalDataView.swift"]
        var personalDataReads = false
        for case let url as URL in walker where url.pathExtension == "swift" {
            let text = try String(contentsOf: url, encoding: .utf8)
            guard text.contains("wishesID") else { continue }
            XCTAssertTrue(allowed.contains(url.lastPathComponent), "\(url.lastPathComponent) liest wishesID")
            if url.lastPathComponent == "NewPersonalDataView.swift" { personalDataReads = true }
        }
        XCTAssertTrue(personalDataReads, "„Meine Angaben“ zeigt die Wünsche weiter")
    }
}
