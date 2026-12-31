import XCTest
import SwiftUI
import UIKit
import PhotoCore
@testable import GainPlate

/// GP-0374 (25.12.2026): Entwurf „Dein Tag auf einem Teller“. Geprüft wird die Wirkung: Geplantes zählt nicht als gegessen,
/// Teller, Satz und Legende sagen dasselbe, und die Beispielwerte der Bildschirmfotos passen zusammen.
@MainActor
final class Z2Gp0374EntwurfTests: XCTestCase {
    private var root: URL { URL(fileURLWithPath: #filePath).deletingLastPathComponent().deletingLastPathComponent() }

    private func portion(_ kcal: Double) -> Z2PlateDay.Portion { Z2PlateDay.Portion(id: UUID(), name: "Essen", kcal: kcal, protein: 0) }

    // MARK: Teller

    /// Das Foto deckt sein Stück bei jedem Winkel ganz: Ecke, Rand und beide Kanten liegen im Quadrat.
    func testPhotoAlwaysCoversItsPiece() {
        for degrees in stride(from: 1.0, through: 360, by: 1) {
            let fit = Z2PlateDay.fit(degrees: degrees)
            let half: Double = min(degrees, 360) / 2 * .pi / 180
            for step in 0...20 {
                let angle: Double = -half + 2 * half * Double(step) / 20
                for radius in [0.0, 0.5, 1.0] {
                    // Auf der Winkelhalbierenden gemessen; das Quadrat darf gedreht liegen, darum zählt der Abstand.
                    let x: Double = cos(angle) * radius - fit.distance
                    let y: Double = sin(angle) * radius
                    XCTAssertLessThanOrEqual((x * x + y * y).squareRoot(), fit.half + 0.000_1, "\(degrees)° \(angle) \(radius)")
                }
            }
        }
    }

    func testPlannedFoodIsDrawnButNeverCounted() throws {
        let day = try XCTUnwrap(Z2PlateDay.make(portions: [portion(1_850)], shownEaten: 1_850, goal: 2_840, low: 2_740, high: 3_000,
                                                planned: [portion(940)]))
        XCTAssertEqual(day.segments.count, 1)
        XCTAssertEqual(day.planned.count, 1)
        XCTAssertEqual(day.eatenEnd, 1_850 / 3_000, accuracy: 0.0001)
        XCTAssertEqual(day.planned[0].start, day.eatenEnd, accuracy: 0.0001, "liegt hinter dem Gegessenen")
        XCTAssertEqual(day.level, .below, "geplant zählt nicht")
    }

    func testLevelMatchesTheBand() throws {
        func level(_ kcal: Double) throws -> Z2PlateDay.Level? {
            try XCTUnwrap(Z2PlateDay.make(portions: [portion(kcal)], shownEaten: kcal, goal: 2_840, low: 2_740, high: 3_000)).level
        }
        XCTAssertEqual(try level(2_739), .below)
        XCTAssertEqual(try level(2_740), .inside)
        XCTAssertEqual(try level(3_000), .inside)
        XCTAssertEqual(try level(3_001), .over)
        var unrated = try XCTUnwrap(Z2PlateDay.make(portions: [portion(2_800)], shownEaten: 2_800, goal: 2_840, low: 2_740, high: 3_000))
        unrated.isRated = false
        XCTAssertNil(unrated.level, "Schutzfall und unvollständige Tage werden nicht gewertet")
    }

    /// GP-0380: Der Rand bleibt bis zum Ende des Zielbereichs grün, der Überschuss schließt orange an, so lang wie sein Stück.
    func testWhatIsOverTheBandFollowsTheGreenRim() throws {
        let day = try XCTUnwrap(Z2PlateDay.make(portions: [portion(1_500), portion(1_300), portion(600)], shownEaten: 3_400,
                                                goal: 2_840, low: 2_740, high: 3_000))
        let bandEnd = try XCTUnwrap(day.bandEnd)
        let excess = try XCTUnwrap(day.excess)
        XCTAssertEqual(day.level, .over)
        XCTAssertEqual(try XCTUnwrap(day.overKcal), 400, accuracy: 0.001)
        XCTAssertEqual(excess.start, bandEnd, accuracy: 0.0001)
        XCTAssertEqual(excess.end, day.eatenEnd, accuracy: 0.0001)
        XCTAssertEqual(excess.length, 400 / 3_400, accuracy: 0.0001)
        let rim = try XCTUnwrap(Z2PlateRing.overRim(plate: day, side: 280))
        XCTAssertEqual(rim.green.lowerBound, 0, accuracy: 0.02)
        XCTAssertLessThan(rim.green.upperBound, bandEnd)
        XCTAssertGreaterThan(rim.over.lowerBound, bandEnd, "zwischen Grün und Orange bleibt eine Fuge")
        XCTAssertEqual(rim.over.lowerBound - rim.green.upperBound, 0, accuracy: 0.03, "Orange schließt direkt an")
        XCTAssertEqual(rim.over.upperBound, 1, accuracy: 0.02)
        let feast = try XCTUnwrap(Z2PlateDay.make(portions: [portion(9_000)], shownEaten: 9_000, goal: 2_840, low: 2_740, high: 3_000))
        XCTAssertLessThanOrEqual(try XCTUnwrap(Z2PlateRing.overRim(plate: feast, side: 280)).over.upperBound, 1, "höchstens einmal herum")
        let slight = try XCTUnwrap(Z2PlateDay.make(portions: [portion(3_010)], shownEaten: 3_010, goal: 2_840, low: 2_740, high: 3_000))
        let dot = try XCTUnwrap(Z2PlateRing.overRim(plate: slight, side: 280))
        XCTAssertLessThan(dot.over.lowerBound, dot.over.upperBound, "auch ein kleiner Überschuss bleibt sichtbar")
        XCTAssertLessThan(dot.over.upperBound, 1)
        XCTAssertLessThan(dot.green.upperBound, dot.over.lowerBound)
        XCTAssertEqual(day.segments.count, 3, "antippen und vorlesen: weiter alle Mahlzeiten")

        let inside = try XCTUnwrap(Z2PlateDay.make(portions: [portion(2_900)], shownEaten: 2_900, goal: 2_840, low: 2_740, high: 3_000))
        XCTAssertNil(inside.excess)
        XCTAssertNil(inside.overKcal)
        XCTAssertNil(Z2PlateRing.overRim(plate: inside, side: 280))
        var unrated: Z2PlateDay = day
        unrated.isRated = false
        XCTAssertNil(Z2PlateRing.overRim(plate: unrated, side: 280))
        XCTAssertNil(unrated.excess, "nicht gewertete Tage zeigen keinen Überschuss")
    }

    // MARK: Der eine Satz

    func testSentenceOnlyPromisesWhatThePlanReaches() {
        let range = Z2TargetRange.Range(goal: .gain, need: 2_610, low: 2_740, high: 3_000, raisedByFloor: false)
        func values(_ eaten: Double) -> Z2Intake.Values {
            Z2Intake.values(Z2Intake.values(goal: 2_840, eaten: eaten, hasEstimates: false), range: range)
        }
        XCTAssertEqual(Z2Intake.sentence(values(1_850), planned: [(kcal: 940, kind: .dinner)]), .reached("gp374.planned.reaches.dinner"))
        XCTAssertEqual(Z2Intake.sentence(values(1_850), planned: [(kcal: 400, kind: .dinner), (kcal: 540, kind: .snack)]),
                       .reached("gp374.planned.reaches"))
        XCTAssertEqual(Z2Intake.sentence(values(1_850), planned: [(kcal: 300, kind: .dinner)]), .band(low: 2_740, high: 3_000), "reicht nicht")
        XCTAssertEqual(Z2Intake.sentence(values(1_850), planned: [(kcal: 1_500, kind: .dinner)]), .band(low: 2_740, high: 3_000), "zu viel")
        XCTAssertEqual(Z2Intake.sentence(values(2_790)), .inside(low: 2_740, high: 3_000))
        XCTAssertNil(Z2Intake.sentence(Z2Intake.values(goal: 2_840, eaten: 100, hasEstimates: false)), "ohne Bereich kein Satz")
        XCTAssertEqual(values(1_850).remaining, 890, accuracy: 0.001)
    }

    // MARK: Legende und Kalender

    func testLegendCountsOnlyFinishedDays() throws {
        let calendar = Calendar.current
        let today = calendar.startOfDay(for: .now)
        func day(_ ago: Int) throws -> Date { try XCTUnwrap(calendar.date(byAdding: .day, value: -ago, to: today)) }
        let counts = Z2LevelLegend.Counts.make([(try day(0), .below), (try day(1), .inside), (try day(2), .over), (try day(3), .inside),
                                                (try day(4), nil)])
        XCTAssertEqual(counts, Z2LevelLegend.Counts(inside: 2, below: 0, over: 1), "der laufende Tag zählt noch nicht")
    }

    func testWholeMonthEndsWithTheMonth() throws {
        var calendar = Calendar(identifier: .gregorian)
        calendar.timeZone = try XCTUnwrap(TimeZone(identifier: "Europe/Berlin"))
        let first = try XCTUnwrap(calendar.date(from: DateComponents(year: 2026, month: 12, day: 1)))
        let days: [Z2ProgressBoard.MonthDay] = try (0..<22).map { offset in
            Z2ProgressBoard.MonthDay(date: try XCTUnwrap(calendar.date(byAdding: .day, value: offset, to: first)), eaten: 2_800, level: nil, position: nil)
        }
        let whole = Z2MonthCells.whole(days, month: first, calendar: calendar)
        XCTAssertEqual(whole.count, 31)
        XCTAssertNil(whole.last?.eaten, "künftige Tage ohne Wert")
        XCTAssertEqual(Set(whole.map(\.date)).count, 31)
    }

    // MARK: Fortschritt

    /// GP-0375: Anfang und Ende der Kurve liegen genau auf den gewogenen Zahlen, die daneben stehen.
    func testWeightCurveStartsAndEndsAtTheWeighedValues() throws {
        let start = Date(timeIntervalSince1970: 1_788_000_000)
        let points = [Z2ProgressTen.Point(date: start, kg: 64.6), Z2ProgressTen.Point(date: start.addingTimeInterval(56 * 86_400), kg: 66.0),
                      Z2ProgressTen.Point(date: start.addingTimeInterval(112 * 86_400), kg: 67.8)]
        let places = Z2WeightHeadline.place(points)
        XCTAssertEqual(places.count, 3)
        let first = try XCTUnwrap(places.first), last = try XCTUnwrap(places.last)
        XCTAssertEqual(first.x, 0, accuracy: 0.0001)
        XCTAssertEqual(first.y, 1, accuracy: 0.0001)
        XCTAssertEqual(last.x, 1, accuracy: 0.0001)
        XCTAssertEqual(last.y, 0, accuracy: 0.0001)
        XCTAssertTrue(Z2WeightHeadline.place([]).isEmpty)
        XCTAssertTrue(Z2WeightHeadline.place([points[0], points[0]]).allSatisfy { $0.x.isFinite && $0.y.isFinite })
    }

    // MARK: Ergebnis

    func testFigureSplitsInEveryNotation() {
        let approx = Z2FigureParts.split("ca. 1.850 kcal")
        XCTAssertEqual(approx.lead, "ca. ")
        XCTAssertEqual(approx.number, "1.850")
        XCTAssertEqual(approx.unit, "kcal")
        let after = Z2FigureParts.split("620 kcal environ")
        XCTAssertEqual(after.number, "620")
        XCTAssertEqual(after.unit, "kcal environ")
        XCTAssertEqual(Z2FigureParts.split("–").number, "–", "ohne Zahl bleibt der Text")
    }

    func testEatenShareNamesAreShortAndSpoken() {
        XCTAssertEqual(EatenShare.allCases, [.all, .threeQuarters, .half, .custom])
        XCTAssertEqual(EatenShare.threeQuarters.short, "¾")
        XCTAssertEqual(EatenShare.threeQuarters.spoken, T("gp374.eaten.threeQuarters"), "vorgelesen in Worten, nicht als Bruch")
        XCTAssertNotEqual(EatenShare.half.spoken, "½")
        XCTAssertEqual(Set(EatenShare.allCases.map(\.short)).count, 4)
    }

    // MARK: Willkommen und Bezahlseite

    func testWelcomePlateFillsMealByMeal() throws {
        let all = Z2PaywallHero.welcomeMeals.count
        let counts = WelcomeDemo.Step.allCases.map { WelcomeDemoView.count(at: $0, of: all) }
        XCTAssertEqual(counts, counts.sorted())
        XCTAssertEqual(counts.last, all)
        XCTAssertGreaterThan(counts.first ?? 0, 0, "nie ein leerer erster Eindruck")
        let plate = try XCTUnwrap(Z2PaywallHero.welcomePlate())
        XCTAssertEqual(WelcomeDemoView.shown(plate, at: WelcomeDemo.initialStep(reduceMotion: true)).segments.count, all,
                       "ohne Bewegung gleich der ganze Teller")
    }

    /// Der Satz auf „Willkommen“ nennt Testdauer und Verlängerung; ein Foto ist nirgends „gratis“ ohne diesen Zusatz.
    func testWelcomeNamesTheRenewingSubscription() throws {
        // GP-0376: „danach Abo, bis du kündigst“.
        let words: [String: String] = ["de": "bis du kündigst", "en": "until you cancel", "fr": "tu le résilies", "es": "la canceles",
                                       "it": "disdici", "pt": "cancelares", "nl": "tot je opzegt", "pl": "nie zrezygnujesz"]
        XCTAssertEqual(Set(words.keys), Set(AppLanguage.supported))
        for (language, word) in words {
            let url = root.appendingPathComponent("Resources/\(language).lproj/Localizable.strings")
            let table: [String: String] = try String(contentsOf: url, encoding: .utf8).propertyListFromStringsFileFormat()
            let text = try XCTUnwrap(table["gp374.welcome.price"], language)
            XCTAssertTrue(text.contains(word), text)
            XCTAssertTrue(text.contains("\(Recipe.config.subscriptions.trialDays)"), text)
        }
    }

    /// Teller, Titel und Satz passen immer über den Fuß; der Teller gibt nach, nie der Text.
    func testWelcomePlateLeavesRoomForTheSentence() {
        let large = Z2WelcomeFit.make(room: 640, texts: 220, details: 120, width: 353)
        XCTAssertTrue(large.showsAll)
        XCTAssertEqual(large.side, 300, accuracy: 0.001)
        // Lange Sprache: der Datenschutz-Satz rollt, der Titel mit Erklärung bleibt ganz auf der ersten Seite.
        let long = Z2WelcomeFit.make(room: 560, texts: 290, details: 140, width: 353)
        XCTAssertFalse(long.showsAll)
        XCTAssertEqual(long.side + 290, 560, accuracy: 0.001)
        XCTAssertEqual(Z2WelcomeFit.make(room: 200, texts: 290, details: 140, width: 353).side, Z2WelcomeFit.smallest)
        XCTAssertEqual(Z2WelcomeFit.make(room: 1_200, texts: 200, details: 120, width: 980).side, Z2WelcomeFit.largest)
        XCTAssertEqual(Z2WelcomeFit.make(room: 1_200, texts: 200, details: 120, width: 980, largest: Z2WelcomeFit.boldLargest).side, 300)
    }

    // MARK: Farben

    /// Bogen und Rand (Bedeutung) sind auf jedem Grund erkennbar; „darüber“ steht nie nur als Farbe da (Strich und Zahl).
    func testPlateColoursAreVisible() {
        for style in [UIUserInterfaceStyle.light, .dark] {
            let ground = SurfaceStyle.stage2Chalk.background.color
            XCTAssertGreaterThanOrEqual(Theme.contrast(Z2PlateTone.range.color, ground, style: style), 3)
            XCTAssertGreaterThanOrEqual(Theme.contrast(Z2PlateTone.range.color, Z2PlateTone.porcelain.color, style: style), 3)
            XCTAssertGreaterThanOrEqual(Theme.contrast(SurfaceStyle.stage2Chalk.primaryText.color, Z2PlateTone.piece.color, style: style), 4.5,
                                        "Name auf einem Stück ohne Foto")
            XCTAssertGreaterThanOrEqual(Theme.contrast(Z2PlateTone.onOver.color, Z2PlateTone.over.color, style: style), 4.5,
                                        "Zahl auf dem Überschuss")
        }
    }

    // MARK: Beispielbestand der Bildschirmfotos

    func testExampleDataFitsTogether() throws {
        let sums: [Double] = ScreenshotSupport.platePast.map { $0.reduce(0) { $0 + $1.1 } }
        XCTAssertEqual(sums.count, 21)
        XCTAssertEqual(sums.filter { (2_740...3_000).contains($0) }.count, 15)
        XCTAssertEqual(sums.filter { $0 < 2_740 }.count, 4)
        XCTAssertEqual(sums.filter { $0 > 3_000 }.count, 2)
        XCTAssertEqual(sums.suffix(7).reduce(0, +) / 7, 2_830, accuracy: 0.5)
        for part in ScreenshotSupport.platePast.joined() { XCTAssertNotNil(ScreenshotSupport.plateDishes[part.0], part.0) }
        let today = try ["oats", "eggs", "tofu", "chickpeas"].map { try XCTUnwrap(ScreenshotSupport.plateDishes[$0]).kcal }.reduce(0, +)
        XCTAssertEqual(today, 1_850)
        // GP-0376: Die Tage sind auf ihre Summe gestreckt; heute und das Ergebnis des Beispielfotos haben dieselben kcal.
        XCTAssertEqual(sums, ScreenshotSupport.platePastSums)
        for part in ScreenshotSupport.platePast.joined() { XCTAssertGreaterThan(part.1, 0, part.0) }
        let demo = try XCTUnwrap(Bundle.main.url(forResource: "DemoMeal", withExtension: "json"))
        let result = try JSONDecoder().decode(MealAnalysis.self, from: Data(contentsOf: demo))
        XCTAssertEqual(result.total.kcal, ScreenshotSupport.plateDishes["tofu"]?.kcal)
        XCTAssertEqual(ScreenshotSupport.plateWeights.count, ScreenshotSupport.plateWeeks + 1)
        XCTAssertEqual(ScreenshotSupport.plateWeights.first, ScreenshotSupport.plateStartKg)
        XCTAssertEqual(ScreenshotSupport.plateWeights.last, ScreenshotSupport.plateNowKg)
        let need = try XCTUnwrap(Z2TargetRange.range(goal: .gain, needKcal: 2_612, floorKcal: 1_800, protection: false, preset: .research))
        XCTAssertEqual(need.low, 2_740)
        XCTAssertEqual(need.high, 3_000)
        XCTAssertNil(ScreenshotSupport.plateDay, "ohne Startargument keine Beispieldaten")
    }

    func testDemoResultIsTranslatedAndKeepsItsNumbers() throws {
        let url = try XCTUnwrap(Bundle.main.url(forResource: "DemoMeal", withExtension: "json"))
        let data = try Data(contentsOf: url)
        let original = try JSONDecoder().decode(MealAnalysis.self, from: data)
        let shown = try JSONDecoder().decode(MealAnalysis.self, from: MealAnalysis.localizedDemo(data))
        XCTAssertEqual(shown.mealName, T("gp374.shot.tofu"))
        XCTAssertEqual(shown.total, original.total)
        XCTAssertEqual(shown.items.map(\.kcal), original.items.map(\.kcal))
        XCTAssertEqual(shown.hiddenFat, original.hiddenFat)
        XCTAssertEqual(MealAnalysis.localizedDemo(Data("kaputt".utf8)), Data("kaputt".utf8))
    }

    // MARK: Startargumente

    /// Der Kamera-Schalter wirkt nur in einem Fotolauf; für Nutzer bleiben Premium-Prüfung und Tagesgrenze.
    func testCameraPreviewNeedsAScreenshotRun() throws {
        let name = "gp374.camera"
        let defaults = try XCTUnwrap(UserDefaults(suiteName: name))
        defer { defaults.removePersistentDomain(forName: name) }
        XCTAssertFalse(ScreenshotSupport.showsCameraPreview(defaults: defaults))
        defaults.set(true, forKey: "shotCameraPreview")
        XCTAssertFalse(ScreenshotSupport.showsCameraPreview(defaults: defaults))
        defaults.set(2, forKey: "shotStage")
        XCTAssertTrue(ScreenshotSupport.showsCameraPreview(defaults: defaults))
    }

    /// Die Lage des Blatts meldet nur ein Teil der Seite; die übrigen dürfen sie nicht überschreiben.
    func testSheetTopKeepsTheMeasuredValue() {
        var value: CGFloat = 120
        Z2SheetTop.reduce(value: &value) { Z2SheetTop.defaultValue }
        XCTAssertEqual(value, 120)
    }

    func testScrollTargetsAreKnown() {
        XCTAssertEqual(Z2StoreShots.todayScroll("eaten")?.id, Z2StoreShots.eatenScrollID)
        XCTAssertEqual(Z2StoreShots.todayScroll("intake")?.anchor, .bottom)
        XCTAssertEqual(Z2StoreShots.todayScroll("planned")?.id, Z2StoreShots.plannedScrollID)
        XCTAssertEqual(Z2StoreShots.todayScroll("week")?.id, Z2StoreShots.weekScrollID)
        XCTAssertNil(Z2StoreShots.todayScroll("meals"))
        XCTAssertNil(Z2StoreShots.todayScroll(nil))
        XCTAssertEqual(Z2StoreShots.progressScrollID("strips"), "strips")
    }
}
