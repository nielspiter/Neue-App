import PhotoCore
import SwiftUI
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

    // MARK: Sonderfälle

    func testExpiredStandsFirstAndRed() throws {
        let days = TimelineDays.pantry([item("Reis", 0, amount: "1 Schale"), item("Joghurt", -2, amount: "1 Becher")], now: now)
        let today = try XCTUnwrap(days.first)
        XCTAssertEqual(today.items.map(\.name), ["Joghurt", "Reis"])
        let over = try XCTUnwrap(TimelineNote.item(today.items[0], kind: .today, now: now))
        XCTAssertEqual(over.text, T("days.over"))
        XCTAssertTrue(over.isAlert)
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
