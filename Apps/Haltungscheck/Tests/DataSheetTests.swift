import XCTest
import SwiftData
import PhotoCore
@testable import Haltungscheck

/// Prüft das Datenblatt (APP.md) am gebauten Stand: Jede Anfrage, die Haltungscheck ins Netz schickt, wird hier
/// abgefangen statt gesendet und Feld für Feld mit der erlaubten Liste verglichen. Nichts verlässt den Test-Simulator.
@MainActor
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

    private lazy var container: ModelContainer = {
        try! ModelContainer(for: TechniqueCheck.self, DrillLog.self, Workout.self, Routine.self, CustomLift.self, BodyMeasure.self, configurations: ModelConfiguration(isStoredInMemoryOnly: true))
    }()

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
    private let allowedContext: Set<String> = ["exercise", "checkpoint", "photos", "experience", "description", "user_question"]
    private let allowedHeaders: Set<String> = ["Content-Type", "X-App-Secret", "X-Device-Id"]

    /// Ein Plan mit allen Angaben aus dem Fragebogen und eine frühere Aufnahme mit Fehlern, Notiz und Gewicht:
    /// Nichts davon außer der Erfahrung darf mitgehen.
    private func richState() -> (plan: TechniquePlan, previous: TechniqueCheck) {
        let plan = TechniquePlan.make(from: OnboardingAnswers(values: [
            "goal": "strength", "birthYear": "1990", "experience": "beginner", "equipment": "both",
            "exercises": "squat,pushup", "sessions": "3", "pain": "sometimes"
        ]))
        let previous = TechniqueCheck(exercise: "squat", photo: Data([1, 2, 3]), analysis: DemoData.analysis(exercise: .squat, faults: [("knees_cave_in", "high")]))
        previous.note = "geheime Notiz \(UUID().uuidString)"
        previous.load = "80 kg × 5"
        container.mainContext.insert(previous)
        return (plan, previous)
    }

    func testPhotoAnalysisSendsOnlyTheDataSheetFields() async throws {
        let state = richState()
        var context = AppRecipe.scanConfig(exercise: .squat, plan: state.plan, previous: state.previous).context()
        context["description"] = "60 kg, dritte Wiederholung"
        context["user_question"] = "Warum ist das ein Problem?"
        let images = (0..<3).map { _ in Data((0..<64).map { _ in UInt8.random(in: 0...255) }) }
        _ = try? await client().analyze(TechniqueAnalysis.self, imagesJPEG: images, context: context)

        let recorded = try XCTUnwrap(Recorder.requests.first, "keine Anfrage abgefangen")
        XCTAssertEqual(Recorder.requests.count, 1)
        XCTAssertEqual(recorded.request.url?.host, "vermittler.example")
        XCTAssertEqual(recorded.request.url?.path, "/v1/analyze")
        XCTAssertEqual(recorded.request.httpMethod, "POST")
        // Allgemeine Kopfzeilen, die das iPhone jeder Anfrage beilegt, zählen nicht als Daten der App.
        let general: Set<String> = ["Accept", "Accept-Language", "Accept-Encoding", "User-Agent", "Content-Length"]
        let headers = Set((recorded.request.allHTTPHeaderFields ?? [:]).keys).subtracting(general)
        XCTAssertTrue(headers.isSubset(of: allowedHeaders), "Kopfzeilen außerhalb des Datenblatts: \(headers.subtracting(allowedHeaders))")

        let json = try XCTUnwrap(try JSONSerialization.jsonObject(with: recorded.body) as? [String: Any])
        XCTAssertEqual(Set(json.keys), allowedTopLevel)
        XCTAssertEqual((json["images"] as? [String])?.count, 3, "höchstens drei Fotos, genau die gewählten")
        let sent = try XCTUnwrap(json["context"] as? [String: String])
        XCTAssertTrue(Set(sent.keys).isSubset(of: allowedContext), "Felder außerhalb des Datenblatts: \(Set(sent.keys).subtracting(allowedContext))")
        XCTAssertEqual(sent["exercise"], "squat")
        XCTAssertEqual(sent["experience"], "beginner")

        // Nie gesendet: Geburtsjahr, Schmerz-Antwort, Ziel, Ausstattung, frühere Fehler, Notiz, Gewicht.
        let text = String(decoding: recorded.body, as: UTF8.self)
        for secret in ["1990", "sometimes", "strength", "knees_cave_in", state.previous.note, "80 kg"] {
            XCTAssertFalse(text.contains(secret), "\(secret) darf nicht gesendet werden")
        }
    }

    /// Version 1.0 (Schalter `Features.aiPhotoCheck` aus): Die App gibt dem Kern weder eine Adresse noch ein
    /// Beispiel-Ergebnis. Jede Auswertung (Fotos, Text, Rückfrage) bricht vor dem Versand ab, keine Anfrage geht hinaus
    /// (Messlatte A17, Freigabe Blocker a3). Gegenprobe: mit eingeschaltetem Schalter erreicht derselbe Weg den Abfänger.
    func testNoRequestWhenPhotoCheckIsOff() async throws {
        XCTAssertFalse(Features.aiPhotoCheck)
        XCTAssertFalse(AppRecipe.config.proxy.isConfigured, "ohne Foto-Prüfung keine Adresse des Vermittlungs-Dienstes")
        XCTAssertNil(AppRecipe.demoResult(aiPhotoCheck: false))

        let sessionConfig = URLSessionConfiguration.ephemeral
        sessionConfig.protocolClasses = [Recorder.self]
        let configured = ProxyConfig(baseURL: URL(string: "https://vermittler.example")!, sharedSecret: "test-secret")
        let off = AnalysisClient(appID: AppRecipe.appID,
                                 proxy: AppRecipe.proxyConfig(aiPhotoCheck: false, configured: configured),
                                 demoResult: AppRecipe.demoResult(aiPhotoCheck: false),
                                 session: URLSession(configuration: sessionConfig))
        let state = richState()
        let context = AppRecipe.scanConfig(exercise: .squat, plan: state.plan, previous: state.previous).context()
        do {
            _ = try await off.analyze(TechniqueAnalysis.self, imagesJPEG: [Data([1, 2, 3])], context: context)
            XCTFail("ohne Foto-Prüfung darf keine Auswertung gelingen")
        } catch let error as AnalysisError {
            XCTAssertEqual(error, .notConfigured)
        }
        _ = try? await off.analyze(TechniqueAnalysis.self, text: "60 kg", context: context)
        _ = try? await off.followUp(TechniqueAnalysis.self, question: "Warum?", previousResult: "Kniebeuge", context: context)
        XCTAssertTrue(Recorder.requests.isEmpty, "Anfrage trotz ausgeschalteter Foto-Prüfung: \(Recorder.requests.map(\.request))")

        let on = AnalysisClient(appID: AppRecipe.appID,
                                proxy: AppRecipe.proxyConfig(aiPhotoCheck: true, configured: configured),
                                session: URLSession(configuration: sessionConfig))
        _ = try? await on.analyze(TechniqueAnalysis.self, imagesJPEG: [Data([4, 5, 6])], context: context)
        XCTAssertEqual(Recorder.requests.count, 1, "Gegenprobe: mit Schalter an geht die Anfrage an den Abfänger")
    }

    /// Video-Weg: Auswertung nur auf dem iPhone, ohne jede Anfrage.
    func testContextWithoutPlanHasNoPersonalData() {
        let keys = Set(AppRecipe.analysisContext(exercise: .plank, plan: nil, previous: nil).keys)
        XCTAssertEqual(keys, ["exercise", "checkpoint", "photos"])
    }
}
