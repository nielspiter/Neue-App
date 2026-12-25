import XCTest
@testable import GainPlate

/// „Rest fotografieren“ (G-A1): gegessener Anteil aus serviert und Rest, auf die Stufen gerundet.
final class LeftoverPhotoTests: XCTestCase {
    func testShareFromServedAndRest() {
        XCTAssertEqual(LeftoverPhoto.eatenShare(servedKcal: 800, restKcal: 0), 1)
        XCTAssertEqual(LeftoverPhoto.eatenShare(servedKcal: 800, restKcal: 60), 1)
        XCTAssertEqual(LeftoverPhoto.eatenShare(servedKcal: 800, restKcal: 200), 0.75)
        XCTAssertEqual(LeftoverPhoto.eatenShare(servedKcal: 800, restKcal: 400), 0.5)
        XCTAssertEqual(LeftoverPhoto.eatenShare(servedKcal: 800, restKcal: 900), 0.25)
        XCTAssertNil(LeftoverPhoto.eatenShare(servedKcal: 0, restKcal: 100))
    }

    func testServedKcalIgnoresTheCurrentShare() {
        let meal = Meal(name: "Teller", kcal: 400, protein: 20, origin: .photo)
        meal.servedShare = 0.5
        XCTAssertEqual(LeftoverPhoto.servedKcal(of: meal), 800)
        meal.servedShare = 0
        XCTAssertEqual(LeftoverPhoto.servedKcal(of: meal), 400)
        XCTAssertEqual(LeftoverPhoto.context["leftover"], "1")
        XCTAssertNotEqual(T("rest6.button"), "rest6.button")
    }
}
