import XCTest
@testable import Restitu

/// Freigabetest (SOLL.md 14): Testfälle Flug/Bahn/Bus mit bekanntem Ergebnis nach den Gesetzessätzen.
final class RulesTests: XCTestCase {
    private func flight(_ km: Double, _ delay: Int, dep: Bool = true, arr: Bool = true, carrier: Bool = true,
                        _ d: Disruption = .delay, notice: Int? = nil, cause: Cause = .airlineFault) -> Assessment {
        FlightRules.assess(FlightCase(distanceKm: km, departsInScope: dep, arrivesInScope: arr, carrierInScope: carrier,
                                      disruption: d, arrivalDelayMinutes: delay, noticeDays: notice, cause: cause))
    }

    // MARK: Flug – Entfernung und Stufen

    func testDistanceFrankfurtLisbon() {
        let km = Airports.distanceKm(Airports.find("FRA")!, Airports.find("LIS")!)
        XCTAssertEqual(km, 1880, accuracy: 25)
    }

    func testDistanceSymmetricAndZero() {
        let a = Airports.find("MUC")!, b = Airports.find("ATH")!
        XCTAssertEqual(Airports.distanceKm(a, b), Airports.distanceKm(b, a), accuracy: 0.001)
        XCTAssertEqual(Airports.distanceKm(a, a), 0, accuracy: 0.001)
    }

    func testFindIsCaseInsensitive() { XCTAssertEqual(Airports.find(" fra ")?.code, "FRA") }

    func testBands() {
        XCTAssertEqual(FlightRules.band(distanceKm: 1500, bothInScope: true), 250)
        XCTAssertEqual(FlightRules.band(distanceKm: 1501, bothInScope: true), 400)
        XCTAssertEqual(FlightRules.band(distanceKm: 3501, bothInScope: true), 400)   // innerhalb der EU nie 600
        XCTAssertEqual(FlightRules.band(distanceKm: 3500, bothInScope: false), 400)
        XCTAssertEqual(FlightRules.band(distanceKm: 3501, bothInScope: false), 600)
    }

    func testExampleLH1172() {
        let r = flight(1880, 220)
        XCTAssertEqual(r.verdict, .likely); XCTAssertEqual(r.low, 400); XCTAssertEqual(r.certainty, .high)
        XCTAssertEqual(r.sourceKey, "src.eu261")
    }

    func testShortHaulDelay() { XCTAssertEqual(flight(600, 185).low, 250) }
    func testJustUnder3Hours() { XCTAssertEqual(flight(600, 179).verdict, .unlikely) }
    func testExactly3Hours() { XCTAssertEqual(flight(600, 180).verdict, .likely) }

    func testLongHaulHalfUnder4h() {
        let r = flight(6200, 200, arr: false)
        XCTAssertEqual(r.low, 300); XCTAssertTrue(r.reasonKeys.contains("why.flight.longhaulHalf"))
    }

    func testLongHaulFullFrom4h() { XCTAssertEqual(flight(6200, 240, arr: false).low, 600) }

    func testInboundNonEUCarrierNotCovered() {
        let r = flight(6200, 300, dep: false, arr: true, carrier: false)
        XCTAssertEqual(r.verdict, .unlikely); XCTAssertEqual(r.reasonKeys, ["why.flight.outOfScope"])
        XCTAssertFalse(r.reasonKeys.contains("why.flight.scope"), "kein „fällt unter das EU-Recht“ außerhalb des Geltungsbereichs")
        XCTAssertEqual(ReasonKind.of("why.flight.outOfScope"), .limit)
    }

    func testInboundEUCarrierCovered() { XCTAssertEqual(flight(6200, 300, dep: false, arr: true, carrier: true).low, 600) }

    func testOutboundNonEUCarrierCovered() { XCTAssertEqual(flight(2400, 300, arr: false, carrier: false).low, 400) }

    func testCancellationWith14DaysNotice() { XCTAssertEqual(flight(900, 0, .cancellation, notice: 14).verdict, .unlikely) }

    func testCancellationShortNotice() {
        let r = flight(900, 0, .cancellation, notice: 3)
        XCTAssertEqual(r.verdict, .likely); XCTAssertEqual(r.low, 250); XCTAssertEqual(r.certainty, .high)
    }

    func testCancellationUnknownNoticeIsMedium() { XCTAssertEqual(flight(900, 0, .cancellation).certainty, .medium) }

    func testDeniedBoardingUnknownCause() {
        let r = flight(2000, 0, .deniedBoarding, cause: .unknown)
        XCTAssertEqual(r.verdict, .likely); XCTAssertEqual(r.low, 400); XCTAssertEqual(r.certainty, .high)
    }

    func testUnknownCauseIsMedium() {
        let r = flight(1880, 220, cause: .unknown)
        XCTAssertEqual(r.verdict, .likely); XCTAssertEqual(r.certainty, .medium)
    }

    func testExtraordinaryGivesRangeNotPromise() {
        let r = flight(1880, 220, cause: .extraordinary)
        XCTAssertEqual(r.verdict, .uncertain); XCTAssertEqual(r.low, 0); XCTAssertEqual(r.high, 400)
        XCTAssertFalse(r.isFixed)
    }

    // MARK: Bahn

    func testRailExampleICE597() {
        let r = RailRules.assess(RailCase(ticketPrice: 89.90, arrivalDelayMinutes: 74))
        XCTAssertEqual(r.low, 22.48, accuracy: 0.001); XCTAssertEqual(r.verdict, .likely)
    }

    func testRail59Minutes() { XCTAssertEqual(RailRules.assess(RailCase(ticketPrice: 50, arrivalDelayMinutes: 59)).verdict, .unlikely) }
    func testRail60Minutes() { XCTAssertEqual(RailRules.assess(RailCase(ticketPrice: 50, arrivalDelayMinutes: 60)).low, 12.5) }
    func testRail119Minutes() { XCTAssertEqual(RailRules.assess(RailCase(ticketPrice: 50, arrivalDelayMinutes: 119)).low, 12.5) }
    func testRail120Minutes() { XCTAssertEqual(RailRules.assess(RailCase(ticketPrice: 50, arrivalDelayMinutes: 120)).low, 25) }

    func testRailBelowFourEuro() {
        let r = RailRules.assess(RailCase(ticketPrice: 15, arrivalDelayMinutes: 70))   // 3,75 €
        XCTAssertEqual(r.verdict, .unlikely); XCTAssertTrue(r.reasonKeys.contains("why.rail.min4"))
    }

    func testRailExactlyFourEuro() { XCTAssertEqual(RailRules.assess(RailCase(ticketPrice: 16, arrivalDelayMinutes: 70)).low, 4) }

    func testRailForceMajeure() {
        let r = RailRules.assess(RailCase(ticketPrice: 80, arrivalDelayMinutes: 130, forceMajeure: true))
        XCTAssertEqual(r.verdict, .uncertain); XCTAssertEqual(r.high, 40)
    }

    // MARK: Fernbus

    func testBusShortRoute() {
        XCTAssertEqual(BusRules.assess(BusCase(ticketPrice: 40, distanceKm: 200, departureDelayMinutes: 200,
                                               cancelled: false, choiceOffered: false)).verdict, .unlikely)
    }

    func testBusDelay121NoChoice() {
        XCTAssertEqual(BusRules.assess(BusCase(ticketPrice: 39.99, distanceKm: 600, departureDelayMinutes: 121,
                                               cancelled: false, choiceOffered: false)).low, 20.0, accuracy: 0.001)
    }

    func testBusDelay120NotEnough() {
        XCTAssertEqual(BusRules.assess(BusCase(ticketPrice: 40, distanceKm: 600, departureDelayMinutes: 120,
                                               cancelled: false, choiceOffered: false)).verdict, .unlikely)
    }

    func testBusChoiceOffered() {
        XCTAssertEqual(BusRules.assess(BusCase(ticketPrice: 40, distanceKm: 600, departureDelayMinutes: 0,
                                               cancelled: true, choiceOffered: true)).verdict, .unlikely)
    }

    // MARK: Fristen und Provision

    private var cal: Calendar { var c = Calendar(identifier: .gregorian); c.timeZone = TimeZone(identifier: "Europe/Berlin")!; return c }
    private func day(_ y: Int, _ m: Int, _ d: Int) -> Date { cal.date(from: DateComponents(year: y, month: m, day: d))! }

    func testFirstDeadlineExample() {
        XCTAssertEqual(Deadlines.firstDeadline(sent: day(2026, 11, 14), calendar: cal), day(2026, 12, 14))
    }

    func testSecondDeadline() {
        XCTAssertEqual(Deadlines.secondDeadline(reminded: day(2026, 12, 15), calendar: cal), day(2026, 12, 29))
    }

    func testLimitation() {
        XCTAssertEqual(Deadlines.limitation(travel: day(2026, 11, 8), calendar: cal), day(2029, 12, 31))
    }

    func testDaysLeft() {
        XCTAssertEqual(Deadlines.daysLeft(until: day(2026, 12, 14), now: day(2026, 12, 10), calendar: cal), 4)
        XCTAssertEqual(Deadlines.daysLeft(until: day(2026, 12, 14), now: day(2026, 12, 14), calendar: cal), 0)
        XCTAssertEqual(Deadlines.daysLeft(until: day(2026, 12, 14), now: day(2026, 12, 15), calendar: cal), -1)
    }

    func testCommissionExample() { XCTAssertEqual(Commission.saved(on: 422.48), 126.74, accuracy: 0.001) }

    func testRoundCents() {
        XCTAssertEqual(roundCents(22.475), 22.48, accuracy: 0.0001)
        XCTAssertEqual(roundCents(12.5), 12.5, accuracy: 0.0001)
    }
}
