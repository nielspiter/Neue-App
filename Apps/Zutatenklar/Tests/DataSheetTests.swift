import XCTest
import PhotoCore
@testable import Zutatenklar

/// Prüft das Datenblatt (APP.md) am gebauten Stand: Jede Anfrage, die Zutatenklar ins Netz schickt, wird hier
/// abgefangen statt gesendet und Feld für Feld mit der erlaubten Liste verglichen. Nichts verlässt den Test-Simulator.
/// Besonders wichtig: Das Prüfprofil (Religion bzw. Ernährungsweise) und die Einstufung gehen nie mit.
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

    private let allowedTopLevel: Set<String> = ["app", "locale", "region", "context", "images"]
    private let allowedHeaders: Set<String> = ["Content-Type", "X-App-Secret", "X-Device-Id"]

    private func checkRequest(app: String, expectImages: Int, file: StaticString = #filePath, line: UInt = #line) throws -> (json: [String: Any], context: [String: String], raw: String) {
        let recorded = try XCTUnwrap(Recorder.requests.first, "keine Anfrage abgefangen", file: file, line: line)
        XCTAssertEqual(recorded.request.url?.host, "vermittler.example", file: file, line: line)
        XCTAssertEqual(recorded.request.url?.path, "/v1/analyze", file: file, line: line)
        let general: Set<String> = ["Accept", "Accept-Language", "Accept-Encoding", "User-Agent", "Content-Length"]
        let headers = Set((recorded.request.allHTTPHeaderFields ?? [:]).keys).subtracting(general)
        XCTAssertTrue(headers.isSubset(of: allowedHeaders), "Kopfzeilen außerhalb des Datenblatts: \(headers.subtracting(allowedHeaders))", file: file, line: line)
        let json = try XCTUnwrap(try JSONSerialization.jsonObject(with: recorded.body) as? [String: Any], file: file, line: line)
        XCTAssertEqual(Set(json.keys), allowedTopLevel, file: file, line: line)
        XCTAssertEqual(json["app"] as? String, app, file: file, line: line)
        XCTAssertEqual((json["images"] as? [String])?.count, expectImages, file: file, line: line)
        let context = try XCTUnwrap(json["context"] as? [String: String], file: file, line: line)
        return (json, context, String(decoding: recorded.body, as: UTF8.self))
    }

    /// Foto der Zutatenliste: nur Bilder, Sprache, Region; kein Zusammenhang, also auch kein Profil.
    func testPhotoCheckSendsOnlyPhotosLanguageAndRegion() async throws {
        let images = (0..<3).map { _ in Data((0..<64).map { _ in UInt8.random(in: 0...255) }) }
        let context = AppRecipe.scanConfig().context()
        XCTAssertTrue(context.isEmpty, "Datenblatt: mit dem Foto geht kein Zusammenhang mit")
        _ = try? await client().analyze(LabelReading.self, imagesJPEG: images, context: context)
        let sent = try checkRequest(app: AppRecipe.appID, expectImages: 3)
        XCTAssertTrue(sent.context.isEmpty)
    }

    /// Nachfragen zu einer Zutat: kein Foto, nur Frage und Zutaten-Zusammenfassung, nie Profil oder Einstufung.
    func testFollowUpSendsNoPhotoNoProfileNoVerdict() async throws {
        UserDefaults.standard.set("halal,kosher", forKey: DietProfile.dietsKey)
        UserDefaults.standard.set("strict;alcohol=avoid", forKey: DietProfile.strictKey)
        defer {
            UserDefaults.standard.removeObject(forKey: DietProfile.dietsKey)
            UserDefaults.standard.removeObject(forKey: DietProfile.strictKey)
        }
        let url = try XCTUnwrap(Bundle.main.url(forResource: "DemoLabel", withExtension: "json"))
        let reading = try JSONDecoder().decode(LabelReading.self, from: Data(contentsOf: url)).cleaned
        let ingredient = try XCTUnwrap(reading.ingredients.first)
        let question = "Woraus wird das gemacht? \(UUID().uuidString)"
        _ = try? await client().followUp(IngredientAnswer.self, question: question,
                                         previousResult: IngredientQuestion.summary(for: ingredient, reading: reading),
                                         recipeID: IngredientQuestion.recipeID)
        let sent = try checkRequest(app: IngredientQuestion.recipeID, expectImages: 0)
        XCTAssertEqual(Set(sent.context.keys), ["user_question", "previous_result"])
        XCTAssertEqual(sent.context["user_question"], question)
        XCTAssertLessThanOrEqual(sent.context["previous_result"]?.count ?? 0, 2000)
        // Nur die Inhalte prüfen; der Rezeptname "halal-frage" im Feld "app" ist kein Profil.
        let lower = sent.context.values.joined(separator: " ").lowercased()
        for word in ["halal", "kosher", "koscher", "strict", "streng", "alcohol=", "verdict", "conflicts", "unclear",
                     T("product.fits").lowercased(), T("verdict.conflicts").lowercased()] {
            XCTAssertFalse(lower.contains(word), "Profil oder Einstufung in der Anfrage: \(word)")
        }
    }

    /// Nachfragen ohne Guthaben getestet: eigener Teil (Zusammenfassung, Versand, Auswertung der Antwort) mit fester Antwort.
    func testFollowUpAnswerIsReadAndNeedsAreTolerant() async throws {
        Recorder.status = 200
        Recorder.answer = Data(#"{"result":{"answer":"Gelatine wird meist aus Schwein oder Rind gewonnen.","needs":"maker"}}"#.utf8)
        let ingredient = ReadIngredient(printed: "Gelatine \(UUID().uuidString)", name: "Gelatine", eNumber: "E441", source: .animalUnspecified,
                                        sourceStated: false, alcohol: false, note: "")
        var reading = try XCTUnwrap(DemoData.reading())
        reading.ingredients = [ingredient]
        let reply = try await client().followUp(IngredientAnswer.self, question: "Von welchem Tier?",
                                                previousResult: IngredientQuestion.summary(for: ingredient, reading: reading),
                                                recipeID: IngredientQuestion.recipeID)
        XCTAssertEqual(reply.needs, .maker)
        XCTAssertTrue(reply.answer.hasPrefix("Gelatine"))
        // Unbekannter Wert für "needs" bricht nichts.
        let odd = try JSONDecoder().decode(IngredientAnswer.self, from: Data(#"{"answer":"x","needs":"irgendwas"}"#.utf8))
        XCTAssertEqual(odd.needs, IngredientAnswer.Needs.none)
    }

    /// Die fünf Testzutaten aus SOLL.md: Die Zusammenfassung nennt jeweils genau diese Zutat und bleibt unter 2.000 Zeichen.
    func testFollowUpSummaryForTheFiveTestIngredients() throws {
        let reading = try XCTUnwrap(DemoData.reading())
        for name in ["Gelatine", "Mono- und Diglyceride von Speisefettsäuren", "Aroma (mit Alkohol)", "Karmin", "Lab"] {
            let ingredient = DemoData.guess(name)
            let summary = IngredientQuestion.summary(for: ingredient, reading: reading)
            XCTAssertTrue(summary.contains(ingredient.printed), name)
            XCTAssertLessThanOrEqual(summary.count, 2000)
        }
    }
}
