import XCTest
import SwiftUI
import UIKit
import SwiftData
import PhotoCore
@testable import GainPlate

/// GP-0372 (24.12.2026): eine Zahl „seit dem Start“, ehrliche Antwort beim Wiederherstellen, Kern-Texte sofort in der gewählten
/// Sprache, lesbare Knöpfe im Dunkeln und der Teller auf der Bezahlseite.
@MainActor
final class Z2Gp0372FeinschliffTests: XCTestCase {
    private var root: URL { URL(fileURLWithPath: #filePath).deletingLastPathComponent().deletingLastPathComponent() }

    private func table(_ language: String) throws -> [String: String] {
        let file: URL = root.appendingPathComponent("Resources/\(language).lproj/Localizable.strings")
        return try String(contentsOf: file, encoding: .utf8).propertyListFromStringsFileFormat()
    }

    // MARK: Fortschritt

    func testChangeSinceStartIsCurrentMinusPlanStart() throws {
        let day: TimeInterval = 86_400
        let weights: [WeightEntry] = [WeightEntry(date: .now.addingTimeInterval(-20 * day), kg: 60),
                                      WeightEntry(date: .now.addingTimeInterval(-10 * day), kg: 60.9),
                                      WeightEntry(date: .now.addingTimeInterval(-60), kg: 61.8)]
        let data = NewProgressSummary.make(plan: nil, weights: weights, meals: [],
                                           gate: GateState(status: CareStatus.current(plan: nil), fewNumbersChosen: false))
        let current: Double = try XCTUnwrap(data.currentKg)
        let change: Double = try XCTUnwrap(data.changeSinceStart(startKg: 60))
        XCTAssertEqual(change, current - 60, accuracy: 0.051, "dieselbe Rechnung wie im Messstreifen")
        XCTAssertEqual(data.changeSinceStart(startKg: nil), data.change(days: nil), "ohne Plan der Verlauf")
    }

    // MARK: Käufe wiederherstellen

    func testRestoreNoteOnlySaysNoneWhenAppleAnswered() throws {
        XCTAssertEqual(Z2RestoreNote.key(.restored), "own4.restore.purchases.ok")
        XCTAssertEqual(Z2RestoreNote.key(.notFound), "own4.restore.purchases.none")
        XCTAssertEqual(Z2RestoreNote.key(.unreachable), "gp372.restore.unreachable")
        XCTAssertNil(Z2RestoreNote.key(.cancelled), "selbst abgebrochen: kein Urteil")
        for language in AppLanguage.supported {
            let texts = try table(language)
            XCTAssertFalse((texts["gp372.restore.unreachable"] ?? "").isEmpty, language)
            XCTAssertEqual((texts["gp372.pay.perMonth"] ?? "").components(separatedBy: "%@").count, 2, language)
        }
    }

    // MARK: Farben des Kerns

    func testCoreButtonsAreReadableInTheDark() {
        XCTAssertGreaterThanOrEqual(Theme.contrast(Recipe.theme.accent, Recipe.theme.onAccent, style: .light), 4.5)
        XCTAssertGreaterThanOrEqual(Theme.contrast(Recipe.theme.accent, Recipe.theme.onAccent, style: .dark), 4.5)
        let chalk = SurfaceStyle.stage2Chalk
        XCTAssertGreaterThanOrEqual(Theme.contrast(chalk.primaryButtonFill.color, chalk.primaryButtonText.color, style: .dark), 4.5)
    }

    // MARK: Bezahlseite

    func testPaywallShowsThePlateAndTheMonthlyPrice() throws {
        let plate = try XCTUnwrap(Z2PaywallHero.examplePlate())
        // GP-0376: vier Mahlzeiten mit 760, 500, 1.140 und 600 kcal, zusammen genau das Ende des Zielbereichs.
        XCTAssertEqual(plate.segments.count, 4)
        XCTAssertEqual(plate.level, .inside, "der Beispieltag endet im Zielbereich")
        XCTAssertNotNil(plate.bandStart)
        XCTAssertNotNil(Z2PaywallHero.examplePhoto(), "Beispielbild liegt in der App")
        let content = Recipe.paywall()
        XCTAssertTrue(try XCTUnwrap(content.monthlyPriceFormat).contains("%@"))
        // GP-0376: Die wahren Grenzen für Test und Abo stehen beim Gratis-Satz.
        let sub = try XCTUnwrap(content.freeNote)
        XCTAssertTrue(sub.contains("\(PremiumGate.trialDailyCap)") && sub.contains("\(PremiumGate.dailyCap)"), sub)
        XCTAssertEqual(content.subheadline, T("gp376.pay.sub"))
    }
}
