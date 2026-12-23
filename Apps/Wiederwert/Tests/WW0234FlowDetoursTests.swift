import XCTest
@testable import Wiederwert

/// WW-0234–0236 (zweite Ablauf-Prüfung, Bündel E): in der Folge „Ablegen“ zur nächsten Sache, Anzeige nach dem Übergeben
/// ändern, „seit dem Prüfen geändert“, Börsen in der Zuordnung ändern.
final class WW0234FlowDetoursTests: XCTestCase {
    private func read(_ path: String) throws -> String {
        let url = URL(fileURLWithPath: #filePath).deletingLastPathComponent().deletingLastPathComponent().appendingPathComponent(path)
        guard let text = try? String(contentsOf: url, encoding: .utf8) else { throw XCTSkip("\(path) nicht lesbar") }
        return text
    }

    func testEinstiege() throws {
        let root = try read("Sources/Views/RootView.swift")
        XCTAssertTrue(root.contains("onPutAway: sequenceEntry != nil ? { scan.close() } : nil"),
                      "in der Folge „Ablegen“ zur nächsten Sache statt zur Kamera")
        XCTAssertTrue(root.contains("onRetake: { retake(scan.retake, close: scan.close) },"), "neues Foto bleibt die Kamera")
        let result = try read("Sources/Views/ItemResultView.swift")
        XCTAssertEqual(result.components(separatedBy: "(onPutAway ?? onRetake)()").count - 1, 6, "alle Ablegen-Wege (vier alte, zwei der Seite „Schaufenster“)")
        XCTAssertTrue(root.contains("presetImages: scanPreset"), "weiter über den Ablauf des Kerns")
        let views = try read("Sources/Views/PreviewFlowViews.swift")
        XCTAssertTrue(views.contains("AdReviewView(item: item, start: row.boerse)"), "Anzeige nach dem Übergeben ändern")
        let assist = try read("Sources/Views/BoerseAssistantView.swift")
        XCTAssertTrue(assist.contains("checkedValues == nil ? \"assist.check.first\" : \"assist.check.changed\""))
        let card = try read("Sources/Views/StartOverviewCard.swift")
        XCTAssertTrue(card.contains("Button(T(\"assign.changeBoersen\")) { showSetup = true }"))
        XCTAssertTrue(card.contains("plan = BoerseAssignment.make(items: items, boersen: BoerseSetup.load().chosen)"))
    }

    func testTexte() {
        for key in ["assist.check.changed", "after.editAd", "assign.changeBoersen", "assign.boersen.now"] {
            XCTAssertNotEqual(T(key), key, key)
        }
    }
}
