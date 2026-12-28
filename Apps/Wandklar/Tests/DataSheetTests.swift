import XCTest
import SwiftData
import PhotoCore
@testable import Wandklar

/// Prüft das Datenblatt (APP.md) am gebauten Stand: Jede Anfrage, die Wandklar ins Netz schickt, wird hier
/// abgefangen statt gesendet und Feld für Feld mit der erlaubten Liste verglichen. Nichts verlässt den Test-Simulator.
/// Vorlage: Apps/GainPlate/Tests/DataSheetTests.swift.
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
        if let service = AppRecipe.config.aiService { AIConsent.give(for: service) }
    }

    override func tearDown() {
        AIConsent.withdraw()
        super.tearDown()
    }

    private func client() -> AnalysisClient {
        let config = URLSessionConfiguration.ephemeral
        config.protocolClasses = [Recorder.self]
        return AnalysisClient(appID: AppRecipe.appID,
                              proxy: ProxyConfig(baseURL: URL(string: "https://vermittler.example")!, sharedSecret: "test-secret"),
                              consentService: AppRecipe.config.aiService,
                              session: URLSession(configuration: config))
    }

    /// Erlaubte Felder laut Datenblatt.
    private let allowedTopLevel: Set<String> = ["app", "locale", "region", "context", "images", "services"]
    private let allowedContext: Set<String> = ["description", "user_question", "housing", "sensitive", "room", "user_correction"]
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

    func testFirstPhotoSendsOnlyTheDataSheetFields() async throws {
        var context = AppRecipe.scanConfig(spot: nil).context()
        context["description"] = "hinter dem Schrank \(UUID().uuidString)"
        _ = try? await client().analyze(MoldAnalysis.self, imagesJPEG: [image, image], context: context)
        let sent = try checkAnalysisRequest(expectImages: 2)
        XCTAssertNil(sent["room"])
        XCTAssertNil(sent["previous_area"])
    }

    func testRecheckAddsOnlyTheRoom() async throws {
        let container = try ModelContainer(for: Spot.self, SpotCheck.self, ClimateReading.self,
                                           configurations: ModelConfiguration(isStoredInMemoryOnly: true))
        let modelContext = ModelContext(container)
        let spot = Spot(room: .bathroom, label: "Fuge bei Familie Muster", kind: .mold)
        modelContext.insert(spot)
        let demo = try JSONDecoder().decode(MoldAnalysis.self, from: Data(contentsOf: XCTUnwrap(
            Bundle.main.url(forResource: "DemoMold", withExtension: "json"))))
        let check = SpotCheck(analysis: demo, photo: nil)
        modelContext.insert(check)
        check.spot = spot
        var context = AppRecipe.scanConfig(spot: spot).context()
        context["user_question"] = "Muss ich das melden?"
        _ = try? await client().analyze(MoldAnalysis.self, imagesJPEG: [image], context: context)
        let sent = try checkAnalysisRequest(expectImages: 1)
        XCTAssertEqual(sent["room"], "bathroom")
        // Die alte Fläche geht nicht mit: Sie würde die neue Schätzung in ihre Richtung ziehen.
        XCTAssertNil(sent["previous_area"])
        // Die eigene Bezeichnung der Stelle und Messwerte vom Hygrometer gehen nie mit.
        XCTAssertFalse(sent.values.contains { $0.contains("Muster") })
    }

    /// Der Aufbau ist derselbe wie in der App: Der Dienst, dem zugestimmt wurde, geht als `services` mit.
    func testServicesNameTheConsentedServiceOnly() async throws {
        let service = try XCTUnwrap(AppRecipe.config.aiService)
        _ = try? await client().analyze(MoldAnalysis.self, imagesJPEG: [image], context: [:])
        let body = try XCTUnwrap(Recorder.requests.first?.body)
        let json = try XCTUnwrap(try JSONSerialization.jsonObject(with: body) as? [String: Any])
        XCTAssertEqual(json["services"] as? [String], [service.id])
        Recorder.requests = []
        AIConsent.withdraw()
        _ = try? await client().analyze(MoldAnalysis.self, imagesJPEG: [image], context: ["description": UUID().uuidString])
        XCTAssertTrue(Recorder.requests.isEmpty)
    }

    /// N8: Bei gesperrter Anleitung geht die Entscheidung mit, ohne Angaben über den Haushalt.
    func testQuestionCarriesTheDecision() async throws {
        let demo = try JSONDecoder().decode(MoldAnalysis.self, from: Data(contentsOf: XCTUnwrap(
            Bundle.main.url(forResource: "DemoMold", withExtension: "json"))))
        let note = AskNote()
        let config = AppRecipe.scanConfig(spot: nil, note: note)
        XCTAssertNil(config.context()[AskNote.contextKey])
        note.text = RemovalDecision(.init(analysis: demo, sensitive: true)).noteForAI
        var context = config.context()
        context["user_question"] = "Kann ich das selbst entfernen? \(UUID().uuidString)"
        _ = try? await client().analyze(MoldAnalysis.self, imagesJPEG: [image], context: context)
        let sent = try checkAnalysisRequest(expectImages: 1)
        let text = try XCTUnwrap(sent[AskNote.contextKey])
        XCTAssertTrue(text.contains("no do-it-yourself removal"))
        XCTAssertLessThanOrEqual(text.count, 300)
        for word in ["child", "asthma", "pregnan", "household"] { XCTAssertFalse(text.lowercased().contains(word)) }
    }

    func testContextFromAnswersHasOnlyHousingAndSensitive() {
        let answers = OnboardingAnswers(values: ["housing": "rent", "household": "kids,lungs", "city": "Wien"])
        let context = AppRecipe.context(answers: answers)
        XCTAssertTrue(Set(context.keys).isSubset(of: ["housing", "sensitive"]))
        XCTAssertFalse(context.values.contains { $0.contains("Wien") })
    }
}
