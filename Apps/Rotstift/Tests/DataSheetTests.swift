import XCTest
import SwiftData
import PhotoCore
@testable import Rotstift

/// Prüft das Datenblatt (APP.md) am gebauten Stand: Jede Anfrage, die Rotstift ins Netz schickt, wird hier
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

    /// KI-Dienst wie im Betrieb (`CoreServices` gibt `config.aiService` als `consentService` an den Client).
    private let service = AppRecipe.config.aiService
    /// Zustimmung vor dem Test, um sie danach wiederherzustellen.
    private var consentBefore = false

    override func setUp() {
        super.setUp()
        Recorder.requests = []
        Recorder.status = 400
        Recorder.answer = Data("{}".utf8)
        consentBefore = AIConsent.isGiven(for: service)
        AIConsent.give(for: service)
    }

    override func tearDown() {
        if consentBefore { AIConsent.give(for: service) } else { AIConsent.withdraw() }
        super.tearDown()
    }

    /// Client wie im echten Betrieb: mit dem Dienst, dem zugestimmt sein muss (wie `CoreServices`).
    private func client() -> AnalysisClient {
        let config = URLSessionConfiguration.ephemeral
        config.protocolClasses = [Recorder.self]
        return AnalysisClient(appID: AppRecipe.appID,
                              proxy: ProxyConfig(baseURL: URL(string: "https://vermittler.example")!, sharedSecret: "test-secret"),
                              consentService: service,
                              session: URLSession(configuration: config))
    }

    /// Erlaubte Felder laut Datenblatt. `services` legt der Kern bei: Kennung des zugestimmten KI-Dienstes, kein Personenbezug.
    private let allowedTopLevel: Set<String> = ["app", "locale", "region", "context", "images", "services"]
    private let allowedContext: Set<String> = ["description", "user_question", "role", "level"]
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
        XCTAssertEqual(json["services"] as? [String], [service.id], "nur die Kennung des zugestimmten Dienstes", file: file, line: line)
        let context = try XCTUnwrap(json["context"] as? [String: String], file: file, line: line)
        XCTAssertTrue(Set(context.keys).isSubset(of: allowedContext), "Felder außerhalb des Datenblatts: \(Set(context.keys).subtracting(allowedContext))", file: file, line: line)
        return context
    }

    private let image = Data((0..<64).map { _ in UInt8.random(in: 0...255) })

    func testCorrectionSendsOnlyTheDataSheetFields() async throws {
        let answers = OnboardingAnswers(values: ["role": "parent", "level": "primary", "name": "Lena Muster"])
        var context = AppRecipe.scanConfig(answers: answers).context()
        context["description"] = "Seite 2 fehlt \(UUID().uuidString)"
        _ = try? await client().analyze(CorrectionAnalysis.self, imagesJPEG: [image, image], context: context)
        let sent = try checkAnalysisRequest(expectImages: 2)
        XCTAssertEqual(sent["role"], "a parent helping their child")
        XCTAssertNotNil(sent["level"])
        // Fragebogen-Angaben außerhalb des Datenblatts (etwa ein Name) gehen nie mit.
        XCTAssertFalse(sent.values.contains { $0.contains("Lena") })
    }

    func testFollowUpQuestionAddsOnlyTheQuestion() async throws {
        var context = AppRecipe.context(answers: OnboardingAnswers(values: ["role": "teacher"]))
        context["user_question"] = "Warum ist 7 · 8 falsch?"
        _ = try? await client().analyze(CorrectionAnalysis.self, imagesJPEG: [image], context: context)
        let sent = try checkAnalysisRequest(expectImages: 1)
        XCTAssertEqual(sent["user_question"], "Warum ist 7 · 8 falsch?")
    }

    /// Rotstift-P3, „Rückfrage aus der Mappe“: dieselben Felder wie die Rückfrage im Ergebnis (gespeicherte, geschwärzte
    /// Seiten, Rolle, Stufe, Frage), kein neues Feld wie `previous_result`, keine Angaben aus dem Fragebogen außerhalb des Datenblatts.
    func testFolderAskSendsOnlyTheDataSheetFields() async throws {
        let answers = OnboardingAnswers(values: ["role": "parent", "level": "primary", "name": "Lena Muster"])
        let context = FolderAsk.context(question: "Warum ist Aufgabe e falsch?", answers: answers)
        _ = try? await client().analyze(CorrectionAnalysis.self, imagesJPEG: [image, image], context: context)
        let sent = try checkAnalysisRequest(expectImages: 2)
        XCTAssertEqual(sent["user_question"], "Warum ist Aufgabe e falsch?")
        XCTAssertNil(sent["previous_result"])
        XCTAssertFalse(sent.values.contains { $0.contains("Lena") })
    }

    /// Ohne Zustimmung zur KI-Auswertung verlässt keine Anfrage das iPhone: Der Kern bricht vor dem Versand mit
    /// `AnalysisError.consentMissing` ab (AnalysisClient, „Letzte Schranke vor dem Versand“).
    func testNoRequestWithoutConsent() async throws {
        AIConsent.withdraw()
        let context = AppRecipe.context(answers: OnboardingAnswers(values: ["role": "parent"]))
        do {
            _ = try await client().analyze(CorrectionAnalysis.self, imagesJPEG: [image], context: context)
            XCTFail("ohne Zustimmung darf es kein Ergebnis geben")
        } catch let error as AnalysisError {
            XCTAssertEqual(error, .consentMissing)
        }
        XCTAssertTrue(Recorder.requests.isEmpty, "ohne Zustimmung keine Anfrage")
        // Mit Zustimmung geht dieselbe Anfrage hinaus (Gegenprobe, dass der Test wirklich abfängt).
        AIConsent.give(for: service)
        _ = try? await client().analyze(CorrectionAnalysis.self, imagesJPEG: [image], context: context)
        XCTAssertEqual(Recorder.requests.count, 1)
    }

    func testContextFromAnswersHasOnlyRoleAndLevel() {
        let answers = OnboardingAnswers(values: ["role": "tutor", "level": "upper", "grading": "custom", "subject": "math"])
        XCTAssertTrue(Set(AppRecipe.context(answers: answers).keys).isSubset(of: ["role", "level"]))
    }
}
