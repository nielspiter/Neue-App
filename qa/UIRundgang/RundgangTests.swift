// Automatischer Rundgang durch eine App (nur für die Qualitätsprüfung in der CI).
// Wird von scripts/qa_run.sh als eigenes UI-Test-Ziel in jede App eingehängt; die Apps selbst
// enthalten diesen Code nicht. Ergebnisse: Befunde als JSON-Zeilen und Bildschirmfotos im Ordner QA_OUT.
import XCTest
import StoreKitTest

@MainActor
final class RundgangTests: XCTestCase {

    // MARK: Tests

    /// Fragebogen vom ersten Bildschirm bis zum Ende durchgehen.
    func test1Fragebogen() throws {
        let launchStart = Date()
        let app = launch(["-shotStage", "0"], settle: false)
        // Kennzahl Startzeit: vom Startbefehl bis ein bedienbares Element sichtbar ist.
        _ = app.buttons.firstMatch.waitForExistence(timeout: 20)
        metric("startzeit_s", Date().timeIntervalSince(launchStart))
        sleep(1)
        let flowStart = Date()
        var taps = 0
        var reachedHome = false
        var unchanged = 0
        var last = ""
        for step in 0..<35 {
            guard ensureRunning(app, test: "fragebogen", step: step) else { return }
            if !reachedHome, isHome(app) {
                // Kennzahlen: Tipps und Zeit vom ersten Öffnen bis zum Hauptbereich (Fragebogen fertig).
                reachedHome = true
                metric("tipps_bis_hauptbereich", Double(taps))
                metric("zeit_bis_hauptbereich_s", Date().timeIntervalSince(flowStart))
            }
            let screen = observe(app, test: "fragebogen", auditLimit: 10)
            unchanged = (screen == last) ? unchanged + 1 : 0
            last = screen
            if unchanged >= 4 { break }
            let buttons = candidates(app)
            if reachedHome { break }
            if let next = buttons.first(where: { isContinue($0.label) && $0.enabled }) {
                tap(app, next)
            } else if let option = buttons.first(where: { $0.enabled && !isBack($0.label) && !isDangerous($0.label) }) {
                tap(app, option)
            } else {
                break
            }
            taps += 1
        }
        if !reachedHome {
            record(test: "fragebogen", kind: "ablauf", severity: "mittel",
                   detail: "Roboter hat den Hauptbereich nach \(taps) Tipps nicht erreicht (Fragebogen endet nicht eindeutig).")
        }
        _ = ensureRunning(app, test: "fragebogen", step: 99)
    }

    /// Hauptbereich mit Beispieldaten: alle erreichbaren Knöpfe nach und nach antippen.
    func test2Erkunden() throws {
        var app = launch(["-shotStage", "2", "-seedDemo", "YES"])
        var tapped: [String: Int] = [:]
        var idle = 0
        for step in 0..<90 {
            if !ensureRunning(app, test: "erkunden", step: step) {
                // Nach einem Absturz neu starten und weiter suchen.
                app = launch(["-shotStage", "2", "-seedDemo", "YES"])
            }
            let screen = observe(app, test: "erkunden", auditLimit: 25)
            let options = candidates(app).filter { $0.enabled && !isDangerous($0.label) }
            let fresh = options.filter { tapped["\(screen)|\($0.key)", default: 0] == 0 }
            if let pick = fresh.first {
                tapped["\(screen)|\(pick.key)", default: 0] += 1
                path.append(pick.label.isEmpty ? pick.key : pick.label)
                tap(app, pick)
                idle = 0
            } else {
                idle += 1
                if idle > 6 { break }
                goBack(app)
            }
        }
        _ = ensureRunning(app, test: "erkunden", step: 999)
    }

    /// Größte Schrift: Texte dürfen nicht abgeschnitten sein.
    func test3GrosseSchrift() throws {
        let app = launch(["-shotStage", "2", "-seedDemo", "YES",
                          "-UIPreferredContentSizeCategoryName", "UICTContentSizeCategoryAccessibilityXL"])
        visitBottomBar(app, test: "grosse-schrift", audit: [.dynamicType, .textClipped])
    }

    /// Englische Fassung: Fragebogen-Start und alle Bereiche, auf Reste deutscher Texte achten.
    func test4Englisch() throws {
        let start = launch(["-shotStage", "0", "-AppleLanguages", "(en)", "-AppleLocale", "en_US"])
        _ = observe(start, test: "englisch", auditLimit: 0, english: true)
        start.terminate()
        let app = launch(["-shotStage", "2", "-seedDemo", "YES", "-AppleLanguages", "(en)", "-AppleLocale", "en_US"])
        visitBottomBar(app, test: "englisch", audit: [], english: true)
    }

    /// Bezahlseite: Preis, Wiederherstellen, Bedingungen und Datenschutz müssen sichtbar sein (Apple-Regel 3.1.2).
    func test5Bezahlseite() throws {
        for english in [false, true] {
            var args = ["-shotStage", "2", "-seedDemo", "YES", "-showPaywall", "YES"]
            if english { args += ["-AppleLanguages", "(en)", "-AppleLocale", "en_US"] }
            let app = launch(args)
            sleep(2)
            let test = english ? "bezahlseite-en" : "bezahlseite"
            _ = observe(app, test: test, auditLimit: 1, english: english)
            let texts = allTexts(app).joined(separator: " | ")
            let needed = english ? ["Restore", "Terms", "Privacy"] : ["Wiederherstellen", "Nutzungsbedingungen", "Datenschutz"]
            for word in needed where !texts.localizedCaseInsensitiveContains(word) {
                record(test: test, kind: "bezahlseite", severity: "hoch",
                       detail: "\u{201E}\(word)\u{201C} ist auf der Bezahlseite nicht zu sehen (ggf. erst nach Scrollen).")
            }
            let hasPrice = texts.range(of: #"\d+[.,]\d{2}\s?(€|\$|EUR|USD)|(€|\$)\s?\d+[.,]\d{2}"#, options: .regularExpression) != nil
            if !hasPrice {
                record(test: test, kind: "bezahlseite", severity: "hoch",
                       detail: "Kein Preis sichtbar, obwohl Test-Abos geladen sind (Apple-Regel 3.1.2: Preis und Zeitraum müssen klar sein).")
            }
            app.terminate()
        }
    }

    // MARK: Ablauf-Helfer

    private var path: [String] = []
    /// Simulierter App Store mit den Test-Abos aus qa.storekit (von scripts/qa_storekit.py erzeugt).
    private var storeSession: SKTestSession?
    private var seenScreens: Set<String> = []
    private var audits = 0
    private var shotCounter = 0

    private func launch(_ arguments: [String], settle: Bool = true) -> XCUIApplication {
        if storeSession == nil, let session = try? SKTestSession(configurationFileNamed: "qa") {
            session.disableDialogs = true
            session.clearTransactions()
            storeSession = session
        }
        let app = XCUIApplication()
        // Standard: deutsche Fassung (Hauptmarkt), außer der Test verlangt ausdrücklich eine andere Sprache.
        let language = arguments.contains("-AppleLanguages") ? [] : ["-AppleLanguages", "(de)", "-AppleLocale", "de_DE"]
        app.launchArguments = arguments + language
        app.launch()
        path = []
        _ = app.wait(for: .runningForeground, timeout: 15)
        if settle { sleep(2) }
        return app
    }

    /// `false`, wenn die App abgestürzt ist (Befund wird geschrieben). Holt sie zurück, falls ein Link sie verlassen hat.
    private func ensureRunning(_ app: XCUIApplication, test: String, step: Int) -> Bool {
        dismissSystemAlerts()
        switch app.state {
        case .runningForeground:
            return true
        case .notRunning, .unknown:
            record(test: test, kind: "absturz", severity: "hoch",
                   detail: "App beendet sich nach Schritt \(step). Weg: " + path.suffix(8).joined(separator: " → "))
            XCTFail("Absturz in \(test) nach Schritt \(step): \(path.suffix(8).joined(separator: " → "))")
            return false
        default:
            // Z. B. Safari wurde geöffnet: zurück in die App.
            app.activate()
            _ = app.wait(for: .runningForeground, timeout: 5)
            return app.state == .runningForeground
        }
    }

    private func dismissSystemAlerts() {
        let springboard = XCUIApplication(bundleIdentifier: "com.apple.springboard")
        let alert = springboard.alerts.firstMatch
        guard alert.exists else { return }
        for title in ["Allow", "Erlauben", "OK", "Allow While Using App", "Beim Verwenden der App erlauben", "Don’t Allow", "Nicht erlauben"] {
            let button = alert.buttons[title]
            if button.exists { button.tap(); return }
        }
        alert.buttons.firstMatch.tap()
    }

    /// Bildschirm erfassen: Foto bei neuem Bildschirm, Barrierefreiheit prüfen, Texte prüfen. Gibt eine Kennung zurück.
    @discardableResult
    private func observe(_ app: XCUIApplication, test: String, auditLimit: Int, english: Bool = false) -> String {
        let texts = allTexts(app)
        let id = fingerprint(texts)
        let key = "\(test)|\(id)"
        guard !seenScreens.contains(key) else { return id }
        seenScreens.insert(key)
        shotCounter += 1
        let name = String(format: "%@-%02d", test, shotCounter)
        saveScreenshot(name: name)
        checkTexts(texts, test: test, screen: name, english: english)
        if audits < 40, seenScreens.filter({ $0.hasPrefix(test + "|") }).count <= auditLimit {
            audits += 1
            audit(app, test: test, screen: name, types: .all)
        }
        return id
    }

    private func visitBottomBar(_ app: XCUIApplication, test: String, audit types: XCUIAccessibilityAuditType, english: Bool = false) {
        let screenHeight = app.frame.height
        let bar = candidates(app).filter { $0.frame.minY > screenHeight * 0.80 && $0.enabled }
        let first = observe(app, test: test, auditLimit: 0, english: english)
        _ = first
        if !types.isEmpty { audit(app, test: test, screen: "\(test)-start", types: types) }
        for item in bar.prefix(6) {
            tap(app, item)
            guard ensureRunning(app, test: test, step: 0) else { return }
            if item.label.lowercased().contains("scan") || item.label.lowercased().contains("kamera") || item.label.lowercased().contains("camera") {
                // Kamera-Knopf: nur ansehen, dann schließen.
                _ = observe(app, test: test, auditLimit: 0, english: english)
                goBack(app)
                continue
            }
            let name = observe(app, test: test, auditLimit: 0, english: english)
            if !types.isEmpty { audit(app, test: test, screen: "\(test)-\(name.prefix(12))", types: types) }
        }
    }

    // MARK: Elemente

    private struct Candidate {
        let key: String
        let label: String
        let frame: CGRect
        let enabled: Bool
    }

    private func candidates(_ app: XCUIApplication) -> [Candidate] {
        guard let root = try? app.snapshot() else { return [] }
        let bounds = app.frame
        var result: [Candidate] = []
        func walk(_ node: XCUIElementSnapshot) {
            let types: [XCUIElement.ElementType] = [.button, .cell, .switch, .segmentedControl, .link, .menuItem]
            if types.contains(node.elementType) {
                let f = node.frame
                if f.width > 4, f.height > 4, bounds.contains(CGPoint(x: f.midX, y: f.midY)) {
                    let label = node.label.isEmpty ? node.identifier : node.label
                    result.append(Candidate(key: "\(node.elementType.rawValue):\(label):\(Int(f.midX / 20)):\(Int(f.midY / 20))",
                                            label: label, frame: f, enabled: node.isEnabled))
                }
            }
            node.children.forEach(walk)
        }
        walk(root)
        return result
    }

    private func allTexts(_ app: XCUIApplication) -> [String] {
        guard let root = try? app.snapshot() else { return [] }
        var texts: [String] = []
        func walk(_ node: XCUIElementSnapshot) {
            if [.staticText, .button, .textView, .textField].contains(node.elementType) {
                if !node.label.isEmpty { texts.append(node.label) }
            }
            node.children.forEach(walk)
        }
        walk(root)
        return texts
    }

    private func fingerprint(_ texts: [String]) -> String {
        let core = texts.filter { $0.count > 2 && $0.rangeOfCharacter(from: .decimalDigits) == nil }.prefix(12)
        var hash: UInt64 = 1469598103934665603
        for byte in core.joined(separator: "|").utf8 { hash = (hash ^ UInt64(byte)) &* 1099511628211 }
        return String(hash, radix: 36)
    }

    private func tap(_ app: XCUIApplication, _ c: Candidate) {
        let origin = app.coordinate(withNormalizedOffset: CGVector(dx: 0, dy: 0))
        origin.withOffset(CGVector(dx: c.frame.midX, dy: c.frame.midY)).tap()
        usleep(900_000)
    }

    private func goBack(_ app: XCUIApplication) {
        let back = candidates(app).first { isBack($0.label) && $0.enabled }
        if let back {
            tap(app, back)
            return
        }
        // Offenes Blatt nach unten wegwischen.
        let top = app.coordinate(withNormalizedOffset: CGVector(dx: 0.5, dy: 0.12))
        let bottom = app.coordinate(withNormalizedOffset: CGVector(dx: 0.5, dy: 0.95))
        top.press(forDuration: 0.05, thenDragTo: bottom)
        usleep(700_000)
    }

    /// Hauptbereich erreicht: unten eine Menüleiste mit mindestens drei Knöpfen nebeneinander.
    private func isHome(_ app: XCUIApplication) -> Bool {
        let height = app.frame.height
        let bar = candidates(app).filter { $0.frame.minY > height * 0.82 }
        let rows = Set(bar.map { Int($0.frame.midY / 30) })
        return bar.count >= 3 && rows.count <= 2
    }

    private func isContinue(_ label: String) -> Bool {
        let l = label.lowercased()
        return ["weiter", "los geht", "loslegen", "starten", "fertig", "next", "continue", "get started", "let's go",
                "plan", "jetzt", "done", "start"].contains { l.contains($0) }
    }

    private func isBack(_ label: String) -> Bool {
        let l = label.lowercased()
        return ["zurück", "back", "schließen", "close", "fertig", "done", "abbrechen", "cancel", "xmark", "später", "not now"]
            .contains { l == $0 || l.hasPrefix($0) }
    }

    private func isDangerous(_ label: String) -> Bool {
        let l = label.lowercased()
        return ["löschen", "delete", "zurücksetzen", "reset", "entfernen", "remove", "abonnieren", "subscribe",
                "kaufen", "buy", "jahresabo", "probezeit", "free trial", "bewerten", "rate"].contains { l.contains($0) }
    }

    // MARK: Prüfungen

    private func checkTexts(_ texts: [String], test: String, screen: String, english: Bool) {
        let keyPattern = #"^[a-z][a-zA-Z0-9]*(\.[a-zA-Z0-9_]+)+$"#
        for text in Set(texts) {
            if text.range(of: keyPattern, options: .regularExpression) != nil, !text.contains("www"), !text.hasSuffix(".com"), !text.hasSuffix(".de") {
                record(test: test, kind: "text", severity: "hoch", screen: screen, detail: "Textschlüssel statt Text sichtbar: \(text)")
            }
            for marker in ["Lorem", "TODO", "TBD", "%@", "%d", "%lld", "(null)", "nil", "{{", "PLACEHOLDER"] where text.contains(marker) {
                record(test: test, kind: "text", severity: "hoch", screen: screen, detail: "Platzhalter sichtbar (\(marker)): \(text.prefix(80))")
            }
            if english, text.range(of: "[äöüÄÖÜß]", options: .regularExpression) != nil {
                record(test: test, kind: "übersetzung", severity: "mittel", screen: screen, detail: "Deutscher Text in der englischen Fassung: \(text.prefix(80))")
            }
        }
    }

    private func audit(_ app: XCUIApplication, test: String, screen: String, types: XCUIAccessibilityAuditType) {
        do {
            try app.performAccessibilityAudit(for: types) { issue in
                let label = issue.element?.label ?? ""
                // „Knapp verfehlt“ ist weniger dringend als ein echter Verstoß.
                let severity = issue.compactDescription.localizedCaseInsensitiveContains("nearly") ? "niedrig" : "mittel"
                self.record(test: test, kind: "barrierefreiheit", severity: severity, screen: screen,
                            detail: "\(Self.name(of: issue.auditType)): \(issue.compactDescription)" + (label.isEmpty ? "" : " [\(label.prefix(50))]"))
                return true // nur melden, Test läuft weiter
            }
        } catch {
            record(test: test, kind: "barrierefreiheit", severity: "niedrig", screen: screen, detail: "Prüfung nicht möglich: \(error.localizedDescription)")
        }
    }

    private static func name(of type: XCUIAccessibilityAuditType) -> String {
        switch type {
        case .contrast: return "Kontrast zu schwach"
        case .elementDetection: return "Element nicht erkennbar"
        case .hitRegion: return "Tippfläche zu klein"
        case .sufficientElementDescription: return "Beschriftung fehlt"
        case .dynamicType: return "Passt sich großer Schrift nicht an"
        case .textClipped: return "Text abgeschnitten"
        case .trait: return "Falsche Element-Art"
        default: return "Barrierefreiheit"
        }
    }

    // MARK: Ausgabe

    private var outDir: URL {
        let path = ProcessInfo.processInfo.environment["QA_OUT"] ?? NSTemporaryDirectory()
        let url = URL(fileURLWithPath: path, isDirectory: true)
        try? FileManager.default.createDirectory(at: url, withIntermediateDirectories: true)
        return url
    }

    private func saveScreenshot(name: String) {
        let shot = XCUIScreen.main.screenshot()
        let attachment = XCTAttachment(screenshot: shot)
        attachment.name = name
        attachment.lifetime = .keepAlways
        add(attachment)
        try? shot.pngRepresentation.write(to: outDir.appendingPathComponent("\(name).png"))
    }

    /// Messwert für docs/qualitaet/<App>/kennzahlen.md (Zeile in kennzahlen.jsonl).
    private func metric(_ name: String, _ value: Double) {
        let line = "{\"name\":\"\(name)\",\"value\":\(String(format: "%.2f", value))}\n"
        print("QA-KENNZAHL \(line)", terminator: "")
        let file = outDir.appendingPathComponent("kennzahlen.jsonl")
        if let handle = try? FileHandle(forWritingTo: file) {
            handle.seekToEndOfFile()
            handle.write(Data(line.utf8))
            try? handle.close()
        } else {
            try? Data(line.utf8).write(to: file)
        }
    }

    private func record(test: String, kind: String, severity: String, screen: String = "", detail: String) {
        let entry: [String: String] = ["test": test, "kind": kind, "severity": severity, "screen": screen, "detail": detail]
        guard let data = try? JSONSerialization.data(withJSONObject: entry, options: [.sortedKeys]),
              var line = String(data: data, encoding: .utf8) else { return }
        line += "\n"
        print("QA-BEFUND \(line)", terminator: "")
        let file = outDir.appendingPathComponent("befunde.jsonl")
        if let handle = try? FileHandle(forWritingTo: file) {
            handle.seekToEndOfFile()
            handle.write(Data(line.utf8))
            try? handle.close()
        } else {
            try? Data(line.utf8).write(to: file)
        }
    }
}
