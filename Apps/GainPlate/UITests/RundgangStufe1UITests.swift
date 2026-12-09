// GP-0278 (Messlatte A19, Technik-Rundgang Stufe 1, Auftrag Koordinator): automatischer Rundgang durch die neue Oberfläche
// in Stufe 1 (ohne `-surfaceStage2`): Heute, Plus-Blatt, Fortschritt, Profil; je hell, dunkel und größte Schrift. Geprüft:
// kein Absturz (App bleibt im Vordergrund), jeder Bildschirm erreichbar, Bedienhilfen-Prüfung ohne Mängel.
// Ergebnis als Zeile „QA-RUNDGANG …“; das Protokoll steht in `docs/rundgang-stufe1.md`. Eigenes Ziel, nicht in der CI-Prüfung.
import XCTest

@MainActor
final class RundgangStufe1UITests: XCTestCase {
    private enum Look: String, CaseIterable { case hell, dunkel, xxl }

    override func setUpWithError() throws {
        continueAfterFailure = true
    }

    override func tearDown() {
        XCUIDevice.shared.appearance = .light
        super.tearDown()
    }

    func testRundgang() throws {
        var lines: [String] = []
        var problems: [String] = []
        for look in Look.allCases {
            let app = XCUIApplication()
            app.launchArguments = [
                "-newSurface", "YES", "-seedDemo", "YES", "-shotStage", "2",
                "-AppleLanguages", "(de)", "-AppleLocale", "de_DE"
            ]
            if look == .xxl {
                app.launchArguments += ["-UIPreferredContentSizeCategoryName", "UICTContentSizeCategoryAccessibilityXXXL"]
            }
            XCUIDevice.shared.appearance = look == .dunkel ? .dark : .light
            app.launch()
            var reached: [String] = []

            for (name, step) in steps(app) {
                let ok = step()
                let alive = app.state == .runningForeground
                if !alive { problems.append("[\(look.rawValue)] Absturz bei „\(name)“") ; break }
                if ok { reached.append(name) } else { problems.append("[\(look.rawValue)] „\(name)“ nicht erreicht") }
                let shot = XCTAttachment(screenshot: app.screenshot())
                shot.name = "privat-rundgang-\(look.rawValue)-\(name)"
                shot.lifetime = .keepAlways
                add(shot)
                do {
                    try app.performAccessibilityAudit { issue in
                        problems.append("[\(look.rawValue)/\(name)] \(issue.compactDescription) – „\(String((issue.element?.label ?? "?").prefix(50)))“")
                        return true
                    }
                } catch {
                    problems.append("[\(look.rawValue)/\(name)] Prüfung nicht möglich: \(error)")
                }
            }
            lines.append("\(look.rawValue): \(reached.count) Bildschirme")
            app.terminate()
        }
        let line = "QA-RUNDGANG Stufe 1: " + lines.joined(separator: ", ") + " · \(problems.count) Mängel"
            + (problems.isEmpty ? "" : " · " + problems.joined(separator: " · "))
        QAProtokoll.melden(String(line.prefix(4000)))
        XCTAssertTrue(problems.isEmpty, String(line.prefix(3000)))
    }

    /// Schritte des Rundgangs; jeder liefert, ob der Bildschirm erreicht wurde.
    private func steps(_ app: XCUIApplication) -> [(String, () -> Bool)] {
        [
            ("heute", { app.buttons["Heute"].waitForExistence(timeout: 20) }),
            ("plus-blatt", {
                let middle = app.buttons.matching(NSPredicate(format: "label BEGINSWITH %@", "Essen fotografieren")).firstMatch
                guard middle.waitForExistence(timeout: 5) else { return false }
                middle.tap()
                return app.staticTexts["Eintragen"].waitForExistence(timeout: 10)
            }),
            ("fortschritt", {
                if app.buttons["Abbrechen"].exists { app.buttons["Abbrechen"].tap() } else { app.swipeDown(velocity: .fast) }
                let tab = app.buttons["Fortschritt"]
                guard tab.waitForExistence(timeout: 5) else { return false }
                tab.tap()
                return app.staticTexts.firstMatch.waitForExistence(timeout: 5)
            }),
            ("profil", {
                let tab = app.buttons["Profil"]
                guard tab.waitForExistence(timeout: 5) else { return false }
                tab.tap()
                return app.buttons.matching(NSPredicate(format: "label BEGINSWITH %@", "Meine Angaben")).firstMatch
                    .waitForExistence(timeout: 10)
            })
        ]
    }
}
