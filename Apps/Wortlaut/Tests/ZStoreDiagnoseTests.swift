import StoreKit
import StoreKitTest
import XCTest

/// Nur auf dem Wegwerf-Zweig: welche Fassung der Kaufdatei der simulierte Store annimmt.
final class ZStoreDiagnoseTests: XCTestCase {
    func testVarianten() async throws {
        let url = try XCTUnwrap(Bundle(for: Self.self).url(forResource: "Store", withExtension: "storekit"))
        let original = try String(contentsOf: url, encoding: .utf8)
        let ids = ["wortlaut.premium.yearly", "wortlaut.premium.monthly"]
        let variants: [(String, String)] = [
            ("original", original),
            ("zweiWochen", original.replacingOccurrences(of: "\"P1W\"", with: "\"P2W\"")),
            ("ohneNull", original.replacingOccurrences(of: "\"introductoryOffer\": null,", with: "")),
            ("original2", original),
        ]
        for (name, text) in variants {
            let file = FileManager.default.temporaryDirectory.appendingPathComponent("\(name).storekit")
            try text.write(to: file, atomically: true, encoding: .utf8)
            do {
                let session = try SKTestSession(contentsOf: file)
                session.disableDialogs = true
                for second in [0, 2, 5, 15] {
                    try await Task.sleep(nanoseconds: UInt64(second) * 1_000_000_000)
                    do {
                        let products = try await Product.products(for: ids)
                        print("DIAG \(name) nach +\(second)s: \(products.map { "\($0.id) \($0.displayPrice)" })")
                    } catch { print("DIAG \(name) nach +\(second)s Fehler: \(error)") }
                }
                session.clearTransactions()
            } catch { print("DIAG \(name) Sitzung Fehler: \(error)") }
        }
    }
}
