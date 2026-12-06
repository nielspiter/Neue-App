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

    // MARK: WW-0031: Jedes gesendete Feld hat seine Zeile im Datenblatt (APP.md), und umgekehrt

    /// Welche Datenblatt-Zeile ein gesendetes Feld abdeckt: Merkmal aus der Spalte „Angabe“ der Tabelle in APP.md.
    /// Schickt der Code ein Feld, das hier fehlt, scheitert der Test: dann zuerst das Datenblatt ergänzen.
    private static let rowForField: [String: String] = [
        "body.app": "App-Kennung",
        "body.locale": "Sprache und Land",
        "body.region": "Sprache und Land",
        "body.images": "Fotos (",
        "body.services": "`services`",
        "context.description": "Optionaler Text des Nutzers",
        "context.user_correction": "`user_correction`",
        "context.user_question": "`user_question`",
        "context.preferred_markets": "`preferred_markets`",
        "context.goal": "`goal`",
        "context.mode": "`mode`",
        "header.X-App-Secret": "App-Schlüssel",
        "header.X-Device-Id": "`X-Device-Id`"
    ]

    /// Im Datenblatt geführt, von Wiederwert aber nie gesendet: Der Kern kann eine Rückfrage schicken (`ScanResult.ask`),
    /// Wiederwert bietet sie nicht an (siehe `testNoOtherSendPathInSources`). Gemeldet in WW-0031, nicht still gestrichen.
    private static let declaredButNotSent: Set<String> = ["context.user_question"]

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
    /// Den Zusammenhang baut das Rezept; dazu legt der Kern (`ScanFlowView.analysisContext`) Text und Korrektur, die
    /// Korrektur mit den echten Feldnamen des Korrektur-Blatts (`ItemResultView.correctionFields`).
    func testEverySentFieldHasItsDataSheetRow() async throws {
        let rows = try dataSheetRows()
        XCTAssertGreaterThan(rows.count, 5, "Datenblatt-Tabelle nicht gefunden")
        let service = AppRecipe.config.aiService
        XCTAssertEqual(service, .openAI, "Das Datenblatt nennt OpenAI als KI-Dienst")
        let hadConsent = AIConsent.isGiven(for: service)
        AIConsent.give(for: service)
        defer { if !hadConsent { AIConsent.withdraw() } }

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
        for (photos, context) in [(3, item), (1, offer)] {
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
                guard let marker = Self.rowForField[field] else {
                    XCTFail("\(field) wird gesendet, steht aber nicht im Datenblatt")
                    continue
                }
                let row = rows.first { $0.first?.contains(marker) == true }
                XCTAssertNotNil(row, "Datenblatt-Zeile für \(field) („\(marker)“) fehlt in APP.md")
                if let row {
                    XCTAssertTrue(row.count >= 3 && row[2].contains("Vermittler"), "\(field): Zeile nennt den Vermittler nicht als Empfänger")
                }
            }
            covered.formUnion(fields)
        }
        XCTAssertEqual(modes, ["check_offer"])

        // Umgekehrt: Jedes Feld, das das Datenblatt dem Vermittler zuschreibt, wird auch gesendet (bis auf die gemeldete Lücke).
        XCTAssertEqual(Set(Self.rowForField.keys).subtracting(covered), Self.declaredButNotSent)
        XCTAssertTrue(covered.isDisjoint(with: Self.declaredButNotSent))
        let regex = try NSRegularExpression(pattern: "`([a-z_]+)`")
        for row in rows where row.count >= 3 && row[2].contains("Vermittler") {
            let cell = row[0]
            for match in regex.matches(in: cell, range: NSRange(cell.startIndex..., in: cell)) {
                guard let range = Range(match.range(at: 1), in: cell) else { continue }
                let name = String(cell[range])
                let known = Self.rowForField.keys.contains { $0.hasSuffix(".\(name)") } || modes.contains(name)
                XCTAssertTrue(known, "Datenblatt nennt `\(name)`, der Test kennt kein solches gesendetes Feld")
            }
        }
    }

    /// Kein Weg ins Netz an dieser Prüfung vorbei: In den Quellen von Wiederwert schickt nichts selbst eine Anfrage, und
    /// es gibt keine Rückfrage (`ask`, Feld `user_question`). Neu bewertet wird nur aus dem Korrektur-Blatt. Preisart,
    /// Kategorie-Wahl und Größen-Rückfrage der nahen Fassung bleiben damit auf dem iPhone.
    func testNoOtherSendPathInSources() throws {
        let sources = URL(fileURLWithPath: #filePath).deletingLastPathComponent().deletingLastPathComponent()
            .appendingPathComponent("Sources")
        let walker = try XCTUnwrap(FileManager.default.enumerator(at: sources, includingPropertiesForKeys: nil))
        let forbidden = ["URLSession", "URLRequest", ".analyze(", "analyzeDetailed(", "followUp(", ".ask(", "dataTask(", ".upload("]
        var checked = 0
        var found: [String] = []
        var corrections: [String] = []
        var reanalyze: [String] = []
        for case let url as URL in walker where url.pathExtension == "swift" {
            checked += 1
            let lines = try String(contentsOf: url, encoding: .utf8).components(separatedBy: "\n")
            for (index, line) in lines.enumerated() where !line.trimmingCharacters(in: .whitespaces).hasPrefix("//") {
                let place = "\(url.lastPathComponent):\(index + 1)"
                if forbidden.contains(where: { line.contains($0) }) { found.append(place) }
                if line.contains("onCorrect(") {
                    let before = lines[max(0, index - 2)...index].joined(separator: "\n")
                    corrections.append(before.contains("CorrectionSheet(") ? "CorrectionSheet" : place)
                }
                if line.contains(".reanalyze") { reanalyze.append(line.trimmingCharacters(in: .whitespaces)) }
            }
        }
        XCTAssertGreaterThan(checked, 20, "Zu wenige Quelldateien gefunden; Pfad stimmt nicht? \(sources.path)")
        XCTAssertEqual(found, [], "eigener Netzweg oder Rückfrage in den Quellen: zuerst das Datenblatt prüfen")
        XCTAssertEqual(corrections, ["CorrectionSheet"], "Neu bewerten nur aus dem Korrektur-Blatt")
        XCTAssertEqual(reanalyze, ["onCorrect: scan.reanalyze,"])
    }
}
