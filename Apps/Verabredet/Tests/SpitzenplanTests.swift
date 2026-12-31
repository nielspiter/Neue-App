import XCTest
import PhotoCore
@testable import Verabredet

/// Spitzenplan vom 30.12.2026: je Änderung ein Test.
@MainActor
final class SpitzenplanTests: XCTestCase {
    private func ownPlan(_ service: SampleDatingService, now: Date) throws -> DatePlan {
        var me = MyProfile()
        me.firstName = "Alex"
        me.birthDate = TextLanguage.calendar.date(from: DateComponents(year: 1990, month: 6, day: 15, hour: 12))
        me.intent = .serious
        service.saveProfile(me)
        return try service.propose(what: "Museum", start: now.addingTimeInterval(3 * 86_400), district: "Neubau", plus: false, now: now)
    }

    /// Mit der Region Saudi-Arabien standen islamische Daten neben gregorianischen Tageszahlen.
    func testDatesStayGregorianInSaudiRegion() throws {
        let formatter = Dates.formatter("yyyy", locale: Locale(identifier: "en_SA"))
        XCTAssertEqual(formatter.calendar.identifier, .gregorian)
        let date = try XCTUnwrap(TextLanguage.calendar.date(from: DateComponents(year: 2026, month: 12, day: 30, hour: 12)))
        XCTAssertTrue(formatter.string(from: date).contains("2026"))
    }

    func testDeletedPhotoReturnsToItsPlaceWithItsAdvice() throws {
        var me = MyProfile()
        me.photoFiles = ["a.jpg", "b.jpg", "c.jpg"]
        me.advice = [StoredAdvice(photoFile: "b.jpg", kind: "blurry", advice: "Neu aufnehmen.", because: "Unscharf.")]
        let before = me
        let removed = try XCTUnwrap(me.removePhoto("b.jpg"))
        XCTAssertEqual(me.photoFiles, ["a.jpg", "c.jpg"])
        XCTAssertTrue(me.advice.isEmpty)
        XCTAssertTrue(me.restorePhoto(removed))
        XCTAssertEqual(me, before)
        XCTAssertFalse(me.restorePhoto(removed), "nie doppelt")
    }

    func testDeclineCanBeTakenBackWhileThePlanIsOpen() throws {
        let now = Date()
        let service = SampleDatingService(storeURL: nil, now: now)
        let plan = try ownPlan(service, now: now)
        XCTAssertTrue(service.addSampleApplications(planID: plan.id, now: now))
        let first = try XCTUnwrap(service.incoming(for: plan.id).first)
        service.decline(applicationID: first.id)
        service.undoDecline(applicationID: first.id, now: now)
        XCTAssertEqual(service.incoming(for: plan.id).first { $0.id == first.id }?.status, .pending)

        // Ist der Plan vorbei, bleibt es beim Nein.
        service.decline(applicationID: first.id)
        service.undoDecline(applicationID: first.id, now: plan.start.addingTimeInterval(60))
        XCTAssertEqual(service.incoming(for: plan.id).first { $0.id == first.id }?.status, .declined)
    }

    func testDeletingAllAlsoForgetsUnsentTexts() {
        let nav = AppNav()
        nav.chatDrafts[UUID()] = "Bis Samstag"
        nav.applyDrafts[UUID()] = "Ich bin dabei"
        nav.proposeDraft = "Eislaufen"
        nav.reset()
        XCTAssertTrue(nav.chatDrafts.isEmpty)
        XCTAssertTrue(nav.applyDrafts.isEmpty)
        XCTAssertTrue(nav.proposeDraft.isEmpty)
    }

    /// Kleines iPhone: Was über dem festen Knopf nicht mehr ganz passt, beginnt erst darunter.
    @MainActor
    func testNoBlockIsCutAboveTheFixedButton() {
        let cut = WholeBlocks.tops([400, 60, 60, 80], viewport: 500)
        XCTAssertEqual(cut.tops, [0, 400, 500, 560])
        XCTAssertEqual(cut.total, 640)
        XCTAssertEqual(WholeBlocks.tops([300, 200], viewport: 500).tops, [0, 300], "Passt genau")
        XCTAssertEqual(WholeBlocks.tops([300, 900], viewport: 500).tops, [0, 300], "Höher als der Ausschnitt")
        XCTAssertEqual(WholeBlocks.tops([300, 400], viewport: .infinity).tops, [0, 300])
    }
}
