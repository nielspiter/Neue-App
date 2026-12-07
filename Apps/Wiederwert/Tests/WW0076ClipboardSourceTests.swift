import XCTest
@testable import Wiederwert

/// Paket WW-0076: Jedes Kopieren läuft über `BoerseClipboard` (nur dieses Gerät, 10 Minuten Ablauf).
/// Der Test liest den Quelltext: Außerhalb von `BoerseAssistant.swift` darf kein Code an `UIPasteboard` rühren.
final class WW0076ClipboardSourceTests: XCTestCase {
    private let helperFile = "BoerseAssistant.swift"

    private func sourceFiles() throws -> [(name: String, text: String)] {
        let sources = URL(fileURLWithPath: #filePath).deletingLastPathComponent().deletingLastPathComponent().appendingPathComponent("Sources")
        let walker = try XCTUnwrap(FileManager.default.enumerator(at: sources, includingPropertiesForKeys: nil))
        var files: [(String, String)] = []
        for case let url as URL in walker where url.pathExtension == "swift" {
            files.append((url.lastPathComponent, try String(contentsOf: url, encoding: .utf8)))
        }
        XCTAssertGreaterThan(files.count, 20, "Quelltext nicht gefunden")
        return files
    }

    /// Kommentare (`//`, `///`) zählen nicht.
    private func code(_ text: String) -> String {
        text.split(separator: "\n", omittingEmptySubsequences: false)
            .map { line -> String in
                if let range = line.range(of: "//") { return String(line[..<range.lowerBound]) }
                return String(line)
            }
            .joined(separator: "\n")
    }

    func testNurDerHelferRuehrtDieZwischenablageAn() throws {
        let files = try sourceFiles()
        for file in files where file.name != helperFile {
            let body = code(file.text)
            XCTAssertFalse(body.contains("UIPasteboard"), "\(file.name): Zwischenablage nur über BoerseClipboard")
            XCTAssertFalse(body.contains(".setValue("), "\(file.name): kein setValue")
            XCTAssertFalse(body.contains("pasteboard"), "\(file.name): kein eigener Zugriff auf die Zwischenablage")
        }
        let helper = try XCTUnwrap(files.first { $0.name == helperFile }).text
        let body = code(helper)
        // Im Helfer genau eine Schreibstelle (setItems mit Optionen) und eine Löschstelle; keine ungeschützte Zuweisung.
        XCTAssertEqual(body.components(separatedBy: "UIPasteboard.general.setItems(").count - 1, 1)
        XCTAssertEqual(body.components(separatedBy: "UIPasteboard.general.items = []").count - 1, 1)
        XCTAssertFalse(body.contains("UIPasteboard.general.string"))
        XCTAssertFalse(body.contains("UIPasteboard.general.strings"))
        XCTAssertFalse(body.contains("UIPasteboard.general.url"))
        XCTAssertFalse(body.contains("UIPasteboard.general.image"))
        XCTAssertTrue(body.contains("options: options(now: now)"), "setItems immer mit Ablauf und localOnly")
    }

    func testKopierenNimmtDenEinenWeg() throws {
        // Die vier Stellen aus Befund 9 nutzen den Helfer, nicht mehr die Zwischenablage selbst.
        let files = try sourceFiles()
        func text(_ name: String) throws -> String { code(try XCTUnwrap(files.first { $0.name == name }, name).text) }
        XCTAssertTrue(try text("BuyerRepliesCard.swift").contains("BoerseClipboard.write("))
        XCTAssertTrue(try text("ListingCheckCard.swift").contains("BoerseClipboard.write("))
        let stack = try text("StackView.swift")
        XCTAssertTrue(stack.contains("BoerseClipboard.write(text)"))
        XCTAssertTrue(stack.contains("BoerseClipboard.clear()"))
        XCTAssertTrue(stack.contains("BoerseClipboard.changeCount"))
    }

    func testAblaufUndNurDiesesGeraetBleibenFest() {
        let now = Date(timeIntervalSince1970: 1_796_000_000)
        let options = BoerseClipboard.options(now: now)
        XCTAssertEqual(options[.localOnly] as? Bool, true)
        XCTAssertEqual(options[.expirationDate] as? Date, now.addingTimeInterval(600))
        XCTAssertEqual(BoerseClipboard.items("x").count, 1)
    }
}
