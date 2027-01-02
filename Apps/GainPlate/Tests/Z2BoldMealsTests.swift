import PhotoCore
import XCTest
@testable import GainPlate

/// Neue Gestaltung „Mahlzeiten“: Zeilen, Linien, gemerkte Gruppen und dass die bisherige Seite daneben bestehen bleibt.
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

    /// Auf jedem iPhone eine Zeile je Gericht: am Mittag zwei Einträge, die Zwischenzeile und ein Vorschlag und alle Tageszeiten passen über die Menüleiste.
    func testTallScreensShowTheWholeDay() {
        typealias Layout = Z2BoldMealsLayout
        let tall = CGSize(width: 420, height: 760)
        XCTAssertEqual(Layout.dishPlate(tall), 64)
        XCTAssertEqual(Layout.dishPlate(CGSize(width: 375, height: 647)), 48)
        XCTAssertGreaterThan(Layout.dishRowHeight(tall), Layout.dishPlate(tall))
        // Auf dem Foto vom iPhone Air endet der Reiter-Block bei 220 Punkt; die kräftigere Tageszahl ist rund 5 höher.
        let open: CGFloat = Layout.slotHeight(tall) + Layout.dishRowHeight(tall) * 3 + Layout.againHeight(tall) + Layout.afterOpen(tall)
        XCTAssertLessThanOrEqual(225 + Layout.topGap + Layout.slotHeight(tall) * 4 + open, Layout.barTop(screen: 912, homeInset: 34),
                                 "mit „Planen“")
    }

    /// Kein schwebender Satz mehr: Nur eine leere offene Tageszeit trägt eine Zeile zum Antippen, mit demselben Weg wie „Eintragen“.
    func testBlankTimeOfDayStartsWithARowToTap() throws {
        let bold = try source("Sources/Views/Z2BoldMeals.swift")
        XCTAssertTrue(bold.contains("if isBlank(group), let kind = group.kind { startRow(group, kind: kind)"))
        XCTAssertTrue(bold.contains("group.kind != nil && group.eaten.isEmpty && group.dishes.isEmpty && !isSearching"), "nie neben einem Eintrag")
        XCTAssertFalse(bold.contains("z2b.meals.hint"))
    }

    /// Alle Köpfe in einer Schriftgröße und Höhe, und 12 bis 16 Punkt Luft unter dem Umschalter.
    func testHeadersLookTheSameOpenAndFolded() throws {
        let bold = try source("Sources/Views/Z2BoldMeals.swift")
        XCTAssertFalse(bold.contains(".title2"))
        XCTAssertEqual(bold.components(separatedBy: "minHeight: slotHeight").count, 3, "Tageszeiten und „Planen“")
        let air: CGFloat = Z2BoldMealsLayout.topGap + SurfaceStyle.current.spacing.xs
        XCTAssertGreaterThanOrEqual(air, 12)
        XCTAssertLessThanOrEqual(air, 16)
    }

    /// „ca.“ nur an unbestätigten Schätzungen aus Foto oder Text, für Einträge und Gemerktes gleich.
    func testApproxOnlyForEstimates() {
        for origin in Meal.Origin.allCases {
            for confirmed in [false, true] {
                let meal = Meal(date: .now, name: "Probe", kcal: 613, protein: 20, origin: origin)
                meal.confirmed = confirmed
                let isEstimate: Bool = (origin == .photo || origin == .text) && !confirmed
                let expected: String = isEstimate ? T("one.kcal", 600.0.whole) : Units.energyText(613)
                XCTAssertEqual(meal.kcalText, expected, origin.rawValue)
                XCTAssertEqual(FavoriteMeal(from: meal).kcalText, expected, origin.rawValue)
                XCTAssertEqual([meal].kcalTotalText, expected, origin.rawValue)
            }
        }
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
        let folded: CGFloat = Layout.slotHeight(small)
        let open: CGFloat = Layout.slotHeight(small) + Layout.dishRowHeight(small) * 3 + Layout.againHeight(small) + Layout.afterOpen(small)
        // Ein Name über zwei Zeilen samt kcal macht seine Zeile rund 7 höher.
        XCTAssertLessThanOrEqual(top + Layout.topGap + folded * 3 + open + 7, Layout.barTop(screen: 667, homeInset: 0),
                                 "Frühstück, Mittag mit zwei Einträgen und einem Vorschlag, Abend und Sonstige Mahlzeit")
    }

    /// Heute Eingetragenes steht getrennt von den Vorschlägen: oben mit Pfeil zum Eintrag, darunter unter „Wieder eintragen“ mit Plus.
    func testEatenAndSuggestedNeverMix() throws {
        let bold = try source("Sources/Views/Z2BoldMeals.swift")
        let eaten = try XCTUnwrap(bold.range(of: "ForEach(group.eaten) { dish in eatenRow(dish)"))
        let title = try XCTUnwrap(bold.range(of: "{ againTitle.modifier("))
        let again = try XCTUnwrap(bold.range(of: "ForEach(shown) { dish in againRow(dish)"))
        XCTAssertTrue(eaten.lowerBound < title.lowerBound && title.lowerBound < again.lowerBound)
        XCTAssertTrue(bold.contains("dishLine(dish) { chevron(\"chevron.right\")"), "Eintrag mit Pfeil, kein Haken an der Stelle des Plus")
        XCTAssertTrue(bold.contains(".accessibilityValue(T(\"astra1.result.logged\"))"), "VoiceOver sagt „Eingetragen“")
        XCTAssertTrue(bold.contains("dishLine(dish) { plus(dish) }"), "Vorschlag mit Plus")
        XCTAssertEqual(bold.components(separatedBy: "plus(dish)").count, 2, "das Plus nur an Vorschlägen")
        let page = try source("Sources/Views/Z2MealsTabView.swift")
        XCTAssertTrue(page.contains("action: { steps.push(meal) })"), "ein Eintrag öffnet sich")
        XCTAssertTrue(page.contains(".navigationDestination(for: Meal.self) { meal in MealDetailView(meal: meal) }"))
    }

    func testEatenDishesAreNotSuggestedAgain() {
        func meal(_ name: String) -> Meal { Meal(date: .now, name: name, kcal: 350, protein: 14, carbs: 51, fat: 10) }
        let recent: [Meal] = [meal("Curry"), meal("Tofu-Pfanne"), meal("Hähnchen")]
        XCTAssertEqual(Z2MealsTab.notEaten(recent, today: [meal("curry "), meal("Tofu-Pfanne")]).map(\.name), ["Hähnchen"])
        XCTAssertEqual(Z2MealsTab.notEaten(recent, today: []).count, 3)
    }

    /// Die Fotos zeigen beides, und die Zeilen ergeben die Summe im Kopf.
    func testSampleDayAddsUp() throws {
        let dishes = ScreenshotSupport.plateDishes
        let tofu: Double = try XCTUnwrap(dishes["tofu"]).kcal
        let chickpeas: Double = try XCTUnwrap(dishes["chickpeas"]).kcal
        let oats: Double = try XCTUnwrap(dishes["oats"]).kcal
        let eggs: Double = try XCTUnwrap(dishes["eggs"]).kcal
        XCTAssertEqual(tofu + chickpeas, 950, accuracy: 0.01)
        XCTAssertEqual(oats + eggs, 900, accuracy: 0.01)
    }

    func testCountWords() {
        XCTAssertEqual(Z2BoldMealsLayout.countKey(1), "z2b.meals.count.one")
        for count in [2, 4, 22] { XCTAssertEqual(Z2BoldMealsLayout.countKey(count), "z2b.meals.count.few") }
        for count in [5, 11, 12, 14, 21] { XCTAssertEqual(Z2BoldMealsLayout.countKey(count), "z2b.meals.count.many") }
    }

    func testRowsAreEasyToHit() {
        typealias Layout = Z2BoldMealsLayout
        let tall = CGSize(width: 420, height: 760)
        for screen in [tall, CGSize(width: 375, height: 647)] {
            XCTAssertGreaterThanOrEqual(Layout.slotHeight(screen), 44)
            XCTAssertGreaterThanOrEqual(Layout.dishRowHeight(screen), 44)
        }
    }

    /// Zugeklappte Tageszeiten zeigen nur das heute Eingetragene als kleine Fotos, mit Luft bis zur Trennlinie und nie übereinander.
    func testFoldedPhotosKeepClearOfTheLine() throws {
        typealias Layout = Z2BoldMealsLayout
        XCTAssertGreaterThan(Layout.miniGap, 0)
        for screen in [CGSize(width: 420, height: 760), CGSize(width: 375, height: 647)] {
            XCTAssertGreaterThanOrEqual((Layout.slotHeight(screen) - Layout.miniSide(screen)) / 2, 7)
            XCTAssertLessThan(Layout.miniSide(screen), Layout.dishPlate(screen))
        }
        XCTAssertTrue(try source("Sources/Views/Z2BoldMeals.swift").contains("photos: [Z2BoldDish] = isOpen || isLarge ? [] : group.eaten\n"))
    }

    /// E14 (Vorgabe des Inhabers): immer alle vier Tageszeiten, jede mit „Eintragen“, zu- wie aufgeklappt, leer wie gefüllt.
    func testEveryTimeOfDayHasItsAddButton() throws {
        XCTAssertEqual(Z2MealGroups.rows(of: []).map(\.kind), TodayTimeGroups.Kind.allCases)
        let bold = try source("Sources/Views/Z2BoldMeals.swift")
        XCTAssertTrue(bold.contains("        slotRow(group, isOpen: false)\n"), "zugeklappt")
        XCTAssertTrue(bold.contains("slotRow(group, isOpen: true).id("), "aufgeklappt")
        XCTAssertTrue(bold.contains("            if let kind = group.kind { addButton(kind) }\n"), "offen und zugeklappt an derselben Stelle")
        XCTAssertFalse(bold.contains("dishes.isEmpty, let kind"), "leere Gruppen haben keine eigene Zeile")
        XCTAssertEqual(bold.components(separatedBy: "Button { onAdd(kind) }").count, 3, "„Eintragen“ im Kopf und die Zeile einer leeren Tageszeit")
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

    func testHiddenRowMovesBehindTheTabBar() {
        typealias Layout = Z2BoldMealsLayout
        XCTAssertEqual(Layout.rowDrop(top: 583, shown: 0.011, barTop: 595), 12, "„Planen“ auf dem SE")
        XCTAssertEqual(Layout.rowDrop(top: 540, shown: 1, barTop: 595), 0, "sichtbar bleibt sie an ihrem Platz")
        XCTAssertEqual(Layout.rowDrop(top: 620, shown: 0.011, barTop: 595), 0, "schon dahinter")
    }

    func testLineBelowEveryGroupThatIsFollowed() {
        typealias Layout = Z2BoldMealsLayout
        for index in 0..<3 { XCTAssertTrue(Layout.hasLine(index: index, count: 4, showsPlan: false)) }
        XCTAssertTrue(Layout.hasLine(index: 3, count: 4, showsPlan: true), "vor „Planen“")
        XCTAssertFalse(Layout.hasLine(index: 3, count: 4, showsPlan: false), "danach kommt nichts")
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
        XCTAssertTrue(page.contains("guard showsNumbers else { return count }\n        return count + \", \" + ApproxDisplay"), "keine Zahl im Schutzfall")
        XCTAssertTrue(page.contains("ApproxDisplay.kcalText(group.totalKcal, estimate: group.hasEstimate)"), "„ca.“ nur mit Schätzung")
        XCTAssertFalse(bold.contains("kcal"  + "Low"), "eine Zahl, keine Spanne")
        XCTAssertEqual(Z2MealsTab.listTabs, [.all, .recent, .saved])
    }

    func testTextsExistInEveryLanguage() throws {
        for language in ["de", "en", "fr", "es", "it", "pt", "nl", "pl"] {
            let words: [String: String] = try source("Resources/\(language).lproj/Localizable.strings").propertyListFromStringsFileFormat()
            for key in ["start", "count.one", "count.few", "count.many", "dishes", "plan", "today"] {
                let text: String = try XCTUnwrap(words["z2b.meals." + key], "\(language) \(key)")
                XCTAssertFalse(text.isEmpty)
                XCTAssertFalse(text.contains("–") || text.contains("—"))
            }
        }
    }
}
