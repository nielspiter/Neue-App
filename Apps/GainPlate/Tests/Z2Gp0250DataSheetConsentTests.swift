import XCTest
import PhotoCore
@testable import GainPlate

/// GP-0250 (Datenblatt-Prüfung 8.12.): Der Abfang-Test lief bisher ohne Zustimmungs-Dienst. Mit der echten Einstellung
/// (`consentService`, wie in der App) schickt jede Auswertung zusätzlich `services` mit dem zugestimmten Dienst; ohne
/// Zustimmung geht gar nichts hinaus. Beides steht im Datenblatt (`APP.md`).
final class Z2Gp0250DataSheetConsentTests: XCTestCase {
    private typealias Recorder = DataSheetTests.Recorder
    private let consentKey = "core.aiConsent.service"
    private var savedConsent: Any?

    override func setUp() {
        super.setUp()
        savedConsent = UserDefaults.standard.object(forKey: consentKey)
        Recorder.requests = []
        Recorder.status = 400
        Recorder.answer = Data("{}".utf8)
    }

    override func tearDown() {
        if let savedConsent { UserDefaults.standard.set(savedConsent, forKey: consentKey) } else { AIConsent.withdraw() }
        super.tearDown()
    }

    private func client(service: AIService) -> AnalysisClient {
        let config = URLSessionConfiguration.ephemeral
        config.protocolClasses = [Recorder.self]
        return AnalysisClient(appID: "gainplate",
                              proxy: ProxyConfig(baseURL: URL(string: "https://vermittler.example")!, sharedSecret: "test-secret"),
                              consentService: service,
                              session: URLSession(configuration: config))
    }

    func testWithConsentTheRequestNamesOnlyTheConsentedService() async throws {
        AIConsent.give(for: .openAI)
        let image = Data((0..<64).map { _ in UInt8.random(in: 0...255) })
        let context = Recipe.analysisContext(remainingKcal: 900, remainingProtein: 40)
        _ = try? await client(service: .openAI).analyze(MealAnalysis.self, imageJPEG: image, context: context)
        let recorded = try XCTUnwrap(Recorder.requests.first)
        let json = try XCTUnwrap(try JSONSerialization.jsonObject(with: recorded.body) as? [String: Any])
        XCTAssertEqual(Set(json.keys), ["app", "locale", "region", "context", "images", "services"])
        XCTAssertEqual(json["services"] as? [String], ["openai"])
    }

    func testWithoutConsentNothingLeaves() async throws {
        AIConsent.withdraw()
        let image = Data((0..<64).map { _ in UInt8.random(in: 0...255) })
        do {
            _ = try await client(service: .openAI).analyze(MealAnalysis.self, imageJPEG: image, context: [:])
            XCTFail("ohne Zustimmung darf keine Auswertung starten")
        } catch let error as AnalysisError {
            XCTAssertEqual(error, .consentMissing)
        }
        XCTAssertTrue(Recorder.requests.isEmpty, "ohne Zustimmung geht keine Anfrage hinaus")
    }
}
