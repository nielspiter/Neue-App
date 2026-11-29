// Hauptablauf einer App im Simulator: vom Startbildschirm bis zur Übergabe an die Plattform (Messlatte 3.2 Nr. 28/33).
// Nur für die Prüfung in der CI (scripts/qa_hauptablauf.sh hängt die Datei als UI-Test-Ziel an), nicht Teil der App.
// Das Foto kommt über `-qaPhoto` (Kern, nur Debug) statt aus der Kamera. Dadurch entfallen im Test der Auslöser
// und „Weiter“ nach dem Foto; der Bericht zählt sie als zwei Tipper dazu.
// Umgebung: QA_OUT (Ausgabeordner), QA_FOTOS (Pfade, Komma = je Lauf ein Teil), QA_KNOEPFE (Knopf-Anfänge, | getrennt).
import XCTest

@MainActor
final class HauptablaufTests: XCTestCase {
    private let env = ProcessInfo.processInfo.environment
    private var steps: [[String: Any]] = []

    private var outDir: URL {
        let url = URL(fileURLWithPath: env["QA_OUT"] ?? NSTemporaryDirectory(), isDirectory: true)
        try? FileManager.default.createDirectory(at: url, withIntermediateDirectories: true)
        return url
    }

    /// Knöpfe in Vorrang-Reihenfolge: der erste sichtbare, der passt, wird angetippt.
    private var order: [String] {
        ((env["QA_KNOEPFE"]).flatMap { $0.isEmpty ? nil : $0 } ?? "An Vinted übergeben|Angaben stimmen|Einverstanden|Jetzt auswerten|Auswerten|Nächstes Teil fotografieren|Erstes Teil fotografieren|Teil bewerten")
            .split(separator: "|").map(String.init)
    }
    /// Nach diesem Knopf ist der Ablauf am Ziel (Übergabe an die Plattform).
    private var finishes: [String] { ((env["QA_ZIEL"]).flatMap { $0.isEmpty ? nil : $0 } ?? "An Vinted übergeben|Angaben stimmen").split(separator: "|").map(String.init) }
    private func isFinish(_ label: String) -> Bool { finishes.contains { label.contains($0) } }

    func testHauptablauf() throws {
        let photos = (env["QA_FOTOS"] ?? "").split(separator: ",").map(String.init)
        guard !photos.isEmpty else { throw XCTSkip("QA_FOTOS fehlt") }
        for (index, photo) in photos.enumerated() {
            run(number: index + 1, photo: photo)
        }
        let data = try JSONSerialization.data(withJSONObject: steps, options: [.prettyPrinted, .sortedKeys])
        try data.write(to: outDir.appendingPathComponent("ablauf.json"))
    }

    private func run(number: Int, photo: String) {
        let app = XCUIApplication()
        app.launchArguments = ["-shotStage", "2", "-qaPhoto", photo, "-AppleLanguages", "(de)", "-AppleLocale", "de_DE"]
        app.launch()
        _ = app.wait(for: .runningForeground, timeout: 20)
        sleep(3)
        shot("teil\(number)-00-start")
        var taps = 0
        var start: Date?
        var waitStart = Date()
        var logged = Set<String>()
        var reached = false
        var lastLabel = ""
        for step in 1...25 {
            dismissAlerts()
            let visible = app.buttons.allElementsBoundByIndex.filter { $0.exists && $0.isHittable }.map(\.label)
            guard let (label, button) = nextButton(app) else {
                // Beim Warten festhalten, welche Knöpfe zu sehen sind (Hilfe, wenn ein Knopf umbenannt wurde).
                let all = app.buttons.allElementsBoundByIndex.filter { $0.exists }.map { "\($0.label)\($0.isHittable ? "" : " (verdeckt)")" }
                let key = all.joined(separator: "|")
                if !logged.contains(key) {
                    logged.insert(key)
                    steps.append(["teil": number, "wartet": true, "alle_knoepfe": Array(all.prefix(40))])
                    shot(String(format: "teil%d-warten-%02d", number, logged.count))
                }
                if Date().timeIntervalSince(waitStart) > 90 { break }
                sleep(3)
                continue
            }
            // Denselben Startknopf nicht doppelt drücken, solange die Auswertung läuft.
            if label == lastLabel, !isFinish(label) {
                if Date().timeIntervalSince(waitStart) > 90 { break }
                sleep(3)
                continue
            }
            if start == nil { start = Date() }
            shot(String(format: "teil%d-%02d-vor-%@", number, step, slug(label)))
            button.tap()
            taps += 1
            lastLabel = label
            steps.append(["teil": number, "schritt": step, "knopf": label, "sekunden": Date().timeIntervalSince(start ?? Date()),
                          "sichtbar": Array(visible.prefix(25))])
            waitStart = Date()
            if isFinish(label) {
                sleep(3)
                shot(String(format: "teil%d-%02d-uebergabe", number, step + 1))
                reached = true
                break
            }
            sleep(2)
        }
        let seconds = start.map { Date().timeIntervalSince($0) } ?? -1
        steps.append(["teil": number, "ergebnis": reached ? "Übergabe erreicht" : "Übergabe NICHT erreicht",
                      "tipper_im_test": taps, "sekunden_bis_uebergabe": seconds])
        if !reached { shot("teil\(number)-99-ende") }
        app.terminate()
    }

    private func nextButton(_ app: XCUIApplication) -> (String, XCUIElement)? {
        let buttons = app.buttons.allElementsBoundByIndex.filter { $0.exists && $0.isHittable && $0.isEnabled }
        for prefix in order {
            if let b = buttons.first(where: { $0.label.contains(prefix) }) { return (b.label, b) }
        }
        // Übergabe-Knopf liegt oft in einer festen Leiste über dem Inhalt und gilt dann als „nicht antippbar“.
        let all = app.buttons.allElementsBoundByIndex.filter { $0.exists && $0.isEnabled }
        if let b = all.first(where: { isFinish($0.label) }) { return (b.label, b) }
        return nil
    }

    private func dismissAlerts() {
        let springboard = XCUIApplication(bundleIdentifier: "com.apple.springboard")
        let alert = springboard.alerts.firstMatch
        guard alert.exists else { return }
        for title in ["Erlauben", "Allow", "OK", "Beim Verwenden der App erlauben", "Allow While Using App"] where alert.buttons[title].exists {
            alert.buttons[title].tap(); return
        }
        alert.buttons.firstMatch.tap()
    }

    private func slug(_ s: String) -> String {
        String(s.lowercased().map { $0.isLetter || $0.isNumber ? $0 : "-" }.prefix(30))
    }

    private func shot(_ name: String) {
        let image = XCUIScreen.main.screenshot()
        let attachment = XCTAttachment(screenshot: image)
        attachment.name = name
        attachment.lifetime = .keepAlways
        add(attachment)
        try? image.pngRepresentation.write(to: outDir.appendingPathComponent("\(name).png"))
    }
}
