import XCTest
import PhotoCore
@testable import GainPlate

/// GP-0216 (Prüfung Barrierefreiheit 8.12., Rand-Befund): Die Karte „Soll und Ist“ hat für VoiceOver einen eigenen Satz
/// (Abstand, Ziel, Phase) statt der sichtbaren Zeile mit „gestrichelte Linie“; der vorhandene Text `gp182.a11y` wird genutzt.
final class Z2Gp0216PlanCourseSpokenTests: XCTestCase {
    private func model(gap: Double?, phaseStart: Date? = nil) -> Z2PlanCourse.Model {
        let d = Date(timeIntervalSince1970: 1_800_000_000)
        return Z2PlanCourse.Model(soll: [], ist: [], gaps: [], today: d, goalKg: 75, goalDate: d, gapToday: gap,
                                  sollToday: 70, phaseStart: phaseStart)
    }

    func testSummaryNamesGapGoalAndPhaseWithoutLines() {
        let start = Date(timeIntervalSince1970: 1_799_000_000)
        let text = Z2PlanCourse.spokenSummary(model(gap: 0.5, phaseStart: start), monthYear: { _ in "Mai 2027" },
                                              day: { _ in "3. März" })
        XCTAssertTrue(text.contains(Z2PlanCourse.gapLine(0.5)!))
        XCTAssertTrue(text.contains(T("gp216.goal.spoken", Units.massText(75), "Mai 2027")))
        XCTAssertTrue(text.contains(T("gp216.phase.spoken", "3. März")))
        XCTAssertFalse(text.contains(T("gp182.goal", Units.massText(75), "Mai 2027")), "kein Satz über Linien")
    }

    func testWithoutGapOrPhaseOnlyTheGoal() {
        let text = Z2PlanCourse.spokenSummary(model(gap: nil), monthYear: { _ in "Mai 2027" })
        XCTAssertEqual(text, T("gp216.goal.spoken", Units.massText(75), "Mai 2027"))
    }

    func testCardUsesTheSummaryAndTheA11yText() throws {
        let url = URL(fileURLWithPath: #filePath).deletingLastPathComponent().deletingLastPathComponent()
            .appendingPathComponent("Sources/Views/Z2PlanCourseCard.swift")
        let code = try String(contentsOf: url, encoding: .utf8)
        XCTAssertTrue(code.contains(".accessibilityValue(Z2PlanCourse.spokenSummary(model))"))
        XCTAssertTrue(code.contains("T(\"gp182.a11y\")"))
        XCTAssertFalse(code.contains("accessibilityElement(children: .combine)"))
    }

    func testTextsInBothLanguages() throws {
        let root = URL(fileURLWithPath: #filePath).deletingLastPathComponent().deletingLastPathComponent()
        for lang in ["de", "en"] {
            let text = try String(contentsOf: root.appendingPathComponent("Resources/\(lang).lproj/Localizable.strings"),
                                  encoding: .utf8)
            for key in Z2PlanCourse.spokenKeys { XCTAssertTrue(text.contains("\"\(key)\" = "), "\(key) fehlt in \(lang)") }
        }
    }
}
