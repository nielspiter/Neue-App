import XCTest
import PhotoCore
@testable import GainPlate

/// Prüft das Datenblatt (APP.md) am gebauten Stand: Jede Anfrage, die GainPlate ins Netz schickt, wird hier
/// abgefangen statt gesendet und Feld für Feld mit der erlaubten Liste verglichen. Nichts verlässt den Test-Simulator.
final class DataSheetTests: XCTestCase {
    /// Fängt Anfragen ab und antwortet mit einer festen Antwort.
    final class Recorder: URLProtocol {
        static var requests: [(request: URLRequest, body: Data)] = []
        static var answer = Data("{}".utf8)
        static var status = 400

        override class func canInit(with request: URLRequest) -> Bool { true }
        override class func canonicalRequest(for request: URLRequest) -> URLRequest { request }

        override func startLoading() {
            Self.requests.append((request, Self.readBody(request)))
            let response = HTTPURLResponse(url: request.url!, statusCode: Self.status, httpVersion: nil, headerFields: nil)!
            client?.urlProtocol(self, didReceive: response, cacheStoragePolicy: .notAllowed)
            client?.urlProtocol(self, didLoad: Self.answer)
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
        Recorder.status = 400
        Recorder.answer = Data("{}".utf8)
    }

    private func client() -> AnalysisClient {
        let config = URLSessionConfiguration.ephemeral
        config.protocolClasses = [Recorder.self]
        return AnalysisClient(appID: "gainplate",
                              proxy: ProxyConfig(baseURL: URL(string: "https://vermittler.example")!, sharedSecret: "test-secret"),
                              session: URLSession(configuration: config))
    }

    /// Erlaubte Felder laut Datenblatt.
    private let allowedTopLevel: Set<String> = ["app", "locale", "region", "context", "images"]
    private let allowedContext: Set<String> = ["remaining_kcal", "remaining_protein", "description", "input", "user_correction",
                                               "scan_kind"]
    private let allowedHeaders: Set<String> = ["Content-Type", "X-App-Secret", "X-Device-Id"]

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
        XCTAssertEqual(Set(json.keys), allowedTopLevel, file: file, line: line)
        XCTAssertEqual((json["images"] as? [String])?.count, expectImages, file: file, line: line)
        let context = try XCTUnwrap(json["context"] as? [String: String], file: file, line: line)
        XCTAssertTrue(Set(context.keys).isSubset(of: allowedContext), "Felder außerhalb des Datenblatts: \(Set(context.keys).subtracting(allowedContext))", file: file, line: line)
        return context
    }

    func testPhotoAnalysisSendsOnlyTheDataSheetFields() async throws {
        let image = Data((0..<64).map { _ in UInt8.random(in: 0...255) })
        var context = Recipe.analysisContext(remainingKcal: 1340.6, remainingProtein: 52.2)
        context["description"] = "mit Butter gebraten \(UUID().uuidString)"
        _ = try? await client().analyze(MealAnalysis.self, imageJPEG: image, context: context)
        let sent = try checkAnalysisRequest(expectImages: 1)
        XCTAssertEqual(sent["remaining_kcal"], "1340", "gerundet")
        XCTAssertEqual(sent["remaining_protein"], "52")
        XCTAssertNil(sent["input"])
    }

    func testTextEstimateSendsNoPhotoAndOnlyTheDataSheetFields() async throws {
        let context = Recipe.analysisContext(remainingKcal: 900, remainingProtein: 40, isText: true)
        _ = try? await client().analyze(MealAnalysis.self, text: "2 Scheiben Brot mit Käse \(UUID().uuidString)", context: context)
        let sent = try checkAnalysisRequest(expectImages: 0)
        XCTAssertEqual(sent["input"], "text")
        XCTAssertEqual(sent["description"]?.hasPrefix("2 Scheiben Brot"), true)
    }

    func testAnalysisContextCarriesNoBodyData() {
        // Gewicht, Alter, Größe, Ziel und Tagebuch haben im Zusammenhang keinen Platz (Datenblatt: „Nicht gesendet“).
        for isText in [false, true] {
            let keys = Set(Recipe.analysisContext(remainingKcal: 500, remainingProtein: 20, isText: isText).keys)
            XCTAssertTrue(keys.isSubset(of: ["remaining_kcal", "remaining_protein", "input"]))
        }
    }

    func testPhotoModesSendOnlyTheirKind() async throws {
        // Speisekarte, Packungen, Rezept (Entscheidung 30.11.2026): nur die Art, beim Text dazu `input = text`.
        for mode in PhotoMode.allCases {
            XCTAssertEqual(Recipe.analysisContext(mode: mode), ["scan_kind": mode.rawValue])
            XCTAssertEqual(Recipe.analysisContext(mode: mode, isText: true), ["scan_kind": mode.rawValue, "input": "text"])
            XCTAssertEqual(Recipe.scanConfig(mode: mode).context(), ["scan_kind": mode.rawValue])
        }
        let context = Recipe.analysisContext(mode: .recipe, isText: true)
        _ = try? await client().analyze(MealAnalysis.self, text: "Chili für 4 \(UUID().uuidString)", context: context)
        let sent = try checkAnalysisRequest(expectImages: 0)
        XCTAssertEqual(sent["scan_kind"], "recipe")
        XCTAssertNil(sent["remaining_kcal"])
    }

    func testRecipeLinkSendsOnlyTheCleanedAddress() async throws {
        // Gericht aus Link (Entscheidung 2.12.2026): nur die Adresse ohne Anfrage-Teil, kein Bild, keine Tageswerte.
        let id: String = UUID().uuidString
        let pasted = "https://www.example.org/rezepte/linsen-curry-\(id)?uid=42#oben"
        let message = try XCTUnwrap(RecipeLink.message(from: pasted))
        _ = try? await client().analyze(MealAnalysis.self, text: message, context: RecipeLink.analysisContext())
        let sent = try checkAnalysisRequest(expectImages: 0)
        XCTAssertEqual(sent["scan_kind"], "recipe_link")
        XCTAssertEqual(sent["input"], "text")
        XCTAssertEqual(sent["description"], "https://www.example.org/rezepte/linsen-curry-\(id)")
        XCTAssertNil(sent["remaining_kcal"])
        XCTAssertNil(sent["remaining_protein"])
    }

    func testFoodSearchSendsOnlyTermCountryAndAppName() async throws {
        URLProtocol.registerClass(Recorder.self)
        defer { URLProtocol.unregisterClass(Recorder.self) }
        Recorder.status = 200
        Recorder.answer = Data(#"{"products":[]}"#.utf8)
        _ = try? await OpenFoodFacts.search("Skyr", language: "de", region: "DE")
        XCTAssertFalse(Recorder.requests.isEmpty, "keine Anfrage abgefangen")
        let allowedQuery: Set<String> = ["search_terms", "search_simple", "action", "json", "sort_by", "page_size", "fields",
                                         "tagtype_0", "tag_contains_0", "tag_0"]
        // Neue Suche (D19): nur Suchwort (mit Land), Sprachen, Anzahl und Felder.
        let allowedFast: Set<String> = ["q", "langs", "page_size", "fields"]
        for recorded in Recorder.requests {
            let host: String? = recorded.request.url?.host
            XCTAssertTrue(host == "world.openfoodfacts.org" || host == "search.openfoodfacts.org", "\(host ?? "")")
            let items = URLComponents(url: recorded.request.url!, resolvingAgainstBaseURL: false)?.queryItems ?? []
            if host == "search.openfoodfacts.org" {
                XCTAssertTrue(Set(items.map(\.name)).isSubset(of: allowedFast))
                XCTAssertTrue(items.first { $0.name == "q" }?.value?.hasPrefix("Skyr") ?? false)
            } else {
                XCTAssertTrue(Set(items.map(\.name)).isSubset(of: allowedQuery))
                XCTAssertEqual(items.first { $0.name == "search_terms" }?.value, "Skyr")
            }
            let headers = recorded.request.allHTTPHeaderFields ?? [:]
            XCTAssertEqual(headers["User-Agent"], "GainPlate/1.0 (iOS)")
            XCTAssertNil(headers["X-Device-Id"])
            XCTAssertNil(headers["X-App-Secret"])
            XCTAssertTrue(recorded.body.isEmpty, "Suche schickt keinen Inhalt mit")
        }
    }

    func testBarcodeLookupSendsOnlyTheNumber() async throws {
        URLProtocol.registerClass(Recorder.self)
        defer { URLProtocol.unregisterClass(Recorder.self) }
        Recorder.status = 200
        Recorder.answer = Data(#"{"status":0}"#.utf8)
        _ = try? await OpenFoodFacts.product(code: "4008400402222", language: "de")
        let recorded = try XCTUnwrap(Recorder.requests.first)
        XCTAssertEqual(recorded.request.url?.host, "world.openfoodfacts.org")
        XCTAssertEqual(recorded.request.url?.path, "/api/v2/product/4008400402222.json")
        let names = Set((URLComponents(url: recorded.request.url!, resolvingAgainstBaseURL: false)?.queryItems ?? []).map(\.name))
        XCTAssertEqual(names, ["fields"])
        XCTAssertNil(recorded.request.allHTTPHeaderFields?["X-Device-Id"])
    }
}
