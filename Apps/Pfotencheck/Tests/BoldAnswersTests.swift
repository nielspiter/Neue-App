import CoreGraphics
import PhotoCore
import XCTest
@testable import Pfotencheck

/// Neue Gestaltung: kein Tier erkannt; schon gefressen und nicht auf der Gift-Liste.
@MainActor
final class BoldAnswersTests: XCTestCase {
    func testUrgentAnswersReplaceTheTitle() {
        XCTAssertTrue(NoAnimalPage.isUrgent(.emergency))
        XCTAssertTrue(NoAnimalPage.isUrgent(.today))
        for level in [Urgency.watch, .noted, .unsure, .soon] { XCTAssertFalse(NoAnimalPage.isUrgent(level), level.rawValue) }
    }

    func testPictureGivesWayOnSmallPhones() {
        let small: CGFloat = NoAnimalPage.pictureHeight(page: CGSize(width: 375, height: 565), isLarge: false)
        XCTAssertEqual(small, 100)
        let air: CGFloat = NoAnimalPage.pictureHeight(page: CGSize(width: 420, height: 745), isLarge: false)
        XCTAssertEqual(air, 280)
        XCTAssertLessThanOrEqual(NoAnimalPage.pictureHeight(page: CGSize(width: 440, height: 1_200), isLarge: false), 440 * 0.74)
    }

    /// Dass der Versuch nicht zählt, steht auch neben einem eigenen Hinweis zum Foto.
    func testUncountedAttemptIsAlwaysMentioned() {
        XCTAssertEqual(NoAnimalPage.text(hint: ""), T("result.none.body"))
        XCTAssertTrue(NoAnimalPage.text(hint: "Zu dunkel").hasSuffix(T("result.poor.free")))
    }

    func testThreePhotoTipsForEverySpot() {
        for area in BodyArea.allCases {
            let tips: [String] = AppRecipe.photoTips(area: area, species: .bird)
            XCTAssertEqual(tips.count, 3)
            XCTAssertFalse(tips.contains { $0.hasPrefix("scan.tip") }, area.rawValue)
        }
    }

    /// Ein Gift von der Liste, eine Antwort zum Foto oder „noch nicht gefressen“ behalten ihre Seite.
    func testCallPageOnlyForOpenCases() {
        func isOpen(_ typed: String, ate: Bool = true, photo: Bool = false) -> Bool {
            FoodCheckView.isOpenCase(typed: typed, ateAlready: ate, hasPhotoAnswer: photo, species: .dog)
        }
        XCTAssertTrue(isOpen("Maiswaffeln"))
        XCTAssertFalse(isOpen("Schokolade"))
        XCTAssertFalse(isOpen("Maiswaffeln", ate: false))
        XCTAssertFalse(isOpen("Maiswaffeln", photo: true))
        XCTAssertFalse(isOpen(""))
    }

    func testPhoneNoteNamesOnlyWhatIsKnown() {
        let pet = Pet(name: "Bello", species: .dog, ageGroup: .adult)
        XCTAssertEqual(FoodCallPage.who(pet, species: .dog), "Bello, " + pet.kind)
        pet.weightKg = 24
        XCTAssertTrue(FoodCallPage.who(pet, species: .dog).hasSuffix("24 kg"))
        XCTAssertEqual(FoodCallPage.who(nil, species: .cat), T("species.cat"))
    }
}
