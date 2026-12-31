import XCTest
import SwiftUI
import PhotoCore
@testable import GainPlate

/// GP-0375 (25.12.2026): Meisterentwurf „Kalorama“. Geprüft wird vor allem, dass die kürzeren Seiten nichts verschweigen.
@MainActor
final class Z2Gp0375MeisterTests: XCTestCase {
    private var root: URL { URL(fileURLWithPath: #filePath).deletingLastPathComponent().deletingLastPathComponent() }

    private func table(_ language: String) throws -> [String: String] {
        let url = root.appendingPathComponent("Resources/\(language).lproj/Localizable.strings")
        return try String(contentsOf: url, encoding: .utf8).propertyListFromStringsFileFormat()
    }

    // MARK: Zustimmung und Datenschutz

    /// Alle Zahlen des Datenblatts stehen in jeder Sprache: Bildgrößen, Zahl der Fotos, Länge der Texte, Dienst als Platzhalter.
    func testConsentNamesTheDataSheetInEveryLanguage() throws {
        for language in AppLanguage.supported {
            let words = try table(language)
            func text(_ key: String) -> String { words["gp375.consent." + key] ?? "" }
            for number in ["1280", "2048", "4"] { XCTAssertTrue(text("out.photo").contains(number), "\(language) \(number)") }
            for number in ["200", "600"] { XCTAssertTrue(text("out.text").contains(number), "\(language) \(number)") }
            // K16: Offene kcal und offenes Eiweiß gehen nicht mehr mit, also nennt sie auch kein Text.
            XCTAssertNil(words["gp375.consent.out.open"], language)
            XCTAssertFalse(text("send.d").isEmpty, language)
            XCTAssertFalse(text("send.d").contains("kcal"), language)
            for key in ["send.t", "keep.d", "who.relay", "who.train"] { XCTAssertTrue(text(key).contains("%@"), "\(language) \(key)") }
            for key in ["out.note", "out.kind", "out.locale", "out.ids", "why.only", "why.diary", "depth", "off", "search", "not.d"] {
                XCTAssertFalse(text(key).isEmpty, "\(language) \(key)")
            }
        }
    }

    func testGuideShowsEverythingOnceAndNamesTheService() {
        let sections = Z2ConsentGuide.sections(service: "OpenAI")
        XCTAssertEqual(sections.count, 6)
        XCTAssertEqual(sections.first?.items.count, 6, "sechs Arten von Angaben gehen hinaus")
        let all: String = Z2ConsentGuide.plainText(service: "OpenAI")
        XCTAssertTrue(all.contains("OpenAI"))
        XCTAssertFalse(all.contains("gp375."), "kein roher Schlüssel")
        XCTAssertFalse(all.contains("%@"))
        XCTAssertEqual(Z2ConsentGuide.points(service: "OpenAI").count, 4)
        XCTAssertTrue(Z2ConsentGuide.points(service: "OpenAI")[0].title.contains("OpenAI"))
    }

    /// Die Kurzfassung an der Kamera nennt den Dienst; Tageswerte gehen nirgends mit (K16).
    func testShortCameraSentenceMatchesWhatIsSent() throws {
        for language in AppLanguage.supported {
            let words = try table(language)
            let plate: String = try XCTUnwrap(words[Z2CapturePrivacy.shortPlateKey], language)
            let fine: String = try XCTUnwrap(words[Z2CapturePrivacy.shortFineKey], language)
            XCTAssertTrue(plate.contains("%@") && fine.contains("%@"), language)
            XCTAssertNotEqual(plate, fine, language)
        }
        XCTAssertTrue(Z2CapturePrivacy.short(fineDetail: false, service: "OpenAI").contains("OpenAI"))
        let plate = Recipe.scanConfig()
        XCTAssertEqual(plate.capturePrivacyShort, Z2CapturePrivacy.short(fineDetail: false))
        XCTAssertNotNil(plate.capturePrivacyLine, "der volle Satz steht hinter „Mehr“")
        XCTAssertNotNil(plate.consentGuide)
        for mode in PhotoMode.allCases {
            let config = Recipe.scanConfig(mode: mode)
            XCTAssertEqual(config.capturePrivacyShort, Z2CapturePrivacy.short(fineDetail: true))
            XCTAssertEqual(config.captureStyle, .framed(circle: false))
            XCTAssertNotNil(config.consentGuide)
        }
    }

    /// Der Zustimmungstext verspricht „Im Profil unter ‚Datenschutz‘“: Die Zeile ist in jedem Zustand da.
    func testPrivacyRowIsAlwaysInTheProfile() {
        for gate in [GateState.normal, GateState(protection: true)] {
            let sections = Z2ProfileTen.frequentSections(gate: gate, context: Z2ProfileTen.Context())
            XCTAssertTrue(sections.flatMap(\.entries).contains(.privacy))
        }
    }

    // MARK: Teller

    func testDayMarkWordsSayWhatTheSymbolSays() {
        func mark(_ level: Z2PlateDay.Level?) -> Z2DayMark { Z2DayMark(has: true, level: level, plate: Z2PlateDay(segments: [])) }
        XCTAssertEqual(mark(.inside).wordKey(isToday: false), "gp300.word.inside")
        XCTAssertEqual(mark(.below).wordKey(isToday: false), "gp375.day.below")
        XCTAssertEqual(mark(.over).wordKey(isToday: false), "gp375.day.over")
        XCTAssertNil(mark(nil).wordKey(isToday: false), "ohne Wertung kein Wort")
        XCTAssertEqual(mark(.below).wordKey(isToday: true), "gp375.day.running", "der laufende Tag wird nie gewertet")
        XCTAssertNil(Z2DayMark(has: false, level: nil, plate: nil).wordKey(isToday: true))
    }

    func testGoalCapsuleSitsOnTheRim() {
        let full = CGRect(x: 0, y: 0, width: 260, height: 260)
        let path = Z2GoalCapsule(start: 0.9, end: 0.97).path(in: full)
        XCTAssertFalse(path.isEmpty)
        XCTAssertTrue(full.contains(path.boundingRect))
        XCTAssertTrue(path.contains(Z2PlateRing.point(turn: 0.935, distance: 130 * 0.915, middle: 130)))
        XCTAssertFalse(path.contains(Z2PlateRing.point(turn: 0.5, distance: 130 * 0.915, middle: 130)))
        XCTAssertFalse(path.contains(Z2PlateRing.point(turn: 0.935, distance: 60, middle: 130)))
    }

    func testMacroBarNeverLeavesItsTrack() {
        XCTAssertEqual(Z2MacroInfoCard.share(50, of: 100), 0.5, accuracy: 0.0001)
        XCTAssertEqual(Z2MacroInfoCard.share(300, of: 100), 1)
        XCTAssertEqual(Z2MacroInfoCard.share(50, of: nil), 0)
        XCTAssertEqual(Z2MacroInfoCard.share(50, of: 0), 0)
    }

    /// GP-0377: 182 von 119 sieht anders aus als 398 von 393; bis zum Richtwert gibt es keine Kerbe.
    func testNotchShowsTheGuideOnlyAboveIt() throws {
        XCTAssertNil(Z2MacroInfoCard.notch(91, of: 119))
        XCTAssertNil(Z2MacroInfoCard.notch(119, of: 119))
        XCTAssertNil(Z2MacroInfoCard.notch(50, of: nil))
        XCTAssertNil(Z2MacroInfoCard.notch(50, of: 0))
        XCTAssertEqual(try XCTUnwrap(Z2MacroInfoCard.notch(182, of: 119)), 119.0 / 182, accuracy: 0.0001)
        XCTAssertEqual(try XCTUnwrap(Z2MacroInfoCard.notch(398, of: 393)), 393.0 / 398, accuracy: 0.0001)
    }

    // MARK: Fortschritt

    func testWeightTitleNamesTheDirection() throws {
        XCTAssertEqual(Z2WeightHeadline.title(changeKg: 3.2), T("gp375.weight.up", Units.massText(3.2)))
        XCTAssertEqual(Z2WeightHeadline.title(changeKg: -3.2), T("gp375.weight.down", Units.massText(3.2)))
        XCTAssertEqual(Z2WeightHeadline.title(changeKg: 0), T("gp375.weight.same"))
        XCTAssertNil(Z2WeightHeadline.lead(changeKg: 0), "ohne Veränderung keine große Zahl")
        for change in [3.2, -3.2] {
            let lead = try XCTUnwrap(Z2WeightHeadline.lead(changeKg: change))
            let shown: String = [lead.number, lead.words].filter { !$0.isEmpty }.joined(separator: " ")
            XCTAssertEqual(shown, Z2WeightHeadline.title(changeKg: change).replacingOccurrences(of: "\u{00A0}", with: " "))
        }
    }

    func testWhatIsLeftDisappearsAtTheGoal() {
        XCTAssertNotNil(Z2WeightHeadline.left(changeKg: 3.2, currentKg: 67.8, goalKg: 74))
        XCTAssertNil(Z2WeightHeadline.left(changeKg: 9, currentKg: 74, goalKg: 74))
        XCTAssertNil(Z2WeightHeadline.left(changeKg: 10, currentKg: 75, goalKg: 74), "schon darüber hinaus: kein „noch“")
        XCTAssertNil(Z2WeightHeadline.left(changeKg: 3, currentKg: 70, goalKg: nil))
    }

    func testCalendarWeeksFollowEachOther() throws {
        var calendar = Calendar(identifier: .iso8601)
        calendar.timeZone = try XCTUnwrap(TimeZone(identifier: "Europe/Berlin"))
        let today = try XCTUnwrap(calendar.date(from: DateComponents(year: 2026, month: 12, day: 18)))
        let this = try XCTUnwrap(Z2ProgressBoard.calendarWeek(weeksAgo: 0, today: today, calendar: calendar))
        let last = try XCTUnwrap(Z2ProgressBoard.calendarWeek(weeksAgo: 1, today: today, calendar: calendar))
        XCTAssertEqual(calendar.component(.day, from: this.start), 14)
        XCTAssertEqual(last.end, this.start)
    }

    // MARK: Ergebnis

    /// GP-0377: statt der gekürzten Liste ein Weg zu allen Zutaten.
    func testIngredientsLinkNamesTheirNumber() {
        XCTAssertEqual(MealResultView.itemsText(0), T("gp376.items.none"))
        XCTAssertEqual(MealResultView.itemsText(1), T("gp377.items.check.one"))
        XCTAssertEqual(MealResultView.itemsText(8), T("gp377.items.check", 8))
        XCTAssertTrue(MealResultView.itemsText(8).contains("8"))
    }

    /// GP-0380: Die wichtigsten Zutaten stehen wieder sichtbar im Ergebnis.
    func testLongFindingsAreCutToThree() {
        XCTAssertEqual(MealResultView.found(["Tofu", "Reis"]), "Tofu, Reis")
        XCTAssertEqual(MealResultView.found(["Tofu, gebraten", "Reis"]), "Tofu, Reis")
        XCTAssertEqual(MealResultView.found(["A", "B", "C", "D"]), "A, B, C, D", "„1 mehr“ gibt es nicht")
        XCTAssertEqual(MealResultView.found(["A", "B", "C", "D", "E"]), T("gp375.found.more", "A, B, C", 2))
    }
}
