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

    // MARK: Datum auf Geräten mit anderem Kalender

    private func islamic() throws -> Calendar {
        var calendar = Calendar(identifier: .islamicUmmAlQura)
        calendar.timeZone = try XCTUnwrap(TimeZone(identifier: "Asia/Riyadh"))
        calendar.firstWeekday = 7
        return calendar
    }

    /// 17. Dezember 2026, 12 Uhr in Greenwich: überall derselbe Tag.
    private let noon = Date(timeIntervalSince1970: 1_797_508_800)

    func testCalendarForDisplayIsGregorianAndKeepsDevice() throws {
        let device = try islamic()
        let shown = LanguageChoice.calendar(device: device)
        XCTAssertEqual(shown.identifier, .gregorian)
        XCTAssertEqual(shown.timeZone, device.timeZone)
        XCTAssertEqual(shown.firstWeekday, 7)
        var berlin = Calendar(identifier: .gregorian)
        berlin.timeZone = try XCTUnwrap(TimeZone(identifier: "Europe/Berlin"))
        XCTAssertEqual(LanguageChoice.calendar(device: berlin), berlin, "Wo der Kalender stimmt, ändert sich nichts")
    }

    func testDatesAreGregorianInAppLanguage() throws {
        let device = try islamic()
        let style = Date.FormatStyle.dateTime.day().month(.wide).year()
        for (code, month) in [("de", "Dezember"), ("en", "December"), ("fr", "décembre"), ("pl", "grudnia")] {
            let locale = LanguageChoice.locale(code: code, device: Locale(identifier: "ar_SA"))
            let text = noon.text(style, locale: locale, device: device)
            XCTAssertTrue(text.contains(month), text)
            XCTAssertTrue(text.contains("17"), text)
            XCTAssertTrue(text.contains("2026"), text)
        }
        // Auch wenn die Region selbst einen anderen Kalender mitbringt.
        let own = noon.text(style, locale: Locale(identifier: "en_SA@calendar=islamic-umalqura"), device: device)
        XCTAssertTrue(own.contains("December"), own)
    }

    func testReportRangeAndTableAreGregorian() throws {
        let device = try islamic()
        let range = DoctorReport.range(from: noon.addingTimeInterval(-6 * 86_400), to: noon, device: device)
        XCTAssertTrue(range.contains("2026"), range)
        XCTAssertTrue(range.contains("11") && range.contains("17"), range)
        let reading = ReadingValue(date: noon, systolic: 132, diastolic: 84, pulse: 0)
        let csv = Insights.csv([.init(name: "", readings: [reading])], calendar: device)
        XCTAssertTrue(csv.contains("2026-12-17;15:00;132;84"), "Tag gregorianisch, Uhrzeit in der Zeitzone des Geräts: \(csv)")
    }

    // MARK: Begrüßung

    func testWelcomePictureLeavesRoomForText() {
        func picture(_ room: CGFloat, title: CGFloat, rest: CGFloat, isLarge: Bool) -> CGFloat {
            HeroLayout.picture(room: room, title: title, rest: rest, line: 20, isLarge: isLarge)
        }
        XCTAssertEqual(picture(640, title: 98, rest: 121, isLarge: false), HeroLayout.full, "Genug Platz: volle Größe")
        XCTAssertEqual(picture(495, title: 98, rest: 121, isLarge: false), 276, "iPhone SE: kleiner, dafür steht aller Text da")
        XCTAssertEqual(picture(470, title: 180, rest: 900, isLarge: true), 248, "Größte Schrift: Überschrift und Anfang des Textes")
        XCTAssertEqual(picture(300, title: 180, rest: 900, isLarge: true), 0, "Zu wenig Platz: ohne Bild")
    }

    // MARK: Bezahlseite

    /// Kleinere Ziffern machen das Bild wirklich flacher: Auf mittelgroßen iPhones steht der Nutzen so über den Preisen, ohne Rollen.
    func testOfferPictureGetsLowerInSteps() {
        let example = OfferView.example
        let heights: [CGFloat] = [46, 40, 34, 30].map { (size: CGFloat) -> CGFloat in
            CompareLayout([example.previous, example.current], target: example.target, digit: InkMetrics("0", size: size).height,
                          label: 15, unit: 1.1).height
        }
        XCTAssertEqual(heights, heights.sorted(by: >))
        XCTAssertGreaterThan(heights[0] - heights[1], 10)
        XCTAssertGreaterThan(heights[0] - heights[3], 35)
    }

    // MARK: Größte Schrift auf „Heute“

    /// Auf kurzen iPhones werden die Zahlen kleiner, bis beide Werte in den Ausschnitt passen; mit Platz bleiben sie groß.
    @MainActor
    func testLargeNumbersFitTheirRoom() {
        XCTAssertEqual(LargeMeasure.Sizes.fitting(.infinity).number, LargeMeasure.number)
        for room in stride(from: CGFloat(230), through: 400, by: 10) {
            let plan = LargeMeasure.Sizes.fitting(room)
            XCTAssertLessThanOrEqual(plan.height, room)
            XCTAssertGreaterThanOrEqual(plan.number, 72)
        }
        XCTAssertEqual(LargeMeasure.Sizes.fitting(50).number, 72, "Nie kleiner")
    }
}
