import SwiftUI

/// Die vier mitgelieferten Beispiele (Herkunft und Lizenz: BILDNACHWEISE.md und „Ich“, „Bildnachweise“). Sie liegen nie in der
/// eigenen Mappe und kosten keine Seite.
enum Samples {
    /// Das erste zeigt „Lesen“ beim ersten Besuch und jede Probe-Auswertung.
    static let ids = ["wilhelm", "aarau", "humboldt", "greifswald"]
    /// Sprache der Übersetzung in den Dateien; andere Sprachen stehen in `DemoTranslations.json`.
    static let language = "en"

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

    /// Zeile, die eine Seite in der Mappe zeigt: die erste mit genug Wörtern, sonst die erste.
    var firstLine: ReadLine? {
        page.reading.lines.first { Words.tokens($0.original).count >= 6 } ?? page.reading.lines.first { !$0.original.isEmpty } ?? page.reading.lines.first
    }
}
