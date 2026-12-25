import XCTest
import PhotoCore
@testable import Gruenteller

/// Prüft das Datenblatt (APP.md) am gebauten Stand: Jede Anfrage, die Grünteller ins Netz schickt, wird hier
/// abgefangen statt gesendet und Feld für Feld mit der erlaubten Liste verglichen. Nichts verlässt den Test-Simulator.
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
        return AnalysisClient(appID: "vegan",
                              proxy: ProxyConfig(baseURL: URL(string: "https://vermittler.example")!, sharedSecret: "test-secret"),
                              session: URLSession(configuration: config))
    }

    /// Erlaubte Felder laut Datenblatt.
    private let allowedTopLevel: Set<String> = ["app", "locale", "region", "context", "images"]
    private let allowedContext: Set<String> = ["focus", "supplements", "description"]
    private let allowedHeaders: Set<String> = ["Content-Type", "X-App-Secret", "X-Device-Id"]

    private func checkAnalysisRequest(expectImages: Int, file: StaticString = #filePath, line: UInt = #line) throws -> [String: String] {
        let recorded = try XCTUnwrap(Recorder.requests.first, "keine Anfrage abgefangen", file: file, line: line)
        XCTAssertEqual(Recorder.requests.count, 1, "genau eine Anfrage je Auswertung", file: file, line: line)
        XCTAssertEqual(recorded.request.url?.host, "vermittler.example", file: file, line: line)
        XCTAssertEqual(recorded.request.url?.path, "/v1/analyze", file: file, line: line)
        XCTAssertEqual(recorded.request.httpMethod, "POST", file: file, line: line)
        // Allgemeine Kopfzeilen, die das iPhone jeder Anfrage beilegt, zählen nicht als Daten der App.
        let general: Set<String> = ["Accept", "Accept-Language", "Accept-Encoding", "User-Agent", "Content-Length"]
        let headers = Set((recorded.request.allHTTPHeaderFields ?? [:]).keys).subtracting(general)
        XCTAssertTrue(headers.isSubset(of: allowedHeaders), "Kopfzeilen außerhalb des Datenblatts: \(headers.subtracting(allowedHeaders))", file: file, line: line)
        let json = try XCTUnwrap(try JSONSerialization.jsonObject(with: recorded.body) as? [String: Any], file: file, line: line)
        XCTAssertEqual(Set(json.keys), allowedTopLevel, file: file, line: line)
        XCTAssertEqual(json["app"] as? String, "vegan", file: file, line: line)
        XCTAssertEqual((json["images"] as? [String])?.count, expectImages, file: file, line: line)
        let context = try XCTUnwrap(json["context"] as? [String: String], file: file, line: line)
        XCTAssertTrue(Set(context.keys).isSubset(of: allowedContext), "Felder außerhalb des Datenblatts: \(Set(context.keys).subtracting(allowedContext))", file: file, line: line)
        return context
    }

    /// Foto-Auswertung mit allem, was die App mitgeben kann: Lücken, Präparate und eine eigene Beschreibung.
    func testPhotoAnalysisSendsOnlyTheDataSheetFields() async throws {
        let image = Data((0..<64).map { _ in UInt8.random(in: 0...255) })
        var context = AppRecipe.scanConfig(focus: [.iodine, .calcium], supplements: [.b12]).context()
        context["description"] = "mit Hafermilch \(UUID().uuidString)"
        _ = try? await client().analyze(PlateAnalysis.self, imageJPEG: image, context: context)
        let sent = try checkAnalysisRequest(expectImages: 1)
        XCTAssertEqual(sent["focus"], "iodine, calcium")
        XCTAssertEqual(sent["supplements"], "b12")
        XCTAssertEqual(sent["description"]?.hasPrefix("mit Hafermilch"), true)
    }

    func testUpToFourPhotosAndNothingElse() async throws {
        let images = (0..<4).map { _ in Data((0..<64).map { _ in UInt8.random(in: 0...255) }) }
        let context = AppRecipe.scanConfig(focus: [], supplements: []).context()
        _ = try? await client().analyze(PlateAnalysis.self, imagesJPEG: images, context: context)
        let sent = try checkAnalysisRequest(expectImages: 4)
        XCTAssertTrue(sent.isEmpty, "ohne Lücken und Präparate geht kein Zusammenhang mit")
    }

    /// Gewicht, Alter, Geschlecht, Schwangerschaft, Verlauf und Einkaufsliste haben im Zusammenhang keinen Platz.
    func testScanContextCarriesOnlyNutrientAndSupplementNames() {
        let context = AppRecipe.scanConfig(focus: Nutrient.allCases, supplements: Supplement.allCases).context()
        XCTAssertEqual(Set(context.keys), ["focus", "supplements"])
        let words = Set((context.values.joined(separator: ", ")).components(separatedBy: ", "))
        let known = Set(Nutrient.allCases.map(\.rawValue) + Supplement.allCases.map(\.rawValue))
        XCTAssertTrue(words.isSubset(of: known), "nur Namen aus festen Listen, nichts Persönliches: \(words.subtracting(known))")
    }

    /// Eintragen ohne Foto rechnet nur mit der Tabelle auf dem Gerät und schickt nichts weg.
    func testQuickEntrySendsNothing() {
        URLProtocol.registerClass(Recorder.self)
        defer { URLProtocol.unregisterClass(Recorder.self) }
        let picks = QuickFoods.match("Haferbrei mit Sojadrink, Walnüssen und Banane").map { ($0, 1.0) }
        XCTAssertFalse(picks.isEmpty)
        _ = QuickFoods.total(picks)
        _ = QuickFoods.search("tofu")
        XCTAssertTrue(Recorder.requests.isEmpty, "Eintragen ohne Foto darf keine Anfrage senden")
    }
}
