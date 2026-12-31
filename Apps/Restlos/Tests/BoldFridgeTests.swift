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

    func testListForLargestTypeAndVeryMuchFood() {
        XCTAssertTrue(BoldFridgeMath.showsShelves(count: 6, isAccessibilitySize: false))
        XCTAssertFalse(BoldFridgeMath.showsShelves(count: 6, isAccessibilitySize: true))
        XCTAssertFalse(BoldFridgeMath.showsShelves(count: BoldFridgeMath.listFrom, isAccessibilitySize: false))
        XCTAssertFalse(BoldFridgeMath.showsShelves(count: 0, isAccessibilitySize: false))
    }

    /// Nichts verschwindet: gezeigt plus „+3“ ist immer alles, und die Namen behalten Platz.
    func testEveryThingIsShownOrCounted() {
        for page in [CGFloat(335), 353, 380, 400] {
            for rank in 0..<4 {
                let width: CGFloat = BoldFridgeMath.shelfWidth(page: page) - 2 * BoldFridgeMath.inset(rank)
                for count in 1...20 {
                    let plan = BoldFridgeMath.plan(count: count, width: width)
                    XCTAssertEqual(plan.shown + plan.hidden, count)
                    XCTAssertGreaterThanOrEqual(plan.shown, min(count, 2))
                    let more: CGFloat = plan.hidden > 0 ? BoldFridgeMath.moreWidth : 0
                    XCTAssertGreaterThanOrEqual((width - more) / CGFloat(plan.shown), 66, "\(page) \(rank) \(count)")
                }
            }
        }
        let large = BoldFridgeMath.plan(count: 4, width: 257, textScale: 1.4)
        XCTAssertEqual(large.shown, 2, "Große Schrift: weniger nebeneinander")
        XCTAssertEqual(large.hidden, 2)
    }

    /// „Heute“ ist am größten, jeder Boden darunter kleiner und schmaler.
    func testTodayIsLargest() {
        for rank in 1..<4 {
            XCTAssertLessThan(BoldFridgeMath.picture(rank, scale: 1), BoldFridgeMath.picture(rank - 1, scale: 1))
            XCTAssertLessThan(BoldFridgeMath.depth(rank, scale: 1), BoldFridgeMath.depth(rank - 1, scale: 1))
            XCTAssertGreaterThan(BoldFridgeMath.inset(rank), BoldFridgeMath.inset(rank - 1))
        }
        XCTAssertEqual(BoldFridgeMath.crowd(2), 1)
        XCTAssertLessThan(BoldFridgeMath.crowd(4), BoldFridgeMath.crowd(3))
    }

    /// Beispiel-Vorrat: auf dem Air fast in voller Größe, auf dem kleinsten iPhone verkleinert, aber nie winzig.
    func testScaleFollowsTheScreen() {
        let rest: CGFloat = BoldFridgeMath.frame(hasNote: false)
            + BoldFridgeMath.rest(counts: [2, 2, 1, 1], hasEmptyToday: false, hasRecipe: true)
        let ranks: [Int] = [0, 1, 2, 3]
        XCTAssertGreaterThan(BoldFridgeMath.scale(available: 760, ranks: ranks, rest: rest), 0.9)
        XCTAssertEqual(BoldFridgeMath.scale(available: 598, ranks: ranks, rest: rest), 0.62, accuracy: 0.001)
        XCTAssertEqual(BoldFridgeMath.scale(available: 0, ranks: ranks, rest: rest), 1, "noch nicht vermessen")
        XCTAssertEqual(BoldFridgeMath.scale(available: 2_000, ranks: ranks, rest: rest), 1)
    }

    /// iPhone SE: Kopf, alle vier Böden, Rezept und „Etwas hinzufügen“ stehen ganz über der Leiste, auch mit vollen Böden.
    func testShortPhoneShowsAllShelvesAndTheButton() {
        XCTAssertTrue(BoldFridgeMath.isShort(598))
        XCTAssertFalse(BoldFridgeMath.isShort(679), "iPhone mini")
        XCTAssertFalse(BoldFridgeMath.isShort(761), "iPhone Air")
        XCTAssertFalse(BoldFridgeMath.isShort(0), "noch nicht vermessen")
        let ranks: [Int] = [0, 1, 2, 3]
        for counts in [[2, 2, 1, 1], [3, 2, 1, 1], [4, 5, 3, 5]] {
            for height in [CGFloat(583), 598] {
                let rest: CGFloat = BoldFridgeMath.frame(hasNote: true, isShort: true)
                    + BoldFridgeMath.rest(counts: counts, hasEmptyToday: false, hasRecipe: true, isShort: true)
                let scale: CGFloat = BoldFridgeMath.scale(available: height, ranks: ranks, rest: rest, least: 0.5)
                var pictures: CGFloat = 0
                for rank in ranks { pictures += BoldFridgeMath.picture(rank, scale: scale) * (1 + BoldFridgeMath.lift) }
                XCTAssertLessThanOrEqual(rest + pictures, height + 0.5, "\(counts) \(height)")
                XCTAssertGreaterThan(BoldFridgeMath.picture(0, scale: scale), 54, "„Heute“ bleibt gut zu sehen")
            }
        }
    }

    /// Volle Böden auf dem SE, unten mit Menge und Tagen in zwei Zeilen: Auch dann steht der Knopf ganz über der Leiste.
    func testFullShelvesWithDaysStillFitTheShortPhone() {
        let ranks: [Int] = [0, 1, 2, 3]
        for height in [CGFloat(583), 598] {
            let rest: CGFloat = BoldFridgeMath.frame(hasNote: true, isShort: true)
                + BoldFridgeMath.rest(counts: [4, 4, 3, 5], hasEmptyToday: false, hasRecipe: true, isShort: true, hasDays: true)
            let scale: CGFloat = BoldFridgeMath.scale(available: height, ranks: ranks, rest: rest, least: 0.5)
            var pictures: CGFloat = 0
            for rank in ranks { pictures += BoldFridgeMath.picture(rank, scale: scale) * (1 + BoldFridgeMath.lift) }
            XCTAssertLessThanOrEqual(rest + pictures, height + 0.5)
        }
    }

    /// Kein Boden ragt über den Textrand; Tag, Abstand und Boden füllen genau die Seite.
    func testShelvesEndAtTheMargin() {
        for page in [CGFloat(335), 353, 380, 400] {
            let width: CGFloat = BoldFridgeMath.shelfWidth(page: page)
            XCTAssertEqual(BoldFridgeMath.dayWidth + BoldFridgeMath.dayGap + width, page, accuracy: 0.01)
        }
    }

    /// Die Menge steht unter dem Namen, die Tage darunter in eigener Zeile: nichts wird gekürzt.
    func testAmountAndDaysHaveTheirOwnLines() {
        XCTAssertEqual(BoldNote.lines("5 Stück · noch ca. 10 Tage"), ["5 Stück", "noch ca. 10 Tage"])
        XCTAssertEqual(BoldNote.lines("1 Schale"), ["1 Schale"])
        XCTAssertEqual(BoldNote.lines(nil), [])
        XCTAssertEqual(BoldNote.lines(""), [])
    }

    /// Namen werden nie gekürzt und nie einzeln verkleinert: Fehlt wenig, schrumpft der ganze Boden; sonst bricht das Wort um und
    /// verliert keinen Buchstaben. Fachlich angepasst: Vorher schrumpfte „Champignons“ allein und stand kleiner als die Nachbarn.
    func testLongNamesAreNeverCut() {
        let font = UIFont.systemFont(ofSize: 13, weight: .semibold)
        let page: CGFloat = 335
        let slot: CGFloat = (BoldFridgeMath.shelfWidth(page: page) - BoldFridgeMath.moreWidth) / 3
        let room: CGFloat = BoldName.room(slot: slot, shown: 3, isShort: false)
        XCTAssertEqual(room, slot - 2, accuracy: 0.01)
        let champignons: CGFloat = BoldName.widest("Champignons", font: font)
        XCTAssertGreaterThan(champignons, room)
        XCTAssertEqual(BoldName.scale(widest: champignons, width: room, canHyphenate: true), 1, "umbrechen statt verkleinern")
        XCTAssertTrue(BoldName.breaks(widest: champignons, width: room))
        let together: CGFloat = BoldName.scale(widest: champignons, width: room, canHyphenate: false)
        XCTAssertFalse(BoldName.breaks(widest: champignons * together, width: room), "ohne Wörterbuch: alle gemeinsam kleiner")
        XCTAssertEqual(BoldName.scale(widest: 60, width: 64, canHyphenate: true), 1)
        let slightly: CGFloat = BoldName.scale(widest: 68, width: 64, canHyphenate: true)
        XCTAssertLessThan(slightly, 1)
        XCTAssertGreaterThanOrEqual(slightly, BoldName.least)
        XCTAssertFalse(BoldName.breaks(widest: 68 * slightly, width: 64))
        XCTAssertGreaterThanOrEqual(BoldName.scale(widest: 900, width: 64, canHyphenate: false), BoldName.leastUnbroken)
        XCTAssertTrue(BoldName.breaks(widest: BoldName.widest("Frühlingszwiebeln", font: font), width: slot - 2))
        XCTAssertEqual(BoldName.widest("Reis (gekocht)", font: font), BoldName.widest("(gekocht)", font: font), accuracy: 0.01)
        for name in ["Frühlingszwiebeln", "Rote Champignons", "Ei"] {
            let broken: String = BoldName.hyphenated(name, locale: Locale(identifier: "de_DE"))
            XCTAssertEqual(broken.replacingOccurrences(of: "\u{00AD}", with: ""), name)
        }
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

    /// „noch ca. 10 Tage“ je Sache nur, solange nebeneinander Platz ist.
    func testDaysLineOnlyForFewThings() {
        XCTAssertTrue(BoldFridgeMath.showsDays(count: 2))
        XCTAssertFalse(BoldFridgeMath.showsDays(count: 3))
        XCTAssertFalse(BoldFridgeMath.showsDays(count: 6))
        let plain: CGFloat = BoldFridgeMath.rest(counts: [2, 3], hasEmptyToday: false, hasRecipe: false)
        let broken: CGFloat = BoldFridgeMath.rest(counts: [2, 3], hasEmptyToday: false, hasRecipe: false, broken: 1)
        XCTAssertEqual(broken - plain, 16, accuracy: 0.01, "Platz für die zweite Zeile")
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

    // MARK: Sonderfälle

    func testExpiredStandsFirstAndRed() throws {
        let days = TimelineDays.pantry([item("Reis", 0, amount: "1 Schale"), item("Joghurt", -2, amount: "1 Becher")], now: now)
        let today = try XCTUnwrap(days.first)
        XCTAssertEqual(today.items.map(\.name), ["Joghurt", "Reis"])
        let over = try XCTUnwrap(TimelineNote.item(today.items[0], kind: .today, now: now))
        XCTAssertEqual(over.text, T("days.over"))
        XCTAssertTrue(over.isAlert)
    }

    /// Voller Vorrat: „Reispfanne mit Spinat“ steht unter dem Boden, also stehen Reis und Spinat darauf und nicht hinter „+2“.
    func testFoodOfTheShownRecipeStandsFirst() throws {
        let all: [PantryItem] = [item("Brot", 0), item("Joghurt", -2), item("Milch", 0), item("Reis vom Vortag", 0), item("Spinat", 0)]
        let day = try XCTUnwrap(TimelineDays.pantry(all, now: now).first)
        XCTAssertEqual(day.items.map(\.name), ["Joghurt", "Brot", "Milch", "Reis vom Vortag", "Spinat"])
        let sorted = BoldOrder.usedFirst(day, uses: ["Reis", "Spinat"], language: "de", now: now)
        XCTAssertEqual(sorted.items.map(\.name), ["Joghurt", "Reis vom Vortag", "Spinat", "Brot", "Milch"])
        XCTAssertEqual(sorted.title, day.title)
        let plain = BoldOrder.usedFirst(day, uses: [], language: "de", now: now)
        XCTAssertEqual(plain.items.map(\.name), day.items.map(\.name))
    }

    func testScreenshotStoriesSaveNothingAndCoverTheCases() throws {
        let real: [PantryItem] = [item("Reis", 0), item("Feta", 1), item("Eier", 13)]
        let later = BoldFridgeShot.items(real, story: "later", now: now)
        XCTAssertNotEqual(TimelineDays.pantry(later, now: now).first?.kind, .today)
        let over = BoldFridgeShot.items(real, story: "over", now: now)
        XCTAssertTrue(over.contains { $0.daysLeft(now: now) < 0 })
        let full = BoldFridgeShot.items(real, story: "full", now: now)
        XCTAssertTrue(BoldFridgeMath.showsShelves(count: full.count, isAccessibilitySize: false))
        XCTAssertTrue(TimelineDays.pantry(full, now: now).contains { $0.items.count > 4 }, "ein Boden mit „+n“")
        XCTAssertTrue(full.allSatisfy { $0.modelContext == nil })
        XCTAssertEqual(Set(full.map(\.shelfID)).count, full.count)

        let suite: String = "restlos.tests.\(UUID().uuidString)"
        let defaults = try XCTUnwrap(UserDefaults(suiteName: suite))
        defer { defaults.removePersistentDomain(forName: suite) }
        defaults.set("full", forKey: BoldFridgeShot.key)
        XCTAssertEqual(BoldFridgeShot.items(real, defaults: defaults, now: now).count, 3, "nur mit Beispieldaten")
    }
}
