import XCTest
import PhotoCore
@testable import GainPlate

/// Paket P13 des Neuaufbaus: das schlanke Profil.
final class NewProfileTests: XCTestCase {
    private func strings(_ language: String) throws -> [String: String] {
        let url = try XCTUnwrap(Bundle.main.url(forResource: "Localizable", withExtension: "strings",
                                                subdirectory: nil, localization: language), language)
        return try XCTUnwrap(NSDictionary(contentsOf: url) as? [String: String], language)
    }

    func testRowOrder() {
        XCTAssertEqual(NewProfileRows.order, [.angaben, .goals, .reminders, .health, .settings, .subscription, .data, .help,
                                              .legal, .deleteAll])
        XCTAssertEqual(Set(NewProfileRows.order), Set(NewProfileRows.Row.allCases))
        XCTAssertEqual(NewProfileRows.rows(gate: .normal), NewProfileRows.order)
    }

    func testEveryRowHasGermanAndEnglishTexts() throws {
        let de = try strings("de")
        let en = try strings("en")
        var keys: [String] = ["np13.title", "np13.legal.privacy", "np13.legal.terms", "np13.legal.sources",
                              "np13.sub.get", "np13.sub.restore", "np13.sub.manage", "np13.sub.footer",
                              "np13.delete.confirmTitle", "np13.delete.confirm", "np13.delete.cancel", "np13.delete.message"]
        for row in NewProfileRows.Row.allCases { keys += [row.titleKey, row.purposeKey] }
        for key in keys {
            XCTAssertFalse((de[key] ?? "").isEmpty, "de fehlt: \(key)")
            XCTAssertFalse((en[key] ?? "").isEmpty, "en fehlt: \(key)")
        }
    }

    func testOldEntriesAreNotInTheList() {
        var shown: Set<SettingsPage> = []
        for row in NewProfileRows.Row.allCases { shown.formUnion(row.destination.settingsPages) }
        for page in NewProfileRows.hiddenOldPages {
            XCTAssertFalse(shown.contains(page), "\(page.rawValue) darf auf der neuen Oberfläche keine Zeile sein")
        }
    }

    /// Wie im alten Plan und in „App und Daten“: dieselbe Schutzprüfung je Seite.
    func testProtectionVisibilityMatchesOldRules() {
        let oldAreas: [(SettingsPage, SettingsIndex.Area)] = [
            (.profileName, .display), (.goalEditor, .myGoal), (.dailyTargets, .myGoal), (.reminders, .reminders),
            (.health, .connections), (.export, .data), (.backup, .data), (.helpCenter, .help)
        ]
        for gate in GateState.allCombinations {
            let audience = SettingsAudience(gate: gate)
            for (page, area) in oldAreas {
                let old: Bool = SettingsIndex.pages(in: area, for: audience).contains(page)
                XCTAssertEqual(NewProfileRows.pageShown(page, for: audience), old, "\(page.rawValue) \(gate)")
            }
            // Zeilen, die nur aus verfügbaren Seiten bestehen, fehlen im Schutzfall nicht; Hilfe ist immer da.
            XCTAssertTrue(NewProfileRows.Row.help.visibility(gate: gate))
            XCTAssertTrue(NewProfileRows.rows(gate: gate).contains(.deleteAll))
        }
    }

    func testProtectionPutsHelpFirst() {
        XCTAssertEqual(NewProfileRows.rows(gate: .protectionCase).first, .help)
        XCTAssertEqual(NewProfileRows.rows(gate: .normal).first, .angaben)
    }

    func testEveryDestinationMapsToAnExistingRoute() {
        for row in NewProfileRows.Row.allCases {
            XCTAssertFalse(row.destinationID.isEmpty)
            for page in row.destination.settingsPages {
                XCTAssertTrue(SettingsPage.allCases.contains(page))
                // Die Seite hat eine Bildschirm-ID aus dem Register und einen Bearbeitungsort im Routenvertrag.
                XCTAssertEqual(SettingsPage.page(for: page.screen) != nil, true, page.rawValue)
                XCTAssertTrue(FunctionRoute.all.contains { $0.editor == page }, "keine Route für \(page.rawValue)")
            }
        }
        // Eigene Ziele ohne Einstellungsseite: Abo (Teil von „App und Daten“) und Löschen.
        XCTAssertEqual(NewProfileRows.Row.subscription.destination, .subscription)
        XCTAssertEqual(NewProfileRows.Row.deleteAll.destination, .deleteAll)
        XCTAssertTrue(FunctionRoute.all.contains { $0.key == "subscription" })
        XCTAssertTrue(FunctionRoute.all.contains { $0.key == "deleteAll" })
    }

    func testDestinationIDsAreUnique() {
        let ids: [String] = NewProfileRows.Row.allCases.map { $0.destinationID }
        XCTAssertEqual(Set(ids).count, ids.count)
    }
}
