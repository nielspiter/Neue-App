import XCTest
import PhotoCore
@testable import Startbahn

/// Neue Gestaltung: kein Code im Foto und Anschluss weg.
@MainActor
final class SchwacheZustaendeTests: XCTestCase {
    private func utc(_ hour: Int, _ minute: Int) -> Date {
        var cal = Calendar(identifier: .gregorian)
        cal.timeZone = TimeZone(secondsFromGMT: 0)!
        return cal.date(from: DateComponents(year: 2026, month: 12, day: 24, hour: hour, minute: minute))!
    }

    override func tearDown() async throws {
        UserDefaults.standard.removeObject(forKey: AppLang.key)
    }

    func testNewLookOnlyInTestBuilds() {
        XCTAssertTrue(LookVariant.isTestBuild(receiptName: nil, debug: true, enabled: true))
        XCTAssertTrue(LookVariant.isTestBuild(receiptName: "sandboxReceipt", debug: false, enabled: true))
        XCTAssertFalse(LookVariant.isTestBuild(receiptName: "receipt", debug: false, enabled: true))
        XCTAssertFalse(LookVariant.isTestBuild(receiptName: "sandboxReceipt", debug: true, enabled: false))
        XCTAssertEqual(LookVariant.shown("bold", testBuild: true), .bold)
        XCTAssertEqual(LookVariant.shown("bold", testBuild: false), .classic)
        XCTAssertEqual(LookVariant.shown("quatsch", testBuild: true), .classic)
    }

    /// Die Hilfe-Seite kommt nur nach einem Foto; ein falscher Code vor der Kamera lässt den Sucher offen.
    func testHelpOnlyAfterAPhoto() {
        XCTAssertTrue(BoardingPassScanView.helps(.bold, problem: .noCode, fromPhoto: true))
        XCTAssertTrue(BoardingPassScanView.helps(.bold, problem: .notPass, fromPhoto: true))
        XCTAssertFalse(BoardingPassScanView.helps(.bold, problem: .notPass, fromPhoto: false))
        XCTAssertFalse(BoardingPassScanView.helps(.bold, problem: nil, fromPhoto: true))
        // Ein Foto, das nicht geladen ist, hieß früher „Kein Code im Foto“.
        XCTAssertFalse(BoardingPassScanView.helps(.bold, problem: .noPhoto, fromPhoto: true))
        XCTAssertNotEqual(T(BoardingPassScanView.Problem.noPhoto.rawValue), BoardingPassScanView.Problem.noPhoto.rawValue)
        XCTAssertFalse(BoardingPassScanView.helps(.classic, problem: .noCode, fromPhoto: true))
    }

    /// Jede Zeile des gezeichneten Strichfelds ist gleich breit und besteht nur aus Ziffern.
    func testStripesAreEven() {
        for row in StripeArt.rows {
            XCTAssertEqual(row.count, 20, row)
            XCTAssertEqual(row.compactMap(\.wholeNumberValue).count, row.count, row)
        }
    }

    func testLateIsCountedOrLeftOut() {
        XCTAssertEqual(LostLink.lateMinutes(arrival: utc(12, 15), departure: utc(10, 5)), 130)
        XCTAssertNil(LostLink.lateMinutes(arrival: utc(10, 5), departure: utc(10, 5)))
        XCTAssertNil(LostLink.lateMinutes(arrival: utc(9, 50), departure: utc(10, 5)))
    }

    func testPictureSpeaksBothTimesInEveryLanguage() {
        let first = Flight(number: "OS111", origin: "VIE", destination: "FRA", scheduledDeparture: utc(10, 0), scheduledArrival: utc(11, 15))
        let next = Flight(number: "LH400", origin: "FRA", destination: "JFK", scheduledDeparture: utc(9, 5), scheduledArrival: utc(18, 0))
        for code in AppLang.codes {
            UserDefaults.standard.set(code, forKey: AppLang.key)
            let link = LostLink(first: first, next: next)
            let spoken: String = link.spoken
            XCTAssertTrue(spoken.contains(130.hoursMinutes), "\(code): \(spoken)")
            XCTAssertTrue(spoken.contains(link.leaves), "\(code): \(spoken)")
            XCTAssertTrue(spoken.contains(link.arrives), "\(code): \(spoken)")
            XCTAssertFalse(spoken.contains("%"), "\(code): \(spoken)")
            XCTAssertNotEqual(T("scan.help.none"), "scan.help.none", code)
        }
    }
}
