import XCTest
import SwiftUI
import PhotoCore
@testable import GainPlate

/// GP-0376: Neubau nach dem Entwurf (Zutaten-Seite, Zielbereich am Teller, Fortschritt auf einem Maßstab, Bezahlseite).
@MainActor
final class Z2Gp0376NeunTests: XCTestCase {
    private var root: URL { URL(fileURLWithPath: #filePath).deletingLastPathComponent().deletingLastPathComponent() }

    private func item(_ name: String, grams: Double, kcal: Double) -> MealItem {
        MealItem(name: name, grams: grams, kcal: kcal, protein: 0, carbs: 0, fat: 0)
    }

    // MARK: Zutaten

    func testItemsStandByCaloriesAndKeepTheirOrderWhenEqual() {
        let items = [item("A", grams: 100, kcal: 15), item("B", grams: 100, kcal: 300), item("C", grams: 100, kcal: 15)]
        XCTAssertEqual(Z2ItemAmounts.order(items), [1, 0, 2])
        XCTAssertTrue(Z2ItemAmounts.order([]).isEmpty)
    }

    func testRulerSnapsToFiveGramsAndStaysInBounds() {
        XCTAssertEqual(Z2ItemAmounts.ruled(from: 180, shift: -17, stepWidth: 17), 185, accuracy: 0.001, "nach links heißt mehr")
        XCTAssertEqual(Z2ItemAmounts.ruled(from: 180, shift: 34, stepWidth: 17), 170, accuracy: 0.001)
        XCTAssertEqual(Z2ItemAmounts.ruled(from: 10, shift: 5_000, stepWidth: 17), Z2ItemAmounts.minGrams, accuracy: 0.001)
        XCTAssertEqual(Z2ItemAmounts.ruled(from: 4_990, shift: -5_000, stepWidth: 17), Z2ItemAmounts.maxGrams, accuracy: 0.001)
        XCTAssertEqual(Z2ItemAmounts.ruled(from: 180, shift: 10, stepWidth: 0), 180, accuracy: 0.001)
        XCTAssertEqual(Z2ItemAmounts.stepped(122, up: true), 125, accuracy: 0.001)
        XCTAssertEqual(Z2ItemAmounts.stepped(122, up: false), 120, accuracy: 0.001)
        XCTAssertEqual(Z2ItemAmounts.stepped(5, up: false), 5, accuracy: 0.001)
    }

    /// Gezeigt wird die gegessene Menge; gespeichert die Menge der ganzen Portion.
    func testShownGramsBecomeAnEditOfTheWholePortion() throws {
        XCTAssertEqual(try XCTUnwrap(Z2ItemAmounts.edit(shown: 100, original: 180, amount: 0.5)), 200, accuracy: 0.001)
        XCTAssertNil(Z2ItemAmounts.edit(shown: 90, original: 180, amount: 0.5), "die geschätzte Menge ist keine Änderung")
    }

    func testCountAndEatenAreWholeSentences() {
        XCTAssertEqual(Z2ItemsPage.countText(1), T("gp376.items.count.one"))
        XCTAssertTrue(Z2ItemsPage.countText(8).contains("8"))
        XCTAssertEqual(Set(EatenShare.allCases.map { $0.short }).count, 4)
        XCTAssertEqual(Set(EatenShare.allCases.map { $0.spoken }).count, 4)
    }

    // MARK: Heute

    func testSentenceMentionsProteinOnlyWhenThePlanReachesIt() {
        XCTAssertTrue(Z2Intake.plannedReachesProtein(eaten: 91, planned: 46, goal: 119))
        XCTAssertFalse(Z2Intake.plannedReachesProtein(eaten: 60, planned: 46, goal: 119))
        XCTAssertFalse(Z2Intake.plannedReachesProtein(eaten: 125, planned: 46, goal: 119), "schon ohne das Geplante erreicht")
        XCTAssertFalse(Z2Intake.plannedReachesProtein(eaten: 91, planned: 46, goal: nil))
        let range = Z2TargetRange.Range(goal: .gain, need: 2_610, low: 2_740, high: 3_000, raisedByFloor: false)
        let values = Z2Intake.values(Z2Intake.values(goal: 2_840, eaten: 1_850, hasEstimates: false), range: range)
        XCTAssertEqual(Z2Intake.sentence(values, planned: [(kcal: 940, kind: .dinner)], reachesProtein: true),
                       .reached("gp374.planned.reaches.dinner.protein"))
        XCTAssertEqual(Z2Intake.sentence(values, planned: [(kcal: 300, kind: .dinner)], reachesProtein: true),
                       .band(low: 2_740, high: 3_000), "kein Versprechen, wenn die Kalorien nicht reichen")
        let over = Z2Intake.values(Z2Intake.values(goal: 2_840, eaten: 3_400, hasEstimates: false), range: range)
        XCTAssertEqual(Z2Intake.sentence(over, planned: [(kcal: 300, kind: .dinner)]), .over, "GP-0377: ein ruhiger Satz statt der Grenzen")
    }

    func testRangeLineEndsAtTheBandAndVanishesAboveIt() throws {
        let open = Z2PlateDay(segments: [], bandStart: 0.913, bandEnd: 1)
        let point = try XCTUnwrap(Z2PlateDayView.bandPoint(plate: open, side: 232))
        XCTAssertLessThan(point.x, 116)
        XCTAssertLessThan(point.y, 116)
        XCTAssertNil(Z2PlateDayView.bandPoint(plate: Z2PlateDay(segments: []), side: 232))
        var over = open
        over.countedLevel = .over
        XCTAssertNil(Z2PlateDayView.bandPoint(plate: over, side: 232))
    }

    /// GP-0378 (Auswahl des Inhabers 13.12., Punkt 2): Aus der Woche wird an Ort und Stelle der Monat, kein eigenes Blatt.
    /// Solange er offen ist, nennt der Titel den Monat, „OK“ steht im Kopf, und der Tag beginnt unter dem sichtbaren Bereich.
    func testMonthOpensInPlaceWithItsNameAsTitle() throws {
        let today = try String(contentsOf: root.appendingPathComponent("Sources/Views/NewTodayView.swift"), encoding: .utf8)
        XCTAssertFalse(today.contains("calendarSheet"), "kein eigenes Blatt")
        XCTAssertTrue(today.contains("titleOutside: Z2TodayHead.isOn()"))
        XCTAssertTrue(today.contains("if isCalendarOpen { calendarDone }"))
        XCTAssertTrue(today.contains(".frame(minHeight: Z2TodayHead.isOn() ? pageHeight : 0, alignment: .top)"))
        let day = try XCTUnwrap(Calendar.current.date(from: DateComponents(year: 2026, month: 12, day: 18)))
        XCTAssertEqual(Z2CalendarPanel.periodTitle(day, zoom: .month), day.formatted(.dateTime.month(.wide).year()))
        XCTAssertEqual(Z2CalendarPanel.periodTitle(day, zoom: .year), day.formatted(.dateTime.year()))
    }

    /// GP-0379 (Wahl des Inhabers 13.12., Punkt 3): Der runde Fotoknopf ragt etwas über die Leiste.
    func testCameraRisesAboveTheBar() throws {
        let shell = try String(contentsOf: root.appendingPathComponent("Sources/Views/RootView.swift"), encoding: .utf8)
        XCTAssertFalse(shell.contains("liftsScanButton"), "ab Werk ragt er über die Leiste")
        XCTAssertTrue(shell.contains("rimsScanButton: NewSurface.isOn"))
    }

    /// GP-0379: Eiweiß, Kohlenhydrate und Fett stehen auf „Heute“ alle drei; der Teller lässt ihnen auch auf niedrigen Bildschirmen Platz.
    func testTodayShowsAllThreeMacrosInTheFirstPicture() throws {
        XCTAssertEqual(Set(SurfaceStyle.current.macroOrder), [.protein, .carbs, .fat])
        let views = try String(contentsOf: root.appendingPathComponent("Sources/Views/Z2RangeViews.swift"), encoding: .utf8)
        let start = try XCTUnwrap(views.range(of: "private var brief: some View {"))
        let end = try XCTUnwrap(views.range(of: "private var full: some View {"))
        XCTAssertTrue(views[start.upperBound..<end.lowerBound].contains("ForEach(style.macroOrder, id: \\.self)"))
        XCTAssertEqual(Z2PlateDayView.side(isAccessibilitySize: false, screen: CGSize(width: 393, height: 852)), 280)
        XCTAssertEqual(Z2PlateDayView.side(isAccessibilitySize: false, screen: CGSize(width: 375, height: 812)), 240)
        XCTAssertEqual(Z2PlateDayView.side(isAccessibilitySize: false, screen: CGSize(width: 375, height: 667)), 200)
        XCTAssertEqual(Z2PlateDayView.side(isAccessibilitySize: true, screen: CGSize(width: 393, height: 852)), 286)
        // GP-0385: in den größten Stufen kleiner, damit „Zielbereich“ noch im ersten Bild steht.
        XCTAssertEqual(Z2PlateDayView.side(isAccessibilitySize: true, isLargest: true, screen: CGSize(width: 393, height: 852)), 184)
    }

    /// GP-0379 (Wahl des Inhabers 13.12., Punkt 6): seine Gruppennamen und die Zeile „Darstellung und Einheiten“.
    func testProfileUsesTheOwnersWords() throws {
        let url = root.appendingPathComponent("Resources/de.lproj/Localizable.strings")
        let words = try XCTUnwrap(NSDictionary(contentsOf: url) as? [String: String])
        XCTAssertEqual(words["gp356.profile.group.frequent"], "Oft gebraucht")
        XCTAssertEqual(words["gp356.profile.group.rare"], "Selten gebraucht")
        XCTAssertEqual(words["gp356.profile.group.legal"], "Rechtliches und Löschen")
        XCTAssertEqual(words["gp296.row.settings"], "Darstellung und Einheiten")
        let profile = try String(contentsOf: root.appendingPathComponent("Sources/Views/NewProfileView.swift"), encoding: .utf8)
        XCTAssertTrue(profile.contains("case .units: return (T(\"gp296.row.settings\")"))
    }

    /// GP-0380: Vier Mahlzeiten sind auch auf dem kleinen Teller vier Stücke (im Kalender fehlte das Curry).
    func testMiniPlateShowsEveryMealOfTheExampleDay() throws {
        let kcal: [Double] = try ["oats", "eggs", "tofu", "chickpeas"].map { try XCTUnwrap(ScreenshotSupport.plateDishes[$0]).kcal }
        let portions = kcal.map { Z2PlateDay.Portion(id: UUID(), name: "", kcal: $0, protein: 0) }
        let day = try XCTUnwrap(Z2PlateDay.make(portions: portions, shownEaten: 1_850, goal: 2_840, low: 2_740, high: 3_000))
        XCTAssertEqual(day.miniSegments, day.segments)
        XCTAssertEqual(day.miniSegments.map(\.id), portions.map(\.id))
    }

    /// Ab sieben Mahlzeiten: die fünf größten in der Reihenfolge des Tages, der Rest zusammen; die Fläche bleibt das Gegessene.
    func testMiniPlateJoinsOnlyTheSmallestOfManyMeals() throws {
        let portions = [300.0, 900, 100, 500, 400, 50, 350, 200].map { Z2PlateDay.Portion(id: UUID(), name: "", kcal: $0, protein: 0) }
        let day = try XCTUnwrap(Z2PlateDay.make(portions: portions, shownEaten: 2_800, goal: 3_000, low: 2_740, high: 3_000))
        let mini = day.miniSegments
        XCTAssertEqual(mini.count, Z2PlateDay.miniLimit)
        XCTAssertEqual(mini.dropLast().map(\.id), [0, 1, 3, 4, 6].map { portions[$0].id }, "in der Reihenfolge des Tages")
        XCTAssertEqual(mini.first?.start ?? 1, 0, accuracy: 0.0001)
        XCTAssertEqual(mini[1].length, day.segments[1].length, accuracy: 0.0001, "wahre Größe, nicht gestreckt")
        XCTAssertEqual(mini.last?.length ?? 0, 350.0 / 3_000, accuracy: 0.0001, "100, 50 und 200 zusammen")
        XCTAssertEqual(mini.last?.end ?? 0, day.eatenEnd, accuracy: 0.0001)
        for (one, next) in zip(mini, mini.dropFirst()) { XCTAssertEqual(one.end, next.start, accuracy: 0.0001) }
        XCTAssertEqual(day.segments.count, 8)
    }

    /// Links vom Teller wird es nach unten enger; auf halber Höhe berührt er den Rand.
    func testPlateEdgeLeavesLessRoomFurtherDown() {
        XCTAssertEqual(Z2IntakeCard.plateEdge(side: 280, y: 0), 140, accuracy: 0.001)
        XCTAssertGreaterThan(Z2IntakeCard.plateEdge(side: 280, y: 20), Z2IntakeCard.plateEdge(side: 280, y: 40))
        XCTAssertEqual(Z2IntakeCard.plateEdge(side: 280, y: 140), 0, accuracy: 0.001)
    }

    // MARK: Fortschritt

    private func examplePlan(start: Date) -> GainPlan {
        var plan = GainPlan.make(from: OnboardingAnswers(values: [
            "goal": "both", "sex": "male", "birthYear": "1995", "height": "182", "weight": "64.6", "target": "74",
            "activity": "medium", "trainingDays": "4", "edHistory": "no"
        ]), now: start)
        plan.weeklyGainKg = 0.2
        return plan
    }

    func testWeightPathNeedsAPlanAndAnAllowedForecast() throws {
        let start = Date(timeIntervalSince1970: 1_788_000_000)
        let now = start.addingTimeInterval(112 * 86_400)
        let points = [Z2ProgressTen.Point(date: start, kg: 64.6), Z2ProgressTen.Point(date: start.addingTimeInterval(56 * 86_400), kg: 66),
                      Z2ProgressTen.Point(date: now, kg: 67.8)]
        let plan = examplePlan(start: start)
        let path = try XCTUnwrap(Z2WeightPath.make(points: points, plan: plan, showsForecast: true, hasMonth: true, now: now))
        XCTAssertEqual(path.startKg, 64.6, accuracy: 0.001)
        XCTAssertEqual(path.currentKg, 67.8, accuracy: 0.001)
        XCTAssertEqual(path.goalKg, 74, accuracy: 0.001)
        XCTAssertEqual(path.goal.x, 1, accuracy: 0.0001)
        XCTAssertTrue(path.isRising)
        for point in path.trend + path.plan {
            XCTAssertTrue((-0.0001...1.0001).contains(point.x) && (-0.0001...1.0001).contains(point.y))
        }
        XCTAssertNil(Z2WeightPath.make(points: points, plan: plan, showsForecast: false, hasMonth: true, now: now), "Schutz")
        XCTAssertNil(Z2WeightPath.make(points: points, plan: plan, showsForecast: true, hasMonth: false, now: now))
        XCTAssertNil(Z2WeightPath.make(points: points, plan: nil, showsForecast: true, hasMonth: true, now: now))
        XCTAssertNil(Z2WeightPath.make(points: [points[0]], plan: plan, showsForecast: true, hasMonth: true, now: start))
        XCTAssertNil(Z2WeightPath.make(points: points, plan: plan, showsForecast: true, hasMonth: true, now: start.addingTimeInterval(2_000 * 86_400)),
                     "Zieltag vorbei: kein Weg in die Vergangenheit")
    }

    func testAxisLabelsMakeRoomForToday() {
        XCTAssertFalse(Z2WeightPath.edgeLabels(todayX: 40, width: 350).start)
        XCTAssertTrue(Z2WeightPath.edgeLabels(todayX: 40, width: 350).goal)
        XCTAssertTrue(Z2WeightPath.edgeLabels(todayX: 300, width: 350).start)
        XCTAssertFalse(Z2WeightPath.edgeLabels(todayX: 300, width: 350).goal)
    }

    func testDotsStayClearOfBothCircles() {
        let points = stride(from: 0.0, through: 100, by: 5).map { CGPoint(x: $0, y: 0) }
        let kept = Z2WeightDots.kept(points, from: .zero, to: CGPoint(x: 100, y: 0))
        XCTAssertEqual(kept.first?.x ?? 0, 20, accuracy: 0.001)
        XCTAssertEqual(kept.last?.x ?? 0, 85, accuracy: 0.001)
    }

    func testDaysInBandShowOnlyRatedDaysAtTheirRealHeight() {
        let day = Date(timeIntervalSince1970: 1_788_000_000)
        let days: [Z2ProgressBoard.MonthDay] = [
            Z2ProgressBoard.MonthDay(date: day, eaten: 2_800, level: nil, position: .inside),
            Z2ProgressBoard.MonthDay(date: day, eaten: nil, level: nil, position: nil),
            Z2ProgressBoard.MonthDay(date: day, eaten: 1_000, level: nil, position: nil),
            Z2ProgressBoard.MonthDay(date: day, eaten: 3_120, level: nil, position: .above)
        ]
        let dots = Z2DaysInBand.dots(days)
        XCTAssertEqual(dots.map { $0.id }, [0, 3], "heute und Tage ohne Wertung zählen nicht")
        let axis = Z2DaysInBand.Axis.make(eaten: dots.map { $0.eaten }, low: 2_740, high: 3_000)
        XCTAssertEqual(axis, Z2DaysInBand.Axis(low: 2_520, high: 3_220), "mindestens 220 kcal nach beiden Seiten")
        XCTAssertEqual(axis.share(3_220), 0, accuracy: 0.0001)
        XCTAssertEqual(axis.share(2_520), 1, accuracy: 0.0001)
        XCTAssertEqual(axis.share(0), 1, accuracy: 0.0001)
        XCTAssertEqual(Z2DaysInBand.Axis.make(eaten: [200], low: 2_740, high: 3_000).low, 1_840, accuracy: 0.001,
                       "ein fast leerer Tag drückt das Band nicht zusammen")
    }

    func testAverageNamesWhatIsLeftOrMissing() {
        let more = Z2ProgressBoard.Balance(intake: 2_830, expenditure: 2_610)
        let less = Z2ProgressBoard.Balance(intake: 2_400, expenditure: 2_610)
        XCTAssertEqual(Z2WeekAverageRows.difference(more, goal: .gain).key, "gp376.average.left")
        XCTAssertTrue(Z2WeekAverageRows.difference(more, goal: .gain).value.hasPrefix("+"))
        XCTAssertEqual(Z2WeekAverageRows.difference(less, goal: .gain).key, "gp376.average.short")
        XCTAssertFalse(Z2WeekAverageRows.difference(less, goal: .gain).value.hasPrefix("−"), "„Fehlt“ steht schon da")
        XCTAssertEqual(Z2WeekAverageRows.difference(less, goal: nil).key, "gp376.average.difference")
        XCTAssertTrue(Z2WeekAverageRows.difference(less, goal: nil).value.hasPrefix("−"))
        XCTAssertFalse(Z2WeekAverageRows.hasContent(eaten: nil, balance: nil, bmi: nil))
        XCTAssertTrue(Z2WeekAverageRows.hasContent(eaten: nil, balance: nil, bmi: 20.5))
    }

    // MARK: Texte

    func testLimitsStandInTheFreeNoteInEveryLanguage() throws {
        for language in AppLanguage.supported {
            let url = root.appendingPathComponent("Resources/\(language).lproj/Localizable.strings")
            let words = try String(contentsOf: url, encoding: .utf8).propertyListFromStringsFileFormat()
            let note: String = try XCTUnwrap(words["gp376.pay.free"], language)
            XCTAssertTrue(note.contains("%1$d") && note.contains("%2$d"), language)
            for key in Z2Intake.keys { XCTAssertNotNil(words[key], "\(language) \(key)") }
            XCTAssertNotNil(words["gp376.items.count.one"], language)
        }
    }
}
