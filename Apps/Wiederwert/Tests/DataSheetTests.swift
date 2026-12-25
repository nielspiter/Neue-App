import XCTest
import PhotoCore
@testable import Wiederwert

/// Prüft das Datenblatt (APP.md) am gebauten Stand (Muster GainPlate): Jede Anfrage, die Wiederwert ins Netz schickt,
/// wird hier abgefangen statt gesendet und Feld für Feld mit der erlaubten Liste verglichen. Nichts verlässt den Simulator.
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
        return AnalysisClient(appID: "resale",
                              proxy: ProxyConfig(baseURL: URL(string: "https://vermittler.example")!, sharedSecret: "test-secret"),
                              session: URLSession(configuration: config))
    }

    /// Erlaubte Felder laut Datenblatt.
    private let allowedTopLevel: Set<String> = ["app", "locale", "region", "context", "images"]
    private let allowedContext: Set<String> = ["mode", "preferred_markets", "goal", "description", "user_correction", "user_question"]
    private let allowedHeaders: Set<String> = ["Content-Type", "X-App-Secret", "X-Device-Id"]

    /// Wie der Kern-Ablauf den Zusammenhang baut: Fragebogen-Angaben plus optionaler Text und Ergänzung.
    private func scanContext(_ answers: OnboardingAnswers, offer: Bool = false) -> [String: String] {
        var context = AppRecipe.scanConfig(answers: answers, checkingOffer: offer).context()
        context["description"] = "Wollpullover, kaum getragen \(UUID().uuidString)"
        context["user_correction"] = "Größe: M"
        return context
    }

    private func checkRequest(expectImages: Int, file: StaticString = #filePath, line: UInt = #line) throws -> [String: String] {
        XCTAssertEqual(Recorder.requests.count, 1, "genau eine Anfrage je Auswertung", file: file, line: line)
        let recorded = try XCTUnwrap(Recorder.requests.first, "keine Anfrage abgefangen", file: file, line: line)
        XCTAssertEqual(recorded.request.url?.host, "vermittler.example", file: file, line: line)
        XCTAssertEqual(recorded.request.url?.path, "/v1/analyze", file: file, line: line)
        XCTAssertEqual(recorded.request.httpMethod, "POST", file: file, line: line)
        // Allgemeine Kopfzeilen, die das iPhone jeder Anfrage beilegt, zählen nicht als Daten der App.
        let general: Set<String> = ["Accept", "Accept-Language", "Accept-Encoding", "User-Agent", "Content-Length"]
        let headers = Set((recorded.request.allHTTPHeaderFields ?? [:]).keys).subtracting(general)
        XCTAssertTrue(headers.isSubset(of: allowedHeaders), "Kopfzeilen außerhalb des Datenblatts: \(headers.subtracting(allowedHeaders))", file: file, line: line)
        let json = try XCTUnwrap(try JSONSerialization.jsonObject(with: recorded.body) as? [String: Any], file: file, line: line)
        XCTAssertEqual(Set(json.keys), allowedTopLevel, file: file, line: line)
        XCTAssertEqual((json["images"] as? [String])?.count, expectImages, file: file, line: line)
        let context = try XCTUnwrap(json["context"] as? [String: String], file: file, line: line)
        XCTAssertTrue(Set(context.keys).isSubset(of: allowedContext), "Felder außerhalb des Datenblatts: \(Set(context.keys).subtracting(allowedContext))", file: file, line: line)
        return context
    }

    private func photo() -> Data { Data((0..<64).map { _ in UInt8.random(in: 0...255) }) }

    func testItemScanSendsOnlyTheDataSheetFields() async throws {
        let answers = OnboardingAnswers(values: ["markets": "vinted,ebay", "goal": "quick", "age": "30", "name": "Test"])
        _ = try? await client().analyze(ResaleAnalysis.self, imagesJPEG: [photo(), photo(), photo()], context: scanContext(answers))
        let sent = try checkRequest(expectImages: 3)
        XCTAssertEqual(sent["preferred_markets"], "vinted, ebay")
        XCTAssertEqual(sent["goal"], "sell quickly")
        XCTAssertNil(sent["mode"])
        XCTAssertEqual(sent["user_correction"], "Größe: M")
    }

    func testOfferCheckSendsOnlyTheDataSheetFields() async throws {
        _ = try? await client().analyze(ResaleAnalysis.self, imagesJPEG: [photo()], context: scanContext(OnboardingAnswers(), offer: true))
        let sent = try checkRequest(expectImages: 1)
        XCTAssertEqual(sent["mode"], "check_offer")
        XCTAssertNil(sent["preferred_markets"], "ohne Angabe im Fragebogen nichts mitsenden")
    }

    /// Fragebogen-Antworten außer Marktplätzen und Ziel (z. B. Alter) und gespeicherte Teile, Preise, Einnahmen
    /// haben im Zusammenhang keinen Platz (Datenblatt: „Nicht übertragen“).
    func testScanContextCarriesOnlyMarketsGoalAndMode() {
        let answers = OnboardingAnswers(values: ["markets": "none", "goal": "patient", "age": "30", "savings": "200"])
        for offer in [false, true] {
            let keys = Set(AppRecipe.scanConfig(answers: answers, checkingOffer: offer).context().keys)
            XCTAssertTrue(keys.isSubset(of: ["mode", "preferred_markets", "goal"]), "\(keys)")
            XCTAssertNil(AppRecipe.scanConfig(answers: answers).context()["preferred_markets"], "„keine“ wird nicht gesendet")
        }
    }

    /// Der Vergleich mit verkauften Artikeln öffnet nur eine Webseite, und das erst auf Tipp. Der Suchbegriff enthält
    /// nur belegte Angaben des Teils, nichts aus dem Stapel, keine Preise.
    func testSoldSearchUsesOnlyBackedFactsOfTheItem() throws {
        let url = try XCTUnwrap(Bundle.main.url(forResource: "DemoItem", withExtension: "json"))
        let demo = try JSONDecoder().decode(ResaleAnalysis.self, from: Data(contentsOf: url))
        let query = Selling.soldSearchQuery(demo)
        XCTAssertFalse(query.isEmpty)
        XCTAssertFalse(query.contains("€"))
        XCTAssertNil(query.range(of: #"\d+[,.]\d{2}"#, options: .regularExpression), "keine Preise im Suchbegriff")
    }
}
