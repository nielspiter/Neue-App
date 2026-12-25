import UIKit

/// Beispielskripte: ein Diabetes-Skript zum Ausprobieren ohne Foto, dazu drei weitere Seiten für Bezahlseite und Bildschirmfotos.
/// Deutsch oder Englisch. Quellen aller Fachangaben: APP.md, Abschnitt „Beispielskripte“.
enum SampleDeck {
    /// Gesetzte Seite eines Beispielskripts.
    struct Page: Decodable {
        let sampleTitle: String
        let header: String
        let number: String
        /// Handschrift am Rand neben Zeile `noteLine`.
        let handwriting: String
        let noteLine: Int
        let page: [String]
        enum CodingKeys: String, CodingKey {
            case sampleTitle = "sample_title", header, number, handwriting, noteLine = "note_line", page
        }
    }

    static let names = ["diabetes", "antidiabetics", "kidney", "pancreas"]

    static func data(_ name: String = "diabetes", language: String = AppSprache.code) -> Data? {
        let suffix = language == "de" ? "DE" : "EN"
        // Das Diabetes-Skript ist zugleich die Beispiel-Auswertung des Foto-Ablaufs.
        let file = name == "diabetes" ? (suffix == "DE" ? "DemoStudy" : "DemoStudyEN") : "Sample-\(name)-\(suffix)"
        guard let url = Bundle.main.url(forResource: file, withExtension: "json") else { return nil }
        return try? Data(contentsOf: url)
    }

    /// Auswertung samt Stellen auf der gesetzten Seite.
    static func analysis(_ name: String = "diabetes", language: String = AppSprache.code) -> StudyAnalysis? {
        guard let data = data(name, language: language), let analysis = try? JSONDecoder().decode(StudyAnalysis.self, from: data) else { return nil }
        return page(name, language: language).map { analysis.located(in: [SamplePage($0).lines]) } ?? analysis
    }

    static func makeDeck(_ name: String = "diabetes", now: Date = .now) -> Deck? {
        guard let analysis = analysis(name) else { return nil }
        let deck = analysis.shufflingOptions().makeDeck(photos: [pageJPEG(name)].compactMap { $0 }, now: now)
        if let title = page(name)?.sampleTitle { deck.title = title }
        return deck
    }

    static func page(_ name: String = "diabetes", language: String = AppSprache.code) -> Page? {
        data(name, language: language).flatMap { try? JSONDecoder().decode(Page.self, from: $0) }
    }

    /// Die Skriptseite als Bild, damit auch im Beispiel jede Karte ihre Stelle zeigt.
    static func pageJPEG(_ name: String = "diabetes") -> Data? {
        page(name).flatMap { SamplePage($0).image().jpegData(compressionQuality: 0.85) }
    }

    static func ref(_ name: String) -> PageRef {
        PageRef(key: "sample-\(name)-\(AppSprache.code)", load: { pageJPEG(name) })
    }

    private final class PlaceBox {
        let places: [Place]
        init(_ places: [Place]) { self.places = places }
    }

    private static let memo = NSCache<NSString, PlaceBox>()

    /// Stellen einer Beispielseite, einmal berechnet.
    private static func places(_ name: String) -> [Place] {
        let key = "\(name)-\(AppSprache.code)" as NSString
        if let box = memo.object(forKey: key) { return box.places }
        guard let analysis = analysis(name) else { return [] }
        let places = Place.groups(analysis.cards.map(\.place) + analysis.questions.map(\.place)).map { $0.place }
        memo.setObject(PlaceBox(places), forKey: key)
        return places
    }

    /// Streifen für Seiten außerhalb des Speichers (Begrüßung, Bezahlseite). `known` = Stellen mit Marker statt Streifen.
    static func marks(_ name: String, known: Set<Int> = [], peeled: [Int: CGFloat] = [:]) -> [PageMark] {
        places(name).enumerated().map { index, place in
            let look: PageMark.Look
            if let share = peeled[index] { look = .peeled(share) } else { look = known.contains(index) ? .known : .covered(lifted: false) }
            return PageMark(id: "\(name)-\(index)", rects: place.answer, look: look)
        }
    }
}

/// Setzt eine Beispielseite. Lage aller Zeilen und Wörter steht damit fest, ohne Texterkennung.
struct SamplePage {
    static let size = CGSize(width: 1000, height: 1414)
    private static let left: CGFloat = 90
    private static let lineWidth: CGFloat = 830

    private struct Row {
        let text: String
        let font: UIFont
        let y: CGFloat
    }

    let page: SampleDeck.Page
    private let rows: [Row]

    init(_ page: SampleDeck.Page) {
        self.page = page
        var rows: [Row] = []
        var y: CGFloat = 140
        for line in page.page {
            let isTitle = line.hasPrefix("# ")
            let text = isTitle ? String(line.dropFirst(2)) : line
            if isTitle, !rows.isEmpty { y += 24 }
            rows.append(Row(text: text, font: Self.fitting(text, size: isTitle ? 35 : 33, weight: isTitle ? .semibold : .regular), y: y))
            y += 56
        }
        self.rows = rows
    }

    private static func serif(_ size: CGFloat, _ weight: UIFont.Weight) -> UIFont {
        let base = UIFont.systemFont(ofSize: size, weight: weight)
        return base.fontDescriptor.withDesign(.serif).map { UIFont(descriptor: $0, size: size) } ?? base
    }

    private static func width(_ text: String, _ font: UIFont) -> CGFloat {
        (text as NSString).size(withAttributes: [.font: font]).width
    }

    private static func fitting(_ text: String, size: CGFloat, weight: UIFont.Weight) -> UIFont {
        let font = serif(size, weight)
        let needed = width(text, font)
        return needed > lineWidth ? serif(size * lineWidth / needed, weight) : font
    }

    /// Zeilen und Wörter in Anteilen der Seite.
    var lines: [SourceFinder.Line] {
        rows.map { row in
            var words: [SourceFinder.Word] = []
            for part in row.text.split(separator: " ") {
                let before = Self.width(String(row.text[..<part.startIndex]), row.font)
                words.append(SourceFinder.Word(text: String(part), box: Self.fraction(x: Self.left + before, y: row.y, width: Self.width(String(part), row.font))))
            }
            return SourceFinder.Line(text: row.text, box: Self.fraction(x: Self.left, y: row.y, width: Self.width(row.text, row.font)), words: words)
        }
    }

    private static func fraction(x: CGFloat, y: CGFloat, width: CGFloat) -> CGRect {
        CGRect(x: x / size.width, y: y / size.height, width: width / size.width, height: 42 / size.height)
    }

    func image() -> UIImage {
        let format = UIGraphicsImageRendererFormat()
        format.scale = 1.5
        format.opaque = true
        return UIGraphicsImageRenderer(size: Self.size, format: format).image { context in
            let cg = context.cgContext
            UIColor(red: 0.985, green: 0.988, blue: 0.99, alpha: 1).setFill()
            context.fill(CGRect(origin: .zero, size: Self.size))
            let ink = UIColor(white: 0.12, alpha: 1)
            let small: [NSAttributedString.Key: Any] = [.font: Self.serif(25, .regular), .foregroundColor: UIColor(white: 0.36, alpha: 1)]
            (page.header as NSString).draw(at: CGPoint(x: Self.left, y: 62), withAttributes: small)
            let numberWidth = (page.number as NSString).size(withAttributes: small).width
            (page.number as NSString).draw(at: CGPoint(x: Self.left + Self.lineWidth - numberWidth, y: 62), withAttributes: small)
            UIColor(white: 0.62, alpha: 1).setFill()
            context.fill(CGRect(x: Self.left, y: 104, width: Self.lineWidth, height: 1.5))
            for row in rows {
                // Schrift mittig in der 42 hohen Zeile.
                let y = row.y + (42 - row.font.lineHeight) / 2
                (row.text as NSString).draw(at: CGPoint(x: Self.left, y: y), withAttributes: [.font: row.font, .foregroundColor: ink])
            }
            handwriting(cg)
            shade(cg)
        }
    }

    private func handwriting(_ cg: CGContext) {
        guard rows.indices.contains(page.noteLine), !page.handwriting.isEmpty else { return }
        let row = rows[page.noteLine]
        let font = UIFont(name: "BradleyHandITCTT-Bold", size: 34) ?? UIFont.italicSystemFont(ofSize: 32)
        cg.saveGState()
        cg.translateBy(x: Self.left + Self.width(row.text, row.font) + 26, y: row.y + 4)
        cg.rotate(by: -4 * .pi / 180)
        (page.handwriting as NSString).draw(at: .zero, withAttributes: [.font: font, .foregroundColor: UIColor(red: 0.18, green: 0.27, blue: 0.62, alpha: 1)])
        cg.restoreGState()
    }

    /// Falz links und ruhiges Fensterlicht, damit die Seite wie ein Foto und nicht wie eine Datei wirkt.
    private func shade(_ cg: CGContext) {
        let space = CGColorSpaceCreateDeviceRGB()
        func gradient(_ from: CGFloat, _ to: CGFloat) -> CGGradient? {
            let colors = [UIColor(red: 0.10, green: 0.11, blue: 0.16, alpha: from).cgColor, UIColor(red: 0.10, green: 0.11, blue: 0.16, alpha: to).cgColor]
            return CGGradient(colorsSpace: space, colors: colors as CFArray, locations: [0, 1])
        }
        if let fold = gradient(0.20, 0) {
            cg.drawLinearGradient(fold, start: .zero, end: CGPoint(x: 90, y: 0), options: [])
        }
        if let light = gradient(0, 0.075) {
            cg.drawLinearGradient(light, start: CGPoint(x: 200, y: 0), end: CGPoint(x: Self.size.width, y: Self.size.height), options: [])
        }
    }
}
