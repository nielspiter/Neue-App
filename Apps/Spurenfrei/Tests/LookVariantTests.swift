import SwiftUI
import UIKit
import XCTest
import PhotoCore
@testable import Spurenfrei

/// Neue Gestaltung (`LookVariant.bold`): Schalter, Bilder, Anordnung auf der Startseite und Fläche des Ergebnisses.
@MainActor
final class LookVariantTests: XCTestCase {
    func testNewLookOnlyInTestBuilds() {
        XCTAssertTrue(LookVariant.isTestBuild(receiptName: nil, debug: true, enabled: true))
        XCTAssertTrue(LookVariant.isTestBuild(receiptName: "sandboxReceipt", debug: false, enabled: true))
        XCTAssertFalse(LookVariant.isTestBuild(receiptName: "receipt", debug: false, enabled: true), "App Store")
        XCTAssertFalse(LookVariant.isTestBuild(receiptName: "sandboxReceipt", debug: false, enabled: false), "zweite Sperre")
        XCTAssertEqual(LookVariant.shown("bold", testBuild: true), .bold)
        XCTAssertEqual(LookVariant.shown("bold", testBuild: false), .classic)
        XCTAssertEqual(LookVariant.shown("quatsch", testBuild: true), .classic)
        XCTAssertFalse(LookVariant.isBold("bold", .accessibility1), "große Schrift: bisheriger Aufbau")
        XCTAssertFalse(LookVariant.isBold("classic", .large))
    }

    func testEveryPictureExistsAndCeleryStaysNeutral() {
        for allergen in Allergen.allCases {
            for trace in [false, true] {
                guard let name = FoodItem.image(allergen, trace: trace) else {
                    XCTAssertEqual(allergen, .celery)
                    continue
                }
                XCTAssertNotNil(UIImage(named: name), name)
            }
        }
        for trace in [false, true] {
            let kiwi: String? = FoodItem.ownImage("Kiwi", trace: trace)
            XCTAssertNotNil(kiwi.flatMap { UIImage(named: $0) })
        }
        XCTAssertNil(FoodItem.ownImage("Erdbeere", trace: false))
        XCTAssertNil(FoodItem.ownImage("Kiwano", trace: false))
    }

    /// Kein Grün neben einem Urteil: Die mittlere Farbe der Kiwi ist nicht grünlich.
    func testKiwiIsNotGreen() throws {
        let image = try XCTUnwrap(UIImage(named: "food_kiwi"))
        let color = try XCTUnwrap(PackColor.average(image))
        XCTAssertFalse(PackColor.looksGreen(color))
    }

    func testFiveAllergensShowFourAndTheRest() {
        let profile = AllergyProfile(allergens: [.gluten, .eggs, .milk, .nuts], custom: ["Kiwi", "Erdbeere"])
        let items = FoodItem.all(profile)
        XCTAssertEqual(items.count, 6)
        XCTAssertEqual(items[3].name, Allergen.nuts.shortTitle)
        let parts = FoodItem.onStart(items)
        XCTAssertEqual(parts.shown.count, 4)
        XCTAssertEqual(parts.more, 2)
        XCTAssertTrue(BoldStart.moreNames(profile).contains("Erdbeere"))
        XCTAssertEqual(FoodItem.onStart(Array(items.prefix(4))).more, 0)
        XCTAssertTrue(FoodItem.all(AllergyProfile(allergens: [])).isEmpty)
    }

    /// Bilder und Namen liegen im Feld, neben dem Kreis und nicht übereinander.
    func testStartFieldHasRoom() {
        let screens: [(CGFloat, Bool)] = [(320, true), (375, true), (393, false), (402, false), (420, false), (440, false)]
        for (width, compact) in screens {
            for count in 1...4 {
                let plan = StartField(width: width, isCompact: compact, count: count)
                let field = CGRect(x: 0, y: 0, width: width, height: plan.height)
                var boxes: [CGRect] = []
                for index in 0..<count {
                    let food: CGRect = plan.foodBox(index)
                    let label: CGRect = plan.labelBox(index)
                    XCTAssertTrue(field.contains(food), "\(width) \(count) \(index)")
                    XCTAssertTrue(field.contains(label), "\(width) \(count) \(index)")
                    let dx: CGFloat = food.midX - plan.center.x
                    let dy: CGFloat = food.midY - plan.center.y
                    let distance: CGFloat = (dx * dx + dy * dy).squareRoot()
                    XCTAssertGreaterThanOrEqual(distance, plan.ring + plan.foodSize / 2 - 1, "\(width) \(count) \(index)")
                    let isLeft: Bool = index % 2 == 0
                    XCTAssertTrue(isLeft ? label.maxX <= plan.center.x - plan.ring : label.minX >= plan.center.x + plan.ring)
                    boxes += [food, label]
                }
                for (index, box) in boxes.enumerated() {
                    for other in boxes.dropFirst(index + 1) { XCTAssertFalse(box.intersects(other), "\(width) \(count)") }
                }
                XCTAssertGreaterThanOrEqual(plan.moreCenter.y - 14, 0)
                XCTAssertGreaterThanOrEqual(plan.height, plan.center.y + plan.ring)
            }
        }
    }

    private func label(_ ingredients: [String], traces: String = "", readable: Readability = .full) -> AllergenAnalysis {
        AllergenAnalysis(isFood: true, kind: .label, product: ProductInfo(name: "Test", brand: ""), listReadable: readable,
                         labelLanguage: "de", ingredients: ingredients.map { Ingredient(text: $0, translation: "") }, findings: [],
                         tracesOriginal: traces, tracesStatement: traces, dishes: [], note: "", tip: "")
    }

    func testResultIsNeverEmptyAndNeverCalmWhenUnclear() {
        let profile = AllergyProfile(allergens: [.nuts, .sesame], severity: .severe)
        let hit = AllergenCheck.verdict(for: label(["Zucker", "Haselnüsse"], traces: "Kann Spuren von Sesam enthalten."), profile: profile)
        XCTAssertEqual(ResultPlate.of(hit), .foods)
        let foods: [FoodItem] = hit.hits.map { FoodItem.of($0) }
        XCTAssertEqual(foods.first { $0.id == Allergen.nuts.rawValue }?.image, "food_nuts")
        XCTAssertEqual(foods.first { $0.id == Allergen.sesame.rawValue }?.image, "food_sesame_trace", "Spur als Krümel")
        XCTAssertTrue(foods.allSatisfy { !$0.name.isEmpty })

        let none = AllergenCheck.verdict(for: label(["Mais", "Salz"]), profile: profile)
        XCTAssertEqual(ResultPlate.of(none), .noHit)
        XCTAssertFalse(ResultPlate.asksForBetterPhoto(none, readable: .full))

        let partial = AllergenCheck.verdict(for: label(["Mais", "Salz"], readable: .partial), profile: profile)
        XCTAssertEqual(ResultPlate.of(partial), .question)
        XCTAssertTrue(ResultPlate.asksForBetterPhoto(partial, readable: .partial))

        let nobody = AllergenCheck.verdict(for: label(["Mais", "Salz"]), profile: AllergyProfile(allergens: []))
        XCTAssertEqual(ResultPlate.of(nobody), .question)
        XCTAssertFalse(ResultPlate.asksForBetterPhoto(nobody, readable: .full), "Es fehlt die Auswahl, nicht das Foto")
    }

    private func hit(_ allergen: Allergen, _ status: FindingStatus) -> Hit {
        Hit(key: allergen.rawValue, title: allergen.title, status: status, reason: "", allergen: allergen, fromText: true)
    }

    private func verdict(_ hits: [Hit], level: VerdictLevel, severe: Bool = true) -> Verdict {
        Verdict(level: level, hits: hits, tracesMatter: severe, readable: .full, kind: .label)
    }

    /// Alle Treffer stehen auf dem Teller, jeder in seiner Stufe, auch bei allen 14 Allergenen.
    func testPlateShowsEveryHitInItsZone() {
        let statuses: [FindingStatus] = [.contains, .traces, .possible]
        let hits: [Hit] = Allergen.allCases.enumerated().map { index, allergen -> Hit in hit(allergen, statuses[index % 3]) }
        let zones: [PlateZone] = PlateZone.all(verdict(hits, level: .contains))
        XCTAssertEqual(zones.map(\.status), statuses)
        XCTAssertEqual(Set(zones.flatMap(\.hits).map(\.id)), Set(hits.map(\.id)))
        for zone in zones {
            XCTAssertTrue(zone.hits.allSatisfy { $0.status == zone.status })
            XCTAssertEqual(zone.tone(tracesMatter: true), .avoid, "schwere Allergie: jede Stufe ist zu meiden")
            XCTAssertEqual(zone.tone(tracesMatter: false), zone.status == .contains ? .avoid : .caution)
        }
        XCTAssertTrue(PlateZone.all(verdict([], level: .nothingFound)).isEmpty)
    }

    /// Die Bilder passen zu zweit bzw. zu dritt in jede Breite, ab der ihre Maße gelten.
    func testFoodsFitTheirField() {
        for plan in PlatePlan.all {
            XCTAssertLessThanOrEqual(plan.picture * 2 + 8 + 24, plan.room)
            XCTAssertLessThanOrEqual(plan.searched * 3 + 8 + 16, plan.room)
            XCTAssertLessThanOrEqual(plan.searchedMany * 3 + 12 + 16 + 30, plan.room, "Platz für „+n“")
            XCTAssertLessThanOrEqual(plan.single + 16 + 24 + 120, plan.room, "Platz für den Namen")
        }
        XCTAssertEqual(PlatePlan.all.map(\.room), PlatePlan.all.map(\.room).sorted(by: >), "das größte zuerst")
        XCTAssertEqual(PlateZone.lines("Krebstiere", most: 2), 1, "ein Wort wird nie mitten im Wort getrennt")
    }

    /// Kleines iPhone (335 Punkt Breite): Beide Felder passen zwischen Kopf und Leiste, und bei einem Treffer bleibt Platz für die
    /// Warnung zu einer anderen Person.
    func testAnswerFitsTheSmallPhone() throws {
        let small: PlatePlan = try XCTUnwrap(PlatePlan.all.first { $0.room <= 335 })
        XCTAssertLessThanOrEqual(small.pairHeight * 2 + PlatePlan.zoneGap, 300)
        XCTAssertLessThanOrEqual(small.singleHeight + 12 + 56, 220)
    }

    /// Ohne graue Scheibe bleiben auch dunkle Krümel im Dunkeln sichtbar.
    func testDarkCrumbsAreLifted() {
        XCTAssertGreaterThan(FoodItem.darkLift("food_molluscs_trace"), 0)
        XCTAssertEqual(FoodItem.darkLift("food_nuts"), 0)
    }

    /// „Kein Treffer“ nennt immer alles, wonach gesucht wurde.
    func testSearchedFoodsNameEverything() {
        let mia: [FoodItem] = FoodItem.all(AllergyProfile(allergens: [.milk, .eggs, .peanuts]))
        let every: [FoodItem] = FoodItem.all(AllergyProfile(allergens: Allergen.allCases, custom: ["Kiwi"]))
        for item in mia { XCTAssertTrue(SearchedFoods.sentence(mia).contains(item.name)) }
        for item in every { XCTAssertTrue(SearchedFoods.sentence(every).contains(item.name)) }
        XCTAssertTrue(SearchedFoods.showsNames(mia))
        XCTAssertFalse(SearchedFoods.showsNames(every), "mehr als drei: der ganze Satz")
        XCTAssertFalse(SearchedFoods.caption.hasSuffix(":"))
        XCTAssertTrue(SearchedFoods.sentence(mia).hasPrefix(SearchedFoods.caption))
    }

    /// „Kein Treffer“ für Mia, „nicht geeignet“ für mich: gleiche Zeilen, die rote zuerst; bei Mia steht „keine Garantie“, nie ein Haken.
    func testPeopleStandInEqualRowsTheUnsuitableFirst() {
        let me = Person(id: Person.meID, name: "Ich", profile: AllergyProfile(allergens: [.nuts, .sesame], severity: .severe))
        let mia = Person(id: "mia", name: "Mia", profile: AllergyProfile(allergens: [.milk]))
        let ben = Person(id: "ben", name: "Ben", profile: AllergyProfile(allergens: [.sesame]))
        let read = label(["Zucker", "Haselnüsse"], traces: "Kann Spuren von Sesam enthalten.")
        let result = AllergenCheck.verdict(for: read, profile: mia.profile)
        XCTAssertEqual(result.level, .nothingFound)
        let checks: [CrossCheck] = [ben, me].map { CrossCheck.make(person: $0, analysis: read, theme: AppRecipe.theme) }
        let flagged: [CrossCheck] = CrossCheck.flagged(checks, below: result.level)
        let lines: [PersonLine] = PersonLine.list(result, personName: "Mia", flagged: flagged)
        XCTAssertEqual(lines.count, 3)
        XCTAssertEqual(lines.first?.id, Person.meID, "wer es meiden muss, steht oben")
        XCTAssertEqual(lines.first?.text, T("cross.status.avoid"))
        XCTAssertEqual(lines.first?.detail.isEmpty, false, "die Treffer stehen dabei")
        XCTAssertEqual(lines.last?.name, "Mia")
        XCTAssertEqual(lines.last?.text, T("cross.none"))
        XCTAssertEqual(lines.last?.symbol, NoHitMark.symbol)
        XCTAssertEqual(lines.filter(\.isChosen).count, 1)
        for bad in NoHitMark.forbidden { XCTAssertFalse(lines.contains { $0.symbol.contains(bad) }, bad) }

        XCTAssertTrue(PersonLine.list(result, personName: "Mia", flagged: []).isEmpty, "allein: die große Überschrift mit „keine Garantie“")
        let mine = AllergenCheck.verdict(for: read, profile: me.profile)
        XCTAssertTrue(PersonLine.list(mine, personName: nil, flagged: flagged).isEmpty, "mit Treffern bleibt das große Urteil")
    }

    /// In jeder Sprache nennt die neutrale Zeile beides: kein Treffer und keine Garantie.
    func testTheNeutralRowNamesTheGuaranteeInEveryLanguage() throws {
        for code in ["de", "en", "es", "fr", "it", "nl", "pl", "pt"] {
            let path = try XCTUnwrap(Bundle.main.path(forResource: code, ofType: "lproj"))
            let bundle = try XCTUnwrap(Bundle(path: path))
            let text: String = bundle.localizedString(forKey: "cross.none", value: nil, table: nil)
            let parts: [String] = text.components(separatedBy: ", ")
            XCTAssertEqual(parts.count, 2, code)
            let headline: String = bundle.localizedString(forKey: "verdict.none.headline.for", value: nil, table: nil)
            XCTAssertTrue(headline.hasSuffix(parts.last ?? "?"), code + ": dieselben Worte wie in der Überschrift")
        }
    }

    func testProductNameStandsOnTop() {
        for level in [VerdictLevel.contains, .traces, .unclear, .nothingFound] {
            XCTAssertTrue(ProductLine.isOnTop(level, isSmallPhone: false))
            XCTAssertEqual(ProductLine.isOnTop(level, isSmallPhone: true), level == .nothingFound)
        }
    }

    /// Gesuchtes ist kleiner als ein Treffer und liegt ganz auf seiner Scheibe; die Erdnuss ist immer als Erdnuss zu erkennen.
    func testSearchedFoodsStaySmallerThanHits() {
        for plan in PlatePlan.all {
            XCTAssertLessThan(plan.searched * SearchedPicture.share, plan.picture * 0.8)
            XCTAssertLessThan(SearchedPicture.badge(plan.searched), plan.searched / 2)
        }
        XCTAssertEqual(FoodItem.image(.peanuts, trace: true), "food_peanuts")
        XCTAssertEqual(FoodItem.image(.peanuts, trace: false), "food_peanuts")
        XCTAssertEqual(FoodItem.image(.sesame, trace: true), "food_sesame_trace")
    }

    /// Ein Hauptsatz, der Rest ruhig in der Leiste: Kein Schutzsatz fehlt, keiner ist gekürzt oder steht doppelt.
    func testEverySafetySentenceIsKept() {
        let profile = AllergyProfile(allergens: [.nuts, .sesame], severity: .severe)
        let theme: Theme = AppRecipe.theme
        func words(_ read: AllergenAnalysis) -> BoldWords {
            CheckReport.boldWords(AllergenCheck.verdict(for: read, profile: profile), profile: profile, personName: nil, theme: theme)
        }
        let none = words(label(["Mais", "Salz"]))
        let parts: [String] = [none.main].compactMap { $0 } + none.quiet
        XCTAssertEqual(parts.joined(separator: " "), T("verdict.none.warning"))
        XCTAssertEqual(parts.count, 2)

        let found = words(label(["Zucker", "Haselnüsse"], traces: "Kann Spuren von Sesam enthalten."))
        XCTAssertEqual(found, BoldWords(main: T("bon.severe.note"), reason: nil, quiet: [T("result.noguarantee")]))

        let partial = words(label(["Mais", "Salz"], readable: .partial))
        XCTAssertEqual(partial, BoldWords(main: T("next.retake"), reason: T("verdict.unclear.unreadable"), quiet: [T("result.noguarantee")]))

        let possible: Verdict = verdict([hit(.soy, .possible)], level: .unclear, severe: false)
        let maybe = CheckReport.boldWords(possible, profile: profile, personName: nil, theme: theme)
        XCTAssertEqual(maybe.main, AllergenCheck.nextStep(possible, personName: nil))
        XCTAssertEqual(maybe.main, T("next.check", possible.hits[0].title), "„Packung genau lesen“ steht groß da")
        XCTAssertEqual(maybe.quiet, [BoldWords.split(T("verdict.unclear.sub")).lead, T("result.noguarantee")], "und nicht noch einmal")
        XCTAssertFalse(BoldWords.split(T("verdict.unclear.sub")).rest.isEmpty)
        // Steht der Rat nicht im Hauptsatz, bleibt der ganze Satz.
        let torn = Verdict(level: .unclear, hits: possible.hits, tracesMatter: false, readable: .partial, kind: .label)
        let whole = CheckReport.boldWords(torn, profile: profile, personName: nil, theme: theme)
        XCTAssertEqual(whole.quiet, [CheckReport.boldReasonText(torn, profile: profile, personName: nil, theme: theme),
                                     T("result.noguarantee")].compactMap { $0 })
    }

    /// „Kein Treffer“ hat in jeder Sprache genau zwei Sätze: den Rat und den Grund.
    func testTheWarningSplitsInEveryLanguage() throws {
        for code in ["de", "en", "es", "fr", "it", "nl", "pl", "pt"] {
            let path = try XCTUnwrap(Bundle.main.path(forResource: code, ofType: "lproj"))
            let bundle = try XCTUnwrap(Bundle(path: path))
            let text: String = bundle.localizedString(forKey: "verdict.none.warning", value: nil, table: nil)
            let parts = BoldWords.split(text)
            XCTAssertFalse(parts.rest.isEmpty, code)
            XCTAssertEqual(parts.lead + " " + parts.rest, text, code)
        }
    }

    /// Ist die Liste nur zum Teil gelesen, sagt das die erste Seite, nicht erst die zweite Ebene.
    func testOpenListIsSaidOnTheFirstPage() {
        let profile = AllergyProfile(allergens: [.nuts, .sesame], severity: .severe)
        for readable in [Readability.full, .partial] {
            let read = label(["Zucker", "Haselnüsse"], traces: "Kann Spuren von Sesam enthalten.", readable: readable)
            let result = AllergenCheck.verdict(for: read, profile: profile)
            let text: String? = CheckReport.openListText(verdict: result, analysis: read)
            XCTAssertEqual(text, readable == .full ? nil : T("report.unreadable.partial"))
            XCTAssertEqual(CheckReport.boldReasonText(result, profile: profile, personName: nil, theme: AppRecipe.theme), T("bon.severe.note"))
        }
        let onlyTrace = label(["Zucker"], traces: "Kann Spuren von Sesam enthalten.", readable: .partial)
        let trace = AllergenCheck.verdict(for: onlyTrace, profile: profile)
        XCTAssertEqual(CheckReport.openListText(verdict: trace, analysis: onlyTrace), T("report.incomplete"))
    }

    func testProductRowLeadsToTheList() {
        let profile = AllergyProfile(allergens: [.nuts])
        let found = label(["Zucker", "Haselnüsse"])
        let none = label(["Mais", "Salz"])
        XCTAssertEqual(ReportRow.detail(found, verdict: AllergenCheck.verdict(for: found, profile: profile)),
                       T("result.row.places"))
        XCTAssertEqual(ReportRow.detail(none, verdict: AllergenCheck.verdict(for: none, profile: profile)),
                       T("result.row.list"))
        let partial = label(["Mais", "Salz"], readable: .partial)
        XCTAssertEqual(ReportRow.detail(partial, verdict: AllergenCheck.verdict(for: partial, profile: profile)),
                       CheckReport.readDone(partial) + " · " + T("result.row.list"), "nicht ganz gelesen steht immer da")
        XCTAssertEqual(ReportRow.title(productName: ""), T("result.title"))
    }

    /// „Keine Garantie“ steht je Bildschirm genau einmal: in der Überschrift („Kein Treffer“) oder ruhig in der Leiste.
    func testGuaranteeStandsExactlyOnce() {
        let profile = AllergyProfile(allergens: [.nuts, .sesame], severity: .severe)
        let hit = AllergenCheck.verdict(for: label(["Zucker", "Haselnüsse"], traces: "Kann Spuren von Sesam enthalten."), profile: profile)
        let none = AllergenCheck.verdict(for: label(["Mais", "Salz"]), profile: profile)
        let partial = AllergenCheck.verdict(for: label(["Mais", "Salz"], readable: .partial), profile: profile)
        XCTAssertTrue(CheckReport.showsHitGuarantee(hit))
        XCTAssertTrue(CheckReport.showsHitGuarantee(partial))
        XCTAssertFalse(CheckReport.showsHitGuarantee(none))
        XCTAssertEqual(VerdictHeader.symbol(for: none), NoHitMark.symbol, "nie ein Haken; die neue Gestaltung lässt das Zeichen ganz weg")
        XCTAssertEqual(VerdictHeader.title(none, personName: "Mia", theme: AppRecipe.theme), T("verdict.none.headline.for", "Mia"))

        XCTAssertTrue(BoldStart.showsGuarantee(hit))
        XCTAssertTrue(BoldStart.showsGuarantee(partial))
        XCTAssertTrue(BoldStart.showsGuarantee(nil))
        XCTAssertFalse(BoldStart.showsGuarantee(none))
        XCTAssertEqual(CheckRow.stageLines(none, theme: AppRecipe.theme).map(\.text), [T("shelf.row.none")], "dort steht der Satz schon")
    }

    /// Kleines iPhone: Die kurze Zeile zählt alle Treffer, auch Spuren, und beruhigt nie.
    func testShortLineCountsEveryHit() throws {
        let profile = AllergyProfile(allergens: [.nuts, .sesame], severity: .severe)
        let hit = AllergenCheck.verdict(for: label(["Zucker", "Haselnüsse"], traces: "Kann Spuren von Sesam enthalten."), profile: profile)
        let line = try XCTUnwrap(BoldStart.shortLine(hit))
        XCTAssertEqual(line.text, T("cross.status.avoid") + " · " + T("bon.hits.many", 2))
        XCTAssertEqual(line.symbol, FindingStatus.contains.symbol)
        XCTAssertEqual(line.color, VerdictTone.of(hit).headline)
        let none = AllergenCheck.verdict(for: label(["Mais", "Salz"]), profile: profile)
        XCTAssertNil(BoldStart.shortLine(none), "ohne Treffer der volle Satz mit „keine Garantie“")
    }

    func testQuestionNamesThePerson() {
        let mia = Person(id: "mia", name: "Mia", profile: AllergyProfile(allergens: [.milk]))
        XCTAssertTrue(BoldStart.question(for: mia).contains("Mia"))
        XCTAssertFalse(BoldStart.question(for: Person(id: Person.meID, name: "Ich", profile: mia.profile)).contains("%"))
    }

    func testDeletingEverythingAlsoResetsTheLook() {
        XCTAssertTrue(ProfileScreen.keysToDelete.contains(LookVariant.storageKey))
    }

    func testTextIsReadableOnTheNewGround() {
        for style in [UIUserInterfaceStyle.light, .dark] {
            for text in [BoldLook.inkUI, BoldLook.mutedUI, AppRecipe.petrolUI] {
                for ground in [BoldLook.groundUI, BoldLook.fillUI] {
                    XCTAssertGreaterThanOrEqual(contrast(text, ground, style), 4.5)
                }
            }
        }
    }

    private func contrast(_ first: UIColor, _ second: UIColor, _ style: UIUserInterfaceStyle) -> CGFloat {
        let a: CGFloat = luminance(first, style)
        let b: CGFloat = luminance(second, style)
        return (max(a, b) + 0.05) / (min(a, b) + 0.05)
    }

    private func luminance(_ color: UIColor, _ style: UIUserInterfaceStyle) -> CGFloat {
        var red: CGFloat = 0, green: CGFloat = 0, blue: CGFloat = 0, alpha: CGFloat = 0
        color.resolvedColor(with: UITraitCollection(userInterfaceStyle: style)).getRed(&red, green: &green, blue: &blue, alpha: &alpha)
        func linear(_ value: CGFloat) -> CGFloat { value <= 0.03928 ? value / 12.92 : pow((value + 0.055) / 1.055, 2.4) }
        let r: CGFloat = 0.2126 * linear(red)
        let g: CGFloat = 0.7152 * linear(green)
        let b: CGFloat = 0.0722 * linear(blue)
        return r + g + b
    }
}
