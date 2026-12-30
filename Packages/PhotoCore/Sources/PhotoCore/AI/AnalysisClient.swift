import Foundation

public enum AnalysisError: LocalizedError, Equatable {
    case notConfigured
    case offline
    case rateLimited
    case server(retryable: Bool)
    case unreadable
    /// Die Auswertung dieser App ist vorübergehend abgeschaltet (Not-Schalter im Vermittlungs-Dienst).
    case paused
    /// Der Nutzer hat der Auswertung durch den KI-Dienst (noch) nicht zugestimmt. Es wurde nichts verschickt.
    case consentMissing

    public var errorDescription: String? {
        switch self {
        case .notConfigured: return L("error.notConfigured")
        case .offline: return L("error.offline")
        case .rateLimited: return L("error.rateLimited")
        case .server: return L("error.server")
        case .unreadable: return L("error.unreadable")
        case .paused: return L("error.paused")
        case .consentMissing: return L("error.consentMissing")
        }
    }
}

/// Schickt ein Foto an unseren Proxy und liefert das Ergebnis im Format der App.
/// Das Foto wird nur zur Analyse übertragen und nirgends gespeichert.
public struct AnalysisClient: Sendable {
    public let appID: String
    public let proxy: ProxyConfig
    /// Beispiel-Ergebnis (JSON), das gezeigt wird, solange der Proxy noch nicht eingerichtet ist.
    public let demoResult: Data?
    /// KI-Dienst, dem der Nutzer zugestimmt haben muss. Ohne Zustimmung verlässt kein Foto das iPhone,
    /// egal von wo die App die Auswertung startet. `nil` = keine Prüfung (nur für Tests).
    public let consentService: AIService?
    /// `false`: Jede Auswertung fragt den Dienst neu, nichts wird gespeichert. Für Rat zu Gesundheit und Sicherheit, der nie überholt sein darf.
    public let reusesAnswers: Bool
    /// Fassung der App, mit der gespeicherte Antworten gelten.
    var build = ResultCache.appBuild
    let session: URLSession

    public init(appID: String, proxy: ProxyConfig, demoResult: Data? = nil, consentService: AIService? = nil, reusesAnswers: Bool = true, session: URLSession = .shared) {
        self.reusesAnswers = reusesAnswers
        self.consentService = consentService
        self.appID = appID
        self.proxy = proxy
        self.demoResult = demoResult
        self.session = session
    }

    /// `true`, wenn noch kein Proxy eingerichtet ist und Beispiel-Ergebnisse gezeigt werden.
    public var isDemo: Bool { !proxy.isConfigured && demoResult != nil }

    /// Ein Foto auswerten.
    public func analyze<Output: Decodable>(
        _ type: Output.Type,
        imageJPEG: Data,
        context: [String: String] = [:]
    ) async throws -> Output {
        try await analyze(type, imagesJPEG: [imageJPEG], context: context)
    }

    /// Auswertung ohne Foto: eine Frage oder ein Eintrag als Text (z. B. „2 Scheiben Brot mit Käse").
    /// Das Rezept im Vermittlungs-Dienst muss das erlauben (`allowsTextOnly`). Zustimmung und Speicher gelten wie bei Fotos;
    /// ob der Versuch als Auswertung zählt, entscheidet die App (`core.gate.recordSuccessfulScan()`).
    public func analyze<Output: Decodable>(
        _ type: Output.Type,
        text: String,
        context: [String: String] = [:],
        recipeID: String? = nil
    ) async throws -> Output {
        var context = context
        context["description"] = text
        return try await analyzeDetailed(type, imagesJPEG: [], context: context, recipeID: recipeID).output
    }

    /// Rückfrage zum letzten Ergebnis, ohne das Foto noch einmal zu senden. `previousResult` ist eine kurze
    /// Zusammenfassung dessen, was die App gezeigt hat (höchstens 2.000 Zeichen, z. B. „Produkt: …; Urteil: …; Gründe: …").
    /// Das Rezept muss `allowsTextOnly` erlauben und sollte im Schema ein Textfeld `answer` haben.
    /// Übertragen werden nur die Frage und diese Zusammenfassung; das gehört ins Datenblatt der App.
    public func followUp<Output: Decodable>(
        _ type: Output.Type,
        question: String,
        previousResult: String,
        context: [String: String] = [:],
        recipeID: String? = nil
    ) async throws -> Output {
        var context = context
        context["user_question"] = question
        context["previous_result"] = String(previousResult.prefix(2000))
        return try await analyzeDetailed(type, imagesJPEG: [], context: context, recipeID: recipeID).output
    }

    /// Bis zu vier Fotos zusammen auswerten (z. B. Vorderseite, Etikett, Mängel).
    public func analyze<Output: Decodable>(
        _ type: Output.Type,
        imagesJPEG: [Data],
        context: [String: String] = [:],
        recipeID: String? = nil
    ) async throws -> Output {
        try await analyzeDetailed(type, imagesJPEG: imagesJPEG, context: context, recipeID: recipeID).output
    }

    /// Wie `analyze`, sagt aber zusätzlich, ob das Ergebnis schon auf dem iPhone gespeichert war
    /// (gleiches Foto, gleiche Angaben). Dann wurde nichts verschickt.
    public func analyzeDetailed<Output: Decodable>(
        _ type: Output.Type,
        imagesJPEG: [Data],
        context: [String: String] = [:],
        recipeID: String? = nil
    ) async throws -> (output: Output, fromCache: Bool) {
        // Apps mit mehreren Auswertungen nennen das Rezept; sonst gilt die Kennung der App.
        let appID = recipeID ?? self.appID
        guard let baseURL = proxy.baseURL else {
            guard let demoResult else { throw AnalysisError.notConfigured }
            // Automatische Bildschirmfotos (`-shotScan`) warten nicht künstlich: Das Foto soll das Ergebnis zeigen,
            // nicht den Analyse-Moment.
            let isShot = UserDefaults.standard.bool(forKey: "shotScan")
            try await Task.sleep(nanoseconds: isShot ? 300_000_000 : 2_600_000_000)
            return (try Self.decode(Output.self, from: demoResult), false)
        }

        let images = Array(imagesJPEG.prefix(4))
        let locale = AppLanguage.current, region = AppLanguage.region
        if reusesAnswers, let saved = ResultCache.load(cacheKey(appID: appID, images: images, context: context, locale: locale, region: region)),
           let envelope = try? JSONDecoder().decode(Envelope<Output>.self, from: saved) {
            return (envelope.result, true)
        }

        // Letzte Schranke vor dem Versand: ohne Zustimmung geht nichts raus.
        if let consentService, !AIConsent.isGiven(for: consentService) { throw AnalysisError.consentMissing }

        let request = try makeRequest(
            baseURL: baseURL, appID: appID, images: images, context: context, locale: locale, region: region, stream: false
        )

        var lastError: AnalysisError = .server(retryable: true)
        for attempt in 0..<2 {
            do {
                let (data, response) = try await session.data(for: request)
                let status = (response as? HTTPURLResponse)?.statusCode ?? 0
                switch status {
                case 200:
                    let envelope = try JSONDecoder().decode(Envelope<Output>.self, from: data)
                    remember(data, appID: appID, images: images, context: context, locale: locale, region: region)
                    return (envelope.result, false)
                case 429:
                    throw AnalysisError.rateLimited
                case 423:
                    throw AnalysisError.paused
                case 503, 502, 500:
                    lastError = .server(retryable: true)
                default:
                    throw AnalysisError.server(retryable: false)
                }
            } catch let error as AnalysisError {
                throw error
            } catch is DecodingError {
                lastError = .unreadable
            } catch let error as URLError where [.notConnectedToInternet, .networkConnectionLost, .dataNotAllowed].contains(error.code) {
                throw AnalysisError.offline
            } catch let error as URLError where error.code == .cancelled {
                throw CancellationError()
            } catch let error as URLError where error.code == .timedOut {
                // Kein zweiter Versuch: Der Nutzer hat schon lange gewartet.
                throw AnalysisError.server(retryable: true)
            } catch is CancellationError {
                throw CancellationError()
            } catch {
                lastError = .server(retryable: true)
            }
            if attempt == 0 { try await Task.sleep(nanoseconds: 800_000_000) }
        }
        throw lastError
    }

    /// Schlüssel der gespeicherten Antwort nach der zuletzt bekannten Fassung des Rezepts.
    func cacheKey(appID: String, images: [Data], context: [String: String], locale: String, region: String) -> String {
        ResultCache.key(appID: appID, build: build, recipe: ResultCache.recipe(for: appID), locale: locale, region: region, context: context, images: images)
    }

    /// Antwort für dieselbe Anfrage merken (am Stück und als Strom gleich).
    func remember(_ data: Data, appID: String, images: [Data], context: [String: String], locale: String, region: String) {
        // Zustimmung während der Auswertung zurückgenommen: Dann bleibt auch diese Antwort nicht liegen.
        guard reusesAnswers, consentService.map({ AIConsent.isGiven(for: $0) }) ?? true else { return }
        // Neue Fassung des Rezepts: Antworten nach der alten kommen nicht mehr vor.
        ResultCache.noteRecipe((try? JSONDecoder().decode(Origin.self, from: data))?.meta.recipe, for: appID)
        ResultCache.store(data, for: cacheKey(appID: appID, images: images, context: context, locale: locale, region: region))
    }

    /// Die Anfrage an den Vermittler. `stream: true` bittet um Teil-Ergebnisse während des Wartens; sonst ist der
    /// Inhalt genau wie bisher (das Feld `stream` fehlt dann ganz). Übertragen wird in beiden Fällen dasselbe.
    func makeRequest(baseURL: URL, appID: String, images: [Data], context: [String: String], locale: String, region: String, stream: Bool) throws -> URLRequest {
        var request = URLRequest(url: baseURL.appendingPathComponent("v1/analyze"))
        request.httpMethod = "POST"
        request.timeoutInterval = 75
        request.setValue("application/json", forHTTPHeaderField: "Content-Type")
        request.setValue(proxy.sharedSecret, forHTTPHeaderField: "X-App-Secret")
        request.setValue(DeviceID.value, forHTTPHeaderField: "X-Device-Id")
        let body = RequestBody(
            app: appID, locale: locale, region: region, context: context,
            images: images.map { $0.base64EncodedString() },
            services: consentService.map { [$0.id] },
            stream: stream ? true : nil
        )
        request.httpBody = try JSONEncoder().encode(body)
        return request
    }

    static func decode<Output: Decodable>(_ type: Output.Type, from data: Data) throws -> Output {
        do {
            return try JSONDecoder().decode(Output.self, from: data)
        } catch {
            throw AnalysisError.unreadable
        }
    }

    private struct RequestBody: Encodable {
        let app: String
        let locale: String
        let region: String
        let context: [String: String]
        let images: [String]
        /// Dienste, denen der Nutzer zugestimmt hat. Der Proxy sendet nur an diese.
        let services: [String]?
        /// Nur gesetzt, wenn Teil-Ergebnisse gewünscht sind; `nil` wird nicht mitgeschickt.
        let stream: Bool?
    }

    private struct Origin: Decodable {
        struct Meta: Decodable { let recipe: String }
        let meta: Meta
    }

    struct Envelope<T: Decodable>: Decodable {
        let result: T
    }
}
