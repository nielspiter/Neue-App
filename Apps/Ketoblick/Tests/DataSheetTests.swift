import XCTest
import PhotoCore
@testable import Ketoblick

/// Prüft das Datenblatt (APP.md) am gebauten Stand: Jede Anfrage, die Ketoblick ins Netz schickt, wird hier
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
    }

    private func client() -> AnalysisClient {
        let config = URLSessionConfiguration.ephemeral
        config.protocolClasses = [Recorder.self]
        return AnalysisClient(appID: "keto",
                              proxy: ProxyConfig(baseURL: URL(string: "https://vermittler.example")!, sharedSecret: "test-secret"),
                              session: URLSession(configuration: config))
    }

    /// Erlaubte Felder laut Datenblatt (APP.md).
    private let allowedTopLevel: Set<String> = ["app", "locale", "region", "context", "images"]
    private let allowedContext: Set<String> = ["remaining_net_carbs", "style", "avoid", "meal_text", "description", "user_correction"]
    private let allowedHeaders: Set<String> = ["Content-Type", "X-App-Secret", "X-Device-Id"]

    private func plan() -> KetoPlan {
        KetoPlan.make(from: OnboardingAnswers(values: [
            "goal": "lose", "style": "strict", "sex": "female", "birthYear": "1985", "height": "168", "weight": "80",
            "activity": "medium", "sglt2": "no", "insulin": "no", "pressure": "yes", "pregnant": "no", "edHistory": "yes"
        ]))
    }

    private func checkAnalysisRequest(expectImages: Int, file: StaticString = #filePath, line: UInt = #line) throws -> [String: String] {
        let recorded = try XCTUnwrap(Recorder.requests.first, "keine Anfrage abgefangen", file: file, line: line)
        XCTAssertEqual(recorded.request.url?.host, "vermittler.example", file: file, line: line)
        XCTAssertEqual(recorded.request.url?.path, "/v1/analyze", file: file, line: line)
        XCTAssertEqual(recorded.request.httpMethod, "POST", file: file, line: line)
        // Allgemeine Kopfzeilen, die das iPhone jeder Anfrage beilegt, zählen nicht als Daten der App.
        let general: Set<String> = ["Accept", "Accept-Language", "Accept-Encoding", "User-Agent", "Content-Length"]
        let headers = Set((recorded.request.allHTTPHeaderFields ?? [:]).keys).subtracting(general)
        XCTAssertTrue(headers.isSubset(of: allowedHeaders), "Kopfzeilen außerhalb des Datenblatts: \(headers.subtracting(allowedHeaders))", file: file, line: line)
        let json = try XCTUnwrap(try JSONSerialization.jsonObject(with: recorded.body) as? [String: Any], file: file, line: line)
        XCTAssertTrue(Set(json.keys).isSubset(of: allowedTopLevel), "Felder außerhalb des Datenblatts: \(Set(json.keys).subtracting(allowedTopLevel))", file: file, line: line)
        XCTAssertEqual(json["app"] as? String, "keto", file: file, line: line)
        XCTAssertEqual((json["images"] as? [String])?.count, expectImages, file: file, line: line)
        let context = try XCTUnwrap(json["context"] as? [String: String], file: file, line: line)
        XCTAssertTrue(Set(context.keys).isSubset(of: allowedContext), "Felder außerhalb des Datenblatts: \(Set(context.keys).subtracting(allowedContext))", file: file, line: line)
        return context
    }

    func testPhotoAnalysisSendsOnlyTheDataSheetFields() async throws {
        let image = Data((0..<64).map { _ in UInt8.random(in: 0...255) })
        var context = Recipe.scanConfig(remainingNetCarbs: 12.6, plan: plan()).context()
        context["description"] = "mit Sahnesoße \(UUID().uuidString)"
        _ = try? await client().analyze(KetoAnalysis.self, imageJPEG: image, context: context)
        let sent = try checkAnalysisRequest(expectImages: 1)
        XCTAssertEqual(sent["remaining_net_carbs"], "13", "nur der gerundete Rest")
        XCTAssertEqual(sent["style"], "strict")
        XCTAssertNil(sent["meal_text"])
    }

    func testDescribedMealSendsOnlyTheSentenceAndPlaceholder() async throws {
        let long = String(repeating: "Schnitzel mit Pommes ", count: 30)
        let context = Recipe.scanConfig(remainingNetCarbs: -5, plan: plan(), mealText: long).context()
        let placeholder = Data((0..<64).map { _ in UInt8.random(in: 0...255) })
        _ = try? await client().analyze(KetoAnalysis.self, imageJPEG: placeholder, context: context)
        let sent = try checkAnalysisRequest(expectImages: 1)
        XCTAssertEqual(sent["meal_text"]?.count, 280, "Satz auf 280 Zeichen gekürzt")
        XCTAssertEqual(sent["remaining_net_carbs"], "0", "nie negativ")
    }

    func testContextCarriesNoBodyOrHealthData() {
        // Gewicht, Größe, Alter, Geschlecht, Medikamente, Schwangerschaft, Essstörung und Tagebuch: „Nicht übertragen“.
        for mealText in [nil, "Salat mit Ei"] {
            let keys = Set(Recipe.scanConfig(remainingNetCarbs: 20, plan: plan(), mealText: mealText).context().keys)
            XCTAssertTrue(keys.isSubset(of: ["remaining_net_carbs", "style", "avoid", "meal_text"]), "\(keys)")
            let values = Recipe.scanConfig(remainingNetCarbs: 20, plan: plan(), mealText: mealText).context().values.joined(separator: " ")
            for secret in ["80", "168", "1985", "female"] {
                XCTAssertFalse(values.contains(secret), "Körperangabe \(secret) im Zusammenhang")
            }
        }
    }
}
