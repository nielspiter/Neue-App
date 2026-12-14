import XCTest
import PhotoCore
@testable import Pendelplan

/// Prüft das Datenblatt (APP.md) am gebauten Stand: Jede Anfrage an den Vermittlungs-Dienst wird abgefangen statt
/// gesendet und Feld für Feld verglichen. Erlaubt: Fotos, Sprache und Land (setzt der Kern), heutiges Datum.
/// Nie: Namen, Plan, Ausgaben, Kinder-Infos. Vorlage: Apps/Wandklar/Tests/DataSheetTests.swift.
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
        return AnalysisClient(appID: AppRecipe.appID,
                              proxy: ProxyConfig(baseURL: URL(string: "https://vermittler.example")!, sharedSecret: "test-secret"),
                              session: URLSession(configuration: config))
    }

    func testDocumentPhotoSendsOnlyDataSheetFields() async throws {
        let context = AppRecipe.scanConfig().context()
        XCTAssertEqual(Set(context.keys), AppRecipe.dataSheetContextKeys)
        let image = Data((0..<64).map { _ in UInt8.random(in: 0...255) })
        _ = try? await client().analyze(DocumentAnalysis.self, imagesJPEG: [image, image], context: context)

        let recorded = try XCTUnwrap(Recorder.requests.first, "keine Anfrage abgefangen")
        XCTAssertEqual(recorded.request.url?.path, "/v1/analyze")
        let general: Set<String> = ["Accept", "Accept-Language", "Accept-Encoding", "User-Agent", "Content-Length"]
        let headers = Set((recorded.request.allHTTPHeaderFields ?? [:]).keys).subtracting(general)
        XCTAssertTrue(headers.isSubset(of: ["Content-Type", "X-App-Secret", "X-Device-Id"]), "\(headers)")

        let json = try XCTUnwrap(try JSONSerialization.jsonObject(with: recorded.body) as? [String: Any])
        XCTAssertEqual(Set(json.keys), ["app", "locale", "region", "context", "images"])
        XCTAssertEqual(json["app"] as? String, "pendelplan")
        XCTAssertEqual((json["images"] as? [String])?.count, 2)
        let sent = try XCTUnwrap(json["context"] as? [String: String])
        XCTAssertTrue(Set(sent.keys).isSubset(of: AppRecipe.dataSheetContextKeys), "\(sent.keys)")
        XCTAssertNotNil(CivilDay(iso: sent["today"] ?? ""), "Datum im Format JJJJ-MM-TT")
    }

    /// Namen, Plan, Ausgaben und Kinder-Infos fließen nie in die Angaben für die Auswertung.
    @MainActor
    func testStoredDataNeverReachesContext() {
        let folder = FileManager.default.temporaryDirectory.appendingPathComponent(UUID().uuidString, isDirectory: true)
        defer { try? FileManager.default.removeItem(at: folder) }
        let store = DataStore(folder: folder, holidayFile: nil)
        store.replace(with: ScreenshotSupport.demoData(today: CivilDay(2027, 3, 1)))
        let context = AppRecipe.scanConfig().context()
        let values = context.values.joined(separator: " ")
        for word in ["Jana", "Leo", "Mia", "Sonnenblume", "Weber"] {
            XCTAssertFalse(values.contains(word), word)
        }
        XCTAssertEqual(Set(context.keys), ["today"])
    }
}
