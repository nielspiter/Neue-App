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
        /// Antwort je Pfad; ist etwas eingetragen, kennt die Datenbank alles andere nicht (404).
        static var pages: [String: Data] = [:]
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
            let page = Self.pages[request.url!.path]
            let status = Self.pages.isEmpty ? Self.status : page == nil ? 404 : 200
            let response = HTTPURLResponse(url: request.url!, statusCode: status, httpVersion: nil, headerFields: nil)!
            client?.urlProtocol(self, didReceive: response, cacheStoragePolicy: .notAllowed)
            client?.urlProtocol(self, didLoad: page ?? Self.answer)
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
        Recorder.pages = [:]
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

    /// Nach der Begrüßung geht es ohne Fragen zum ersten Foto: Was niemand beantwortet hat, wird auch nicht mitgeschickt.
    func testSkippedQuestionsSendNothing() {
        XCTAssertTrue(AppRecipe.scanConfig(answers: OnboardingAnswers(values: [:])).context().isEmpty)
        XCTAssertTrue(AppRecipe.coinScanConfig(answers: OnboardingAnswers(values: [:])).context().isEmpty)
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

    // MARK: Suche nur mit der Nummer

    /// „4/102“ ohne Namen: erst die Sets mit 102 Karten, darin die 4. Zur Datenbank gehen nur Set- und Kartenkennung.
    func testPokemonNumberAloneFindsTheCards() async {
        let sets = #"[{"id":"base1","cardCount":{"official":102}},{"id":"hgss4","cardCount":{"official":102}},{"id":"sv03","cardCount":{"official":197}}]"#
        func card(_ set: String) -> Data {
            Data(#"{"name":"Charizard","localId":"4","set":{"name":"\#(set)","cardCount":{"official":102}},"variants":{"holo":true}}"#.utf8)
        }
        Recorder.pages = [
            "/v2/en/sets": Data(sets.utf8),
            "/v2/en/sets/base1": Data(#"{"cards":[{"id":"base1-4","localId":"4"},{"id":"base1-40","localId":"40"}]}"#.utf8),
            "/v2/en/sets/hgss4": Data(#"{"cards":[{"id":"hgss4-4","localId":"4"}]}"#.utf8),
            "/v2/en/cards/base1-4": card("Base Set"),
            "/v2/en/cards/hgss4-4": card("Triumphant")
        ]
        let typed = PriceLookupView.facts(game: .pokemon, name: "", setCode: "", number: "4/102", foil: false)
        XCTAssertTrue(PriceLookupView.canSearch(typed))
        let answer = await LivePrices.lookup(typed, languages: ["de", "en"], session: session())
        guard case .several(let hits) = answer else { return XCTFail("\(answer)") }
        XCTAssertEqual(hits.map(\.facts.setName), ["Base Set", "Triumphant"])
        XCTAssertEqual(hits.first?.facts.number, "4/102")
        XCTAssertEqual(hits.first?.facts.language, "", "Die Nummer sagt nichts über die Sprache der Karte")
        checkLookups(host: "api.tcgdex.net", allowedQuery: [], allowedValues: [])
        XCTAssertEqual(Set(Recorder.requests.map { $0.request.url!.path }), Set(Recorder.pages.keys))
    }

    func testMagicAndYugiohNumberAlone() async {
        Recorder.pages = ["/cards/m10/146": Data(#"{"name":"Lightning Bolt","set":"m10","set_name":"Magic 2010","collector_number":"146","finishes":["nonfoil"],"prices":{"eur":"1.50"}}"#.utf8)]
        let magic = await LivePrices.lookup(PriceLookupView.facts(game: .magic, name: "", setCode: "M10", number: "146", foil: false), session: session())
        guard case .found(let bolt) = magic else { return XCTFail("\(magic)") }
        XCTAssertEqual(bolt.facts.name, "Lightning Bolt")
        XCTAssertEqual(bolt.quote?.trend, 1.5)

        Recorder.requests = []
        Recorder.pages = [
            "/api/v7/cardsetsinfo.php": Data(#"{"name":"Karte X","set_code":"ABC-EN001"}"#.utf8),
            "/api/v7/cardinfo.php": Data(#"{"data":[{"name":"Karte X","card_sets":[{"set_name":"Set X","set_code":"ABC-EN001"}],"card_prices":[{"cardmarket_price":"2.00"}]}]}"#.utf8)
        ]
        let yugioh = await LivePrices.lookup(PriceLookupView.facts(game: .yugioh, name: "", setCode: "", number: "ABC-DE001", foil: false), session: session())
        guard case .found(let duel) = yugioh else { return XCTFail("\(yugioh)") }
        XCTAssertEqual(duel.facts.name, "Karte X")
        XCTAssertEqual(duel.facts.number, "ABC-DE001")
        checkLookups(host: "db.ygoprodeck.com", allowedQuery: ["setcode", "name"], allowedValues: ["ABC-EN001", "Karte X"])
    }

    /// Ohne Namen und ohne vollständige Nummer wird gar nicht gefragt.
    func testIncompleteNumberIsNotSent() async {
        for (game, number) in [(CardGame.pokemon, "4"), (.magic, "146"), (.yugioh, "005")] {
            let typed = PriceLookupView.facts(game: game, name: "", setCode: "", number: number, foil: false)
            XCTAssertFalse(PriceLookupView.canSearch(typed))
            let answer = await LivePrices.lookup(typed, session: session())
            XCTAssertEqual(answer, .nothing)
        }
        XCTAssertTrue(Recorder.requests.isEmpty)
        XCTAssertEqual(LivePrices.yugiohEnglishCode("lob-de005"), "LOB-EN005")
        XCTAssertEqual(LivePrices.yugiohEnglishCode("LOB-005"), "LOB-005")
    }

    /// Der Weg zum Kündigen steht in jeder Sprache auf der Bezahlseite, mit und ohne Gratis-Tage.
    func testPaywallNamesTheWayToCancel() throws {
        let words = ["de": "Abonnements", "en": "Subscriptions", "fr": "Abonnements", "es": "Suscripciones",
                     "it": "Abbonamenti", "pt": "Subscrições", "nl": "Abonnementen", "pl": "Subskrypcje"]
        for (code, word) in words {
            let path = try XCTUnwrap(Bundle.main.path(forResource: code, ofType: "lproj"), code)
            let bundle = try XCTUnwrap(Bundle(path: path), code)
            for key in ["paywall.renews", "paywall.plain.year", "paywall.plain.month"] {
                let text = bundle.localizedString(forKey: key, value: "FEHLT", table: nil)
                XCTAssertTrue(text.contains(word), "\(code) \(key): \(text)")
            }
        }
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

    // MARK: Preis nachsehen ohne Foto

    /// Eine Karte, wie TCGdex sie nennt.
    private func page(_ name: String, set: String, local: String, official: Int, trend: Double?) -> Data {
        let pricing = trend.map { #","pricing":{"cardmarket":{"unit":"EUR","trend":\#($0),"updated":"2026-12-24T00:00:00.000Z"}}"# } ?? ""
        return Data(#"{"name":"\#(name)","localId":"\#(local)","set":{"name":"\#(set)","cardCount":{"official":\#(official)}},"variants":{"holo":true}\#(pricing)}"#.utf8)
    }

    private func typed(_ name: String, _ number: String) -> CardFacts {
        PriceLookupView.facts(game: .pokemon, name: name, setCode: "", number: number, foil: false)
    }

    /// „Glurak“ mit Nummer: Der deutsche Name steht nur im deutschen Verzeichnis. Zur Datenbank gehen nur Name und Sprache.
    func testGermanPokemonNameFindsTheCard() async throws {
        Recorder.pages = [
            "/v2/en/cards": Data("[]".utf8),
            "/v2/de/cards": Data(#"[{"id":"base1-4","localId":"4"},{"id":"base4-4","localId":"4"},{"id":"sv03-125","localId":"125"}]"#.utf8),
            "/v2/de/cards/base1-4": page("Glurak", set: "Grundset", local: "4", official: 102, trend: 210.5),
            "/v2/de/cards/base4-4": page("Glurak", set: "Base Set 2", local: "4", official: 130, trend: 90)
        ]
        let answer = await LivePrices.lookup(typed("Glurak", "4/102"), languages: ["de", "en"], session: session())
        guard case .found(let hit) = answer else { return XCTFail("\(answer)") }
        XCTAssertEqual(hit.facts.name, "Glurak")
        XCTAssertEqual(hit.facts.setName, "Grundset")
        XCTAssertEqual(hit.facts.number, "4/102")
        XCTAssertEqual(hit.quote?.trend, 210.5)
        XCTAssertEqual(hit.quote?.source, "TCGdex")
        // Beim Auffrischen fragt die App wieder im deutschen Verzeichnis.
        XCTAssertEqual(hit.facts.lookupName, "Glurak")
        XCTAssertEqual(hit.facts.lookupLanguage, "de")
        checkLookups(host: "api.tcgdex.net", allowedQuery: ["name"], allowedValues: ["Glurak"])
        XCTAssertEqual(Set(Recorder.requests.map { $0.request.url!.path }), Set(Recorder.pages.keys))
    }

    /// Mehrere passende Karten: Die App fragt und nimmt nie still die erste.
    func testSeveralMatchesAreOffered() async {
        Recorder.pages = [
            "/v2/en/cards": Data("[]".utf8),
            "/v2/de/cards": Data(#"[{"id":"base1-4","localId":"4"},{"id":"base4-4","localId":"4"}]"#.utf8),
            "/v2/de/cards/base1-4": page("Glurak", set: "Grundset", local: "4", official: 102, trend: 210.5),
            "/v2/de/cards/base4-4": page("Glurak", set: "Base Set 2", local: "4", official: 130, trend: 90)
        ]
        let open = await LivePrices.lookup(typed("Glurak", "4"), languages: ["de", "en"], session: session())
        guard case .several(let hits) = open else { return XCTFail("\(open)") }
        XCTAssertEqual(hits.map(\.facts.setName), ["Grundset", "Base Set 2"])

        // Zu einer der Karten fehlt die Auskunft: Auch dann entscheidet der Nutzer.
        Recorder.pages["/v2/de/cards/base1-4"] = nil
        let partial = await LivePrices.lookup(typed("Glurak", "4"), languages: ["de", "en"], session: session())
        guard case .several(let rest) = partial else { return XCTFail("\(partial)") }
        XCTAssertEqual(rest.count, 1)

        let many = (1...20).map { #"{"id":"s\#($0)-4","localId":"4"}"# }.joined(separator: ",")
        Recorder.pages["/v2/de/cards"] = Data("[\(many)]".utf8)
        Recorder.requests = []
        let crowd = await LivePrices.lookup(typed("Glurak", "4"), languages: ["de", "en"], session: session())
        XCTAssertEqual(crowd, .tooMany)
        XCTAssertEqual(Recorder.requests.count, 2, "Keine Einzelabfragen, solange die Nummer fehlt")
        Recorder.pages["/v2/de/cards"] = Data("[]".utf8)
        let none = await LivePrices.lookup(typed("Glurak", "4"), languages: ["de", "en"], session: session())
        XCTAssertEqual(none, .nothing)
    }

    /// Häufiger Name mit der ganzen Nummer: Die App verlangt sie nicht noch einmal, sondern vergleicht die Set-Größe aller Treffer.
    func testFullNumberIsEnoughForACommonName() async {
        let ids = (1...12).map { "s\($0)-25" }
        let list = ids.map { #"{"id":"\#($0)","localId":"25"}"# }.joined(separator: ",")
        Recorder.pages = ["/v2/en/cards": Data("[\(list)]".utf8)]
        for (index, id) in ids.enumerated() {
            Recorder.pages["/v2/en/cards/\(id)"] = page("Pikachu", set: "Set \(index + 1)", local: "25", official: 101 + index, trend: 3)
        }
        let full = await LivePrices.lookup(typed("Pikachu", "25/110"), languages: ["en"], session: session())
        guard case .found(let hit) = full else { return XCTFail("\(full)") }
        XCTAssertEqual(hit.facts.setName, "Set 10")
        XCTAssertEqual(hit.facts.number, "25/110")
        let short = await LivePrices.lookup(typed("Pikachu", "25"), languages: ["en"], session: session())
        XCTAssertEqual(short, .tooMany, "Ohne Set-Größe fehlt noch etwas")
        let wrong = await LivePrices.lookup(typed("Pikachu", "25/999"), languages: ["en"], session: session())
        XCTAssertEqual(wrong, .nothing)
    }

    /// Ein Name, der in beiden Sprachen gleich ist, ergibt eine Karte, und ihre Sprache bleibt offen.
    func testSameNameInBothLanguagesCountsOnce() async {
        let list = Data(#"[{"id":"base1-58","localId":"58"}]"#.utf8), card = page("Pikachu", set: "Grundset", local: "58", official: 102, trend: nil)
        Recorder.pages = ["/v2/en/cards": list, "/v2/de/cards": list, "/v2/de/cards/base1-58": card]
        let answer = await LivePrices.lookup(typed("Pikachu", "58/102"), languages: ["de", "en"], session: session())
        guard case .found(let hit) = answer else { return XCTFail("\(answer)") }
        XCTAssertNil(hit.quote, "Karte gefunden, aber kein Preis: Dann steht auch keiner da")
        XCTAssertEqual(hit.facts.nameEn, "Pikachu")
        XCTAssertEqual(hit.facts.language, "")
        XCTAssertEqual(hit.facts.lookupLanguage, "en")
    }

    /// Gleicher Name in beiden Sprachen: Mit „Deutsche Karte“ wird sie als deutsche Ausgabe geführt, mit deutschem Set.
    func testGermanSwitchKeepsSameNamedCardAsGerman() async {
        let list = Data(#"[{"id":"base1-58","localId":"58"}]"#.utf8)
        Recorder.pages = ["/v2/en/cards": list, "/v2/de/cards": list,
                          "/v2/de/cards/base1-58": page("Pikachu", set: "Grundset", local: "58", official: 102, trend: 12)]
        let answer = await LivePrices.lookup(typed("Pikachu", "58/102"), languages: ["en"], isGerman: true, session: session())
        guard case .found(let hit) = answer else { return XCTFail("\(answer)") }
        XCTAssertEqual(hit.facts.language, "Deutsch")
        XCTAssertEqual(hit.facts.setName, "Grundset")
        XCTAssertEqual(hit.facts.nameEn, "Pikachu")
        XCTAssertEqual(hit.quote?.source, "TCGdex")
        XCTAssertNotNil(hit.quote?.link, "Jeder Preis hat seinen Beleg")
        XCTAssertEqual(Valuation.languageCaveat(hit.facts), T("live.caveat.german"))
        checkLookups(host: "api.tcgdex.net", allowedQuery: ["name"], allowedValues: ["Pikachu"])
    }

    /// Nur mit der Nummer: erst englisch, dann dieselbe Kennung deutsch. Fehlt der deutsche Preis, gilt der englische mit Hinweis.
    func testGermanSwitchWithNumberAlone() async {
        let sets = Data(#"[{"id":"base1","cardCount":{"official":102}}]"#.utf8)
        Recorder.pages = [
            "/v2/en/sets": sets,
            "/v2/en/sets/base1": Data(#"{"cards":[{"id":"base1-4","localId":"4"}]}"#.utf8),
            "/v2/en/cards/base1-4": page("Charizard", set: "Base Set", local: "4", official: 102, trend: 300),
            "/v2/de/cards/base1-4": page("Glurak", set: "Grundset", local: "4", official: 102, trend: nil)
        ]
        let answer = await LivePrices.lookup(typed("", "4/102"), isGerman: true, session: session())
        guard case .found(let hit) = answer else { return XCTFail("\(answer)") }
        XCTAssertEqual(hit.facts.name, "Glurak")
        XCTAssertEqual(hit.facts.nameEn, "Charizard")
        XCTAssertEqual(hit.facts.setName, "Grundset")
        XCTAssertEqual(hit.facts.language, "Deutsch")
        XCTAssertEqual(hit.quote?.trend, 300)

        // Führt das deutsche Verzeichnis die Karte nicht, bleibt der englische Name, die Karte aber deutsch.
        Recorder.pages["/v2/de/cards/base1-4"] = nil
        let missing = await LivePrices.lookup(typed("", "4/102"), isGerman: true, session: session())
        guard case .found(let english) = missing else { return XCTFail("\(missing)") }
        XCTAssertEqual(english.facts.name, "Charizard")
        XCTAssertEqual(english.facts.language, "Deutsch")
    }

    /// Ein deutscher Name wird auch bei englischer App gefunden, wenn „Deutsche Karte“ an ist.
    func testGermanSwitchSearchesGermanNamesInEveryAppLanguage() async {
        Recorder.pages = [
            "/v2/en/cards": Data("[]".utf8),
            "/v2/de/cards": Data(#"[{"id":"base1-4","localId":"4"}]"#.utf8),
            "/v2/de/cards/base1-4": page("Glurak", set: "Grundset", local: "4", official: 102, trend: 210.5)
        ]
        let answer = await LivePrices.lookup(typed("Glurak", "4/102"), languages: ["en"], isGerman: true, session: session())
        guard case .found(let hit) = answer else { return XCTFail("\(answer)") }
        XCTAssertEqual(hit.facts.language, "Deutsch")
        XCTAssertEqual(hit.facts.lookupLanguage, "de")
    }

    func testLookupSaysWhenItCouldNotAsk() async {
        Recorder.failure = URLError(.notConnectedToInternet)
        let answer = await LivePrices.lookup(typed("Glurak", "4/102"), languages: ["de", "en"], session: session())
        XCTAssertEqual(answer, .offline)
        XCTAssertEqual(LivePrices.nameLanguages("de"), ["de", "en"])
        XCTAssertEqual(LivePrices.nameLanguages("en"), ["en"])
    }

    func testMagicAndYugiohHitsCarryTheEdition() async {
        Recorder.pages = ["/cards/m10/146": Data(#"{"name":"Lightning Bolt","set":"m10","set_name":"Magic 2010","collector_number":"146","finishes":["nonfoil"],"prices":{"eur":"1.50"}}"#.utf8)]
        let magic = await LivePrices.lookup(PriceLookupView.facts(game: .magic, name: "lightning bolt", setCode: "m10", number: "146", foil: false), session: session())
        guard case .found(let bolt) = magic else { return XCTFail("\(magic)") }
        XCTAssertEqual(bolt.facts.parts, ["Magic 2010", "146"])
        XCTAssertEqual(bolt.facts.setCode, "M10")
        XCTAssertEqual(bolt.quote?.trend, 1.5)

        Recorder.pages = ["/api/v7/cardinfo.php": Data(#"{"data":[{"name":"Karte X","card_sets":[{"set_name":"Set X","set_code":"ABC-EN001"}],"card_prices":[{"cardmarket_price":"2.00"}]}]}"#.utf8)]
        let yugioh = await LivePrices.lookup(PriceLookupView.facts(game: .yugioh, name: "Karte X", setCode: "", number: "ABC-DE001", foil: false), session: session())
        guard case .found(let duel) = yugioh else { return XCTFail("\(yugioh)") }
        XCTAssertEqual(duel.facts.parts, ["Set X", "ABC-DE001"])
        XCTAssertEqual(duel.facts.setCode, "ABC")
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
