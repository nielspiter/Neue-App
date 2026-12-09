import XCTest
@testable import GainPlate

/// GP-0313: Bedienhilfen auf den neuen Bildschirmen (Prüfung 9.12.).
final class Z2Gp0313AccessibilityTests: XCTestCase {
    private func source(_ path: String) throws -> String {
        let root = URL(fileURLWithPath: #filePath).deletingLastPathComponent().deletingLastPathComponent()
        return try String(contentsOf: root.appendingPathComponent(path), encoding: .utf8)
    }

    func testSignsNotOnlyColour() {
        XCTAssertEqual(Z2Signs.sign(Z2TargetRange.Position.inside), "\u{2713}")
        XCTAssertEqual(Z2Signs.sign(Z2TargetRange.Position.above), "+")
        XCTAssertEqual(Z2Signs.sign(Z2Balance.State.under), "\u{2212}")
        XCTAssertEqual(Z2Signs.sign(Z2Balance.State.over), "+")
    }

    func testBalanceSpeaksMacrosAndApprox() {
        let values = Z2Balance.Values(goal: 2_800, eaten: 900, protein: 15, carbs: 81, fat: 56,
                                      proteinGoal: 122, carbsGoal: 397, fatGoal: 85, burned: nil, steps: nil,
                                      activities: [], isBudget: false, hasEstimates: true)
        let text = Z2Balance.accessibilityText(values)
        XCTAssertTrue(text.contains(T("gp291.macro.protein")))
        XCTAssertTrue(text.contains(T("gp291.gramsOf", 81, 397)))
        XCTAssertTrue(text.contains(T("gp291.approx", Z2Balance.energy(900))))
    }

    func testAnnouncementsAndHandles() throws {
        XCTAssertTrue(try source("Sources/Views/Z2MealsTabView.swift").contains("UIAccessibility.post(notification: .announcement"))
        XCTAssertTrue(try source("Sources/Views/Z2RecalculateView.swift").contains("UIAccessibility.post(notification: .announcement"))
        let handles = try source("Sources/Views/Z2GoalRangeView.swift")
        XCTAssertTrue(handles.contains("gp313.handle.value"))
        XCTAssertTrue(handles.contains("coordinateSpace: .named(Self.trackSpace)"))
        XCTAssertTrue(try source("Sources/Views/Z2CalendarSheet.swift").contains("Z2CalendarZoom.yearOn() || zoom == .year"))
    }
}
