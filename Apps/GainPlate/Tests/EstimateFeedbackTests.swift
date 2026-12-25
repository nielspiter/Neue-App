import XCTest
import PhotoCore
@testable import GainPlate

/// Rückmeldung „Hat gepasst / Hat nicht gepasst“ (Entscheidung 2.12.2026): nur lokal, Zusammenfassung ohne Gerichte.
final class EstimateFeedbackTests: XCTestCase {
    private let suite = "EstimateFeedbackTests"
    private var defaults: UserDefaults!

    override func setUp() {
        super.setUp()
        defaults = UserDefaults(suiteName: suite)
        defaults.removePersistentDomain(forName: suite)
    }

    override func tearDown() {
        defaults.removePersistentDomain(forName: suite)
        super.tearDown()
    }

    func testStoresLocallyAndSummarisesBySize() {
        XCTAssertEqual(EstimateFeedback.summary([]), T("fb.summary.none"))
        EstimateFeedback.add(EstimateFeedbackEntry(date: .now, kcalShown: 650, fitted: true, question: "none"), defaults)
        EstimateFeedback.add(EstimateFeedbackEntry(date: .now, kcalShown: 200, fitted: false, question: "portion"), defaults)
        EstimateFeedback.add(EstimateFeedbackEntry(date: .now, kcalShown: 220, fitted: true, question: "none"), defaults)
        let all = EstimateFeedback.load(defaults)
        XCTAssertEqual(all.count, 3)
        let text = EstimateFeedback.summary(all)
        XCTAssertTrue(text.contains(T("fb.summary.line", T("fb.summary.all"), "2", "3")), text)
        XCTAssertTrue(text.contains(T("fb.summary.line", T("fb.summary.small"), "1", "2")), text)
        XCTAssertTrue(text.contains(T("fb.summary.line", T("fb.summary.large"), "1", "1")), text)
        XCTAssertTrue(EstimateFeedback.storageKey.hasPrefix("gain."))
    }
}
