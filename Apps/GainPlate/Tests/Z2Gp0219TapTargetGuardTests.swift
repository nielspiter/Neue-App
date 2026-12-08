import XCTest

/// GP-0219 (Prüfung Barrierefreiheit 8.12., Folge von GP-0213): Prüfregel über alle Z2*/New*-Dateien. Hat die
/// Beschriftung eines Knopfs einen festen Rahmen unter 44 pt (`frame(width: a, height: b)`), braucht der Knopf eine
/// Mindest-Tippfläche (`minWidth`/`minHeight` 44 bzw. `Z2TodayRobust.minTap`). Ausgenommen: reine Zier-Elemente
/// (`accessibilityHidden(true)` direkt danach), etwa ein Symbol in einem Knopf über die ganze Zeile.
final class Z2Gp0219TapTargetGuardTests: XCTestCase {
    static let minTap = 44
    private static let buttonStart = try! NSRegularExpression(pattern: #"\bButton\s*(\{|\(action:|\(role:|\(\s*action)"#)
    private static let fixedFrame = try! NSRegularExpression(pattern: #"frame\(width:\s*(\d+),\s*height:\s*(\d+)\)"#)
    private static let minFrame = try! NSRegularExpression(
        pattern: #"min(Width|Height):\s*(44|Z2TodayRobust\.minTap)"#)

    /// Zeilennummern (ab 1) der Knöpfe mit zu kleiner Tippfläche.
    static func findings(in text: String) -> [Int] {
        let lines = text.components(separatedBy: "\n")
        var result: [Int] = []
        for (i, line) in lines.enumerated() {
            let range = NSRange(line.startIndex..., in: line)
            guard buttonStart.firstMatch(in: line, range: range) != nil else { continue }
            let window = Array(lines[i..<min(i + 16, lines.count)])
            let joined = window.joined(separator: "\n")
            if minFrame.firstMatch(in: joined, range: NSRange(joined.startIndex..., in: joined)) != nil { continue }
            for (k, w) in window.enumerated() {
                guard let m = fixedFrame.firstMatch(in: w, range: NSRange(w.startIndex..., in: w)),
                      let a = Range(m.range(at: 1), in: w), let b = Range(m.range(at: 2), in: w),
                      let width = Int(w[a]), let height = Int(w[b]) else { continue }
                guard width < minTap || height < minTap else { continue }
                let after = window[(k + 1)..<min(k + 3, window.count)].joined(separator: "\n")
                if after.contains("accessibilityHidden(true)") { continue }
                result.append(i + 1)
                break
            }
        }
        return result
    }

    func testButtonsInNewSurfaceFilesHaveA44ptTarget() throws {
        let root = URL(fileURLWithPath: #filePath).deletingLastPathComponent().deletingLastPathComponent()
            .appendingPathComponent("Sources")
        guard let walker = FileManager.default.enumerator(at: root, includingPropertiesForKeys: nil) else { return XCTFail() }
        var found: [String] = []
        var checked = 0
        for case let url as URL in walker where url.pathExtension == "swift" {
            let name = url.lastPathComponent
            guard name.hasPrefix("Z2") || name.hasPrefix("New") else { continue }
            checked += 1
            let text = try String(contentsOf: url, encoding: .utf8)
            found += Self.findings(in: text).map { "\(name):\($0)" }
        }
        XCTAssertGreaterThan(checked, 20)
        XCTAssertEqual(found, [], "Knopf mit Tippfläche unter 44 pt (minWidth/minHeight 44 ergänzen): \(found)")
    }

    func testRuleFindsAndAllowsTheRightCases() {
        let small = "Button {\n x()\n} label: {\n Image(systemName: \"xmark\")\n .frame(width: 32, height: 32)\n}"
        XCTAssertEqual(Self.findings(in: small), [1])
        let fixed = small.replacingOccurrences(of: ".frame(width: 32, height: 32)",
                                               with: ".frame(width: 32, height: 32)\n .frame(minWidth: 44, minHeight: 44)")
        XCTAssertEqual(Self.findings(in: fixed), [])
        let decorative = small.replacingOccurrences(of: ".frame(width: 32, height: 32)",
                                                    with: ".frame(width: 32, height: 32)\n .accessibilityHidden(true)")
        XCTAssertEqual(Self.findings(in: decorative), [])
        XCTAssertEqual(Self.findings(in: "Button {\n x()\n} label: {\n Text(\"Ok\").frame(width: 120, height: 48)\n}"), [])
    }
}
