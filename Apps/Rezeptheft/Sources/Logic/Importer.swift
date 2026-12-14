import Foundation
import UIKit
import Vision

/// Holt Rezepte auf dem iPhone: Webseite laden und lesen, Text aus Fotos erkennen. Kein Server, keine KI.
enum Importer {
    enum Failure: Error, Equatable {
        case invalidLink, network, noRecipe, noText
    }

    /// Erster Link in einem Text (z. B. aus der Zwischenablage oder einer geteilten Bildunterschrift).
    static func firstURL(in text: String) -> URL? {
        guard let detector = try? NSDataDetector(types: NSTextCheckingResult.CheckingType.link.rawValue) else { return nil }
        let range = NSRange(text.startIndex..., in: text)
        return detector.matches(in: text, options: [], range: range).compactMap(\.url)
            .first { $0.scheme == "https" || $0.scheme == "http" }
    }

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
        guard let url = firstURL(in: raw) ?? URL(string: raw.trimmingCharacters(in: .whitespacesAndNewlines)),
              url.scheme?.hasPrefix("http") == true else { return Outcome(result: .failure(.invalidLink)) }
        var request = URLRequest(url: url, timeoutInterval: 20)
        request.setValue("Mozilla/5.0 (iPhone; CPU iPhone OS 17_0 like Mac OS X) AppleWebKit/605.1.15 (KHTML, like Gecko) Version/17.0 Mobile/15E148 Safari/604.1",
                         forHTTPHeaderField: "User-Agent")
        request.setValue("text/html,application/xhtml+xml", forHTTPHeaderField: "Accept")
        guard let loaded = try? await URLSession.shared.data(for: request) else { return Outcome(result: .failure(.network)) }
        let data = loaded.0
        let finalURL = loaded.1.url ?? url
        let html = String(data: data, encoding: .utf8) ?? String(data: data, encoding: .isoLatin1) ?? ""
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

    /// Bild laden und verkleinern (spart Platz auf dem iPhone).
    static func loadImage(_ url: URL) async -> Data? {
        guard let loaded = try? await URLSession.shared.data(from: url), let image = UIImage(data: loaded.0) else { return nil }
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
        for image in images {
            let page = await recognize(image)
            if !page.isEmpty { text += page + "\n" }
        }
        guard text.trimmingCharacters(in: .whitespacesAndNewlines).count > 10 else { return Outcome(result: .failure(.noText)) }
        var draft = RecipeReader.parseText(text)
        draft.origin = origin
        if origin == "photo", let first = images.first { draft.imageData = shrink(first) }
        if draft.isUsable { return Outcome(result: .success(draft)) }
        var partial = draft
        if partial.ingredients.isEmpty && partial.steps.isEmpty {
            partial.steps = RecipeReader.textLines(text)
        }
        return Outcome(result: .failure(.noRecipe), partial: partial)
    }

    static func recognize(_ image: UIImage) async -> String {
        guard let cg = image.cgImage else { return "" }
        let orientation = image.cgOrientation
        // Synchron im Hintergrund ausführen, Ergebnis danach lesen (kein Rückruf, der doppelt kommen könnte).
        return await Task.detached(priority: .userInitiated) {
            let request = VNRecognizeTextRequest()
            request.recognitionLevel = .accurate
            request.usesLanguageCorrection = true
            request.recognitionLanguages = ["de-DE", "en-US", "fr-FR", "es-ES", "it-IT", "pt-BR", "nl-NL", "pl-PL"]
            let handler = VNImageRequestHandler(cgImage: cg, orientation: orientation)
            guard (try? handler.perform([request])) != nil else { return "" }
            let lines = (request.results ?? []).compactMap { $0.topCandidates(1).first?.string }
            return lines.joined(separator: "\n")
        }.value
    }

    static func message(_ failure: Failure) -> String {
        switch failure {
        case .invalidLink: return T("import.error.link")
        case .network: return T("import.error.network")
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
