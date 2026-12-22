import XCTest
import PhotoCore
@testable import Fundwert

/// Prüft das Datenblatt (APP.md, Messlatte A17) am gebauten Stand: Jede Anfrage, die Fundwert zur Auswertung schickt,
/// wird hier abgefangen statt gesendet und Feld für Feld mit der erlaubten Liste verglichen.
/// Nichts verlässt den Test-Simulator.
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

    private func client(_ appID: String) -> AnalysisClient {
        let config = URLSessionConfiguration.ephemeral
        config.protocolClasses = [Recorder.self]
        return AnalysisClient(appID: appID,
                              proxy: ProxyConfig(baseURL: URL(string: "https://vermittler.example")!, sharedSecret: "test-secret"),
                              session: URLSession(configuration: config))
    }

    /// Erlaubte Felder laut Datenblatt.
    private let allowedTopLevel: Set<String> = ["app", "locale", "region", "context", "images"]
    private let antiqueContext: Set<String> = ["situation", "description", "flea_market", "mark_lookup", "owner_facts", "user_question"]
    private let furnitureContext: Set<String> = ["photos", "skill", "goal", "preferred_channels", "description"]
    private let allowedHeaders: Set<String> = ["Content-Type", "X-App-Secret", "X-Device-Id"]

    private let allAnswers = OnboardingAnswers(values: ["situation": "flea", "goal": "sell", "age": "30", "name": "Erika"])

    private func checkRequest(app: String, allowedContext: Set<String>, images: Int,
                              file: StaticString = #filePath, line: UInt = #line) throws -> [String: String] {
        let recorded = try XCTUnwrap(Recorder.requests.last, "keine Anfrage abgefangen", file: file, line: line)
        XCTAssertEqual(recorded.request.url?.host, "vermittler.example", file: file, line: line)
        XCTAssertEqual(recorded.request.httpMethod, "POST", file: file, line: line)
        // Allgemeine Kopfzeilen, die das iPhone jeder Anfrage beilegt, zählen nicht als Daten der App.
        let general: Set<String> = ["Accept", "Accept-Language", "Accept-Encoding", "User-Agent", "Content-Length"]
        let headers = Set((recorded.request.allHTTPHeaderFields ?? [:]).keys).subtracting(general)
        XCTAssertTrue(headers.isSubset(of: allowedHeaders), "Kopfzeilen außerhalb des Datenblatts: \(headers.subtracting(allowedHeaders))", file: file, line: line)
        let json = try XCTUnwrap(try JSONSerialization.jsonObject(with: recorded.body) as? [String: Any], file: file, line: line)
        XCTAssertTrue(Set(json.keys).isSubset(of: allowedTopLevel), "\(Set(json.keys).subtracting(allowedTopLevel))", file: file, line: line)
        XCTAssertEqual(json["app"] as? String, app, file: file, line: line)
        XCTAssertEqual((json["images"] as? [String])?.count, images, file: file, line: line)
        let context = (json["context"] as? [String: String]) ?? [:]
        XCTAssertTrue(Set(context.keys).isSubset(of: allowedContext), "Felder außerhalb des Datenblatts: \(Set(context.keys).subtracting(allowedContext))", file: file, line: line)
        return context
    }

    private func photo() -> Data { Data((0..<64).map { _ in UInt8.random(in: 0...255) }) }

    func testScanContextsStayWithinTheDataSheet() {
        for (price, mark) in [(0.0, false), (45.0, false), (0.0, true)] {
            let context = AppRecipe.scanConfig(answers: allAnswers, askingPrice: price, markLookup: mark).context()
            XCTAssertTrue(Set(context.keys).isSubset(of: antiqueContext), "\(context.keys)")
            // Der Stand-Preis bleibt auf dem Gerät.
            XCTAssertFalse(context.values.contains { $0.contains("45") }, "Stand-Preis darf nicht mitgehen")
            XCTAssertEqual(context["mark_lookup"] != nil, mark)
            XCTAssertEqual(context["flea_market"] != nil, price > 0)
        }
        let furniture = FurnitureRecipe.scanConfig(answers: allAnswers, knownFacts: "").context()
        XCTAssertTrue(Set(furniture.keys).isSubset(of: furnitureContext), "\(furniture.keys)")
    }

    func testFleaScanRequestSendsOnlyDataSheetFields() async throws {
        let context = AppRecipe.scanConfig(answers: allAnswers, askingPrice: 45).context()
        _ = try? await client(AppRecipe.appID).analyze(AntiqueAnalysis.self, imagesJPEG: [photo(), photo()], context: context)
        let sent = try checkRequest(app: "antique", allowedContext: antiqueContext, images: 2)
        XCTAssertEqual(sent["flea_market"], "yes")
        XCTAssertNil(sent["asking_price"])
    }

    func testQuestionSendsOnlyQuestionAndOwnFacts() async throws {
        let context = AskSheet.requestContext(question: "Wie reinige ich das?", ownerFacts: "Marke: Krone")
        XCTAssertEqual(Set(context.keys), ["user_question", "owner_facts"])
        XCTAssertEqual(Set(AskSheet.requestContext(question: "Wie alt?", ownerFacts: "").keys), ["user_question"])
        _ = try? await client(AppRecipe.appID).analyze(AntiqueAnalysis.self, imagesJPEG: [photo()], context: context)
        let sent = try checkRequest(app: "antique", allowedContext: antiqueContext, images: 1)
        XCTAssertEqual(sent["user_question"], "Wie reinige ich das?")
    }

    func testFurnitureRequestSendsOnlyDataSheetFields() async throws {
        let context = FurnitureRecipe.scanConfig(answers: allAnswers, knownFacts: "Stempel unter der Platte").context()
        _ = try? await client("furniture").analyze(FurnitureAppraisal.self, imagesJPEG: [photo()], context: context)
        let sent = try checkRequest(app: "furniture", allowedContext: furnitureContext, images: 1)
        XCTAssertEqual(sent["description"], "Stempel unter der Platte")
    }

    /// „Verkaufte Stücke ansehen“: eBay bekommt nur den Suchbegriff, keine Werte, Preise oder Kennungen.
    func testSoldItemsLinkCarriesOnlyTheSearchTerm() throws {
        var analysis = try XCTUnwrap(Bundle.main.url(forResource: "DemoFind", withExtension: "json")
            .flatMap { try? JSONDecoder().decode(AntiqueAnalysis.self, from: Data(contentsOf: $0)) })
        analysis.searchQuery = "Deckelvase Porzellan"
        let url = try XCTUnwrap(SoldItems.url(for: analysis, region: "DE"))
        XCTAssertEqual(url.host, "www.ebay.de")
        let items = URLComponents(url: url, resolvingAgainstBaseURL: false)?.queryItems ?? []
        XCTAssertEqual(Set(items.map(\.name)), ["_nkw", "LH_Sold", "LH_Complete"])
        XCTAssertEqual(items.first { $0.name == "_nkw" }?.value, "Deckelvase Porzellan")
        // „Ähnliche Bilder suchen“: nur der Suchbegriff als Text, kein Foto.
        let similar = try XCTUnwrap(SoldItems.similarImagesURL(for: analysis))
        XCTAssertEqual(similar.host, "www.google.com")
        let similarItems = URLComponents(url: similar, resolvingAgainstBaseURL: false)?.queryItems ?? []
        XCTAssertEqual(Set(similarItems.map(\.name)), ["q", "tbm"])
    }
}
