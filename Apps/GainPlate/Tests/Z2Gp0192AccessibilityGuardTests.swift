import XCTest

/// GP-0192 (Durchgang Barrierefreiheit 8.12., Auftrag Koordinator Nr. 3): Prüfregeln über alle Z2*/New*-Dateien in
/// `Sources`, damit der saubere Stand vom 8.12. so bleibt.
/// 1. VoiceOver: Ein Knopf, dessen Beschriftung nur ein Symbol ist (`Image(systemName:)` ohne Text, Label oder
///    `PurposeRow`), braucht in den folgenden Zeilen ein `accessibilityLabel`.
/// 2. Dynamic Type: Jedes `lineLimit(1)` braucht in derselben oder der nächsten Zeile `minimumScaleFactor`,
///    sonst wird der Text bei großer Schrift abgeschnitten.
/// Kommentarzeilen zählen nicht. Ausnahmen nur mit Begründung in `exceptions`.
final class Z2Gp0192AccessibilityGuardTests: XCTestCase {
    struct Exception { let file: String; let snippet: String; let reason: String }
    static let exceptions: [Exception] = []

    private var sourcesURL: URL {
        URL(fileURLWithPath: #filePath).deletingLastPathComponent().deletingLastPathComponent().appendingPathComponent("Sources")
    }

    static func isChecked(_ name: String) -> Bool {
        name.hasSuffix(".swift") && (name.hasPrefix("Z2") || name.hasPrefix("New"))
    }

    /// Knöpfe mit reinem Symbol als Beschriftung und ohne `accessibilityLabel` (Zeilennummern, 1-basiert).
    static func unlabeledIconButtons(in text: String) -> [Int] {
        let lines = text.components(separatedBy: "\n")
        var result: [Int] = []
        for (i, line) in lines.enumerated() {
            let trimmed = line.trimmingCharacters(in: .whitespaces)
            if trimmed.hasPrefix("//") { continue }
            guard line.range(of: #"Button\s*(\(role:[^)]*\)\s*)?\{"#, options: .regularExpression) != nil
                    || line.contains("Button(action:") else { continue }
            let window = lines[i..<min(lines.count, i + 14)].joined(separator: "\n")
            guard let labelStart = window.range(of: "label:") else { continue }
            let after = String(window[labelStart.upperBound...])
            // Beschriftung bis zur ersten schließenden Klammer einer eigenen Zeile.
            let label = after.components(separatedBy: "\n").prefix { !$0.trimmingCharacters(in: .whitespaces).hasPrefix("}") }
                .joined(separator: "\n")
            guard label.contains("Image(systemName") else { continue }
            if ["Text(", "Label(", "PurposeRow", "accessibilityLabel"].contains(where: label.contains) { continue }
            let wider = lines[i..<min(lines.count, i + 22)].joined(separator: "\n")
            if wider.contains("accessibilityLabel") { continue }
            result.append(i + 1)
        }
        return result
    }

    /// `lineLimit(1)` ohne `minimumScaleFactor` in derselben oder der nächsten Zeile.
    static func clippedLines(in text: String) -> [Int] {
        let lines = text.components(separatedBy: "\n")
        var result: [Int] = []
        for (i, line) in lines.enumerated() where line.contains("lineLimit(1)") {
            if line.trimmingCharacters(in: .whitespaces).hasPrefix("//") { continue }
            let next = i + 1 < lines.count ? lines[i + 1] : ""
            if line.contains("minimumScaleFactor") || next.contains("minimumScaleFactor") { continue }
            result.append(i + 1)
        }
        return result
    }

    private func checkedFiles() throws -> [(name: String, text: String)] {
        guard let walker = FileManager.default.enumerator(at: sourcesURL, includingPropertiesForKeys: nil) else {
            XCTFail("Sources nicht lesbar"); return []
        }
        var files: [(String, String)] = []
        for case let url as URL in walker where Self.isChecked(url.lastPathComponent) {
            files.append((url.lastPathComponent, try String(contentsOf: url, encoding: .utf8)))
        }
        return files
    }

    private func isExcepted(_ file: String, _ line: String) -> Bool {
        Self.exceptions.contains { $0.file == file && line.contains($0.snippet) }
    }

    func testIconOnlyButtonsHaveAVoiceOverName() throws {
        let files = try checkedFiles()
        XCTAssertGreaterThan(files.count, 40, "Zu wenige Z2*/New*-Dateien; Pfad stimmt nicht?")
        var found: [String] = []
        for (name, text) in files {
            let lines = text.components(separatedBy: "\n")
            for n in Self.unlabeledIconButtons(in: text) where !isExcepted(name, lines[n - 1]) {
                found.append("\(name):\(n)")
            }
        }
        XCTAssertTrue(found.isEmpty, "Knopf nur mit Symbol, ohne accessibilityLabel:\n" + found.joined(separator: "\n"))
    }

    func testSingleLineTextsShrinkInsteadOfClipping() throws {
        var found: [String] = []
        for (name, text) in try checkedFiles() {
            let lines = text.components(separatedBy: "\n")
            for n in Self.clippedLines(in: text) where !isExcepted(name, lines[n - 1]) {
                found.append("\(name):\(n)")
            }
        }
        XCTAssertTrue(found.isEmpty, "lineLimit(1) ohne minimumScaleFactor:\n" + found.joined(separator: "\n"))
    }

    func testExceptionsHaveReasons() {
        for e in Self.exceptions { XCTAssertFalse(e.reason.isEmpty, e.file) }
    }

    // MARK: Die Prüflogik selbst

    func testDetectsUnlabeledIconButton() {
        let bad = "Button {\n    go()\n} label: {\n    Image(systemName: \"plus\")\n}\n"
        XCTAssertEqual(Self.unlabeledIconButtons(in: bad), [1])
        let labeled = bad + ".accessibilityLabel(T(\"add\"))\n"
        XCTAssertEqual(Self.unlabeledIconButtons(in: labeled), [])
        let withText = "Button {\n    go()\n} label: {\n    Label(T(\"x\"), systemImage: \"plus\")\n}\n"
        XCTAssertEqual(Self.unlabeledIconButtons(in: withText), [])
        let commented = "// Button {\n} label: {\n    Image(systemName: \"plus\")\n}\n"
        XCTAssertEqual(Self.unlabeledIconButtons(in: commented), [])
    }

    func testDetectsClippedLine() {
        XCTAssertEqual(Self.clippedLines(in: "Text(a)\n    .lineLimit(1)\n    .font(.body)\n"), [2])
        XCTAssertEqual(Self.clippedLines(in: "Text(a)\n    .lineLimit(1)\n    .minimumScaleFactor(0.7)\n"), [])
        XCTAssertEqual(Self.clippedLines(in: "Text(a).lineLimit(1).minimumScaleFactor(0.7)\n"), [])
    }
}
