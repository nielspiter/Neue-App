import XCTest
@testable import GainPlate

/// GP-0298 (Rückmeldung Niels 9.12., Teil 1): Kopf auf „Heute“ mit Wortmarke und Kalender-Symbol, Wochenleiste zuerst.
/// Das Symbol klappt Woche ↔ Monat; das Jahr (abschaltbar) erreicht man über die Überschrift des Monats.
final class Z2Gp0298TodayHeadTests: XCTestCase {

    private func defaults() -> UserDefaults {
        let suite = "gp298-\(UUID().uuidString)"
        let d = UserDefaults(suiteName: suite)!
        d.removePersistentDomain(forName: suite)
        return d
    }

    func testSymbolTogglesWeekAndMonthOnly() {
        XCTAssertEqual(Z2CalendarZoom.toggled(.week), .month)
        XCTAssertEqual(Z2CalendarZoom.toggled(.month), .week)
        XCTAssertEqual(Z2CalendarZoom.toggled(.year), .week, "vom Jahr wieder zu")
    }

    func testHeaderTapOpensYearOnlyWhenSwitchedOn() {
        XCTAssertEqual(Z2CalendarZoom.headerTapped(.month, yearOn: true), .year)
        XCTAssertEqual(Z2CalendarZoom.headerTapped(.month, yearOn: false), .month)
        XCTAssertEqual(Z2CalendarZoom.headerTapped(.year, yearOn: true), .month)
        XCTAssertEqual(Z2CalendarZoom.headerTapped(.week, yearOn: true), .week)
    }

    func testYearSwitchDefaultsOnAndCanBeTurnedOff() {
        let d = defaults()
        XCTAssertFalse(Z2CalendarZoom.yearOn(defaults: d), "ab Werk aus")
        d.set(true, forKey: Z2CalendarZoom.yearKey)
        XCTAssertTrue(Z2CalendarZoom.yearOn(defaults: d))
    }

    /// GP-0346 (Paket 1): eine Kopfzeile; die eigene Datumszeile unter der Wochenleiste entfällt.
    /// GP-0355 (Video 10.12., B3): Reihenfolge Datum, Kalender-Symbol (beide links), Zeichen und Name ganz rechts.
    func testTopBarHasTitleLeftAndMarkRight() throws {
        let app = URL(fileURLWithPath: #filePath).deletingLastPathComponent().deletingLastPathComponent()
        let today = try String(contentsOf: app.appendingPathComponent("Sources/Views/NewTodayView.swift"), encoding: .utf8)
        let start = try XCTUnwrap(today.range(of: "private var topBar: some View {"))
        let end = try XCTUnwrap(today.range(of: "private var calendarToggle: some View {", range: start.upperBound..<today.endIndex))
        let bar = String(today[start.upperBound..<end.lowerBound])
        let title = try XCTUnwrap(bar.range(of: "dateTitle"))
        let toggle = try XCTUnwrap(bar.range(of: "if calendarOn { calendarToggle }"))
        let trailing = try XCTUnwrap(bar.range(of: "} trailing: {"), "Z2TwoPart setzt den Platzhalter zwischen die Teile")
        let mark = try XCTUnwrap(bar.range(of: "Z2HeaderMark()"))
        XCTAssertLessThan(title.lowerBound, toggle.lowerBound, "Datum ganz links, dann Kalender")
        XCTAssertLessThan(toggle.lowerBound, trailing.lowerBound, "Kalender links neben dem Datum")
        XCTAssertLessThan(trailing.lowerBound, mark.lowerBound, "Zeichen ganz rechts")
        XCTAssertTrue(bar.contains("if !typeSize.isAccessibilitySize, typeSize <= .large {"), "ab großer Schrift ohne Zeichen")
        XCTAssertTrue(bar.contains(".accessibilityHidden(true)"), "Zeichen ist Schmuck")
        // Der Platzhalter steht in `Z2TwoPart` zwischen den beiden Teilen.
        let layout = try String(contentsOf: app.appendingPathComponent("Sources/Z2XxlLayout.swift"), encoding: .utf8)
        XCTAssertTrue(layout.contains("leading()\n                Spacer(minLength: minGap)\n                trailing()"))
        XCTAssertFalse(today.contains("private var dayLine: some View"), "keine eigene Datumszeile mehr")
        XCTAssertTrue(today.contains(".accessibilityAddTraits(.isHeader)"))
    }

    func testTextsExist() {
        for key in ["gp298.calendar.hint", "gp298.dayLine.today", "gp298.header.hint"] {
            XCTAssertNotEqual(T(key), key, key)
        }
    }
}
