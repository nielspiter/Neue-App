import XCTest
import SwiftData
import PhotoCore
@testable import Fangbuch

/// Prüft das Datenblatt (APP.md) am gebauten Stand: Jede Anfrage, die Fangbuch an den Vermittler schickt, wird hier
/// abgefangen statt gesendet und Feld für Feld mit der erlaubten Liste verglichen. Nichts verlässt den Test-Simulator.
/// Vorlage: Apps/Rotstift/Tests/DataSheetTests.swift. Das Wetter (Apples Wetterdienst, ungefährer Ort) läuft
/// nicht über diesen Weg; es steht getrennt im Datenblatt.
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
        return AnalysisClient(appID: AppRecipe.appID,
                              proxy: ProxyConfig(baseURL: URL(string: "https://vermittler.example")!, sharedSecret: "test-secret"),
                              session: URLSession(configuration: config))
    }

    /// Erlaubte Felder laut Datenblatt.
    private let allowedTopLevel: Set<String> = ["app", "locale", "region", "context", "images"]
    private let allowedContext: Set<String> = ["state", "targets", "description"]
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

    private let image = Data((0..<64).map { _ in UInt8.random(in: 0...255) })

    func testCatchPhotoSendsOnlyTheDataSheetFields() async throws {
        // Gewässer, Köder, Vereinsregel und Fangbuch liegen auf dem iPhone bereit und dürfen nicht mitgehen.
        UserDefaults.standard.set("Geheimer Weiher \(UUID().uuidString)", forKey: WaterView.waterKey)
        let profile = AnglerProfile(region: .by, targets: [.pike, .zander], baits: [.softbait])
        var context = AppRecipe.scanConfig(profile: profile).context()
        context["description"] = "Im Kescher fotografiert"
        _ = try? await client().analyze(CatchAnalysis.self, imagesJPEG: [image, image], context: context)
        let sent = try checkAnalysisRequest(expectImages: 2)
        XCTAssertEqual(sent["state"], FishingRegion.by.promptValue)
        XCTAssertEqual(sent["targets"], "pike, zander")
        XCTAssertFalse(sent.values.contains { $0.contains("Weiher") }, "Gewässername geht nie mit")
        XCTAssertFalse(sent.values.contains { $0.contains("softbait") }, "Köder geht nie mit")
    }

    func testProfileContextHasOnlyStateAndTargets() {
        let profile = AnglerProfile(region: .other, targets: [], baits: [.worm, .boilie])
        XCTAssertEqual(Set(profile.context().keys), ["state"])
        XCTAssertTrue(Set(AppRecipe.scanConfig(profile: profile).context().keys).isSubset(of: ["state", "targets"]))
    }
}
