import UIKit

/// Beispielstapel zum Ausprobieren ohne Foto: ein erfundenes Skript über Diabetes, Deutsch oder Englisch.
/// Fachangaben geprüft am 24.12.2026 an: American Diabetes Association, Standards of Care in Diabetes 2026, Abschnitt 2
/// (PMC12690183), und StatPearls „Physiology, Pancreas“ (NBK459261).
enum SampleDeck {
    private struct Page: Decodable {
        let sampleTitle: String
        let page: [String]
        enum CodingKeys: String, CodingKey { case sampleTitle = "sample_title", page }
    }

    static func data(language: String = AppSprache.code) -> Data? {
        let name = language == "de" ? "DemoStudy" : "DemoStudyEN"
        guard let url = Bundle.main.url(forResource: name, withExtension: "json") else { return nil }
        return try? Data(contentsOf: url)
    }

    static func analysis(language: String = AppSprache.code) -> StudyAnalysis? {
        data(language: language).flatMap { try? JSONDecoder().decode(StudyAnalysis.self, from: $0) }
    }

    static func makeDeck(now: Date = .now) -> Deck? {
        guard let analysis = analysis() else { return nil }
        let deck = analysis.shufflingOptions().makeDeck(photos: [pageJPEG()].compactMap { $0 }, now: now)
        if let title = page()?.sampleTitle { deck.title = title }
        return deck
    }

    private static func page() -> Page? {
        data().flatMap { try? JSONDecoder().decode(Page.self, from: $0) }
    }

    /// Die Skriptseite als Bild, damit auch im Beispiel jede Karte ihre Stelle zeigen kann.
    static func pageJPEG() -> Data? {
        guard let lines = page()?.page else { return nil }
        let size = CGSize(width: 1080, height: 1440)
        let format = UIGraphicsImageRendererFormat()
        format.scale = 1
        let image = UIGraphicsImageRenderer(size: size, format: format).image { context in
            UIColor(red: 0.99, green: 0.985, blue: 0.965, alpha: 1).setFill()
            context.fill(CGRect(origin: .zero, size: size))
            var y: CGFloat = 90
            for line in lines {
                let isTitle = line.hasPrefix("#")
                let text = isTitle ? String(line.dropFirst(2)) : line
                let font = isTitle ? UIFont.systemFont(ofSize: 50, weight: .semibold) : UIFont.systemFont(ofSize: 38)
                let attributes: [NSAttributedString.Key: Any] = [.font: font, .foregroundColor: UIColor(white: 0.13, alpha: 1)]
                if isTitle, y > 100 { y += 34 }
                (text as NSString).draw(in: CGRect(x: 90, y: y, width: 900, height: 120), withAttributes: attributes)
                y += isTitle ? 92 : 68
            }
        }
        return image.jpegData(compressionQuality: 0.8)
    }
}
