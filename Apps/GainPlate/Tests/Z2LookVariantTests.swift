import XCTest
import PhotoCore
@testable import GainPlate

/// Neue Gestaltung zum Testen (`LookVariant`): Schalter, Platz der Zahl auf dem großen Teller, Bezahlseite; dazu die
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

    func testPlateIsWiderThanTheScreenOnlyWhereItFits() {
        XCTAssertEqual(Z2BoldPlateLayout.radius(screen: CGSize(width: 420, height: 912)), 226, accuracy: 1)
        let small: CGFloat = Z2BoldPlateLayout.radius(screen: CGSize(width: 375, height: 667))
        XCTAssertEqual(small, 168.5, accuracy: 1)
        XCTAssertLessThan(Z2BoldPlateLayout.radius(screen: CGSize(width: 420, height: 912), numberAbove: true), 226)
        XCTAssertLessThan(Z2BoldPlateLayout.radius(screen: CGSize(width: 1_024, height: 1_366)), 240)
    }

    func testEveryNumberFieldStaysInsideTheWell() {
        for place in Z2BoldPlateLayout.Place.allCases {
            let field: CGRect = Z2BoldPlateLayout.box(place)
            for x in [field.minX, field.maxX] {
                for y in [field.minY, field.maxY] {
                    XCTAssertLessThan(hypot(x, y), Z2BoldPlateLayout.well, "\(place)")
                }
            }
        }
    }

    func testNumberMovesAwayFromTheFood() throws {
        func place(_ plate: Z2PlateDay, words: String = "kcal bis zum Zielbereich") -> Z2BoldPlateLayout.Place? {
            Z2BoldPlateLayout.number("1.240", words: words, occupied: Z2BoldPlateLayout.occupied(plate), radius: 226,
                                     wordSize: 17)?.place
        }
        XCTAssertEqual(place(try plate([])), .middle)
        XCTAssertEqual(place(try plate([530, 370, 600])), .left, "wie in der Vorlage")
        XCTAssertEqual(place(try plate([530, 370, 600, 500])), .corner)
        XCTAssertNil(place(try plate([530, 370, 600, 900])), "fast voll: über dem Teller")
        XCTAssertNil(place(try plate([530, 370, 600], planned: [1_300])), "auch Geplantes wird nicht verdeckt")
        XCTAssertNil(place(try plate(Array(repeating: 300, count: 12))), "sehr viele Mahlzeiten")
        XCTAssertNil(place(try plate([530]), words: String(repeating: "Zielbereichsuntergrenze", count: 3)), "zu langes Wort")
    }

    func testLongNumbersStayLargeOnTheSmallestPhone() throws {
        let fit = try XCTUnwrap(Z2BoldPlateLayout.number("11.340", words: "kJ bis zum Zielbereich", occupied: 0.4, radius: 168,
                                                         wordSize: 17))
        XCTAssertGreaterThanOrEqual(fit.numberSize, 168 * 0.274 * 0.75)
        XCTAssertGreaterThanOrEqual(fit.wordSize, 13)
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
        XCTAssertEqual(MealResultView.boldPhotoHeight(pageBottom: 760, head: 290), 434)
        XCTAssertEqual(MealResultView.boldPhotoHeight(pageBottom: 540, head: 290), MealResultView.photoHeight)
        XCTAssertEqual(MealResultView.boldPhotoHeight(pageBottom: 0, head: 0), MealResultView.photoHeight)
        XCTAssertEqual(MealResultView.boldPhotoHeight(pageBottom: 1_200, head: 290), 474)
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
        XCTAssertEqual(Z2PaywallPage.boldHeroHeight(room: 0, texts: 0), 170)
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
