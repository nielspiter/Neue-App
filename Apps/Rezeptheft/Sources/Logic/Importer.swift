import Foundation
import UIKit
import Vision

/// Holt Rezepte auf dem iPhone: Webseite laden und lesen, Text aus Fotos erkennen. Kein Server, keine KI.
enum Importer {
    enum Failure: Error, Equatable {
        case invalidLink, blocked, noRecipe, noText
        /// Kein oder zu schlechtes Netz: später noch einmal versuchen.
        case network
        /// Das Netz geht, aber diese Seite antwortet nicht oder nur ungesichert.
        case unreachable
    }

    /// Erster Link in einem Text (z. B. aus der Zwischenablage oder einer geteilten Bildunterschrift).
    static func firstURL(in text: String) -> URL? {
        guard let detector = try? NSDataDetector(types: NSTextCheckingResult.CheckingType.link.rawValue) else { return nil }
        let range = NSRange(text.startIndex..., in: text)
        return detector.matches(in: text, options: [], range: range).compactMap(\.url)
            .first { $0.scheme == "https" || $0.scheme == "http" }.map(secure)
    }

    /// Was aus dem Teilen-Menü kam: als Link holen oder als Text lesen.
    enum Shared: Equatable { case link(String), text(String) }

    /// Ein übergebener Link geht vor. Sonst zählt ein vollständig mitgeschicktes Rezept, dann ein Link im Text
    /// (TikTok und Instagram schicken oft „Schau mal … https://…“), zuletzt der Text selbst.
    static func shared(_ item: SharedItem) -> Shared {
        if let link = item.link { return .link(firstURL(in: link)?.absoluteString ?? link) }
        let text = item.text ?? ""
        let draft = RecipeReader.parseText(text)
        if !draft.ingredients.isEmpty, !draft.steps.isEmpty { return .text(text) }
        if let url = firstURL(in: text) { return .link(url.absoluteString) }
        return .text(text)
    }

    /// Kurzer Name eines wartenden Eintrags: Adresse ohne Vorsatz oder erste Zeile des Textes.
    static func label(_ item: SharedItem) -> String {
        let full: String
        switch shared(item) {
        case .link(let link):
            guard let parts = URLComponents(string: link), let host = parts.host else { full = link; break }
            full = (host.hasPrefix("www.") ? String(host.dropFirst(4)) : host) + (parts.path == "/" ? "" : parts.path)
        case .text(let text):
            full = text.split(whereSeparator: \.isNewline).first.map(String.init) ?? text
        }
        return full.count > 60 ? String(full.prefix(59)) + "…" : full
    }

    /// Liegt es am Netz oder an der Seite? Bei Zeitüberschreitung im Zweifel am Netz.
    static func failure(for error: Error) -> Failure {
        guard let code = (error as? URLError)?.code else { return .unreachable }
        switch code {
        case .notConnectedToInternet, .networkConnectionLost, .timedOut, .dataNotAllowed, .internationalRoamingOff, .callIsActive, .cancelled:
            return .network
        default:
            return .unreachable
        }
    }

    /// Dieselbe Seite? Ohne „www.“, Schrägstrich am Ende und Anhänge zur Verfolgung; Video-Kennungen (`v=`) und Seiten-Nummern zählen.
    static func samePage(_ a: String, _ b: String) -> Bool {
        guard let first = pageKey(a), let second = pageKey(b) else { return false }
        return first == second
    }

    static func pageKey(_ link: String) -> String? {
        guard let parts = URLComponents(string: link), let rawHost = parts.host?.lowercased() else { return nil }
        let host = rawHost.hasPrefix("www.") ? String(rawHost.dropFirst(4)) : rawHost
        var path = parts.path
        while path.hasSuffix("/") { path.removeLast() }
        let ignored = ["fbclid", "gclid", "igsh", "igshid", "si", "feature", "ref", "is_from_webapp", "sender_device", "_r", "_t"]
        let query = (parts.queryItems ?? [])
            .filter { !$0.name.hasPrefix("utm_") && !ignored.contains($0.name) }
            .map { $0.name + "=" + ($0.value ?? "") }
            .sorted()
            .joined(separator: "&")
        return host + path + "?" + query
    }

    /// „http://“ (auch aus „kochseite.de“ ohne Vorsatz) auf „https://“ heben: iOS lädt nur gesicherte Seiten.
    static func secure(_ url: URL) -> URL {
        guard url.scheme?.lowercased() == "http", var parts = URLComponents(url: url, resolvingAgainstBaseURL: false) else { return url }
        parts.scheme = "https"
        return parts.url ?? url
    }

    /// Eigene Sitzung ohne Speicher: keine Cookies und kein Zwischenspeicher bleiben auf dem iPhone.
    private static let session: URLSession = {
        let configuration = URLSessionConfiguration.ephemeral
        configuration.timeoutIntervalForRequest = 20
        configuration.timeoutIntervalForResource = 45
        return URLSession(configuration: configuration)
    }()

    /// Ergebnis eines Imports. Bei `noRecipe` steht in `partial`, was trotzdem gelesen wurde (Titel, Text),
    /// damit „Trotzdem prüfen“ damit in die Prüfansicht führen kann.
    struct Outcome {
        var result: Result<RecipeDraft, Failure>
        var partial: RecipeDraft?
    }

    /// Lädt die Seite (wie ein Browser) und liest das Rezept. Das Bild wird mitgeladen, wenn vorhanden.
    static func fromLink(_ raw: String) async -> Result<RecipeDraft, Failure> {
        await readLink(raw).result
    }

    /// Wie `fromLink`, liefert bei einer Seite ohne vollständiges Rezept zusätzlich das Gelesene.
    static func readLink(_ raw: String) async -> Outcome {
        guard let url = firstURL(in: raw) ?? URL(string: raw.trimmingCharacters(in: .whitespacesAndNewlines)).map(secure),
              url.scheme == "https", url.host != nil else { return Outcome(result: .failure(.invalidLink)) }
        var request = URLRequest(url: url, timeoutInterval: 20)
        request.setValue("Mozilla/5.0 (iPhone; CPU iPhone OS 17_0 like Mac OS X) AppleWebKit/605.1.15 (KHTML, like Gecko) Version/17.0 Mobile/15E148 Safari/604.1",
                         forHTTPHeaderField: "User-Agent")
        request.setValue("text/html,application/xhtml+xml", forHTTPHeaderField: "Accept")
        let loaded: (Data, URLResponse)
        do {
            loaded = try await session.data(for: request)
        } catch {
            return Outcome(result: .failure(failure(for: error)))
        }
        let data = loaded.0
        let finalURL = loaded.1.url ?? url
        if let status = (loaded.1 as? HTTPURLResponse)?.statusCode, status >= 400 {
            return Outcome(result: .failure(.blocked))
        }
        let html = text(data, charset: loaded.1.textEncodingName)
        guard var draft = RecipeReader.parseHTML(html, url: finalURL) else {
            var partial = RecipeReader.partialHTML(html, url: finalURL)
            if let imageURL = partial.imageURL.flatMap({ URL(string: $0, relativeTo: finalURL) }) {
                partial.imageData = await loadImage(imageURL)
            }
            return Outcome(result: .failure(.noRecipe), partial: partial)
        }
        if let imageURL = draft.imageURL.flatMap({ URL(string: $0, relativeTo: finalURL) }) {
            draft.imageData = await loadImage(imageURL)
        }
        return Outcome(result: .success(draft))
    }

    /// Seitentext in der angegebenen Kodierung; ohne Angabe UTF-8, sonst Westeuropa (Windows).
    static func text(_ data: Data, charset: String?) -> String {
        if let name = charset {
            let encoding = CFStringConvertIANACharSetNameToEncoding(name as CFString)
            if encoding != kCFStringEncodingInvalidId {
                let value = String.Encoding(rawValue: CFStringConvertEncodingToNSStringEncoding(encoding))
                if let text = String(data: data, encoding: value) { return text }
            }
        }
        return String(data: data, encoding: .utf8) ?? String(data: data, encoding: .windowsCP1252)
            ?? String(data: data, encoding: .isoLatin1) ?? ""
    }

    /// Bild laden und verkleinern (spart Platz auf dem iPhone).
    static func loadImage(_ url: URL) async -> Data? {
        guard let loaded = try? await session.data(from: url), let image = UIImage(data: loaded.0) else { return nil }
        return shrink(image)
    }

    static func shrink(_ image: UIImage, maxSide: CGFloat = 1200) -> Data? {
        let side = max(image.size.width, image.size.height)
        guard side > 0 else { return nil }
        let scale = min(1, maxSide / side)
        let size = CGSize(width: image.size.width * scale, height: image.size.height * scale)
        let format = UIGraphicsImageRendererFormat()
        format.scale = 1
        let resized = UIGraphicsImageRenderer(size: size, format: format).image { _ in image.draw(in: CGRect(origin: .zero, size: size)) }
        return resized.jpegData(compressionQuality: 0.8)
    }

    /// Texterkennung von Apple auf dem Gerät (mehrere Seiten möglich), dann als Text lesen.
    static func fromImages(_ images: [UIImage], origin: String) async -> Result<RecipeDraft, Failure> {
        await readImages(images, origin: origin).result
    }

    /// Wie `fromImages`; ist der erkannte Text kein vollständiges Rezept, steht er in `partial` (als Schritte).
    static func readImages(_ images: [UIImage], origin: String) async -> Outcome {
        var text = ""
        var doubtful: [String] = []
        for image in images {
            if Task.isCancelled { break }
            let page = await recognize(image)
            if !page.text.isEmpty { text += page.text + "\n" }
            doubtful += page.doubtful
        }
        guard text.trimmingCharacters(in: .whitespacesAndNewlines).count > 10 else { return Outcome(result: .failure(.noText)) }
        var draft = RecipeReader.parseText(text, wrapped: true, doubtful: doubtful)
        draft.origin = origin
        if origin == "photo", let first = images.first { draft.imageData = shrink(first) }
        if draft.isUsable { return Outcome(result: .success(draft)) }
        var partial = draft
        if partial.ingredients.isEmpty && partial.steps.isEmpty {
            partial.steps = RecipeReader.textLines(text)
        }
        return Outcome(result: .failure(.noRecipe), partial: partial)
    }

    /// Erkannter Text; `doubtful`: Zeilen, bei denen sich Apples Texterkennung selbst nicht sicher ist.
    static func recognize(_ image: UIImage) async -> (text: String, doubtful: [String]) {
        guard let cg = image.cgImage else { return ("", []) }
        let orientation = image.cgOrientation
        let first = AppLanguage.current
        // Synchron im Hintergrund ausführen, Ergebnis danach lesen (kein Rückruf, der doppelt kommen könnte).
        return await Task.detached(priority: .userInitiated) {
            let request = VNRecognizeTextRequest()
            request.recognitionLevel = .accurate
            request.usesLanguageCorrection = true
            // Nur Sprachen, die dieses iOS wirklich lesen kann: eine unbekannte ließe die ganze Erkennung scheitern.
            let supported = (try? request.supportedRecognitionLanguages()) ?? ["en-US"]
            request.recognitionLanguages = languages(first: first, supported: supported)
            let handler = VNImageRequestHandler(cgImage: cg, orientation: orientation)
            guard (try? handler.perform([request])) != nil else { return ("", []) }
            let lines = (request.results ?? []).compactMap { $0.topCandidates(1).first }
            return (lines.map(\.string).joined(separator: "\n"), lines.filter { $0.confidence < 0.5 }.map(\.string))
        }.value
    }

    /// Erkennungssprachen: die der App zuerst, dann die übrigen; nur, was `supported` enthält.
    static func languages(first: String, supported: [String]) -> [String] {
        let order = [first] + AppLanguage.codes.filter { $0 != first }
        let list = order.compactMap { code in supported.first { $0.lowercased().hasPrefix(code) } }
        return list.isEmpty ? ["en-US"] : list
    }

    static func message(_ failure: Failure) -> String {
        switch failure {
        case .invalidLink: return T("import.error.link")
        case .network: return T("import.error.network")
        case .unreachable: return T("import.error.unreachable")
        case .blocked: return T("import.error.blocked")
        case .noRecipe: return T("import.error.norecipe")
        case .noText: return T("import.error.notext")
        }
    }
}

extension UIImage {
    var cgOrientation: CGImagePropertyOrientation {
        switch imageOrientation {
        case .up: return .up
        case .down: return .down
        case .left: return .left
        case .right: return .right
        case .upMirrored: return .upMirrored
        case .downMirrored: return .downMirrored
        case .leftMirrored: return .leftMirrored
        case .rightMirrored: return .rightMirrored
        @unknown default: return .up
        }
    }
}
