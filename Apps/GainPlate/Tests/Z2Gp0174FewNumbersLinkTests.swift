import XCTest
@testable import GainPlate

/// GP-0174: zahlenarme Ansicht (E-31) im Profil der Stufe 2 erreichbar. Zugang nur über `SurfaceStyle.isStage2` (D237).
final class Z2Gp0174FewNumbersLinkTests: XCTestCase {
    private func defaults(stage2: Bool, newSurface: Bool = true) -> UserDefaults {
        let d = UserDefaults(suiteName: "z2gp0174-" + UUID().uuidString)!
        d.set(newSurface, forKey: NewSurface.defaultsKey)
        d.set(stage2, forKey: SurfaceStyle.stage2DefaultsKey)
        return d
    }

    func testOnlyStage2OfNewSurface() {
        XCTAssertTrue(Z2FewNumbersLink.isOn(defaults: defaults(stage2: true)))
        XCTAssertFalse(Z2FewNumbersLink.isOn(defaults: defaults(stage2: false)))
        XCTAssertFalse(Z2FewNumbersLink.isOn(defaults: defaults(stage2: true, newSurface: false)))
    }

    func testOpensTheFewNumbersPageWhichWasNotDeliberatelyHidden() {
        XCTAssertEqual(Z2FewNumbersLink.page, .fewNumbers)
        XCTAssertFalse(NewProfileRows.hiddenOldPages.contains(.fewNumbers))
        // Die Funktion E-31 gehört zu dieser Seite.
        XCTAssertTrue(FunctionRoute.all.contains { $0.id == "E-31" && $0.editor == .fewNumbers })
    }

    func testRowHasTitlePurposeAndSymbolInBothLanguages() throws {
        XCTAssertFalse(SettingsPage.fewNumbers.title.hasPrefix("prot4."))
        XCTAssertFalse(SettingsPage.fewNumbers.purpose.hasPrefix("prot4."))
        XCTAssertFalse(SettingsPage.fewNumbers.symbol.isEmpty)
        for lang in ["de", "en"] {
            let bundle = Bundle(for: PlanStore.self)
            let path = try XCTUnwrap(bundle.path(forResource: lang, ofType: "lproj"))
            let table = try XCTUnwrap(Bundle(path: path))
            for key in ["prot4.page.fewNumbers", "prot4.page.fewNumbers.d", "prot4.zahl.toggle", "prot4.zahl.fixed"] {
                XCTAssertNotEqual(table.localizedString(forKey: key, value: "__fehlt__", table: nil), "__fehlt__", "\(key) \(lang)")
            }
        }
    }
}
