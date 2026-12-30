import Foundation

/// Teil-Ergebnis während des Wartens: die Felder, die der Vermittler schon fertig gemeldet hat, in fester Reihenfolge
/// (z. B. "item.category", dann "listing.title"). Jeder Wert ist schon geprüft und steht so auch im Endergebnis.
/// Bleibt nur im Speicher, solange die Auswertung läuft.
public struct PartialAnalysis: Equatable, Sendable {
    /// Gemeldete Pfade in der Reihenfolge ihres Eintreffens.
    public private(set) var paths: [String] = []
    private var values: [String: Data] = [:]

    public init() {}

    public var isEmpty: Bool { paths.isEmpty }
    public var count: Int { paths.count }

    public func has(_ path: String) -> Bool { values[path] != nil }

    /// Text an einem Pfad (leer oder fehlend: `nil`).
    public func string(_ path: String) -> String? {
        guard let text = decode(String.self, at: path)?.trimmingCharacters(in: .whitespacesAndNewlines), !text.isEmpty else { return nil }
        return text
    }

    /// Wert an einem Pfad in einem eigenen Format der App (z. B. Zustand oder Preis).
    public func decode<T: Decodable>(_ type: T.Type, at path: String) -> T? {
        guard let data = values[path] else { return nil }
        return try? JSONDecoder().decode(T.self, from: data)
    }

    /// Feld hinzufügen oder ersetzen (Reihenfolge bleibt die des ersten Eintreffens).
    public mutating func set(_ path: String, json: Data) {
        if values[path] == nil { paths.append(path) }
        values[path] = json
    }
}

/// Eine Zeile aus dem Strom des Vermittlers (NDJSON).
enum StreamLine: Equatable {
    case partial(path: String, value: Data)
    /// Endergebnis; die Zeile selbst hat das gewohnte Format (`result`, `provider`, `meta`).
    case result(Data)
    case error(status: Int, retryable: Bool)

    /// Liest eine Zeile. Unbekanntes oder Kaputtes gibt `nil` (wird übersprungen).
    static func parse(_ line: Data) -> StreamLine? {
        guard let object = try? JSONSerialization.jsonObject(with: line) as? [String: Any],
              let type = object["type"] as? String else { return nil }
        switch type {
        case "partial":
            guard let path = object["path"] as? String, !path.isEmpty, let value = object["value"],
                  let data = try? JSONSerialization.data(withJSONObject: value, options: [.fragmentsAllowed]) else { return nil }
            return .partial(path: path, value: data)
        case "result":
            return object["result"] == nil ? nil : .result(line)
        case "error":
            let status = (object["status"] as? Int) ?? 500
            let retryable = (object["retryable"] as? Bool) ?? (status >= 500)
            return .error(status: status, retryable: retryable)
        default:
            return nil
        }
    }
}

public extension AnalysisClient {
    /// Wie `analyzeDetailed`, zeigt aber während des Wartens, was schon fertig ist (`onPartial`, auf dem Hauptthread).
    /// Übertragen wird genau dasselbe wie bei `analyzeDetailed`. Kann der Vermittler (oder das Rezept) keine Teile
    /// schicken, kommt das Ergebnis wie bisher am Stück. Bricht der Strom mit einem Fehler ab, den ein zweiter Versuch
    /// lösen kann, wertet die App wie bisher noch einmal ohne Strom aus (`analyzeDetailed`).
    func analyzeStreaming<Output: Decodable>(
        _ type: Output.Type,
        imagesJPEG: [Data],
        context: [String: String] = [:],
        recipeID: String? = nil,
        onPartial: @escaping @MainActor (PartialAnalysis) -> Void
    ) async throws -> (output: Output, fromCache: Bool) {
        let appID = recipeID ?? self.appID
        // Beispiel-Ergebnisse und schon gespeicherte Ergebnisse brauchen keinen Strom.
        guard let baseURL = proxy.baseURL else {
            return try await analyzeDetailed(type, imagesJPEG: imagesJPEG, context: context, recipeID: recipeID)
        }
        let images = Array(imagesJPEG.prefix(4))
        let locale = AppLanguage.current, region = AppLanguage.region
        if reusesAnswers, ResultCache.load(cacheKey(appID: appID, images: images, context: context, locale: locale, region: region)) != nil {
            return try await analyzeDetailed(type, imagesJPEG: imagesJPEG, context: context, recipeID: recipeID)
        }
        if let consentService, !AIConsent.isGiven(for: consentService) { throw AnalysisError.consentMissing }

        let request = try makeRequest(baseURL: baseURL, appID: appID, images: images, context: context, locale: locale, region: region, stream: true)
        let fallback: () async throws -> (output: Output, fromCache: Bool) = {
            try await self.analyzeDetailed(type, imagesJPEG: imagesJPEG, context: context, recipeID: recipeID)
        }
        do {
            let (bytes, response) = try await session.bytes(for: request)
            let http = response as? HTTPURLResponse
            let status = http?.statusCode ?? 0
            let contentType = (http?.value(forHTTPHeaderField: "Content-Type") ?? "").lowercased()
            if status == 200 && contentType.contains("ndjson") {
                var partial = PartialAnalysis()
                for try await line in bytes.lines {
                    switch StreamLine.parse(Data(line.utf8)) {
                    case .partial(let path, let value):
                        partial.set(path, json: value)
                        let snapshot = partial
                        await onPartial(snapshot)
                    case .result(let data):
                        let envelope = try JSONDecoder().decode(Envelope<Output>.self, from: data)
                        remember(data, appID: appID, images: images, context: context, locale: locale, region: region)
                        return (envelope.result, false)
                    case .error(let status, let retryable):
                        if let error = Self.finalError(status: status, retryable: retryable) { throw error }
                        return try await fallback()
                    case nil:
                        continue
                    }
                }
                // Strom ohne Abschluss-Zeile: wie ein abgerissener Versuch.
                return try await fallback()
            }
            // Vermittler ohne Strom (ältere Fassung, Rezept ohne Reihenfolge): Antwort wie bisher am Stück.
            var data = Data()
            for try await byte in bytes { data.append(byte) }
            if status == 200 {
                let envelope = try JSONDecoder().decode(Envelope<Output>.self, from: data)
                remember(data, appID: appID, images: images, context: context, locale: locale, region: region)
                return (envelope.result, false)
            }
            if let error = Self.finalError(status: status, retryable: status >= 500) { throw error }
            return try await fallback()
        } catch let error as AnalysisError {
            throw error
        } catch is DecodingError {
            return try await fallback()
        } catch let error as URLError where [.notConnectedToInternet, .networkConnectionLost, .dataNotAllowed].contains(error.code) {
            throw AnalysisError.offline
        } catch let error as URLError where error.code == .cancelled {
            throw CancellationError()
        } catch let error as URLError where error.code == .timedOut {
            // Kein zweiter Versuch: Der Nutzer hat schon lange gewartet (wie bei `analyzeDetailed`).
            throw AnalysisError.server(retryable: true)
        } catch is CancellationError {
            throw CancellationError()
        } catch {
            return try await fallback()
        }
    }

    /// Fehler, bei denen ein zweiter Versuch nichts ändert; `nil` = noch einmal ohne Strom versuchen (`analyzeDetailed`).
    /// Die Fehlerart am Ende ist dieselbe wie bei `analyzeDetailed` (500/502/503 dort immer `.server(retryable: true)`).
    internal static func finalError(status: Int, retryable: Bool) -> AnalysisError? {
        switch status {
        case 429: return .rateLimited
        case 423: return .paused
        case 500, 502, 503: return retryable ? nil : .server(retryable: true)
        default: return .server(retryable: false)
        }
    }
}
