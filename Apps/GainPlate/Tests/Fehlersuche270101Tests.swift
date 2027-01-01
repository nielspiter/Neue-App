import UserNotifications
import XCTest
import PhotoCore
@testable import GainPlate

/// Fehlersuche 1.1.2027: je behobenem Fehler eine Prüfung der Wirkung.
final class Fehlersuche270101Tests: XCTestCase {
    // MARK: Tabelle

    /// 23:30 Uhr in New York ist in Greenwich schon der nächste Tag; die Tabelle nennt den Tag des iPhones.
    func testDetailedExportUsesTheDayOfTheIPhone() throws {
        let zone: TimeZone = try XCTUnwrap(TimeZone(identifier: "America/New_York"))
        var calendar = Calendar(identifier: .gregorian)
        calendar.timeZone = zone
        let parts = DateComponents(year: 2026, month: 12, day: 31, hour: 23, minute: 30)
        let late: Date = try XCTUnwrap(calendar.date(from: parts))
        let meal = Meal(date: late, name: "Raclette", kcal: 700, protein: 40, origin: .own)
        let weight = WeightEntry(date: late, kg: 70)
        let csv: String = DiaryExport.make(meals: [meal], weights: [weight], period: .all, style: .detailed, now: late,
                                           calendar: calendar).csv
        let days: [String] = csv.split(separator: "\n").dropFirst().map { line in
            String(line.split(separator: ";", omittingEmptySubsequences: false)[1].prefix(16))
        }
        XCTAssertEqual(days, ["2026-12-31T23:30", "2026-12-31T23:30"])
    }

    func testExportOpensInExcelWithUmlauts() {
        let file: Data = DiaryExport(csv: "Käse").fileData
        XCTAssertEqual(Array(file.prefix(3)), [0xEF, 0xBB, 0xBF])
    }

    /// „70.5“ liest Excel auf einem deutschen Rechner nicht als Zahl; kein Tausenderpunkt, sonst wird aus 1234,5 etwas anderes.
    func testDecimalsFollowTheRegion() {
        XCTAssertEqual(DiaryExport.decimal(70.5, locale: Locale(identifier: "de_DE")), "70,5")
        XCTAssertEqual(DiaryExport.decimal(70.5, locale: Locale(identifier: "en_US")), "70.5")
        XCTAssertEqual(DiaryExport.decimal(1234.5, locale: Locale(identifier: "de_DE")), "1234,5")
        XCTAssertEqual(DiaryExport.decimal(0.25, digits: 2, locale: Locale(identifier: "pl_PL")), "0,25")
    }

    /// Lässt sich die Datei nicht schreiben, kommt ein Fehler an, den die Seite zeigen kann.
    func testExportThatCannotBeWrittenFailsLoudly() throws {
        let export = DiaryExport(csv: "Käse", fileName: "probe.csv")
        let folder: URL = FileManager.default.temporaryDirectory.appendingPathComponent(UUID().uuidString, isDirectory: true)
        XCTAssertThrowsError(try export.write(to: folder))
        try FileManager.default.createDirectory(at: folder, withIntermediateDirectories: true)
        defer { try? FileManager.default.removeItem(at: folder) }
        XCTAssertEqual(try Data(contentsOf: export.write(to: folder)), export.fileData)
    }

    func testNamesAreNotReadAsFormulas() {
        XCTAssertEqual(DiaryExport.clean("+Protein Riegel"), "'+Protein Riegel")
        XCTAssertEqual(DiaryExport.clean("=1+1"), "'=1+1")
        XCTAssertEqual(DiaryExport.clean("\"Omas\" Suppe; scharf"), "\"\"\"Omas\"\" Suppe, scharf\"")
        XCTAssertEqual(DiaryExport.clean("Brot\r\nKäse").contains("\r"), false)
        XCTAssertEqual(DiaryExport.clean("Käsebrot"), "Käsebrot")
    }

    // MARK: Apple Health

    /// 81 kg vertippt, auf 80 berichtigt (gleiche Uhrzeit): Health bekommt die neue Zahl, Unverändertes geht nicht noch einmal.
    func testCorrectedWeightIsWrittenAgain() {
        let date = Date(timeIntervalSince1970: 1_800_000_000)
        let key: String = HealthMerge.weightKey(date)
        let typo: HealthMerge.OwnWeight = (key: key, date: date, kg: 81)
        let fixed: HealthMerge.OwnWeight = (key: key, date: date, kg: 80)
        let written: Set<String> = [HealthMerge.weightMark(typo)]
        XCTAssertTrue(HealthMerge.weightDiff(own: [typo], written: written).write.isEmpty)
        let change = HealthMerge.weightDiff(own: [fixed], written: written)
        XCTAssertEqual(change.write.map(\.kg), [80])
        XCTAssertTrue(change.remove.isEmpty)
        XCTAssertEqual(HealthMerge.weightDiff(own: [], written: written).remove, [key])
        // Merker aus früheren Fassungen: nur die Kennung.
        XCTAssertEqual(HealthMerge.weightDiff(own: [], written: [key]).remove, [key])
        XCTAssertEqual(HealthMerge.weightDiff(own: [fixed], written: [key]).write.count, 1)
    }

    // MARK: Rückgängig und Mitteilungen

    func testDeletedMealComesBackWithItsOriginalValues() {
        let meal = Meal(name: "Nudeln", kcal: 500, protein: 20, origin: .own)
        let before = MealSnapshot(meal)
        meal.kcal = 700
        Z2EntryDetail.rememberOrigin(meal, before: before)
        XCTAssertTrue(Z2EntryDetail.canReset(MealSnapshot(meal).makeMeal()))
    }

    func testRemindersShowWhileTheAppIsOpen() {
        XCTAssertTrue(UNUserNotificationCenter.current().delegate is OpenAppReminders)
    }
}
