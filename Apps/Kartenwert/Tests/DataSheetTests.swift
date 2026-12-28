import XCTest
import PhotoCore
@testable import Kartenwert

/// Prüft das Datenblatt (APP.md) am gebauten Stand: Jede Anfrage, die Kartenwert ins Netz schickt (Auswertung über den
/// Vermittler und Marktpreis-Abfragen bei den drei Karten-Datenbanken), wird hier abgefangen statt gesendet und
/// Feld für Feld mit der erlaubten Liste verglichen. Nichts verlässt den Test-Simulator (Messlatte A17).
final class DataSheetTests: XCTestCase {
    /// Fängt Anfragen ab und antwortet mit einer festen Antwort.
    final class Recorder: URLProtocol {
        static var requests: [(request: URLRequest, body: Data)] = []
        static var answer = Data("{}".utf8)
        static var status = 400
        /// Gesetzt: Die Anfrage kommt gar nicht erst an.
        static var failure: URLError?

        override class func canInit(with request: URLRequest) -> Bool { true }
        override class func canonicalRequest(for request: URLRequest) -> URLRequest { request }

        override func startLoading() {
            Self.requests.append((request, Self.readBody(request)))
            if let failure = Self.failure {
                client?.urlProtocol(self, didFailWithError: failure)
                return
            }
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
        Recorder.failure = nil
        Recorder.answer = Data("{}".utf8)
    }

    private func session() -> URLSession {
        let config = URLSessionConfiguration.ephemeral
        config.protocolClasses = [Recorder.self]
        return URLSession(configuration: config)
    }

    private func client() -> AnalysisClient {
        AnalysisClient(appID: AppRecipe.appID,
                       proxy: ProxyConfig(baseURL: URL(string: "https://vermittler.example")!, sharedSecret: "test-secret"),
                       session: session())
    }

    /// Erlaubte Felder laut Datenblatt.
    private let allowedTopLevel: Set<String> = ["app", "locale", "region", "context", "images"]
    private let allowedContext: Set<String> = ["collects", "goal", "description"]
    private let allowedHeaders: Set<String> = ["Content-Type", "X-App-Secret", "X-Device-Id"]
    private let general: Set<String> = ["Accept", "Accept-Language", "Accept-Encoding", "User-Agent", "Content-Length"]

    func testScanContextCarriesOnlyQuestionnaireAnswers() {
        let answers = OnboardingAnswers(values: ["collects": "game cards,sports cards,mixed", "goal": "sell"])
        let context = AppRecipe.scanConfig(answers: answers).context()
        XCTAssertTrue(Set(context.keys).isSubset(of: ["collects", "goal"]), "Sammlung, Kaufpreise oder Ordner gehören nicht in die Auswertung")
        XCTAssertEqual(context["collects"], "game cards, sports cards")
        XCTAssertEqual(context["goal"], "selling some cards")
    }

    func testPhotoAnalysisSendsOnlyTheDataSheetFields() async throws {
        let images = (0..<2).map { _ in Data((0..<64).map { _ in UInt8.random(in: 0...255) }) }
        var context = AppRecipe.scanConfig(answers: OnboardingAnswers(values: ["collects": "game cards", "goal": "value"])).context()
        context["description"] = "Karte aus Opas Kiste \(UUID().uuidString)"
        _ = try? await client().analyze(CardAnalysis.self, imagesJPEG: images, context: context)

        let recorded = try XCTUnwrap(Recorder.requests.first, "keine Anfrage abgefangen")
        XCTAssertEqual(Recorder.requests.count, 1)
        XCTAssertEqual(recorded.request.url?.host, "vermittler.example")
        XCTAssertEqual(recorded.request.url?.path, "/v1/analyze")
        XCTAssertEqual(recorded.request.httpMethod, "POST")
        let headers = Set((recorded.request.allHTTPHeaderFields ?? [:]).keys).subtracting(general)
        XCTAssertTrue(headers.isSubset(of: allowedHeaders), "Kopfzeilen außerhalb des Datenblatts: \(headers.subtracting(allowedHeaders))")
        let json = try XCTUnwrap(try JSONSerialization.jsonObject(with: recorded.body) as? [String: Any])
        XCTAssertEqual(Set(json.keys), allowedTopLevel)
        XCTAssertEqual((json["images"] as? [String])?.count, 2)
        let sent = try XCTUnwrap(json["context"] as? [String: String])
        XCTAssertTrue(Set(sent.keys).isSubset(of: allowedContext), "Felder außerhalb des Datenblatts: \(Set(sent.keys).subtracting(allowedContext))")
    }

    /// Marktpreis-Abfragen: nur Kartenname, Set-Kürzel, Nummer und Sprache, nur an die jeweilige Datenbank, ohne Inhalt und ohne Kennungen.
    private func checkLookups(host: String, allowedQuery: Set<String>, allowedValues: Set<String>, file: StaticString = #filePath, line: UInt = #line) {
        XCTAssertFalse(Recorder.requests.isEmpty, "keine Anfrage abgefangen", file: file, line: line)
        for recorded in Recorder.requests {
            let url = recorded.request.url!
            XCTAssertEqual(url.host, host, file: file, line: line)
            XCTAssertEqual(url.scheme, "https", file: file, line: line)
            XCTAssertEqual(recorded.request.httpMethod ?? "GET", "GET", file: file, line: line)
            XCTAssertTrue(recorded.body.isEmpty, "Abfrage schickt keinen Inhalt mit", file: file, line: line)
            let items = URLComponents(url: url, resolvingAgainstBaseURL: false)?.queryItems ?? []
            XCTAssertTrue(Set(items.map(\.name)).isSubset(of: allowedQuery), "Abfrage-Felder: \(items.map(\.name))", file: file, line: line)
            for item in items {
                let value = (item.value ?? "").replacingOccurrences(of: "eq:", with: "")
                XCTAssertTrue(allowedValues.contains(value), "unerwarteter Wert: \(value)", file: file, line: line)
            }
            let headers = recorded.request.allHTTPHeaderFields ?? [:]
            XCTAssertTrue(Set(headers.keys).isSubset(of: general), "Kopfzeilen: \(headers.keys)", file: file, line: line)
            XCTAssertNil(headers["X-Device-Id"], file: file, line: line)
            XCTAssertNil(headers["X-App-Secret"], file: file, line: line)
        }
    }

    private func facts(game: CardGame, name: String, setCode: String, number: String) -> CardFacts {
        CardFacts(name: "Gedruckter Name", nameEn: name, game: game.rawValue, setName: "Set", setCode: setCode,
                  number: number, rarity: "", variant: "", language: "English", year: "")
    }

    func testMagicLookupSendsOnlyNameSetAndNumber() async {
        _ = await LivePrices.fetch(for: facts(game: .magic, name: "Lightning Bolt", setCode: "M10", number: "146"), currency: "EUR", session: session())
        checkLookups(host: "api.scryfall.com", allowedQuery: [], allowedValues: [])
        XCTAssertEqual(Recorder.requests.map { $0.request.url!.path }, ["/cards/m10/146"])

        Recorder.requests = []
        _ = await LivePrices.fetch(for: facts(game: .magic, name: "Lightning Bolt", setCode: "", number: "146"), currency: "EUR", session: session())
        checkLookups(host: "api.scryfall.com", allowedQuery: ["q", "unique"], allowedValues: ["!\"Lightning Bolt\" cn:146", "prints"])
        XCTAssertEqual(Recorder.requests.map { $0.request.url!.path }, ["/cards/search"])
    }

    func testPokemonLookupSendsOnlyTheName() async {
        Recorder.status = 200
        Recorder.answer = Data(#"[{"id":"sv03-125","localId":"125"}]"#.utf8)
        _ = await LivePrices.fetch(for: facts(game: .pokemon, name: "Charizard ex", setCode: "SV03", number: "125/197"), currency: "EUR", session: session())
        checkLookups(host: "api.tcgdex.net", allowedQuery: ["name"], allowedValues: ["Charizard ex"])
        for recorded in Recorder.requests {
            let path = recorded.request.url!.path
            XCTAssertTrue(path == "/v2/en/cards" || path == "/v2/en/cards/sv03-125", "Pfad: \(path)")
        }
    }

    func testYugiohLookupSendsOnlyTheName() async {
        _ = await LivePrices.fetch(for: facts(game: .yugioh, name: "Dark Magician", setCode: "LOB", number: "LOB-EN005"), currency: "EUR", session: session())
        checkLookups(host: "db.ygoprodeck.com", allowedQuery: ["name"], allowedValues: ["Dark Magician"])
    }

    /// „Nichts gefunden“ sagt nur eine Datenbank, die geantwortet hat.
    func testOnlyAnAnswerCountsAsASearch() async {
        let cards = [facts(game: .magic, name: "Lightning Bolt", setCode: "M10", number: "146"),
                     facts(game: .pokemon, name: "Charizard ex", setCode: "SV03", number: "125/197"),
                     facts(game: .yugioh, name: "Dark Magician", setCode: "LOB", number: "LOB-EN005")]
        func answers() async -> [LiveAnswer] {
            var result: [LiveAnswer] = []
            for card in cards { result.append(await LivePrices.fetch(for: card, currency: "EUR", session: session())) }
            return result
        }
        for status in [400, 404] {
            Recorder.status = status
            let found = await answers()
            XCTAssertEqual(found, [.nothing, .nothing, .nothing], "\(status)")
        }
        for status in [429, 500, 503] {
            Recorder.status = status
            let found = await answers()
            XCTAssertEqual(found, [.offline, .offline, .offline], "\(status)")
        }
        Recorder.status = 200
        Recorder.answer = Data("<html>Anmelden</html>".utf8)
        let login = await answers()
        XCTAssertEqual(login, [.offline, .offline, .offline], "Anmeldeseite eines WLANs")
        Recorder.failure = URLError(.notConnectedToInternet)
        let offline = await answers()
        XCTAssertEqual(offline, [.offline, .offline, .offline])
    }

    func testNoLookupForOtherGamesOrCurrencies() async {
        _ = await LivePrices.fetch(for: facts(game: .sports, name: "Rookie", setCode: "", number: "1"), currency: "EUR", session: session())
        _ = await LivePrices.fetch(for: facts(game: .magic, name: "Lightning Bolt", setCode: "M10", number: "146"), currency: "USD", session: session())
        XCTAssertTrue(Recorder.requests.isEmpty, "Ohne unterstütztes Spiel und Euro geht nichts ins Netz")
    }
}
