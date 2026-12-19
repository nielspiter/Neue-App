import XCTest
import PhotoCore
@testable import Hausrunde

/// Kern-Texte in Lapios Sprachen: jeder Schlüssel ist übersetzt und hat dieselben Platzhalter wie der Kern.
final class CoreTextsTests: XCTestCase {
    private func placeholders(_ s: String) -> [String] {
        let regex = try! NSRegularExpression(pattern: "%(?:\\d+\\$)?[@dfs]")
        let ns = s as NSString
        return regex.matches(in: s, range: NSRange(location: 0, length: ns.length))
            .map { ns.substring(with: $0.range).replacingOccurrences(of: "$", with: "") }
            .map { String($0.last!) }
            .sorted()
    }

    func testAllKeysTranslatedWithSamePlaceholders() {
        let all = CoreTexts.all
        XCTAssertEqual(all.count, CoreTexts.keys.count)
        for key in CoreTexts.keys {
            let own = all[key] ?? ""
            XCTAssertFalse(own.isEmpty || own.hasPrefix("core."), "fehlt: \(key)")
            XCTAssertEqual(placeholders(own), placeholders(CoreText.current(key)), "Platzhalter \(key)")
        }
    }
}
