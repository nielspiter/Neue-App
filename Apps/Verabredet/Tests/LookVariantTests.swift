import XCTest
import PhotoCore
@testable import Verabredet

/// Neue Gestaltung (`LookVariant.bold`): der Schalter, „Noch nicht bestätigt“ und das abgesagte Treffen.
final class LookVariantTests: XCTestCase {
    func testNewLookOnlyInTestBuilds() {
        XCTAssertTrue(LookVariant.isTestBuild(receiptName: "sandboxReceipt", debug: false, enabled: true))
        XCTAssertFalse(LookVariant.isTestBuild(receiptName: "receipt", debug: false, enabled: true), "App Store")
        XCTAssertFalse(LookVariant.isTestBuild(receiptName: "sandboxReceipt", debug: false, enabled: false), "zweite Sperre")
        XCTAssertEqual(LookVariant.shown("bold", testBuild: true), .bold)
        XCTAssertEqual(LookVariant.shown("bold", testBuild: false), .classic)
        XCTAssertEqual(LookVariant.shown("quatsch", testBuild: true), .classic)
    }

    // MARK: Nicht bestätigt

    private func output(usable: Bool = true, matches: [String] = ["same_person"], filter: Bool = false, light: Bool = true,
                        tip: String = "", note: String = "") -> CheckOutput {
        let compared = matches.enumerated().map { CheckOutput.Compared(photo: $0.offset + 1, match: $0.element, reason: "Grund \($0.offset + 1)") }
        return CheckOutput(mode: "verify", usable: usable,
                           verification: .init(status: "not_confirmed", confidence: .low, compared: compared, strongFilter: filter,
                                               lightOk: light, retakeTip: tip),
                           photoAdvice: [], note: note)
    }

    func testTheCauseComesFromTheResult() {
        XCTAssertEqual(NotConfirmed.cause(of: output(filter: true, light: false)), .filter)
        XCTAssertEqual(NotConfirmed.cause(of: output(light: false)), .light)
        XCTAssertEqual(NotConfirmed.cause(of: output(matches: ["same_person", "different_person"])), .different([2]))
        XCTAssertEqual(NotConfirmed.cause(of: output(matches: ["not_compared"])), .unclear)
        for cause in [NotConfirmed.Cause.unusable("x"), .filter, .light, .different([1]), .unclear] {
            XCTAssertEqual(Set(NotConfirmed.steps(cause)), ["verify.tip1", "verify.tip2", "verify.tip3"])
        }
    }

    /// Der Hinweis der Foto-KI (z. B. „erst ab 18“) steht immer da: als Ursache oder darunter, nie doppelt.
    func testTheNoteIsNeverLost() {
        let adult = output(usable: false, filter: true, note: "Erst ab 18.")
        XCTAssertEqual(NotConfirmed.cause(of: adult), .unusable("Erst ab 18."))
        XCTAssertFalse(NotConfirmed.remarks(of: adult, unsent: []).contains("Erst ab 18."))
        let dark = output(light: false, tip: "Näher ran.", note: "Es war dunkel.")
        let remarks = NotConfirmed.remarks(of: dark, unsent: [4])
        XCTAssertTrue(remarks.contains("Es war dunkel.") && remarks.contains("Näher ran."))
        XCTAssertTrue(remarks.contains(T("verified.uncompared", "4")))
        XCTAssertFalse(remarks.contains { $0.contains("Grund 1") }, "passende Fotos brauchen keine Begründung")
    }

    func testAPhotoWithoutAnAnswerIsUnclear() {
        let result = output(matches: ["same_person", "different_person"])
        XCTAssertEqual(NotConfirmed.match(photo: 1, in: result), .same)
        XCTAssertEqual(NotConfirmed.match(photo: 2, in: result), .different)
        XCTAssertEqual(NotConfirmed.match(photo: 3, in: result), .unclear)
    }

    // MARK: Abgesagt

    func testTheCancelledMeetingSaysSoFirst() throws {
        XCTAssertEqual(MeetingText.cancelledTitle(name: "Mara"), T("meeting.off.title", "Mara"))
        XCTAssertEqual(MeetingText.cancelledTitle(name: nil), T("meeting.off.title.short"))
        var calendar = Calendar(identifier: .gregorian)
        calendar.timeZone = try XCTUnwrap(TimeZone(identifier: "Europe/Vienna"))
        let start = try XCTUnwrap(calendar.date(from: DateComponents(year: 2027, month: 1, day: 30, hour: 11)))
        let meeting = Meeting(id: UUID(), planID: UUID(), partnerID: SampleContent.mara, start: start, status: .cancelled, cancelledAt: start,
                              extensionByMe: false, extensionByPartner: false, messages: [])
        let now = start.addingTimeInterval(-2 * 86_400)
        XCTAssertFalse(ChatRule.isOpen(meeting, now: now))
        let was = MeetingText.was(meeting, what: "Flohmarkt, danach Melange", now: now, calendar: calendar)
        XCTAssertTrue(was.contains("11:00") && was.hasSuffix(", Flohmarkt"), was)
        XCTAssertFalse(MeetingText.was(meeting, what: nil, now: now, calendar: calendar).contains(","))
        XCTAssertEqual(Companion.cancelText(meeting: meeting, plan: nil, partner: nil), T("share.cancelled.short", start.at(.current).shortDayTime))
    }
}

/// Neue Woche: welcher Plan auf der Bühne steht, die Überschrift, die Zeile darunter und die Plätze in den zehn Ortsbildern.
@MainActor
final class WeekStageTests: XCTestCase {
    private func plan(_ owner: UUID, hours: Double, from now: Date) -> DatePlan {
        DatePlan(id: UUID(), ownerID: owner, what: "Lesung", start: now.addingTimeInterval(hours * 3_600), cityID: "wien", district: "Neubau",
                 durationMinutes: 120, createdAt: now, status: .open)
    }

    func testTheNextPlanWithASeatIsTheLead() {
        let now = Date()
        let taken = plan(SampleContent.mara, hours: 1, from: now)
        let free = plan(SampleContent.jonas, hours: 5, from: now)
        let mine = plan(SampleDatingService.myID, hours: 2, from: now)
        var states: [UUID: PlanState] = [taken.id: .withdrawn, free.id: .free, mine.id: .applied]
        let state: (DatePlan) -> PlanState = { states[$0.id] ?? .closed }
        XCTAssertEqual(WeekLead.pick(others: [taken, free], own: [mine], state: state)?.id, free.id)
        XCTAssertEqual(WeekLead.pick(others: [taken], own: [mine], state: state)?.id, mine.id)
        XCTAssertEqual(WeekLead.pick(others: [taken], own: [], state: state)?.id, taken.id)
        XCTAssertNil(WeekLead.pick(others: [], own: [], state: state))
        states[mine.id] = .agreed
        XCTAssertEqual(WeekLead.pick(others: [taken, free], own: [mine], state: { states[$0.id] ?? .closed })?.id, mine.id, "zugesagt und früher")
    }

    func testTheHeadlineFollowsTheState() {
        let when = "Heute 19:30"
        XCTAssertEqual(WeekLead.headline(state: .free, mine: false, when: when, partner: "Jonas"), T("week.now.free", when))
        XCTAssertEqual(WeekLead.headline(state: .applied, mine: false, when: when, partner: "Jonas"), T("week.now.applied", when))
        XCTAssertEqual(WeekLead.headline(state: .agreed, mine: false, when: when, partner: "Mara"), T("week.now.agreed", when, "Mara"))
        XCTAssertEqual(WeekLead.headline(state: .agreed, mine: true, when: when, partner: "Nina"), T("week.now.agreed", when, "Nina"))
        XCTAssertEqual(WeekLead.headline(state: .applied, mine: true, when: when, partner: nil), T("week.now.mine", when))
        XCTAssertEqual(WeekLead.headline(state: .closed, mine: false, when: when, partner: "Jonas"), T("week.now.closed"))
    }

    func testTheLineNamesTheLastDay() throws {
        var calendar = Calendar(identifier: .gregorian)
        calendar.timeZone = try XCTUnwrap(TimeZone(identifier: "Europe/Vienna"))
        let now = try XCTUnwrap(calendar.date(from: DateComponents(year: 2027, month: 1, day: 28, hour: 9)))
        let sunday = now.addingTimeInterval(3 * 86_400)
        let later = now.addingTimeInterval(9 * 86_400)
        XCTAssertEqual(WeekLead.more(5, last: sunday, now: now, calendar: calendar, language: "de"), P("week.more.day", 5, sunday.at(calendar).weekdayLong))
        XCTAssertEqual(WeekLead.more(5, last: sunday, now: now, calendar: calendar, language: "pl"), P("week.more.date", 5, sunday.at(calendar).dayMonth))
        XCTAssertEqual(WeekLead.more(1, last: later, now: now, calendar: calendar, language: "de"), P("week.more.date", 1, later.at(calendar).dayMonth))
        XCTAssertEqual(WeekLead.more(2, last: now.addingTimeInterval(3_600), now: now, calendar: calendar), P("week.more.today", 2))
    }

    /// Aus der Liste geöffnet, führt „Zurück“ in die Liste; von einem anderen Reiter nicht.
    func testAPlanOpenedFromTheListReturnsThere() {
        let nav = AppNav()
        let id = UUID()
        nav.weekPath = [.all]
        XCTAssertFalse(nav.showsPlan)
        nav.open(planID: id)
        XCTAssertEqual(nav.weekPath, [.all, .plan(id)])
        XCTAssertTrue(nav.showsPlan)
        nav.tab = .mine
        nav.open(planID: id)
        XCTAssertEqual(nav.weekPath, [.plan(id)])
    }

    /// Kleines iPhone: Die Überschrift hält Abstand zur Uhr, und das Ortsbild wird dadurch nicht kleiner (darunter sind es 9 Punkt weniger).
    func testTheClearanceDoesNotShrinkThePicture() {
        let extra: CGFloat = PlaceStage.clearance(roomy: false) - PlaceStage.clearance(roomy: true)
        XCTAssertGreaterThanOrEqual(extra, 8)
        for motif in PlaceMotif.allCases {
            let before = PlaceStage.height(motif, width: 375, viewport: 618, head: 115, below: 250)
            let after = PlaceStage.height(motif, width: 375, viewport: 618, head: 115 + extra, below: 241)
            let old = PlaceStage.placed(motif, in: CGSize(width: 375, height: before), head: 115)
            let new = PlaceStage.placed(motif, in: CGSize(width: 375, height: after), head: 115 + extra)
            XCTAssertGreaterThanOrEqual(new.width, old.width - 0.01, "\(motif)")
        }
    }

    /// Auf jedem iPhone: Das Bild lässt links, rechts und unten keine Lücke, beide Kreise stehen ganz im Bild, unter der Überschrift und
    /// ohne sich zu berühren.
    func testBothSeatsFitInEveryPicture() {
        let phones: [(width: CGFloat, viewport: CGFloat, head: CGFloat, below: CGFloat)] = [
            (375, 610, 115, 232), (375, 610, 150, 300), (375, 721, 150, 291), (393, 761, 170, 291), (420, 821, 172, 291), (440, 865, 214, 330)
        ]
        for phone in phones {
            for motif in PlaceMotif.allCases {
                let name = "\(motif) \(phone)"
                let height = PlaceStage.height(motif, width: phone.width, viewport: phone.viewport, head: phone.head, below: phone.below)
                let frame = CGSize(width: phone.width, height: height)
                let place = PlaceStage.placed(motif, in: frame, head: phone.head)
                XCTAssertLessThanOrEqual(place.minX, 0.01, name)
                XCTAssertGreaterThanOrEqual(place.maxX, frame.width - 0.01, name)
                XCTAssertGreaterThanOrEqual(place.maxY, frame.height - 0.01, name)
                let seats = PlaceStage.seats(motif, placed: place)
                let radius: CGFloat = seats.circle / 2 + 4
                XCTAssertGreaterThanOrEqual(seats.circle, 55, name)
                XCTAssertGreaterThanOrEqual(seats.right.x - seats.left.x, 2 * radius - 4, name)
                for seat in [seats.left, seats.right] {
                    XCTAssertGreaterThanOrEqual(seat.x - radius, 0, name)
                    XCTAssertLessThanOrEqual(seat.x + radius, frame.width, name)
                    XCTAssertGreaterThanOrEqual(seat.y - radius, phone.head, name)
                    XCTAssertLessThanOrEqual(seat.y + radius, frame.height, name)
                }
            }
        }
    }
}
