import XCTest
@testable import GainPlate

/// GP-0266: fertige Foto-Karte auf „Heute“ zeigt die Werte und trägt mit einem Tipp ein (Foto = 3 Tipps).
@MainActor
final class Z2Gp0266CardBookTests: XCTestCase {
    private let total = Nutrients(kcal: 662, protein: 21, carbs: 75, fat: 20)

    func testSummaryShowsNameAndRoundedValues() {
        let line = Z2CardBook.summary(name: " Haferflocken mit Banane ", total: total, showsNumbers: true)
        XCTAssertTrue(line.hasPrefix("Haferflocken mit Banane · "), line)
        XCTAssertTrue(line.contains(ApproxDisplay.kcalText(662)), line)
        XCTAssertTrue(line.contains(ApproxDisplay.proteinText(21)), line)
    }

    func testWithoutNumbersOnlyTheName() {
        XCTAssertEqual(Z2CardBook.summary(name: "Haferflocken", total: total, showsNumbers: false), "Haferflocken")
    }

    func testBookingRequestIsOneShot() {
        _ = Z2CardBook.takeBookingRequest()
        XCTAssertFalse(Z2CardBook.takeBookingRequest())
        Z2CardBook.requestBooking()
        XCTAssertTrue(Z2CardBook.takeBookingRequest())
        XCTAssertFalse(Z2CardBook.takeBookingRequest(), "Der Auftrag gilt nur für die nächste Ergebnis-Seite")
    }

    func testViewsAreWired() throws {
        let app = URL(fileURLWithPath: #filePath).deletingLastPathComponent().deletingLastPathComponent()
        func read(_ path: String) throws -> String {
            try String(contentsOf: app.appendingPathComponent(path), encoding: .utf8)
        }
        let today = try read("Sources/Views/NewTodayView.swift")
        XCTAssertTrue(today.contains("Button(T(\"book4.log\"), action: onBook)"))
        XCTAssertTrue(today.contains("Button(T(\"ns.pending.open\"), action: onOpen)"), "„Ansehen und eintragen“ bleibt")
        let root = try read("Sources/Views/RootView.swift")
        XCTAssertTrue(root.contains("Z2CardBook.requestBooking()\n                                         Z2CardBook.noteResumed(started: pending.started)\n                                         resumeScan = pending"))
        let result = try read("Sources/Views/MealResultView.swift")
        XCTAssertTrue(result.contains("} else if Z2CardBook.takeBookingRequest() {"))
    }
}
