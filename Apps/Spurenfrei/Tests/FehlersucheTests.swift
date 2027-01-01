import Foundation
import PhotoCore
import SwiftData
import XCTest
@testable import Spurenfrei

/// Fehlersuche: Wiederherstellen, Decknamen nachschlagen, E 1105, Speisekarte, verschobene Erinnerung.
@MainActor
final class FehlersucheTests: XCTestCase {
    /// Ohne Netz ist offen, ob es ein Abo gibt: Dann steht nie „kein Abo“ da, und nach „Abbrechen“ gar nichts.
    func testRestoreOfflineClaimsNothing() {
        let open = RestoreNote.failed(.unreachable)
        XCTAssertNotNil(open)
        XCTAssertNotEqual(open?.title, CoreText.current("paywall.restore.none.title"))
        XCTAssertNotEqual(open?.text, CoreText.current("paywall.restore.none.message"))
        XCTAssertNotEqual(open?.text, "paywall.restore.unreachable", "Text fehlt")
        XCTAssertEqual(RestoreNote.failed(.notFound)?.text, CoreText.current("paywall.restore.none.message"))
        XCTAssertNil(RestoreNote.failed(.cancelled))
        XCTAssertNil(RestoreNote.failed(.restored))
    }

    /// Nachschlagen findet auch Zusammensetzungen, fremde und „mögliche“ Namen; sonst läse sich die leere Liste wie „unbedenklich“.
    func testLookupFindsWhatTheScanFinds() {
        XCTAssertTrue(AliasLookupView.finds(.gluten, search: "Weizenmehl"))
        XCTAssertTrue(AliasLookupView.finds(.milk, search: "Süßmolkenpulver"))
        XCTAssertTrue(AliasLookupView.finds(.nuts, search: "noisette"))
        XCTAssertTrue(AliasLookupView.finds(.soy, search: "Lecithin"))
        XCTAssertTrue(AliasLookupView.finds(.soy, search: "E 322"))
        XCTAssertTrue(AliasLookupView.finds(.sulphites, search: "E 220"))
        XCTAssertTrue(AliasLookupView.finds(.milk, search: "molk"), "Wortanfang beim Tippen")
        XCTAssertFalse(AliasLookupView.finds(.milk, search: "Weizenmehl"))
        XCTAssertTrue(Allergen.allCases.allSatisfy { AliasLookupView.finds($0, search: "") })
        XCTAssertNotEqual(T("lookup.none"), "lookup.none")
    }

    /// E 1105 ist Lysozym aus Hühnerei; auch „E 322i“ wird als E 322 gelesen.
    func testEggAdditiveIsFound() {
        XCTAssertEqual(Detector.find(.eggs, in: "Konservierungsstoff E 1105")?.sure, true)
        XCTAssertEqual(Detector.find(.eggs, in: "E1105")?.sure, true)
        XCTAssertNotNil(Detector.find(.soy, in: "Emulgator E 322i"))
        XCTAssertNil(Detector.find(.eggs, in: "modifizierte Stärke E 1442"))
    }

    /// „Meeresfrüchte“ und „Pesto“ stehen nicht unter „Nichts erkannt“, wenn die KI kein Allergen nennt.
    func testMenuCountsOpenWords() {
        let risotto = MenuDish(name: "Risotto mit Meeresfrüchten", allergens: [], note: "")
        XCTAssertFalse(AllergenCheck.personalHits(risotto, profile: AllergyProfile(allergens: [.crustaceans])).isEmpty)
        let pasta = MenuDish(name: "Pasta al Pesto", allergens: [], note: "")
        XCTAssertFalse(AllergenCheck.personalHits(pasta, profile: AllergyProfile(allergens: [.nuts])).isEmpty)
        XCTAssertTrue(AllergenCheck.personalHits(pasta, profile: AllergyProfile(allergens: [.fish])).isEmpty)
    }

    /// Eine nach hinten verschobene Erinnerung bleibt geplant, auch wenn der frühere Termin inzwischen vorbei ist.
    func testMovedReminderStaysPlanned() throws {
        let container = try ModelContainer(for: Check.self, configurations: ModelConfiguration(isStoredInMemoryOnly: true))
        let now = Date.now
        func check(_ ingredients: [String], daysAgo: Int) -> Check {
            let analysis = AllergenAnalysis(isFood: true, kind: .label, product: ProductInfo(name: "Müsli", brand: "Hofgold"),
                                            listReadable: .full, labelLanguage: "de",
                                            ingredients: ingredients.map { Ingredient(text: $0, translation: "") }, findings: [],
                                            tracesOriginal: "", tracesStatement: "", dishes: [], note: "", tip: "")
            let check = Check(analysis: analysis, photo: nil)
            container.mainContext.insert(check)
            check.date = now.addingTimeInterval(Double(-daysAgo) * 86_400)
            return check
        }
        let old = check(["Haferflocken", "Zucker", "Rosinen", "Salz"], daysAgo: 80)
        let new = check(["Weizenflakes", "Haselnüsse", "Kakaopulver", "Palmfett"], daysAgo: 0)
        let all: [Check] = [old, new]
        let key = RecheckReminder.announceKey(for: old)
        let first = RecheckReminder.plans(for: [old], now: now)
        var stored = RecheckReminder.updatedAnnounced([:], plans: first, checks: [old])
        let early = try XCTUnwrap(stored[key])
        // Dieselbe Ware neu geprüft: Der Termin rückt nach hinten und wird so gemerkt.
        let moved = RecheckReminder.plans(for: all, now: now, announced: stored)
        stored = RecheckReminder.updatedAnnounced(stored, plans: moved, checks: all)
        XCTAssertGreaterThan(try XCTUnwrap(stored[key]), early)
        // Nach dem früheren Termin geöffnet: weiter geplant.
        let later = early.addingTimeInterval(86_400)
        XCTAssertTrue(RecheckReminder.plans(for: all, now: later, announced: stored).contains { $0.keys.contains(key) })
    }
}
