import XCTest
@testable import GainPlate

/// GP-0194: „Weitere Einstellungen“ unter Profil › Einstellungen (Stufe 2), damit keine Einstellung ohne Weg bleibt.
final class Z2Gp0194MoreSettingsTests: XCTestCase {

    func testOnlyStage2OfNewSurface() {
        let d = UserDefaults(suiteName: "z2gp0194-" + UUID().uuidString)!
        d.set(true, forKey: NewSurface.defaultsKey)
        d.set(true, forKey: SurfaceStyle.stage2DefaultsKey)
        XCTAssertTrue(Z2MoreSettings.isOn(defaults: d))
        d.set(false, forKey: SurfaceStyle.stage2DefaultsKey)
        XCTAssertFalse(Z2MoreSettings.isOn(defaults: d))
    }

    /// Jede Seite aus den Plan-Bereichen, die eine Person sehen darf, ist entweder direkt im Profil oder hier.
    func testEveryVisiblePlanPageHasAWay() {
        for audience in [SettingsAudience(), SettingsAudience(protection: true), SettingsAudience(fewNumbers: true)] {
            let listed = Set(Z2MoreSettings.groups(for: audience).flatMap(\.pages))
            for area in Z2MoreSettings.areas {
                for page in SettingsIndex.pages(in: area, for: audience) where page != .appData && page != .restore {
                    XCTAssertTrue(listed.contains(page) || Z2MoreSettings.directPages.contains(page),
                                  "\(page) ohne Weg in Stufe 2 (\(area))")
                }
            }
        }
    }

    func testNothingTwiceAndNothingAlreadyInProfile() {
        let pages = Z2MoreSettings.groups(for: SettingsAudience()).flatMap(\.pages)
        XCTAssertEqual(pages.count, Set(pages).count, "keine Seite doppelt")
        XCTAssertTrue(Set(pages).isDisjoint(with: Z2MoreSettings.directPages))
        XCTAssertFalse(pages.contains(.appData))
        XCTAssertFalse(Z2MoreSettings.groups(for: SettingsAudience()).contains { $0.pages.isEmpty })
    }

    /// Der Schutz bleibt: Was `SettingsIndex` im Schutzfall verbirgt, steht auch hier nicht.
    func testProtectionHidesWhatTheIndexHides() {
        let protected = SettingsAudience(protection: true)
        let shown = Set(Z2MoreSettings.groups(for: protected).flatMap(\.pages))
        let allowed = Set(Z2MoreSettings.areas.flatMap { SettingsIndex.pages(in: $0, for: protected) })
        XCTAssertTrue(shown.isSubset(of: allowed))
    }

    func testNoDiaryAreas() {
        XCTAssertFalse(Z2MoreSettings.areas.contains(.diaryDisplay))
        XCTAssertFalse(Z2MoreSettings.areas.contains(.diaryDay))
    }

    func testProfileShowsTheRowOnTheSettingsSubpage() throws {
        let source = try String(contentsOf: URL(fileURLWithPath: #filePath).deletingLastPathComponent().deletingLastPathComponent()
            .appendingPathComponent("Sources/Views/NewProfileView.swift"), encoding: .utf8)
        XCTAssertTrue(source.contains("if showsLanguage, Z2MoreSettings.isOn()"))
        XCTAssertTrue(source.contains("Z2MoreSettingsView()"))
    }
}
