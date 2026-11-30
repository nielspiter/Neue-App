import XCTest
import SwiftData
import PhotoCore
@testable import Habgut

/// Prüft das Datenblatt (APP.md, Messlatte A17) am gebauten Stand: Jede Anfrage, die Habgut zur Auswertung schickt,
/// wird hier abgefangen statt gesendet und Feld für Feld mit der erlaubten Liste verglichen.
/// Nichts verlässt den Test-Simulator. Muster: GainPlate und Fundwert.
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
        return AnalysisClient(appID: AppRecipe.appID,
                              proxy: ProxyConfig(baseURL: URL(string: "https://vermittler.example")!, sharedSecret: "test-secret"),
                              session: URLSession(configuration: config))
    }

    /// Erlaubte Felder laut Datenblatt in APP.md.
    private let allowedTopLevel: Set<String> = ["app", "locale", "region", "context", "images"]
    private let allowedContext: Set<String> = ["room", "known_items", "description", "user_correction"]
    private let allowedHeaders: Set<String> = ["Content-Type", "X-App-Secret", "X-Device-Id"]

    private func photo() -> Data { Data((0..<64).map { _ in UInt8.random(in: 0...255) }) }

    /// Ein Raum mit allem, was nie hinausgehen darf: Kaufpreis, Seriennummer, Notiz, Beleg, eigener Raumname.
    private var keep: ModelContext?

    private func furnishedRoom() throws -> Room {
        let container = try ModelContainer(for: Room.self, Item.self, ItemPhoto.self,
                                           configurations: ModelConfiguration(isStoredInMemoryOnly: true))
        let context = ModelContext(container)
        keep = context
        let room = Room(kind: .living, name: "Omas Wohnzimmer")
        context.insert(room)
        let tv = Item(name: "Fernseher", category: .electronics)
        tv.purchasePrice = 849
        tv.serial = "SN-55X-0042"
        tv.note = "Schlüssel im Tresor"
        tv.receipt = Data([1, 2, 3])
        tv.ownNewValue = 999
        context.insert(tv)
        tv.room = room
        return room
    }

    func testScanContextStaysWithinTheDataSheet() throws {
        Household.insured = 45_000
        defer { Household.insured = 0 }
        let room = try furnishedRoom()
        for target in [nil, room] {
            let context = AppRecipe.scanConfig(room: target).context()
            XCTAssertTrue(Set(context.keys).isSubset(of: allowedContext), "\(context.keys)")
            let joined = context.values.joined(separator: " ")
            for secret in ["849", "SN-55X", "Tresor", "999", "45000", "45.000", "Omas"] {
                XCTAssertFalse(joined.contains(secret), "\(secret) darf nicht mitgehen: \(joined)")
            }
        }
        let withRoom = AppRecipe.scanConfig(room: room).context()
        XCTAssertEqual(withRoom["room"], RoomKind.living.aiName, "Raumart, nicht der eigene Raumname")
        XCTAssertEqual(withRoom["known_items"], "Fernseher")
        XCTAssertLessThanOrEqual(withRoom["known_items"]?.count ?? 0, 280)
        XCTAssertTrue(AppRecipe.context(answers: OnboardingAnswers(values: ["rooms": "living", "insured": "45000"])).isEmpty,
                      "Antworten aus dem Fragebogen gehen nicht mit")
    }

    func testRoomScanRequestSendsOnlyDataSheetFields() async throws {
        var context = AppRecipe.scanConfig(room: try furnishedRoom()).context()
        context["description"] = "Regal links fehlt auf dem Foto"
        _ = try? await client().analyze(InventoryAnalysis.self, imagesJPEG: [photo(), photo()], context: context)
        let recorded = try XCTUnwrap(Recorder.requests.last, "keine Anfrage abgefangen")
        XCTAssertEqual(recorded.request.url?.host, "vermittler.example")
        XCTAssertEqual(recorded.request.httpMethod, "POST")
        // Allgemeine Kopfzeilen, die das iPhone jeder Anfrage beilegt, zählen nicht als Daten der App.
        let general: Set<String> = ["Accept", "Accept-Language", "Accept-Encoding", "User-Agent", "Content-Length"]
        let headers = Set((recorded.request.allHTTPHeaderFields ?? [:]).keys).subtracting(general)
        XCTAssertTrue(headers.isSubset(of: allowedHeaders), "Kopfzeilen außerhalb des Datenblatts: \(headers.subtracting(allowedHeaders))")
        let json = try XCTUnwrap(try JSONSerialization.jsonObject(with: recorded.body) as? [String: Any])
        XCTAssertTrue(Set(json.keys).isSubset(of: allowedTopLevel), "\(Set(json.keys).subtracting(allowedTopLevel))")
        XCTAssertEqual(json["app"] as? String, "inventory")
        XCTAssertEqual((json["images"] as? [String])?.count, 2, "nur die Raumfotos, kein Beleg")
        let sent = (json["context"] as? [String: String]) ?? [:]
        XCTAssertTrue(Set(sent.keys).isSubset(of: allowedContext), "Felder außerhalb des Datenblatts: \(Set(sent.keys).subtracting(allowedContext))")
        XCTAssertEqual(sent["description"], "Regal links fehlt auf dem Foto")
        let body = String(decoding: recorded.body, as: UTF8.self)
        for secret in ["SN-55X", "Tresor", "Omas"] { XCTAssertFalse(body.contains(secret), secret) }
    }

    /// Belege liest Habgut auf dem iPhone (Texterkennung des Systems): dabei geht keine Anfrage hinaus.
    func testReceiptReadingStaysOnDevice() {
        _ = ReceiptReader.parse(lines: ["Elektromarkt GmbH", "Fernseher 55 Zoll", "SUMME EUR 849,00", "12.03.2025"])
        XCTAssertTrue(Recorder.requests.isEmpty)
    }
}
