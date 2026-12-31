import PhotoCore
import XCTest
@testable import SchlafTagebuch

/// Neue Gestaltung: gestellt ohne Sicherung und noch keine Nacht.
@MainActor
final class SchwacheZustaendeTests: XCTestCase {
    /// Fläche ohne Statusleiste und Menü: iPhone SE, 16, Air, Pro Max.
    private let screens = [CGSize(width: 375, height: 597), CGSize(width: 393, height: 708), CGSize(width: 420, height: 760),
                           CGSize(width: 440, height: 810)]

    // MARK: Gestellt ohne Sicherung

    /// Während iOS neu gefragt wird, bleibt die Seite stehen; eine Antwort gilt sofort.
    func testThePageHoldsWhileIOSIsAskedAgain() {
        let when = Date(timeIntervalSince1970: 1_800_000_060)
        XCTAssertFalse(OpenOnly.holds(AlarmEngine.Safety(), before: false), "Vor der ersten Antwort keine Warnung")
        XCTAssertTrue(OpenOnly.holds(AlarmEngine.Safety(checked: true), before: false))
        XCTAssertTrue(OpenOnly.holds(AlarmEngine.Safety(), before: true))
        XCTAssertFalse(OpenOnly.holds(AlarmEngine.Safety(checked: true, system: when), before: true))
        XCTAssertFalse(OpenOnly.holds(AlarmEngine.Safety(checked: true, notification: when), before: true))
    }

    func testTheButtonLeadsWhereItHelps() {
        XCTAssertEqual(BackupWay.way(.open), .ask, "Noch nie gefragt: fragen, nicht in die Einstellungen")
        XCTAssertEqual(BackupWay.way(.missing), .settings)
        XCTAssertEqual(BackupWay.way(.system), .facts)
        XCTAssertEqual(BackupWay.way(.notification), .facts)
        XCTAssertEqual(BackupWay.title(.ask), T("facts.allow"))
        XCTAssertEqual(BackupWay.title(.settings), T("facts.settings"))
        XCTAssertEqual(BackupWay.keep(.settings), T("only.keep"))
        XCTAssertEqual(BackupWay.keep(.facts), T("night.keep"), "Kein „bis dahin“, wenn der Knopf nichts ändern kann")
    }

    func testBothSunsFitBetweenTextAndCaptions() {
        for size in screens {
            for text in [CGFloat(190), 260, 330] {
                for ground in [CGFloat(200), 230, 420] {
                    let plan = OpenOnly.make(size: size, text: text, ground: ground, isBig: false)
                    XCTAssertGreaterThanOrEqual(plan.radius, 39.9)
                    XCTAssertGreaterThanOrEqual(plan.horizon - 2 * plan.radius, text + 15.9, "Unter der Warnung")
                    XCTAssertGreaterThanOrEqual(OpenOnly.centers[0] * size.width - plan.radius, Metrics.side, "Im Seitenrand")
                }
            }
        }
        let air = OpenOnly.make(size: screens[2], text: 245, ground: 224, isBig: false)
        XCTAssertEqual(air.horizon + air.hill + 224 + OpenOnly.bottom, 760, accuracy: 0.01, "Alles im ersten Bild")
        XCTAssertEqual(air.radius, 63, accuracy: 1)
    }

    func testTheMissingBackupIsNotSaidTwice() async {
        let backup = AlarmBackup(schedule: { _, _ in AlarmEngine.Safety() }, cancel: {})
        let engine = AlarmEngine(backup: backup)
        engine.set(alarm: Date.now.addingTimeInterval(48 * 3600), windowMinutes: 0)
        await engine.planningDone()
        defer { engine.stop() }
        XCTAssertTrue(AlarmWarnings.texts(engine, isShot: true).contains(T("night.safety.none")))
        XCTAssertFalse(AlarmWarnings.texts(engine, isShot: true, withSafety: false).contains(T("night.safety.none")))
    }

    // MARK: Noch keine Nacht

    private func moment(_ hour: Int) throws -> (Date, Calendar) {
        var calendar = Calendar(identifier: .gregorian)
        calendar.timeZone = try XCTUnwrap(TimeZone(identifier: "Europe/Berlin"))
        let parts = DateComponents(year: 2026, month: 12, day: 18, hour: hour)
        return (try XCTUnwrap(calendar.date(from: parts)), calendar)
    }

    func testTheFirstSunIsTheNextMorning() throws {
        let (day, calendar) = try moment(9), (late, _) = try moment(1)
        let morning = FirstWeek.make(hasNights: false, now: day, calendar: calendar)
        XCTAssertEqual(morning.title, T("first.title"))
        XCTAssertEqual(morning.days.map { calendar.component(.day, from: $0) }, [19, 20, 21, 22, 23, 24, 25])
        let night = FirstWeek.make(hasNights: false, now: late, calendar: calendar)
        XCTAssertEqual(night.title, T("first.title.late"), "Um 1 Uhr ist „morgen früh“ falsch")
        XCTAssertEqual(night.days.first.map { calendar.component(.day, from: $0) }, 18)
        XCTAssertNotEqual(night.steps, morning.steps)
    }

    /// Ältere oder offene Nächte: Es ist nicht „Ihre erste Sonne“.
    func testOlderNightsAreNotCalledTheFirst() throws {
        let (day, calendar) = try moment(9)
        XCTAssertEqual(FirstWeek.make(hasNights: true, now: day, calendar: calendar).title, T("trend.empty"))
    }

    func testStepsMarkOneBoldPartInEveryLanguage() throws {
        let parts = FirstWeek.parts("*Im Bett* tippen")
        XCTAssertEqual(parts.map { $0.text }, ["Im Bett", " tippen"])
        XCTAssertEqual(parts.map { $0.isBold }, [true, false])
        for code in AppSprache.supported {
            let path = try XCTUnwrap(Bundle.main.path(forResource: code, ofType: "lproj"))
            let bundle = try XCTUnwrap(Bundle(path: path))
            for key in ["first.set", "first.set.late", "first.bed", "first.word", "first.word.late"] {
                let text = bundle.localizedString(forKey: key, value: nil, table: nil)
                XCTAssertEqual(FirstWeek.parts(text).map { $0.isBold }, [true, false], "\(code) \(key)")
            }
        }
    }

    func testTheEmptyPlacesStayInsideTheMargins() {
        for size in screens {
            for text in [CGFloat(150), 200, 420] {
                let plan = DawnFirst.make(size: size, text: text, ground: 336)
                XCTAssertGreaterThanOrEqual(plan.x(0) - plan.next, Metrics.side - 0.01)
                XCTAssertLessThanOrEqual(plan.x(6) + plan.rest, size.width - Metrics.side + 0.01)
                XCTAssertGreaterThan(plan.step, plan.next + plan.rest, "Luft zwischen den Plätzen")
                XCTAssertGreaterThanOrEqual(plan.horizon - plan.lift - plan.next, text + 13.9, "Unter dem Satz")
                XCTAssertGreaterThan(plan.lift, plan.next, "Über dem Kamm")
            }
        }
    }
}
