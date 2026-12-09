// GP-0275 (Bewertung 9.12., U-3; Auftrag Koordinator): Apples Bedienhilfen-Prüfung (`performAccessibilityAudit`, iOS 17) auf
// den Hauptbildschirmen der neuen Oberfläche, Stufe 2: Heute mit fertiger Foto-Karte, Ergebnis-Seite, Zustimmung und Kamera,
// Bezahlseite; je hell, dunkel und größte Schrift. Gefundene Mängel stehen als Zeile „QA-AUDIT …“ in der Meldung.
// Eigenes Ziel `GainPlateUITests` mit eigenem Schema: läuft nicht in der normalen CI-Prüfung, nur auf Nachweis-Zweigen.
import XCTest

@MainActor
final class BedienhilfenAuditUITests: XCTestCase {
    private enum Look: String, CaseIterable { case hell, dunkel, xxl }

    private let base = [
        "-newSurface", "YES", "-surfaceStage2", "YES", "-seedDemo", "YES", "-shotStage", "2",
        "-AppleLanguages", "(de)", "-AppleLocale", "de_DE"
    ]

    override func setUpWithError() throws {
        continueAfterFailure = true
    }

    override func tearDown() {
        XCUIDevice.shared.appearance = .light
        super.tearDown()
    }

    func testHeuteMitFotoKarte() throws {
        try audit("heute-karte", extra: ["-shotPending", "YES"]) { app in
            _ = app.buttons["Essen fotografieren"].waitForExistence(timeout: 20)
        }
    }

    func testErgebnisSeite() throws {
        try audit("ergebnis", extra: ["-shotScan", "YES"]) { app in
            _ = app.buttons.matching(NSPredicate(format: "label BEGINSWITH %@", "Ins Tagebuch eintragen")).firstMatch
                .waitForExistence(timeout: 30)
        }
    }

    func testZustimmungUndKamera() throws {
        try audit("kamera", extra: ["-qaShutter", "YES", "-core.devUnlock", "YES", "-ns.photoIntroSeen", "YES"]) { app in
            let middle = app.buttons["Essen fotografieren"]
            guard middle.waitForExistence(timeout: 20) else { return }
            middle.tap()
            // Zuerst die einmalige Zustimmung prüfen, dann weiter zur Kamera.
            let agree = app.buttons.matching(NSPredicate(format: "label BEGINSWITH %@", "Passt, Teller fotografieren")).firstMatch
            if agree.waitForExistence(timeout: 10) {
                self.runAudit(app, name: "zustimmung")
                agree.tap()
            }
            _ = app.buttons["Foto aufnehmen"].waitForExistence(timeout: 20)
        }
    }

    func testBezahlseite() throws {
        try audit("bezahlseite", extra: ["-showPaywall", "YES"]) { app in
            _ = app.buttons.firstMatch.waitForExistence(timeout: 20)
            _ = app.staticTexts.firstMatch.waitForExistence(timeout: 5)
        }
    }

    // MARK: Hilfen

    private var findings: [String] = []
    /// „Contrast nearly passed“: nur Hinweis, kein Fehler (Absprache Koordinator 9.12.).
    private var hints: [String] = []

    /// Startet die App je Aussehen, führt `prepare` aus und prüft den sichtbaren Bildschirm.
    private func audit(_ screen: String, extra: [String], prepare: (XCUIApplication) -> Void) throws {
        findings = []
        hints = []
        for look in Look.allCases {
            let app = XCUIApplication()
            app.launchArguments = base + extra
            if look == .xxl {
                app.launchArguments += ["-UIPreferredContentSizeCategoryName", "UICTContentSizeCategoryAccessibilityXXXL"]
            }
            XCUIDevice.shared.appearance = look == .dunkel ? .dark : .light
            app.launch()
            XCTAssertTrue(app.wait(for: .runningForeground, timeout: 30))
            prepare(app)
            runAudit(app, name: "\(screen)-\(look.rawValue)")
            app.terminate()
        }
        let summary = "QA-AUDIT \(screen): \(findings.count) Mängel, \(hints.count) Hinweise"
            + (findings.isEmpty ? "" : " · " + findings.joined(separator: " · "))
        QAProtokoll.melden(summary)
        let note = XCTAttachment(string: summary)
        note.name = "privat-audit-\(screen)"
        note.lifetime = .keepAlways
        add(note)
        XCTAssertTrue(findings.isEmpty, String(summary.prefix(3000)))
    }

    /// Prüft den aktuellen Bildschirm und sammelt die Mängel, statt beim ersten abzubrechen.
    private func runAudit(_ app: XCUIApplication, name: String) {
        let shot = XCTAttachment(screenshot: app.screenshot())
        shot.name = "privat-audit-\(name)"
        shot.lifetime = .keepAlways
        add(shot)
        do {
            try app.performAccessibilityAudit { issue in
                let label = issue.element?.label ?? "?"
                let kind = issue.element.map { "\($0.elementType.rawValue)" } ?? "-"
                let line = "[\(name)] \(issue.compactDescription) – „\(String(label.prefix(60)))“ (Typ \(kind))"
                if issue.compactDescription.localizedCaseInsensitiveContains("nearly passed") {
                    self.hints.append(line)
                } else {
                    self.findings.append(line)
                }
                return true
            }
        } catch {
            findings.append("[\(name)] Prüfung nicht möglich: \(error)")
        }
    }
}
