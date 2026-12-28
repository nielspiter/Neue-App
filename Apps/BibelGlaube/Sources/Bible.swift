import Foundation

/// Ein Buch der Bibel (66 Bücher, Kürzel wie in der Quelldatei, siehe LIZENZ.md).
struct BookInfo: Identifiable, Hashable, Sendable {
    let code: String
    let german: String
    let english: String
    let chapters: Int
    var id: String { code }
    var isNewTestament: Bool { (Bible.order[code] ?? 0) >= 39 }

    /// Name in der gewählten Sprache (Deutsch/Englisch hier, übrige Sprachen aus Localizable.strings „book.<Kürzel>“).
    var name: String {
        switch AppLang.current {
        case "de": return german
        case "en": return english
        default: return T("book.\(code)")
        }
    }

    /// Name in einer Stellenangabe: Ein einzelner Psalm steht in der Einzahl („Psalm 23“, nicht „Psalmen 23“).
    var placeName: String {
        guard code == "PSA" else { return name }
        switch AppLang.current {
        case "fr": return "Psaume"
        case "es", "it", "pt": return "Salmo"
        default: return "Psalm"
        }
    }

    /// Übliches Kürzel in der Sprache der App: „Ps“, „1. Kor“ (Übersicht der 66 Bücher, Blätter eines Tages mit mehreren Büchern).
    var shortName: String { T("short.\(code)") }
}

/// Eine Stelle: Buch, Kapitel, Vers. Gezählt wird in allen Übersetzungen gleich (englische Zählung), damit Markierungen,
/// Tagesvers und Themen beim Wechsel der Übersetzung auf demselben Vers bleiben. Die Zählung, die in der jeweiligen
/// Ausgabe gedruckt ist (z. B. Psalm 51,12 statt 51,10), kommt für die Anzeige aus `Numbering`.
struct VerseRef: Hashable, Codable, Sendable, Comparable {
    let book: String
    let chapter: Int
    let verse: Int

    var bookInfo: BookInfo? { Bible.book(book) }
    var bookOrder: Int { Bible.order[book] ?? 999 }

    /// z. B. „Johannes 3,16“ bzw. „John 3:16“, gezählt wie in der gewählten Übersetzung.
    var label: String { label(in: Prefs.translation) }

    func label(in translation: Translation) -> String {
        Numbering.label([self], in: translation)
    }

    static func < (a: VerseRef, b: VerseRef) -> Bool {
        (a.bookOrder, a.chapter, a.verse) < (b.bookOrder, b.chapter, b.verse)
    }
}

/// Eine Stelle auf Kapitel-Ebene (für Lesepläne und „Weiterlesen“).
struct ChapterRef: Hashable, Codable, Sendable {
    let book: String
    let chapter: Int

    var label: String { "\(Bible.book(book)?.placeName ?? book) \(chapter)" }

    /// Zusammenhängende Kapitel eines Buchs: „Psalm 21 bis 25“, „Psalms 21 to 25“.
    static func range(_ book: String, _ first: Int, _ last: Int) -> String {
        let info = Bible.book(book)
        let name = (AppLang.current == "de" ? info?.placeName : info?.name) ?? book
        return T("range", name, first, last)
    }
}

/// Gemeinfreie Übersetzungen, die in der App liegen (Belege: LIZENZ.md).
enum Translation: String, CaseIterable, Identifiable, Sendable {
    case luther1912
    case bsb
    case segond1910
    case rv1909
    case riveduta1927
    case arc1911
    case statenvertaling
    case gdanska1881

    var id: String { rawValue }
    var file: String { rawValue }
    var short: String {
        switch self {
        case .luther1912: return "LUT1912"
        case .bsb: return "BSB"
        case .segond1910: return "LSG"
        case .rv1909: return "RV1909"
        case .riveduta1927: return "RIV"
        case .arc1911: return "ARC"
        case .statenvertaling: return "SV"
        case .gdanska1881: return "BG"
        }
    }
    var title: String {
        switch self {
        case .luther1912: return "Lutherbibel 1912"
        case .bsb: return "Berean Standard Bible"
        case .segond1910: return "Louis Segond 1910"
        case .rv1909: return "Reina-Valera 1909"
        case .riveduta1927: return "Riveduta 1927"
        case .arc1911: return "Almeida Revista e Corrigida 1911"
        case .statenvertaling: return "Statenvertaling"
        case .gdanska1881: return "Biblia Gdańska (1881)"
        }
    }
    /// Herkunft der Textdatei (Prüfsummen und jede Bereinigung: LIZENZ.md).
    var source: String {
        switch self {
        case .luther1912: return "Lutherbibel 1912 – gemeinfrei, Text: open-bibles"
        case .bsb: return "Berean Standard Bible – public domain (CC0), text: berean.bible"
        case .segond1910: return "Louis Segond 1910 – domaine public, texte : bible-corpus, eBible.org"
        case .rv1909: return "Reina-Valera 1909 – dominio público, texto: open-bibles"
        case .riveduta1927: return "Riveduta 1927 (Luzzi) – pubblico dominio, testo: open-bibles"
        case .arc1911: return "Almeida Revista e Corrigida 1911 – domínio público, texto: open-bibles"
        case .statenvertaling: return "Statenvertaling (spelling 1888) – publiek domein, tekst: open-bibles"
        case .gdanska1881: return "Biblia Gdańska (wyd. 1881) – domena publiczna, tekst: open-bibles"
        }
    }

    /// Sprache, in der eine Stimme diesen Text vorlesen muss.
    var speechLanguage: String {
        switch self {
        case .luther1912: return "de-DE"
        case .bsb: return "en-US"
        case .segond1910: return "fr-FR"
        case .rv1909: return "es-ES"
        case .riveduta1927: return "it-IT"
        case .arc1911: return "pt-BR"
        case .statenvertaling: return "nl-NL"
        case .gdanska1881: return "pl-PL"
        }
    }

    /// Voreinstellung nach gewählter Sprache.
    static var standard: Translation {
        switch AppLang.current {
        case "de": return .luther1912
        case "fr": return .segond1910
        case "es": return .rv1909
        case "it": return .riveduta1927
        case "pt": return .arc1911
        case "nl": return .statenvertaling
        case "pl": return .gdanska1881
        default: return .bsb
        }
    }
}

/// Text einer Übersetzung, aus der Datei im App-Paket geladen (eine Zeile je Vers: Buch, Kapitel, Vers,
/// Text; Vers 0 ist die Überschrift eines Psalms).
final class BibleText: @unchecked Sendable {
    let translation: Translation
    /// [Buch: [Kapitel: [(Vers, Text)]]]
    private(set) var chapters: [String: [Int: [(Int, String)]]] = [:]
    /// Psalm-Überschriften („Ein Psalm Davids.“), getrennt vom ersten Vers.
    private(set) var titles: [String: [Int: String]] = [:]
    private(set) var verseCount = 0

    init(translation: Translation, contents: String) {
        self.translation = translation
        parse(contents)
    }

    convenience init?(translation: Translation, bundle: Bundle = .main) {
        guard let url = bundle.url(forResource: translation.file, withExtension: "txt"),
              let text = try? String(contentsOf: url, encoding: .utf8) else { return nil }
        self.init(translation: translation, contents: text)
    }

    private func parse(_ contents: String) {
        var result: [String: [Int: [(Int, String)]]] = [:]
        var heads: [String: [Int: String]] = [:]
        var count = 0
        contents.enumerateLines { line, _ in
            let parts = line.split(separator: "\t", maxSplits: 3, omittingEmptySubsequences: false)
            guard parts.count == 4, let c = Int(parts[1]), let v = Int(parts[2]) else { return }
            if v == 0 {
                heads[String(parts[0]), default: [:]][c] = String(parts[3])
                return
            }
            result[String(parts[0]), default: [:]][c, default: []].append((v, String(parts[3])))
            count += 1
        }
        chapters = result
        titles = heads
        verseCount = count
    }

    func verses(_ book: String, _ chapter: Int) -> [(Int, String)] {
        chapters[book]?[chapter] ?? []
    }

    func text(_ ref: VerseRef) -> String? {
        verses(ref.book, ref.chapter).first { $0.0 == ref.verse }?.1
    }

    /// Überschrift des Kapitels (nur Psalmen), sonst `nil`.
    func title(_ book: String, _ chapter: Int) -> String? { titles[book]?[chapter] }

    func chapterCount(_ book: String) -> Int {
        chapters[book]?.keys.max() ?? 0
    }

    /// Treffer einer Suche: `hits` ist auf `limit` begrenzt, `total` zählt alle.
    struct SearchResult: Sendable {
        var hits: [(VerseRef, String)] = []
        var total = 0
    }

    /// Volltextsuche (Groß/Klein und Akzente egal): der ganze Satz oder alle Wörter in beliebiger Reihenfolge.
    /// Verse mit dem genauen Wortlaut stehen vorn, sonst gilt die Bibel-Reihenfolge.
    func search(_ query: String, limit: Int = 300) -> SearchResult {
        let needle = query.trimmingCharacters(in: .whitespacesAndNewlines)
        guard needle.count >= 2 else { return SearchResult() }
        let words = needle.components(separatedBy: CharacterSet.alphanumerics.inverted).filter { !$0.isEmpty }
        guard !words.isEmpty else { return SearchResult() }
        func contains(_ text: String, _ part: String) -> Bool {
            text.range(of: part, options: [.caseInsensitive, .diacriticInsensitive]) != nil
        }
        var exact: [(VerseRef, String)] = []
        var loose: [(VerseRef, String)] = []
        var total = 0
        for book in Bible.books {
            guard let byChapter = chapters[book.code] else { continue }
            for c in byChapter.keys.sorted() {
                for (v, t) in byChapter[c] ?? [] where words.allSatisfy({ contains(t, $0) }) {
                    total += 1
                    let hit = (VerseRef(book: book.code, chapter: c, verse: v), t)
                    if words.count == 1 || contains(t, needle) {
                        if exact.count < limit { exact.append(hit) }
                    } else if loose.count < limit {
                        loose.append(hit)
                    }
                }
            }
        }
        return SearchResult(hits: Array((exact + loose).prefix(limit)), total: total)
    }

    /// Ein einzelner Vers, ohne die ganze Übersetzung zu laden (für „Vergleichen“ mit allen acht Texten).
    static func peek(_ ref: VerseRef, in translation: Translation, bundle: Bundle = .main) -> String? {
        guard let url = bundle.url(forResource: translation.file, withExtension: "txt"),
              let data = try? Data(contentsOf: url, options: .mappedIfSafe) else { return nil }
        let key = Data("\(ref.book)\t\(ref.chapter)\t\(ref.verse)\t".utf8)
        let start: Data.Index
        if data.starts(with: key) {
            start = data.startIndex + key.count
        } else if let hit = data.range(of: Data("\n".utf8) + key) {
            start = hit.upperBound
        } else {
            return nil
        }
        let end = data[start...].firstIndex(of: 0x0A) ?? data.endIndex
        return String(data: data[start..<end], encoding: .utf8)
    }
}

/// Zählung der gedruckten Ausgaben. Mehrere Übersetzungen zählen Psalm-Überschriften als Vers 1 oder teilen Kapitel anders
/// (Joel, Maleachi, 4. Mose ...). `Resources/Bibel/stellen.txt` nennt je Übersetzung nur die Abweichungen: abweichende
/// Bereiche (7 Felder) und Verse, die in der Ausgabe zwei Nummern tragen (5 Felder, z. B. 1. Samuel 20,42 = 20,42 und 21,1).
enum Numbering {
    struct Span: Sendable {
        let chapter: Int
        let first: Int
        let last: Int
        let localChapter: Int
        let localFirst: Int
    }

    /// Eine gedruckte Nummer.
    struct Place: Hashable, Comparable, Sendable {
        let chapter: Int
        let verse: Int
        static func < (a: Place, b: Place) -> Bool { (a.chapter, a.verse) < (b.chapter, b.verse) }
    }

    /// Zusätzliche gedruckte Nummer eines Verses.
    struct Extra: Sendable {
        let chapter: Int
        let verse: Int
        let local: Place
    }

    struct Table: Sendable {
        var spans: [String: [Span]] = [:]
        var extras: [String: [Extra]] = [:]
    }

    private static let table: Table = load()

    private static func key(_ t: Translation, _ book: String) -> String { "\(t.rawValue).\(book)" }

    static func load(bundle: Bundle = .main) -> Table {
        guard let url = bundle.url(forResource: "stellen", withExtension: "txt"),
              let text = try? String(contentsOf: url, encoding: .utf8) else { return Table() }
        var result = Table()
        text.enumerateLines { line, _ in
            let p = line.split(separator: "\t").map(String.init)
            if p.count == 7 {
                let n = p.dropFirst(2).compactMap { Int($0) }
                guard n.count == 5 else { return }
                result.spans["\(p[0]).\(p[1])", default: []].append(
                    Span(chapter: n[0], first: n[1], last: n[2], localChapter: n[3], localFirst: n[4]))
            } else if p.count == 5 {
                let local = p[4].split(separator: ":").compactMap { Int($0) }
                guard let c = Int(p[2]), let v = Int(p[3]), local.count == 2 else { return }
                result.extras["\(p[0]).\(p[1])", default: []].append(
                    Extra(chapter: c, verse: v, local: Place(chapter: local[0], verse: local[1])))
            }
        }
        return result
    }

    /// Kapitel und Vers, wie sie in dieser Übersetzung gedruckt sind.
    static func local(_ ref: VerseRef, in t: Translation) -> Place {
        for s in table.spans[key(t, ref.book)] ?? [] where s.chapter == ref.chapter && ref.verse >= s.first && ref.verse <= s.last {
            return Place(chapter: s.localChapter, verse: s.localFirst + ref.verse - s.first)
        }
        return Place(chapter: ref.chapter, verse: ref.verse)
    }

    /// Erste und letzte gedruckte Nummer des Verses (meist dieselbe).
    static func printed(_ ref: VerseRef, in t: Translation) -> (first: Place, last: Place) {
        let main = local(ref, in: t)
        let more = (table.extras[key(t, ref.book)] ?? []).filter { $0.chapter == ref.chapter && $0.verse == ref.verse }.map(\.local)
        return (more.reduce(main) { min($0, $1) }, more.reduce(main) { max($0, $1) })
    }

    /// Gegenrichtung: getippte Stelle der Ausgabe → gemeinsame Zählung. `nil`, wenn der gedruckte Vers eine Überschrift ist.
    static func shared(_ book: String, _ chapter: Int, _ verse: Int, in t: Translation) -> VerseRef? {
        var hits: [VerseRef] = []
        for s in table.spans[key(t, book)] ?? [] where s.localChapter == chapter {
            let v = s.first + verse - s.localFirst
            if v >= s.first && v <= s.last { hits.append(VerseRef(book: book, chapter: s.chapter, verse: v)) }
        }
        let typed = Place(chapter: chapter, verse: verse)
        for e in table.extras[key(t, book)] ?? [] where e.local == typed {
            hits.append(VerseRef(book: book, chapter: e.chapter, verse: e.verse))
        }
        let same = VerseRef(book: book, chapter: chapter, verse: verse)
        // Nur, wenn es den Vers in der gemeinsamen Zählung auch gibt: Hiob 40 hat dort 24 Verse, „Hiob 40,25“ ist also Hiob 41,1.
        if local(same, in: t) == typed, hits.isEmpty || Bible.text(t)?.text(same) != nil { hits.append(same) }
        // Wo die Ausgabe zwei Verse unter einer Nummer druckt, gilt der erste.
        return hits.min()
    }

    /// Druckt die Ausgabe diesen Vers noch unter der Nummer des vorigen (z. B. 2. Korinther 13,12 in der Lutherbibel)?
    static func continuesPrevious(_ ref: VerseRef, in t: Translation) -> Bool {
        guard ref.verse > 1 else { return false }
        return local(VerseRef(book: ref.book, chapter: ref.chapter, verse: ref.verse - 1), in: t) == local(ref, in: t)
    }

    private static func text(_ p: Place) -> String { "\(p.chapter)\(Bible.separator)\(p.verse)" }

    /// Nummer am Vers im Leser: „12“, bei anderem Kapitel „3,1“, bei zwei gedruckten Nummern „42–43“.
    static func shortLabel(_ ref: VerseRef, in t: Translation) -> String {
        let p = printed(ref, in: t)
        let start = p.first.chapter == ref.chapter ? "\(p.first.verse)" : text(p.first)
        guard p.first != p.last else { return start }
        return "\(start)–" + (p.last.chapter == p.first.chapter ? "\(p.last.verse)" : text(p.last))
    }

    /// Mehrere Verse eines Buchs als eine Angabe: „Johannes 3,16–17, 19“.
    static func label(_ refs: [VerseRef], in t: Translation) -> String {
        let sorted = refs.sorted()
        guard let first = sorted.first else { return "" }
        let name = first.bookInfo?.placeName ?? first.book
        var parts: [String] = []
        var chapter = -1
        var i = 0
        while i < sorted.count {
            var j = i
            let from = printed(sorted[i], in: t).first
            while j + 1 < sorted.count {
                let a = printed(sorted[j], in: t).last
                let b = printed(sorted[j + 1], in: t).first
                guard sorted[j + 1].chapter == sorted[j].chapter, sorted[j + 1].verse == sorted[j].verse + 1,
                      a.chapter == b.chapter, (0...1).contains(b.verse - a.verse) else { break }
                j += 1
            }
            let to = printed(sorted[j], in: t).last
            var part = from.chapter == chapter ? "\(from.verse)" : text(from)
            if to != from { part += "–" + (to.chapter == from.chapter ? "\(to.verse)" : text(to)) }
            chapter = to.chapter
            parts.append(part)
            i = j + 1
        }
        return "\(name) " + parts.joined(separator: ", ")
    }
}

/// Umrechnung alter Markierungen. Bis Dezember 2026 zählten die französische, spanische, niederländische und polnische
/// Ausgabe an rund 3.800 Stellen anders; `Resources/Bibel/umrechnung.txt` nennt je Ausgabe alt → neu.
enum Renumbering {
    struct Span: Sendable {
        let chapter: Int
        let first: Int
        let last: Int
        let newChapter: Int
        let newFirst: Int
    }

    static func load(_ t: Translation, bundle: Bundle = .main) -> [String: [Span]] {
        guard let url = bundle.url(forResource: "umrechnung", withExtension: "txt"),
              let text = try? String(contentsOf: url, encoding: .utf8) else { return [:] }
        var result: [String: [Span]] = [:]
        text.enumerateLines { line, _ in
            let p = line.split(separator: "\t").map(String.init)
            let n = p.dropFirst(2).compactMap { Int($0) }
            guard p.count == 7, n.count == 5, p[0] == t.rawValue else { return }
            result[p[1], default: []].append(Span(chapter: n[0], first: n[1], last: n[2], newChapter: n[3], newFirst: n[4]))
        }
        return result
    }

    /// Dieselbe Stelle in der heutigen Zählung (unverändert, wenn die Tabelle nichts nennt).
    static func convert(_ ref: VerseRef, table: [String: [Span]]) -> VerseRef {
        for s in table[ref.book] ?? [] where s.chapter == ref.chapter && ref.verse >= s.first && ref.verse <= s.last {
            return VerseRef(book: ref.book, chapter: s.newChapter, verse: s.newFirst + ref.verse - s.first)
        }
        return ref
    }
}

/// Zugriff auf Bücher und geladene Texte.
enum Bible {
    /// Deutsch gewählt (oder iPhone auf Deutsch): Voreinstellung Luther 1912.
    static var prefersGerman: Bool { AppLang.current == "de" }

    /// Stellenangabe mit Komma (Johannes 3,16) statt Doppelpunkt (John 3:16).
    static var commaSeparator: Bool { ["de", "it", "pl"].contains(AppLang.current) }
    static var separator: String { commaSeparator ? "," : ":" }

    /// Bibelvers für sich allein (Tagesvers, Bild zum Mitnehmen): ohne den hebräischen Buchstaben, den Statenvertaling und
    /// Reina-Valera in den alphabetischen Psalmen vor den Vers setzen („Gimel. Wentel uw weg …“), und ohne Komma oder Semikolon am Ende.
    static func quote(_ text: String) -> String {
        text.replacingOccurrences(
            of: #"^(Aleph|Beth|Gimel|Daleth|He|Vau|Zain|Cheth|Heth|Teth|Jod|Caph|Lamed|Mem|Nun|Samech|Ain|Pe|Tsade|Tzaddi|Koph|Coph|Resch|Resh|Res|Schin|Sin|Thau|Tau)\.\s+"#,
            with: "", options: .regularExpression)
            .replacingOccurrences(of: #"[;,:]\s*$"#, with: "", options: .regularExpression)
    }

    /// Bücher, die ganz oder zum Teil in Verszeilen gesetzt sind.
    private static let poetry: Set<String> = ["JOB", "PSA", "PRO", "ECC", "SNG", "ISA", "JER", "LAM", "EZK", "HOS", "JOL", "AMO", "OBA", "JON",
                                              "MIC", "NAM", "HAB", "ZEP", "HAG", "ZEC", "MAL"]

    /// Anfänge einer Verszeile in der Segond 1910: Sie beginnt groß, auch mitten im Satz. Namen („Dieu“, „Éternel“, „Sion“) stehen nicht in
    /// der Liste, sie sind immer groß.
    private static let lineStart: NSRegularExpression? = {
        let words = ["A", "À", "Afin", "Ainsi", "Alors", "Après", "Au", "Aucun", "Aucune", "Auprès", "Aussi", "Autant", "Autour", "Aux", "Avant", "Avec",
                     "Car", "Ce", "Celle", "Celui", "Certainement", "Certes", "Ces", "Cet", "Cette", "Ceux", "Chacun", "Chaque", "Combien", "Comme",
                     "Comment", "Contre", "Dans", "De", "Depuis", "Derrière", "Des", "Deux", "Devant", "Dès", "Dont", "Du", "Elle", "Elles", "En",
                     "Entre", "Est", "Et", "Eux", "Fais", "Faites", "Heureux", "Il", "Ils", "Je", "Jusque", "La", "Le", "Les", "Leur", "Leurs", "Lorsque",
                     "Lui", "Là", "Ma", "Maintenant", "Mais", "Malgré", "Me", "Mes", "Moi", "Mon", "Même", "Ne", "Ni", "Non", "Nos", "Notre", "Nous",
                     "Nul", "Nulle", "On", "Ou", "Oui", "Où", "Par", "Parce", "Parmi", "Pas", "Pendant", "Personne", "Plus", "Plutôt", "Point", "Pour",
                     "Pourquoi", "Près", "Puis", "Puisque", "Quand", "Que", "Quelle", "Qui", "Quiconque", "Sa", "Sans", "Se", "Selon", "Sera",
                     "Seront", "Ses", "Si", "Soient", "Sois", "Son", "Sont", "Soudain", "Sous", "Sur", "Ta", "Tandis", "Tant", "Te", "Tel", "Telle", "Tes",
                     "Toi", "Ton", "Tous", "Tout", "Toute", "Toutes", "Tu", "Un", "Une", "Vers", "Voici", "Voilà", "Vos", "Votre", "Vous",
                     "Ayant", "Bien", "Célébrez", "Chantez", "Cherchez", "Donne", "Écoutez", "Garde", "Grand", "Jamais", "Louez", "Mets", "Ouvre", "Prends",
                     "Prêtez", "Quoique", "Rends", "Revenez", "Reviens", "Sauve", "Semblable", "Semblables", "Seul", "Toujours", "Venez"]
        let known: String = "(?:" + words.joined(separator: "|") + ")"
        let elided: String = "(?:[CDJLMNST]|Qu|Jusqu|Lorsqu|Puisqu|Quoiqu)’"
        let asking: String = #"\p{Lu}\p{Ll}+-(?:moi|toi|le|la|les|lui|leur|nous|vous)"#
        let whole: String = #"(?![\p{L}-])"#
        let pattern: String = #"(?<=[\p{L},;]) (?="# + "(?:\(known)|\(asking))\(whole)|\(elided))"
        return try? NSRegularExpression(pattern: pattern)
    }()

    /// Verszeilen als Zeilen: In der Segond 1910 beginnt jede Zeile eines Psalms groß („… de la mort, Je ne crains aucun mal“). Im Fließtext
    /// sieht das wie ein Fehler aus, deshalb steht dort ein Umbruch. Nur für die Anzeige: Kein Wort und kein Zeichen ändert sich, ein
    /// Leerzeichen wird zum Zeilenwechsel.
    static func lines(_ text: String, book: String, in translation: Translation) -> String {
        guard translation == .segond1910, poetry.contains(book), let lineStart else { return text }
        return lineStart.stringByReplacingMatches(in: text, range: NSRange(text.startIndex..., in: text), withTemplate: "\n")
    }

    /// Verstext in den Anführungszeichen der App-Sprache.
    static func quoted(_ text: String, language: String = AppLang.current) -> String {
        switch language {
        case "de": return "„\(text)“"
        case "pl": return "„\(text)”"
        case "fr": return "«\u{00A0}\(text)\u{00A0}»"
        case "es", "it": return "«\(text)»"
        default: return "“\(text)”"
        }
    }

    /// Verstext für Listen und Notizen. Manche Ausgaben lassen einzelne Verse aus (die Berean Bible z. B. Matthäus 17,21);
    /// dann steht das offen da statt einer leeren Zeile.
    static func textOrNote(_ ref: VerseRef, in translation: Translation) -> String {
        text(translation)?.text(ref) ?? T("verse.missing")
    }

    /// So viele Texte bleiben im Speicher. Nur die Tests erhöhen das, damit sie nicht jeden Text mehrmals lesen.
    nonisolated(unsafe) static var mostTexts = 3

    /// Lädt eine Übersetzung einmal und hält sie im Speicher.
    static func text(_ translation: Translation) -> BibleText? {
        BibleCache.shared.text(translation)
    }

    static func book(_ code: String) -> BookInfo? { byCode[code] }
    static let byCode: [String: BookInfo] = Dictionary(uniqueKeysWithValues: books.map { ($0.code, $0) })
    static let order: [String: Int] = Dictionary(uniqueKeysWithValues: books.enumerated().map { ($1.code, $0) })
    static var oldTestament: [BookInfo] { Array(books.prefix(39)) }
    static var newTestament: [BookInfo] { Array(books.suffix(27)) }
    static var totalChapters: Int { books.reduce(0) { $0 + $1.chapters } }

    /// Alle Kapitel der Reihe nach (für Jahrespläne).
    static var allChapters: [ChapterRef] {
        books.flatMap { b in (1...b.chapters).map { ChapterRef(book: b.code, chapter: $0) } }
    }

    static func chapters(of code: String) -> [ChapterRef] {
        guard let b = book(code) else { return [] }
        return (1...b.chapters).map { ChapterRef(book: code, chapter: $0) }
    }

    static let books: [BookInfo] = [
        BookInfo(code: "GEN", german: "1. Mose", english: "Genesis", chapters: 50),
        BookInfo(code: "EXO", german: "2. Mose", english: "Exodus", chapters: 40),
        BookInfo(code: "LEV", german: "3. Mose", english: "Leviticus", chapters: 27),
        BookInfo(code: "NUM", german: "4. Mose", english: "Numbers", chapters: 36),
        BookInfo(code: "DEU", german: "5. Mose", english: "Deuteronomy", chapters: 34),
        BookInfo(code: "JOS", german: "Josua", english: "Joshua", chapters: 24),
        BookInfo(code: "JDG", german: "Richter", english: "Judges", chapters: 21),
        BookInfo(code: "RUT", german: "Rut", english: "Ruth", chapters: 4),
        BookInfo(code: "1SA", german: "1. Samuel", english: "1 Samuel", chapters: 31),
        BookInfo(code: "2SA", german: "2. Samuel", english: "2 Samuel", chapters: 24),
        BookInfo(code: "1KI", german: "1. Könige", english: "1 Kings", chapters: 22),
        BookInfo(code: "2KI", german: "2. Könige", english: "2 Kings", chapters: 25),
        BookInfo(code: "1CH", german: "1. Chronik", english: "1 Chronicles", chapters: 29),
        BookInfo(code: "2CH", german: "2. Chronik", english: "2 Chronicles", chapters: 36),
        BookInfo(code: "EZR", german: "Esra", english: "Ezra", chapters: 10),
        BookInfo(code: "NEH", german: "Nehemia", english: "Nehemiah", chapters: 13),
        BookInfo(code: "EST", german: "Ester", english: "Esther", chapters: 10),
        BookInfo(code: "JOB", german: "Hiob", english: "Job", chapters: 42),
        BookInfo(code: "PSA", german: "Psalmen", english: "Psalms", chapters: 150),
        BookInfo(code: "PRO", german: "Sprüche", english: "Proverbs", chapters: 31),
        BookInfo(code: "ECC", german: "Prediger", english: "Ecclesiastes", chapters: 12),
        BookInfo(code: "SNG", german: "Hoheslied", english: "Song of Songs", chapters: 8),
        BookInfo(code: "ISA", german: "Jesaja", english: "Isaiah", chapters: 66),
        BookInfo(code: "JER", german: "Jeremia", english: "Jeremiah", chapters: 52),
        BookInfo(code: "LAM", german: "Klagelieder", english: "Lamentations", chapters: 5),
        BookInfo(code: "EZK", german: "Hesekiel", english: "Ezekiel", chapters: 48),
        BookInfo(code: "DAN", german: "Daniel", english: "Daniel", chapters: 12),
        BookInfo(code: "HOS", german: "Hosea", english: "Hosea", chapters: 14),
        BookInfo(code: "JOL", german: "Joel", english: "Joel", chapters: 3),
        BookInfo(code: "AMO", german: "Amos", english: "Amos", chapters: 9),
        BookInfo(code: "OBA", german: "Obadja", english: "Obadiah", chapters: 1),
        BookInfo(code: "JON", german: "Jona", english: "Jonah", chapters: 4),
        BookInfo(code: "MIC", german: "Micha", english: "Micah", chapters: 7),
        BookInfo(code: "NAM", german: "Nahum", english: "Nahum", chapters: 3),
        BookInfo(code: "HAB", german: "Habakuk", english: "Habakkuk", chapters: 3),
        BookInfo(code: "ZEP", german: "Zefanja", english: "Zephaniah", chapters: 3),
        BookInfo(code: "HAG", german: "Haggai", english: "Haggai", chapters: 2),
        BookInfo(code: "ZEC", german: "Sacharja", english: "Zechariah", chapters: 14),
        BookInfo(code: "MAL", german: "Maleachi", english: "Malachi", chapters: 4),
        BookInfo(code: "MAT", german: "Matthäus", english: "Matthew", chapters: 28),
        BookInfo(code: "MRK", german: "Markus", english: "Mark", chapters: 16),
        BookInfo(code: "LUK", german: "Lukas", english: "Luke", chapters: 24),
        BookInfo(code: "JHN", german: "Johannes", english: "John", chapters: 21),
        BookInfo(code: "ACT", german: "Apostelgeschichte", english: "Acts", chapters: 28),
        BookInfo(code: "ROM", german: "Römer", english: "Romans", chapters: 16),
        BookInfo(code: "1CO", german: "1. Korinther", english: "1 Corinthians", chapters: 16),
        BookInfo(code: "2CO", german: "2. Korinther", english: "2 Corinthians", chapters: 13),
        BookInfo(code: "GAL", german: "Galater", english: "Galatians", chapters: 6),
        BookInfo(code: "EPH", german: "Epheser", english: "Ephesians", chapters: 6),
        BookInfo(code: "PHP", german: "Philipper", english: "Philippians", chapters: 4),
        BookInfo(code: "COL", german: "Kolosser", english: "Colossians", chapters: 4),
        BookInfo(code: "1TH", german: "1. Thessalonicher", english: "1 Thessalonians", chapters: 5),
        BookInfo(code: "2TH", german: "2. Thessalonicher", english: "2 Thessalonians", chapters: 3),
        BookInfo(code: "1TI", german: "1. Timotheus", english: "1 Timothy", chapters: 6),
        BookInfo(code: "2TI", german: "2. Timotheus", english: "2 Timothy", chapters: 4),
        BookInfo(code: "TIT", german: "Titus", english: "Titus", chapters: 3),
        BookInfo(code: "PHM", german: "Philemon", english: "Philemon", chapters: 1),
        BookInfo(code: "HEB", german: "Hebräer", english: "Hebrews", chapters: 13),
        BookInfo(code: "JAS", german: "Jakobus", english: "James", chapters: 5),
        BookInfo(code: "1PE", german: "1. Petrus", english: "1 Peter", chapters: 5),
        BookInfo(code: "2PE", german: "2. Petrus", english: "2 Peter", chapters: 3),
        BookInfo(code: "1JN", german: "1. Johannes", english: "1 John", chapters: 5),
        BookInfo(code: "2JN", german: "2. Johannes", english: "2 John", chapters: 1),
        BookInfo(code: "3JN", german: "3. Johannes", english: "3 John", chapters: 1),
        BookInfo(code: "JUD", german: "Judas", english: "Jude", chapters: 1),
        BookInfo(code: "REV", german: "Offenbarung", english: "Revelation", chapters: 22)
    ]
}

/// Speicher für geladene Übersetzungen (einmal laden, dann behalten).
final class BibleCache: @unchecked Sendable {
    static let shared = BibleCache()
    private let lock = NSLock()
    private var cache: [Translation: BibleText] = [:]

    func text(_ translation: Translation) -> BibleText? {
        lock.lock()
        defer { lock.unlock() }
        if let t = cache[translation] { return t }
        // Ein Text braucht viel Speicher: nur wenige behalten.
        if cache.count >= Bible.mostTexts { cache.removeAll() }
        let t = BibleText(translation: translation)
        cache[translation] = t
        return t
    }
}

/// Liest eine getippte Stelle wie „Joh 3,16“, „Johannes 3“, „John 3:16“, „1. Mose 1“ oder „1 Kor 13“ (Stellenwahl,
/// Bedingung aus der Design-Abstimmung). Zuerst gilt, was in der Sprache der App üblich ist (`BookAbbreviations`), erst danach die
/// übrigen Sprachen. Was mehrere Bücher meinen kann, wird nie geraten: `options` nennt alle, die es an dieser Stelle gibt.
/// Bereiche („Joh 3,16-18“, „Mt 5,3f“) führen zu ihrem ersten Vers.
enum RefParser {
    /// `isForeign`: Das Kürzel ist nur in einer anderen Sprache üblich; vor dem Öffnen nachfragen.
    typealias Hit = (chapter: ChapterRef, verse: Int?, isForeign: Bool)

    /// Warum es zu einer Eingabe keine Stelle gibt.
    enum Failure {
        /// Buch erkannt, aber dieses Kapitel oder diesen Vers gibt es nicht.
        case missing
        /// Nicht verstanden.
        case unclear
    }

    /// Nur Buchstaben und Ziffern, klein geschrieben, Akzente bleiben: „1. Kön“ → „1kön“, „II Sam“ → „2sam“.
    static func plain(_ s: String) -> String {
        var text = s.trimmingCharacters(in: .whitespacesAndNewlines).lowercased()
        if text.first == "i", let roman = text.range(of: #"^i{1,3}[\s.]+(?=\p{L})"#, options: .regularExpression) {
            let count = text[roman].filter { $0 == "i" }.count
            text.replaceSubrange(roman, with: "\(count)")
        }
        text = withoutOrdinal(text)
        return text.filter { ($0.isLetter || $0.isNumber) && !"ºª".contains($0) }
    }

    /// Ordnungszahl am Anfang als Ziffer: „1st Corinthians“, „1ère Corinthiens“, „First Samuel“ → „1 …“ (alles klein geschrieben).
    private static func withoutOrdinal(_ text: String) -> String {
        guard let gap = text.firstIndex(where: { $0.isWhitespace || $0 == "." }) else { return text }
        let word = String(text[..<gap]), rest = text[gap...]
        guard rest.contains(where: \.isLetter) else { return text }
        if let known = ordinalWords[word] { return "\(known)\(rest)" }
        guard let digit = word.first, "123".contains(digit), ordinalEndings.contains(String(word.dropFirst())) else { return text }
        return "\(digit)\(rest)"
    }

    private static let ordinalEndings: Set<String> = [
        "st", "nd", "rd", "er", "ère", "ere", "re", "e", "ème", "eme", "de", "nde", "ste", "a", "o", "ª", "º", "ra", "da", "ro", "do",
    ]

    private static let ordinalWords: [String: Int] = {
        let words = [
            "first erste erster erstes première premiere primera primero prima primo primeira primeiro eerste pierwszy pierwsza pierwsze",
            "second zweite zweiter zweites deuxième deuxieme seconde segunda segundo seconda secondo tweede drugi druga drugie",
            "third dritte dritter drittes troisième troisieme tercera tercero terza terzo terceira terceiro derde trzeci trzecia trzecie",
        ]
        var result: [String: Int] = [:]
        for (index, line) in words.enumerated() {
            for word in line.split(separator: " ") { result[String(word)] = index + 1 }
        }
        return result
    }()

    /// Wie `plain`, dazu ohne Akzente („Rom“ findet „Röm“, „Lk“ findet „Łk“).
    static func normalize(_ s: String) -> String { fold(plain(s)) }

    private static func fold(_ s: String) -> String {
        s.folding(options: [.caseInsensitive, .diacriticInsensitive], locale: nil).replacingOccurrences(of: "ł", with: "l")
    }

    /// „<Buch> <Kapitel>[,:.]<Vers>“; eine führende Ziffer gehört zum Buch („1 Kor“). Danach darf stehen, was die Stelle verlängert:
    /// „-18“, „–18“, „, 19“, „.18“, ein Versteil („16a“) oder „f“, „ff“ (französisch, spanisch „s“, „ss“; niederländisch „v“, polnisch „n“).
    private static let pattern = try? NSRegularExpression(pattern: #"^(.*?[^\d\s.][^\d]*?)\s*(\d+)(?:\s*[,:.]\s*(\d+))?"#
        + #"(?:[a-d](?!\p{L})|\s*[-‐‑‒–—−,.;:+&]\s*\d+|\s*(?:ff?|ss?|vv?|nn?)(?!\p{L}))*[\s.,;:]*$"#)

    /// Trennt den Buchnamen von Kapitel und (erstem) Vers; ohne Zahl ist alles Buchname.
    private static func split(_ input: String) -> (book: String, chapter: Int?, verse: Int?) {
        let text = input.trimmingCharacters(in: .whitespacesAndNewlines)
        guard let m = pattern?.firstMatch(in: text, range: NSRange(text.startIndex..., in: text)),
              let bookRange = Range(m.range(at: 1), in: text),
              let chRange = Range(m.range(at: 2), in: text),
              let chapter = Int(text[chRange]) else { return (text, nil, nil) }
        return (String(text[bookRange]), chapter, Range(m.range(at: 3), in: text).flatMap { Int(text[$0]) })
    }

    /// Alle Stellen, die gemeint sein können und deren Kapitel es gibt; leer, wenn kein Buch passt.
    static func hits(_ input: String, translation: Translation = Prefs.translation) -> [Hit] {
        let typed = split(input)
        let found = matches(for: typed.book)
        return found.books.compactMap { info in
            // Nur ein Buchname: Kapitel 1.
            guard let chapter = typed.chapter else {
                return (chapter: ChapterRef(book: info.code, chapter: 1), verse: nil, isForeign: found.isForeign)
            }
            guard let place = place(in: info, chapter: chapter, typed: typed.verse, translation: translation) else { return nil }
            return (chapter: place.chapter, verse: place.verse, isForeign: found.isForeign)
        }
    }

    /// Nur fragen, wenn `options` leer ist: „Joh 3,99“ gibt es nicht, „xyz 1“ ist nicht zu verstehen.
    static func failure(_ input: String) -> Failure {
        let typed = split(input)
        let found = matches(for: typed.book)
        return typed.chapter != nil && !found.books.isEmpty && !found.isForeign ? .missing : .unclear
    }

    /// Getippt wird, wie es in der gewählten Ausgabe gedruckt ist: „Mal 3,20“ oder „Joel 4“ in der Lutherbibel.
    private static func place(in info: BookInfo, chapter: Int, typed: Int?, translation: Translation) -> (chapter: ChapterRef, verse: Int?)? {
        guard chapter >= 1 else { return nil }
        // Bücher mit nur einem Kapitel: „Jud 5“ ist Vers 5.
        if info.chapters == 1, typed == nil, chapter > 1 { return place(in: info, chapter: 1, typed: chapter, translation: translation) }
        if let typed {
            guard typed >= 1 else { return nil }
            if let ref = Numbering.shared(info.code, chapter, typed, in: translation) {
                guard ref.chapter <= info.chapters else { return nil }
                return (chapter: ChapterRef(book: info.code, chapter: ref.chapter), verse: ref.verse)
            }
            // Gedruckter Vers ist die Psalm-Überschrift: das Kapitel von oben zeigen.
            guard chapter <= info.chapters else { return nil }
            return (chapter: ChapterRef(book: info.code, chapter: chapter), verse: nil)
        }
        let top = VerseRef(book: info.code, chapter: chapter, verse: 1)
        if chapter <= info.chapters, Numbering.local(top, in: translation).chapter == chapter {
            return (chapter: ChapterRef(book: info.code, chapter: chapter), verse: nil)
        }
        guard let start = Numbering.shared(info.code, chapter, 1, in: translation), start.chapter <= info.chapters else { return nil }
        let verse: Int? = start.verse > 1 ? start.verse : nil
        return (chapter: ChapterRef(book: info.code, chapter: start.chapter), verse: verse)
    }

    /// Wie `hits`, aber nur Stellen, deren Vers es in der gewählten Übersetzung auch gibt („Joh 3,99“ nicht).
    static func options(_ input: String, translation: Translation = Prefs.translation) -> [Hit] {
        hits(input, translation: translation).filter { hit in
            guard let verse = hit.verse else { return true }
            return Bible.text(translation)?.text(VerseRef(book: hit.chapter.book, chapter: hit.chapter.chapter, verse: verse)) != nil
        }
    }

    /// Die Stelle, wenn sie eindeutig ist; `nil`, wenn nichts passt, mehrere Bücher gemeint sein können oder das Kürzel aus einer
    /// anderen Sprache stammt.
    static func parse(_ input: String, translation: Translation = Prefs.translation) -> Hit? {
        only(hits(input, translation: translation))
    }

    /// Wie `parse`, aber nur, wenn es den Vers in der gewählten Übersetzung auch gibt.
    static func existing(_ input: String, translation: Translation = Prefs.translation) -> Hit? {
        only(options(input, translation: translation))
    }

    /// Der eine sichere Treffer: Nur ihn öffnet die App ohne Nachfrage.
    static func only(_ hits: [Hit]) -> Hit? {
        guard hits.count == 1, let hit = hits.first, !hit.isForeign else { return nil }
        return hit
    }

    /// Bücher, die mit diesem Namen oder Kürzel gemeint sein können. Meist eines; mehrere nur, wenn es wirklich mehrdeutig ist
    /// (italienisch „Gn“: Jona oder Genesis). Das Buch, dessen Kürzel die App selbst druckt, steht vorn.
    static func books(for name: String) -> [BookInfo] { matches(for: name).books }

    /// `isForeign`: nur in einer anderen Sprache üblich und kein ganzer deutscher oder englischer Name („John“ ist eindeutig, „Sg“ nicht).
    private static func matches(for name: String) -> (books: [BookInfo], isForeign: Bool) {
        func result(_ codes: [String], isForeign: Bool = false) -> (books: [BookInfo], isForeign: Bool) {
            (codes.compactMap(Bible.book), isForeign)
        }
        let typed = plain(name)
        let key = fold(typed)
        guard !key.isEmpty else { return result([]) }
        let own = BookIndex.names(AppLang.current)
        // 1. Genau so üblich in der Sprache der App. Mit Akzent zuerst: portugiesisch ist „Jó“ Hiob, „Jo“ Johannes.
        if let hit = own.exact[typed] ?? own.folded[key] { return result(hit) }
        // 2. Anfang eines Namens dieser Sprache („Psau 23“, „Giov 3“). Ein einzelner Buchstabe sagt zu wenig.
        if key.count > 1, let hit = own.starting(with: key) { return result(hit) }
        // 3. Genau so üblich auf Deutsch oder Englisch, dann in den übrigen Sprachen.
        let german = BookIndex.names("de"), english = BookIndex.names("en")
        if let hit = BookIndex.merge([german.folded[key], english.folded[key]]) {
            return result(hit, isForeign: !german.isName(key) && !english.isName(key))
        }
        if let hit = BookIndex.merge(AppLang.codes.map { BookIndex.names($0).folded[key] }) { return result(hit, isForeign: true) }
        // 4. Anfang eines deutschen oder englischen Namens.
        guard key.count > 1 else { return result([]) }
        return result(BookIndex.merge([german.starting(with: key), english.starting(with: key)]) ?? [], isForeign: true)
    }
}

/// Namen und Kurzformen aller Bücher in einer Sprache, einmal gerechnet (die Suche fragt bei jedem Buchstaben danach).
struct BookIndex: Sendable {
    /// Form mit Akzenten → Kürzel der Bücher.
    private(set) var exact: [String: [String]] = [:]
    /// Form ohne Akzente → Kürzel der Bücher.
    private(set) var folded: [String: [String]] = [:]
    /// Namen ohne Akzente, von denen der Anfang genügt.
    private var names: [(name: String, code: String)] = []

    private mutating func add(_ form: String, _ code: String, isName: Bool) {
        let plain = RefParser.plain(form), key = RefParser.normalize(form)
        if !(exact[plain] ?? []).contains(code) { exact[plain, default: []].append(code) }
        if !(folded[key] ?? []).contains(code) { folded[key, default: []].append(code) }
        if isName { names.append((name: key, code: code)) }
    }

    /// Ein ganzer Name („john“), keine Kurzform.
    func isName(_ key: String) -> Bool { names.contains { $0.name == key } }

    /// Deutsche Namen und Kürzel auch ohne Umlaut-Tasten: „Roemer“, „1. Koenige“, „Sprueche“.
    private mutating func addWithoutUmlauts() {
        let pairs = [("ä", "ae"), ("ö", "oe"), ("ü", "ue")]
        func spelled(_ form: String) -> String { pairs.reduce(form) { $0.replacingOccurrences(of: $1.0, with: $1.1) } }
        for (form, codes) in exact where spelled(form) != form {
            for code in codes { add(spelled(form), code, isName: false) }
        }
        for b in Bible.books where spelled(RefParser.plain(b.german)) != RefParser.plain(b.german) {
            add(spelled(RefParser.plain(b.german)), b.code, isName: true)
        }
    }

    /// Bücher, deren Name so beginnt, in der Reihenfolge der Bibel; `nil`, wenn keines.
    func starting(with key: String) -> [String]? {
        BookIndex.merge([names.filter { $0.name.hasPrefix(key) }.map(\.code)])
    }

    /// Vereinigung ohne Doppelte; `nil`, wenn nichts übrig bleibt.
    static func merge(_ lists: [[String]?]) -> [String]? {
        let all = Set(lists.compactMap { $0 }.joined())
        return all.isEmpty ? nil : all.sorted { (Bible.order[$0] ?? 999) < (Bible.order[$1] ?? 999) }
    }

    private init(_ language: String) {
        // Zuerst, was die App selbst druckt: Bei einer mehrdeutigen Kurzform steht dieses Buch dann vorn.
        if language == AppLang.current {
            for b in Bible.books { add(b.shortName, b.code, isName: false) }
            for b in Bible.books {
                add(b.name, b.code, isName: true)
                add(b.placeName, b.code, isName: true)
            }
        }
        if language == "de" { for b in Bible.books { add(b.german, b.code, isName: true) } }
        if language == "en" { for b in Bible.books { add(b.english, b.code, isName: true) } }
        for entry in BookAbbreviations.entries(language) { add(entry.form, entry.code, isName: entry.isName) }
        if language == "de" { addWithoutUmlauts() }
    }

    private static let lock = NSLock()
    nonisolated(unsafe) private static var cache: [String: BookIndex] = [:]

    static func names(_ language: String) -> BookIndex {
        lock.lock()
        defer { lock.unlock() }
        // Für die Sprache der App kommen die gedruckten Kürzel dazu.
        let key = language == AppLang.current ? "\(language).app" : language
        if let known = cache[key] { return known }
        let index = BookIndex(language)
        cache[key] = index
        return index
    }
}
