import PhotoCore
import XCTest
@testable import GainPlate

/// Neue Gestaltung „Mahlzeiten“: Zeilen, Hinweis, gemerkte Gruppen und dass die bisherige Seite daneben bestehen bleibt.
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

    /// Auf jedem iPhone eine Zeile je Gericht: drei Gerichte am Mittag und alle Tageszeiten passen über die Menüleiste.
    func testTallScreensShowTheWholeDay() {
        typealias Layout = Z2BoldMealsLayout
        let tall = CGSize(width: 420, height: 760)
        XCTAssertEqual(Layout.dishPlate(tall), 64)
        XCTAssertEqual(Layout.dishPlate(CGSize(width: 375, height: 647)), 48)
        XCTAssertGreaterThan(Layout.dishRowHeight(tall), Layout.dishPlate(tall))
        // Auf dem Foto vom iPhone Air endet der Reiter-Block bei 220 Punkt; die kräftigere Tageszahl ist rund 5 höher.
        let open: CGFloat = Layout.headerHeight(tall) + Layout.dishRowHeight(tall) * 3 + Layout.addRowHeight(tall) + Layout.afterOpen(tall)
        XCTAssertLessThanOrEqual(225 + Layout.foldedHeight(tall) * 4 + open, Layout.barTop(screen: 912, homeInset: 34),
                                 "mit „Planen“")
    }

    func testHintFillsThePageOnlyWithFewDishes() {
        typealias Layout = Z2BoldMealsLayout
        XCTAssertTrue(Layout.showsHint(dishes: 0, open: 0, isShort: true))
        XCTAssertTrue(Layout.showsHint(dishes: 1, open: 1, isShort: true))
        XCTAssertFalse(Layout.showsHint(dishes: 2, open: 1, isShort: true))
        XCTAssertTrue(Layout.showsHint(dishes: 3, open: 1, isShort: false), "je ein Gericht am Tag")
        XCTAssertTrue(Layout.showsHint(dishes: 1, open: 0, isShort: false), "alles zugeklappt")
        XCTAssertFalse(Layout.showsHint(dishes: 3, open: 3, isShort: false), "die Gerichte füllen die Seite")
        XCTAssertFalse(Layout.showsHint(dishes: 4, open: 1, isShort: false))
    }

    func testShortScreenShowsAllTimesOfDay() {
        typealias Layout = Z2BoldMealsLayout
        let small = CGSize(width: 375, height: 647)
        let mini = CGSize(width: 375, height: 679)
        XCTAssertTrue(Layout.isShort(small), "SE: Liste samt dem Teil hinter der Menüleiste")
        XCTAssertFalse(Layout.isShort(mini))
        XCTAssertFalse(Layout.isShort(.zero), "noch nicht gemessen")
        // Auf dem Foto vom SE endet der Reiter-Block bei 184 Punkt, als die Kopfzeile noch 52 statt 44 Punkt hoch war.
        // Die kräftigere Tageszahl ist rund 5 höher.
        let top: CGFloat = 184 - 8 + 5
        let folded: CGFloat = Layout.foldedHeight(small)
        let open: CGFloat = Layout.headerHeight(small) + Layout.dishRowHeight(small) * 3 + Layout.addRowHeight(small) + Layout.afterOpen(small)
        // Ein Name über zwei Zeilen samt kcal macht seine Zeile rund 7 höher.
        XCTAssertLessThanOrEqual(top + folded * 3 + open + 7, Layout.barTop(screen: 667, homeInset: 0),
                                 "Frühstück, Mittag mit drei Gerichten, Abend und Sonstige Mahlzeit")
    }

    /// Die Zeile „Andere Mahlzeit eintragen“ steht vom Gericht darüber und von der Tageszeit darunter fast gleich weit weg.
    func testAddLineSitsEvenly() {
        typealias Layout = Z2BoldMealsLayout
        for screen in [CGSize(width: 420, height: 760), CGSize(width: 375, height: 647)] {
            let above: CGFloat = (Layout.dishRowHeight(screen) + Layout.addRowHeight(screen)) / 2
            let below: CGFloat = (Layout.addRowHeight(screen) + Layout.foldedHeight(screen)) / 2 + Layout.afterOpen(screen)
            XCTAssertEqual(above, below, accuracy: 3)
        }
    }

    func testRowsAreEasyToHit() {
        typealias Layout = Z2BoldMealsLayout
        let tall = CGSize(width: 420, height: 760)
        for screen in [tall, CGSize(width: 375, height: 647)] {
            XCTAssertGreaterThanOrEqual(Layout.foldedHeight(screen), 44)
            XCTAssertGreaterThanOrEqual(Layout.headerHeight(screen), 44)
            XCTAssertGreaterThanOrEqual(Layout.addRowHeight(screen), 44)
            XCTAssertLessThan(Layout.addCircle(screen), Layout.dishPlate(screen), "leichter als ein Teller")
        }
    }

    /// Zugeklappte Tageszeiten zeigen ihre Gerichte als kleine Fotos, mit Luft bis zur Trennlinie und nie übereinander.
    func testFoldedPhotosKeepClearOfTheLine() throws {
        typealias Layout = Z2BoldMealsLayout
        XCTAssertGreaterThan(Layout.miniGap, 0)
        for screen in [CGSize(width: 420, height: 760), CGSize(width: 375, height: 647)] {
            XCTAssertGreaterThanOrEqual((Layout.foldedHeight(screen) - Layout.miniSide(screen)) / 2, 7)
            XCTAssertLessThan(Layout.miniSide(screen), Layout.dishPlate(screen))
        }
        XCTAssertTrue(try source("Sources/Views/Z2BoldMeals.swift").contains("photos: [Z2BoldDish] = isOpen || isLarge ? [] : group.dishes\n"))
    }

    /// E14 (Vorgabe des Inhabers): immer alle vier Tageszeiten, jede mit „Eintragen“, zu- wie aufgeklappt, leer wie gefüllt.
    func testEveryTimeOfDayHasItsAddButton() throws {
        XCTAssertEqual(Z2MealGroups.rows(of: []).map(\.kind), TodayTimeGroups.Kind.allCases)
        let bold = try source("Sources/Views/Z2BoldMeals.swift")
        XCTAssertTrue(bold.contains("        slotRow(group, isOpen: false)\n"), "zugeklappt")
        XCTAssertTrue(bold.contains("slotRow(group, isOpen: true).id("), "aufgeklappt")
        XCTAssertTrue(bold.contains("            if !isOpen, let kind = group.kind { addButton(kind) }\n"), "zugeklappt ohne weitere Bedingung")
        XCTAssertTrue(bold.contains("\n        if let kind = group.kind { addLine(kind, isFirst: group.dishes.isEmpty)"), "offen ohne weitere Bedingung")
        XCTAssertFalse(bold.contains("dishes.isEmpty, let kind"), "leere Gruppen haben keine eigene Zeile")
        XCTAssertEqual(bold.components(separatedBy: "Button { onAdd(kind) }").count, 3, "je Tageszeit genau ein Weg: zugeklappt oder offen")
        XCTAssertTrue(bold.contains("if showsHint || isBlank(group) { hint }"), "eine leere offene Gruppe zeigt einen Satz")
    }

    /// „Eintragen“ führt auch zu den eingebauten Gerichten, für dieselbe Mahlzeit. Andere Wege zum Blatt bleiben, wie sie sind.
    func testAddSheetLeadsToTheBuiltInDishes() throws {
        XCTAssertTrue(try source("Sources/Views/Z2MealsTabView.swift").contains("slotID: target.slotID, offersDishList: isBold)"))
        let sheet = try source("Sources/Views/QuickAddView.swift")
        XCTAssertTrue(sheet.contains("offersDishList: Bool = false"))
        XCTAssertTrue(sheet.contains("initialTab: .dishes, day: draft.day, slotID: draft.slotID)"))
        XCTAssertFalse(try source("Sources/Views/NewSearchSheet.swift").contains("Z2EntryDay.draft(day: day)"), "nie ohne die Mahlzeit")
        for kind in TodayTimeGroups.Kind.allCases {
            let slot: String = Z2MealGroups.slotID(for: kind, in: MealSlots.load())
            XCTAssertEqual(Z2EntryDay.draft(day: .now, slotID: slot).slotID, slot)
        }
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
        XCTAssertTrue(page.contains("if showsNumbers, !today.isEmpty {"), "Tageszahl nie im Schutzfall oder zahlenarm")
        let bold = try source("Sources/Views/Z2BoldMeals.swift")
        XCTAssertTrue(bold.contains("ForEach(Z2MealsTab.planPages"))
        XCTAssertEqual(bold.components(separatedBy: "slotLabel(").count, 4, "ein Muster: Tageszeiten, Treffer der Suche und die Zeile selbst")
        XCTAssertTrue(page.contains("guard showsNumbers else { return nil }\n        return ApproxDisplay"), "keine Zahl im Schutzfall")
        XCTAssertTrue(page.contains("ApproxDisplay.kcalText(group.totalKcal, estimate: group.hasEstimate)"), "„ca.“ nur mit Schätzung")
        XCTAssertFalse(bold.contains("kcal"  + "Low"), "eine Zahl, keine Spanne")
        XCTAssertEqual(Z2MealsTab.listTabs, [.all, .recent, .saved])
    }

    func testTextsExistInEveryLanguage() throws {
        for language in ["de", "en", "fr", "es", "it", "pt", "nl", "pl"] {
            let words: [String: String] = try source("Resources/\(language).lproj/Localizable.strings").propertyListFromStringsFileFormat()
            for key in ["hint", "other", "dishes", "plan", "today"] {
                let text: String = try XCTUnwrap(words["z2b.meals." + key], "\(language) \(key)")
                XCTAssertFalse(text.isEmpty)
                XCTAssertFalse(text.contains("–") || text.contains("—"))
            }
        }
    }
}
