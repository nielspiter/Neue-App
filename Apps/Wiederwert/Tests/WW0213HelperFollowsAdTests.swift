import XCTest
@testable import Wiederwert

/// WW-0213–0215 (Vorschau „Anzeige je Börse“): Die Einstell-Hilfe kopiert nur geprüfte Werte der Anzeige je Börse,
/// „Übergeben“ läuft über die geprüften Anzeigen, „Änderung übernehmen“ zeigt nur geänderte Felder. Ohne Schalter wie bisher.
final class WW0213HelperFollowsAdTests: XCTestCase {
    private func read(_ path: String) throws -> String {
        let url = URL(fileURLWithPath: #filePath).deletingLastPathComponent().deletingLastPathComponent()
            .appendingPathComponent(path)
        guard let text = try? String(contentsOf: url, encoding: .utf8) else { throw XCTSkip("\(path) nicht lesbar") }
        return text
    }

    func testEinstellHilfeNurMitSchalterNachPlan() throws {
        let view = try read("Sources/Views/BoerseAssistantView.swift")
        XCTAssertTrue(view.contains("guard PreviewFlag.ads.isOn else { return nil }"), "ohne Schalter kein Plan")
        XCTAssertTrue(view.contains("default: return legacySteps"), "ohne Schalter die bisherigen Schritte")
        XCTAssertTrue(view.contains("case .needsCheck?: return []"), "ungeprüft: nichts kopieren")
        XCTAssertTrue(view.contains("AdReviewView(item: item, start: boerse.id)"), "Weg zum Prüfen")
    }

    func testUebergebenUndAenderungUebernehmen() throws {
        let stack = try read("Sources/Views/StackView.swift")
        XCTAssertTrue(stack.contains("case .handOver: if PreviewFlag.ads.isOn { showHandOver = true } else { showBoard = true }"))
        let views = try read("Sources/Views/PreviewFlowViews.swift")
        XCTAssertTrue(views.contains("onlyChanges: row.action == .applyChange"))
        XCTAssertTrue(views.contains("AdQueue.make(.handOver"))
    }

    func testTexteDa() {
        for key in ["assist.check.first", "assist.check.fields", "assist.check.open", "assist.noChanges",
                    "handover.queue.title", "handover.queue.none"] {
            XCTAssertNotEqual(T(key), key, key)
        }
    }

    func testUnveraendertHeisstKeineSchritte() {
        let step = BoerseStep(field: .title, value: "Pullover", source: .appText, copies: true)
        let plan = BoerseHelperPlan.make(proposal: [step], draft: nil, onlyChanges: .unchanged)
        XCTAssertEqual(plan.steps, [], "nichts geändert: nichts zu übernehmen")
    }
}
