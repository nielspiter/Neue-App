import PhotoCore
import XCTest
@testable import GainPlate

/// Neue Gestaltung „Mahlzeiten“: Raster, Tellergröße, gemerkte Gruppen und dass die bisherige Seite daneben bestehen bleibt.
@MainActor
final class Z2BoldMealsTests: XCTestCase {
    private var root: URL { URL(fileURLWithPath: #filePath).deletingLastPathComponent().deletingLastPathComponent() }

    private func source(_ path: String) throws -> String {
        try String(contentsOf: root.appendingPathComponent(path), encoding: .utf8)
    }

    func testChoiceLastsUntilTheDayChanges() {
        var raw: String = ""
        XCTAssertTrue(Z2MealFolds.isOpen("lunch", raw: raw, day: "2026-12-31", byDefault: true))
        XCTAssertFalse(Z2MealFolds.isOpen("dinner", raw: raw, day: "2026-12-31", byDefault: false))
        raw = Z2MealFolds.setting("dinner", open: true, raw: raw, day: "2026-12-31")
        raw = Z2MealFolds.setting("lunch", open: false, raw: raw, day: "2026-12-31")
        XCTAssertEqual(raw, "2026-12-31|dinner+,lunch-")
        XCTAssertTrue(Z2MealFolds.isOpen("dinner", raw: raw, day: "2026-12-31", byDefault: false))
        XCTAssertFalse(Z2MealFolds.isOpen("lunch", raw: raw, day: "2026-12-31", byDefault: true))
        // Nicht Angefasstes folgt weiter der Uhr.
        XCTAssertTrue(Z2MealFolds.isOpen("snack", raw: raw, day: "2026-12-31", byDefault: true))
        // Am nächsten Tag gilt wieder die Vorgabe, und der alte Tag fällt beim nächsten Tipp weg.
        XCTAssertFalse(Z2MealFolds.isOpen("dinner", raw: raw, day: "2027-1-1", byDefault: false))
        XCTAssertEqual(Z2MealFolds.setting("snack", open: true, raw: raw, day: "2027-1-1"), "2027-1-1|snack+")
        XCTAssertEqual(Z2MealFolds.choices("kaputt", day: "2026-12-31"), [:])
    }

    func testDayKeyChangesAtMidnight() throws {
        var calendar = Calendar(identifier: .gregorian)
        calendar.timeZone = try XCTUnwrap(TimeZone(identifier: "Europe/Berlin"))
        let late: Date = try XCTUnwrap(calendar.date(from: DateComponents(year: 2026, month: 12, day: 31, hour: 23, minute: 59)))
        XCTAssertEqual(Z2MealFolds.dayKey(late, calendar: calendar), "2026-12-31")
        XCTAssertEqual(Z2MealFolds.dayKey(late.addingTimeInterval(60), calendar: calendar), "2027-1-1")
    }

    func testFoldsAreWipedWithTheAppData() {
        XCTAssertTrue(AppDataWipe.removes(Z2MealFolds.storageKey))
    }

    func testEveryDishAppearsOnceAndNoFieldStaysEmpty() {
        for count in 0...9 {
            let hasAdd: Bool = Z2BoldMealsLayout.addIsTile(shown: count)
            let lines: [Range<Int>] = Z2BoldMealsLayout.lines(dishes: count, hasAdd: hasAdd)
            XCTAssertEqual(lines.flatMap { Array($0) }, Array(0..<count))
            XCTAssertTrue(lines.allSatisfy { $0.count <= Z2BoldMealsLayout.columns })
            if count > 0 { XCTAssertEqual((count + (hasAdd ? 1 : 0)) % Z2BoldMealsLayout.columns, 0, "\(count)") }
        }
        XCTAssertEqual(Z2BoldMealsLayout.lines(dishes: 0, hasAdd: true).count, 1, "nur „Andere Mahlzeit“")
        XCTAssertTrue(Z2BoldMealsLayout.lines(dishes: 0, hasAdd: false).isEmpty)
    }

    func testPlatesFitTheirColumn() {
        let tall = CGSize(width: 420, height: 760)
        let small = CGSize(width: 375, height: 647)
        XCTAssertEqual(Z2BoldMealsLayout.plateSide(screen: tall, isFew: false), 112)
        XCTAssertEqual(Z2BoldMealsLayout.plateSide(screen: small, isFew: false), 88)
        XCTAssertEqual(Z2BoldMealsLayout.plateSide(screen: tall, isFew: true), 160)
        for width: CGFloat in [320, 375, 390, 402, 420, 440] {
            for isFew in [true, false] {
                let side: CGFloat = Z2BoldMealsLayout.plateSide(screen: CGSize(width: width, height: 700), isFew: isFew)
                let column: CGFloat = (width - 50) / 2
                XCTAssertLessThanOrEqual(side + Z2BoldMealsLayout.plusOverhang, column, "\(width)")
                XCTAssertGreaterThanOrEqual(side, 92)
            }
        }
    }

    func testShortScreenShowsTwoRowsAndALightAddCircle() {
        let small = CGSize(width: 375, height: 647)
        let mini = CGSize(width: 375, height: 679)
        XCTAssertTrue(Z2BoldMealsLayout.isShort(small), "SE: Liste samt dem Teil hinter der Menüleiste")
        XCTAssertFalse(Z2BoldMealsLayout.isShort(mini))
        XCTAssertFalse(Z2BoldMealsLayout.isShort(.zero), "noch nicht gemessen")
        XCTAssertEqual(Z2BoldMealsLayout.addSide(screen: small, plate: 88, hasNeighbour: true), 56)
        XCTAssertEqual(Z2BoldMealsLayout.addSide(screen: small, plate: 88, hasNeighbour: false), 88)
        XCTAssertEqual(Z2BoldMealsLayout.addSide(screen: mini, plate: 118, hasNeighbour: true), 118)
        XCTAssertLessThan(Z2BoldMealsLayout.miniSide, Z2BoldMealsLayout.foldedHeight)
    }

    func testFoldedRowsAreNeverCutByTheTabBar() {
        XCTAssertEqual(Z2BoldMealsLayout.barTop(screen: 667, homeInset: 0), 595, "SE")
        XCTAssertEqual(Z2BoldMealsLayout.barTop(screen: 912, homeInset: 34), 806, "iPhone Air")
        func opacity(_ bottom: CGFloat, height: CGFloat = 44, barTop: CGFloat = 806) -> Double {
            Z2BoldMealsLayout.rowOpacity(bottom: bottom, height: height, barTop: barTop)
        }
        XCTAssertEqual(opacity(806), 1)
        XCTAssertLessThan(opacity(820), 0.015, "halb hinter der Leiste")
        XCTAssertGreaterThan(opacity(820), 0, "für VoiceOver noch da")
        XCTAssertEqual(opacity(820, height: 130), 1, "größte Schrift läuft durch")
        XCTAssertEqual(opacity(820, barTop: 0), 1, "noch kein Fenster")
    }

    func testNamesOfARowBreakEvenly() {
        let measure: (String) -> CGFloat = { CGFloat($0.count) * 10 }
        func names(_ list: [String], _ width: CGFloat) -> [String] {
            Z2BoldMealsLayout.balancedNames(list, width: width, measure: measure)
        }
        let row: [String] = ["Kichererbsen-Curry mit Reis", "Tofu-Pfanne mit Gemüse"]
        XCTAssertEqual(names(row, 250), ["Kichererbsen-Curry\nmit Reis", "Tofu-Pfanne\nmit Gemüse"])
        XCTAssertEqual(names(row, 400), row, "alle passen in eine Zeile")
        XCTAssertEqual(names(row, 0), row, "noch nicht gemessen")
        XCTAssertEqual(names(["Hähnchen mit Kartoffeln und Bohnen", "Skyr"], 250),
                       ["Hähnchen mit Kartoffeln\nund Bohnen", "Skyr"])
        XCTAssertEqual(names(["Kichererbsen-Curry mit Reis"], 100), ["Kichererbsen-Curry mit Reis"], "keine Teilung passt")
        XCTAssertGreaterThan(Z2BoldMealsLayout.nameWidth("Reis", category: .extraExtraLarge),
                             Z2BoldMealsLayout.nameWidth("Reis", category: .small))
    }

    func testLineOnlyBetweenFoldedRows() {
        XCTAssertTrue(Z2BoldMealsLayout.hasLine(isOpen: false, nextIsOpen: false))
        XCTAssertFalse(Z2BoldMealsLayout.hasLine(isOpen: false, nextIsOpen: true))
        XCTAssertFalse(Z2BoldMealsLayout.hasLine(isOpen: false, nextIsOpen: nil))
        XCTAssertFalse(Z2BoldMealsLayout.hasLine(isOpen: true, nextIsOpen: false))
    }

    /// Suche, Reiter, Zahlen-Regel und alle drei Planen-Wege gelten auch in der neuen Gestaltung.
    func testPageKeepsItsRules() throws {
        let page = try source("Sources/Views/Z2MealsTabView.swift")
        XCTAssertTrue(page.contains("usesListTabs && LookVariant.isBold(lookVariant)"))
        XCTAssertTrue(page.contains("detail: showsNumbers ? meal.kcalText : nil,\n                   picture:"))
        XCTAssertTrue(page.contains("isEmpty && ProtectionGate.shows(.weekPlan, gate)"))
        let bold = try source("Sources/Views/Z2BoldMeals.swift")
        XCTAssertTrue(bold.contains("ForEach(Z2MealsTab.planPages"))
        XCTAssertFalse(bold.contains("kcal"  + "Low"), "eine Zahl, keine Spanne")
        XCTAssertEqual(Z2MealsTab.listTabs, [.all, .recent, .saved])
    }

    func testTextsExistInEveryLanguage() throws {
        for language in ["de", "en", "fr", "es", "it", "pt", "nl", "pl"] {
            let words: [String: String] = try source("Resources/\(language).lproj/Localizable.strings").propertyListFromStringsFileFormat()
            for key in ["other", "other.log", "hint", "plan", "today"] {
                let text: String = try XCTUnwrap(words["z2b.meals." + key], "\(language) \(key)")
                XCTAssertFalse(text.isEmpty)
                XCTAssertFalse(text.contains("–") || text.contains("—"))
            }
        }
    }
}
