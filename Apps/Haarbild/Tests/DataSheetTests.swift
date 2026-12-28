import XCTest
import SwiftData
import PhotoCore
@testable import Haarbild

/// Prüft das Datenblatt (APP.md, Messlatte A17) am gebauten Stand: Jede Anfrage, die Haarbild ins Netz schickt, wird hier
/// abgefangen statt gesendet und Feld für Feld mit der erlaubten Liste verglichen. Nichts verlässt den Test-Simulator.
/// Muster: Apps/GainPlate/Tests/DataSheetTests.swift.
final class DataSheetTests: XCTestCase {
    /// Fängt Anfragen ab und antwortet mit einer festen Antwort.
    final class Recorder: URLProtocol {
        static var requests: [(request: URLRequest, body: Data)] = []

        override class func canInit(with request: URLRequest) -> Bool { true }
        override class func canonicalRequest(for request: URLRequest) -> URLRequest { request }

        override func startLoading() {
            Self.requests.append((request, Self.readBody(request)))
            let response = HTTPURLResponse(url: request.url!, statusCode: 400, httpVersion: nil, headerFields: nil)!
            client?.urlProtocol(self, didReceive: response, cacheStoragePolicy: .notAllowed)
            client?.urlProtocol(self, didLoad: Data("{}".utf8))
            client?.urlProtocolDidFinishLoading(self)
        }

        override func stopLoading() {}

        static func readBody(_ request: URLRequest) -> Data {
            if let body = request.httpBody { return body }
            guard let stream = request.httpBodyStream else { return Data() }
            stream.open()
            defer { stream.close() }
            var data = Data()
            var buffer = [UInt8](repeating: 0, count: 16_384)
            while stream.hasBytesAvailable {
                let n = stream.read(&buffer, maxLength: buffer.count)
                if n <= 0 { break }
                data.append(buffer, count: n)
            }
            return data
        }
    }

    override func setUp() {
        super.setUp()
        Recorder.requests = []
        // Wie in der App: Der Kern schickt erst etwas los, wenn genau diesem Dienst zugestimmt wurde.
        AIConsent.give(for: .openAI)
    }

    override func tearDown() {
        AIConsent.withdraw()
        super.tearDown()
    }

    /// Ohne Zustimmung geht nichts raus, auch nicht ohne Fotos.
    func testNothingIsSentWithoutConsent() async {
        AIConsent.withdraw()
        do {
            _ = try await client().analyze(HairAnalysis.self, imagesJPEG: [Data([0xFF, 0xD8, 0x09])], context: ["has_previous": "yes"])
            XCTFail("ohne Zustimmung darf es kein Ergebnis geben")
        } catch AnalysisError.consentMissing {
        } catch {
            XCTFail("falscher Fehler: \(error)")
        }
        XCTAssertTrue(Recorder.requests.isEmpty, "keine Anfrage ohne Zustimmung")
    }

    /// Wie in der App: mit dem Dienst, dem zugestimmt wurde.
    private func client(service: AIService? = .openAI) -> AnalysisClient {
        let config = URLSessionConfiguration.ephemeral
        config.protocolClasses = [Recorder.self]
        return AnalysisClient(appID: "hair",
                              proxy: ProxyConfig(baseURL: URL(string: "https://vermittler.example")!, sharedSecret: "test-secret"),
                              consentService: service,
                              session: URLSession(configuration: config))
    }

    /// Erlaubte Felder laut Datenblatt in APP.md.
    private let allowedTopLevel: Set<String> = ["app", "locale", "region", "context", "images", "services"]
    private let allowedContext: Set<String> = ["sex", "age", "concern", "onset", "hair_type", "washes_per_week",
                                               "has_previous", "photos", "description", "user_correction"]
    private let allowedHeaders: Set<String> = ["Content-Type", "X-App-Secret", "X-Device-Id"]

    private func fullPlan() -> HairPlan {
        HairPlan.make(from: OnboardingAnswers(values: [
            "concern": "temples", "sex": "male", "birthYear": "1990", "onset": "years",
            "family": "yes", "hairType": "straight", "washes": "4", "care": "massage", "rhythm": "4"
        ]))
    }

    private func demoAnalysis() throws -> HairAnalysis {
        let url = try XCTUnwrap(Bundle.main.url(forResource: "DemoHairCheck", withExtension: "json"))
        return try JSONDecoder().decode(HairAnalysis.self, from: Data(contentsOf: url))
    }

    @MainActor
    func testHairCheckSendsOnlyTheDataSheetFields() async throws {
        // Voller Stand auf dem Gerät: früherer Check und eine Behandlung. Beides darf nicht mitgehen.
        let container = try ModelContainer(for: HairCheck.self, Treatment.self, CareLog.self,
                                           configurations: ModelConfiguration(isStoredInMemoryOnly: true))
        let previous = HairCheck(date: .now.addingTimeInterval(-86_400 * 30), photo: nil, analysis: try demoAnalysis())
        let treatment = Treatment(name: "Geheimes Mittel \(UUID().uuidString)", start: .now.addingTimeInterval(-86_400 * 60))
        container.mainContext.insert(previous)
        container.mainContext.insert(treatment)

        var context = AppRecipe.analysisContext(plan: fullPlan(), previous: previous, treatments: [treatment])
        context["description"] = "Sind das Schuppen?"
        let photos = (0..<3).map { _ in Data((0..<64).map { _ in UInt8.random(in: 0...255) }) }
        _ = try? await client().analyze(HairAnalysis.self, imagesJPEG: photos, context: context)

        let recorded = try XCTUnwrap(Recorder.requests.first, "keine Anfrage abgefangen")
        XCTAssertEqual(recorded.request.url?.host, "vermittler.example")
        XCTAssertEqual(recorded.request.url?.path, "/v1/analyze")
        XCTAssertEqual(recorded.request.httpMethod, "POST")
        let general: Set<String> = ["Accept", "Accept-Language", "Accept-Encoding", "User-Agent", "Content-Length"]
        let headers = Set((recorded.request.allHTTPHeaderFields ?? [:]).keys).subtracting(general)
        XCTAssertTrue(headers.isSubset(of: allowedHeaders), "Kopfzeilen außerhalb des Datenblatts: \(headers.subtracting(allowedHeaders))")

        let json = try XCTUnwrap(try JSONSerialization.jsonObject(with: recorded.body) as? [String: Any])
        XCTAssertEqual(Set(json.keys), allowedTopLevel)
        XCTAssertEqual((json["images"] as? [String])?.count, 3)
        let sent = try XCTUnwrap(json["context"] as? [String: String])
        XCTAssertTrue(Set(sent.keys).isSubset(of: allowedContext),
                      "Felder außerhalb des Datenblatts: \(Set(sent.keys).subtracting(allowedContext))")
        XCTAssertEqual(sent["has_previous"], "yes")

        // Nichts aus Behandlungen oder früheren Werten steht irgendwo in der Anfrage.
        let text = String(decoding: recorded.body, as: UTF8.self)
        XCTAssertFalse(text.contains("Geheimes Mittel"), "Behandlungen bleiben auf dem iPhone")
        let previousComment = try XCTUnwrap(previous.analysis?.zones.first?.comment)
        XCTAssertFalse(previousComment.isEmpty)
        XCTAssertFalse(text.contains(previousComment), "frühere Einschätzungen bleiben auf dem iPhone")
    }

    func testContextWithoutPlanCarriesOnlyPhotoOrder() {
        XCTAssertEqual(Set(AppRecipe.analysisContext(plan: nil, previous: nil).keys), ["photos"])
    }
}
