import XCTest
import SwiftUI
import UIKit
import PhotoCore
@testable import GainPlate

/// GP-0373 (25.12.2026): der Teller als Bild der App: Fotos im Tellerrand, gezeichnete Speisen statt Symbolen, eintragen mit
/// einem Tipp auf „Heute“, kurze Bezahlseite.
@MainActor
final class Z2Gp0373TellerTests: XCTestCase {
    // MARK: Gezeichnete Speisen

    /// Jedes Gericht der App bekommt eine Zeichnung aus seinen Zutaten, nie einen leeren Teller.
    func testEveryDishHasADrawing() {
        XCTAssertFalse(PlanDish.all.isEmpty)
        for dish in PlanDish.all {
            let kinds = FoodArt.kinds(ingredientIDs: dish.ingredients.map(\.id))
            XCTAssertFalse(kinds.isEmpty, dish.id)
            XCTAssertLessThanOrEqual(kinds.filter { !$0.isBase }.count, FoodArt.topLimit, dish.id)
        }
    }

    func testDrawingFollowsTheIngredients() {
        XCTAssertEqual(FoodArt.kinds(ingredientIDs: ["chickenbreast", "riceraw", "broccoli", "oliveoil"]), [.rice, .meat, .greens])
        XCTAssertEqual(FoodArt.kinds(ingredientIDs: ["pastadry", "beefground10", "tomatosauce", "gouda"]),
                       [.pasta, .sauce, .meat, .cheese])
        XCTAssertEqual(FoodArt.kinds(ingredientIDs: ["salmon", "potatoraw", "broccoli"]), [.fish, .potato, .greens])
        XCTAssertEqual(FoodArt.kinds(ingredientIDs: ["wwbread", "tunawater", "cottagecheese"]), [.bread, .fish],
                       "Hüttenkäse macht aus Brot keinen Brei")
    }

    func testDrawingFollowsTheNameAndInventsNothing() {
        XCTAssertEqual(FoodArt.kinds(name: "Skyr mit Beeren"), [.cream, .berries])
        XCTAssertEqual(FoodArt.kinds(name: "Lachs mit Kartoffeln"), [.fish, .potato])
        XCTAssertEqual(FoodArt.kinds(name: "Kurczak z ryżem"), [.rice, .meat])
        XCTAssertEqual(FoodArt.kinds(name: "Pommes frites"), [.potato], "kein Apfel")
        XCTAssertEqual(FoodArt.kinds(name: "Oeufs"), [.egg])
        XCTAssertEqual(FoodArt.kinds(name: "Restaurant"), [], "unbekannt: leerer Teller")
        XCTAssertEqual(FoodArt.kinds(name: ""), [])
        XCTAssertFalse(FoodArt.kinds(name: "Preiselbeeren").contains(.rice), "„reis“ mitten im Wort zählt nicht")
    }

    // MARK: Teller

    /// Das ausgeschnittene Stück liegt im Teller und trifft die Mitte des Bogens, nicht die Mulde.
    func testPhotoPieceStaysOnTheRim() {
        let side: CGFloat = 272
        let piece = Z2PlatePiece(start: 0.1, end: 0.35, ringWidth: 42)
        let full = CGRect(x: 0, y: 0, width: side, height: side)
        let box = piece.box(side: side)
        XCTAssertTrue(full.insetBy(dx: -1, dy: -1).contains(box))
        let path = piece.path(in: full)
        XCTAssertTrue(path.contains(Z2PlateDay.position(of: 0.22, side: side, ringWidth: 42)))
        XCTAssertFalse(path.contains(CGPoint(x: side / 2, y: side / 2)), "die Mulde bleibt frei für die Zahl")
        XCTAssertFalse(path.contains(Z2PlateDay.position(of: 0.7, side: side, ringWidth: 42)))
    }

    func testExampleDayUsesTheAppsOwnPhotos() throws {
        let day = try XCTUnwrap(Z2PaywallHero.exampleDay())
        XCTAssertEqual(day.photos.count, 2, "zwei Mahlzeiten mit Foto, eine ohne")
        for segment in day.plate.segments.prefix(2) { XCTAssertNotNil(day.photos[segment.id].flatMap { UIImage(data: $0) }) }
        XCTAssertLessThan(day.plate.segments.last?.end ?? 1, day.plate.bandStart ?? 0, "ein Stück des Tages ist noch frei")
    }

    // MARK: Eintragen mit einem Tipp

    func testQuickRowOnlySuggestsRealHabits() throws {
        let calendar = Calendar.current
        let now: Date = try XCTUnwrap(calendar.date(bySettingHour: 16, minute: 0, second: 0, of: .now))
        func ago(_ days: Int) throws -> Date { try XCTUnwrap(calendar.date(byAdding: .day, value: -days, to: now)) }
        let names = ["Skyr", "Skyr", "Kuchen"]
        let dates = [try ago(1), try ago(2), try ago(3)]
        let none = [false, false, false]
        XCTAssertEqual(Z2TodayQuickRule.pick(names: names, dates: dates, isSummary: none, todayNames: [], isToday: true, now: now), 0)
        XCTAssertNil(Z2TodayQuickRule.pick(names: names, dates: dates, isSummary: none, todayNames: ["skyr"], isToday: true, now: now),
                     "heute schon eingetragen: kein Vorschlag")
        XCTAssertNil(Z2TodayQuickRule.pick(names: names, dates: dates, isSummary: none, todayNames: [], isToday: false, now: now))
        XCTAssertNil(Z2TodayQuickRule.pick(names: ["Kuchen"], dates: [try ago(3)], isSummary: [false], todayNames: [], isToday: true,
                                           now: now), "einmal ist keine Gewohnheit")
    }

    /// Im Schutzfall schlägt „Heute“ nichts zu essen vor (G-14).
    func testQuickRowAsksTheProtectionRule() throws {
        let root = URL(fileURLWithPath: #filePath).deletingLastPathComponent().deletingLastPathComponent()
        let today = try String(contentsOf: root.appendingPathComponent("Sources/Views/NewTodayView.swift"), encoding: .utf8)
        XCTAssertTrue(today.contains("allowsSuggestion: Protection.allowsFoodSuggestions(plan: planStore.plan)"))
        let quick = try String(contentsOf: root.appendingPathComponent("Sources/Views/Z2TodayQuick.swift"), encoding: .utf8)
        XCTAssertTrue(quick.contains("guard allowsSuggestion else { return nil }"))
        let result = try String(contentsOf: root.appendingPathComponent("Sources/Views/MealResultView.swift"), encoding: .utf8)
        XCTAssertTrue(result.contains("showsNumbers ? resultPlate : nil"), "Anteil am Tag nur, wo Zahlen gezeigt werden")
    }

    // MARK: Bezahlseite

    func testPaywallIsBriefAndNamesTheLimitFirst() throws {
        let content = Recipe.paywall()
        XCTAssertTrue(content.calmBrief)
        let shown = content.benefits.prefix(3).map(\.text)
        XCTAssertEqual(shown, [T("pay5.b.estimates", PremiumGate.trialDailyCap, PremiumGate.dailyCap), T("pay5.b.menu"),
                               T("pay5.b.weekplan")])
        XCTAssertFalse(PaywallContent(headline: "x", benefits: []).calmBrief, "andere Apps unverändert")
    }
}
