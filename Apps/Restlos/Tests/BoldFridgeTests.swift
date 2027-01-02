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
            let small: CGFloat = BoldFridgeMath.smallPicture(isShort: BoldFridgeMath.isShort(height))
            for rows in 1...3 {
                let tile: CGFloat = BoldFridgeMath.tilePicture(viewport: height, rows: rows)
                XCTAssertGreaterThan(tile, small)
                XCTAssertLessThanOrEqual(tile, (height > 0 ? height : 700) / 7)
            }
            XCTAssertGreaterThan(BoldFridgeMath.tilePicture(viewport: height, rows: 1), BoldFridgeMath.largerPicture)
        }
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
        XCTAssertEqual(BoldFridgeMath.later(count: 10, rows: 2, width: 420) { _ in 60 }.hidden, 2)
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
        // Die Überschrift nennt das Abgelaufene zuerst, der Satz zu heute bleibt darunter; auf der Karte steht „abgelaufen“.
        XCTAssertEqual(BoldTitle.make(story).text, T("fridge.title.check", "Joghurt"))
        XCTAssertTrue(BoldTitle.lead(story).text.contains("Reis"))
        XCTAssertEqual(BoldTitle.lead(story).day, T("days.today"))
        XCTAssertTrue(BoldNote.text(story.expired[0], now: now).hasSuffix(T("fridge.expired.word")))
        let many = BoldStory.make([item("Reis", 0), item("Joghurt", -2), item("Milch", -1), item("Brot", -1)], now: now)
        XCTAssertEqual(BoldTitle.make(many).text, T("fridge.title.check.n", 3))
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
        // Alles hält noch: nur das Früheste steht groß.
        let calm = BoldStory.make([item("Eier", 13), item("Äpfel", 6)], now: now)
        XCTAssertEqual(calm.lead.map(\.name), ["Äpfel"])
        XCTAssertEqual(calm.rest.map { $0.item.name }, ["Eier"])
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
