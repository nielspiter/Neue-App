import XCTest
import PhotoCore
@testable import Wiederwert

/// Prüft das Datenblatt (APP.md) am gebauten Stand (Muster GainPlate): Jede Anfrage, die Wiederwert ins Netz schickt,
/// wird hier abgefangen statt gesendet und Feld für Feld mit der erlaubten Liste verglichen. Nichts verlässt den Simulator.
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
        return AnalysisClient(appID: "resale",
                              proxy: ProxyConfig(baseURL: URL(string: "https://vermittler.example")!, sharedSecret: "test-secret"),
                              session: URLSession(configuration: config))
    }

    /// Erlaubte Felder laut Datenblatt.
    private let allowedTopLevel: Set<String> = ["app", "locale", "region", "context", "images"]
    private let allowedContext: Set<String> = ["mode", "preferred_markets", "goal", "description", "user_correction", "user_question"]
    private let allowedHeaders: Set<String> = ["Content-Type", "X-App-Secret", "X-Device-Id"]

    /// Wie der Kern-Ablauf den Zusammenhang baut: Fragebogen-Angaben plus optionaler Text und Ergänzung.
    private func scanContext(_ answers: OnboardingAnswers, offer: Bool = false) -> [String: String] {
        var context = AppRecipe.scanConfig(answers: answers, checkingOffer: offer).context()
        context["description"] = "Wollpullover, kaum getragen \(UUID().uuidString)"
        context["user_correction"] = "Größe: M"
        return context
    }

    private func checkRequest(expectImages: Int, file: StaticString = #filePath, line: UInt = #line) throws -> [String: String] {
        XCTAssertEqual(Recorder.requests.count, 1, "genau eine Anfrage je Auswertung", file: file, line: line)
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

    private func photo() -> Data { Data((0..<64).map { _ in UInt8.random(in: 0...255) }) }

    func testItemScanSendsOnlyTheDataSheetFields() async throws {
        let answers = OnboardingAnswers(values: ["markets": "vinted,ebay", "goal": "quick", "age": "30", "name": "Test"])
        _ = try? await client().analyze(ResaleAnalysis.self, imagesJPEG: [photo(), photo(), photo()], context: scanContext(answers))
        let sent = try checkRequest(expectImages: 3)
        XCTAssertEqual(sent["preferred_markets"], "vinted, ebay")
        XCTAssertEqual(sent["goal"], "sell quickly")
        XCTAssertNil(sent["mode"])
        XCTAssertEqual(sent["user_correction"], "Größe: M")
    }

    func testOfferCheckSendsOnlyTheDataSheetFields() async throws {
        _ = try? await client().analyze(ResaleAnalysis.self, imagesJPEG: [photo()], context: scanContext(OnboardingAnswers(), offer: true))
        let sent = try checkRequest(expectImages: 1)
        XCTAssertEqual(sent["mode"], "check_offer")
        XCTAssertNil(sent["preferred_markets"], "ohne Angabe im Fragebogen nichts mitsenden")
    }

    /// Fragebogen-Antworten außer Marktplätzen und Ziel (z. B. Alter) und gespeicherte Teile, Preise, Einnahmen
    /// haben im Zusammenhang keinen Platz (Datenblatt: „Nicht übertragen“).
    func testScanContextCarriesOnlyMarketsGoalAndMode() {
        let answers = OnboardingAnswers(values: ["markets": "none", "goal": "patient", "age": "30", "savings": "200"])
        for offer in [false, true] {
            let keys = Set(AppRecipe.scanConfig(answers: answers, checkingOffer: offer).context().keys)
            XCTAssertTrue(keys.isSubset(of: ["mode", "preferred_markets", "goal"]), "\(keys)")
            XCTAssertNil(AppRecipe.scanConfig(answers: answers).context()["preferred_markets"], "„keine“ wird nicht gesendet")
        }
    }

    /// Der Vergleich mit verkauften Artikeln öffnet nur eine Webseite, und das erst auf Tipp. Der Suchbegriff enthält
    /// nur belegte Angaben des Teils, nichts aus dem Stapel, keine Preise.
    func testSoldSearchUsesOnlyBackedFactsOfTheItem() throws {
        let url = try XCTUnwrap(Bundle.main.url(forResource: "DemoItem", withExtension: "json"))
        let demo = try JSONDecoder().decode(ResaleAnalysis.self, from: Data(contentsOf: url))
        let query = Selling.soldSearchQuery(demo)
        XCTAssertFalse(query.isEmpty)
        XCTAssertFalse(query.contains("€"))
        XCTAssertNil(query.range(of: #"\d+[,.]\d{2}"#, options: .regularExpression), "keine Preise im Suchbegriff")
    }

    // MARK: WW-0031: Jedes gesendete Feld hat seine Zeile im Datenblatt (APP.md), mit dem richtigen Empfänger, und umgekehrt

    /// Erwartete Datenblatt-Zeile je gesendetem Feld: Merkmal aus der Spalte „Angabe“ und ob das Feld beim KI-Dienst
    /// ankommt. Ob der Vermittler ein Feld weitergibt, steht im Vermittler (nur gelesen): Bild und Nutzertext in
    /// `proxy/src/recipes/resale.ts` (`userText`: description, preferred_markets, goal, Land aus region) und
    /// `proxy/src/index.ts` (Sprache aus locale, `correctionText`). `app`, `services`, `stream` und die Kopfzeilen bleiben beim Vermittler;
    /// `mode` geht seit WW-0165 als feste Zeile an die KI.
    private struct Row {
        let marker: String
        let reachesAI: Bool
    }

    private static let rowForField: [String: Row] = [
        "body.app": Row(marker: "App-Kennung", reachesAI: false),
        "body.locale": Row(marker: "Sprache und Land", reachesAI: true),
        "body.region": Row(marker: "Sprache und Land", reachesAI: true),
        "body.images": Row(marker: "Fotos (", reachesAI: true),
        "body.services": Row(marker: "`services`", reachesAI: false),
        "context.description": Row(marker: "Optionaler Text des Nutzers", reachesAI: true),
        "context.user_correction": Row(marker: "`user_correction`", reachesAI: true),
        "context.preferred_markets": Row(marker: "`preferred_markets`", reachesAI: true),
        "context.goal": Row(marker: "`goal`", reachesAI: true),
        "context.mode": Row(marker: "`mode`", reachesAI: true),  // WW-0165: `check_offer` geht als feste Zeile an die KI
        "header.X-App-Secret": Row(marker: "App-Schlüssel", reachesAI: false),
        "header.X-Device-Id": Row(marker: "`X-Device-Id`", reachesAI: false)
    ]

    /// Setzt nicht die App, sondern der Vermittler (`proxy/src/providers/openai.ts`, `prompt_cache_key`).
    private static let setByProxy: Set<String> = ["prompt_cache_key"]

    /// WW-0171: Nur der Strom-Weg der neuen Oberfläche sendet `stream` (geprüft in `testStreamPathSendsSameFieldsPlusStream`).
    private static let streamOnly: Set<String> = ["stream"]

    /// Schlüssel der Zustimmung im Kern (`AIConsent.key`, intern); hier nur, um den alten Zustand genau wiederherzustellen.
    private static let consentKey = "core.aiConsent.service"

    /// Die Tabelle aus dem Abschnitt „## Datenblatt“ in APP.md, je Zeile die Spalten Angabe, Wann, An wen, Wofür.
    private func dataSheetRows() throws -> [[String]] {
        // …/Apps/Wiederwert/Tests/DataSheetTests.swift -> …/Apps/Wiederwert/APP.md
        let url = URL(fileURLWithPath: #filePath).deletingLastPathComponent().deletingLastPathComponent()
            .appendingPathComponent("APP.md")
        let text = try String(contentsOf: url, encoding: .utf8)
        let start = try XCTUnwrap(text.range(of: "## Datenblatt"), "Abschnitt Datenblatt fehlt in \(url.path)")
        let rest = text[start.upperBound...]
        let section = rest.range(of: "\n## ").map { rest[..<$0.lowerBound] } ?? rest
        return section.split(separator: "\n").map(String.init)
            .filter { $0.hasPrefix("| ") && !$0.hasPrefix("| Angabe") && !$0.hasPrefix("| ---") }
            .map { row in
                row.split(separator: "|", omittingEmptySubsequences: false).dropFirst().dropLast()
                    .map { $0.trimmingCharacters(in: .whitespaces) }
            }
    }

    /// Absender wie in der App (`CoreServices`): Kennung und KI-Dienst aus `AppRecipe.config`, mit Zustimmungs-Prüfung.
    /// Den Zusammenhang baut das Rezept (`AppRecipe.scanConfig(...).context()`, echter Code). Text und Korrektur legt im
    /// Kern `ScanFlowView.analysisContext` dazu; die Funktion ist privat, darum hier nachgebaut (Schlüssel `description`
    /// und `user_correction`, Korrektur als „Feld: Wert; …“ mit den echten Feldnamen des Korrektur-Blatts).
    func testEverySentFieldHasItsDataSheetRow() async throws {
        let rows = try dataSheetRows()
        XCTAssertGreaterThan(rows.count, 5, "Datenblatt-Tabelle nicht gefunden")
        XCTAssertTrue(rows.allSatisfy { $0.count == 4 }, "jede Zeile hat vier Spalten")
        let service = AppRecipe.config.aiService
        XCTAssertEqual(service, .openAI, "Das Datenblatt nennt OpenAI als KI-Dienst")

        let defaults = UserDefaults.standard
        let savedConsent = defaults.object(forKey: Self.consentKey)
        defer {
            if let savedConsent { defaults.set(savedConsent, forKey: Self.consentKey) } else { defaults.removeObject(forKey: Self.consentKey) }
        }
        AIConsent.give(for: service)

        let config = URLSessionConfiguration.ephemeral
        config.protocolClasses = [Recorder.self]
        let client = AnalysisClient(appID: AppRecipe.config.id,
                                    proxy: ProxyConfig(baseURL: URL(string: "https://vermittler.example")!, sharedSecret: "test-secret"),
                                    consentService: service,
                                    session: URLSession(configuration: config))

        let answers = OnboardingAnswers(values: ["markets": "vinted", "goal": "patient", "age": "30", "name": "Test"])
        var item = AppRecipe.scanConfig(answers: answers).context()
        item["description"] = "Jacke, einmal getragen \(UUID().uuidString)"
        item["user_correction"] = "\(T("check.kind")): Jacke; \(T("correct.size")): M; Futter fehlt"
        var offer = AppRecipe.scanConfig(answers: answers, checkingOffer: true).context()
        offer["description"] = "Angebot \(UUID().uuidString)"

        let general: Set<String> = ["Accept", "Accept-Language", "Accept-Encoding", "User-Agent", "Content-Length"]
        var covered: Set<String> = []
        var modes: Set<String> = []
        for (photos, context) in [(3, item), (4, item), (1, offer)] {  // WW-0122: 4 = Fotostapel (WW-0111)
            Recorder.requests = []
            _ = try? await client.analyze(ResaleAnalysis.self, imagesJPEG: (0..<photos).map { _ in photo() }, context: context)
            XCTAssertEqual(Recorder.requests.count, 1, "genau eine Anfrage je Auswertung")
            let recorded = try XCTUnwrap(Recorder.requests.first, "keine Anfrage abgefangen (Zustimmung?)")
            let json = try XCTUnwrap(try JSONSerialization.jsonObject(with: recorded.body) as? [String: Any])
            XCTAssertEqual(json["app"] as? String, AppRecipe.appID)
            XCTAssertEqual(json["services"] as? [String], [service.id], "nur der Dienst aus der Zustimmung")
            XCTAssertEqual((json["images"] as? [String])?.count, photos)
            let sentContext = try XCTUnwrap(json["context"] as? [String: String])
            XCTAssertEqual(sentContext, context, "Zusammenhang geht unverändert raus, nichts kommt dazu")
            if let mode = sentContext["mode"] { modes.insert(mode) }
            let headers = (recorded.request.allHTTPHeaderFields ?? [:]).filter { !general.contains($0.key) }
            XCTAssertEqual(headers["Content-Type"], "application/json", "technische Angabe, keine Daten")

            var fields = Set(json.keys.filter { $0 != "context" }.map { "body.\($0)" })
            fields.formUnion(sentContext.keys.map { "context.\($0)" })
            fields.formUnion(headers.keys.filter { $0 != "Content-Type" }.map { "header.\($0)" })
            for field in fields.sorted() {
                guard let expected = Self.rowForField[field] else {
                    XCTFail("\(field) wird gesendet, steht aber nicht im Datenblatt")
                    continue
                }
                guard let row = rows.first(where: { $0[0].contains(expected.marker) }) else {
                    XCTFail("Datenblatt-Zeile für \(field) („\(expected.marker)“) fehlt in APP.md")
                    continue
                }
                // Spalte „An wen“: genau „Vermittler“, oder „Vermittler … → KI-Dienst …“, wenn der Vermittler es weitergibt.
                let recipient = row[2]
                if expected.reachesAI {
                    XCTAssertTrue(recipient.hasPrefix("Vermittler") && recipient.contains("→ KI-Dienst"), "\(field): An wen = „\(recipient)“")
                } else {
                    XCTAssertEqual(recipient, "Vermittler", "\(field) bleibt beim Vermittler")
                }
            }
            covered.formUnion(fields)
        }
        XCTAssertEqual(modes, ["check_offer"])
        XCTAssertTrue(rows.contains { $0[0].contains("`check_offer`") }, "Wert von mode steht im Datenblatt")

        // Umgekehrt: Jedes Feld der Zuordnung wird in den Fällen oben gesendet, und jedes Feld, das das Datenblatt
        // dem Vermittler zuschreibt, kennt die Zuordnung (oder es setzt der Vermittler selbst).
        XCTAssertEqual(Set(Self.rowForField.keys).subtracting(covered), [])
        let regex = try NSRegularExpression(pattern: "`([a-z_]+)`")
        for row in rows where row[2].hasPrefix("Vermittler") {
            let cell = row[0]
            for match in regex.matches(in: cell, range: NSRange(cell.startIndex..., in: cell)) {
                guard let range = Range(match.range(at: 1), in: cell) else { continue }
                let name = String(cell[range])
                let known = Self.rowForField.keys.contains { $0.hasSuffix(".\(name)") } || modes.contains(name) || Self.setByProxy.contains(name)
                    || Self.streamOnly.contains(name)
                XCTAssertTrue(known, "Datenblatt nennt `\(name)` als gesendet, der Test kennt kein solches Feld")
            }
        }
        // Die Rückfrage (`user_question`) bietet Wiederwert nicht an: Das Datenblatt sagt das, gesendet wird sie nie.
        let question = try XCTUnwrap(rows.first { $0[0].contains("`user_question`") }, "Zeile user_question fehlt")
        XCTAssertEqual(question[2], "niemand")
        XCTAssertTrue(question[1].contains("nie gesendet"))
        XCTAssertFalse(covered.contains("context.user_question"))
    }

    /// WW-0171 (Bewertung 23:38 Nr. 4): Der Strom-Weg der neuen Oberfläche (`analyzeStreaming`, Kern `ScanFlow`) schickt
    /// dieselben Felder wie die Auswertung am Stück, nur `stream` kommt dazu; die Datenblatt-Zeile dafür sagt „Vermittler“.
    func testStreamPathSendsSameFieldsPlusStream() async throws {
        let rows = try dataSheetRows()
        let service = AppRecipe.config.aiService
        let defaults = UserDefaults.standard
        let savedConsent = defaults.object(forKey: Self.consentKey)
        defer {
            if let savedConsent { defaults.set(savedConsent, forKey: Self.consentKey) } else { defaults.removeObject(forKey: Self.consentKey) }
        }
        AIConsent.give(for: service)
        let config = URLSessionConfiguration.ephemeral
        config.protocolClasses = [Recorder.self]
        let client = AnalysisClient(appID: AppRecipe.config.id,
                                    proxy: ProxyConfig(baseURL: URL(string: "https://vermittler.example")!, sharedSecret: "test-secret"),
                                    consentService: service,
                                    session: URLSession(configuration: config))
        let answers = OnboardingAnswers(values: ["markets": "vinted", "goal": "quick", "age": "30", "name": "Test"])
        var context = AppRecipe.scanConfig(answers: answers).context()
        context["description"] = "Rock \(UUID().uuidString)"
        context["user_correction"] = "\(T("correct.size")): S"

        Recorder.requests = []
        _ = try? await client.analyzeStreaming(ResaleAnalysis.self, imagesJPEG: [photo(), photo()], context: context,
                                               onPartial: { _ in })
        // Die feste Antwort (400) lässt den Kern danach einmal am Stück auswerten; geprüft wird die erste, die Strom-Anfrage.
        let recorded = try XCTUnwrap(Recorder.requests.first, "keine Strom-Anfrage abgefangen")
        let streamed = try XCTUnwrap(try JSONSerialization.jsonObject(with: recorded.body) as? [String: Any])
        XCTAssertEqual(streamed["stream"] as? Bool, true)
        XCTAssertEqual(Set(streamed.keys), ["app", "locale", "region", "context", "images", "services", "stream"])
        XCTAssertEqual(streamed["context"] as? [String: String], context, "Zusammenhang wie am Stück, nichts kommt dazu")
        XCTAssertEqual((streamed["images"] as? [String])?.count, 2)
        XCTAssertEqual(streamed["services"] as? [String], [service.id])

        Recorder.requests = []
        _ = try? await client.analyze(ResaleAnalysis.self, imagesJPEG: [photo(), photo()], context: context)
        let whole = try XCTUnwrap(try JSONSerialization.jsonObject(with: try XCTUnwrap(Recorder.requests.first).body) as? [String: Any])
        XCTAssertNil(whole["stream"], "am Stück fehlt das Feld ganz")
        XCTAssertEqual(Set(streamed.keys).subtracting(whole.keys), ["stream"])

        let row = try XCTUnwrap(rows.first { $0[0].contains("`stream`") }, "Datenblatt-Zeile `stream` fehlt")
        XCTAssertEqual(row[2], "Vermittler", "stream bleibt beim Vermittler")
        XCTAssertTrue(row[1].contains("nicht bei „Angebot prüfen“"))
    }

    /// Erlaubte Stellen, an denen Wiederwert selbst etwas öffnet: Datei, Suchmuster, Text in derselben oder den drei Zeilen
    /// darüber (belegt, wohin es geht), Anzahl.
    private static let allowedOpens: [(file: String, pattern: String, proof: String, count: Int)] = [
        // „Verkaufte Artikel ansehen“ bei „Angebot prüfen“: eBay-Suche in Safari.
        ("BargainView.swift", "Link(destination:", "Marketplaces.ebay.searchURL", 1),
        // Dieselbe eBay-Suche auf der neuen Seite, im Browser der App (24.12.2026).
        ("BargainView.swift", "SafariView(url:", "soldURL", 1),
        // „Verkäufe ansehen“ im Preis-Schritt: eBay-Suche im Browser der App (`SafariView` mit `soldURL`).
        ("ItemResultView.swift", "soldURL = url", "Marketplaces.ebay.searchURL", 1),
        ("ItemResultView.swift", "SafariView(url:", "soldURL", 1),
        ("ItemResultView.swift", "SFSafari", "SafariView", 2),
        // Dieselbe eBay-Suche auf der Preisseite „Schaufenster“ (23.12.2026).
        ("ShowcasePrice.swift", "SafariView(url:", "Marketplaces.ebay.searchURL", 1),
        // Verkaufsseite der Plattform öffnen: feste Adresse ohne Daten (`ListingPlatform.sellURL`).
        // WW-0059: Mit neuer Oberfläche laufen alle Öffnen-Wege über `PlatformOpening` (ein Aufruf, dieselbe feste Adresse,
        // erst nur die App, dann die Webseite); in `ItemResultView` bleibt der eine Aufruf der alten Oberfläche.
        ("ItemResultView.swift", "UIApplication.shared.open", "sellURL", 1),
        ("StackView.swift", "openURL(", "sellURL", 1),
        ("PlatformOpening.swift", "UIApplication.shared.open", "sellURL", 1),
        // WW-0059: Weg in die iPhone-Einstellungen, wenn der Fotozugriff verweigert ist: feste Adresse des Systems, keine Daten.
        ("ShareFailure.swift", "UIApplication.shared.open", "openSettingsURLString", 1),
        // DA-Z2-0014: nach dem Verkauf „dort löschen“ bei den anderen Plattformen, gleiche feste Adresse, kein Login, keine Daten.
        ("SellPlanView.swift", "UIApplication.shared.open", "sellURL", 1),
        // WW-0071: Einstell-Assistent öffnet die Börse (feste Adressen aus `Boerse`, erst nur die App, dann Safari) und, wenn
        // die App fehlt, auf Wunsch ihren App-Store-Eintrag. Keine Daten in der Adresse, keine Anmeldung.
        ("BoerseAssistant.swift", "UIApplication.shared.open", "await open(boerse: boerse)", 1),
        ("BoerseAssistantView.swift", "UIApplication.shared.open", "boerse.appStoreLink", 1),
        // Bezahlseite (25.12.2026): Nutzungsbedingungen (Apple) und Datenschutzseite, feste Adressen wie im Profil, keine Daten.
        ("Bezahlseite.swift", "openURL(", "legal", 1)
    ]

    /// WW-0081: Erlaubter eigener Netzweg (Datei, Text in derselben oder den drei Zeilen darüber als Beleg). Nur der Tausch
    /// „Code gegen eBay-Zeichen“ beim eigenen Vermittler; Inhalt nur Code bzw. Erneuerungs-Zeichen (APP.md, Datenblatt).
    private static let allowedNetwork: [(file: String, proof: String)] = [
        ("EbayProxyExchange.swift", ""),  // ganze Datei: enthält nur diesen einen Weg
        // WW-0100: Inserat und Fotos dieses Teils an eBay, mit dem Zeichen des Nutzers, nur auf Tipp.
        ("EbayHTTP.swift", ""),
        // WW-0083: Fenster der Börse lädt nur die Seite „Anzeige aufgeben“ der Börse; Inhalte nur auf Tipp in dieses Fenster.
        ("MarketWindow.swift", "load(URLRequest(url: url))"),
    ]

    /// Kein Weg ins Netz an dieser Prüfung vorbei: In den Quellen von Wiederwert schickt nichts selbst eine Anfrage, es
    /// gibt keine Rückfrage (`ask`, Feld `user_question`), und neu bewertet wird nur mit Angaben, die der Nutzer selbst bestätigt hat. Was eine
    /// Webseite öffnet, steht in `allowedOpens`. Preisart, Kategorie-Wahl und Größen-Rückfrage bleiben damit auf dem iPhone.
    func testNoOtherSendPathInSources() throws {
        let sources = URL(fileURLWithPath: #filePath).deletingLastPathComponent().deletingLastPathComponent()
            .appendingPathComponent("Sources")
        let walker = try XCTUnwrap(FileManager.default.enumerator(at: sources, includingPropertiesForKeys: nil))
        let forbidden = ["URLSession", "URLRequest", ".analyze(", "analyzeDetailed(", "followUp(", ".ask(", "scan.ask",
                         "dataTask(", ".upload("]
        let askLabel = try NSRegularExpression(pattern: #"(?<![A-Za-z])ask:"#)
        let opens = ["Link(destination:", "openURL(", "UIApplication.shared.open", "SFSafari", "SafariView(url:", "soldURL = url"]
        var checked = 0
        var found: [String] = []
        var corrections: [String] = []
        var confirmed: [String] = []
        var reanalyze: [String] = []
        var openHits: [String: Int] = [:]
        for case let url as URL in walker where url.pathExtension == "swift" {
            checked += 1
            let file = url.lastPathComponent
            let lines = try String(contentsOf: url, encoding: .utf8).components(separatedBy: "\n")
            for (index, line) in lines.enumerated() where !line.trimmingCharacters(in: .whitespaces).hasPrefix("//") {
                let place = "\(file):\(index + 1)"
                let around = lines[max(0, index - 3)...index].joined(separator: "\n")
                // WW-0081: einziger eigener Netzweg, nur zum eigenen Vermittler (`/v1/ebay/token`), im Datenblatt genannt.
                let allowedNet = Self.allowedNetwork.contains { $0.file == file && ($0.proof.isEmpty || around.contains($0.proof)) }
                if (!allowedNet && forbidden.contains(where: { line.contains($0) }))
                    || askLabel.firstMatch(in: line, range: NSRange(line.startIndex..., in: line)) != nil {
                    found.append(place)
                }
                for pattern in opens where line.contains(pattern) {
                    if let allowed = Self.allowedOpens.first(where: { $0.file == file && $0.pattern == pattern }), around.contains(allowed.proof) {
                        openHits["\(file)|\(pattern)", default: 0] += 1
                    } else {
                        found.append("\(place) (\(pattern))")
                    }
                }
                if line.contains("onCorrect(") {
                    corrections.append(around.contains("CorrectionSheet(") ? "CorrectionSheet" : around.contains("func sendConfirmed(") ? "sendConfirmed" : place)
                }
                if line.contains("sendConfirmed("), !line.contains("func sendConfirmed(") { confirmed.append(line.trimmingCharacters(in: .whitespaces)) }
                if line.contains(".reanalyze") { reanalyze.append(line.trimmingCharacters(in: .whitespaces)) }
            }
        }
        XCTAssertGreaterThan(checked, 20, "Zu wenige Quelldateien gefunden; Pfad stimmt nicht? \(sources.path)")
        XCTAssertEqual(found, [], "eigener Netzweg, Rückfrage oder unbekannte Webseite in den Quellen: zuerst das Datenblatt prüfen")
        for allowed in Self.allowedOpens {
            XCTAssertEqual(openHits["\(allowed.file)|\(allowed.pattern)", default: 0], allowed.count, "\(allowed.file): \(allowed.pattern)")
        }
        // FM1/FM2: Daneben genau zwei Knöpfe, beide „neu bewerten“ mit derselben Angabe `user_correction`: der gewählte Zustand und
        // der Text vom Etikett, den der Verkäufer vorher sieht und bestätigt.
        XCTAssertEqual(corrections, ["CorrectionSheet", "sendConfirmed"], "Neu bewerten nur aus dem Korrektur-Blatt oder mit bestätigten Angaben")
        XCTAssertEqual(confirmed, ["private var revalue: (() -> Void)? { canRevalue ? { sendConfirmed() } : nil }",
                                   "LabelScanRow(isMissing: LabelText.isMissing(analysis)) { sendConfirmed(LabelText.additions($0)) }"])
        XCTAssertEqual(reanalyze, ["onCorrect: scan.reanalyze,"])
    }
}
