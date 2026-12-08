import XCTest
@testable import GainPlate

/// GP-0184 (GainPlate · Masterplan Nr. 1, E3): Ton neutral für alle Ziele. Die erste Seite des Einstiegs spricht nicht
/// nur Zunehmende an („was noch fehlt“), sondern alle Ziele (abnehmen, halten, Rekomposition, zunehmen).
final class Z2Gp0184NeutralToneTests: XCTestCase {
    func testWelcomeTitleIsNeutralInBothLanguages() throws {
        for lang in ["de", "en"] {
            let bundle = Bundle(for: PlanStore.self)
            let path = try XCTUnwrap(bundle.path(forResource: lang, ofType: "lproj"))
            let table = try XCTUnwrap(Bundle(path: path))
            let title = table.localizedString(forKey: "q.welcome.title", value: "__fehlt__", table: nil).lowercased()
            XCTAssertNotEqual(title, "__fehlt__", lang)
            for word in ["fehlt", "missing", "zunehm", "gain", "auffüll", "fill up", "zu dünn", "too thin"] {
                XCTAssertFalse(title.contains(word), "\(lang): \(word)")
            }
        }
    }
}
