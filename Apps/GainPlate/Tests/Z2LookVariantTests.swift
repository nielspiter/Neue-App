import SwiftUI
import XCTest
import PhotoCore
@testable import GainPlate

/// Neue Gestaltung zum Testen (`LookVariant`): Schalter, Zahl am großen Teller, Heute-Zeichen, Foto und Zahl
/// des Ergebnisses, Bezahlseite; dazu die
/// Nachbesserungen aus dem Blindvergleich (Satz ohne Worttrennung, Abstand der Stücke) und die Probezeit von 7 Tagen.
@MainActor
final class Z2LookVariantTests: XCTestCase {
    private var root: URL { URL(fileURLWithPath: #filePath).deletingLastPathComponent().deletingLastPathComponent() }

    private func table(_ language: String) throws -> [String: String] {
        let url = root.appendingPathComponent("Resources/\(language).lproj/Localizable.strings")
        return try String(contentsOf: url, encoding: .utf8).propertyListFromStringsFileFormat()
    }

    private func plate(_ kcal: [Double], planned: [Double] = [], goal: Double = 3_000) throws -> Z2PlateDay {
        func portion(_ value: Double) -> Z2PlateDay.Portion { Z2PlateDay.Portion(id: UUID(), name: "x", kcal: value, protein: 0) }
        return try XCTUnwrap(Z2PlateDay.make(portions: kcal.map(portion), shownEaten: kcal.reduce(0, +), goal: goal, low: 2_740,
                                             high: 3_000, planned: planned.map(portion)))
    }

    // MARK: Schalter

    func testClassicIsTheDefaultAndNothingShowsInTheStore() {
        XCTAssertEqual(LookVariant.resolve(stored: nil, isTestBuild: true, usesChalk: true), .classic)
        XCTAssertEqual(LookVariant.resolve(stored: "unbekannt", isTestBuild: true, usesChalk: true), .classic)
        XCTAssertEqual(LookVariant.resolve(stored: "bold", isTestBuild: true, usesChalk: true), .bold)
        XCTAssertEqual(LookVariant.resolve(stored: "bold", isTestBuild: false, usesChalk: true), .classic, "nie im App Store")
        XCTAssertEqual(LookVariant.resolve(stored: "bold", isTestBuild: true, usesChalk: false), .classic)
        XCTAssertFalse(Z2Preview.isShown(receiptName: "receipt", debug: false))
        XCTAssertTrue(AppDataWipe.namedKeys.contains(LookVariant.defaultsKey))
    }

    func testSwitchHasWordsInEveryLanguage() throws {
        for language in ["de", "en", "fr", "es", "it", "pt", "nl", "pl"] {
            let words = try table(language)
            for key in ["look.test.title", "look.test.classic", "look.test.bold"] {
                XCTAssertFalse(try XCTUnwrap(words[key], "\(language) \(key)").isEmpty)
            }
        }
    }

    // MARK: Teller auf „Heute“

    func testPlateKeepsThePageMarginAndLeavesRoomForTheNutrients() {
        XCTAssertEqual(Z2BoldPlateLayout.radius(screen: CGSize(width: 420, height: 912)), 190, accuracy: 0.1)
        XCTAssertEqual(Z2BoldPlateLayout.radius(screen: CGSize(width: 390, height: 844)), 163.5, accuracy: 0.1)
        XCTAssertEqual(Z2BoldPlateLayout.radius(screen: CGSize(width: 375, height: 667)), 115, accuracy: 0.1)
        XCTAssertGreaterThanOrEqual(Z2BoldPlateLayout.radius(screen: CGSize(width: 320, height: 568)), 100)
        XCTAssertLessThan(Z2BoldPlateLayout.radius(screen: CGSize(width: 390, height: 844), bodySize: 23), 163, "große Schrift braucht Platz")
        for size in [CGSize(width: 420, height: 912), CGSize(width: 375, height: 812), CGSize(width: 375, height: 667)] {
            let side: CGFloat = Z2BoldPlateLayout.radius(screen: size) * 2
            XCTAssertLessThanOrEqual(side, size.width - 40)
            XCTAssertGreaterThan(side, Z2PlateDayView.side(isAccessibilitySize: false, screen: size), "größer als bisher")
        }
    }

    /// Die Zahl steht immer in der weißen Mitte, in jeder Sprache und Einheit, auch auf dem kleinsten iPhone und mit großer Schrift.
    func testNumberAlwaysFitsIntoTheMiddle() throws {
        for language in ["de", "en", "fr", "es", "it", "pt", "nl", "pl"] {
            let texts = try table(language)
            for key in ["gp374.plate.toRange", "gp374.plate.eaten", "gp370.plate.left", "gp370.plate.over", "gp371.plate.over"] {
                let words: String = try XCTUnwrap(texts[key], "\(language) \(key)")
                for radius in [CGFloat(100), 120, 171, 190] {
                    for wordSize in [CGFloat(14), 17, 23] {
                        let fit = Z2BoldPlateLayout.number("11.340", words: words, radius: radius, wordSize: wordSize)
                        let room: CGFloat = radius * Z2BoldPlateLayout.center
                        XCTAssertGreaterThanOrEqual(fit.wordSize, 11)
                        let font: UIFont = .systemFont(ofSize: fit.wordSize)
                        let box = CGSize(width: fit.wordWidth, height: .greatestFiniteMagnitude)
                        let lines: CGRect = (words as NSString).boundingRect(with: box, options: .usesLineFragmentOrigin,
                                                                             attributes: [.font: font], context: nil)
                        XCTAssertLessThan((fit.numberSize * 1.05 + lines.height) / 2, room, "\(language) \(key) \(radius)")
                    }
                }
            }
        }
        let usual = Z2BoldPlateLayout.number("1.240", words: "kcal bis zum Zielbereich", radius: 190, wordSize: 17)
        XCTAssertGreaterThanOrEqual(usual.numberSize, 50, "die eine große Zahl")
        XCTAssertGreaterThanOrEqual(usual.wordSize, 15)
    }

    func testPieceWordsStayBetweenMiddleAndRim() {
        let word = Z2BoldPlateLayout.word("Porridge mit Banane", from: 0, to: 0.25, radius: 190)
        XCTAssertNotEqual(word?.text, "Porridge mit Banane", "der ganze Name reicht in die Mitte")
        XCTAssertNil(Z2BoldPlateLayout.word("Porridge", from: 0, to: 0.03, radius: 190), "zu schmales Stück")
        XCTAssertNil(Z2BoldPlateLayout.word("  ", from: 0, to: 0.5, radius: 190))
        XCTAssertEqual(Z2BoldPlateLayout.word("Ei", from: 0, to: 0.25, radius: 190)?.text, "Ei")
        XCTAssertFalse(Z2BoldPlateLayout.fits(CGSize(width: 60, height: 16), at: .zero, from: 0, to: 1, inner: 90, outer: 150))
    }

    /// „Zielbereich“ steht einmal am großen Teller, in seiner Mitte: „kcal bis zum Zielbereich“.
    func testRangeIsNamedInTheMiddleOfThePlate() throws {
        let open = Z2Intake.Values(goal: 2_870, eaten: 1_500, hasEstimates: false, rangeLow: 2_740, rangeHigh: 3_000)
        XCTAssertEqual(Z2Intake.plateLabelKey(open), "gp374.plate.toRange")
        XCTAssertEqual(try table("de")["gp374.plate.toRange"], "kcal bis zum Zielbereich")
    }

    /// Das Zeichen für heute folgt dem Stand; vergangene Tage behalten ihre Wertung.
    func testTodaySignFollowsTheDay() {
        XCTAssertEqual(Z2BoldDaySign.look(has: false, level: nil, isToday: true, progress: 0), .empty)
        XCTAssertEqual(Z2BoldDaySign.look(has: true, level: .below, isToday: true, progress: 0.5), .arc(0.5))
        XCTAssertEqual(Z2BoldDaySign.look(has: true, level: .below, isToday: true, progress: 0.01), .arc(0.08))
        XCTAssertEqual(Z2BoldDaySign.look(has: true, level: nil, isToday: true, progress: 1), .arc(0.95))
        XCTAssertEqual(Z2BoldDaySign.look(has: true, level: .inside, isToday: true, progress: 1), .rated(.inside))
        XCTAssertEqual(Z2BoldDaySign.look(has: true, level: .over, isToday: true, progress: 1), .rated(.over))
        XCTAssertEqual(Z2BoldDaySign.look(has: true, level: nil, isToday: true, progress: nil), .dot, "Schutzfall: keine Wertung, kein Anteil")
        XCTAssertEqual(Z2BoldDaySign.look(has: true, level: .below, isToday: false, progress: nil), .rated(.below))
    }

    func testOpenBandCoversTheTargetRange() throws {
        let day: Z2PlateDay = try plate([530])
        let part = try XCTUnwrap(Z2BoldPlate.openBand(day))
        XCTAssertGreaterThan(part.lowerBound, try XCTUnwrap(day.bandStart))
        XCTAssertLessThan(part.upperBound, try XCTUnwrap(day.bandEnd))
        XCTAssertNil(Z2BoldPlate.openBand(Z2PlateDay(segments: [], bandStart: nil, bandEnd: nil)))
    }

    // MARK: Ergebnis und Bezahlseite

    func testPhotoTakesTheRoomTheTextLeaves() {
        XCTAssertEqual(MealResultView.boldPhotoHeight(pageBottom: 798, head: 392), 362)
        XCTAssertGreaterThan(MealResultView.boldPhotoHeight(pageBottom: 798, head: 392), MealResultView.sheetPhotoHeight(pageBottom: 798))
        XCTAssertEqual(MealResultView.boldPhotoHeight(pageBottom: 587, head: 400), 150, "iPhone SE: die Nährwerte gehen vor")
        XCTAssertEqual(MealResultView.boldPhotoHeight(pageBottom: 0, head: 0), MealResultView.photoHeight)
        XCTAssertEqual(MealResultView.boldPhotoHeight(pageBottom: 1_200, head: 290), 400)
        XCTAssertLessThan(MealResultView.boldPlateSide(screenWidth: 420), MealResultView.plateSide)
    }

    /// Das neue Stück bleibt mit seiner weißen Kante im Platz, den die Seite ihm lässt, wohin es auch zeigt, und ist so groß wie bisher.
    func testNewPieceStaysInsideThePageMargin() {
        for width in [CGFloat(375), 390, 440] {
            let side: CGFloat = MealResultView.boldPlateSide(screenWidth: width)
            let scale: CGFloat = MealResultView.boldPulledScale
            let reach: CGFloat = Z2PlateRing.foodRadius(side: side) * scale
            let edge: CGFloat = Z2PlateRing.pulledEdge(side: side) / 2 * scale
            for start in stride(from: 0.0, through: 0.8, by: 0.05) {
                let end: Double = start + 0.2
                let over: EdgeInsets = Z2PlateRing.pulledOverhang(from: start, to: end, side: side,
                                                                  distance: MealResultView.boldPullDistance, scale: scale)
                let way: CGPoint = Z2PlateRing.point(turn: (start + end) / 2, distance: MealResultView.boldPullDistance, middle: 0)
                for step in 0...40 {
                    let turn: Double = start + 0.2 * Double(step) / 40
                    let rim: CGPoint = Z2PlateRing.point(turn: turn, distance: reach, middle: 0)
                    XCTAssertLessThanOrEqual(rim.x + way.x + edge, side / 2 + over.trailing + 0.01, "\(width) \(turn)")
                    XCTAssertLessThanOrEqual(-(rim.x + way.x) + edge, side / 2 + over.leading + 0.01, "\(width) \(turn)")
                    XCTAssertLessThanOrEqual(rim.y + way.y + edge, side / 2 + over.bottom + 0.01, "\(width) \(turn)")
                }
            }
        }
        let old: CGFloat = Z2PlateRing.foodRadius(side: MealResultView.plateSide) * MealResultView.pulledScale
        let new: CGFloat = Z2PlateRing.foodRadius(side: MealResultView.boldPlateSide(screenWidth: 420)) * MealResultView.boldPulledScale
        XCTAssertGreaterThan(new, old * 0.92, "so groß wie in der bisherigen Gestaltung")
    }

    /// „Ziel“ steht nur auf der freien Fläche: nicht neben einem Stück, das bis dorthin reicht.
    func testGoalWordKeepsItsDistanceToThePieces() throws {
        let turn: Double = Z2PlateRing.compactGoalTurn(2_740.0 / 3_000)
        XCTAssertTrue(Z2PlateRing.isGoalFree(try plate([530, 370, 600]), turn: turn, side: 140, wide: 26))
        XCTAssertFalse(Z2PlateRing.isGoalFree(try plate([2_600]), turn: turn, side: 140, wide: 26))
        XCTAssertFalse(Z2PlateRing.isGoalFree(try plate([530], planned: [2_100]), turn: turn, side: 140, wide: 26))
        let word: CGPoint = Z2PlateRing.point(turn: turn, distance: 70 * Z2PlateRing.compactGoalShare, middle: 0)
        XCTAssertLessThan(word.x + 13, -6, "Abstand zum ersten Stück rechts der Mitte")
    }

    /// Sucherecken und Name liegen auf dem fotografierten Gericht, auf dem iPhone SE nur der Name; ohne Platz entfällt beides.
    func testPaywallFinderLiesOnThePhotographedDish() throws {
        let dish: Z2PlateDay.Segment = try XCTUnwrap(Z2PaywallHero.boldPlate()).segments[2]
        for (bottom, inset) in [(CGFloat(400), CGFloat(59)), (300, 47), (212, 20)] {
            let hero: Z2BoldPlateLayout.Hero = Z2BoldPlateLayout.hero(bottom: bottom)
            let numberY: CGFloat = Z2BoldPlateLayout.numberY(hero, topInset: inset)
            let finder = try XCTUnwrap(Z2BoldPlateLayout.finder(hero, numberY: numberY, topInset: inset), "\(bottom)")
            XCTAssertEqual(finder.showsCorners, bottom > 212)
            for x in [-finder.half, finder.half] where finder.showsCorners {
                for y in [finder.top - hero.centerY, finder.bottom - hero.centerY] {
                    let turn: Double = Z2BoldPlateLayout.turn(x: x, y: y)
                    XCTAssertTrue(turn > dish.start && turn < dish.end, "\(bottom) \(x) \(y)")
                    XCTAssertLessThan(hypot(x, y), hero.radius * Z2BoldPlateLayout.well)
                }
            }
            XCTAssertLessThan(finder.nameY + Z2BoldPlateLayout.heroNameHeight / 2, numberY - Z2BoldPlateLayout.heroNumberHeight / 2)
            XCTAssertGreaterThan(finder.nameWidth, 90)
            // Zwischen Name und Zahl bleibt das Gericht frei.
            let free: CGFloat = numberY - Z2BoldPlateLayout.heroNumberHeight / 2 - finder.nameY - Z2BoldPlateLayout.heroNameHeight / 2
            XCTAssertGreaterThan(free, 45, "\(bottom)")
            XCTAssertLessThan(numberY + Z2BoldPlateLayout.heroNumberHeight / 2, hero.centerY + hero.radius * Z2BoldPlateLayout.well)
        }
        XCTAssertNil(Z2BoldPlateLayout.finder(Z2BoldPlateLayout.hero(bottom: 126), numberY: 54, topInset: 20))
    }

    func testPaywallPlateShowsTheSameDayAsBefore() throws {
        XCTAssertEqual(Z2PaywallHero.boldMeals.map { $0.kcal }.sorted(), Z2PaywallHero.meals.map { $0.kcal }.sorted())
        XCTAssertEqual(Set(Z2PaywallHero.boldMeals.map { $0.photo }), Set(Z2PaywallHero.meals.map { $0.photo }))
        let day = try XCTUnwrap(Z2PaywallHero.boldPlate())
        XCTAssertEqual(day.level, .inside)
        XCTAssertTrue(day.segments[2].start < 0.5 && day.segments[2].end > 0.5, "das fotografierte Gericht liegt unten in der Mitte")
        XCTAssertEqual(Z2PaywallHero.boldMeals[2].photo, "essen-salmon")
    }

    func testPaywallPlateMatchesBothTemplates() {
        XCTAssertEqual(Z2BoldPlateLayout.hero(bottom: 400), Z2BoldPlateLayout.Hero(radius: 372, centerY: 28))
        XCTAssertEqual(Z2BoldPlateLayout.hero(bottom: 212), Z2BoldPlateLayout.Hero(radius: 232, centerY: -20))
        XCTAssertEqual(Z2PaywallPage.boldHeroHeight(room: 0, texts: 0), 150)
        XCTAssertEqual(Z2PaywallPage.boldHeroHeight(room: 900, texts: 300), 424)
    }

    // MARK: Nachbesserungen aus dem Blindvergleich

    func testAfterSentenceBreaksBeforeItsLastPartAndNeverInsideAWord() {
        let nbsp = "\u{00A0}"
        func shown(_ text: String, keepsTail: Bool = true) -> String {
            Z2WholeWords.sentence(text, keepsTail: keepsTail).replacingOccurrences(of: Z2WholeWords.joiner, with: "")
        }
        XCTAssertEqual(shown("Danach fehlen noch 1.240 kcal bis zum Zielbereich."),
                       "Danach fehlen noch 1.240\(nbsp)kcal bis\(nbsp)zum\(nbsp)Zielbereich.")
        XCTAssertEqual(shown("Potem do zakresu docelowego brakuje 1240 kcal."), "Potem do zakresu docelowego brakuje 1240\(nbsp)kcal.")
        XCTAssertEqual(shown("Danach bist du im Zielbereich."), "Danach bist du im Zielbereich.")
        XCTAssertFalse(shown("Danach fehlen noch 1.240 kcal bis zum Zielbereich.", keepsTail: false).contains(nbsp))
        XCTAssertTrue(Z2WholeWords.sentence("Zielbereich").contains("l\(Z2WholeWords.joiner)b"), "keine Trennstelle")
    }

    func testAfterSentenceKeepsItsWordsInEveryLanguage() throws {
        for language in ["de", "en", "fr", "es", "it", "pt", "nl", "pl"] {
            let words = try table(language)
            for key in ["gp374.result.after", "gp374.result.after.over"] {
                let text: String = try XCTUnwrap(words[key], language).replacingOccurrences(of: "%@", with: "1.240")
                let shown: String = Z2WholeWords.sentence(text).replacingOccurrences(of: Z2WholeWords.joiner, with: "")
                XCTAssertEqual(shown.replacingOccurrences(of: "\u{00A0}", with: " "),
                               text.replacingOccurrences(of: "\u{00A0}", with: " "), language)
            }
        }
    }

    func testWidestPieceKeepsItsDistanceToTheName() {
        for isCompact in [false, true] {
            for turn in stride(from: 0.04, through: 0.5, by: 0.02) {
                let radius: CGFloat = Z2MealPiece.radius(turn: turn, isCompact: isCompact)
                let half: CGFloat = radius * CGFloat(sin(min(turn, 0.5) * .pi))
                let over: CGFloat = max(half - Z2MealPiece.column(isCompact: isCompact) / 2, 0)
                XCTAssertGreaterThanOrEqual(Z2MealPiece.textGap - over, 7.9, "\(turn)")
            }
        }
    }

    // MARK: Probezeit

    func testTrialIsSevenDaysEverywhere() throws {
        XCTAssertEqual(Recipe.config.subscriptions.trialDays, 7)
        let store = try String(contentsOf: root.appendingPathComponent("Config/Store.storekit"), encoding: .utf8)
        XCTAssertFalse(store.contains("P2W"))
        for language in ["de", "en", "fr", "es", "it", "pt", "nl", "pl"] {
            let words = try table(language)
            for key in ["gp374.welcome.price", "help3.subscription.body", "s2.help3.subscription.body"] {
                let text: String = try XCTUnwrap(words[key], language)
                XCTAssertTrue(text.contains("7") && !text.contains("14"), "\(language) \(key)")
            }
        }
    }

    // MARK: Fortschritt: Tellerstapel

    func testStacksShowTheRealDifferenceWithAReadableMeasure() throws {
        let gain = try XCTUnwrap(Z2PlateStacks.make(startKg: 64.6, currentKg: 67.8, goalKg: 74, perKg: 1))
        XCTAssertEqual(gain.step, 0.5)
        XCTAssertEqual([gain.start, gain.today, gain.goal], [1, 7, 20])
        let pounds = try XCTUnwrap(Z2PlateStacks.make(startKg: 64.6, currentKg: 67.8, goalKg: 74, perKg: 2.2046))
        XCTAssertEqual(pounds.step, 2)
        XCTAssertEqual(pounds.stepKg, 2 / 2.2046, accuracy: 0.0001)
    }

    func testStacksShrinkWhenLosingAndStayAwayWhenHolding() throws {
        let less = try XCTUnwrap(Z2PlateStacks.make(startKg: 90, currentKg: 85, goalKg: 80, perKg: 1))
        XCTAssertGreaterThan(less.start, less.today)
        XCTAssertGreaterThan(less.today, less.goal)
        XCTAssertEqual(less.goal, 1)
        XCTAssertNil(Z2PlateStacks.make(startKg: 70, currentKg: 71.5, goalKg: 70.5, perKg: 1), "Halten: Kurve wie bisher")
        XCTAssertNil(Z2PlateStacks.make(startKg: 70, currentKg: 70, goalKg: 70, perKg: 1))
        let below = try XCTUnwrap(Z2PlateStacks.make(startKg: 70, currentKg: 68, goalKg: 75, perKg: 1))
        XCTAssertEqual(below.today, 1, "unter dem Anfang: kein negativer Stapel")
        XCTAssertGreaterThan(below.start, 1)
    }

    /// Nie mehr als 21 Teller, und jeder Stapel samt Zahl bleibt im Bild, auf jedem iPhone.
    func testStacksStayInsideThePicture() throws {
        for goal in [66.0, 74, 90, 130, 200] {
            let stacks = try XCTUnwrap(Z2PlateStacks.make(startKg: 64.6, currentKg: 65, goalKg: goal, perKg: 1))
            XCTAssertLessThanOrEqual(max(stacks.start, stacks.today, stacks.goal), 21)
            let sizes: [CGSize] = [CGSize(width: 288, height: 568), CGSize(width: 335, height: 667),
                                   CGSize(width: 353, height: 852), CGSize(width: 400, height: 956)]
            for size in sizes {
                let width: CGFloat = size.width
                let screen: CGFloat = size.height
                let height: CGFloat = Z2PlateStackLayout.height(screen: screen)
                let layout = Z2PlateStackLayout(width: width, height: height, highest: stacks.highest)
                let dot: CGFloat = layout.dotY(level: stacks.level(goal), plates: stacks.goal)
                XCTAssertGreaterThanOrEqual(dot, Z2PlateStackLayout.labelRoom - layout.pitch / 2 - 0.5, "\(goal) \(width)")
                let top: CGFloat = layout.imageTop(stacks.goal - 1) + layout.image.height * Z2PlateStackLayout.plateTop
                XCTAssertGreaterThanOrEqual(top - dot, Z2PlateStackLayout.lift - 0.5, "Punkt über dem Teller")
                XCTAssertGreaterThan(layout.goalX - layout.todayX, layout.plate + 60, "Platz für „noch 6,2 kg“ neben dem Stapel")
                XCTAssertGreaterThan(layout.todayX - layout.startX, layout.plate, "Stapel berühren sich nicht")
            }
        }
    }

    /// Der gepunktete Weg endet am Rand des Zielstapels und läuft nie über seine Teller; beim Abnehmen kommt er von oben bis zum Kreis.
    func testPlannedWayEndsAtTheGoalStack() throws {
        let gain = try XCTUnwrap(Z2PlateStacks.make(startKg: 64.6, currentKg: 67.8, goalKg: 74, perKg: 1))
        let less = try XCTUnwrap(Z2PlateStacks.make(startKg: 90, currentKg: 85, goalKg: 80, perKg: 1))
        for (width, screen) in [(288, 568), (335, 667), (353, 852), (400, 956)] as [(CGFloat, CGFloat)] {
            let height: CGFloat = Z2PlateStackLayout.height(screen: screen)
            let up = Z2PlateStackLayout(width: width, height: height, highest: gain.highest)
            let edge: CGFloat = up.goalX - up.plate / 2
            let from = CGPoint(x: up.todayX, y: up.dotY(level: gain.level(67.8), plates: gain.today))
            let to = CGPoint(x: up.goalX, y: up.dotY(level: gain.level(74), plates: gain.goal))
            // Auch mit nur zwei Stützstellen reicht der Weg bis an den Rand.
            for points in [[from, to], Z2PlateStackChart.dense([from, to])] {
                let way: [CGPoint] = up.planned(points, goalPlates: gain.goal)
                let last = try XCTUnwrap(way.last)
                XCTAssertEqual(way.first, from)
                XCTAssertEqual(last.x, edge - Z2PlateStackLayout.planGap, accuracy: 0.01)
                XCTAssertGreaterThan(last.y, up.stackTop(plates: gain.goal), "endet seitlich am Stapel")
                XCTAssertTrue(way.allSatisfy { $0.x < edge })
            }
            let down = Z2PlateStackLayout(width: width, height: height, highest: less.highest)
            let high = CGPoint(x: down.todayX, y: down.dotY(level: less.level(85), plates: less.today))
            let low = CGPoint(x: down.goalX, y: down.dotY(level: less.level(80), plates: less.goal))
            let falling: [CGPoint] = Z2PlateStackChart.dense([high, low])
            XCTAssertEqual(down.planned(falling, goalPlates: less.goal), falling)
        }
    }

    func testPlateAndItsWordsAreThere() throws {
        let plate = root.appendingPathComponent("Resources/Fortschritt/stapel-teller.webp")
        XCTAssertNotNil(UIImage(data: try Data(contentsOf: plate)))
        for language in ["de", "en", "fr", "es", "it", "pt", "nl", "pl"] {
            let words = try table(language)
            for key in ["stack.left", "stack.plate"] {
                XCTAssertTrue(try XCTUnwrap(words[key], "\(language) \(key)").contains("%@"))
            }
        }
    }
}
