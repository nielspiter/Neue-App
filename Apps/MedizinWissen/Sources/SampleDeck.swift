import UIKit

/// Beispielskripte als Fotos: ein Diabetes-Skript zum Ausprobieren, dazu drei weitere Seiten für Bezahlseite und Bildschirmfotos.
/// Deutsch oder Englisch. Quellen aller Fachangaben: APP.md, Abschnitt „Beispielskripte“.
enum SampleDeck {
    /// Text eines Beispielfotos und seine Lage. Bilder und Lagen erzeugt `entwuerfe/skriptfotos`.
    struct Page: Decodable {
        let sampleTitle: String
        /// Zeilen; „# “ steht vor Überschriften.
        let page: [String]
        /// Lage jedes Worts je Zeile (x, y, Breite, Höhe) in Anteilen des Fotos.
        let boxes: [[[Double]]]
        /// Ecken des Blatts, oben links beginnend im Uhrzeigersinn.
        let corners: [[Double]]
        enum CodingKeys: String, CodingKey { case sampleTitle = "sample_title", page, boxes, corners }

        /// Zeilen und Wörter; ihre Lage steht fest, ohne Texterkennung.
        var lines: [SourceFinder.Line] {
            zip(page, boxes).compactMap { row, places -> SourceFinder.Line? in
                let text = row.hasPrefix("# ") ? String(row.dropFirst(2)) : row
                let words = zip(text.split(separator: " "), places).compactMap { part, box -> SourceFinder.Word? in
                    guard box.count == 4 else { return nil }
                    return SourceFinder.Word(text: String(part), box: CGRect(x: box[0], y: box[1], width: box[2], height: box[3]))
                }
                guard let first = words.first else { return nil }
                return SourceFinder.Line(text: text, box: words.dropFirst().reduce(first.box) { $0.union($1.box) }, words: words)
            }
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

    /// Auswertung samt Stellen auf dem Foto.
    static func analysis(_ name: String = "diabetes", language: String = AppSprache.code) -> StudyAnalysis? {
        guard let data = data(name, language: language), let analysis = try? JSONDecoder().decode(StudyAnalysis.self, from: data) else { return nil }
        return page(name, language: language).map { analysis.located(in: [$0.lines]) } ?? analysis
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

    /// Das Foto der Skriptseite, damit auch im Beispiel jede Karte ihre Stelle zeigt.
    static func pageJPEG(_ name: String = "diabetes", language: String = AppSprache.code) -> Data? {
        Bundle.main.url(forResource: "Sample-\(name)-\(language == "de" ? "DE" : "EN")", withExtension: "jpg").flatMap { try? Data(contentsOf: $0) }
    }

    /// Die Beispielseiten als PDF, nur für Bildschirmfotos und Tests.
    static func pdfPages() -> PdfPages? {
        let images = names.compactMap { pageJPEG($0).flatMap { UIImage(data: $0) } }
        guard !images.isEmpty else { return nil }
        let data = UIGraphicsPDFRenderer(bounds: CGRect(x: 0, y: 0, width: 595, height: 842)).pdfData { context in
            for image in images {
                context.beginPage(withBounds: CGRect(origin: .zero, size: image.size), pageInfo: [:])
                image.draw(in: CGRect(origin: .zero, size: image.size))
            }
        }
        return try? PdfPages(data: data)
    }

    /// Handgezeichnetes Nephron für die Bezahlseite; reine Bildfläche ohne Karten.
    static let drawing = PageRef(key: "sample-drawing", load: {
        Bundle.main.url(forResource: "Sample-drawing", withExtension: "jpg").flatMap { try? Data(contentsOf: $0) }
    })
    static let drawingRatio: CGFloat = 1.1

    static func ref(_ name: String) -> PageRef {
        PageRef(key: "sample-\(name)-\(AppSprache.code)", load: { pageJPEG(name) })
    }

    private final class PlaceBox {
        let places: [Place]
        init(_ places: [Place]) { self.places = places }
    }

    private static let memo = NSCache<NSString, PlaceBox>()

    /// Stellen einer Beispielseite, einmal berechnet.
    static func places(_ name: String) -> [Place] {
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

extension SampleDeck {
    /// Alle Beispielfotos sind gleich groß.
    static let photoSize = CGSize(width: 1432, height: 2048)

    /// Größte Zeilengrenze bis `share`: So endet ein Ausschnitt nie mitten in einer Zeile.
    static func cut(_ lines: [SourceFinder.Line], upTo share: CGFloat) -> CGFloat {
        guard share < 1, let first = lines.map({ $0.box.minY - $0.box.height / 6 }).min() else { return min(share, 1) }
        return lines.map { $0.box.maxY + $0.box.height / 6 }.filter { $0 <= share }.max() ?? min(share, first)
    }

    /// Kleinste Zeilengrenze ab `share`, für Ausschnitte bis zum Ende der Seite.
    static func cut(_ lines: [SourceFinder.Line], from share: CGFloat) -> CGFloat {
        guard share > 0, let last = lines.map({ $0.box.maxY + $0.box.height / 6 }).max() else { return max(share, 0) }
        return lines.map { $0.box.minY - $0.box.height / 6 }.filter { $0 >= share }.min() ?? max(share, last)
    }

    /// Zeilen der Seite, wenn `photo` eines der mitgelieferten Beispielfotos ist.
    static func lines(of photo: Data) -> [SourceFinder.Line]? {
        for name in names {
            for language in ["de", "en"] where pageJPEG(name, language: language) == photo {
                return page(name, language: language)?.lines
            }
        }
        return nil
    }

    /// Ecken des Blatts, wenn `photo` eines der mitgelieferten Beispielfotos ist.
    static func corners(of photo: Data) -> [CGPoint]? {
        for name in names {
            for language in ["de", "en"] where pageJPEG(name, language: language) == photo {
                return page(name, language: language)?.corners.filter { $0.count == 2 }.map { CGPoint(x: $0[0], y: $0[1]) }
            }
        }
        return nil
    }
}
