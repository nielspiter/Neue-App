import Foundation

public enum AnalysisError: LocalizedError, Equatable {
    case notConfigured
    case offline
    case rateLimited
    case server(retryable: Bool)
    case unreadable

    public var errorDescription: String? {
        switch self {
        case .notConfigured: return L("error.notConfigured")
        case .offline: return L("error.offline")
        case .rateLimited: return L("error.rateLimited")
        case .server: return L("error.server")
        case .unreadable: return L("error.unreadable")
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
    private let session: URLSession

    public init(appID: String, proxy: ProxyConfig, demoResult: Data? = nil, session: URLSession = .shared) {
        self.appID = appID
        self.proxy = proxy
        self.demoResult = demoResult
        self.session = session
    }

    /// `true`, wenn noch kein Proxy eingerichtet ist und Beispiel-Ergebnisse gezeigt werden.
    public var isDemo: Bool { !proxy.isConfigured && demoResult != nil }

    public func analyze<Output: Decodable>(
        _ type: Output.Type,
        imageJPEG: Data,
        context: [String: String] = [:]
    ) async throws -> Output {
        guard let baseURL = proxy.baseURL else {
            guard let demoResult else { throw AnalysisError.notConfigured }
            try await Task.sleep(nanoseconds: 2_600_000_000)
            return try Self.decode(Output.self, from: demoResult)
        }

        var request = URLRequest(url: baseURL.appendingPathComponent("v1/analyze"))
        request.httpMethod = "POST"
        request.timeoutInterval = 60
        request.setValue("application/json", forHTTPHeaderField: "Content-Type")
        request.setValue(proxy.sharedSecret, forHTTPHeaderField: "X-App-Secret")
        request.setValue(DeviceID.value, forHTTPHeaderField: "X-Device-Id")
        let body = RequestBody(app: appID, locale: AppLanguage.current, context: context, image: imageJPEG.base64EncodedString())
        request.httpBody = try JSONEncoder().encode(body)

        var lastError: AnalysisError = .server(retryable: true)
        for attempt in 0..<2 {
            do {
                let (data, response) = try await session.data(for: request)
                let status = (response as? HTTPURLResponse)?.statusCode ?? 0
                switch status {
                case 200:
                    let envelope = try JSONDecoder().decode(Envelope<Output>.self, from: data)
                    return envelope.result
                case 429:
                    throw AnalysisError.rateLimited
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
            } catch {
                lastError = .server(retryable: true)
            }
            if attempt == 0 { try await Task.sleep(nanoseconds: 800_000_000) }
        }
        throw lastError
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
        let context: [String: String]
        let image: String
    }

    private struct Envelope<T: Decodable>: Decodable {
        let result: T
    }
}
