import XCTest
import SwiftUI
import UIKit
import PhotoCore
@testable import GainPlate

/// GP-0373 (25.12.2026): der Teller als Bild der App, eintragen mit einem Tipp auf „Heute“, kurze Bezahlseite. Seit GP-0374
/// liegen echte Fotos als Stücke auf dem Teller; die gezeichneten Speisen sind weg.
@MainActor
final class Z2Gp0373TellerTests: XCTestCase {
    // MARK: Echte Fotos statt gezeichneter Speisen (GP-0374)

    /// Die App erfindet kein Essen: Jedes mitgelieferte Foto gehört zum Beispiel, hat eine Lizenzzeile und ist klein genug.
    func testDemoPhotosExistWithLicenceLines() throws {
        let folder = URL(fileURLWithPath: #filePath).deletingLastPathComponent().deletingLastPathComponent()
            .appendingPathComponent("Resources/DemoPhotos")
        let names = try FileManager.default.contentsOfDirectory(atPath: folder.path).filter { $0.hasSuffix(".jpg") }
        XCTAssertGreaterThanOrEqual(names.count, 8)
        let licences = try String(contentsOf: folder.appendingPathComponent("LIZENZEN.md"), encoding: .utf8)
        for name in names {
            XCTAssertTrue(licences.contains(name), "Lizenzzeile fehlt: \(name)")
            let data = try Data(contentsOf: folder.appendingPathComponent(name))
            XCTAssertLessThan(data.count, 400_000, name)
            XCTAssertNotNil(UIImage(data: data), name)
        }
        for dish in ScreenshotSupport.plateDishes.values where !dish.photo.isEmpty {
            XCTAssertTrue(names.contains(dish.photo + ".jpg"), dish.photo)
        }
        XCTAssertFalse(FileManager.default.fileExists(atPath: folder.deletingLastPathComponent().deletingLastPathComponent()
            .appendingPathComponent("Sources/Design/FoodArt.swift").path))
    }

    /// Ohne Foto zeigt die Zeile den Anfangsbuchstaben des Gerichts; ohne Namen bleibt der Teller leer.
    func testRowImageShowsTheInitialAndInventsNothing() {
        XCTAssertEqual(Z2FoodImage.initial("skyr mit Beeren"), "S")
        XCTAssertEqual(Z2FoodImage.initial("  Äpfel"), "Ä")
        XCTAssertEqual(Z2FoodImage.initial(""), "")
    }

    // MARK: Teller

    /// Das Stück reicht von der Mitte bis zum Rand und bleibt im Teller.
    func testPhotoPieceStaysOnThePlate() {
        let side: CGFloat = 272
        let full = CGRect(x: 0, y: 0, width: side, height: side)
        let path = Z2PlatePiece(start: 0.1, end: 0.35, inset: 1.3).path(in: full)
        XCTAssertTrue(full.insetBy(dx: -1, dy: -1).contains(path.boundingRect))
        for distance in [CGFloat(30), 80, 130] {
            XCTAssertTrue(path.contains(Z2PlateRing.point(turn: 0.225, distance: distance, middle: side / 2)), "\(distance)")
            XCTAssertFalse(path.contains(Z2PlateRing.point(turn: 0.7, distance: distance, middle: side / 2)), "\(distance)")
        }
        XCTAssertTrue(Z2PlatePiece(start: 0.2, end: 0.2).path(in: full).isEmpty)
    }

    func testExampleDayUsesTheAppsOwnPhotos() throws {
        let day = try XCTUnwrap(Z2PaywallHero.exampleDay())
        XCTAssertEqual(day.photos.count, Z2PaywallHero.meals.count, "jede Mahlzeit des Beispiels hat ihr Foto")
        XCTAssertNotNil(Z2PaywallHero.examplePhoto(), "das Foto, aus dem das Stück herausgezogen wird")
        XCTAssertEqual(day.plate.level, .inside)
        XCTAssertGreaterThanOrEqual(day.plate.eatenEnd, day.plate.bandStart ?? 1, "der Beispieltag endet im Zielbereich")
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
        XCTAssertTrue(content.calmTiles)
        XCTAssertEqual(content.subheadline, T("gp375.pay.sub", PremiumGate.trialDailyCap, PremiumGate.dailyCap))
        let shown = content.benefits.prefix(3).map(\.text)
        XCTAssertEqual(shown, [T("pay5.b.estimates", PremiumGate.trialDailyCap, PremiumGate.dailyCap), T("pay5.b.menu"),
                               T("pay5.b.weekplan")])
        XCTAssertFalse(PaywallContent(headline: "x", benefits: []).calmBrief, "andere Apps unverändert")
        XCTAssertFalse(PaywallContent(headline: "x", benefits: []).calmTiles)
    }
}
