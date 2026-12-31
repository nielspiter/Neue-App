import XCTest
import SwiftUI
import PhotoCore
@testable import Gruenteller

/// Der Teller: welche Felder voll sind, woher ihr Bild kommt und was die Überschriften sagen.
final class PlateTests: XCTestCase {
    private let calendar = Calendar.current
    private let day = Calendar.current.date(from: DateComponents(year: 2026, month: 11, day: 25, hour: 12))!
    private var targets: NutrientTargets {
        var targets = NutrientTargets.fallback
        targets.daily = NutrientAmounts(protein: 62, iron: 15, calcium: 1000, iodine: 150, b12: 4, omega3: 1.1)
        return targets
    }

    private func meal(_ name: String, _ amounts: NutrientAmounts, photo: Bool = true, minutes: Double = 0) -> PlateFill.Meal {
        PlateFill.Meal(id: UUID(), name: name, date: day.addingTimeInterval(minutes * 60), amounts: amounts, hasPhoto: photo)
    }

    private func week(_ meals: [PlateFill.Meal]) -> WeekStatus {
        let later = calendar.date(byAdding: .day, value: 2, to: day)!
        return WeekStatus.compute(entries: meals.map { WeekStatus.Entry(date: $0.date, amounts: $0.amounts) }, supplements: [],
                                  targets: targets, weekOf: day, calendar: calendar, now: later)
    }

    func testFieldsShowThePhotoWithTheBiggestShareAndAvoidRepeats() {
        let curry = meal("Curry", NutrientAmounts(protein: 24, iron: 6.5, calcium: 160, iodine: 5, omega3: 0.2))
        let tofu = meal("Tofu", NutrientAmounts(protein: 26, iron: 4.5, calcium: 900, iodine: 6, omega3: 0.5), minutes: 1)
        let bowl = meal("Bowl", NutrientAmounts(protein: 22, iron: 5.8, calcium: 190, iodine: 4, omega3: 0.3), minutes: 2)
        let oats = meal("Brei", NutrientAmounts(protein: 20, iron: 3, calcium: 100, iodine: 3, omega3: 5), photo: false, minutes: 3)
        let meals = [curry, tofu, bowl, oats]
        let fields = PlateFill.week(week(meals), meals: meals, calendar: calendar)
        XCTAssertEqual(fields[.iron], PlateField(level: 2, source: .photo(curry.id)))
        XCTAssertEqual(fields[.calcium], PlateField(level: 2, source: .photo(tofu.id)))
        XCTAssertEqual(fields[.protein], PlateField(level: 2, source: .photo(bowl.id)), "höchstens 20 % darunter und noch nicht gezeigt")
        XCTAssertEqual(fields[.omega3], PlateField(level: 2, source: .own), "größter Beitrag ohne Foto")
        XCTAssertEqual(fields[.iodine]?.level, 0)
        XCTAssertEqual(fields[.b12]?.level, 0)
    }

    /// Ein Tipp auf das Feld nennt genau die Mahlzeit, die das Feld zeigt, und zählt, wie oft es sie gab.
    func testShareNamesTheMealBehindTheField() {
        let curry = meal("Curry", NutrientAmounts(protein: 24, iron: 6.5))
        let again = meal("curry", NutrientAmounts(protein: 24, iron: 6.5), minutes: 5)
        let bowl = meal("Bowl", NutrientAmounts(protein: 22, iron: 5.8), minutes: 2)
        let old = PlateFill.Meal(id: UUID(), name: "Curry", date: calendar.date(byAdding: .day, value: -10, to: day)!,
                                 amounts: NutrientAmounts(iron: 9), hasPhoto: true)
        let meals = [curry, again, bowl, old]
        let status = week([curry, again, bowl])
        let shown = PlateFill.share(of: .iron, field: PlateField(level: 2, source: .photo(bowl.id)), week: status, meals: meals, calendar: calendar)
        XCTAssertEqual(shown?.meal.id, bowl.id)
        XCTAssertEqual(shown?.times, 1)
        let top = PlateFill.share(of: .iron, field: .empty, week: status, meals: meals, calendar: calendar)
        XCTAssertEqual(top?.meal.id, again.id, "größter Beitrag, jüngster Teller, nichts aus anderen Wochen")
        XCTAssertEqual(top?.times, 2)
        XCTAssertNil(PlateFill.share(of: .b12, field: .empty, week: status, meals: meals, calendar: calendar))
    }

    func testMealsFromOtherWeeksDoNotFillFields() {
        let now = meal("Curry", NutrientAmounts(protein: 62))
        let old = PlateFill.Meal(id: UUID(), name: "Alt", date: calendar.date(byAdding: .day, value: -10, to: day)!,
                                 amounts: NutrientAmounts(protein: 90), hasPhoto: true)
        let fields = PlateFill.week(week([now]), meals: [now, old], calendar: calendar)
        XCTAssertEqual(fields[.protein]?.source, .photo(now.id))
    }

    /// Jod und B12 sieht kein Foto; angetippte Ergänzungen sind immer eine eigene Angabe.
    func testSinglePlateMarksWhatYouAddedYourself() {
        let id = UUID()
        let base = NutrientAmounts(kcal: 650, protein: 22, iron: 5.8, calcium: 190, iodine: 4, b12: 0, omega3: 0.3)
        let extras = PlateExtra.total([.iodisedSalt])
        let insights = NutrientInsight.make(total: base + extras, items: [], portion: 1, extras: [.iodisedSalt], confidence: "high", targets: targets)
        let fields = PlateFill.plate(id, insights: insights, extras: extras, covered: [.b12])
        XCTAssertEqual(fields[.iron], PlateField(level: 2, source: .photo(id)))
        XCTAssertEqual(fields[.calcium], PlateField(level: 1, source: .photo(id)))
        XCTAssertEqual(fields[.iodine], PlateField(level: 1, source: .own))
        XCTAssertEqual(fields[.b12], PlateField(level: 2, source: .own))
        XCTAssertEqual(PlateStory.gap(insights.filter { $0.nutrient != .b12 }), nil)
        XCTAssertTrue(PlateStory.result(insights, covered: [.b12], added: .iodine).contains(T("result.title.added", Nutrient.iodine.inSentence)))
    }

    func testResultTitleNamesTheEmptyPlace() {
        let insights = NutrientInsight.make(total: NutrientAmounts(protein: 22, iron: 5.8, calcium: 190, iodine: 4, omega3: 0.3), items: [],
                                            portion: 1, extras: [], confidence: "high", targets: targets)
        let title = PlateStory.result(insights, covered: [.b12])
        XCTAssertTrue(title.hasPrefix(T("result.title.two", Nutrient.iron.inSentence, Nutrient.protein.inSentence)), title)
        XCTAssertTrue(title.hasSuffix(T("room.for", Nutrient.iodine.inSentence)), title)
    }

    func testJourneyOnlyClaimsFourEmptyWeeksWhenAllFourHaveData() {
        let full = NutrientAmounts(protein: 62, iron: 15, calcium: 1000, iodine: 0, b12: 4, omega3: 1.1)
        let good = week([meal("Teller", full)])
        XCTAssertEqual(PlateStory.emptyForWeeks([good, good, good, good]), .iodine)
        XCTAssertEqual(PlateStory.journey([good, good, good, good]), T("journey.title.empty", Nutrient.iodine.title))
        let nothing = week([])
        XCTAssertNil(PlateStory.emptyForWeeks([nothing, good, good, good]))
        XCTAssertEqual(PlateStory.journey([nothing, good, good, good]), T("journey.title.many", 5))
        XCTAssertEqual(PlateStory.journey([nothing]), T("journey.empty.title"))
    }

    func testNumbersAsWordsAndSingular() {
        XCTAssertEqual(PlateStory.number(2, language: "de"), "Zwei")
        XCTAssertEqual(PlateStory.number(3, language: "en"), "Three")
        XCTAssertEqual(PlateStory.number(13, language: "de"), "13")
        XCTAssertEqual(PlateStory.openPlaces(4, first: .iodine, language: "de"), T("week.title.gaps", "Vier", Nutrient.iodine.inSentence))
        XCTAssertEqual(PlateStory.openPlaces(4, first: .iodine, short: true, language: "de"), T("week.title.gaps.short", "Vier"))
        XCTAssertEqual(PlateStory.shopping(open: 1), T("shop.title.one"))
        XCTAssertEqual(PlateStory.shopping(open: 0), T("shop.title.none"))
    }

    func testCropFollowsTheCircleAndStaysInsideThePhoto() {
        let size = CGSize(width: 3000, height: 4000)
        XCTAssertEqual(PlateCrop.rect(size: size, focus: nil), CGRect(x: 0, y: 500, width: 3000, height: 3000))
        let circle = PlateCrop.rect(size: size, focus: CGRect(x: 0.2, y: 0.3, width: 0.6, height: 0.45))
        XCTAssertEqual(circle.width, 1800, accuracy: 1)
        XCTAssertEqual(circle.midX, 1500, accuracy: 1)
        XCTAssertEqual(circle.midY, 2100, accuracy: 1)
        let edge = PlateCrop.rect(size: size, focus: CGRect(x: 0, y: 0, width: 0.4, height: 0.1))
        XCTAssertGreaterThanOrEqual(edge.minY, 0)
    }

    /// (Der Rahmen eines Pfads schließt Hilfspunkte der Bögen ein, daher etwas Luft.)
    /// Sechs Felder, ohne Überlappung in der Mitte, alle innerhalb des Tellers.
    func testWedgesStayInsideThePlate() {
        let rect = CGRect(x: 0, y: 0, width: 200, height: 200)
        for index in 0..<6 {
            let path = PlateWedge(index: index).path(in: rect)
            XCTAssertTrue(rect.insetBy(dx: -6, dy: -6).contains(path.boundingRect), "Feld \(index)")
            let middle = PlateWedge.place(PlateWedge.angle(index), 60)
            XCTAssertTrue(path.contains(CGPoint(x: 100 + middle.width, y: 100 + middle.height)), "Feld \(index)")
            XCTAssertFalse(path.contains(CGPoint(x: 100, y: 100)))
        }
        XCTAssertTrue(PlateWedge(index: 0, reach: 0).path(in: rect).isEmpty)
    }

    func testPaywallTermsNameDayAndPrice() {
        let yearly = PlanLine(id: "a", isYearly: true, price: "29,99 €", perMonth: "2,50 €", trialDays: 7)
        let charge = Calendar.current.date(byAdding: .day, value: 7, to: day)!
        XCTAssertTrue(yearly.terms(now: day).contains(charge.formatted(.dateTime.day().month(.wide))))
        XCTAssertTrue(yearly.terms(now: day).contains("29,99 €"))
        XCTAssertTrue(yearly.renewalLine.contains("29,99 €"), "Betrag und Verlängerung stehen fest am Knopf")
        XCTAssertNotEqual(yearly.renewalLine, T("paywall.renewsLine"))
        let noTrial = PlanLine(id: "a", isYearly: true, price: "29,99 €", perMonth: nil, trialDays: 0)
        XCTAssertEqual(noTrial.terms(now: day), T("paywall.terms.today", T("paywall.perYear", "29,99 €")))
    }

    func testOneIdeaForTheEmptiestPlaceSkipsWhatIsAtHome() throws {
        let insights = NutrientInsight.make(total: NutrientAmounts(kcal: 500, protein: 40, iron: 10, calcium: 500, iodine: 0, b12: 4, omega3: 2),
                                            items: [], portion: 1, extras: [], confidence: "high", targets: targets, b12Confirmed: true)
        XCTAssertEqual(PlateStory.gap(insights), .iodine)
        XCTAssertEqual(PlateStory.idea(insights)?.id, "iodsalt")
        XCTAssertEqual(PlateStory.idea(insights, owned: ["iodsalt"])?.id, "iodbread")
    }

    @MainActor
    func testShoppingReminderNamesGapAndTwoFoods() {
        let body = ShoppingReminder.body(gap: .iodine, owned: [])
        XCTAssertTrue(body.contains(Nutrient.iodine.title))
        XCTAssertTrue(body.contains(T("food.iodsalt")))
        XCTAssertTrue(body.contains(T("food.iodbread")))
        XCTAssertEqual(ShoppingReminder.body(gap: nil, owned: []), T("rem.shopping"))
        XCTAssertNil(ShoppingReminder.gap(entries: [], supplements: [], targets: targets, now: day))
    }

    func testFirstOfferComesOnceAfterTheFirstPlate() throws {
        let defaults = try XCTUnwrap(UserDefaults(suiteName: "gruen.firstoffer"))
        defaults.removePersistentDomain(forName: "gruen.firstoffer")
        XCTAssertFalse(FirstOffer.isDue(newPhotoPlate: false, hasAccess: false, defaults: defaults))
        XCTAssertFalse(FirstOffer.isDue(newPhotoPlate: true, hasAccess: true, defaults: defaults))
        XCTAssertTrue(FirstOffer.isDue(newPhotoPlate: true, hasAccess: false, defaults: defaults))
        XCTAssertFalse(FirstOffer.isDue(newPhotoPlate: true, hasAccess: false, defaults: defaults))
        defaults.removePersistentDomain(forName: "gruen.firstoffer")
    }

    /// Der Weg zeigt die vollste Woche mit mindestens drei Tagen; bei Gleichstand die jüngste.
    func testRoadNamesTheBestWeek() {
        func status(days: Int, full: Int) -> WeekStatus {
            let coverage = Nutrient.allCases.enumerated().map { index, nutrient in
                Coverage(nutrient: nutrient, ratio: index < full ? 1 : 0, light: index < full ? .green : .red, averagePerDay: 0)
            }
            return WeekStatus(weekStart: day, loggedDays: days, coverage: coverage)
        }
        XCTAssertNil(PlateStory.best([status(days: 2, full: 6)]), "zwei Tage reichen nicht")
        XCTAssertEqual(PlateStory.best([status(days: 3, full: 4), status(days: 1, full: 6), status(days: 4, full: 4), status(days: 3, full: 2)]), 2)
        XCTAssertEqual(PlateStory.road(full: nil), T("journey.road"))
        XCTAssertEqual(PlateStory.road(full: 4, language: "de"), T("journey.best.many", "vier"))
        XCTAssertEqual(PlateStory.road(full: 6), T("journey.best.full"))
    }

    /// Fragebogen: Jede Antwort setzt ihr Feld; Ergänzungen füllen es ganz, Gewohnheiten nach der Menge einer Portion.
    func testAnswersFillThePlate() {
        var answers = OnboardingAnswers()
        XCTAssertTrue(PlateAnswers.known(answers).isEmpty)
        answers["sex"] = "female"
        XCTAssertEqual(PlateAnswers.known(answers), [.iron, .omega3])
        answers["birthYear"] = "1990"
        answers["weight"] = "62"
        answers["supplements"] = "b12"
        answers["habits"] = "iodsalt,drink"
        XCTAssertEqual(PlateAnswers.known(answers), Set(Nutrient.allCases))
        let fields = PlateAnswers.fields(answers, targets: NutrientTargets.make(from: answers))
        XCTAssertEqual(fields[.b12]?.level, 2)
        XCTAssertEqual(fields[.iodine]?.level, 1)
        XCTAssertEqual(fields[.calcium]?.level, 1)
        XCTAssertEqual(fields[.omega3]?.level, 0)
        XCTAssertEqual(fields[.iron]?.level, 0)
    }

    /// Der Teller beginnt leer, auch wenn spätere Antworten schon gespeichert sind.
    func testQuestionPlateOnlyShowsAnswersSoFar() {
        var answers = OnboardingAnswers()
        answers["sex"] = "female"
        answers["weight"] = "62"
        answers["supplements"] = "b12"
        let questions = AppRecipe.questions.filter { $0.isVisible(answers) }
        XCTAssertTrue(PlateAnswers.known(PlateAnswers.given(OnboardingAnswers(), upTo: 0, in: questions)).isEmpty)
        let weight = questions.firstIndex { $0.id == "weight" } ?? 0
        let known = PlateAnswers.known(PlateAnswers.given(answers, upTo: weight, in: questions))
        XCTAssertTrue(known.contains(.protein))
        XCTAssertFalse(known.contains(.b12))
        let all = PlateAnswers.given(answers, upTo: questions.count, in: questions)
        XCTAssertTrue(PlateAnswers.known(all).contains(.b12))
    }

    /// Ohne Foto zeigt das Feld die Zutat mit dem größten Beitrag; passt kein Bild, steht ihr Name da.
    func testFieldsWithoutPhotoShowTheMatchingIngredient() {
        let picks = QuickFoods.match("Haferbrei mit Walnüssen und Leinsamen").map { ($0, 1.0) }
        XCTAssertEqual(FieldMotif.top(.iron, in: picks), .picture(.oats))
        XCTAssertEqual(FieldMotif.top(.omega3, in: picks), .picture(.walnuts))
        XCTAssertNil(FieldMotif.top(.b12, in: picks))
        XCTAssertEqual(FieldMotif.meal(.protein, name: "Tofu", plants: [], amount: 18, fromTable: true), .name(T("quick.tofu")))
        XCTAssertEqual(FieldMotif.meal(.iodine, name: "Linsen", plants: [], amount: 32, fromTable: true), .picture(.salt))
        XCTAssertNil(FieldMotif.meal(.iodine, name: "Linsen", plants: [], amount: 16, fromTable: false))
    }

    /// Beispiel der Seite „Ohne Foto“, deutsch und englisch: Jedes Feld nennt die Zutat, die den Nährstoff liefert.
    func testEachFieldNamesTheFoodThatBringsTheNutrient() {
        let drink = FieldMotif.name(T("field.name.drink"))
        for sentence in ["Haferbrei mit Sojadrink, Walnüssen und Leinsamen", "Oat porridge with soy drink, walnuts and linseed"] {
            let picks = QuickFoods.match(sentence).map { ($0, 1.0) }
            XCTAssertEqual(picks.map { $0.0.id }, ["oats", "soydrink", "walnuts", "linseeds"], sentence)
            XCTAssertEqual(FieldMotif.top(.calcium, in: picks), drink, sentence)
            XCTAssertEqual(FieldMotif.top(.iron, in: picks), .picture(.oats), sentence)
            XCTAssertEqual(FieldMotif.top(.protein, in: picks), .picture(.oats), sentence)
            XCTAssertEqual(FieldMotif.top(.omega3, in: picks), .picture(.walnuts), sentence)
        }
    }

    /// Nebeneinander liegt nie zweimal dasselbe Bild, wenn eine andere Zutat den Nährstoff gut liefert.
    func testNeighbouringFieldsDoNotRepeatAnIngredient() {
        let picks = QuickFoods.match("Haferbrei mit Sojadrink, Walnüssen und Leinsamen").map { ($0, 1.0) }
        let shown = FieldMotif.plate(picks, covered: [.b12])
        XCTAssertEqual(shown[.iron], .picture(.oats))
        XCTAssertEqual(shown[.protein], .picture(.walnuts))
        XCTAssertEqual(shown[.omega3], .picture(.walnuts))
        XCTAssertEqual(shown[.calcium], .name(T("field.name.drink")))
        XCTAssertEqual(shown[.b12], .picture(.supplement))
        // Reis liefert kaum Protein: Dann bleibt die wahre Quelle stehen.
        let dal = QuickFoods.match("Linsen mit Reis").map { ($0, 1.0) }
        XCTAssertEqual(FieldMotif.plate(dal)[.protein], .picture(.legumes))
    }

    /// Am Ergebnis zeigt jedes Feld die stärkste Zutat; ohne Lage gibt es keinen Ausschnitt.
    func testResultFieldsShowTheirSource() throws {
        let url = try XCTUnwrap(Bundle.main.url(forResource: "DemoPlate", withExtension: "json"))
        let analysis = try JSONDecoder().decode(PlateAnalysis.self, from: Data(contentsOf: url))
        let parts = PlateSource.parts(analysis.items)
        let falafel = try XCTUnwrap(analysis.items.first?.box)
        XCTAssertEqual(parts[.iron], PlateSource.Part(box: falafel, isSecond: false))
        XCTAssertEqual(parts[.protein], PlateSource.Part(box: falafel, isSecond: true))
        XCTAssertNil(parts[.iodine])
        for part in parts.values {
            let square = PlateSource.square(part, in: CGSize(width: 840, height: 840))
            XCTAssertTrue(CGRect(x: 0, y: 0, width: 1, height: 1).contains(square))
        }
        var plain = analysis.items
        for index in plain.indices { plain[index].box = nil }
        XCTAssertTrue(PlateSource.parts(plain).isEmpty)
    }

    /// Einkauf und Nährstoffblatt: Jedes genannte Foto liegt in der App, und ohne passendes Foto gibt es keines.
    @MainActor
    func testFoodPhotosAreInTheApp() {
        for id in GapFoods.table.values.joined() where FoodPhoto.of(id) != nil {
            XCTAssertNotNil(PlatePhotos.food(id), id)
        }
        for id in ["calciumdrink", "soydrink", "millet", "mineralwater", "linseedoil", "chia", ""] {
            XCTAssertNil(FoodPhoto.of(id), id)
        }
    }

    /// Auf jeder Seite dieselben drei Stufenwörter.
    func testLevelsUseTheSameWordsEverywhere() {
        XCTAssertEqual(PlateField(level: 2).word, T("level.much"))
        XCTAssertEqual(PlateField(level: 1).word, T("level.some"))
        XCTAssertEqual(PlateField(level: 0).word, T("level.little"))
        XCTAssertEqual(Light.green.label, T("level.much"))
        XCTAssertEqual(Light.empty.label, Light.red.label)
    }

    /// Der Vorrang gilt nur, wenn der Beitrag auch wirklich ins Gewicht fällt.
    func testTypicalSourceNeedsARealShare() {
        let spinach = QuickFoods.match("Spinat mit Sojadrink").map { ($0, 1.0) }
        XCTAssertEqual(FieldMotif.top(.calcium, in: spinach), .name(T("quick.spinach")))
    }

    /// Nie ein falsches Essen: Ohne eigenes Bild steht der Name da.
    func testFoodsWithoutAPictureShowTheirName() {
        for id in ["soydrink", "calciumdrink", "tofu", "tempeh", "linseedoil", "pasta", "chia"] {
            XCTAssertNil(IngredientPicture.of(id), id)
        }
        XCTAssertEqual(IngredientPicture.of("kale"), .kale)
        XCTAssertEqual(IngredientPicture.of("rice"), .rice)
        XCTAssertEqual(FieldMotif.extra(.linseedOil), .name(T("quick.linseedoil")))
    }

    /// Der Fortschritt ist von der ersten Frage an gleich geteilt und wird nur kürzer, wenn eine Folgefrage wegfällt.
    func testProgressCountsTheRealQuestions() {
        let questions = AppRecipe.questions
        XCTAssertEqual(PlateAnswers.stepCount(questions, answers: OnboardingAnswers(), index: 0), questions.count)
        var answers = OnboardingAnswers()
        answers["sex"] = "female"
        answers["supplements"] = "b12"
        for index in questions.indices {
            XCTAssertEqual(PlateAnswers.stepCount(questions, answers: answers, index: index), questions.count, "Frage \(index + 1)")
        }
        answers["sex"] = "male"
        answers["supplements"] = "none"
        XCTAssertEqual(PlateAnswers.stepCount(questions, answers: answers, index: 0), questions.count)
        XCTAssertEqual(PlateAnswers.stepCount(questions, answers: answers, index: 1), questions.count - 1)
        XCTAssertEqual(PlateAnswers.stepCount(questions, answers: answers, index: 6), questions.count - 2)
    }

    @MainActor
    func testIngredientPicturesAreInTheApp() {
        for picture in IngredientPicture.allCases {
            XCTAssertNotNil(PlatePhotos.ingredient(picture), picture.rawValue)
        }
    }

    func testNoneOfTheseExcludesTheOthers() {
        let options = [OnboardingOption("b12", title: "B12"), OnboardingOption("algae", title: "Algen"), OnboardingOption("none", title: "Nichts")]
        XCTAssertEqual(PlateAnswers.toggled(options[1], in: options, chosen: ["b12"]), ["b12", "algae"])
        XCTAssertEqual(PlateAnswers.toggled(options[2], in: options, chosen: ["b12", "algae"]), ["none"])
        XCTAssertEqual(PlateAnswers.toggled(options[0], in: options, chosen: ["none"]), ["b12"])
        XCTAssertEqual(PlateAnswers.toggled(options[2], in: options, chosen: ["none"]), [])
    }

    /// Kleines iPhone: Was über dem festen Knopf nicht mehr ganz passt, beginnt erst darunter.
    @MainActor
    func testNoBlockIsCutAboveTheFixedButton() {
        let cut = WholeBlocks.tops([400, 60, 60, 80], viewport: 500)
        XCTAssertEqual(cut.tops, [0, 400, 500, 560])
        XCTAssertEqual(cut.total, 640)
        XCTAssertEqual(WholeBlocks.tops([300, 200], viewport: 500).tops, [0, 300], "Passt genau")
        XCTAssertEqual(WholeBlocks.tops([300, 900], viewport: 500).tops, [0, 300], "Höher als der Ausschnitt")
        XCTAssertEqual(WholeBlocks.tops([300, 400], viewport: .infinity).tops, [0, 300])
    }
}
