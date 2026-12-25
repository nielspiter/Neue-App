import Foundation
import PDFKit
import PhotosUI
import SwiftUI
import UIKit
import PhotoCore

/// Liest ein Handwerker-Angebot (Foto, Bildschirmfoto oder PDF) über das Vermittler-Rezept `repairquote`.
/// Die Bilder gehen nur zur Auswertung an den KI-Dienst; gespeichert werden nur die erklärten Zeilen.
enum QuoteReader {
    static let recipeID = "repairquote"

    static var client: AnalysisClient {
        AnalysisClient(appID: recipeID, proxy: AppRecipe.config.proxy, demoResult: demoResult)
    }

    /// Beispiel, solange kein Vermittler eingerichtet ist (nur Entwicklung und Bildschirmfotos).
    private static var demoResult: Data? {
        Bundle.main.url(forResource: "DemoQuote", withExtension: "json").flatMap { try? Data(contentsOf: $0) }
    }

    /// Was die KI über den Fall wissen soll: Schaden, frühere Schätzung, Lage. Nichts Persönliches.
    static func context(title: String, category: String, estimate: PriceEstimate?) -> [String: String] {
        var context: [String: String] = ["repair": "\(title) (\(category))"]
        if let estimate, estimate.high > 0 {
            context["estimate"] = "\(Int(estimate.low.rounded()))–\(Int(estimate.high.rounded())) \(estimate.currency)"
        }
        if let area = AppRecipe.context(answers: OnboardingStore.load())["area"] { context["area"] = area }
        return context
    }

    static func read(images: [Data], context: [String: String]) async throws -> QuoteReview {
        try await client.analyze(QuoteReview.self, imagesJPEG: Array(images.prefix(4)), context: context)
    }

    /// Fotos aus der Mediathek, verkleinert und ohne Standortdaten.
    static func images(from items: [PhotosPickerItem]) async -> [Data] {
        var result: [Data] = []
        for item in items.prefix(4) {
            guard let raw = try? await item.loadTransferable(type: Data.self),
                  let image = ImagePrep.downsampled(data: raw),
                  let jpeg = ImagePrep.uploadJPEG(image) else { continue }
            result.append(jpeg)
        }
        return result
    }

    /// Die ersten Seiten eines PDF-Angebots als Bilder.
    static func images(fromPDF url: URL) -> [Data] {
        let scoped = url.startAccessingSecurityScopedResource()
        defer { if scoped { url.stopAccessingSecurityScopedResource() } }
        guard let document = PDFDocument(url: url) else { return [] }
        var result: [Data] = []
        for index in 0..<min(document.pageCount, 4) {
            guard let page = document.page(at: index) else { continue }
            let bounds = page.bounds(for: .mediaBox)
            let scale = 1600 / max(bounds.width, bounds.height, 1)
            let image = page.thumbnail(of: CGSize(width: bounds.width * scale, height: bounds.height * scale), for: .mediaBox)
            if let jpeg = ImagePrep.uploadJPEG(image) { result.append(jpeg) }
        }
        return result
    }

    /// Fragen an den Betrieb als Text zum Teilen.
    static func questionsText(company: String, questions: [String]) -> String {
        let greeting = company.isEmpty ? T("quote.ask.greeting") : T("quote.ask.greeting.named", company)
        let list = questions.enumerated().map { "\($0.offset + 1). \($0.element)" }.joined(separator: "\n")
        return "\(greeting)\n\n\(T("quote.ask.intro"))\n\n\(list)\n\n\(T("quote.ask.closing"))"
    }
}
