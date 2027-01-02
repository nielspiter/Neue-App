import PhotoCore
import SwiftUI
import UIKit
import XCTest
@testable import Restlos

/// Neue Gestaltung des Starts (`LookVariant.bold`): der Schalter, was auf die Böden passt und was bei Sonderfällen gilt.
@MainActor
final class BoldFridgeTests: XCTestCase {
    private let now = Date(timeIntervalSince1970: 1_800_000_000)

    private func item(_ name: String, _ days: Int, amount: String = "") -> PantryItem {
        let useBy: Date = TextLanguage.calendar.date(byAdding: .day, value: days, to: now) ?? now
        return PantryItem(name: name, amount: amount, category: "produce", useBy: useBy, estValue: 1, addedAt: now)
    }

    // MARK: Schalter

    func testNewLookOnlyInTestBuilds() {
        XCTAssertTrue(LookVariant.isTestBuild(receiptName: nil, debug: true, enabled: true))
        XCTAssertTrue(LookVariant.isTestBuild(receiptName: "sandboxReceipt", debug: false, enabled: true))
        XCTAssertFalse(LookVariant.isTestBuild(receiptName: "receipt", debug: false, enabled: true), "App Store")
        XCTAssertFalse(LookVariant.isTestBuild(receiptName: "sandboxReceipt", debug: false, enabled: false), "zweite Sperre")
        XCTAssertEqual(LookVariant.shown("bold", testBuild: true), .bold)
        XCTAssertEqual(LookVariant.shown("bold", testBuild: false), .classic, "im Store gilt eine gespeicherte Wahl nicht")
        XCTAssertEqual(LookVariant.shown("quatsch", testBuild: true), .classic)
    }

    func testDeleteAllResetsTheLook() throws {
        let suite: String = "restlos.tests.\(UUID().uuidString)"
        let defaults = try XCTUnwrap(UserDefaults(suiteName: suite))
        defer { defaults.removePersistentDomain(forName: suite) }
        defaults.set("bold", forKey: LookVariant.storageKey)
        RestlosData.wipeDefaults(defaults)
        XCTAssertNil(defaults.string(forKey: LookVariant.storageKey))
    }

    // MARK: Böden

    /// Nichts verschwindet: gezeigt plus „+3“ ist immer alles, höchstens sechs Plätze groß.
    func testEveryThingIsShownOrCounted() {
        for perRow in [2, 3] {
            for count in 0...30 {
                let plan = BoldFridgeMath.stage(count: count, perRow: perRow)
                let shown: Int = plan.rows.reduce(0, +)
                XCTAssertEqual(shown + plan.hidden, count)
                XCTAssertLessThanOrEqual(shown, BoldFridgeMath.stageMost)
                XCTAssertTrue(plan.rows.allSatisfy { $0 > 0 && $0 <= perRow }, "\(perRow) \(count)")
                XCTAssertNotEqual(plan.hidden, 1, "„+1“ wäre genau der Platz, den die Sache selbst braucht")
            }
        }
        XCTAssertEqual(BoldFridgeMath.stage(count: 2, perRow: 3).rows, [2])
        XCTAssertEqual(BoldFridgeMath.stage(count: 4, perRow: 3).rows, [2, 2])
        XCTAssertEqual(BoldFridgeMath.stage(count: 5, perRow: 3).rows, [3, 2])
        XCTAssertEqual(BoldFridgeMath.stage(count: 9, perRow: 3).rows, [3, 2])
        XCTAssertEqual(BoldFridgeMath.stage(count: 9, perRow: 3).hidden, 4)
    }

    /// Kleiner Boden: so viele Sachen, dass kein Name mitten im Wort bricht; lange Namen bekommen mehr Platz.
    func testSmallShelfLeavesRoomForTheNames() {
        let font = UIFont.systemFont(ofSize: 13, weight: .semibold)
        let names: [String] = ["Frühlingszwiebeln", "Vollkornhaferflocken", "Feta", "Zucchini", "Eier", "Milch"]
        for page in [CGFloat(375), 393, 420, 440] {
            for count in 1...names.count {
                let plan = BoldFridgeMath.small(count: count, width: page) { BoldName.widest(Array(names.prefix($0)), font: font) }
                XCTAssertEqual(plan.shown + plan.hidden, count)
                XCTAssertGreaterThanOrEqual(plan.shown, 1)
                XCTAssertLessThanOrEqual(plan.shown, BoldFridgeMath.smallMost)
                let room: CGFloat = BoldFridgeMath.smallSlot(shown: plan.shown, hidden: plan.hidden, width: page) - 2
                let widest: CGFloat = BoldName.widest(Array(names.prefix(plan.shown)), font: font)
                let scale: CGFloat = BoldName.scale(widest: widest, width: room, least: BoldName.least, canHyphenate: true)
                XCTAssertFalse(BoldName.breaks(widest: widest * scale, width: room), "\(page) \(count)")
            }
        }
        // „+9 weitere“ hat einen eigenen Platz in der Reihe, so breit wie die anderen.
        let many = BoldFridgeMath.small(count: 12, width: 420) { _ in 60 }
        XCTAssertEqual(many.shown, 3)
        XCTAssertEqual(many.hidden, 9)
        XCTAssertEqual(BoldFridgeMath.smallSlot(shown: 3, hidden: 9, width: 420), BoldFridgeMath.smallSlot(shown: 4, hidden: 0, width: 420))
        XCTAssertEqual(BoldFridgeMath.small(count: 4, width: 375) { $0 > 3 ? 200 : 60 }.hidden, 1, "nur der lange Name wartet")
        let short = BoldFridgeMath.small(count: 4, width: 420) { _ in 60 }
        XCTAssertEqual(short.shown, 4)
        XCTAssertEqual(short.hidden, 0)
    }

    /// Die Fotos auf den Kacheln wachsen mit dem Bildschirm und sind immer größer als auf dem Boden, füllen aber nie die Seite.
    func testStageIsLargest() {
        XCTAssertTrue(BoldFridgeMath.isShort(598))
        XCTAssertFalse(BoldFridgeMath.isShort(679), "iPhone mini")
        XCTAssertFalse(BoldFridgeMath.isShort(0), "noch nicht vermessen")
        for height in [CGFloat(0), 583, 598, 761, 850] {
            for rows in 1...3 {
                let tile: CGFloat = BoldFridgeMath.tilePicture(viewport: height, rows: rows)
                let large: CGFloat = BoldFridgeMath.shelfPicture(viewport: height, stageRows: rows, isLarge: true)
                let small: CGFloat = BoldFridgeMath.shelfPicture(viewport: height, stageRows: rows, isLarge: false)
                XCTAssertGreaterThan(tile, large)
                XCTAssertGreaterThan(large, small)
                XCTAssertGreaterThanOrEqual(small, 40)
                XCTAssertLessThanOrEqual(tile, (height > 0 ? height : 700) / 7)
            }
            // Steht oben eine Reihe, sind die Fotos auf dem Boden deutlich größer als die früheren 42 und 52 Punkte.
            XCTAssertGreaterThanOrEqual(BoldFridgeMath.shelfPicture(viewport: height, stageRows: 1, isLarge: true), 64)
            // Folgt darunter nichts mehr, darf eine einzelne Reihe größer sein, aber höchstens ein Viertel der Seite.
            let alone: CGFloat = BoldFridgeMath.tilePicture(viewport: height, rows: 1, isAlone: true)
            XCTAssertGreaterThan(alone, BoldFridgeMath.tilePicture(viewport: height, rows: 1))
            XCTAssertLessThanOrEqual(alone, (height > 0 ? height : 700) / 4)
        }
    }

    /// Wenige Sachen und sonst nichts auf der Seite: Die Kacheln füllen die Fläche und lassen Platz für Überschrift, Hinweis und Knopf;
    /// kein Foto wird kleiner als vorher.
    func testFewThingsFillThePage() {
        let gap: CGFloat = BoldFridgeMath.tileGap
        for height in [CGFloat(583), 598, 761, 850] {
            let isShort: Bool = BoldFridgeMath.isShort(height)
            for count in 1...4 {
                let perRow: Int = BoldFridgeMath.fillPerRow(count)
                let rows: Int = BoldFridgeMath.stage(count: count, perRow: perRow).rows.count
                let picture: CGFloat = BoldFridgeMath.fillPicture(viewport: height, count: count)
                let before: CGFloat = BoldFridgeMath.tilePicture(viewport: height, rows: count > 2 ? 2 : 1, isAlone: true)
                XCTAssertGreaterThanOrEqual(picture, before, "\(height) \(count)")
                // Text neben dem Foto braucht keine eigene Höhe, sonst rund 80.
                let tile: CGFloat = picture + 2 * BoldTile.inset + (count == 2 ? 0 : 80)
                let all: CGFloat = tile * CGFloat(rows) + gap * CGFloat(rows - 1)
                XCTAssertLessThanOrEqual(all, height - (isShort ? 250 : 255), "\(height) \(count)")
                if count <= 2 { XCTAssertGreaterThan(all, height * 0.48, "\(height) \(count)") }
            }
        }
        XCTAssertGreaterThan(BoldTile.pictureWidth(380, isWide: true, share: BoldTile.largeShare), BoldTile.pictureWidth(185, isWide: false))
        XCTAssertGreaterThan(BoldTile.textWidth(335, isWide: true, share: BoldTile.largeShare), 110)
    }

    /// Zwei Böden für das Spätere: nichts verschwindet, jeder Boden hat höchstens vier Sachen und kein Name bricht.
    func testLaterUsesTwoShelvesWhenThereIsRoom() {
        let font = UIFont.systemFont(ofSize: 13, weight: .semibold)
        let all: [String] = ["Cherrytomaten", "Feta", "Zucchini", "Eier", "Vollkornhaferflocken", "Milch", "Brot", "Äpfel", "Zwiebeln", "Reis"]
        for page in [CGFloat(375), 420] {
            for count in 1...all.count {
                for rows in 1...2 {
                    let plan = BoldFridgeMath.later(count: count, rows: rows, width: page) { BoldName.widest(Array(all[$0]), font: font) }
                    XCTAssertEqual(plan.rows.reduce(0, +) + plan.hidden, count)
                    XCTAssertEqual(plan.rows.count, rows > 1 && count > 3 ? 2 : 1)
                    XCTAssertTrue(plan.rows.allSatisfy { $0 > 0 && $0 <= BoldFridgeMath.smallMost }, "\(page) \(count)")
                }
            }
        }
        XCTAssertEqual(BoldFridgeMath.later(count: 4, rows: 2, width: 420) { _ in 60 }.rows, [2, 2])
        XCTAssertEqual(BoldFridgeMath.later(count: 10, rows: 2, width: 420) { _ in 60 }.hidden, 3)
        // Ein langer Name auf dem ersten Boden: Drei passen noch, der vierte rückt auf den zweiten.
        XCTAssertEqual(BoldFridgeMath.later(count: 7, rows: 2, width: 420) { $0.contains(3) && $0.count > 3 ? 200 : 60 }.rows.first, 3)
        XCTAssertTrue(BoldFridgeMath.later(count: 0, rows: 2, width: 420) { _ in 60 }.rows.isEmpty)
    }

    /// Jedes Lebensmittel hat ein Bild: das Foto, und solange es fehlt die Zeichnung. Auch ein Foto mit breitem Rand passt auf seinen Platz.
    func testPhotosFallBackToTheDrawingAndFit() throws {
        let size = CGSize(width: 136, height: 90)
        for art in FoodArt.allCases {
            let image: FoodImage = FoodPhoto.image(art)
            XCTAssertNotNil(UIImage(named: image.name), art.rawValue)
            XCTAssertEqual(image.name, UIImage(named: art.photoAssetName) == nil ? art.warmAssetName : art.photoAssetName)
            XCTAssertTrue(CGRect(x: 0, y: 0, width: 1, height: 1).contains(image.box), art.rawValue)
            let side: CGFloat = image.side(fitting: size)
            XCTAssertLessThanOrEqual(image.box.height * side, size.height + 0.01)
            XCTAssertLessThanOrEqual(image.box.width * side * image.ratio, size.width + 0.01)
        }
        let format = UIGraphicsImageRendererFormat()
        format.opaque = false
        format.scale = 1
        let canvas = CGSize(width: 256, height: 128)
        let picture: UIImage = UIGraphicsImageRenderer(size: canvas, format: format).image { context in
            UIColor.red.setFill()
            context.fill(CGRect(x: 64, y: 32, width: 128, height: 64))
        }
        let box: CGRect = try XCTUnwrap(FoodPhoto.opaqueBox(try XCTUnwrap(picture.cgImage)))
        XCTAssertEqual(box.minX, 0.25, accuracy: 0.02)
        XCTAssertEqual(box.minY, 0.25, accuracy: 0.02)
        XCTAssertEqual(box.width, 0.5, accuracy: 0.03)
        XCTAssertEqual(box.height, 0.5, accuracy: 0.03)
    }

    /// Die Menge steht unter dem Namen, die Tage darunter in eigener Zeile: nichts wird gekürzt.
    func testAmountAndDaysHaveTheirOwnLines() {
        XCTAssertEqual(BoldNote.lines("5 Stück · noch ca. 10 Tage"), ["5 Stück", "noch ca. 10 Tage"])
        XCTAssertEqual(BoldNote.lines("1 Schale"), ["1 Schale"])
        XCTAssertEqual(BoldNote.lines(nil), [])
        XCTAssertEqual(BoldNote.lines(""), [])
    }

    /// Namen werden nie gekürzt und nie einzeln verkleinert: Der ganze Boden schrumpft gemeinsam; nur ein Wort, das auch dann nicht
    /// passt, bricht mit Trennstrich um und verliert keinen Buchstaben.
    func testLongNamesAreNeverCut() {
        XCTAssertEqual(BoldName.scale(widest: 60, width: 64, least: BoldName.least, canHyphenate: true), 1)
        let slightly: CGFloat = BoldName.scale(widest: 66, width: 64, least: BoldName.least, canHyphenate: true)
        XCTAssertLessThan(slightly, 1)
        XCTAssertLessThanOrEqual(66 * slightly * 1.05, 64, "mit Luft gemessen")
        XCTAssertEqual(BoldName.scale(widest: 900, width: 64, least: BoldName.leastStage, canHyphenate: true), BoldName.leastStage)
        XCTAssertGreaterThanOrEqual(BoldName.scale(widest: 900, width: 64, least: BoldName.leastStage, canHyphenate: false), 0.5)
        // Drei lange Namen nebeneinander auf dem kleinsten iPhone.
        let font = UIFont.systemFont(ofSize: 15, weight: .semibold)
        let room: CGFloat = 375 / 3 - 2
        let widest: CGFloat = BoldName.widest(["Frühlingszwiebeln", "Champignons", "Ei"], font: font)
        let scale: CGFloat = BoldName.scale(widest: widest, width: room, least: BoldName.leastStage, canHyphenate: true)
        XCTAssertFalse(BoldName.breaks(widest: widest * scale, width: room))
        XCTAssertEqual(BoldName.widest("Reis (gekocht)", font: font), BoldName.widest("(gekocht)", font: font), accuracy: 0.01)
        for name in ["Frühlingszwiebeln", "Rote Champignons", "Ei"] {
            let broken: String = BoldName.hyphenated(name, locale: Locale(identifier: "de_DE"))
            XCTAssertEqual(broken.replacingOccurrences(of: "\u{00AD}", with: ""), name)
        }
    }

    func testDateHasShorterFormsForSmallPhones() throws {
        let date: Date = try XCTUnwrap(DateComponents(calendar: Calendar(identifier: .gregorian), year: 2026, month: 12, day: 31, hour: 12).date)
        for code in ["de", "en", "fr", "es", "it", "pt", "nl", "pl"] {
            let texts: [String] = BoldDate.texts(date, locale: Locale(identifier: code))
            XCTAssertEqual(texts.count, 3)
            XCTAssertLessThan(texts[1].count, texts[0].count, code)
            XCTAssertLessThanOrEqual(texts[2].count, texts[1].count, code)
            for text in texts { XCTAssertTrue(text.contains("31"), code) }
        }
    }

    /// Die Überschrift wird kleiner, bevor ein Wort bricht.
    func testHeadlineFitsItsLongestWord() {
        XCTAssertEqual(BoldHeadline.size(base: 34, text: "Reis und Spinat müssen heute weg", width: 335), 34)
        let size: CGFloat = BoldHeadline.size(base: 51, text: "Frühlingszwiebeln heute aufbrauchen", width: 335)
        XCTAssertLessThan(size, 51)
        let widest: CGFloat = BoldName.widest("Frühlingszwiebeln", font: UIFont.systemFont(ofSize: size, weight: .bold))
        XCTAssertLessThanOrEqual(widest, 335)
    }

    /// Jede Zeichnung liegt in ihrem Bild und füllt den gewünschten Platz genau in einer Richtung aus.
    func testFoodBoxesFit() {
        let size = CGSize(width: 136, height: 110)
        for art in FoodArt.allCases {
            let box: CGRect = art.box
            XCTAssertTrue(CGRect(x: 0, y: 0, width: 1, height: 1).contains(box), art.rawValue)
            let side: CGFloat = art.side(fitting: size)
            XCTAssertLessThanOrEqual(box.width * side, size.width + 0.01)
            XCTAssertLessThanOrEqual(box.height * side, size.height + 0.01)
        }
    }

    /// Leerer Start auf dem SE: Kopf und Vorschau reichen bis zum Foto-Knopf, „Milch“ und „Käse“ beginnen erst darunter.
    func testQuickAddStartsBelowTheButtonOnShortPhones() throws {
        XCTAssertNil(EmptyStartLayout.firstScreen(0), "noch nicht vermessen")
        XCTAssertNil(EmptyStartLayout.firstScreen(761), "iPhone Air")
        let height: CGFloat = try XCTUnwrap(EmptyStartLayout.firstScreen(598))
        let buttonTop: CGFloat = 598 - KitchenButtonDock.gap - Kitchen.homeButtonHeight - EmptyStartLayout.buttonGap
        XCTAssertGreaterThanOrEqual(EmptyStartLayout.topGap + height, buttonTop)
    }

    /// Kein Bild ist besser als ein falsches: Diese Sachen bekommen die Kiste ihrer Gruppe.
    func testNoWrongFoodPicture() {
        for name in ["Champignons", "Pilze", "Salatgurke", "Lauch", "Garnelen", "Blätterteig", "Honigmelone", "Käsekuchen",
                     "Milchschokolade", "Apfelsaft", "Reisessig", "Tomatensuppe", "Nudelsalat", "Wiener Schnitzel", "Zitronengras",
                     "Ice cream", "Black pepper", "Mushrooms", "Pindakaas", "Bœuf haché", "Alho-francês", "Sok jabłkowy"] {
            XCTAssertNil(FoodArt.match(name, language: "de"), name)
        }
        XCTAssertEqual(FoodArt.match("Zitronenmelisse", language: "de"), .herbs)
        XCTAssertEqual(FoodArt.match("Pepperoni", language: "en"), .sausage)
        XCTAssertEqual(FoodArt.match("Tomatenmark", language: "de"), .jar)
        XCTAssertEqual(FoodArt.match("Buttermilch", language: "de"), .milk)
        XCTAssertEqual(FoodArt.match("Eisbergsalat", language: "de"), .greens)
        for category in ["produce", "dairy", "meat_fish", "grains", "other"] {
            let symbol: String = Pantry.symbol(for: category)
            XCTAssertNotNil(UIImage(systemName: symbol), symbol)
            XCTAssertFalse(["carrot", "fish"].contains(symbol), "Gruppe, kein einzelnes Lebensmittel")
        }
    }

    /// Schutzhinweis: Dass das Datum auf der Packung gilt und der Allergie-Hinweis stehen immer ganz auf der Seite, nicht erst hinter ⓘ.
    func testHintNamesThePackDateAndAllergy() {
        XCTAssertTrue(BoldFridgeHint.full.contains(T("fridge.hint.days")))
        XCTAssertTrue(BoldFridgeHint.full.contains(T("fridge.hint.allergy")))
        XCTAssertNotEqual(T("fridge.hint.days"), "fridge.hint.days")
        XCTAssertNotEqual(T("fridge.hint.allergy"), "fridge.hint.allergy")
    }

    /// Fotos der neuen Gestaltung in allen 8 Sprachen, mit den Fallen („-“ = kein Foto): Ein falsches Bild ist schlimmer als keines.
    func testExtraPhotosNeverShowTheWrongFood() {
        let cases: [String: String] = [
            "de": """
            Süßkartoffeln=-|Süßkartoffelpüree=-|Kokosmilch=-|Leberkäse=-|Erdnussbutter=-|Apfelsaft=juice|Orangensaft=juice|\
            Traubensaft=juice|Tomatensaft=-|Möhrensaft=-|Bratensaft=-|Rote-Bete-Saft=-|Hähnchen=chicken|Hähnchenbrust=chicken|\
            Nudelsalat=leftovers|Hackfleisch=mince|Champignons=mushroom|Gewürzgurken=-|Saure Gurken=-|Grüne Bohnen=-|Rotkohl=-|\
            Kürbiskerne=-|Maiswaffeln=-|Bananenbrot=bread|Butter Chicken=chicken|Chili con Carne=-|Getrocknete Pilze=-|Ingwer gemahlen=-|\
            Parmaschinken=sausage|Bierschinken=sausage|Vegane Hackfleisch Alternative=-|Butterkekse=-|Butternut=-|Blaubeer-Muffins=-|\
            Erdbeerjoghurt=yogurt|Pilze mit Reis=rice|Ingwertee=-|Birnen=pear|Thunfisch im eigenen Saft=-|Buttermilch=milk|Kräuterbutter=-|\
            Kohlrabi=-|Rosenkohl=-|Grünkohl=-|Chinakohl=-|Lauchzwiebeln=onion|Spargelcremesuppe=-|Tofuwürstchen=sausage|\
            Bio-Gurke, 1 Stück=cucumber|Reis (gekocht)=rice|Reste vom Reis=rice|Mais (Dose)=corn|Weintrauben hell=grapes|\
            Butter, gesalzen=butter|Knoblauch=garlic|Eisbergsalat=lettuce|Hafermilch=milk|Butterkäse=cheese|Maishähnchen=chicken|\
            Schinkenwurst=sausage|Schinkennudeln=pasta|Ziegenkäse=cheese|Buttertoast=bread|Kürbiskernbrot=bread|Zwiebeln rot=onion|\
            Maiskeimöl=-|Pilzsuppe=-|Eingelegte Gurken=-|Frischkäse=cheese|Avocado und Tomate=tomato|Kochbananen=-|Rinderbrühe=-|\
            Gurkensalat=-|Krautsalat=-|Obstsalat=-|Grüner Salat=greens|Rinderleber=-|\
            Spinat=spinach|Babyspinat=spinach|Rahmspinat=-|Mangold=-|Kopfsalat=lettuce|Rucola=greens|Gemischter Salat=greens|Feldsalat=greens
            """,
            "en": """
            Sweet potatoes=-|Coconut milk=-|Peanut butter=-|Apple juice=juice|Tomato juice=-|Pineapple juice=juice|Tuna in own juice=-|\
            Chicken breast=chicken|Pasta salad=leftovers|Minced beef=mince|Ground beef=mince|Mushroom soup=-|Corned beef=-|Ginger beer=-|\
            Banana bread=bread|Pickled cucumbers=-|Brussels sprouts=-|Red cabbage=-|Green beans=-|Butter beans=legumes|\
            Butter lettuce=lettuce|Chili con carne=-|Pumpkin seeds=-|Corn flakes=-|Ground ginger=-|Avocado oil=-|Parma ham=sausage|\
            Mince pies=-|Grape tomatoes=tomato|Beef tomatoes=tomato|Strawberry yogurt=yogurt|Cream cheese=cheese|Minced garlic=garlic|\
            Black pepper=-|Dried lentils=legumes|Dried mushrooms=-|Ham and cheese=cheese|Vegan butter=-|Cauliflower rice=rice|\
            Corn tortillas=bread|Hamburger=-|Unsalted butter=butter|Peanut butter cookies=-|Baby corn=-|Butter chicken=chicken|\
            Pork steak=-|Beef stock=-|Ham sandwich=sausage|Pear cider=-|Coleslaw=-|\
            Spinach=spinach|Kale=-|Swiss chard=-|Lettuce=lettuce|Lamb's lettuce=greens|Rocket salad=greens|Spinach salad=greens
            """,
            "es": """
            Batatas=-|Boniato=-|Leche de coco=-|Mantequilla de cacahuete=-|Zumo de manzana=juice|Zumo de tomate=-|Pollo=chicken|\
            Ensalada de pasta=leftovers|Carne picada=mince|Carne picada de ternera=mince|Sopa de champiñones=-|Uvas pasas=-|\
            Judías verdes=-|Col de Bruselas=-|Jamón serrano=sausage|Pan de maíz=bread|Chile con carne=-|Atún en su jugo=fish|\
            Pimiento=pepper|Calabacín=zucchini|Crema de calabaza=-|Pepinos en vinagre=-|Patatas=potato|Aceite de aguacate=-|Lombarda=-|\
            Hígado de ternera=-|Yogur de fresas=yogurt|Carne picada de pollo=chicken|Cebolla=onion|\
            Espinacas=spinach|Lechuga=lettuce|Ensalada=greens|Acelgas=-
            """,
            "fr": """
            Patates douces=-|Lait de coco=-|Beurre de cacahuète=-|Jus de pomme=juice|Jus de tomate=-|Rôti au jus=-|Poulet=chicken|\
            Salade de pâtes=leftovers|Viande hachée=mince|Bœuf haché=mince|Raisins secs=-|Haricots verts=-|Choux de Bruxelles=-|\
            Chou rouge=-|Chou-fleur=cauliflower|Chou-rave=-|Petit beurre=-|Jambon cru=sausage|Soupe de poireaux=-|Farine de maïs=-|\
            Piment doux=-|Pommes de terre=potato|Gâteau aux bananes=-|Huile d'avocat=-|Chou à la crème=-|Jambon-beurre=sausage|\
            Yaourt aux fraises=yogurt|Champignons de Paris=mushroom|Pommes=apple|Foie de bœuf=-|Bouillon de bœuf=-|\
            Épinards=spinach|Laitue=lettuce|Salade=greens|Roquette=greens
            """,
            "it": """
            Patate dolci=-|Latte di cocco=-|Burro di arachidi=-|Succo di mela=juice|Succo di pomodoro=-|Tonno al naturale=fish|\
            Pollo=chicken|Insalata di pasta=leftovers|Carne macinata=mince|Zuppa di funghi=-|Uva passa=-|Fagiolini=-|\
            Cavolini di Bruxelles=-|Cavolo nero=-|Cavolo rapa=-|Prosciutto crudo=sausage|Prosciutto=sausage|Farina di mais=-|\
            Zucchine=zucchini|Semi di zucca=-|Peperoni=pepper|Funghi secchi=-|Biscotti al burro=-|Cavolfiore=cauliflower|Pepe nero=-|\
            Zenzero in polvere=-|Uova=egg|Fiori di zucca=-|Yogurt alle fragole=yogurt|Fegato di manzo=-|\
            Spinaci=spinach|Lattuga=lettuce|Insalata=greens|Rucola=greens
            """,
            "nl": """
            Zoete aardappel=-|Kokosmelk=-|Pindakaas=-|Appelsap=juice|Sinaasappelsap=juice|Tomatensap=-|Kip=chicken|Kipfilet=-|\
            Pastasalade=leftovers|Gehakt=mince|Gehaktballen=-|Champignonsoep=-|Gedroogde champignons=-|Rozijnen=-|Sperziebonen=-|\
            Spruitjes=-|Rode kool=-|Boerenkool=-|Koolrabi=-|Bloemkool=cauliflower|Rauwe ham=sausage|Boterham=-|Boterkoek=-|Pompoenpitten=-|\
            Maismeel=-|Zure komkommer=-|Bananenbrood=bread|Aardappelen=potato|Tonijn in sap=fish|Karnemelk=-|Hamburger=-|Uien=onion|\
            Kipgehakt=-|\
            Spinazie=spinach|Kropsla=lettuce|Sla=greens|Boerenkool=-
            """,
            "pl": """
            Bataty=-|Słodkie ziemniaki=-|Mleko kokosowe=-|Masło orzechowe=-|Sok jabłkowy=juice|Sok pomidorowy=-|Ananas w soku=-|\
            Kurczak=chicken|Sałatka makaronowa=leftovers|Mięso mielone=mince|Zupa pieczarkowa=-|Suszone grzyby=-|Rodzynki=-|\
            Fasola szparagowa=-|Brukselka=-|Kapusta czerwona=-|Kapusta kiszona=-|Kapusta pekińska=-|Ogórki kiszone=-|Szynka parmeńska=-|\
            Mąka kukurydziana=-|Chleb z dynią=bread|Pestki dyni=-|Olej z awokado=-|Papryka=pepper|Imbir mielony=-|Maślanka=-|\
            Ziemniaki=potato|Chili con carne=-|Kalarepa=-|Jagody goji=-|Ser żółty=cheese|Wątróbka wołowa=-|Masło klarowane=-|\
            Szpinak=spinach|Sałata=lettuce|Rukola=greens|Jarmuż=-
            """,
            "pt": """
            Batata-doce=-|Batatas=potato|Leite de coco=-|Manteiga de amendoim=-|Sumo de maçã=juice|Sumo de tomate=-|Atum em sumo=-|\
            Frango=chicken|Bife de frango=chicken|Salada de massa=leftovers|Carne picada=mince|Sopa de cogumelos=-|Uvas passas=-|\
            Feijão verde=-|Couve-de-bruxelas=-|Couve-flor=cauliflower|Repolho roxo=-|Alho-francês=leek|Alho=garlic|Presunto=sausage|\
            Farinha de milho=-|Pão de milho=bread|Abóbora manteiga=-|Doce de abóbora=-|Chili com carne=-|Curgete=zucchini|\
            Óleo de abacate=-|Salsa=herbs|Bolo de banana=-|Pepinos em conserva=-|Fígado de vitela=-|Bife de peru=chicken|Bife de porco=-|\
            Espinafres=spinach|Alface=lettuce|Salada=greens|Rúcula=greens
            """
        ]
        XCTAssertEqual(cases.count, 8)
        for (language, text) in cases {
            for entry in text.split(separator: "|") {
                let parts: [String] = entry.split(separator: "=").map { String($0) }
                guard parts.count == 2 else { return XCTFail(String(entry)) }
                let found: String
                switch FoodPick.match(parts[0], language: language) {
                case .art(let art)?: found = art.rawValue
                case .extra(let extra)?: found = extra.rawValue
                case nil: found = "-"
                }
                XCTAssertEqual(found, parts[1], "\(language): \(parts[0])")
            }
        }
    }

    /// Jede Sache hat in jeder Sprache mindestens ein Wort, das zu ihr führt; ohne Foto steht die Kiste da, nie ein fremdes Bild.
    func testEveryExtraPhotoCanBeFound() {
        let names: [String: [FoodExtra: String]] = [
            "de": [
                .mushroom: "champignon", .cucumber: "gurke", .banana: "banane", .berries: "beeren", .grapes: "traube", .leek: "lauch",
                .cabbage: "weisskohl", .cauliflower: "blumenkohl", .mince: "hackfleisch", .beef: "rindfleisch", .ham: "schinken",
                .butter: "butter", .legumes: "hulsenfruchte", .tofu: "tofu", .pear: "birne", .avocado: "avocado", .corn: "mais",
                .pumpkin: "kurbis", .beetroot: "rote bete", .asparagus: "spargel", .ginger: "ingwer", .chili: "chili", .juice: "saft",
                .leftovers: "reste",
                .spinach: "spinat", .lettuce: "kopfsalat"
            ],
            "en": [
                .mushroom: "mushroom", .cucumber: "cucumber", .banana: "banana", .berries: "berries", .grapes: "grapes", .leek: "leek",
                .cabbage: "cabbage", .cauliflower: "cauliflower", .mince: "mince", .beef: "beef", .ham: "ham", .butter: "butter",
                .legumes: "lentils", .tofu: "tofu", .pear: "pear", .avocado: "avocado", .corn: "corn", .pumpkin: "pumpkin",
                .beetroot: "beetroot", .asparagus: "asparagus", .ginger: "ginger", .chili: "chilli", .juice: "juice",
                .leftovers: "leftovers",
                .spinach: "spinach", .lettuce: "lettuce"
            ],
            "es": [
                .mushroom: "champinon", .cucumber: "pepino", .banana: "platano", .berries: "fresas", .grapes: "uva", .leek: "puerro",
                .cabbage: "repollo", .cauliflower: "coliflor", .mince: "carne picada", .beef: "ternera", .ham: "jamon york",
                .butter: "mantequilla", .legumes: "lentejas", .tofu: "tofu", .pear: "pera", .avocado: "aguacate", .corn: "maiz",
                .pumpkin: "calabaza", .beetroot: "remolacha", .asparagus: "esparrago", .ginger: "jengibre", .chili: "chile",
                .juice: "zumo", .leftovers: "sobras",
                .spinach: "espinaca", .lettuce: "lechuga"
            ],
            "fr": [
                .mushroom: "champignon", .cucumber: "concombre", .banana: "banane", .berries: "fraises", .grapes: "raisin",
                .leek: "poireau", .cabbage: "chou", .cauliflower: "chou fleur", .mince: "viande hachee", .beef: "boeuf", .ham: "jambon",
                .butter: "beurre", .legumes: "lentilles", .tofu: "tofu", .pear: "poire", .avocado: "avocat", .corn: "mais",
                .pumpkin: "citrouille", .beetroot: "betterave", .asparagus: "asperge", .ginger: "gingembre", .chili: "piment",
                .juice: "jus", .leftovers: "restes",
                .spinach: "epinard", .lettuce: "laitue"
            ],
            "it": [
                .mushroom: "funghi", .cucumber: "cetriolo", .banana: "banana", .berries: "fragole", .grapes: "uva", .leek: "porro",
                .cabbage: "cavolo", .cauliflower: "cavolfiore", .mince: "carne macinata", .beef: "manzo", .ham: "prosciutto cotto",
                .butter: "burro", .legumes: "lenticchie", .tofu: "tofu", .pear: "pera", .avocado: "avocado", .corn: "mais",
                .pumpkin: "zucca", .beetroot: "barbabietola", .asparagus: "asparago", .ginger: "zenzero", .chili: "peperoncino",
                .juice: "succo", .leftovers: "avanzi",
                .spinach: "spinaci", .lettuce: "lattuga"
            ],
            "nl": [
                .mushroom: "champignon", .cucumber: "komkommer", .banana: "banaan", .berries: "aardbeien", .grapes: "druif", .leek: "prei",
                .cabbage: "kool", .cauliflower: "bloemkool", .mince: "gehakt", .beef: "rundvlees", .ham: "ham", .butter: "boter",
                .legumes: "linzen", .tofu: "tofu", .pear: "peer", .avocado: "avocado", .corn: "mais", .pumpkin: "pompoen",
                .beetroot: "rode biet", .asparagus: "asperge", .ginger: "gember", .chili: "chilipeper", .juice: "sap",
                .leftovers: "restjes",
                .spinach: "spinazie", .lettuce: "kropsla"
            ],
            "pl": [
                .mushroom: "pieczarka", .cucumber: "ogorek", .banana: "banan", .berries: "truskawki", .grapes: "winogrona", .leek: "por",
                .cabbage: "kapusta", .cauliflower: "kalafior", .mince: "mieso mielone", .beef: "wolowina", .ham: "szynka",
                .butter: "maslo", .legumes: "soczewica", .tofu: "tofu", .pear: "gruszka", .avocado: "awokado", .corn: "kukurydza",
                .pumpkin: "dynia", .beetroot: "burak", .asparagus: "szparag", .ginger: "imbir", .chili: "chili", .juice: "sok",
                .leftovers: "resztki",
                .spinach: "szpinak", .lettuce: "salata"
            ],
            "pt": [
                .mushroom: "cogumelo", .cucumber: "pepino", .banana: "banana", .berries: "morangos", .grapes: "uva", .leek: "alho frances",
                .cabbage: "repolho", .cauliflower: "couve flor", .mince: "carne picada", .beef: "carne de vaca", .ham: "fiambre",
                .butter: "manteiga", .legumes: "lentilhas", .tofu: "tofu", .pear: "pera", .avocado: "abacate", .corn: "milho",
                .pumpkin: "abobora", .beetroot: "beterraba", .asparagus: "espargo", .ginger: "gengibre", .chili: "malagueta",
                .juice: "sumo", .leftovers: "sobras",
                .spinach: "espinafre", .lettuce: "alface"
            ]
        ]
        XCTAssertEqual(names.count, 8)
        for (language, words) in names {
            for extra in FoodExtra.allCases {
                guard let word = words[extra] else { XCTFail("\(language) \(extra)"); continue }
                XCTAssertEqual(FoodPick.match(word, language: language), .extra(extra), "\(language): \(word)")
            }
        }
        for extra in FoodExtra.allCases {
            XCTAssertEqual(FoodPhoto.image(.extra(extra))?.name, UIImage(named: extra.photoAssetName) == nil ? nil : extra.photoAssetName)
            XCTAssertNil(FoodArt(rawValue: extra.rawValue), "Zeichnungen und „Bisher“ bleiben unverändert")
        }
    }

    // MARK: Sonderfälle

    /// Abgelaufenes steht nie neben dem, was heute gegessen werden soll.
    func testExpiredIsSeparatedFromToday() throws {
        let story = BoldStory.make([item("Reis", 0), item("Joghurt", -2, amount: "1 Becher"), item("Feta", 1)], now: now)
        XCTAssertEqual(story.lead.map(\.name), ["Reis"])
        XCTAssertEqual(story.kind, .today)
        XCTAssertFalse(story.leadIsExpired)
        XCTAssertEqual(story.expired.map(\.name), ["Joghurt"])
        XCTAssertEqual(story.fresh.map(\.name), ["Reis", "Feta"])
        let over = try XCTUnwrap(TimelineNote.item(story.expired[0], kind: .today, now: now))
        XCTAssertEqual(over.text, T("days.over"))
        XCTAssertTrue(over.isAlert)
        // Das Abgelaufene hat seinen eigenen Block mit „abgelaufen“ und Warnsatz; die Überschrift sagt nur, was heute weg muss.
        XCTAssertTrue(BoldTitle.make(story).text.contains("Reis"))
        XCTAssertFalse(BoldTitle.make(story).text.contains("Joghurt"))
        XCTAssertEqual(BoldTitle.make(story).day, T("days.today"))
        XCTAssertNotEqual(T("fridge.expired.hint"), "fridge.expired.hint")
        XCTAssertTrue(BoldNote.text(story.expired[0], now: now).hasSuffix(T("fridge.expired.word")))
        let many = BoldStory.make([item("Reis", 0), item("Joghurt", -2), item("Milch", -1), item("Brot", -1)], now: now)
        XCTAssertEqual(many.expired.count, 3)
        XCTAssertTrue(BoldTitle.make(many).text.contains("Reis"))
    }

    /// Drängt sonst nichts, ist das Abgelaufene die Seite, nicht „Alles hält noch“.
    func testOnlyExpiredLeads() {
        let story = BoldStory.make([item("Joghurt", -2), item("Eier", 13)], now: now)
        XCTAssertTrue(story.leadIsExpired)
        XCTAssertEqual(story.lead.map(\.name), ["Joghurt"])
        XCTAssertTrue(story.expired.isEmpty)
        XCTAssertEqual(story.fresh.map(\.name), ["Eier"])
        XCTAssertEqual(BoldTitle.make(story).text, T("home.title.expired", "Joghurt"))
        let alone = BoldStory.make([item("Joghurt", -2)], now: now)
        XCTAssertTrue(alone.leadIsExpired)
        XCTAssertTrue(alone.rest.isEmpty)
    }

    func testNextDayLeadsWhenNothingIsDueToday() {
        let story = BoldStory.make([item("Eier", 13), item("Zucchini", 2), item("Feta", 1), item("Tomaten", 1)], now: now)
        XCTAssertEqual(story.kind, .soon)
        XCTAssertEqual(story.lead.map(\.name), ["Feta", "Tomaten"])
        XCTAssertEqual(story.rest.map { $0.item.name }, ["Zucchini", "Eier"])
        XCTAssertEqual(story.rest.map { $0.day }, [T("timeline.inTwo"), T("timeline.later")])
        XCTAssertEqual(BoldTitle.make(story).day, T("timeline.word.tomorrow"))
        // Alles hält noch: die nächsten bis zu vier stehen auf Kacheln, das Früheste zuerst; der Rest folgt auf dem Boden.
        let calm = BoldStory.make([item("Eier", 13), item("Äpfel", 6)], now: now)
        XCTAssertEqual(calm.lead.map(\.name), ["Äpfel", "Eier"])
        XCTAssertTrue(calm.rest.isEmpty)
        let more = BoldStory.make([item("Eier", 13), item("Äpfel", 6), item("Reis", 20), item("Karotten", 9), item("Zwiebeln", 15)], now: now)
        XCTAssertEqual(more.lead.map(\.name), ["Äpfel", "Karotten", "Eier", "Zwiebeln"])
        XCTAssertEqual(more.rest.map { $0.item.name }, ["Reis"])
        XCTAssertEqual(BoldTitle.make(calm).text, T("home.title.fine"))
        let eaten: PantryItem = item("Reis", 0)
        eaten.usedAt = now
        XCTAssertTrue(BoldStory.make([eaten], now: now).lead.isEmpty)
    }

    func testTitleNamesOneOrTwoThenCounts() {
        func title(_ names: [String]) -> BoldTitle { BoldTitle.make(BoldStory.make(names.map { item($0, 0) }, now: now)) }
        XCTAssertTrue(title(["Reis (gekocht)", "Spinat"]).before.contains("Reis"))
        XCTAssertFalse(title(["Reis (gekocht)", "Spinat"]).text.contains("("))
        XCTAssertTrue(title(["Reis", "Spinat"]).text.contains("Spinat"))
        XCTAssertEqual(title(["Reis"]).day, T("days.today"))
        XCTAssertTrue(title(["Reis", "Spinat", "Brot"]).text.contains("3"))
        XCTAssertTrue(title(["Kirschtomaten vom Markt", "Vollkornhaferflocken"]).text.contains("2"), "zu lang für die Überschrift")
        for names in [["Reis"], ["Reis", "Spinat"], ["Reis", "Spinat", "Brot"]] {
            XCTAssertFalse(title(names).text.contains("*"))
            XCTAssertFalse(title(names).text.contains("%"))
        }
        XCTAssertTrue(title(["100 % Saft*"]).text.contains("100 % Saft*"), "Sonderzeichen im Namen stören nicht")
        XCTAssertEqual(BoldTitle.short("(ohne Namen)"), "(ohne Namen)")
    }

    func testRecipeUsesWhatIsDueAndNeverExpiredFood() {
        func pick(_ lead: [String], _ stock: [String], _ expired: [String], _ uses: [[String]]) -> Int? {
            BoldRecipe.pick(lead: lead, stock: stock, expired: expired, recipes: uses.map { (uses: $0, language: "de") })
        }
        let stock: [String] = ["Reis", "Spinat", "Feta", "Eier", "Zucchini"]
        XCTAssertEqual(pick(["Reis", "Spinat"], stock, [], [["Eier", "Zucchini"], ["Reis", "Eier"], ["Reis", "Spinat"]]), 2)
        XCTAssertNil(pick(["Reis"], stock, [], [["Eier", "Zucchini"]]), "nichts davon ist heute fällig")
        XCTAssertNil(pick(["Reis"], stock, ["Joghurt"], [["Reis", "Eier", "Joghurt"]]), "Abgelaufenes wird nie verkocht")
        XCTAssertNil(pick(["Reis"], ["Reis"], [], [["Reis", "Lachs"]]), "nur eine Sache da")
        XCTAssertEqual(pick(["Feta"], stock, [], [["Feta", "Eier", "Lachs"], ["Feta", "Zucchini"]]), 1, "weniger, was fehlt")
        XCTAssertNil(pick(["Reis"], stock, [], []))
    }

    func testCookLabelAvoidsWrongGrammar() {
        XCTAssertEqual(BoldRecipe.label("Reispfanne mit Spinat", language: "de"), T("fridge.cook", "Reispfanne mit Spinat"))
        XCTAssertEqual(BoldRecipe.label("Gebratener Reis mit Ei", language: "de"), T("fridge.cook.plain", "Gebratener Reis mit Ei"))
        XCTAssertEqual(BoldRecipe.label("Eier mit Spinat", language: "de"), T("fridge.cook", "Eier mit Spinat"))
    }

    func testScreenshotStoriesSaveNothingAndCoverTheCases() throws {
        let real: [PantryItem] = [item("Reis", 0), item("Feta", 1), item("Eier", 13)]
        let later = BoldFridgeShot.items(real, story: "later", now: now)
        XCTAssertNotEqual(TimelineDays.pantry(later, now: now).first?.kind, .today)
        let over = BoldFridgeShot.items(real, story: "over", now: now)
        XCTAssertTrue(over.contains { $0.daysLeft(now: now) < 0 })
        let full = BoldFridgeShot.items(real, story: "full", now: now)
        XCTAssertGreaterThan(BoldStory.make(full, now: now).rest.count, BoldFridgeMath.smallMost, "ein Boden mit „+n“")
        XCTAssertGreaterThan(BoldStory.make(BoldFridgeShot.items(real, story: "many", now: now), now: now).lead.count, 2)
        XCTAssertTrue(BoldStory.make(BoldFridgeShot.items(real, story: "overonly", now: now), now: now).leadIsExpired)
        XCTAssertEqual(BoldStory.make(BoldFridgeShot.items(real, story: "calm", now: now), now: now).kind, .later)
        XCTAssertEqual(BoldStory.make(BoldFridgeShot.items(real, story: "long", now: now), now: now).lead.count, 2)
        XCTAssertTrue(full.allSatisfy { $0.modelContext == nil })
        XCTAssertEqual(Set(full.map(\.shelfID)).count, full.count)

        let suite: String = "restlos.tests.\(UUID().uuidString)"
        let defaults = try XCTUnwrap(UserDefaults(suiteName: suite))
        defer { defaults.removePersistentDomain(forName: suite) }
        defaults.set("full", forKey: BoldFridgeShot.key)
        XCTAssertEqual(BoldFridgeShot.items(real, defaults: defaults, now: now).count, 3, "nur mit Beispieldaten")
    }
}
