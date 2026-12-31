import SwiftUI

/// Die vier mitgelieferten Beispiele (Herkunft und Lizenz: BILDNACHWEISE.md und „Ich“, „Bildnachweise“). Sie liegen nie in der
/// eigenen Mappe und kosten keine Seite.
enum Samples {
    /// Das erste zeigt „Lesen“ beim ersten Besuch und jede Probe-Auswertung.
    static let ids = ["wilhelm", "aarau", "humboldt", "greifswald"]
    /// Sprache der Übersetzung in den Dateien; andere Sprachen stehen in `DemoTranslations.json`.
    static let language = "en"

    /// Satzenden innerhalb einer Zeile, am Beispielbild von Hand gemessen (Anteil der Bildbreite).
    static let sentenceEnds: [String: [Int: [CGFloat]]] = [
        "wilhelm": [1: [0.850], 7: [0.220], 9: [0.673], 10: [0.406], 11: [0.597], 14: [0.370]],
        "aarau": [6: [0.229], 8: [0.440]],
        "humboldt": [2: [0.245]]
    ]

    /// Anfang und Ende der Wörter in Zeilen, in denen die App sie nicht sicher findet, am Beispielbild von Hand gemessen (Bildpunkte).
    private static let wordEnds: [String: [Int: [(CGFloat, CGFloat)]]] = [
        "wilhelm": [
            1: [(145, 313), (328, 541), (591, 800), (818, 923), (945, 1117), (1161, 1262)],
            2: [(67, 158), (180, 266), (283, 335), (392, 486), (508, 629), (658, 838), (858, 988), (1013, 1169), (1174, 1238)],
            5: [(59, 183), (256, 524), (562, 804), (818, 1053), (1090, 1218), (1235, 1336)]
        ]
    ]
    private static let wordWidths: [String: CGFloat] = ["wilhelm": 1346]

    /// Gemessene Wörter einer Zeile als Anteil der Breite; `nil`: nicht gemessen, die App sucht sie selbst.
    static func words(of line: ReadLine, in id: String) -> [InkWord]? {
        guard let ends = wordEnds[id]?[line.line], let width = wordWidths[id] else { return nil }
        return ends.map { InkWord(start: $0.0 / width, end: $0.1 / width) }
    }

    /// Ausschnitt für die Mappe (Anteil des Bilds): Anrede, Kopf oder Überschrift, die jeden Brief wiedererkennen lässt.
    static let covers: [String: CGRect] = [
        "wilhelm": CGRect(x: 0.03, y: 0.03, width: 0.56, height: 0.167),
        "aarau": CGRect(x: 0.20, y: 0, width: 0.77, height: 0.277),
        "humboldt": CGRect(x: 0.02, y: 0, width: 0.516, height: 1),
        "greifswald": CGRect(x: 0.05, y: 0, width: 0.60, height: 0.587)
    ]

    private static func file(_ id: String) -> String { id == "wilhelm" ? "DemoReading" : "Demo\(id.capitalized)" }

    static func imageName(_ id: String) -> String { "beispiel-\(id).jpg" }

    static func image(_ id: String) -> UIImage? { UIImage(named: imageName(id)) }

    static func reading(_ id: String) -> HandwritingReading? {
        guard let url = Bundle.main.url(forResource: file(id), withExtension: "json"), let data = try? Data(contentsOf: url),
              let raw = try? JSONDecoder().decode(HandwritingReading.self, from: data) else { return nil }
        return localized(raw)
    }

    /// In den Dateien stehen für Titel, Rollen und Bedeutungen Schlüssel („demo.…“); hier kommen die Texte der App-Sprache hinein.
    static func localized(_ reading: HandwritingReading) -> HandwritingReading {
        func text(_ value: String) -> String { value.hasPrefix("demo.") ? T(value) : value }
        var out = reading
        out.title = text(out.title)
        out.summary = text(out.summary)
        for index in out.people.indices { out.people[index].role = text(out.people[index].role) }
        for index in out.terms.indices { out.terms[index].meaning = text(out.terms[index].meaning) }
        return out
    }

    /// Alle Beispiele in der gewählten Zielsprache.
    static func sources(target: String = TargetLanguage.current) -> [PageSource] {
        ids.compactMap { source($0, target: target) }
    }

    static func source(_ id: String, target: String) -> PageSource? {
        guard let raw = reading(id) else { return nil }
        let shown = LineTranslator.sampleReading(raw, in: target)
        return PageSource(id: "sample-\(id)", title: shown.reading.title, page: PageText(shown.reading, baseLanguage: shown.language), sampleID: id) {
            [image(id)].compactMap { $0 }
        }
    }

    /// Der erste Satz der ersten Zeile in dieser Sprache: „Dear Wilhelm, Mother wants to go.“ Auf Deutsch die heutige Schreibweise.
    static func firstSentence(of source: PageSource, in language: String) -> String {
        guard let line = source.page.reading.lines.first else { return "" }
        let own = String(source.page.reading.sourceLanguage.prefix(2)).lowercased()
        let text = (language == own ? ShownText.modern : .translation(language)).text(line, in: source.page)
        return text.firstIndex(of: ".").map { String(text[...$0]) } ?? text
    }
}

/// Welche Fassung der Zeilen gerade gezeigt wird.
enum ShownText: Hashable {
    case modern, original
    /// Übersetzung in dieser Sprache.
    case translation(String)

    /// Ohne eigene Wahl: die heutige Schreibweise. Spricht die App eine andere Sprache als der Brief, die Übersetzung.
    static func first(for page: PageText, chosen: String?) -> ShownText {
        let known = LineTranslator.languages(for: page)
        if let chosen { return known.contains(chosen) ? .translation(chosen) : .modern }
        let source = String(page.reading.sourceLanguage.prefix(2)).lowercased()
        return AppLang.effective != source && known.contains(page.baseLanguage) ? .translation(page.baseLanguage) : .modern
    }

    var language: String? { if case .translation(let code) = self { return code } else { return nil } }

    /// Name der Fassung, passend zur Sprache des Briefs.
    func name(of page: PageText) -> String {
        switch self {
        case .original: return T("layer.original")
        case .modern:
            let source = String(page.reading.sourceLanguage.prefix(2)).lowercased()
            return source == "la" ? T("layer.resolved") : source == "de" ? T("layer.modern") : T("layer.today")
        case .translation(let code): return AppLang.name(code)
        }
    }

    func text(_ line: ReadLine, in page: PageText) -> String {
        switch self {
        case .original: return page.original(line)
        case .modern: return page.modern(line)
        case .translation(let code):
            let text = page.line(line, language: code).translation
            return text.isEmpty ? page.modern(line) : text
        }
    }
}

/// Eine Seite zum Zeigen, gleich ob aus der Mappe, frisch gelesen oder mitgeliefert: Lesung mit allen Änderungen und ihre Fotos.
struct PageSource: Identifiable {
    let id: String
    let title: String
    let page: PageText
    /// Kennung des Beispiels, sonst leer.
    let sampleID: String
    var document: SavedDocument? = nil
    let images: @MainActor () -> [UIImage]

    init(id: String, title: String, page: PageText, sampleID: String = "", document: SavedDocument? = nil, images: @escaping @MainActor () -> [UIImage]) {
        self.id = id; self.title = title; self.page = page; self.sampleID = sampleID; self.document = document; self.images = images
    }

    /// `nil`, wenn sich die gespeicherte Lesung nicht mehr öffnen lässt.
    init?(_ document: SavedDocument) {
        guard let page = document.page else { return nil }
        self.init(id: "doc-\(document.persistentModelID.hashValue)", title: document.title, page: page, sampleID: document.sampleID, document: document) {
            // Die Ausschnitte laden erst später: Ist die Seite inzwischen gelöscht, gibt es kein Foto mehr, statt dass die App abstürzt.
            document.isGone ? [] : document.images
        }
    }

    var isSample: Bool { !sampleID.isEmpty }
    var year: String { page.reading.approximateYear }
    var shown: ShownText { ShownText.first(for: page, chosen: saved?.shownLanguage) }
    /// Die Seite in der Mappe, solange es sie noch gibt.
    var saved: SavedDocument? { document.flatMap { $0.isGone ? nil : $0 } }

    /// „Beispiel, 1829“, bei eigenen Seiten Person und Jahr.
    var subtitle: String { [isSample ? T("sample.label") : (saved?.person ?? ""), year].filter { !$0.isEmpty }.joined(separator: ", ") }
    /// Titel in Quellenangaben: „Brief aus Aarau, Beispiel“.
    var sourceTitle: String { isSample ? "\(title), \(T("sample.label"))" : title }

    /// Zeile, mit der die Seite in der Mappe beginnt: die erste; besteht sie nur aus einer Überschrift, die danach.
    var openingLine: ReadLine? {
        let lines = page.reading.lines.filter { !$0.original.isEmpty }
        guard let first = lines.first else { return page.reading.lines.first }
        return Words.tokens(first.original).count > 1 ? first : lines.dropFirst().first ?? first
    }

    /// Ausschnitt für die Mappe: der Anfang der Seite, bei den Beispielen eigens gewählt.
    func cover(of size: CGSize) -> CGRect {
        if let own = Samples.covers[sampleID] { return own }
        let width: CGFloat = 0.62
        let high: CGFloat = min(1, width * size.width / PaperCut.coverAspect / max(1, size.height))
        let top = CGFloat(page.reading.lines.first.map { page.position($0).top } ?? 0)
        return CGRect(x: 0.02, y: min(1 - high, max(0, top - 0.01)), width: width, height: high)
    }

    /// Zeile, die Bildnachweise zeigen: die erste mit genug Wörtern, sonst die erste.
    var firstLine: ReadLine? {
        page.reading.lines.first { Words.tokens($0.original).count >= 6 } ?? page.reading.lines.first { !$0.original.isEmpty } ?? page.reading.lines.first
    }
}
