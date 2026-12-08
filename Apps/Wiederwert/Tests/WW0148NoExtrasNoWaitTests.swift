import XCTest
@testable import Wiederwert

/// WW-0148 (Messlatte A5): keine Zusatzkäufe neben dem Abo, keine künstliche Wartezeit. Durchsicht als Test.
final class WW0148NoExtrasNoWaitTests: XCTestCase {
    private var appRoot: URL { URL(fileURLWithPath: #filePath).deletingLastPathComponent().deletingLastPathComponent() }

    private func swiftSources(_ folder: URL) throws -> [(String, String)] {
        let files = FileManager.default.enumerator(at: folder, includingPropertiesForKeys: nil)?
            .compactMap { $0 as? URL }.filter { $0.pathExtension == "swift" } ?? []
        return try files.map { ($0.lastPathComponent, try String(contentsOf: $0, encoding: .utf8)) }
    }

    /// Nur zwei Kaufstellen: Jahres- und Monats-Abo. Kein Einzelkauf, kein Verbrauchsartikel, kein Trinkgeld.
    func testNurDasAbo() throws {
        XCTAssertEqual(AppRecipe.config.subscriptions.yearlyID, "wiederwert.premium.yearly")
        XCTAssertEqual(AppRecipe.config.subscriptions.monthlyID, "wiederwert.premium.monthly")
        for (name, text) in try swiftSources(appRoot.appendingPathComponent("Sources")) {
            for banned in ["Product.products(for", ".consumable", ".nonConsumable", "purchase(options", "tip.jar", "coins"] {
                XCTAssertFalse(text.contains(banned), "\(name): \(banned)")
            }
            // Jede Produkt-Kennung im App-Code gehört zum Abo.
            let product = try NSRegularExpression(pattern: #"ID: "wiederwert\.(?!premium)"#)
            XCTAssertEqual(product.numberOfMatches(in: text, range: NSRange(text.startIndex..., in: text)), 0,
                           "\(name): fremde Produkt-Kennung")
        }
    }

    /// Der Kern wartet nach der Antwort höchstens 0,4 s (gegen Flackern); die App hält das Ergebnis nicht zurück.
    func testKeineKuenstlicheWartezeit() throws {
        let scanFlow = appRoot.deletingLastPathComponent().deletingLastPathComponent()
            .appendingPathComponent("Packages/PhotoCore/Sources/PhotoCore/Capture/ScanFlow.swift")
        let core = try String(contentsOf: scanFlow, encoding: .utf8)
        let pattern = try NSRegularExpression(pattern: #"minimumDuration: ([0-9.]+)"#)
        let values = pattern.matches(in: core, range: NSRange(core.startIndex..., in: core)).compactMap { match -> Double? in
            Range(match.range(at: 1), in: core).flatMap { Double(core[$0]) }
        }
        XCTAssertFalse(values.isEmpty)
        XCTAssertLessThanOrEqual(values.max() ?? 99, 0.4, "Kern hält das Ergebnis höchstens 0,4 s")
        for (name, text) in try swiftSources(appRoot.appendingPathComponent("Sources")) {
            XCTAssertFalse(text.contains("minimumDuration"), "\(name): App setzt keine eigene Mindestdauer")
        }
    }
}
