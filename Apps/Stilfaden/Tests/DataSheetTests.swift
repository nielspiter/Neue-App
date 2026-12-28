import XCTest
import PhotoCore
@testable import Stilfaden

/// Prüft das Datenblatt (APP.md) am gebauten Stand (Muster GainPlate, A17): Jede Anfrage, die Stilfaden ins Netz schickt,
/// wird hier abgefangen statt gesendet und Feld für Feld mit der erlaubten Liste verglichen. Nichts verlässt den Simulator.
final class DataSheetTests: XCTestCase {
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
        return AnalysisClient(appID: "outfit",
                              proxy: ProxyConfig(baseURL: URL(string: "https://vermittler.example")!, sharedSecret: "test-secret"),
                              session: URLSession(configuration: config))
    }

    /// Erlaubte Felder laut Datenblatt in APP.md.
    private let allowedTopLevel: Set<String> = ["app", "locale", "region", "context", "images"]
    private let allowedContext: Set<String> = ["mode", "occasion", "weather", "style", "colors", "goal", "wardrobe", "wardrobe_b", "wardrobe_c", "wardrobe_d",
                                               "wardrobe_e", "description", "note", "corrections", "question", "previous"]
    private let allowedHeaders: Set<String> = ["Content-Type", "X-App-Secret", "X-Device-Id"]

    private func sentContext(expectImages: Int) throws -> [String: String] {
        let recorded = try XCTUnwrap(Recorder.requests.first, "keine Anfrage abgefangen")
        XCTAssertEqual(recorded.request.url?.host, "vermittler.example")
        let general: Set<String> = ["Accept", "Accept-Language", "Accept-Encoding", "User-Agent", "Content-Length"]
        let headers = Set((recorded.request.allHTTPHeaderFields ?? [:]).keys).subtracting(general)
        XCTAssertTrue(headers.isSubset(of: allowedHeaders), "Kopfzeilen außerhalb des Datenblatts: \(headers.subtracting(allowedHeaders))")
        let json = try XCTUnwrap(try JSONSerialization.jsonObject(with: recorded.body) as? [String: Any])
        XCTAssertEqual(Set(json.keys), allowedTopLevel)
        XCTAssertEqual((json["images"] as? [String])?.count, expectImages)
        let context = try XCTUnwrap(json["context"] as? [String: String])
        XCTAssertTrue(Set(context.keys).isSubset(of: allowedContext), "Felder außerhalb des Datenblatts: \(Set(context.keys).subtracting(allowedContext))")
        return context
    }

    @MainActor
    func testOutfitCheckSendsOnlyDataSheetFields() async throws {
        let answers = OnboardingAnswers(values: ["style": "casual", "colors": "neutral,earth", "goal": "wear_more", "closet": "medium"])
        var context = AppRecipe.scanConfig(mode: .outfit, answers: answers, occasion: .work, weather: .cold,
                                           wardrobe: ["Weiße Bluse", "Helle Jeans"]).context()
        context["corrections"] = "Piece 1 (Bluse) is: Weiße Bluse, top, Weiß"
        context["question"] = "Was würdest du tauschen?"
        context["previous"] = "Frisch und hell."
        let image = Data((0..<64).map { _ in UInt8.random(in: 0...255) })
        _ = try? await client().analyze(OutfitAnalysis.self, imagesJPEG: [image], context: context)
        let sent = try sentContext(expectImages: 1)
        XCTAssertEqual(sent["mode"], "outfit")
        XCTAssertEqual(sent["wardrobe"], "Weiße Bluse, Helle Jeans")
        XCTAssertNil(sent["closet"], "Schrankgröße steht nicht im Datenblatt")
    }

    @MainActor
    func testBuyCheckSendsNamesButNoPricesOrWears() {
        let context = AppRecipe.scanConfig(mode: .buy, answers: OnboardingAnswers(), occasion: .casual, weather: .mild,
                                           wardrobe: ["Schwarze Jeans"]).context()
        XCTAssertEqual(context["mode"], "buy")
        XCTAssertTrue(Set(context.keys).isSubset(of: allowedContext))
        XCTAssertFalse(context.values.contains { $0.contains("€") }, "keine Preise")
    }
}
