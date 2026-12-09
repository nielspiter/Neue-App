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
    /// Begründete Ausnahmen (GP-0281, Absprache Koordinator 9.12.), eng gefasst.
    private var exceptions: [String] = []

    /// GP-0281: Zwei bewusste Grenzen der Schriftgröße, nur für genau diese Elemente und nur die Meldung „Dynamic Type font
    /// sizes are partially unsupported“:
    /// - Wochenleiste auf Heute (`NewTodayView.weekStrip`, `.dynamicTypeSize(...xxxLarge)`): sieben Kreise passen bei den
    ///   Bedienhilfen-Größen nicht nebeneinander; jeder Tag hat einen eigenen Vorlesetext. Elemente: Wochentag-Kürzel und
    ///   Tageszahlen.
    /// - Fester Fuß der Ergebnis-Seite mit „Ins Tagebuch eintragen“ (`MealResultView`, `.dynamicTypeSize(...xxxLarge)`), damit
    ///   er den Inhalt nicht verdeckt.
    /// Gilt nur, solange dasselbe Element auf demselben Bildschirm weder abgeschnitten ist noch eine zu kleine Tippfläche hat.
    nonisolated static func isAcceptedLimit(description: String, label: String) -> Bool {
        guard description.localizedCaseInsensitiveContains("Dynamic Type font sizes are partially unsupported") else { return false }
        let weekday: Set<String> = ["Mo", "Di", "Mi", "Do", "Fr", "Sa", "So", "M", "D", "F", "S"]
        if weekday.contains(label) { return true }
        if let day = Int(label), (1...31).contains(day) { return true }
        return label == "Ins Tagebuch eintragen"
    }

    /// Startet die App je Aussehen, führt `prepare` aus und prüft den sichtbaren Bildschirm.
    private func audit(_ screen: String, extra: [String], prepare: (XCUIApplication) -> Void) throws {
        findings = []
        hints = []
        exceptions = []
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
        let summary = "QA-AUDIT \(screen): \(findings.count) Mängel, \(hints.count) Hinweise, \(exceptions.count) begründete Ausnahmen"
            + (findings.isEmpty ? "" : " · " + findings.joined(separator: " · "))
            + Self.coveredNote(hints)
        QAProtokoll.melden(summary)
        let note = XCTAttachment(string: summary)
        note.name = "privat-audit-\(screen)"
        note.lifetime = .keepAlways
        add(note)
        XCTAssertTrue(findings.isEmpty, String(summary.prefix(3000)))
    }

    /// Hinweis Wiederwert (Lauf 48269663713): Kontrast „failed“ auch bei rechnerisch ≥ 4,5:1, vermutlich gemessen während
    /// einer Einblend-Animation. Darum erst prüfen, wenn die Seite steht: mindestens 2 s warten, dann bis zwei Bildschirmfotos
    /// im Abstand von 0,5 s gleich sind (höchstens 6 Versuche).
    private func settle(_ app: XCUIApplication) {
        pause(2)
        var last = app.screenshot().pngRepresentation
        for _ in 0..<6 {
            pause(0.5)
            let now = app.screenshot().pngRepresentation
            if now == last { return }
            last = now
        }
    }

    /// Verdeckte Kontrast-Meldungen sichtbar halten (nur Hinweis, nicht verschwiegen).
    static func coveredNote(_ hints: [String]) -> String {
        let covered = hints.filter { $0.hasSuffix("[verdeckt]") }
        return covered.isEmpty ? "" : " ‖ verdeckt (Hinweis): " + covered.joined(separator: " · ")
    }

    private func pause(_ seconds: TimeInterval) {
        _ = XCTWaiter.wait(for: [XCTestExpectation(description: "Seite steht")], timeout: seconds)
    }

    /// Prüft den aktuellen Bildschirm und sammelt die Mängel, statt beim ersten abzubrechen.
    private func runAudit(_ app: XCUIApplication, name: String) {
        settle(app)
        let shot = XCTAttachment(screenshot: app.screenshot())
        shot.name = "privat-audit-\(name)"
        shot.lifetime = .keepAlways
        add(shot)
        var raw: [(description: String, label: String, line: String, covered: Bool)] = []
        do {
            try app.performAccessibilityAudit { issue in
                let label = issue.element?.label ?? "?"
                let kind = issue.element.map { "\($0.elementType.rawValue)" } ?? "-"
                // GP-0286: Kontrast wird aus dem Bild gemessen. Liegt das Element unter einer festen Leiste (nicht antippbar),
                // misst die Prüfung die Leiste mit (Lauf 48289456924: „Nein/Viel“ verschwanden, als sich die Karte verschob).
                let covered = issue.compactDescription.localizedCaseInsensitiveContains("contrast")
                    && issue.element.map { $0.hasValidFrame && !$0.isHittable } == true
                let line = "[\(name)] \(issue.compactDescription) – „\(String(label.prefix(60)))“ (Typ \(kind))"
                    + (covered ? " [verdeckt]" : "")
                raw.append((issue.compactDescription, label, line, covered))
                return true
            }
        } catch {
            findings.append("[\(name)] Prüfung nicht möglich: \(error)")
        }
        // Ausnahme nur, wenn dasselbe Element hier nicht abgeschnitten ist und keine zu kleine Tippfläche hat.
        let blocked: Set<String> = Set(raw.filter {
            $0.description.localizedCaseInsensitiveContains("clipped") || $0.description.localizedCaseInsensitiveContains("Hit area")
        }.map(\.label))
        for item in raw {
            if item.description.localizedCaseInsensitiveContains("nearly passed") || item.covered {
                hints.append(item.line)
            } else if Self.isAcceptedLimit(description: item.description, label: item.label), !blocked.contains(item.label) {
                exceptions.append(item.line)
            } else {
                findings.append(item.line)
            }
        }
    }
}
