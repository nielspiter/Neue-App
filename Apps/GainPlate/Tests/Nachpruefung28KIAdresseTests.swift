import XCTest
import PhotoCore
@testable import GainPlate

/// Nachprüfung 28.12.2026, N1: Ohne KI-Adresse sagt die App das ehrlich, trägt nichts ein und zählt nichts, auf allen Wegen.
@MainActor
final class Nachpruefung28KIAdresseTests: XCTestCase {
    private func suite() throws -> UserDefaults {
        try XCTUnwrap(UserDefaults(suiteName: "test.n28.ki.\(UUID().uuidString)"))
    }

    private func source(_ name: String) throws -> String {
        let root = URL(fileURLWithPath: #filePath).deletingLastPathComponent().deletingLastPathComponent()
        return try String(contentsOf: root.appendingPathComponent("Sources").appendingPathComponent(name), encoding: .utf8)
    }

    func testExampleAnswerOnlyForScreenshots() throws {
        let defaults = try suite()
        XCTAssertFalse(DemoAnswer.isAllowed(defaults: defaults), "im echten Betrieb nie ein Beispiel als Ergebnis")
        defaults.set("main", forKey: "shotStage")
        XCTAssertTrue(DemoAnswer.isAllowed(defaults: defaults))
        let app = try source("GainPlateApp.swift")
        XCTAssertTrue(app.contains("let demo: Data? = DemoAnswer.isAllowed()"))
    }

    func testWithoutAddressNothingCanBeEstimated() async throws {
        let client = AnalysisClient(appID: "gainplate", proxy: ProxyConfig(baseURL: nil, sharedSecret: ""), demoResult: nil)
        XCTAssertFalse(PremiumGate.canAnswer(client))
        do {
            _ = try await client.analyze(MealAnalysis.self, text: "2 Scheiben Brot")
            XCTFail("ohne Adresse darf kein Ergebnis kommen")
        } catch { XCTAssertEqual(error as? AnalysisError, .notConfigured) }
        do {
            _ = try await client.analyze(MealAnalysis.self, imageJPEG: Data([1]))
            XCTFail("ohne Adresse darf kein Ergebnis kommen")
        } catch { XCTAssertEqual(error as? AnalysisError, .notConfigured) }
        let demo = AnalysisClient(appID: "gainplate", proxy: ProxyConfig(baseURL: nil, sharedSecret: ""), demoResult: Data())
        XCTAssertTrue(PremiumGate.canAnswer(demo), "Bildschirmfotos zeigen weiter das Beispiel")
    }

    func testMissingAddressOpensWaysWithoutAI() {
        XCTAssertEqual(Z2MiddleCamera.middleAction(stage2: true, start: .notConfigured), .sheet)
        XCTAssertFalse(Z2TrialStart.opensCamera(after: .photoEstimate, start: .notConfigured))
        let steps = Z2ErrorStates.photoSteps(.notConfigured)
        XCTAssertEqual(steps, [.search, .byHand])
        XCTAssertFalse(steps.contains(.retry), "nochmal bringt ohne Auswertung nichts")
    }

    /// Jede Stelle, die eine Schätzung startet, fragt vorher `PremiumGate`; das Blatt nennt den wahren Grund.
    func testEveryWayAsksTheSameGateFirst() throws {
        for file in ["Views/RootView.swift", "Views/TextEntrySection.swift", "P2OwnFoodPhoto.swift", "Views/DecisionViews.swift"] {
            XCTAssertTrue(try source(file).contains("case .dailyCapReached, .notConfigured:"), file)
        }
        XCTAssertTrue(try source("LeftoverPhoto.swift").contains("case .notConfigured: note = T(\"rest6.notConfigured\")"))
        XCTAssertTrue(try source("PremiumRules.swift").contains("guard canAnswer(core.analysis) else { return .notConfigured }"))
        XCTAssertTrue(try source("Views/PremiumViews.swift").contains("Z2ErrorStates.bodyKey(.notConfigured)"))
    }

    func testTextsSayThatNothingWasCounted() {
        XCTAssertNotEqual(T("s2.err.notConfigured.title"), "s2.err.notConfigured.title")
        XCTAssertNotEqual(T("s2.err.notConfigured.body"), "s2.err.notConfigured.body")
        XCTAssertNotEqual(T("rest6.notConfigured"), "rest6.notConfigured")
    }
}
