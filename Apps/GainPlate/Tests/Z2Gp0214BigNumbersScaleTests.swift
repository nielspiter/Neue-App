import XCTest
@testable import GainPlate

/// GP-0214 (Prüfung Barrierefreiheit 8.12., Befund 3): Große Anzeigezahlen der neuen Oberfläche wachsen mit der
/// eingestellten Schriftgröße (`@ScaledMetric`) und bleiben einzeilig lesbar (`z2NumberLine`). Neue feste Schriftgrößen
/// in Z2*/New*-Dateien fängt weiter der D276-Test ab; dieser Test hält die sieben umgestellten Stellen fest.
final class Z2Gp0214BigNumbersScaleTests: XCTestCase {
    private let sites: [(file: String, metric: String)] = [
        ("NewTodayView.swift", "gp214Big44"), ("NewProgressView.swift", "gp214Big40"),
        ("NewMealSummaryHeader.swift", "gp214Big40"), ("NewBarcodeFlowView.swift", "gp214Big44"),
        ("NewQuickSheets.swift", "gp214Big40"), ("NewQuickSheets.swift", "gp214Big60")
    ]

    private func text(_ file: String) throws -> String {
        let url = URL(fileURLWithPath: #filePath).deletingLastPathComponent().deletingLastPathComponent()
            .appendingPathComponent("Sources/Views/\(file)")
        return try String(contentsOf: url, encoding: .utf8)
    }

    func testBigNumbersUseScaledMetricAndStayOnOneLine() throws {
        for site in sites {
            let code = try text(site.file)
            XCTAssertTrue(code.contains("@ScaledMetric(relativeTo: .largeTitle) private var \(site.metric)"),
                          "\(site.file): \(site.metric) fehlt")
            let lines = code.components(separatedBy: "\n")
            let uses = lines.indices.filter { lines[$0].contains(".font(.system(size: \(site.metric),") }
            XCTAssertFalse(uses.isEmpty, "\(site.file): \(site.metric) nicht benutzt")
            for i in uses {
                let window = lines[max(0, i - 3)...min(lines.count - 1, i + 4)].joined(separator: "\n")
                XCTAssertTrue(window.contains("z2NumberLine(minScale:"), "\(site.file):\(i + 1) ohne z2NumberLine")
            }
        }
    }

    func testNoFixedNumberSizeLeftInTheseFiles() throws {
        let fixed = try NSRegularExpression(pattern: #"\.system\(size:\s*\d"#)
        for file in Set(sites.map(\.file)) {
            let code = try text(file)
            XCTAssertNil(fixed.firstMatch(in: code, range: NSRange(code.startIndex..., in: code)), file)
        }
    }
}
