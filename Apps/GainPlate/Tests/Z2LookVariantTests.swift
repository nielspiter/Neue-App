import XCTest
import PhotoCore
@testable import GainPlate

/// Neue Gestaltung zum Testen (`LookVariant`): Schalter, Zahl und Beschriftung am großen Teller, Heute-Zeichen, Foto und Zahl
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
        XCTAssertEqual(Z2BoldPlateLayout.radius(screen: CGSize(width: 390, height: 844)), 171, accuracy: 0.1)
        XCTAssertEqual(Z2BoldPlateLayout.radius(screen: CGSize(width: 375, height: 667)), 120, accuracy: 0.1)
        XCTAssertGreaterThanOrEqual(Z2BoldPlateLayout.radius(screen: CGSize(width: 320, height: 568)), 100)
        XCTAssertLessThan(Z2BoldPlateLayout.radius(screen: CGSize(width: 390, height: 844), bodySize: 23), 170, "große Schrift braucht Platz")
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
            for key in ["gp374.plate.toRange", "gp374.plate.eaten", "gp370.plate.left", "gp370.plate.over", "gp371.plate.over", Z2Intake.boldOpenKey] {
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

    /// „Zielbereich“ steht in jeder Sprache neben dem Teller, ohne ihn zu berühren, und zeigt auf den Bogen.
    func testRangeLabelHasRoomInEveryLanguage() throws {
        let day: Z2PlateDay = try plate([530, 370, 600])
        for language in ["de", "en", "fr", "es", "it", "pt", "nl", "pl"] {
            let word: String = try XCTUnwrap(try table(language)["gp376.range.title"], language)
            for (radius, left) in [(CGFloat(190), CGFloat(0)), (171, 4), (161, 6), (120, 47)] {
                let label = try XCTUnwrap(Z2BoldPlateLayout.rangeLabel(word, plate: day, radius: radius, left: left), "\(language) \(radius)")
                let turn: Double = Z2BoldPlateLayout.turn(x: label.point.x - radius, y: label.point.y - radius)
                XCTAssertGreaterThanOrEqual(turn, try XCTUnwrap(day.bandStart))
                XCTAssertLessThan(turn, 1)
            }
        }
        let over: Z2PlateDay = try plate([3_300])
        XCTAssertNil(Z2BoldPlateLayout.rangeLabel("Zielbereich", plate: over, radius: 190, left: 0))
        XCTAssertNil(Z2BoldPlateLayout.rangeLabel("Zielbereich", plate: Z2PlateDay(segments: [], bandStart: nil, bandEnd: nil), radius: 190, left: 0))
    }

    /// „Zielbereich“ steht nur einmal: am Bogen. Fehlt es dort, sagen Zahl und Satz es wie bisher.
    func testRangeIsNamedOnlyOnceAroundThePlate() throws {
        func shown(_ eaten: Double) -> Z2Intake.Values {
            Z2Intake.Values(goal: 2_870, eaten: eaten, hasEstimates: false, rangeLow: 2_740, rangeHigh: 3_000)
        }
        XCTAssertEqual(Z2Intake.boldLabelKey(shown(1_500), namesRange: true), Z2Intake.boldOpenKey)
        XCTAssertEqual(Z2Intake.boldLabelKey(shown(1_500), namesRange: false), "gp374.plate.toRange")
        XCTAssertEqual(Z2Intake.boldLabelKey(shown(2_800), namesRange: true), "gp374.plate.eaten")
        XCTAssertEqual(Z2Intake.boldLabelKey(shown(3_300), namesRange: false), "gp371.plate.over")
        for language in ["de", "en", "fr", "es", "it", "pt", "nl", "pl"] {
            let texts = try table(language)
            let range: String = try XCTUnwrap(texts["gp376.range.title"], language).lowercased()
            let open: String = try XCTUnwrap(texts[Z2Intake.boldOpenKey], language)
            let goal: String = try XCTUnwrap(texts[Z2Intake.boldGoalKey], language)
            XCTAssertTrue(open.contains("kcal"), language)
            XCTAssertTrue(goal.contains("%1$@") && goal.contains("%2$@") && goal.contains("kcal"), language)
            XCTAssertFalse(open.lowercased().contains(range) || goal.lowercased().contains(range), language)
        }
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

    /// Das neue Stück bleibt mit seiner weißen Kante im Seitenrand, wohin es auch zeigt, und ist trotzdem größer als sein Platz.
    func testNewPieceStaysInsideThePageMargin() {
        for width in [CGFloat(375), 390, 440] {
            let side: CGFloat = MealResultView.boldPlateSide(screenWidth: width)
            let scale: CGFloat = MealResultView.boldPulledScale(side: side)
            let piece: CGFloat = Z2PlateRing.foodRadius(side: side) + Z2PlateRing.pulledEdge(side: side) / 2
            XCTAssertLessThanOrEqual(piece * scale + MealResultView.boldPullDistance, side / 2 + 0.01)
            XCTAssertGreaterThan(scale, 1.05)
        }
    }

    /// Sucherecken und Name liegen auf dem fotografierten Gericht, auf dem iPhone SE nur der Name; ohne Platz entfällt beides.
    func testPaywallFinderLiesOnThePhotographedDish() throws {
        let dish: Z2PlateDay.Segment = try XCTUnwrap(Z2PaywallHero.boldPlate()).segments[2]
        for (bottom, inset) in [(CGFloat(400), CGFloat(59)), (300, 47), (212, 20)] {
            let hero: Z2BoldPlateLayout.Hero = Z2BoldPlateLayout.hero(bottom: bottom)
            let numberY: CGFloat = hero.centerY + hero.radius * 0.57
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
}
