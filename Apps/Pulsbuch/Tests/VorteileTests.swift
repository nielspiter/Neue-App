import XCTest
@testable import Pulsbuch

/// Vertipper abfangen, Stand der Apple-Health-Übernahme, Angebot nach dem ersten Bericht.
@MainActor
final class VorteileTests: XCTestCase {
    func testTyposAreAskedAbout() {
        // 80 zu 120: oberer Wert unter dem unteren.
        XCTAssertEqual(Insights.check(systolic: 80, diastolic: 120, pulse: nil), .implausible)
        // 1200 zu 80: Die vierte Ziffer läuft in das untere Feld, dort steht dann „080“.
        XCTAssertTrue(EntryView.startsWithZero(["120", "080", ""]))
        XCTAssertFalse(EntryView.startsWithZero(["120", "80", "70"]))
        XCTAssertFalse(EntryView.startsWithZero(["200", "100", ""]))
    }

    func testHealthSummaryCountsOnlyImportedReadingsOfMainPerson() {
        let early = Date(timeIntervalSince1970: 1_700_000_000)
        let late = early.addingTimeInterval(40 * 86_400)
        let readings = [
            Reading(date: late, systolic: 130, diastolic: 80, pulse: 0, healthID: "b"),
            Reading(date: early, systolic: 128, diastolic: 82, pulse: 0, healthID: "a"),
            Reading(date: late.addingTimeInterval(60), systolic: 125, diastolic: 79, pulse: 0),
            Reading(date: late.addingTimeInterval(120), systolic: 126, diastolic: 78, pulse: 0, person: "x", healthID: "c")
        ]
        let summary = HealthImportSummary(readings)
        XCTAssertEqual(summary?.count, 2)
        XCTAssertEqual(summary?.first, readings[1].wallDate)
        XCTAssertEqual(summary?.last, readings[0].wallDate)
        XCTAssertNil(HealthImportSummary([readings[2]]))
    }

    func testOfferOnlyOnceAfterTheFirstReport() {
        XCTAssertTrue(ReportView.offersAfterReport(hasAccess: false, wasOffered: false, isQuiet: false))
        XCTAssertFalse(ReportView.offersAfterReport(hasAccess: true, wasOffered: false, isQuiet: false))
        XCTAssertFalse(ReportView.offersAfterReport(hasAccess: false, wasOffered: true, isQuiet: false))
        XCTAssertFalse(ReportView.offersAfterReport(hasAccess: false, wasOffered: false, isQuiet: true))
    }
}
