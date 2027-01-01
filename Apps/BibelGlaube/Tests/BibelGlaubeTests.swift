import XCTest
import SwiftData
import CryptoKit
import UserNotifications
import PhotoCore
@testable import BibelGlaube

final class BibelGlaubeTests: XCTestCase {
    /// Alle acht Texte nur einmal lesen (die App selbst behält höchstens drei).
    override class func setUp() {
        super.setUp()
        Bible.mostTexts = Translation.allCases.count
    }

    override class func tearDown() {
        Bible.mostTexts = 3
        super.tearDown()
    }

    private func text(_ t: Translation) throws -> BibleText {
        try XCTUnwrap(Bible.text(t))
    }

    /// Kein Vers der Ausgabe enthält das Muster. Gesucht wird in allen Versen auf einmal, je Vers eine Zeile.
    private func assertNoVerse(of t: Translation, matches pattern: String, file: StaticString = #filePath, line: UInt = #line) throws {
        let bible = try text(t)
        var lines: [String] = []
        for book in Bible.books {
            for c in 1...book.chapters { lines += bible.verses(book.code, c).map(\.1) }
        }
        XCTAssertEqual(lines.count, bible.verseCount, "\(t)", file: file, line: line)
        XCTAssertFalse(lines.contains { $0.contains("\n") }, "\(t)", file: file, line: line)
        let all = lines.joined(separator: "\n")
        let found = all.range(of: pattern, options: .regularExpression)
        XCTAssertNil(found, "\(t): \(found.map { all[all.lineRange(for: $0)] } ?? "")", file: file, line: line)
    }

    /// Jede Übersetzung ist die ganze Bibel: 66 Bücher, 1.189 Kapitel, 31.102 Verse in einheitlicher Zählung. Die Berean Standard
    /// Bible lässt 16 Verse aus, die in den ältesten Handschriften fehlen (in der Ausgabe selbst so).
    func testBibleTextsAreComplete() throws {
        let omittedInBSB: Set<String> = [
            "MAT.17.21", "MAT.18.11", "MAT.23.14", "MRK.7.16", "MRK.9.44", "MRK.9.46", "MRK.11.26", "MRK.15.28",
            "LUK.17.36", "LUK.23.17", "JHN.5.4", "ACT.8.37", "ACT.15.34", "ACT.24.7", "ACT.28.29", "ROM.16.24"
        ]
        XCTAssertEqual(Bible.books.count, 66)
        XCTAssertEqual(Bible.totalChapters, 1189)
        let reference = try text(.luther1912)
        for t in Translation.allCases {
            let bible = try text(t)
            XCTAssertEqual(bible.verseCount, t == .bsb ? 31086 : 31102, "\(t)")
            var missing: Set<String> = []
            for book in Bible.books {
                XCTAssertEqual(bible.chapterCount(book.code), book.chapters, "\(t) \(book.code)")
                for c in 1...book.chapters {
                    let own = bible.verses(book.code, c)
                    XCTAssertEqual(own.map(\.0), own.map(\.0).sorted(), "\(t) \(book.code) \(c)")
                    XCTAssertFalse(own.contains { $0.1.allSatisfy(\.isWhitespace) }, "\(t) \(book.code) \(c)")
                    let numbers = Set(own.map(\.0))
                    for (v, _) in reference.verses(book.code, c) where !numbers.contains(v) { missing.insert("\(book.code).\(c).\(v)") }
                }
            }
            XCTAssertEqual(missing, t == .bsb ? omittedInBSB : [], "\(t)")
        }
    }

    /// Früher fehlende Stellen und keine fremden Marken mehr im Text.
    func testFormerGapsAndCleanText() throws {
        let gaps = [("MAL", 4, 2), ("JOL", 2, 28), ("JOL", 3, 10), ("NUM", 16, 40), ("1KI", 4, 25), ("NEH", 4, 20), ("JOB", 41, 34),
                    ("DAN", 4, 37), ("2CO", 13, 14), ("ACT", 19, 41), ("EXO", 8, 30)]
        for t in Translation.allCases {
            let bible = try text(t)
            for (b, c, v) in gaps {
                XCTAssertGreaterThan(bible.text(VerseRef(book: b, chapter: c, verse: v))?.count ?? 0, 10, "\(t) \(b) \(c):\(v)")
            }
            try assertNoVerse(of: t, matches: #"\[\d+:\d+\]|\(H\d|<[a-z/]"#)
        }
    }

    /// Genau die Dateien, die `tools/bibel/pruefen.py` Zeichen für Zeichen gegen die Quellen geprüft hat (LIZENZ.md).
    func testFilesAreTheProvenOnes() throws {
        let proven = [
            "arc1911": "197b4061cdd81bcd213a3d25882cde74b6a142e7f9c41f893ddd552ffb8c039e",
            "bsb": "b15dfbc75a643a4d4d5f4f9ea3ba9a0ce77694d17ae4c273d113942fa71b0202",
            "gdanska1881": "21b7336ad908fe56ac624ad6b26c9ab1e5798c8000fa7a4382e03d8251dcd05c",
            "luther1912": "22f9d7da0244c71d68a7a801004b5e7a6030ebef184b677f14c826f70cbf9b99",
            "riveduta1927": "c1d328fa910009178a08702fd5a1c1fc1b810fb6a439f21a54df20d10d33f0be",
            "rv1909": "29700e0eba2acf8cd6bedd4a7c7e7319142da20f0b761991c2cedbd214b86dca",
            "segond1910": "ad70cfd49a89bdafb7ca3f9cd32bc71b267150354b42a4692e9c2ccbbc0c537b",
            "statenvertaling": "43dc5c8a47db427e2f46c7a7b3fb125db55c0edf669e6e15f179b67d6346dae5",
            "stellen": "69cdf60b310d0b1f581e47ad807dd7a2389c80f8a5e6a4d4fc412da3d5fafc2d",
            "umrechnung": "9d58faf226ba6cd8b2c26246e8a25c3c5842258cb587c01a9e83ff268734014e"
        ]
        for (name, sum) in proven {
            let url = try XCTUnwrap(Bundle.main.url(forResource: name, withExtension: "txt"), name)
            let hash = SHA256.hash(data: try Data(contentsOf: url)).map { String(format: "%02x", $0) }.joined()
            XCTAssertEqual(hash, sum, name)
        }
    }

    /// Stellen, die in einer früheren Fassung falsch waren: fehlende, falsche oder verklebte Wörter.
    func testKnownFormerTypos() throws {
        let cases: [(Translation, String, Int, Int, String)] = [
            (.luther1912, "JHN", 8, 12, "sondern wird das Licht des Lebens haben"),
            (.luther1912, "PSA", 1, 1, "tritt auf den Weg der Sünder"),
            (.luther1912, "MRK", 1, 13, "in der Wüste 40 Tage"),
            (.luther1912, "JDG", 11, 25, "je gerechtet oder gestritten"),
            (.luther1912, "JOS", 3, 5, "morgen wird der HERR"),
            (.luther1912, "JOS", 13, 30, "nämlich sechzig Städte"),
            (.luther1912, "PRO", 7, 18, "laß uns buhlen"),
            (.luther1912, "GEN", 2, 13, "das fließt um das ganze Mohrenland"),
            (.luther1912, "2SA", 5, 13, "von Hebron gekommen war"),
            (.luther1912, "2CH", 9, 6, "bis ich gekommen bin"),
            (.luther1912, "PSA", 119, 105, "meines Fußes"),
            (.segond1910, "MAT", 6, 13, "délivre-nous du malin"),
            (.segond1910, "MAT", 5, 44, "et priez pour ceux"),
            (.segond1910, "JHN", 20, 17, "va trouver mes frères, et dis-leur que je monte"),
            (.segond1910, "REV", 3, 5, "son nom du livre de vie, et je confesserai"),
            (.segond1910, "GEN", 2, 5, "et il n’y avait point d’homme pour cultiver le sol"),
            (.segond1910, "GEN", 27, 45, "la colère de ton frère se détourne de toi"),
            (.segond1910, "PSA", 106, 46, "la compassion De tous ceux"),
            (.segond1910, "JER", 31, 7, "Poussez des cris de joie sur Jacob"),
            (.segond1910, "MAT", 19, 18, "honore ton père et ta mère"),
            (.segond1910, "1PE", 1, 15, "selon qu’il est écrit"),
            (.segond1910, "REV", 13, 1, "Et il se tint sur le sable de la mer"),
            (.statenvertaling, "ECC", 5, 20, "in de blijdschap zijns harten"),
            (.statenvertaling, "DAN", 6, 10, "hij nu had in zijn opperzaal open vensters tegen Jeruzalem aan"),
            (.statenvertaling, "JOB", 41, 7, "zijn huid met haken vullen"),
        ]
        for (t, book, chapter, verse, words) in cases {
            let line = try text(t).text(VerseRef(book: book, chapter: chapter, verse: verse)) ?? ""
            XCTAssertTrue(line.contains(words), "\(t) \(book) \(chapter):\(verse): \(line)")
        }
        // Früher doppelt: Der Satz steht nur noch in einem der beiden Verse.
        let french = try text(.segond1910)
        XCTAssertFalse(french.text(VerseRef(book: "ACT", chapter: 19, verse: 40))?.contains("il congédia") ?? true)
        XCTAssertFalse(french.text(VerseRef(book: "HEB", chapter: 12, verse: 28))?.contains("feu dévorant") ?? true)
        // Zwei Wörter ohne Leerzeichen: kleiner Buchstabe, Satzzeichen, Buchstabe („Dieu,et“).
        for t in Translation.allCases {
            try assertNoVerse(of: t, matches: #"\p{Ll}[,;:]\p{L}|\p{L}\d|\d\p{L}|  "#)
        }
    }

    /// Derselbe Schlüssel zeigt in allen acht Texten denselben Vers (früher um bis zu einen Vers verschoben).
    func testSameVerseInEveryEdition() {
        func check(_ book: String, _ chapter: Int, _ verse: Int, _ words: [Translation: String]) {
            XCTAssertEqual(words.count, 8)
            for (t, word) in words {
                let line = BibleText.peek(VerseRef(book: book, chapter: chapter, verse: verse), in: t) ?? ""
                XCTAssertTrue(line.contains(word), "\(t) \(book) \(chapter):\(verse): \(line)")
            }
        }
        check("JHN", 1, 46, [.luther1912: "von Nazareth Gutes", .bsb: "good come from Nazareth", .segond1910: "venir de Nazareth",
                                 .rv1909: "De Nazaret", .riveduta1927: "buono da Nazaret", .arc1911: "boa de Nazareth",
                                 .statenvertaling: "uit Nazareth iets goeds", .gdanska1881: "z Nazaretu"])
        check("NEH", 8, 1, [.luther1912: "versammelte sich das", .bsb: "before the Water Gate", .segond1910: "la porte des eaux",
                                .rv1909: "la puerta de las Aguas", .riveduta1927: "tutto", .arc1911: "todo o povo se ajuntou",
                                .statenvertaling: "voor de Waterpoort", .gdanska1881: "przed bramą wodną"])
        check("1KI", 22, 50, [.luther1912: "Josaphat entschlief", .bsb: "Jehoshaphat rested", .segond1910: "Josaphat se coucha",
                                  .rv1909: "durmió Josaphat", .riveduta1927: "Giosafat si addormentò", .arc1911: "Josaphat dormiu",
                                  .statenvertaling: "Josafat ontsliep", .gdanska1881: "Zasnął tedy Jozafat"])
        check("1CH", 21, 25, [.luther1912: "gab David Ornan", .bsb: "David paid Ornan", .segond1910: "David donna à Ornan",
                                  .rv1909: "dió David á Ornán", .riveduta1927: "Davide diede ad Ornan", .arc1911: "David deu a Ornan",
                                  .statenvertaling: "David gaf aan Ornan", .gdanska1881: "Dawid dał Ornanowi"])
        check("2KI", 2, 14, [.luther1912: "nahm den Mantel", .bsb: "took the cloak", .segond1910: "prit le manteau",
                                 .rv1909: "tomando el manto", .riveduta1927: "preso il mantello", .arc1911: "tomou a capa",
                                 .statenvertaling: "nam den mantel", .gdanska1881: "wziąwszy płaszcz"])
    }

    /// Gedruckte Nummern einzelner Ausgaben und Verse mit zwei Nummern.
    func testPrintedNumbers() {
        func short(_ b: String, _ c: Int, _ v: Int, _ t: Translation) -> String { Numbering.shortLabel(VerseRef(book: b, chapter: c, verse: v), in: t) }
        withLanguage("de") {
            XCTAssertEqual(short("JOB", 41, 1, .statenvertaling), "40,20")
            XCTAssertEqual(short("EXO", 6, 2, .statenvertaling), "1")
            XCTAssertEqual(short("EXO", 6, 1, .statenvertaling), "5,24")
            XCTAssertEqual((27...30).map { short("JOB", 39, $0, .rv1909) }, ["30", "31", "32", "33"])
            XCTAssertEqual((1...5).map { short("JOB", 40, $0, .rv1909) }, ["39,34", "39,35", "39,36", "39,37", "39,38"])
            XCTAssertEqual(short("JOB", 40, 6, .rv1909), "1")
            // Ein Vers, zwei gedruckte Nummern: beide werden gezeigt, beide lassen sich eintippen.
            let farewell = VerseRef(book: "1SA", chapter: 20, verse: 42)
            XCTAssertEqual(Numbering.shortLabel(farewell, in: .luther1912), "42–21,1")
            XCTAssertEqual(farewell.label(in: .luther1912), "1. Samuel 20,42–21,1")
            XCTAssertEqual(Numbering.shared("1SA", 21, 1, in: .luther1912), farewell)
            XCTAssertEqual(farewell.label(in: .segond1910), "1. Samuel 20,42–43")
            XCTAssertEqual(farewell.label(in: .bsb), "1. Samuel 20,42")
            XCTAssertEqual(VerseRef(book: "REV", chapter: 12, verse: 17).label(in: .luther1912), "Offenbarung 12,17–18")
        }
    }

    /// Alte Zählung → heutige: Psalm 51,12 der französischen Ausgabe ist heute 51,10. Kein Ziel ohne Text.
    func testRenumberingTable() throws {
        let french = Renumbering.load(.segond1910)
        XCTAssertEqual(Renumbering.convert(VerseRef(book: "PSA", chapter: 51, verse: 12), table: french), VerseRef(book: "PSA", chapter: 51, verse: 10))
        XCTAssertEqual(Renumbering.convert(VerseRef(book: "JHN", chapter: 3, verse: 16), table: french), VerseRef(book: "JHN", chapter: 3, verse: 16))
        XCTAssertTrue(Renumbering.load(.bsb).isEmpty)
        for t in Translation.allCases {
            let bible = try text(t)
            for (book, spans) in Renumbering.load(t) {
                for s in spans {
                    for v in s.first...s.last {
                        let ref = VerseRef(book: book, chapter: s.newChapter, verse: s.newFirst + v - s.first)
                        XCTAssertNotNil(bible.text(ref), "\(t) \(ref)")
                    }
                }
            }
        }
    }

    /// Überschriften stehen getrennt, nicht mehr im ersten Vers.
    func testPsalmTitles() throws {
        let luther = try text(.luther1912)
        XCTAssertEqual(luther.title("PSA", 23), "Ein Psalm Davids.")
        XCTAssertTrue(luther.text(VerseRef(book: "PSA", chapter: 23, verse: 1))?.hasPrefix("Der HERR ist mein Hirte") == true)
        XCTAssertNil(luther.title("JHN", 3))
        for t in Translation.allCases { XCTAssertEqual(try text(t).titles["PSA"]?.count, 116, "\(t)") }
    }

    /// Gedruckte Nummern je Ausgabe, hin und zurück; die Markierung bleibt beim Wechsel auf demselben Vers.
    func testNumberingPerEdition() throws {
        let clean = VerseRef(book: "PSA", chapter: 51, verse: 10)
        XCTAssertTrue(try text(.luther1912).text(clean)?.hasPrefix("Schaffe in mir, Gott, ein reines Herz") == true)
        XCTAssertEqual(try text(.bsb).text(clean)?.hasPrefix("Create in me a clean heart"), true)
        XCTAssertEqual(Numbering.local(clean, in: .luther1912).verse, 12)
        XCTAssertEqual(Numbering.local(clean, in: .bsb).verse, 10)
        XCTAssertEqual(Numbering.shared("PSA", 51, 12, in: .luther1912), clean)
        XCTAssertNil(Numbering.shared("PSA", 51, 1, in: .luther1912), "gedruckter Vers 1 ist die Überschrift")
        let joel = VerseRef(book: "JOL", chapter: 2, verse: 28)
        XCTAssertEqual(Numbering.shared("JOL", 3, 1, in: .luther1912), joel)
        XCTAssertEqual(Numbering.shortLabel(joel, in: .bsb), "28")
        XCTAssertEqual(Numbering.shared("JOB", 41, 1, in: .luther1912), VerseRef(book: "JOB", chapter: 41, verse: 9))
        XCTAssertEqual(Numbering.shared("JOB", 40, 25, in: .luther1912), VerseRef(book: "JOB", chapter: 41, verse: 1))
        // Zwei Verse unter einer gedruckten Nummer: nur der erste trägt sie.
        XCTAssertTrue(Numbering.continuesPrevious(VerseRef(book: "2CO", chapter: 13, verse: 13), in: .luther1912))
        XCTAssertFalse(Numbering.continuesPrevious(VerseRef(book: "2CO", chapter: 13, verse: 12), in: .luther1912))
        // Wie viele Verse je Ausgabe unter der Nummer des vorigen stehen (gezählt direkt aus den Bibeltexten und `stellen.txt`).
        let expected: [Translation: Int] = [.luther1912: 3, .bsb: 0, .segond1910: 4, .rv1909: 3, .riveduta1927: 1, .arc1911: 0,
                                            .statenvertaling: 2, .gdanska1881: 8]
        for t in Translation.allCases {
            var merged = 0
            var previous: Numbering.Place?
            var run = 1
            let bible = try text(t)
            for book in Bible.books {
                for c in 1...book.chapters {
                    for (v, _) in bible.verses(book.code, c) {
                        let ref = VerseRef(book: book.code, chapter: c, verse: v)
                        let l = Numbering.local(ref, in: t)
                        run = v > 1 && l == previous ? run + 1 : 1
                        previous = l
                        XCTAssertLessThanOrEqual(run, 2, "\(t) \(ref): mehr als zwei Verse mit derselben Nummer")
                        // Wo zwei Verse unter einer Nummer stehen, führt die Nummer zum ersten der beiden.
                        let back = Numbering.shared(book.code, l.chapter, l.verse, in: t)
                        if back != ref {
                            merged += 1
                            XCTAssertTrue(back.map { $0 < ref && Numbering.local($0, in: t) == l } ?? false, "\(t) \(ref)")
                        }
                    }
                }
            }
            XCTAssertEqual(merged, expected[t], "\(t)")
        }
    }

    func testRangeLabels() {
        withLanguage("de") {
            func r(_ v: Int) -> VerseRef { VerseRef(book: "JHN", chapter: 3, verse: v) }
            XCTAssertEqual(Numbering.label([r(16)], in: .luther1912), "Johannes 3,16")
            XCTAssertEqual(Numbering.label([r(19), r(16), r(17)], in: .luther1912), "Johannes 3,16–17, 19")
            XCTAssertEqual(Numbering.label([VerseRef(book: "JOL", chapter: 2, verse: 27), VerseRef(book: "JOL", chapter: 2, verse: 28)], in: .luther1912),
                           "Joel 2,27, 3,1")
        }
    }

    /// „Vergleichen“ liest einzelne Verse direkt aus der Datei: gleicher Wortlaut wie im Leser, auch am Anfang und Ende.
    func testCompareReadsSameVerse() throws {
        for t in Translation.allCases {
            let bible = try text(t)
            for ref in [VerseRef(book: "GEN", chapter: 1, verse: 1), VerseRef(book: "JHN", chapter: 3, verse: 16), VerseRef(book: "REV", chapter: 22, verse: 21)] {
                XCTAssertEqual(BibleText.peek(ref, in: t), bible.text(ref), "\(t) \(ref)")
            }
        }
        XCTAssertEqual(CompareView.load(VerseRef(book: "JHN", chapter: 3, verse: 16), first: .bsb).count, 8)
        XCTAssertEqual(CompareView.load(VerseRef(book: "JHN", chapter: 5, verse: 4), first: .bsb).count, 7)
    }

    func testQuoteDropsHebrewLetter() {
        XCTAssertEqual(Bible.quote("Gimel. Wentel uw weg op den HEERE;"), "Wentel uw weg op den HEERE")
        XCTAssertEqual(Bible.quote("Der HERR ist mein Hirte"), "Der HERR ist mein Hirte")
        // Segond 1910: Verszeilen als Zeilen, nur in den Dichtungsbüchern, Namen brechen nicht um, kein Zeichen ändert sich.
        let line = "Je me couche et je m’endors en paix, Car toi seul, ô Éternel! tu me donnes la sécurité, L’Éternel Dieu"
        let shown = Bible.lines(line, book: "PSA", in: .segond1910)
        XCTAssertEqual(shown, "Je me couche et je m’endors en paix,\nCar toi seul, ô Éternel! tu me donnes la sécurité,\nL’Éternel Dieu")
        XCTAssertEqual(shown.replacingOccurrences(of: "\n", with: " "), line)
        XCTAssertEqual(Bible.lines("vous serez à lui, Sauve-moi de Dieu", book: "ISA", in: .segond1910), "vous serez à lui,\nSauve-moi de Dieu")
        XCTAssertEqual(Bible.lines(line, book: "JHN", in: .segond1910), line)
        XCTAssertEqual(Bible.lines(line, book: "PSA", in: .luther1912), line)
    }

    /// Ein Psalm steht in der Einzahl, ein Bereich in der Mehrzahl; getippt gelten beide.
    func testPsalmNames() {
        let ref = VerseRef(book: "PSA", chapter: 37, verse: 5)
        let names = ["de": "Psalm 37,5", "en": "Psalm 37:5", "fr": "Psaume 37:5", "es": "Salmo 37:5",
                     "it": "Salmo 37,5", "pt": "Salmo 37:5", "nl": "Psalm 37:5", "pl": "Psalm 37,5"]
        for (lang, name) in names {
            withLanguage(lang) {
                XCTAssertEqual(ref.label, name)
                XCTAssertEqual(RefParser.parse(ChapterRef(book: "PSA", chapter: 23).label)?.chapter, ChapterRef(book: "PSA", chapter: 23), lang)
            }
        }
        withLanguage("de") {
            XCTAssertEqual(PlanDay(index: 0, chapters: Array(Bible.chapters(of: "PSA").prefix(5))).label, "Psalm 1 bis 5")
        }
    }

    func testLastWordNeverAlone() {
        XCTAssertEqual(AppRecipe.keepLastWordsTogether("Notizen und Gebete."), "Notizen und\u{00A0}Gebete.")
        XCTAssertEqual(AppRecipe.keepLastWordsTogether("Gebete"), "Gebete")
    }

    private func withLanguage(_ code: String, _ body: () throws -> Void) rethrows {
        let d = UserDefaults.standard
        let before = d.string(forKey: AppLang.key)
        let translation = d.string(forKey: Prefs.translationKey)
        defer {
            d.set(before, forKey: AppLang.key)
            d.set(translation, forKey: Prefs.translationKey)
        }
        d.set(code, forKey: AppLang.key)
        d.removeObject(forKey: Prefs.translationKey)
        try body()
    }

    func testKnownVerse() throws {
        let ref = VerseRef(book: "JHN", chapter: 3, verse: 16)
        XCTAssertTrue(try text(.luther1912).text(ref)?.hasPrefix("Also hat Gott die Welt geliebt") == true)
        XCTAssertTrue(try text(.bsb).text(ref)?.hasPrefix("For God so loved the world") == true)
        XCTAssertTrue(try text(.segond1910).text(ref)?.hasPrefix("Car Dieu a tant aimé le monde") == true)
        XCTAssertTrue(try text(.rv1909).text(ref)?.hasPrefix("Porque de tal manera amó Dios al mundo") == true)
        XCTAssertTrue(try text(.riveduta1927).text(ref)?.hasPrefix("Poiché Iddio ha tanto amato il mondo") == true)
        XCTAssertTrue(try text(.arc1911).text(ref)?.hasPrefix("Porque Deus amou o mundo de tal maneira") == true)
        XCTAssertTrue(try text(.statenvertaling).text(ref)?.hasPrefix("Want alzo lief heeft God de wereld gehad") == true)
        XCTAssertTrue(try text(.gdanska1881).text(ref)?.hasPrefix("Albowiem tak Bóg umiłował świat") == true)
    }

    /// Jeder Tagesvers und jeder Themenvers steht in allen acht Übersetzungen.
    func testDailyAndTopicVersesExist() throws {
        for t in Translation.allCases {
            let bible = try text(t)
            for ref in DailyVerse.list { XCTAssertNotNil(bible.text(ref), "\(t) \(ref)") }
            for topic in VerseTopic.all { for ref in topic.refs { XCTAssertNotNil(bible.text(ref), "\(t) \(ref)") } }
        }
    }

    /// Jeder Plan-Tag verweist nur auf vorhandene Kapitel, und kein Tag ist leer.
    func testPlansPointToExistingChapters() throws {
        let bible = try text(.luther1912)
        for plan in PlanCatalog.all {
            XCTAssertFalse(plan.days.isEmpty, plan.id)
            for day in plan.days {
                XCTAssertFalse(day.chapters.isEmpty, "\(plan.id) Tag \(day.index)")
                for c in day.chapters { XCTAssertFalse(bible.verses(c.book, c.chapter).isEmpty, "\(plan.id) \(c)") }
            }
        }
        XCTAssertEqual(PlanCatalog.plan("psalmen30")?.length, 30)
        XCTAssertEqual(PlanCatalog.plan("bibel365")?.days.flatMap(\.chapters).count, Bible.totalChapters)
    }

    func testSpreadCoversAllChaptersInOrder() {
        let chapters = Bible.chapters(of: "PSA")
        let days = ReadingPlan.spread(chapters, over: 30)
        XCTAssertEqual(days.flatMap(\.chapters), chapters)
        XCTAssertEqual(days.first?.label, ChapterRef.range("PSA", 1, 5))
    }

    func testProgressBehindAndCatchUp() {
        let cal = Calendar(identifier: .gregorian)
        let now = cal.date(from: DateComponents(year: 2026, month: 12, day: 14, hour: 10))!
        let start = cal.date(byAdding: .day, value: -5, to: now)!
        let p = PlanProgress(length: 30, startDate: start, completed: [0, 1])
        XCTAssertEqual(p.currentDay, 2)
        XCTAssertEqual(p.scheduledDay(now: now, calendar: cal), 5)
        XCTAssertEqual(p.behind(now: now, calendar: cal), 3)
        let caught = PlanProgress(length: 30, startDate: p.caughtUpStart(now: now, calendar: cal), completed: [0, 1])
        XCTAssertEqual(caught.scheduledDay(now: now, calendar: cal), 2)
        XCTAssertEqual(caught.behind(now: now, calendar: cal), 0)
        // Um so viele Tage endet der Plan später; ohne Rückstand um keinen.
        XCTAssertEqual(p.delay(now: now, calendar: cal), 3)
        XCTAssertEqual(caught.delay(now: now, calendar: cal), 0)
        // Dazwischen Gelesenes verkürzt die Verschiebung nicht: Der Plan beginnt wieder beim ersten offenen Tag.
        XCTAssertEqual(PlanProgress(length: 30, startDate: start, completed: [0, 1, 3]).delay(now: now, calendar: cal), 3)
    }

    /// „Heute fällig“: offen bis heute → fällig; vorgelesen → nicht fällig; fertig → nie fällig.
    func testDueToday() {
        let cal = Calendar(identifier: .gregorian)
        let now = cal.date(from: DateComponents(year: 2026, month: 12, day: 14, hour: 10))!
        let start = cal.date(byAdding: .day, value: -4, to: now)!
        XCTAssertTrue(PlanProgress(length: 30, startDate: start, completed: [0, 1, 2, 3]).isDue(now: now, calendar: cal))
        XCTAssertTrue(PlanProgress(length: 30, startDate: start, completed: [0, 1]).isDue(now: now, calendar: cal))
        XCTAssertFalse(PlanProgress(length: 30, startDate: start, completed: [0, 1, 2, 3, 4]).isDue(now: now, calendar: cal))
        XCTAssertFalse(PlanProgress(length: 3, startDate: start, completed: [0, 1, 2]).isDue(now: now, calendar: cal))
    }

    /// Späterer Starttag: Bis dahin ist nichts fällig und nichts offen; am Starttag ist genau die erste Lesung dran.
    func testLaterStartHasNoBacklog() throws {
        let cal = Calendar(identifier: .gregorian)
        let now = try XCTUnwrap(cal.date(from: DateComponents(year: 2026, month: 12, day: 14, hour: 10)))
        let start = PlanProgress.nextNewYear(after: now, calendar: cal)
        XCTAssertEqual([cal.component(.year, from: start), cal.component(.month, from: start), cal.component(.day, from: start)], [2027, 1, 1])
        let p = PlanProgress(length: 30, startDate: start, completed: [])
        XCTAssertTrue(p.isUpcoming(now: now, calendar: cal))
        XCTAssertNotNil(p.startText(now: now, calendar: cal))
        XCTAssertFalse(p.isDue(now: now, calendar: cal))
        XCTAssertTrue(p.openDays(now: now, calendar: cal).isEmpty)
        XCTAssertEqual(PlanRow.rows(p, now: now, calendar: cal), [PlanRow(name: .day(0), day: 0, isNext: true)])
        XCTAssertFalse(p.isUpcoming(now: start, calendar: cal))
        XCTAssertNil(p.startText(now: start, calendar: cal))
        XCTAssertTrue(p.isDue(now: start, calendar: cal))
        XCTAssertEqual(p.currentDay, 0)
        XCTAssertEqual(p.scheduledDay(now: start, calendar: cal), 0)
    }

    /// Beginnt der Plan erst nächste Woche, ist nach dem vorgelesenen ersten Tag nicht „Morgen“ Tag 2 dran.
    func testNextDayOfAnUpcomingPlanIsNotTomorrow() throws {
        let cal = Calendar(identifier: .gregorian)
        let now = try XCTUnwrap(cal.date(from: DateComponents(year: 2026, month: 12, day: 30, hour: 10)))
        func isTomorrow(startIn days: Int, done: Set<Int>) throws -> Bool {
            let start = try XCTUnwrap(cal.date(byAdding: .day, value: days, to: now))
            return PlanProgress(length: 5, startDate: start, completed: done).isNextTomorrow(now: now, calendar: cal)
        }
        XCTAssertFalse(try isTomorrow(startIn: 7, done: [0]))
        XCTAssertTrue(try isTomorrow(startIn: 1, done: []))
        XCTAssertTrue(try isTomorrow(startIn: 0, done: [0]))
        XCTAssertFalse(try isTomorrow(startIn: 0, done: []))
        XCTAssertTrue(try isTomorrow(startIn: -1, done: [0, 1]))
        XCTAssertFalse(try isTomorrow(startIn: -9, done: [0, 1]), "Rückstand ist nie morgen")
    }

    /// Der Stand über dem Balken nennt Tag, Länge und Buch.
    func testPlanStand() throws {
        let plan = try XCTUnwrap(PlanCatalog.plan("psalmen30"))
        let psalms = try XCTUnwrap(Bible.book("PSA")).name
        XCTAssertEqual(PlanStand.text(plan, done: [0, 1], current: 2), "\(T("plan.dayOf", 3, 30)) · \(psalms)")
        XCTAssertEqual(PlanStand.text(plan, done: Set(0..<30), current: nil), T("plans.daysRead", 30, 30))
        XCTAssertEqual(PlanStand.fraction(plan, done: Set(0..<15)), 0.5, accuracy: 0.001)
    }

    /// Kurzes Antippen öffnet die Werkzeuge nie, langes Drücken immer.
    func testOnlyHoldingOpensVerseTools() {
        var selected: Set<Int> = []
        for verse in 1...20 { selected = ReaderView.selection(selected, touching: verse, isHold: false) }
        XCTAssertTrue(selected.isEmpty)
        selected = ReaderView.selection(selected, touching: 3, isHold: true)
        XCTAssertEqual(selected, [3])
        XCTAssertEqual(ReaderView.selection(selected, touching: 4, isHold: false), [3, 4])
        XCTAssertTrue(ReaderView.selection(selected, touching: 3, isHold: false).isEmpty)
    }

    /// Ein Plan-Tag ist erst geschafft, wenn alle seine Kapitel einzeln abgehakt sind.
    func testPlanPartsCompleteDay() {
        let day = PlanDay(index: 4, chapters: [ChapterRef(book: "PSA", chapter: 21), ChapterRef(book: "PSA", chapter: 22)])
        let first = PlanParts.key(day: 4, day.chapters[0])
        let second = PlanParts.key(day: 4, day.chapters[1])
        XCTAssertFalse(PlanParts.dayComplete(day, done: [first]))
        XCTAssertTrue(PlanParts.dayComplete(day, done: [first, second]))
        XCTAssertFalse(PlanParts.dayComplete(day, done: [PlanParts.key(day: 3, day.chapters[0]), second]))
        XCTAssertFalse(PlanParts.dayComplete(PlanDay(index: 0, chapters: []), done: []))
    }

    /// Alle Pläne stehen in einer Liste, kurze zuerst, und keiner fehlt.
    func testCatalogByLength() {
        XCTAssertEqual(PlanCatalog.byLength.map(\.length), PlanCatalog.all.map(\.length).sorted())
        XCTAssertEqual(Set(PlanCatalog.byLength.map(\.id)), Set(PlanCatalog.all.map(\.id)))
    }

    /// Empfehlung für den Anfang: der leichteste noch nicht begonnene Plan, höchstens ein Kapitel am Tag.
    func testStarterPlan() throws {
        XCTAssertEqual(PlanCatalog.starter(known: [])?.id, "anfang5")
        let second = try XCTUnwrap(PlanCatalog.starter(known: ["anfang5", "psalmen30"]))
        XCTAssertEqual(second.id, "markus16")
        XCTAssertTrue(second.days.allSatisfy { $0.chapters.count == 1 })
        XCTAssertNil(PlanCatalog.starter(known: Set(PlanCatalog.all.map(\.id))))
    }

    /// Offene Tage werden benannt, nicht nur gezählt; der heutige Tag selbst zählt nicht als Rückstand.
    func testOpenDays() {
        let cal = Calendar(identifier: .gregorian)
        let now = cal.date(from: DateComponents(year: 2026, month: 12, day: 27, hour: 10))!
        let start = cal.date(byAdding: .day, value: -6, to: now)!
        let p = PlanProgress(length: 30, startDate: start, completed: [0, 1, 2, 3])
        XCTAssertEqual(p.openDays(now: now, calendar: cal), [4, 5])
        XCTAssertEqual(p.dayInBook(now: now, calendar: cal), 4)
        XCTAssertEqual(PlanProgress(length: 30, startDate: start, completed: [0, 1, 3]).openDays(now: now, calendar: cal), [2, 4, 5])
        // Für heute alles gelesen: Im Buch bleibt der zuletzt geschaffte Tag stehen, nicht schon der morgige.
        XCTAssertEqual(PlanProgress(length: 30, startDate: start, completed: Set(0...6)).dayInBook(now: now, calendar: cal), 6)
        XCTAssertNil(PlanProgress(length: 3, startDate: start, completed: [0, 1, 2]).dayInBook(now: now, calendar: cal))
        XCTAssertTrue(PlanProgress(length: 0, startDate: start, completed: []).openDays(now: now, calendar: cal).isEmpty)
        withLanguage("de") {
            XCTAssertEqual(OpenDays.count([]), "")
            XCTAssertEqual(OpenDays.count([4]), "1\u{00A0}Tag offen")
            XCTAssertEqual(OpenDays.count([4, 5]), "2\u{00A0}Tage offen")
            XCTAssertEqual(OpenDays.text([]), "")
            XCTAssertEqual(OpenDays.text([4]), "Tag 5 offen")
            XCTAssertEqual(OpenDays.text([5, 4]), "Tag 5 und 6 offen")
            XCTAssertEqual(OpenDays.text([4, 5, 6]), "Tag 5 bis 7 offen")
            XCTAssertEqual(OpenDays.text([2, 4, 5]), "3 Tage offen, ab Tag 3")
        }
    }

    /// Weiterlesen in einem Buch: das erste ungelesene Kapitel, am Ende wieder das erste.
    func testShelfNextChapter() {
        let read: Set<ChapterRef> = [ChapterRef(book: "RUT", chapter: 1)]
        XCTAssertEqual(Shelf.nextChapter(in: "RUT", read: read), ChapterRef(book: "RUT", chapter: 2))
        XCTAssertEqual(Shelf.nextChapter(in: "JUD", read: [ChapterRef(book: "JUD", chapter: 1)]), ChapterRef(book: "JUD", chapter: 1))
        XCTAssertEqual(Shelf.started(read: read), 1)
    }

    /// Alle Buchbilder liegen im App-Paket und lassen sich laden: je Anzahl der Kapitel Grund und Blätter, je Sprache die beiden großen.
    func testBookImagesExist() throws {
        var names = ["buch-plus", "buch-schnitt-weiss", "buch-schnitt-gold"]
        names += names.map { $0 + "-dunkel" }
        for count in PlanBook.sets { names += ["weiss", "gold", "blau"].map { "mappe-\(count)-\($0)" } }
        names += ["buch-einstieg", "buch-einstieg-dunkel", "buch-geschafft", "buch-geschafft-dunkel"]
        for total in 1...BookLeaf.most {
            names.append(BookImage.ground(total))
            names.append(BookImage.ground(total) + "-dunkel")
            for slot in 0..<total {
                for state in [BookLeaf.State.read, .now, .open] { names.append(BookImage.leaf(slot, of: total, state)) }
            }
        }
        for language in AppLang.codes {
            names.append(BookImage.text("einstieg", language: language))
            names.append(BookImage.text("geschafft", language: language))
            names.append(BookImage.pages(language: language))
            names.append("mappe-text-\(language)")
        }
        XCTAssertEqual(Set(names).count, 6 + 4 + 7 * 3 + 7 * 2 + 28 * 3 + 32)
        for name in names {
            let image = try XCTUnwrap(BookImage.load(name), name)
            XCTAssertEqual(image.size.width, 393, accuracy: 1, name)
        }
        // Bilder mit Seiten und Einband haben eine eigene Fassung für das dunkle Aussehen, gleich groß wie die helle.
        let closed = ["buch-plus", "buch-schnitt-weiss", "buch-schnitt-gold"]
        let grounds = (1...BookLeaf.most).map { BookImage.ground($0) }
        let opened = ["buch-einstieg", "buch-geschafft"] + grounds
        for name in closed + opened {
            let night = try XCTUnwrap(BookImage.load(name, night: true), name)
            XCTAssertEqual(night.size, try XCTUnwrap(BookImage.file(name + "-dunkel")).size, name)
            XCTAssertEqual(night.size, try XCTUnwrap(BookImage.file(name)).size, name)
        }
        // Jeder Plan hat sein kleines Buch, 96 × 64 pt.
        for plan in PlanCatalog.all {
            let thumb = try XCTUnwrap(BookImage.file(PlanThumb.name(plan.length)), plan.id)
            XCTAssertEqual(thumb.size, CGSize(width: 96, height: 64), plan.id)
        }
        let ground = try XCTUnwrap(BookImage.load(BookImage.ground(5)))
        XCTAssertEqual(ground.size.height, BookTips.size.height, accuracy: 1)
        XCTAssertEqual(try XCTUnwrap(BookImage.load("buch-schnitt-gold")).size.height, GiltEdge.size.height, accuracy: 1)
        XCTAssertEqual(try XCTUnwrap(BookImage.load("mappe-30-weiss")).size.height, PlanBook.size.height, accuracy: 1)
        // Die Schrift liegt deckungsgleich auf ihrem Bild.
        for scene in ["einstieg", "geschafft"] {
            let picture = try XCTUnwrap(BookImage.file("buch-\(scene)"))
            XCTAssertEqual(try XCTUnwrap(BookImage.file(BookImage.text(scene))).size, picture.size, scene)
        }
    }

    /// Reiter an der Bibel: je Kapitel und Farbe einer, von vorn nach hinten, immer auf der vorderen Seite des Buchs.
    func testBibleTabs() throws {
        func mark(_ book: String, _ chapter: Int, verse: Int = 1, color: Int = -1, note: String = "") -> VerseMark {
            let m = VerseMark(ref: VerseRef(book: book, chapter: chapter, verse: verse))
            m.colorIndex = color
            m.note = note
            return m
        }
        let tabs = BibleTab.make([mark("REV", 22, color: 0), mark("PSA", 23, color: 1), mark("PSA", 23, verse: 4, color: 1),
                                  mark("JHN", 3, note: "Merken"), mark("GEN", 1)])
        XCTAssertEqual(tabs.map(\.color), [1, -1, 0])
        XCTAssertEqual(tabs.map(\.share), tabs.map(\.share).sorted())
        XCTAssertEqual(try XCTUnwrap(tabs.last).share, 1, accuracy: 0.001)
        XCTAssertNil(GiltEdge.share(ChapterRef(book: "PSA", chapter: 151)))
        for slot in 0..<BibleTab.most {
            for share in [0.0, 0.5, 1.0] {
                let box = BibleTab.path(share, slot: slot).boundingRect
                XCTAssertGreaterThan(box.minX, GiltEdge.edges[0][0].x)
                XCTAssertLessThan(box.maxX, GiltEdge.edges[1][0].x + 6)
                XCTAssertLessThan(box.maxY, GiltEdge.size.height)
            }
        }
        let many = Bible.allChapters.prefix(60).map { mark($0.book, $0.chapter, color: 2) }
        XCTAssertEqual(BibleTab.make(many).count, BibleTab.most)
    }

    /// Kleingedrucktes der Bezahlseite: In der letzten Zeile steht nie nur ein Wort.
    func testLastClauseStaysTogether() {
        let space = "\u{00A0}"
        XCTAssertEqual(AppRecipe.keepLastClauseTogether("Jederzeit kündbar, spätestens 24 Stunden vor Ablauf."),
                       "Jederzeit kündbar, spätestens\(space)24\(space)Stunden\(space)vor\(space)Ablauf.")
        XCTAssertEqual(AppRecipe.keepLastClauseTogether("eins zwei drei vier fünf"), "eins zwei drei\(space)vier\(space)fünf")
        XCTAssertEqual(AppRecipe.keepLastClauseTogether("eins, zwei drei vier", most: 5), "eins, zwei\(space)drei\(space)vier")
        XCTAssertEqual(AppRecipe.keepLastClauseTogether("eins zwei"), "eins\(space)zwei")
        XCTAssertEqual(AppRecipe.keepLastClauseTogether(T("plus.fine")).replacingOccurrences(of: space, with: " "),
                       T("plus.fine").replacingOccurrences(of: space, with: " "))
    }

    /// Goldschnitt: Streifen stehen an der Stelle der gelesenen Kapitel und sind nie unsichtbar dünn.
    func testGiltEdge() {
        let total = Bible.totalChapters
        XCTAssertTrue(GiltEdge.path([], total: total).isEmpty)
        XCTAssertTrue(GiltEdge.path([0..<3], total: 0).isEmpty)
        XCTAssertTrue(GiltEdge.runs(read: []).isEmpty)
        XCTAssertEqual(GiltEdge.runs(read: Set(Bible.allChapters)), [0..<total])
        XCTAssertEqual(GiltEdge.runs(read: [ChapterRef(book: "GEN", chapter: 1), ChapterRef(book: "REV", chapter: 22)]), [0..<1, (total - 1)..<total])
        // Die ganze Bibel reicht von 5,5 bis 98 Prozent der Kante.
        let left = GiltEdge.edges[0]
        let whole = GiltEdge.path([0..<total], total: total).boundingRect
        XCTAssertEqual(whole.minX, left[0].x, accuracy: 0.5)
        XCTAssertEqual(GiltEdge.point(left, 0).y, left[0].y + (left[1].y - left[0].y) * 0.22, accuracy: 0.1)
        XCTAssertEqual(GiltEdge.point(left, 1).y, left[3].y + (left[4].y - left[3].y) * 0.92, accuracy: 0.1)
        // Ein einzelnes Kapitel, auch das letzte.
        for run in [0..<1, 600..<601, (total - 1)..<total] {
            let band = GiltEdge.band(run, total: total)
            XCTAssertEqual(band.to - band.from, GiltEdge.least, accuracy: 0.0001)
            XCTAssertGreaterThanOrEqual(band.from, 0)
            XCTAssertLessThanOrEqual(band.to, 1.0001)
        }
    }

    /// Planbuch: Jeder Plan hat ein Bild, und die Karte nennt genau so viele Blätter.
    func testPlanBookMaps() throws {
        for plan in PlanCatalog.all where plan.length <= 40 && plan.length > BookLeaf.most {
            XCTAssertTrue(PlanBook.sets.contains(plan.length), plan.id)
        }
        for count in PlanBook.sets {
            let map = try XCTUnwrap(PlanBook.map(count), "\(count)")
            var seen = [Bool](repeating: false, count: 256)
            for number in map { seen[Int(number)] = true }
            XCTAssertEqual(seen.lastIndex(of: true), count)
            // Bei ungerader Anzahl steht das mittlere Blatt genau auf der Kante und darf fehlen.
            let missing = (1...count).filter { !seen[$0] }
            XCTAssertTrue(missing.allSatisfy { count % 2 == 1 && $0 == (count + 1) / 2 }, "\(count): \(missing)")
        }
    }

    func testPlanBookLeaves() {
        let first = PlanBook.leaves(length: 30, done: [0, 1, 2, 3], current: 4)
        XCTAssertEqual(first.count, 30)
        XCTAssertEqual(Array(first.prefix(6)), [.read, .read, .read, .read, .now, .open])
        for length in [90, 365] {
            let spans = (0..<30).map { PlanBook.span($0, of: 30, length: length) }
            XCTAssertEqual(spans.reduce(0) { $0 + $1.count }, length)
            XCTAssertEqual(spans.first?.lowerBound, 0)
            XCTAssertEqual(spans.last?.upperBound, length)
        }
        // Rückstand: so viele blaue Blätter, wie Tage offen sind; der heutige zählt nicht dazu.
        let behind = PlanBook.leaves(length: 30, done: [0, 1, 2, 3], current: 4, overdue: [4, 5])
        XCTAssertEqual(Array(behind.prefix(7)), [.read, .read, .read, .read, .now, .now, .open])
        XCTAssertEqual(behind.filter { $0 == .now }.count, 2)
        // Golden erst, wenn alle Tage des Blatts gelesen sind.
        XCTAssertEqual(PlanBook.leaves(length: 90, done: [0, 1], current: 2)[0], .now)
        XCTAssertEqual(PlanBook.leaves(length: 90, done: [0, 1, 2], current: 3)[0], .read)
        XCTAssertEqual(PlanBook.leaves(length: 90, done: [0, 1, 2], current: 3)[1], .now)
        XCTAssertEqual(PlanBook.leaves(length: 365, done: [], current: nil), Array(repeating: .open, count: 30))
        XCTAssertEqual(PlanBook.leaves(length: 365, done: Set(0..<365), current: nil), Array(repeating: .read, count: 30))
    }

    /// Die Kante zwischen zwei Farben ist gemischt, nicht treppig: Mitte vierfach, Nachbarn doppelt, Ecken einfach.
    func testPlanBookSoftEdge() throws {
        func shares(_ s: [UInt8]) -> [Int] {
            s.withUnsafeBufferPointer { buffer in
                let share = PlanBook.shares(buffer, at: 4, width: 3)
                return [share.gold, share.blue]
            }
        }
        XCTAssertEqual(shares([1, 1, 1, 1, 1, 1, 1, 1, 1]), [16, 0])
        XCTAssertEqual(shares([0, 0, 2, 0, 0, 2, 0, 0, 2]), [0, 4])
        XCTAssertEqual(shares([1, 1, 2, 1, 2, 2, 2, 2, 2]), [5, 11])
        let leaves = PlanBook.leaves(length: 30, done: [0, 1, 2, 3], current: 4)
        let image = try XCTUnwrap(PlanBook.image(leaves, night: false))
        XCTAssertEqual(image.size.width, PlanBook.size.width, accuracy: 0.5)
        XCTAssertNotNil(PlanBook.known(leaves, night: false))
        XCTAssertNil(PlanBook.known(PlanBook.leaves(length: 30, done: [], current: 7), night: true))
    }

    /// Neuer Plan: Das kleine Buch wird mit der Dauer sichtbar dicker, und jedes hat auch ein dunkles Bild.
    func testPlanThumbThickness() throws {
        func height(_ days: Int) throws -> Int {
            let name = PlanThumb.name(days)
            let canvas = try XCTUnwrap(BookPixels.context(name), name)
            let bytes = try XCTUnwrap(BookPixels.bytes(canvas), name)
            // Deckende Zeilen in einer Spalte nahe der Bildmitte; der Schatten ist durchsichtig.
            let x = canvas.width / 3
            var rows = 0
            for y in 0..<canvas.height {
                let alpha = bytes[y * canvas.bytesPerRow + x * 4 + 3]
                if alpha > 240 { rows += 1 }
            }
            return rows
        }
        let short = try height(5)
        let long = try height(40)
        let year = try height(365)
        XCTAssertGreaterThan(short, 10)
        XCTAssertGreaterThan(long, short + 20)
        XCTAssertGreaterThan(year, long + 20)
        for plan in PlanCatalog.all {
            let name = PlanThumb.name(plan.length)
            let night = try XCTUnwrap(BookImage.load(name, night: true), name)
            XCTAssertEqual(night.size, try XCTUnwrap(BookImage.file(name)).size, name)
        }
    }

    /// Dunkles Aussehen: das blaue Blatt hebt sich mit mindestens 3:1 vom Grund ab, Gold bleibt, Weiß wird ruhiger.
    func testNightColors() {
        func light(_ c: (red: Int, green: Int, blue: Int)) -> Double {
            func part(_ value: Int) -> Double {
                let x = Double(value) / 255
                return x <= 0.04045 ? x / 12.92 : pow((x + 0.055) / 1.055, 2.4)
            }
            return 0.2126 * part(c.red) + 0.7152 * part(c.green) + 0.0722 * part(c.blue)
        }
        let ground = light((red: 0x0B, green: 0x0B, blue: 0x0F)) + 0.05
        XCTAssertGreaterThan((light(BookPixels.nightColor(0x2D, 0x3A, 0x9E)) + 0.05) / ground, 3)
        XCTAssertGreaterThan((light(BookPixels.nightColor(0x25, 0x30, 0x80)) + 0.05) / ground, 3)
        let gold = BookPixels.nightColor(0xFF, 0xD0, 0x5A)
        XCTAssertEqual([gold.red, gold.green, gold.blue], [0xFF, 0xD0, 0x5A])
        XCTAssertLessThan(BookPixels.nightColor(250, 250, 250).red, 235)
        // Halb durchsichtige Kanten bleiben gültig (Farbe nie größer als Deckung).
        let edge = BookPixels.nightColor(20, 25, 118, alpha: 120)
        XCTAssertLessThanOrEqual(max(edge.red, edge.green, edge.blue), 120)
    }

    /// Zeilen unter der Tagesleiste: heute und morgen, bei Rückstand der erste offene Tag und heute; der Knopf steht immer beim nächsten offenen Tag.
    func testPlanRows() throws {
        let cal = Calendar(identifier: .gregorian)
        let now = try XCTUnwrap(cal.date(from: DateComponents(year: 2026, month: 12, day: 27, hour: 10)))
        func rows(_ day: Int, _ completed: Set<Int>, length: Int = 30) -> [PlanRow] {
            let start = cal.date(byAdding: .day, value: -day, to: now) ?? now
            return PlanRow.rows(PlanProgress(length: length, startDate: start, completed: completed), now: now, calendar: cal)
        }
        XCTAssertEqual(rows(4, [0, 1, 2, 3]), [PlanRow(name: .today, day: 4, isNext: true), PlanRow(name: .tomorrow, day: 5)])
        // Letzter Tag: kein Morgen.
        XCTAssertEqual(rows(2, [0, 1], length: 3), [PlanRow(name: .today, day: 2, isNext: true)])
        // Heute schon gelesen, und einen Tag vorausgelesen.
        XCTAssertEqual(rows(4, [0, 1, 2, 3, 4]), [PlanRow(name: .today, day: nil), PlanRow(name: .tomorrow, day: 5)])
        XCTAssertEqual(rows(4, [0, 1, 2, 3, 4, 5]), [PlanRow(name: .today, day: nil), PlanRow(name: .day(6), day: 6)])
        // Rückstand: der erste offene Tag, gleich darunter heute.
        XCTAssertEqual(rows(6, [0, 1, 2, 3]), [PlanRow(name: .day(4), day: 4, isNext: true), PlanRow(name: .today, day: 6)])
        XCTAssertEqual(rows(6, [0]), [PlanRow(name: .day(1), day: 1, isNext: true), PlanRow(name: .today, day: 6)])
        XCTAssertEqual(rows(6, [0, 1, 2, 3, 6]).last, PlanRow(name: .today, day: nil))
        XCTAssertTrue(rows(6, [0, 1, 2], length: 3).isEmpty)
    }

    /// Die laufende Woche auf „Pläne“: immer volle sieben Tage mit dem Tag, der dran ist, bei kurzen Plänen der ganze Plan.
    func testPlanWeek() throws {
        XCTAssertEqual(PlanWeek.days(length: 30, around: 4), 0..<7)
        XCTAssertEqual(PlanWeek.days(length: 30, around: 7), 7..<14)
        XCTAssertEqual(PlanWeek.days(length: 30, around: 29), 23..<30)
        XCTAssertEqual(PlanWeek.days(length: 5, around: 3), 0..<5)
        XCTAssertTrue(PlanWeek.days(length: 0, around: 0).isEmpty)
        for plan in PlanCatalog.all {
            for day in 0..<plan.length {
                let week = PlanWeek.days(length: plan.length, around: day)
                XCTAssertTrue(week.contains(day), plan.id)
                XCTAssertEqual(week.count, min(PlanWeek.most, plan.length), plan.id)
            }
        }
        // Tag 5 eines Plans, der am Mittwoch begann, ist ein Sonntag.
        let cal = Calendar(identifier: .gregorian)
        let start = try XCTUnwrap(cal.date(from: DateComponents(year: 2026, month: 12, day: 23, hour: 18)))
        XCTAssertEqual(cal.component(.weekday, from: PlanWeek.date(of: 4, start: start, calendar: cal)), 1)
    }

    /// „Zuletzt gelesen“: nur angefangene, nicht fertige Bücher, das neueste zuerst.
    func testRecentBooks() throws {
        let old = Date(timeIntervalSince1970: 1_000), new = Date(timeIntervalSince1970: 2_000)
        let read = Set(Bible.chapters(of: "RUT")).union([ChapterRef(book: "GEN", chapter: 1), ChapterRef(book: "PSA", chapter: 1),
                                                         ChapterRef(book: "JHN", chapter: 1)])
        XCTAssertEqual(Shelf.recent(["RUT": new, "JHN": new, "GEN": old, "PSA": old], read: read).map(\.code), ["JHN", "GEN"])
        XCTAssertEqual(Shelf.recent(["RUT": new, "JHN": new, "GEN": old, "PSA": old], read: read, most: 3).map(\.code), ["JHN", "GEN", "PSA"])
        XCTAssertTrue(Shelf.recent([:], read: []).isEmpty)
    }

    /// Sehr große Schrift: Ein langes Wort bestimmt die Größe, kurze Texte behalten sie.
    @MainActor
    func testWordFit() {
        XCTAssertEqual(WordFit.size("Psalm 23", wanted: 53, room: 345), 53)
        let small = WordFit.size("1. Thessalonicher lesen", wanted: 53, weight: .semibold, room: 297)
        XCTAssertLessThan(small, 53)
        XCTAssertGreaterThan(small, 30)
        XCTAssertEqual(WordFit.size("", wanted: 20, room: 345), 20)
        // Verse werden mit der Leseschrift gemessen, in der sie auch dastehen.
        XCTAssertNotNil(UIFont(name: AppFont.scriptureName, size: 20))
        XCTAssertLessThan(WordFit.size("Barmherzigkeit", wanted: 60, isScripture: true, room: 200), 60)
    }

    /// Die Zahlen am Buch stehen von links nach rechts, im Bild und mit Abstand zueinander.
    func testBookTips() {
        XCTAssertEqual(BookTips.all.count, BookLeaf.most)
        for total in 1...BookLeaf.most {
            XCTAssertEqual(BookTips.all[total - 1].count, total)
            let spots = (0..<total).map { BookTips.label($0, of: total) }
            for (a, b) in zip(spots, spots.dropFirst()) {
                XCTAssertLessThan(a.x, b.x, "\(total)")
                XCTAssertGreaterThan(hypot(b.x - a.x, b.y - a.y), 20, "\(total)")
            }
            for (slot, spot) in spots.enumerated() {
                XCTAssertGreaterThan(spot.x, 20)
                XCTAssertLessThan(spot.x, BookTips.size.width - 20)
                XCTAssertGreaterThan(spot.y, 10)
                XCTAssertGreaterThanOrEqual(BookTips.labelWidth(slot, of: total), 24)
            }
        }
        XCTAssertEqual(BookTips.label(3, of: 2), .zero)
    }

    /// Kürzel der 66 Bücher: in jeder Sprache vorhanden, kurz genug für das Raster und keines doppelt.
    func testShortNames() {
        for language in AppLang.codes {
            withLanguage(language) {
                let names = Bible.books.map(\.shortName)
                XCTAssertEqual(Set(names).count, 66, language)
                for name in names {
                    XCTAssertFalse(name.hasPrefix("short."), "\(language) \(name)")
                    XCTAssertLessThanOrEqual(name.count, 8, "\(language) \(name)")
                }
            }
        }
    }

    /// „noch Psalm 23 bis 25“: nur Offenes, und eine Lücke wird nie zu „bis“.
    func testDayLeft() {
        let day = PlanDay(index: 4, chapters: (21...25).map { ChapterRef(book: "PSA", chapter: $0) })
        withLanguage("de") {
            XCTAssertEqual(day.label, "Psalm 21 bis 25")
            XCTAssertEqual(day.left { $0.chapter < 23 }.label, "Psalm 23 bis 25")
            XCTAssertEqual(day.left { $0.chapter < 25 }.label, "Psalm 25")
            XCTAssertEqual(day.left { $0.chapter == 22 || $0.chapter == 24 }.label, "Psalm 21 · 23 · 25")
        }
        XCTAssertTrue(day.left { _ in true }.chapters.isEmpty)
        XCTAssertEqual(day.left { _ in false }, day)
    }

    /// Blätter eines Plan-Tags: in einem Buch reicht die Zahl, sonst steht das Kürzel beim ersten Blatt jedes Buchs.
    func testDayLeaves() {
        let psalms = (21...25).map { ChapterRef(book: "PSA", chapter: $0) }
        let day = BookLeaf.day(psalms, now: psalms[2]) { $0.chapter < 23 }
        XCTAssertEqual(day.map(\.label), ["21", "22", "23", "24", "25"])
        XCTAssertEqual(day.map(\.state), [.read, .read, .now, .open, .open])
        let mixed = [ChapterRef(book: "GEN", chapter: 50), ChapterRef(book: "EXO", chapter: 1), ChapterRef(book: "EXO", chapter: 2)]
        let labels = BookLeaf.day(mixed, now: nil) { _ in false }.map(\.label)
        XCTAssertTrue(labels[0].hasSuffix("\u{00A0}50"))
        XCTAssertTrue(labels[1].hasSuffix("\u{00A0}1"))
        XCTAssertEqual(labels[2], "2")
        let many = Array(Bible.chapters(of: "PSA").prefix(12))
        XCTAssertEqual(BookLeaf.day(many, now: nil) { _ in false }.count, BookLeaf.most)
    }

    /// Thema des Tages: jeden Tag eines, reihum alle; jedes hat Verse aus mehreren Büchern und einen kurzen Vers zum Zeigen.
    func testLastLeafTurnsGolden() {
        let day = [21, 22, 23].map { ChapterRef(book: "PSA", chapter: $0) }
        XCTAssertEqual(DayDoneView.leaves(day, last: day[1], isGilded: false).map(\.state), [.read, .now, .read])
        XCTAssertEqual(DayDoneView.leaves(day, last: day[1], isGilded: true).map(\.state), [.read, .read, .read])
        XCTAssertEqual(DayDoneView.leaves(day, last: nil, isGilded: false).map(\.state), [.read, .read, .read])
        // Am Anfang ist vom Gold nichts zu sehen, am Ende alles; dazwischen steigt es nur.
        XCTAssertGreaterThan(GiltRise.edge(0).top, 0.7)
        XCTAssertEqual(GiltRise.edge(1).bottom, 0, accuracy: 0.001)
        let way = stride(from: 0.0, through: 1.0, by: 0.1).map { GiltRise.edge($0).bottom }
        XCTAssertEqual(way, way.sorted(by: >))
        XCTAssertLessThanOrEqual(GiltRise.time, 1)
    }

    func testDailyTopic() throws {
        let cal = Calendar(identifier: .gregorian)
        let day = try XCTUnwrap(cal.date(from: DateComponents(year: 2026, month: 12, day: 27)))
        XCTAssertEqual(VerseTopic.all[DailyTopic.index(for: day, calendar: cal)].id, "hope")
        let first = try XCTUnwrap(cal.date(from: DateComponents(year: 2026, month: 3, day: 1)))
        let week = (0..<VerseTopic.all.count).compactMap { cal.date(byAdding: .day, value: $0, to: first) }
        XCTAssertEqual(Set(week.map { DailyTopic.index(for: $0, calendar: cal) }).count, VerseTopic.all.count)
        let bible = try text(.standard)
        for topic in VerseTopic.all {
            XCTAssertGreaterThan(topic.refs.count, 1, topic.id)
            XCTAssertGreaterThan(topic.books.count, 1, topic.id)
            let ref = try XCTUnwrap(DailyTopic.verse(topic) { bible.text($0) }, topic.id)
            XCTAssertTrue(topic.refs.contains(ref))
            let short = try XCTUnwrap(DailyTopic.shortest(topic) { bible.text($0) }, topic.id)
            XCTAssertLessThanOrEqual(bible.text(short)?.count ?? .max, bible.text(ref)?.count ?? 0, topic.id)
            XCTAssertNotNil(BookImage.file(topic.photo), topic.photo)
            XCTAssertNotNil(BookImage.file(topic.photo + "-klein"), topic.photo)
            XCTAssertNotNil(BookImage.file(topic.bookPhoto), topic.bookPhoto)
        }
        // Zwei Tage nacheinander nie dasselbe Foto, auch nicht vom letzten zum ersten Thema.
        for (one, next) in zip(VerseTopic.all, Array(VerseTopic.all.dropFirst()) + [VerseTopic.all[0]]) {
            XCTAssertNotEqual(one.photo, next.photo, one.id)
        }
    }

    /// Vers bei „Tag geschafft“: eigene Markierung vor Tagesvers-Liste vor erstem Vers.
    func testTakeawayVerse() {
        let day = [ChapterRef(book: "PSA", chapter: 22), ChapterRef(book: "PSA", chapter: 23)]
        let own = VerseRef(book: "PSA", chapter: 23, verse: 4)
        XCTAssertEqual(TakeawayVerse.pick(day, marks: [VerseRef(book: "JHN", chapter: 3, verse: 16), own]), own)
        let unknown = [ChapterRef(book: "LEV", chapter: 13)]
        XCTAssertEqual(TakeawayVerse.pick(unknown, marks: []), VerseRef(book: "LEV", chapter: 13, verse: 1))
        XCTAssertNil(TakeawayVerse.pick([], marks: []))
    }

    /// Gratis bleiben ein Plan, fünf Notizen, ein Gebetsanliegen; „Plus“ steht erst da, wenn die Grenze erreicht ist.
    func testFreeLimits() {
        XCTAssertEqual([FreeLimits.activePlans, FreeLimits.notes, FreeLimits.prayers], [1, 5, 1])
        XCTAssertFalse(FreeLimits.isReached(0, FreeLimits.prayers, hasAccess: false))
        XCTAssertTrue(FreeLimits.isReached(1, FreeLimits.prayers, hasAccess: false))
        XCTAssertFalse(FreeLimits.isReached(1, FreeLimits.prayers, hasAccess: true))
        XCTAssertFalse(FreeLimits.isReached(4, FreeLimits.notes, hasAccess: false))
    }

    /// Zurückwischen im Leser: nur vom linken Rand und waagerecht, Rollen löst nichts aus.
    @MainActor
    func testBackSwipe() {
        XCTAssertTrue(ReaderView.isBackSwipe(from: CGPoint(x: 6, y: 300), by: CGSize(width: 120, height: 10)))
        XCTAssertFalse(ReaderView.isBackSwipe(from: CGPoint(x: 90, y: 300), by: CGSize(width: 120, height: 10)))
        XCTAssertFalse(ReaderView.isBackSwipe(from: CGPoint(x: 6, y: 300), by: CGSize(width: 100, height: 200)))
        XCTAssertFalse(ReaderView.isBackSwipe(from: CGPoint(x: 6, y: 300), by: CGSize(width: 30, height: 0)))
    }

    /// Gelesenes wird für lange Reihen zu zusammenhängenden Stücken.
    func testLeafRuns() {
        XCTAssertEqual(LeafStrip.runs([0, 1, 2, 5, 7, 8, 99], count: 9), [0..<3, 5..<6, 7..<9])
        XCTAssertTrue(LeafStrip.runs([], count: 5).isEmpty)
    }

    /// Bezahlseite: Beispiele heißen nur dann Beispiel, wenn nicht alle drei Pläne die eigenen sind; keiner steht doppelt da.
    func testPlusLines() throws {
        func own(_ id: String, _ day: Int) throws -> PlusText.PlanLine {
            PlusText.PlanLine(plan: try XCTUnwrap(PlanCatalog.plan(id)), day: day)
        }
        let none = PlusText.lines(own: [])
        XCTAssertEqual(none.lines.map(\.plan.id), ["psalmen30", "trost7", "johannes21"])
        XCTAssertTrue(none.isExample)
        XCTAssertFalse(none.lines.contains { $0.passage.isEmpty })
        let one = PlusText.lines(own: [try own("johannes21", 9)])
        XCTAssertEqual(one.lines.map(\.plan.id), ["johannes21", "psalmen30", "trost7"])
        XCTAssertEqual(one.lines.first?.day, 9)
        XCTAssertTrue(one.isExample)
        let four = PlusText.lines(own: [try own("nt90", 1), try own("gebet14", 2), try own("anfang5", 0), try own("trost7", 1)])
        XCTAssertFalse(four.isExample)
        XCTAssertEqual(four.lines.map(\.plan.id), ["nt90", "gebet14", "anfang5"])
    }

    /// Punkte je Buch: je Farbe einer, leere Einträge zählen nicht.
    func testBookTabs() {
        func mark(_ book: String, _ verse: Int, color: Int = -1, note: String = "") -> VerseMark {
            let m = VerseMark(ref: VerseRef(book: book, chapter: 1, verse: verse))
            m.colorIndex = color
            m.note = note
            return m
        }
        let tabs = BookTab.make([mark("PSA", 1, color: 2), mark("PSA", 2, color: 2), mark("JHN", 1, note: "Merken"), mark("GEN", 1)])
        XCTAssertEqual(tabs, [BookTab(book: Bible.order["PSA"] ?? -1, color: 2), BookTab(book: Bible.order["JHN"] ?? -1, color: -1)])
    }

    /// Themenliste: höchstens zwei Bücher, ungekürzt, keines doppelt.
    func testTopicBookNames() throws {
        try withLanguage("de") {
            let comfort = try XCTUnwrap(VerseTopic.all.first { $0.id == "comfort" })
            XCTAssertEqual(comfort.bookNames(most: 2), "Psalmen, Matthäus")
            XCTAssertEqual(comfort.bookNames(), "Psalmen, Matthäus, 2. Korinther, Offenbarung, Jesaja")
        }
    }

    func testShelfFractions() {
        let read = Set(Bible.chapters(of: "RUT")).union([ChapterRef(book: "PSA", chapter: 1), ChapterRef(book: "PSA", chapter: 2)])
        let f = Shelf.fractions(read: read)
        XCTAssertEqual(f[Bible.order["RUT"] ?? 0], 1)
        XCTAssertEqual(f[Bible.order["PSA"] ?? 0], 2.0 / 150, accuracy: 0.0001)
        XCTAssertEqual(f[Bible.order["GEN"] ?? 0], 0)
    }

    func testFinishedPlan() {
        let p = PlanProgress(length: 3, startDate: .now, completed: [0, 1, 2])
        XCTAssertTrue(p.isFinished)
        XCTAssertEqual(p.fraction, 1)
    }

    func testSearchFindsShepherd() throws {
        let result = try text(.luther1912).search("mein Hirte")
        XCTAssertTrue(result.hits.contains { $0.0 == VerseRef(book: "PSA", chapter: 23, verse: 1) })
    }

    /// Mehrere Wörter in beliebiger Reihenfolge, in jeder Sprache; die Anzahl ist ehrlich, auch über der Grenze.
    func testSearchWordsAndHonestCount() throws {
        for (lang, t) in zip(["de", "en", "fr", "es", "it", "pt", "nl", "pl"],
                             [Translation.luther1912, .bsb, .segond1910, .rv1909, .riveduta1927, .arc1911, .statenvertaling, .gdanska1881]) {
            try withLanguage(lang) {
                XCTAssertEqual(Translation.standard, t)
                let hits = try text(t).search(T("demo.search")).hits
                XCTAssertTrue(hits.contains { $0.0 == VerseRef(book: "1CO", chapter: 13, verse: 13) }, lang)
            }
        }
        let many = try text(.luther1912).search("Gott", limit: 50)
        XCTAssertEqual(many.hits.count, 50)
        XCTAssertGreaterThan(many.total, 2000)
        XCTAssertEqual(try text(.luther1912).search("xyzxyz").total, 0)
        XCTAssertEqual(try text(.luther1912).search("a").total, 0)
    }

    func testDailyVerseChangesDaily() {
        let cal = Calendar(identifier: .gregorian)
        let a = cal.date(from: DateComponents(year: 2026, month: 12, day: 14))!
        let b = cal.date(byAdding: .day, value: 1, to: a)!
        XCTAssertNotEqual(DailyVerse.ref(for: a, calendar: cal), DailyVerse.ref(for: b, calendar: cal))
    }

    /// Widget: derselbe Vers wie „Heute“, in jeder Ausgabe und an jedem Tag eines Jahres; Wechsel genau um Mitternacht.
    @MainActor
    func testWidgetShowsTheVerseOfToday() throws {
        let cal = Calendar(identifier: .gregorian)
        let start = try XCTUnwrap(cal.date(from: DateComponents(year: 2026, month: 12, day: 27, hour: 15)))
        for t in Translation.allCases {
            let data = try XCTUnwrap(VerseWidgetData.decode(WidgetSync.data(in: t).encoded), "\(t)")
            XCTAssertEqual(data.verses.count, DailyVerse.list.count)
            XCTAssertFalse(data.verses.contains { $0.text.isEmpty || $0.place.isEmpty }, "\(t)")
            for n in 0..<366 {
                let day = try XCTUnwrap(cal.date(byAdding: .day, value: n, to: start))
                let ref = DailyVerse.ref(for: day, calendar: cal)
                let shown = try XCTUnwrap(data.verse(on: day, calendar: cal))
                XCTAssertEqual(shown.text, Bible.quote(Bible.text(t)?.text(ref) ?? ""), "\(t) \(n)")
                XCTAssertEqual(shown.place, ref.label(in: t))
            }
        }
        let changes = VerseWidgetData.changes(from: start, days: 2, calendar: cal)
        XCTAssertEqual(changes.count, 3)
        XCTAssertEqual(changes.first, start)
        XCTAssertEqual(changes[1], cal.date(from: DateComponents(year: 2026, month: 12, day: 28)))
        XCTAssertNil(VerseWidgetData.decode(nil), "App noch nie offen: Hinweis statt eines Verses")
    }

    /// Vers als Bild: Auch der längste Vers jeder Ausgabe passt lesbar, ohne das Buch zu berühren; zu viele Verse ergeben kein Bild.
    func testVerseImageFitsTheLongestVerse() throws {
        for t in Translation.allCases {
            var longest = VerseRef(book: "EST", chapter: 8, verse: 9), length = 0
            let bible = try text(t)
            for book in Bible.books {
                for c in 1...book.chapters {
                    for (v, words) in bible.verses(book.code, c) where words.count > length {
                        longest = VerseRef(book: book.code, chapter: c, verse: v)
                        length = words.count
                    }
                }
            }
            let image = try XCTUnwrap(VerseImage.make([longest], in: t), "\(t)")
            let fit = try XCTUnwrap(image.fit, "\(t) \(longest)")
            XCTAssertGreaterThanOrEqual(fit.size, VerseImage.smallest)
            let picture = try XCTUnwrap(image.render(), "\(t)")
            XCTAssertEqual(picture.size, CGSize(width: VerseImage.width, height: fit.height))
            XCTAssertTrue(image.source.hasSuffix(t.title), image.source)
        }
        let shepherd = try XCTUnwrap(VerseImage.make([VerseRef(book: "PSA", chapter: 23, verse: 1)], in: .luther1912))
        XCTAssertEqual(shepherd.fit?.size, 76, "kurze Verse groß")
        XCTAssertNotNil(BookImage.file(shepherd.photo))
        let gap = try XCTUnwrap(VerseImage.make([VerseRef(book: "PSA", chapter: 23, verse: 1), VerseRef(book: "PSA", chapter: 23, verse: 4)], in: .luther1912))
        XCTAssertTrue(gap.text.contains(" … "), "Ausgelassenes bleibt sichtbar")
        XCTAssertNil(VerseImage.make((1...22).map { VerseRef(book: "EST", chapter: 9, verse: $0) }, in: .luther1912))
        XCTAssertNil(VerseImage.make([], in: .luther1912))
    }

    /// „Weder Kamera noch Fotos“ gilt weiter: Das Teilen-Blatt bietet kein „Bild sichern“ an, und die App fragt nie nach den Fotos.
    func testSharingAnImageNeverTouchesThePhotos() {
        XCTAssertTrue(PictureSheet.left.contains(.saveToCameraRoll))
        XCTAssertNil(Bundle.main.object(forInfoDictionaryKey: "NSPhotoLibraryAddUsageDescription"))
        XCTAssertNil(Bundle.main.object(forInfoDictionaryKey: "NSPhotoLibraryUsageDescription"))
    }

    /// Erster Start: keine Pflichtfragen. Wer früher mitten im Fragebogen aufgehört hat, landet auch in der App.
    func testNoRequiredQuestions() throws {
        let suite = "bibel.start.\(UUID().uuidString)"
        let d = try XCTUnwrap(UserDefaults(suiteName: suite))
        defer { d.removePersistentDomain(forName: suite) }
        FirstStart.skipOldQuestions(defaults: d)
        XCTAssertEqual(d.integer(forKey: WelcomeView.stageKey), 0, "neu: Begrüßung")
        d.set(true, forKey: WelcomeView.seenKey)
        FirstStart.skipOldQuestions(defaults: d)
        XCTAssertEqual(d.integer(forKey: WelcomeView.stageKey), FirstStart.done, "aus dem alten Fragebogen")
        d.set(1, forKey: WelcomeView.stageKey)
        FirstStart.skipOldQuestions(defaults: d)
        XCTAssertEqual(d.integer(forKey: WelcomeView.stageKey), FirstStart.done, "aus dem alten Planvorschlag")
    }

    /// Die freiwilligen Fragen setzen die Erinnerung; „Ohne Erinnerung“ schaltet sie wieder aus.
    func testPlanFinderSetsReminder() throws {
        let suite = "bibel.finder.\(UUID().uuidString)"
        let d = try XCTUnwrap(UserDefaults(suiteName: suite))
        defer { d.removePersistentDomain(forName: suite) }
        AppRecipe.applyReminder(OnboardingAnswers(values: ["time": "evening"]), defaults: d)
        XCTAssertTrue(d.bool(forKey: Prefs.reminderOnKey))
        XCTAssertEqual(d.integer(forKey: Prefs.reminderHourKey), 20)
        XCTAssertEqual(d.integer(forKey: Prefs.reminderMinuteKey), 30)
        AppRecipe.applyReminder(OnboardingAnswers(values: ["time": "none"]), defaults: d)
        XCTAssertFalse(d.bool(forKey: Prefs.reminderOnKey))
        XCTAssertFalse(d.bool(forKey: Prefs.reminderBlockedKey))
    }

    /// „Passenden Plan finden“ geht auch nach dem ersten Plan: nie ein schon begonnener, solange es andere gibt, und ohne Frage nach der Erinnerung.
    func testPlanFinderWorksAfterTheFirstPlan() {
        XCTAssertEqual(AppRecipe.furtherQuestions.map(\.id), ["experience", "minutes"])
        let new = OnboardingAnswers(values: ["experience": "new", "minutes": "5"])
        XCTAssertEqual(AppRecipe.suggestedPlan(new, known: []).id, "anfang5")
        var known: Set<String> = ["anfang5"]
        while known.count < PlanCatalog.all.count {
            let next = AppRecipe.suggestedPlan(new, known: known)
            XCTAssertTrue(known.insert(next.id).inserted, "\(next.id) wurde schon begonnen")
        }
        XCTAssertEqual(AppRecipe.suggestedPlan(new, known: known).id, "anfang5", "alle bekannt: der passende noch einmal")
        XCTAssertEqual(AppRecipe.suggestedPlan(OnboardingAnswers(values: ["experience": "daily", "minutes": "5"]), known: ["anfang5"]).id, "johannes21")
    }

    /// Sprachauswahl: Wahl wirkt sofort, „Wie das iPhone“ fällt auf eine der 8 Sprachen zurück.
    func testLanguageChoice() {
        let d = UserDefaults.standard
        let before = d.string(forKey: AppLang.key)
        defer { d.set(before, forKey: AppLang.key) }
        d.set("fr", forKey: AppLang.key)
        XCTAssertEqual(AppLang.current, "fr")
        XCTAssertEqual(Bible.book("JHN")?.name, T("book.JHN"))
        XCTAssertNotEqual(T("tab.today"), "tab.today", "fr.lproj fehlt im App-Paket")
        d.set("de", forKey: AppLang.key)
        XCTAssertEqual(Bible.book("JHN")?.name, "Johannes")
        XCTAssertEqual(VerseRef(book: "JHN", chapter: 3, verse: 16).label, "Johannes 3,16")
        d.set("", forKey: AppLang.key)
        XCTAssertTrue(AppLang.codes.contains(AppLang.current))
    }
}

final class RefParserTests: XCTestCase {
    /// Jede Sprache hat ihre eigene Ausgabe: alle acht nur einmal lesen.
    override class func setUp() {
        super.setUp()
        Bible.mostTexts = Translation.allCases.count
    }

    override class func tearDown() {
        Bible.mostTexts = 3
        super.tearDown()
    }

    func testTypedReferences() {
        let d = UserDefaults.standard
        let before = d.string(forKey: AppLang.key)
        defer { d.set(before, forKey: AppLang.key) }
        d.set("de", forKey: AppLang.key)
        XCTAssertEqual(RefParser.parse("Joh 3,16")?.chapter, ChapterRef(book: "JHN", chapter: 3))
        XCTAssertEqual(RefParser.parse("Joh 3,16")?.verse, 16)
        XCTAssertEqual(RefParser.parse("John 3:16")?.chapter, ChapterRef(book: "JHN", chapter: 3))
        XCTAssertEqual(RefParser.parse("1. Mose 1")?.chapter, ChapterRef(book: "GEN", chapter: 1))
        XCTAssertEqual(RefParser.parse("1 Kor 13")?.chapter, ChapterRef(book: "1CO", chapter: 13))
        XCTAssertEqual(RefParser.parse("Röm 8")?.chapter, ChapterRef(book: "ROM", chapter: 8))
        XCTAssertEqual(RefParser.parse("Mt 5")?.chapter, ChapterRef(book: "MAT", chapter: 5))
        XCTAssertEqual(RefParser.parse("psalm 23")?.chapter, ChapterRef(book: "PSA", chapter: 23))
        XCTAssertEqual(RefParser.parse("1 Joh 4")?.chapter, ChapterRef(book: "1JN", chapter: 4))
        XCTAssertNil(RefParser.parse("Joh 22"))
        XCTAssertNil(RefParser.parse("xyz 1"))
    }

    /// Getippt wird, wie es in der Ausgabe gedruckt ist; Verse, die es nicht gibt, werden abgelehnt.
    func testTypedLikePrintedEdition() {
        let d = UserDefaults.standard
        let before = d.string(forKey: AppLang.key)
        defer { d.set(before, forKey: AppLang.key) }
        d.set("de", forKey: AppLang.key)
        let sun = RefParser.existing("Mal 3,20", translation: .luther1912)
        XCTAssertEqual(sun?.chapter, ChapterRef(book: "MAL", chapter: 4))
        XCTAssertEqual(sun?.verse, 2)
        XCTAssertEqual(RefParser.existing("Joel 4", translation: .luther1912)?.chapter, ChapterRef(book: "JOL", chapter: 3))
        let spirit = RefParser.existing("Joel 3", translation: .luther1912)
        XCTAssertEqual(spirit?.chapter, ChapterRef(book: "JOL", chapter: 2))
        XCTAssertEqual(spirit?.verse, 28)
        XCTAssertEqual(RefParser.existing("Ps 51,12", translation: .luther1912)?.verse, 10)
        XCTAssertEqual(RefParser.existing("Ps 51,1", translation: .luther1912)?.chapter, ChapterRef(book: "PSA", chapter: 51))
        XCTAssertNil(RefParser.existing("Joh 3,99", translation: .luther1912))
        XCTAssertNil(RefParser.existing("Joh 5,4", translation: .bsb), "steht in dieser Ausgabe nicht")
        XCTAssertNotNil(RefParser.existing("Joh 5,4", translation: .luther1912))
    }

    /// Kurzformen in den übrigen Sprachen: Name oder eindeutiger Anfang des Namens der gewählten Sprache.
    func testTypedReferencesOtherLanguages() {
        let d = UserDefaults.standard
        let before = d.string(forKey: AppLang.key)
        defer { d.set(before, forKey: AppLang.key) }
        d.set("fr", forKey: AppLang.key)
        XCTAssertEqual(RefParser.parse("Jean 3,16")?.chapter, ChapterRef(book: "JHN", chapter: 3))
        XCTAssertEqual(RefParser.parse("Jean 3,16")?.verse, 16)
        XCTAssertEqual(RefParser.parse("psau 23")?.chapter, ChapterRef(book: "PSA", chapter: 23))
        XCTAssertNil(RefParser.parse("Je 3"), "mehrdeutig: Jérémie / Jean")
        XCTAssertEqual(RefParser.parse("John 3:16")?.chapter, ChapterRef(book: "JHN", chapter: 3))
        d.set("es", forKey: AppLang.key)
        XCTAssertEqual(RefParser.parse("Juan 3:16")?.chapter, ChapterRef(book: "JHN", chapter: 3))
        XCTAssertEqual(RefParser.parse("Sal 23")?.chapter, ChapterRef(book: "PSA", chapter: 23))
        d.set("it", forKey: AppLang.key)
        XCTAssertEqual(RefParser.parse("Giov 3")?.chapter, ChapterRef(book: "JHN", chapter: 3))
    }

    /// Führt eine Prüfung in jeder der acht Sprachen aus.
    private func inEveryLanguage(_ check: (String) -> Void) {
        let d = UserDefaults.standard
        let before = d.string(forKey: AppLang.key)
        defer { d.set(before, forKey: AppLang.key) }
        for language in AppLang.codes {
            d.set(language, forKey: AppLang.key)
            check(language)
        }
    }

    /// Was die App selbst auf ihre Blätter druckt, versteht sie auch: 66 Kürzel und Namen in 8 Sprachen. Nur italienisch „Gn“ ist wirklich
    /// mehrdeutig (Jona nach der CEI, früher Genesis).
    func testEveryPrintedShortNameFindsItsBook() {
        inEveryLanguage { language in
            for book in Bible.books {
                let found = RefParser.books(for: book.shortName).map(\.code)
                XCTAssertEqual(found.first, book.code, "\(language) \(book.shortName)")
                XCTAssertEqual(found.count, language == "it" && book.code == "JON" ? 2 : 1, "\(language) \(book.shortName) \(found)")
                for name in [book.name, book.placeName] {
                    XCTAssertEqual(RefParser.books(for: name).map(\.code), [book.code], "\(language) \(name)")
                }
            }
        }
    }

    /// Je Sprache zwei gängige Reihen, in der Reihenfolge der Bibel: Jede Kurzform führt zu genau diesem Buch.
    func testCommonAbbreviationsInEveryLanguage() {
        let common: [String: [String]] = [
            "de": [
                // Loccumer Richtlinien
                "Gen Ex Lev Num Dtn Jos Ri Rut 1Sam 2Sam 1Kön 2Kön 1Chr 2Chr Esra Neh Est Ijob Ps Spr Koh Hld Jes Jer Klgl Ez Dan Hos Joel Am Obd Jona Mi Nah Hab Zef Hag Sach Mal Mt Mk Lk Joh Apg Röm 1Kor 2Kor Gal Eph Phil Kol 1Thess 2Thess 1Tim 2Tim Tit Phlm Hebr Jak 1Petr 2Petr 1Joh 2Joh 3Joh Jud Offb",
                // Lutherbibel und Elberfelder
                "1.Mose 2.Mose 3.Mose 4.Mose 5.Mose Jos Ri Rt 1.Sam 2.Sam 1.Kön 2.Kön 1.Chr 2.Chr Esr Neh Esth Hi Ps Spr Pred Hhld Jes Jer Klag Hes Dan Hos Joel Amos Ob Jon Mich Nah Hab Zeph Hag Sach Mal Matth Mark Luk Joh Apostelg Röm 1.Kor 2.Kor Gal Eph Phil Kol 1.Thess 2.Thess 1.Tim 2.Tim Tit Philem Hebr Jak 1.Petr 2.Petr 1.Joh 2.Joh 3.Joh Jud Offenb"
            ],
            "en": [
                "Gen Exod Lev Num Deut Josh Judg Ruth 1Sam 2Sam 1Kgs 2Kgs 1Chr 2Chr Ezra Neh Esth Job Ps Prov Eccl Song Isa Jer Lam Ezek Dan Hos Joel Amos Obad Jonah Mic Nah Hab Zeph Hag Zech Mal Matt Mark Luke John Acts Rom 1Cor 2Cor Gal Eph Phil Col 1Thess 2Thess 1Tim 2Tim Titus Phlm Heb Jas 1Pet 2Pet 1John 2John 3John Jude Rev",
                "Gn Ex Lv Nm Dt Jos Jgs Ru 1Sm 2Sm 1Kings 2Kings 1Chron 2Chron Ezr Neh Est Jb Psalm Prv Eccles Sg Is Jer Lam Ezk Dn Hos Jl Am Ob Jon Mi Na Hb Zep Hg Zec Mal Mt Mk Lk Jn Act Rom 1Co 2Co Gal Ephes Php Col 1Th 2Th 1Tm 2Tm Ti Philem Heb Jam 1Pt 2Pt 1Jn 2Jn 3Jn Jd Rv"
            ],
            "fr": [
                "Gn Ex Lv Nb Dt Jos Jg Rt 1S 2S 1R 2R 1Ch 2Ch Esd Ne Est Jb Ps Pr Qo Ct Is Jr Lm Ez Dn Os Jl Am Ab Jon Mi Na Ha So Ag Za Ml Mt Mc Lc Jn Ac Rm 1Co 2Co Ga Ep Ph Col 1Th 2Th 1Tm 2Tm Tt Phm He Jc 1P 2P 1Jn 2Jn 3Jn Jude Ap",
                "Gen Exo Lév Nom Deut Jos Jug Ruth 1Sam 2Sam 1Rois 2Rois 1Chr 2Chr Esd Néh Esth Job Ps Prov Eccl Cant Ésa Jér Lam Ézé Dan Os Joël Am Abd Jon Mich Nah Hab Soph Agg Zach Mal Matt Marc Luc Jean Act Rom 1Cor 2Cor Gal Éph Phil Col 1Thess 2Thess 1Tim 2Tim Tit Philém Héb Jacq 1Pi 2Pi 1Jean 2Jean 3Jean Jude Apoc"
            ],
            "es": [
                "Gn Ex Lv Nm Dt Jos Jc Rt 1S 2S 1R 2R 1Cro 2Cro Esd Ne Est Jb Sal Pr Qo Ct Is Jr Lm Ez Dn Os Jl Am Ab Jon Mi Na Ha So Ag Za Ml Mt Mc Lc Jn Hch Rm 1Co 2Co Ga Ef Flp Col 1Ts 2Ts 1Tm 2Tm Tt Flm Hb St 1P 2P 1Jn 2Jn 3Jn Judas Ap",
                "Gén Éxo Lev Núm Deut Jos Jue Rut 1Sam 2Sam 1Rey 2Rey 1Crón 2Crón Esd Neh Est Job Sal Prov Ecl Cant Isa Jer Lam Eze Dan Ose Joel Amós Abd Jon Miq Nah Hab Sof Hag Zac Mal Mat Mar Luc Juan Hech Rom 1Cor 2Cor Gál Efe Fil Col 1Tes 2Tes 1Tim 2Tim Tit Film Heb Stg 1Ped 2Ped 1Juan 2Juan 3Juan Jud Apoc"
            ],
            "it": [
                "Gen Es Lv Nm Dt Gs Gdc Rt 1Sam 2Sam 1Re 2Re 1Cr 2Cr Esd Ne Est Gb Sal Pr Qo Ct Is Ger Lam Ez Dn Os Gl Am Abd Giona Mi Na Ab Sof Ag Zc Ml Mt Mc Lc Gv At Rm 1Cor 2Cor Gal Ef Fil Col 1Ts 2Ts 1Tm 2Tm Tt Fm Eb Gc 1Pt 2Pt 1Gv 2Gv 3Gv Gd Ap",
                "Ge Eso Le Nu De Gios Giudici Ru 1Sa 2Sa 1R 2R 1Cron 2Cron Esdra Nee Ester Giob Sl Prov Ec Cant Isa Gr Lam Eze Da Osea Gioe Amos Abdia Gion Mic Naum Abac So Agg Za Mal Matt Mar Lu Giov Att Ro 1Co 2Co Ga Efe Fl Col 1Te 2Te 1Ti 2Ti Tito Flm Ebr Giac 1P 2P 1Giov 2Giov 3Giov Giuda Apoc"
            ],
            "pt": [
                "Gn Ex Lv Nm Dt Js Jz Rt 1Sm 2Sm 1Rs 2Rs 1Cr 2Cr Esd Ne Est Jó Sl Pr Ecl Ct Is Jr Lm Ez Dn Os Jl Am Ab Jn Mq Na Hab Sf Ag Zc Ml Mt Mc Lc Jo At Rm 1Cor 2Cor Gl Ef Fl Cl 1Ts 2Ts 1Tm 2Tm Tt Fm Hb Tg 1Pd 2Pd 1Jo 2Jo 3Jo Jd Ap",
                "Gên Êx Lev Núm Deut Jos Juí Rute 1Sam 2Sam 1Reis 2Reis 1Crôn 2Crôn Ed Nee Et Jó Sal Pv Ec Cantares Isa Jer Lam Eze Dan Os Joel Amós Ob Jon Miq Naum Hc Sof Ageu Zac Mal Mat Mar Luc João Atos Rom 1Co 2Co Gál Efé Fp Col 1Tes 2Tes 1Tim 2Tim Tito Filemom Heb Tiago 1Pe 2Pe 1João 2João 3João Judas Apoc"
            ],
            "nl": [
                "Gen Ex Lev Num Deut Joz Re Ruth 1Sam 2Sam 1Kon 2Kon 1Kron 2Kron Ezra Neh Est Job Ps Spr Pred Hoogl Jes Jer Klaagl Ez Dan Hos Joël Am Ob Jona Mi Nah Hab Sef Hag Zach Mal Mat Marc Luc Joh Hand Rom 1Kor 2Kor Gal Ef Fil Kol 1Tess 2Tess 1Tim 2Tim Tit Filem Heb Jak 1Petr 2Petr 1Joh 2Joh 3Joh Jud Op",
                "Gn Ex Lv Nm Dt Joz Richt Rt 1Sa 2Sa 1Kon 2Kon 1Kr 2Kr Ezr Neh Esth Job Ps Spr Pr Hgl Jes Jr Klg Ezech Dn Hos Jl Amos Obad Jona Micha Na Hab Zef Hag Zach Mal Mt Mk Lk Joh Hnd Rm 1Korinthe 2Korinthe Gal Efez Filip Kol 1Thess 2Thess 1Tim 2Tim Tit Flm Hebr Jak 1Pt 2Pt 1Joh 2Joh 3Joh Judas Openb"
            ],
            "pl": [
                "Rdz Wj Kpł Lb Pwt Joz Sdz Rt 1Sm 2Sm 1Krl 2Krl 1Krn 2Krn Ezd Ne Est Hi Ps Prz Koh Pnp Iz Jr Lm Ez Dn Oz Jl Am Ab Jon Mi Na Ha So Ag Za Ml Mt Mk Łk J Dz Rz 1Kor 2Kor Ga Ef Flp Kol 1Tes 2Tes 1Tm 2Tm Tt Flm Hbr Jk 1P 2P 1J 2J 3J Jud Ap",
                "1Mojż 2Mojż 3Mojż 4Mojż 5Mojż Joz Sędz Rut 1Sam 2Sam 1Król 2Król 1Kron 2Kron Ezdr Neh Estera Job Psalm Przyp Kazn Pieśń Izaj Jer Treny Ezech Dan Oz Joel Amos Abd Jonasz Mich Nah Hab Sof Agg Zach Mal Mat Marek Łuk Jan Dzieje Rzym 1Kor 2Kor Gal Efez Filip Kol 1Tes 2Tes 1Tym 2Tym Tyt Filem Hebr Jak 1Piotr 2Piotr 1Jan 2Jan 3Jan Juda Obj"
            ],
        ]
        inEveryLanguage { language in
            let rows = common[language] ?? []
            XCTAssertEqual(rows.count, 2, language)
            for row in rows {
                let forms = row.split(separator: " ").map(String.init)
                XCTAssertEqual(forms.count, 66, language)
                for (form, book) in zip(forms, Bible.books) {
                    XCTAssertEqual(RefParser.books(for: form).map(\.code), [book.code], "\(language) \(form)")
                }
            }
        }
    }

    /// Dieselbe Kurzform, je Sprache ein anderes Buch.
    func testSameShortFormMeansAnotherBook() {
        let expected: [(String, String, String, Int)] = [
            ("de", "Ez 3,1", "EZK", 3), ("de", "Klgl 3,22", "LAM", 3), ("de", "Dtn 6,4", "DEU", 6), ("de", "Phlm 1", "PHM", 1),
            ("de", "Jn 2,1", "JHN", 2), ("de", "II Sam 3", "2SA", 3), ("de", "1. Kön 3,5", "1KI", 3), ("de", "Genesis 1,1", "GEN", 1),
            ("fr", "Mc 4,3", "MRK", 4), ("fr", "Jn 2,1", "JHN", 2), ("fr", "Ésaïe 40", "ISA", 40), ("fr", "Es 40", "ISA", 40),
            ("es", "Lc 15:1", "LUK", 15), ("es", "Jc 4", "JDG", 4), ("fr", "Jc 4", "JAS", 4),
            ("it", "Mc 4,3", "MRK", 4), ("it", "Gn 40", "GEN", 40), ("it", "Ab 2", "HAB", 2), ("fr", "Ab 1", "OBA", 1),
            ("pt", "Jn 2:1", "JON", 2), ("pt", "Jd 1:3", "JUD", 1), ("pt", "Jo 3:16", "JHN", 3), ("pt", "Jó 3:16", "JOB", 3),
            ("pt", "Sl 23:1", "PSA", 23), ("pl", "J 3,16", "JHN", 3), ("pl", "Łk 15,1", "LUK", 15), ("pl", "Lk 15,1", "LUK", 15),
            ("nl", "Re 4", "JDG", 4), ("en", "Re 4", "REV", 4), ("en", "1 K 3", "1KI", 3),
        ]
        let d = UserDefaults.standard
        let before = d.string(forKey: AppLang.key)
        defer { d.set(before, forKey: AppLang.key) }
        for (language, typed, book, chapter) in expected {
            d.set(language, forKey: AppLang.key)
            let hits = RefParser.options(typed, translation: .standard).map(\.chapter)
            XCTAssertEqual(hits, [ChapterRef(book: book, chapter: chapter)], "\(language) \(typed)")
        }
    }

    /// Predigttexte sind meist Bereiche: Es geht zum ersten Vers, gleich wie der Bereich geschrieben ist.
    func testVerseRangesOpenTheFirstVerse() {
        inEveryLanguage { language in
            let john = VerseRef(book: "JHN", chapter: 3, verse: 16)
            let name = Bible.book("JHN")?.name ?? ""
            let tails = ["-18", "–18", " - 18", "—18", "f", "ff", " f.", ".18", "-18.20", "a", "-17a", ", 19", "–17, 19", "–4,2", "s", "ss", "."]
            for typed in tails.flatMap({ ["\(name) 3,16\($0)", "\(name) 3:16\($0)", "\(name) 3.16\($0)"] }) {
                let hit = RefParser.existing(typed, translation: .standard)
                XCTAssertEqual(hit?.chapter, ChapterRef(book: "JHN", chapter: 3), "\(language) \(typed)")
                XCTAssertEqual(hit?.verse, 16, "\(language) \(typed)")
            }
            // Was die App beim Kopieren mehrerer Verse selbst schreibt.
            let printed = Numbering.label([john, VerseRef(book: "JHN", chapter: 3, verse: 17), VerseRef(book: "JHN", chapter: 3, verse: 19)], in: .standard)
            XCTAssertEqual(RefParser.existing(printed, translation: .standard)?.verse, 16, "\(language) \(printed)")
            for (book, rest, verse) in [("MAT", "5,3-12", 3), ("1CO", "13,4-7", 4), ("PSA", "119,105f", 105)] {
                let typed = "\(Bible.book(book)?.shortName ?? "") \(rest)"
                XCTAssertEqual(RefParser.existing(typed, translation: .standard)?.chapter.book, book, "\(language) \(typed)")
                XCTAssertEqual(RefParser.existing(typed, translation: .standard)?.verse, verse, "\(language) \(typed)")
            }
            XCTAssertEqual(RefParser.existing("\(name) 3-4", translation: .standard)?.chapter, ChapterRef(book: "JHN", chapter: 3), language)
            XCTAssertNil(RefParser.existing("\(name) 3,99-100", translation: .standard), language)
            XCTAssertNil(RefParser.existing("\(name) 3,16 xyz", translation: .standard), language)
        }
    }

    /// Bücher mit nur einem Kapitel: Die Zahl ist der Vers.
    func testSingleChapterBooks() {
        inEveryLanguage { language in
            for (book, verse) in [("OBA", 3), ("PHM", 6), ("2JN", 9), ("3JN", 4), ("JUD", 5)] {
                let info = Bible.book(book)
                for name in [info?.name ?? "", info?.shortName ?? ""] {
                    for typed in ["\(name) \(verse)", "\(name) 1,\(verse)", "\(name) \(verse)-\(verse + 1)", "\(name) \(verse)f"] {
                        let hit = RefParser.existing(typed, translation: .standard)
                        XCTAssertEqual(hit?.chapter, ChapterRef(book: book, chapter: 1), "\(language) \(typed)")
                        XCTAssertEqual(hit?.verse, verse, "\(language) \(typed)")
                    }
                }
                XCTAssertNil(RefParser.existing("\(info?.name ?? "") 1", translation: .standard)?.verse, language)
                XCTAssertNil(RefParser.existing("\(info?.name ?? "") 99", translation: .standard), language)
            }
        }
    }

    /// „Diese Stelle gibt es nicht“ nur, wenn das Buch erkannt ist; sonst „nicht verstanden“.
    func testFailureTellsMissingFromUnclear() {
        inEveryLanguage { language in
            let name = Bible.book("JHN")?.name ?? ""
            for typed in ["\(name) 3,99", "\(name) 3,99-100", "\(name) 22"] {
                XCTAssertTrue(RefParser.options(typed, translation: .standard).isEmpty, "\(language) \(typed)")
                XCTAssertEqual(RefParser.failure(typed), .missing, "\(language) \(typed)")
            }
            for typed in ["xyzxyz 1", "\(name) 3,16 xyz", "xyzxyz", "", "17"] {
                XCTAssertTrue(RefParser.options(typed, translation: .standard).isEmpty, "\(language) \(typed)")
                XCTAssertEqual(RefParser.failure(typed), .unclear, "\(language) \(typed)")
            }
        }
    }

    /// Kennt nur eine andere Sprache das Kürzel, fragt die App nach; ganze deutsche und englische Namen bleiben eindeutig.
    func testForeignShortFormsAreAskedNotOpened() {
        let d = UserDefaults.standard
        let before = d.string(forKey: AppLang.key)
        defer { d.set(before, forKey: AppLang.key) }
        for (language, typed, book) in [("es", "Hc 2", "ACT"), ("nl", "Js 40", "ISA"), ("fr", "John 3:16", "JHN"), ("pl", "Genesis 1", "GEN")] {
            d.set(language, forKey: AppLang.key)
            XCTAssertEqual(RefParser.existing(typed, translation: .standard)?.chapter.book, book, "\(language) \(typed)")
        }
        for (language, typed, book) in [("fr", "Sg 3", "SNG"), ("fr", "1 M 2", "GEN"), ("de", "Jn 2,1", "JHN")] {
            d.set(language, forKey: AppLang.key)
            XCTAssertNil(RefParser.existing(typed, translation: .standard), "\(language) \(typed)")
            XCTAssertEqual(RefParser.options(typed, translation: .standard).map(\.chapter.book), [book], "\(language) \(typed)")
        }
    }

    /// Lange Namen, Ordnungszahlen und Umlaute ohne Umlaut-Tasten.
    func testLongNamesOrdinalsAndUmlauts() {
        let expected: [(String, String, String)] = [
            ("nl", "1 Korinthiërs 13", "1CO"), ("nl", "2 Korinthiers 5", "2CO"), ("nl", "Eerste Samuel 3", "1SA"),
            ("nl", "Handelingen der Apostelen 2", "ACT"), ("en", "1st Corinthians 13", "1CO"), ("en", "First Samuel 3", "1SA"),
            ("en", "2nd Kings 4", "2KI"), ("en", "Third John 4", "3JN"), ("en", "Acts of the Apostles 2", "ACT"),
            ("fr", "1ère Corinthiens 13", "1CO"), ("fr", "2e Samuel 7", "2SA"), ("fr", "Actes des Apôtres 2", "ACT"),
            ("es", "Hechos de los Apóstoles 2", "ACT"), ("es", "Primera Corintios 13", "1CO"), ("it", "Atti degli Apostoli 2", "ACT"),
            ("it", "Prima Corinzi 13", "1CO"), ("pt", "Atos dos Apóstolos 2", "ACT"), ("pt", "Cânticos 2", "SNG"), ("pt", "1ª Coríntios 13", "1CO"),
            ("de", "Sprueche 3", "PRO"), ("de", "Roemer 8", "ROM"), ("de", "1. Koenige 3", "1KI"), ("de", "1 Koen 3", "1KI"),
            ("de", "Hebraeer 11", "HEB"), ("de", "Erster Johannes 4", "1JN"), ("pl", "Pierwszy Koryntian 13", "1CO"),
        ]
        let d = UserDefaults.standard
        let before = d.string(forKey: AppLang.key)
        defer { d.set(before, forKey: AppLang.key) }
        for (language, typed, book) in expected {
            d.set(language, forKey: AppLang.key)
            XCTAssertEqual(RefParser.existing(typed, translation: .standard)?.chapter.book, book, "\(language) \(typed)")
        }
    }

    /// Wirklich mehrdeutig: Die App rät nicht, sondern bietet jede Stelle an, die es gibt.
    func testAmbiguousFormsOfferEveryBook() {
        let expected: [(String, String, [String])] = [
            ("it", "Gn 2", ["JON", "GEN"]), ("it", "Gio 1", ["JOS", "JOB", "JOL", "JON", "JHN"]), ("fr", "Je 3", ["JER", "JHN"]),
            ("de", "Jo 3", ["JOS", "JOB", "JOL", "JON", "JHN"]), ("de", "Jo 40", ["JOB"]), ("nl", "1 Ko 3", ["1KI", "1CO"]), ("en", "Jud 1", ["JDG", "JUD"]),
            ("en", "Ez 3", ["EZR", "EZK"]), ("en", "Mc 4", ["MIC", "MRK"]), ("de", "Ho 3", ["SNG", "HOS"]),
        ]
        let d = UserDefaults.standard
        let before = d.string(forKey: AppLang.key)
        defer { d.set(before, forKey: AppLang.key) }
        for (language, typed, books) in expected {
            d.set(language, forKey: AppLang.key)
            let hits = RefParser.options(typed, translation: .standard)
            XCTAssertEqual(hits.map(\.chapter.book), books, "\(language) \(typed)")
            XCTAssertEqual(RefParser.existing(typed, translation: .standard) == nil, books.count > 1, "\(language) \(typed)")
        }
    }
}

/// Wirkung auf dem Speicher: Datei anlegen, schließen, neu öffnen.
@MainActor
final class StorageTests: XCTestCase {
    private var folder = URL(fileURLWithPath: NSTemporaryDirectory())

    override func setUp() async throws {
        folder = FileManager.default.temporaryDirectory.appendingPathComponent(UUID().uuidString)
        try FileManager.default.createDirectory(at: folder, withIntermediateDirectories: true)
    }

    override func tearDown() async throws { try? FileManager.default.removeItem(at: folder) }

    private var containers: [ModelContainer] = []

    /// Jeder Aufruf öffnet die Datei neu, wie nach einem Neustart der App (gelesen wird nur, was wirklich gespeichert ist).
    private func open() throws -> ModelContext {
        let config = ModelConfiguration(url: folder.appendingPathComponent("test.store"))
        let container = try ModelContainer(for: VerseMark.self, Prayer.self, PlanEnrollment.self, ReadingDay.self, ReadChapter.self,
                                           configurations: config)
        containers.append(container)
        let context = ModelContext(container)
        context.autosaveEnabled = false
        return context
    }

    func testEverythingSurvivesRestart() throws {
        let start = Calendar.current.startOfDay(for: Date(timeIntervalSince1970: 1_797_000_000))
        do {
            let c = try open()
            let mark = VerseMark(ref: VerseRef(book: "JHN", chapter: 3, verse: 16))
            mark.colorIndex = 2
            mark.note = "Merken"
            mark.bookmarked = true
            c.insert(mark)
            c.insert(Prayer(text: "Für Mama"))
            let plan = PlanEnrollment(planID: "psalmen30", startDate: start)
            c.insert(plan)
            for chapter in try XCTUnwrap(plan.plan?.days.first?.chapters) { plan.markPart(day: 0, chapter) }
            _ = plan.markPart(day: 1, ChapterRef(book: "PSA", chapter: 6))
            ReadingLog.read([ChapterRef(book: "JUD", chapter: 1)], in: c, now: start)
        }
        let c = try open()
        let mark = try XCTUnwrap(try c.fetch(FetchDescriptor<VerseMark>()).first)
        XCTAssertEqual(mark.ref, VerseRef(book: "JHN", chapter: 3, verse: 16))
        XCTAssertEqual(mark.colorIndex, 2)
        XCTAssertEqual(mark.note, "Merken")
        XCTAssertTrue(mark.bookmarked)
        XCTAssertEqual(try c.fetch(FetchDescriptor<Prayer>()).first?.text, "Für Mama")
        let plan = try XCTUnwrap(try c.fetch(FetchDescriptor<PlanEnrollment>()).first)
        XCTAssertEqual(plan.completedDays, [0])
        XCTAssertTrue(plan.isPartDone(day: 1, ChapterRef(book: "PSA", chapter: 6)))
        XCTAssertFalse(plan.isPartDone(day: 1, ChapterRef(book: "PSA", chapter: 7)))
        XCTAssertEqual(plan.progress.currentDay, 1)
        let read = ReadingLog.allRead(chapters: try c.fetch(FetchDescriptor<ReadChapter>()), enrollments: [plan])
        XCTAssertEqual(read, Set(((1...6).map { ChapterRef(book: "PSA", chapter: $0) }) + [ChapterRef(book: "JUD", chapter: 1)]))
    }

    /// Reisen über Zeitzonen reißen die Serie nicht: gezählt werden Kalendertage, nicht Zeitpunkte.
    func testStreakAcrossTimeZones() throws {
        let berlin = try XCTUnwrap(TimeZone(identifier: "Europe/Berlin"))
        let newYork = try XCTUnwrap(TimeZone(identifier: "America/New_York"))
        func date(_ day: Int, _ hour: Int, _ zone: TimeZone) throws -> Date {
            var cal = Calendar(identifier: .gregorian)
            cal.timeZone = zone
            return try XCTUnwrap(cal.date(from: DateComponents(year: 2026, month: 12, day: day, hour: hour)))
        }
        for (home, away) in [(berlin, newYork), (newYork, berlin)] {
            let c = try open()
            for old in try c.fetch(FetchDescriptor<ReadingDay>()) { c.delete(old) }
            try c.save()
            for day in 17...21 { ReadingDay.markToday(in: c, now: try date(day, 8, home), zone: home) }
            let morning = try date(22, 7, away)
            XCTAssertEqual(ReadingStats.streak(try c.fetch(FetchDescriptor<ReadingDay>()), now: morning, zone: away), 5, away.identifier)
            ReadingDay.markToday(in: c, now: morning, zone: away)
            ReadingDay.markToday(in: c, now: try date(22, 23, away), zone: away)
            let days = try c.fetch(FetchDescriptor<ReadingDay>())
            XCTAssertEqual(days.count, 6, away.identifier)
            XCTAssertEqual(ReadingStats.streak(days, now: morning, zone: away), 6, away.identifier)
        }
        // Einträge der alten Fassung (Mitternacht als Zeitpunkt) treffen auch von unterwegs den gemeinten Tag.
        XCTAssertEqual(DayKey.fromMidnight(try date(21, 0, berlin), zone: newYork), "2026-12-21")
        XCTAssertEqual(DayKey.fromMidnight(try date(21, 0, newYork), zone: berlin), "2026-12-21")
    }

    /// Erster Start nach dem Update: alte Lesetage bekommen ihren Kalendertag, alte Markierungen ihren heutigen Vers,
    /// zusammenfallende Einträge verlieren nichts, und es passiert genau einmal.
    func testUpgradeKeepsEverything() throws {
        let suite = "upgrade.\(UUID().uuidString)"
        let d = try XCTUnwrap(UserDefaults(suiteName: suite))
        defer { d.removePersistentDomain(forName: suite) }
        func ref(_ v: Int) -> VerseRef { VerseRef(book: "PSA", chapter: 51, verse: v) }
        var dates = ""
        do {
            let c = try open()
            let clean = VerseMark(ref: ref(12)); clean.colorIndex = 1; clean.note = "Reines Herz"
            // Alte Zählung: 51,1 und 51,2 waren die Überschrift, 51,3 der heutige Vers 1.
            let title = VerseMark(ref: ref(1)); title.note = "Überschrift"; title.changedAt = Date(timeIntervalSince1970: 1)
            let first = VerseMark(ref: ref(3)); first.note = "Gnade"; first.colorIndex = 3; first.bookmarked = true
            [clean, title, first].forEach { c.insert($0) }
            let old = ReadingDay(day: Calendar.current.startOfDay(for: Date(timeIntervalSince1970: 1_797_000_000)))
            old.key = ""
            c.insert(old)
            try c.save()
            dates = try c.fetch(FetchDescriptor<VerseMark>()).map { "\($0.ref.verse): \($0.changedAt.timeIntervalSince1970)" }.joined(separator: ", ")
            Upgrade.run(in: c, defaults: d, translation: .segond1910)
        }
        let c = try open()
        let marks = try c.fetch(FetchDescriptor<VerseMark>()).sorted { $0.ref < $1.ref }
        XCTAssertEqual(marks.map(\.ref), [ref(1), ref(10)])
        XCTAssertEqual(marks.first?.note, "Überschrift\nGnade", "Zeitpunkte vor der Umrechnung: \(dates)")
        XCTAssertEqual(marks.first?.colorIndex, 3)
        XCTAssertEqual(marks.first?.bookmarked, true)
        XCTAssertEqual(marks.last?.note, "Reines Herz")
        let bible = try XCTUnwrap(Bible.text(.segond1910))
        for m in marks { XCTAssertFalse((bible.text(m.ref) ?? "").isEmpty, "\(m.ref)") }
        XCTAssertEqual(try c.fetch(FetchDescriptor<ReadingDay>()).first?.key,
                       DayKey.string(Date(timeIntervalSince1970: 1_797_000_000)))
        Upgrade.run(in: c, defaults: d, translation: .segond1910)
        XCTAssertEqual(try c.fetch(FetchDescriptor<VerseMark>()).map(\.ref).sorted(), [ref(1), ref(10)], "nur einmal umrechnen")
    }

    /// Die Zeitpunkte einer Markierung überleben Speichern und Neustart. Auf dem GitHub-Mac kam statt der letzten Änderung der
    /// 1.1.2001 zurück, solange das Feld `updated` hieß.
    func testMarkKeepsItsDates() throws {
        let made = Date(timeIntervalSince1970: 1_797_000_000), changed = Date(timeIntervalSince1970: 1_797_600_000)
        let place = VerseRef(book: "JHN", chapter: 3, verse: 16)
        do {
            let c = try open()
            let mark = VerseMark(ref: place)
            mark.created = made
            mark.changedAt = changed
            c.insert(mark)
            try c.save()
            XCTAssertEqual(mark.changedAt, changed, "nach dem Speichern")
        }
        let c = try open()
        let mark = try XCTUnwrap(try c.fetch(FetchDescriptor<VerseMark>()).first)
        XCTAssertEqual(mark.created, made)
        XCTAssertEqual(mark.changedAt, changed)
        let later = changed.addingTimeInterval(60)
        mark.changedAt = later
        try c.save()
        XCTAssertEqual(try open().fetch(FetchDescriptor<VerseMark>()).first?.changedAt, later)
    }

    /// Kein gespeichertes Feld heißt wie eine Eigenschaft, die der Speicher von Apple selbst hat: Dort käme deren Wert zurück.
    func testNoStoredFieldHidesBehindCoreData() {
        let taken: Set<String> = ["updated", "inserted", "deleted", "fault", "hasChanges", "hasPersistentChangedValues", "objectID",
                                  "managedObjectContext", "entity", "faultingState", "description", "hash"]
        let schema = Schema([VerseMark.self, Prayer.self, PlanEnrollment.self, ReadingDay.self, ReadChapter.self])
        XCTAssertEqual(schema.entities.count, 5)
        for entity in schema.entities {
            let names = Set(entity.attributes.map(\.name))
            XCTAssertFalse(names.isEmpty, entity.name)
            XCTAssertEqual(names.intersection(taken), [], entity.name)
        }
    }

    /// Zwei Notizen fallen auf einen Vers: Die Reihenfolge hängt nicht davon ab, wie der Speicher sie liefert. Älteres zuerst, bei
    /// gleichem Zeitpunkt die frühere Stelle.
    func testUpgradeJoinsNotesInFixedOrder() throws {
        let early = Date(timeIntervalSince1970: 1_000), late = Date(timeIntervalSince1970: 2_000)
        let cases: [(title: Date, first: Date, note: String)] = [
            (early, early, "Überschrift\nGnade"), (early, late, "Überschrift\nGnade"), (late, early, "Gnade\nÜberschrift"),
        ]
        let c = try open()
        for (dates, reversed) in cases.flatMap({ [($0, false), ($0, true)] }) {
            for old in try c.fetch(FetchDescriptor<VerseMark>()) { c.delete(old) }
            try c.save()
            let title = VerseMark(ref: VerseRef(book: "PSA", chapter: 51, verse: 1)), first = VerseMark(ref: VerseRef(book: "PSA", chapter: 51, verse: 3))
            // Erst einfügen, dann setzen: So steht der Zeitpunkt sicher im Speicher.
            for mark in reversed ? [first, title] : [title, first] {
                c.insert(mark)
                try c.save()
            }
            title.note = "Überschrift"
            title.changedAt = dates.title
            first.note = "Gnade"
            first.changedAt = dates.first
            try c.save()
            try Upgrade.renumberMarks(in: c, translation: .segond1910)
            try c.save()
            let marks = try c.fetch(FetchDescriptor<VerseMark>())
            XCTAssertEqual(marks.map(\.note), [dates.note], "\(dates) umgekehrt eingefügt: \(reversed)")
            XCTAssertEqual(marks.first?.changedAt, max(dates.title, dates.first))
        }
    }

    /// Neu installiert oder alles gelöscht: Danach gesetzte Markierungen werden beim nächsten Start nicht verschoben.
    func testNoUpgradeForNewMarks() throws {
        for deleteFirst in [false, true] {
            let suite = "upgrade.\(UUID().uuidString)"
            let d = try XCTUnwrap(UserDefaults(suiteName: suite))
            defer { d.removePersistentDomain(forName: suite) }
            let c = try open()
            if deleteFirst { AppReset.deleteEverything(in: c, defaults: d) } else { Upgrade.run(in: c, defaults: d, translation: .segond1910) }
            let place = VerseRef(book: "PSA", chapter: 51, verse: 12)
            c.insert(VerseMark(ref: place))
            try c.save()
            Upgrade.run(in: c, defaults: d, translation: .segond1910)
            XCTAssertEqual(try c.fetch(FetchDescriptor<VerseMark>()).map(\.ref), [place])
        }
    }

    /// Letzten Tag versehentlich abgehakt: Der fertige Plan bleibt sichtbar, der Tag lässt sich zurücknehmen und der Plan läuft
    /// mit allen Haken weiter. Beginnt man von vorn, zeigt die App den neuen Durchgang.
    func testFinishedPlanStaysReachable() throws {
        let c = try open()
        let plan = PlanEnrollment(planID: "anfang5")
        c.insert(plan)
        for d in 0..<5 { plan.complete(day: d) }
        XCTAssertNotNil(plan.finishedAt)
        let shown = try XCTUnwrap(PlanEnrollment.shown("anfang5", in: [plan]))
        XCTAssertTrue(shown === plan)
        shown.reopen(day: 4)
        XCTAssertNil(plan.finishedAt)
        XCTAssertEqual(plan.completedDays.sorted(), [0, 1, 2, 3])
        XCTAssertEqual(plan.progress.currentDay, 4)
        plan.complete(day: 4)
        let again = PlanEnrollment(planID: "anfang5")
        c.insert(again)
        XCTAssertTrue(PlanEnrollment.shown("anfang5", in: [plan, again]) === again)
        XCTAssertNil(PlanEnrollment.shown("trost7", in: [plan, again]))
    }

    /// Ein Plan mit Beginn am 10. Januar ist schon im Dezember fertig gelesen und läuft neu: „Tag geschafft“ gehört zum neuen Durchgang,
    /// obwohl der fertige den späteren Starttag hat.
    func testDayDoneBelongsToTheRunningPlan() throws {
        let c = try open()
        let now = CoreClock.now
        let later = try XCTUnwrap(Calendar.current.date(byAdding: .day, value: 11, to: now))
        let early = PlanEnrollment(planID: "anfang5", startDate: later)
        c.insert(early)
        for d in 0..<5 { early.complete(day: d) }
        let again = PlanEnrollment(planID: "anfang5", startDate: now)
        c.insert(again)
        again.complete(day: 0)
        let shown = try XCTUnwrap(PlanEnrollment.shown("anfang5", in: [early, again]))
        XCTAssertTrue(shown === again)
        XCTAssertFalse(shown.progress.isFinished, "Tag geschafft, nicht Plan geschafft")
        XCTAssertTrue(shown.progress.isNextTomorrow(now: now))
        // Auch der zweite Durchgang ist fertig: Dann stimmt „Plan geschafft“.
        for d in 1..<5 { again.complete(day: d) }
        XCTAssertEqual(PlanEnrollment.shown("anfang5", in: [early, again])?.progress.isFinished, true)
    }

    /// Voller Speicher: Nichts sieht gesichert aus, das es nicht ist, und die App sagt es.
    func testFailedSavingIsSaidAndUndone() throws {
        struct Full: Error {}
        let notice = SaveNotice.shared
        notice.isShown = false
        defer { notice.isShown = false }
        let c = try open()
        let plan = PlanEnrollment(planID: "anfang5")
        c.insert(plan)
        XCTAssertTrue(c.keep())
        XCTAssertFalse(notice.isShown)

        c.insert(Prayer(text: "Für Mama"))
        plan.complete(day: 0)
        XCTAssertFalse(c.keep(tells: false) { _ in throw Full() })
        XCTAssertFalse(notice.isShown, "Blätter sagen es selbst")
        XCTAssertEqual(try c.fetchCount(FetchDescriptor<Prayer>()), 0)
        XCTAssertEqual(try c.fetch(FetchDescriptor<PlanEnrollment>()).map(\.completedDays), [[]], "Der Haken ist wieder weg")

        c.insert(Prayer(text: "Für Mama"))
        XCTAssertFalse(c.keep { _ in throw Full() })
        XCTAssertTrue(notice.isShown)
        XCTAssertTrue(c.keep(), "Danach geht Sichern wieder")
        XCTAssertEqual(try open().fetchCount(FetchDescriptor<Prayer>()), 0)
    }

    /// Lesen ohne Plan zählt als Lesetag; die Serie läuft über Tage und Neustart weiter und reißt nach einem Tag Pause.
    func testStreakAcrossDays() throws {
        let cal = Calendar.current
        let monday = cal.startOfDay(for: Date(timeIntervalSince1970: 1_797_000_000))
        func evening(_ n: Int) -> Date { cal.date(byAdding: DateComponents(day: n, hour: 23, minute: 50), to: monday) ?? monday }
        for n in 0..<3 {
            let c = try open()
            ReadingLog.read([ChapterRef(book: "MRK", chapter: n + 1)], in: c, now: evening(n))
            ReadingLog.read([ChapterRef(book: "MRK", chapter: n + 1)], in: c, now: evening(n))
        }
        let days = try open().fetch(FetchDescriptor<ReadingDay>())
        XCTAssertEqual(days.count, 3, "ein Eintrag je Tag")
        XCTAssertEqual(ReadingStats.streak(days, now: evening(2)), 3)
        XCTAssertEqual(ReadingStats.streak(days, now: evening(3)), 3, "heute noch nicht gelesen: Serie steht noch")
        XCTAssertEqual(ReadingStats.streak(days, now: evening(4)), 0, "ein ganzer Tag Pause")
    }

    /// Falsch abgehakter Tag lässt sich zurücknehmen, auch wenn der Plan damit schon fertig war.
    func testReopenDay() throws {
        let c = try open()
        let plan = PlanEnrollment(planID: "anfang5")
        c.insert(plan)
        for d in 0..<5 { plan.complete(day: d) }
        XCTAssertNotNil(plan.finishedAt)
        plan.reopen(day: 3)
        XCTAssertNil(plan.finishedAt)
        XCTAssertEqual(plan.progress.currentDay, 3)
        XCTAssertFalse(plan.isPartDone(day: 3, ChapterRef(book: "PSA", chapter: 23)))
    }

    /// Haken zurück löscht nur, was dieser Haken eingetragen hat: Frei Gelesenes bleibt gelesen, mit seinem alten Datum.
    func testUntickKeepsWhatWasReadFreely() throws {
        let c = try open()
        let plan = PlanEnrollment(planID: "psalmen30")
        c.insert(plan)
        func psalm(_ n: Int) -> ChapterRef { ChapterRef(book: "PSA", chapter: n) }
        func stored() throws -> [Int: Date] {
            Dictionary(try c.fetch(FetchDescriptor<ReadChapter>()).map { ($0.chapter, $0.readAt) }, uniquingKeysWith: { a, _ in a })
        }
        let monday = Date(timeIntervalSince1970: 1_797_000_000)
        let tuesday = monday.addingTimeInterval(86_400), friday = monday.addingTimeInterval(4 * 86_400)
        // Psalm 1 frei gelesen, danach 1 bis 3 abgehakt, Psalm 3 später noch einmal frei gelesen.
        ReadingLog.read([psalm(1)], in: c, now: monday)
        for n in 1...3 {
            plan.togglePart(day: 0, psalm(n))
            ReadingLog.read([psalm(n)], ticked: true, in: c, now: tuesday)
        }
        ReadingLog.read([psalm(3)], in: c, now: friday)
        for n in 1...3 { plan.togglePart(day: 0, psalm(n)) }
        ReadingLog.untick([psalm(1), psalm(2), psalm(3)], in: c)
        XCTAssertEqual(try stored(), [1: monday, 3: friday])
        XCTAssertTrue(plan.doneParts.isEmpty)
    }

    /// Dasselbe Kapitel in zwei Plänen: Ein zurückgenommener Haken nimmt dem anderen nichts weg. Ein beendeter Plan lässt Gelesenes stehen,
    /// auch wenn man den Plan neu beginnt, abhakt und den Haken zurücknimmt.
    func testUntickRespectsOtherPlansAndStoppedPlans() throws {
        let c = try open()
        let psalm = ChapterRef(book: "PSA", chapter: 23)
        func tick(_ id: String) throws -> (PlanEnrollment, Int) {
            let plan = PlanEnrollment(planID: id)
            c.insert(plan)
            let day = try XCTUnwrap(plan.plan?.days.first { $0.chapters.contains(psalm) }).index
            plan.markPart(day: day, psalm)
            ReadingLog.read([psalm], ticked: true, in: c)
            return (plan, day)
        }
        func isRead() throws -> Bool { try c.fetch(FetchDescriptor<ReadChapter>()).contains { $0.ref == psalm } }
        let (first, firstDay) = try tick("anfang5")
        let (second, _) = try tick("psalmen30")
        first.togglePart(day: firstDay, psalm)
        ReadingLog.untick([psalm], in: c)
        XCTAssertTrue(try isRead(), "im zweiten Plan noch abgehakt")
        ReadingLog.stop(second, in: c)
        XCTAssertEqual(try c.fetch(FetchDescriptor<PlanEnrollment>()).map(\.planID), ["anfang5"])
        let (again, day) = try tick("psalmen30")
        again.togglePart(day: day, psalm)
        ReadingLog.untick([psalm], in: c)
        XCTAssertTrue(try isRead(), "im beendeten Durchgang gelesen")
    }

    /// Nochmals gelesen: „zuletzt gelesen“ zieht nach.
    func testReadingAgainRenewsDate() throws {
        let c = try open()
        let monday = Date(timeIntervalSince1970: 1_797_000_000), friday = monday.addingTimeInterval(4 * 86_400)
        ReadingLog.read([ChapterRef(book: "MRK", chapter: 1)], in: c, now: monday)
        ReadingLog.read([ChapterRef(book: "LUK", chapter: 1)], in: c, now: monday.addingTimeInterval(86_400))
        ReadingLog.read([ChapterRef(book: "MRK", chapter: 1)], in: c, now: friday)
        let chapters = try c.fetch(FetchDescriptor<ReadChapter>())
        XCTAssertEqual(chapters.count, 2)
        let dates = ReadingLog.lastRead(chapters: chapters, enrollments: [])
        XCTAssertEqual(dates["MRK"], friday)
        XCTAssertEqual(Shelf.recent(dates, read: Set(chapters.map(\.ref))).map(\.code), ["MRK", "LUK"])
    }

    /// Ein halb gelesener Tag geht beim ersten offenen Kapitel weiter, ein fertiger beginnt vorn.
    func testDayOpensAtFirstOpenChapter() throws {
        let c = try open()
        let enrollment = PlanEnrollment(planID: "psalmen30")
        c.insert(enrollment)
        let plan = try XCTUnwrap(enrollment.plan)
        func entry() -> Int? { PlanEnrollment.entry(plan, day: 0, enrollment)?.chapter }
        XCTAssertEqual(entry(), 1)
        for n in [1, 2, 4] { enrollment.markPart(day: 0, ChapterRef(book: "PSA", chapter: n)) }
        XCTAssertEqual(entry(), 3)
        enrollment.complete(day: 0)
        XCTAssertEqual(entry(), 1)
        XCTAssertEqual(PlanEnrollment.entry(plan, day: 1, nil)?.chapter, 6)
        XCTAssertNil(PlanEnrollment.entry(plan, day: 99, enrollment))
    }

    /// Geänderter Text wird erkannt (dann fragt das Kreuz nach), und ein angefangener Entwurf übersteht das Beenden der App.
    func testNoteIsNotLostSilently() throws {
        XCTAssertTrue(NoteEditor.isChanged("Neu", from: nil))
        XCTAssertTrue(NoteEditor.isChanged("", from: "Merken"))
        XCTAssertTrue(NoteEditor.isChanged("Merken!", from: "Merken"))
        XCTAssertFalse(NoteEditor.isChanged("Merken\n", from: "Merken"))
        XCTAssertFalse(NoteEditor.isChanged(" ", from: nil))
        let suite = "bibel.draft.\(UUID().uuidString)"
        let d = try XCTUnwrap(UserDefaults(suiteName: suite))
        defer { d.removePersistentDomain(forName: suite) }
        let one = VerseRef(book: "JHN", chapter: 3, verse: 16), two = VerseRef(book: "JHN", chapter: 3, verse: 17)
        NoteDraft.keep("angefangen", for: one, defaults: d)
        NoteDraft.keep("anders", for: two, defaults: d)
        XCTAssertEqual(NoteDraft.load(one, defaults: d), "angefangen")
        NoteDraft.keep(nil, for: one, defaults: d)
        XCTAssertNil(NoteDraft.load(one, defaults: d))
        XCTAssertEqual(NoteDraft.load(two, defaults: d), "anders")
        AppReset.deleteEverything(in: try open(), defaults: d)
        XCTAssertNil(NoteDraft.load(two, defaults: d))
    }

    /// Beendet iOS die App: Jedes Eingabefeld hat seinen Entwurf, und die App weiß beim nächsten Start, zu welchem Vers sie fragt.
    func testEveryFieldKeepsItsDraft() throws {
        let suite = "bibel.draft.\(UUID().uuidString)"
        let d = try XCTUnwrap(UserDefaults(suiteName: suite))
        defer { d.removePersistentDomain(forName: suite) }
        let ref = VerseRef(book: "JHN", chapter: 3, verse: 16)
        XCTAssertNil(NoteDraft.pending(defaults: d))
        XCTAssertEqual(NoteDraft.text(ref, note: "Gesichert", defaults: d), "Gesichert")
        XCTAssertEqual(NoteDraft.text(ref, note: nil, defaults: d), "")

        // „Tag geschafft“: Der Gedanke kommt zur Notiz dazu und ersetzt sie nicht.
        NoteDraft.keepThought("Gedanke", for: ref, defaults: d)
        XCTAssertEqual(NoteDraft.pending(defaults: d), ref)
        XCTAssertEqual(NoteDraft.text(ref, note: "Gesichert", defaults: d), "Gesichert\nGedanke")
        XCTAssertEqual(NoteDraft.text(ref, note: nil, defaults: d), "Gedanke")

        // Notiz im Leser: Der angefangene Text gilt, auch neben einem Gedanken.
        NoteDraft.keep("Angefangen", for: ref, defaults: d)
        XCTAssertEqual(NoteDraft.text(ref, note: "Gesichert", defaults: d), "Angefangen\nGedanke")
        NoteDraft.keepThought(" ", for: ref, defaults: d)
        XCTAssertEqual(NoteDraft.text(ref, note: "Gesichert", defaults: d), "Angefangen")
        NoteDraft.keepThought("Gedanke", for: ref, defaults: d)
        NoteDraft.forget(ref, defaults: d)
        XCTAssertNil(NoteDraft.pending(defaults: d))

        // Gebet: eigener Entwurf, fragt nicht nach einer Notiz.
        NoteDraft.keepPrayer("Für Mama", defaults: d)
        XCTAssertEqual(NoteDraft.prayer(defaults: d), "Für Mama")
        XCTAssertNil(NoteDraft.pending(defaults: d))
        NoteDraft.keepPrayer("", defaults: d)
        XCTAssertEqual(NoteDraft.prayer(defaults: d), "")
        XCTAssertNil(d.object(forKey: NoteDraft.key))
    }

    /// Auf Pause liest man selbst weiter: Ende gesehen und 15 Sekunden geöffnet zählt. Solange die Stimme läuft, nicht.
    func testReadingOnWhilePausedCounts() {
        let here = ChapterRef(book: "PSA", chapter: 23), other = ChapterRef(book: "PSA", chapter: 24)
        XCTAssertTrue(ReaderView.isRead(here, endSeen: here, stayedIn: here, audio: .paused))
        XCTAssertTrue(ReaderView.isRead(here, endSeen: here, stayedIn: here, audio: .idle))
        XCTAssertFalse(ReaderView.isRead(here, endSeen: here, stayedIn: here, audio: .playing))
        XCTAssertFalse(ReaderView.isRead(here, endSeen: nil, stayedIn: here, audio: .paused))
        XCTAssertFalse(ReaderView.isRead(here, endSeen: here, stayedIn: other, audio: .paused))
    }

    /// Eine Notiz gehört zu genau einem Vers; bei mehreren gewählten gibt es sie nicht.
    func testNoteNeedsOneVerse() {
        let chapter = ChapterRef(book: "PSA", chapter: 23)
        XCTAssertEqual(ReaderView.noteVerse([4], in: chapter), VerseRef(book: "PSA", chapter: 23, verse: 4))
        XCTAssertNil(ReaderView.noteVerse([4, 5], in: chapter))
        XCTAssertNil(ReaderView.noteVerse([], in: chapter))
    }

    /// Pflichtangaben für Apple: Einstellungen und Datei-Zeitstempel (der Kern liest sie in `ResultCache`).
    func testPrivacyManifestNamesBothReasons() throws {
        let url = try XCTUnwrap(Bundle.main.url(forResource: "PrivacyInfo", withExtension: "xcprivacy"))
        let plist = try XCTUnwrap(try PropertyListSerialization.propertyList(from: Data(contentsOf: url), format: nil) as? [String: Any])
        let entries = try XCTUnwrap(plist["NSPrivacyAccessedAPITypes"] as? [[String: Any]])
        let reasons = Dictionary(uniqueKeysWithValues: entries.compactMap { entry -> (String, [String])? in
            guard let type = entry["NSPrivacyAccessedAPIType"] as? String else { return nil }
            return (type, entry["NSPrivacyAccessedAPITypeReasons"] as? [String] ?? [])
        })
        XCTAssertEqual(reasons, ["NSPrivacyAccessedAPICategoryUserDefaults": ["CA92.1", "1C8F.1"], "NSPrivacyAccessedAPICategoryFileTimestamp": ["C617.1"]])
    }

    /// Die Hilfeseiten nennen die Knöpfe so, wie sie in der App heißen.
    func testHelpPagesNameRealButtons() throws {
        let docs = URL(fileURLWithPath: #filePath).deletingLastPathComponent().deletingLastPathComponent().deletingLastPathComponent()
            .deletingLastPathComponent().appendingPathComponent("docs/bibelglaube")
        let d = UserDefaults.standard
        let before = d.string(forKey: AppLang.key)
        defer { d.set(before, forKey: AppLang.key) }
        for (language, file, old) in [("de", "support.html", ["Aufholen", "Plan verschieben", "Nachlesen", "Ganzer Plan"]),
                                      ("en", "support-en.html", ["Catch up", "Move plan", "Read missed days", "Whole plan"])] {
            d.set(language, forKey: AppLang.key)
            let page = try String(contentsOf: docs.appendingPathComponent(file), encoding: .utf8)
            for key in ["plans.continueToday", "plan.days"] { XCTAssertTrue(page.contains(T(key)), "\(file) \(T(key))") }
            for word in old { XCTAssertFalse(page.contains(word), "\(file) \(word)") }
        }
    }

    /// Am fertigen Tag ein Kapitel zurücknehmen öffnet nur dieses; die übrigen bleiben gelesen.
    func testReopenOnePart() throws {
        let c = try open()
        let plan = PlanEnrollment(planID: "psalmen30")
        c.insert(plan)
        plan.complete(day: 0)
        XCTAssertFalse(plan.togglePart(day: 0, ChapterRef(book: "PSA", chapter: 2)))
        XCTAssertTrue(plan.completedDays.isEmpty)
        XCTAssertFalse(plan.isPartDone(day: 0, ChapterRef(book: "PSA", chapter: 2)))
        for n in [1, 3, 4, 5] { XCTAssertTrue(plan.isPartDone(day: 0, ChapterRef(book: "PSA", chapter: n)), "\(n)") }
        XCTAssertTrue(plan.togglePart(day: 0, ChapterRef(book: "PSA", chapter: 2)))
        XCTAssertEqual(plan.completedDays, [0])
    }

    /// Beispieldaten ersetzen vorhandene, auch beim zweiten Mal, und passen zum Gratis-Umfang.
    func testDemoDataReplaces() throws {
        let suite = "bibel.demo.\(UUID().uuidString)"
        let d = try XCTUnwrap(UserDefaults(suiteName: suite))
        defer { d.removePersistentDomain(forName: suite) }
        let c = try open()
        c.insert(Prayer(text: "alt"))
        DemoData.seed(into: c, defaults: d)
        DemoData.seed(into: c, dayDone: true, defaults: d)
        let plans = try c.fetch(FetchDescriptor<PlanEnrollment>())
        XCTAssertEqual(plans.filter { $0.finishedAt == nil }.count, FreeLimits.activePlans)
        XCTAssertEqual(plans.first { $0.planID == "psalmen30" }?.completedDays, [0, 1, 2, 3, 4])
        XCTAssertEqual(try c.fetchCount(FetchDescriptor<Prayer>()), FreeLimits.prayers)
        XCTAssertEqual(try c.fetchCount(FetchDescriptor<VerseMark>()), 4)
        let read = ReadingLog.allRead(chapters: try c.fetch(FetchDescriptor<ReadChapter>()), enrollments: plans)
        XCTAssertEqual(Shelf.started(read: read), 8)
        XCTAssertEqual(Shelf.finished(read: read), 3)
        XCTAssertEqual(read.count, 67)
        let dates = ReadingLog.lastRead(chapters: try c.fetch(FetchDescriptor<ReadChapter>()), enrollments: plans)
        XCTAssertEqual(Shelf.recent(dates, read: read).map(\.code), ["PSA", "JHN"])
        XCTAssertEqual(d.string(forKey: Prefs.lastBookKey), "PSA")
        let days = try c.fetch(FetchDescriptor<ReadingDay>())
        XCTAssertEqual(ReadingStats.streak(days), 5)
        // Lesetage passen zum Gelesenen: 16 Tage Markus, 11 und 4 Tage frei gelesen, 5 Tage Psalmen.
        XCTAssertEqual(days.count, 36)
        XCTAssertEqual(ReadingStats.best(days), 27)
    }

    /// „Lesetage“: fünf volle Wochen, die laufende zuletzt, lückenlos.
    func testReadingWeeks() throws {
        var cal = Calendar(identifier: .gregorian)
        cal.firstWeekday = 2
        let sunday = try XCTUnwrap(cal.date(from: DateComponents(year: 2026, month: 12, day: 27)))
        let weeks = ReadingStats.weeks(5, until: sunday, calendar: cal)
        XCTAssertEqual(weeks.map(\.count), [7, 7, 7, 7, 7])
        XCTAssertEqual(weeks.last?.last, sunday)
        XCTAssertEqual(weeks.first?.first, cal.date(from: DateComponents(year: 2026, month: 11, day: 23)))
        XCTAssertEqual(ReadingStats.best([]), 0)
    }

    /// Abzeichen: Erreichte zuerst, offene mit ihrem Stand; was einmal erreicht ist, bleibt es.
    func testMilestones() throws {
        let c = try open()
        let plan = PlanEnrollment(planID: "trost7", startDate: .now)
        plan.completedDays = [0, 1]
        c.insert(plan)
        let list = Milestone.make(Achievements.badges, unlocked: ["notes_10"], readingDays: 3, streak: 2, enrollments: [plan], notes: 4)
        XCTAssertEqual(list.map(\.id), ["first_day", "notes_10", "streak_7", "first_plan"])
        XCTAssertEqual(list.map(\.isReached), [true, true, false, false])
        XCTAssertEqual(list[2].done, 2)
        XCTAssertEqual(list[3].done, 2)
        XCTAssertEqual(list[3].goal, 7)
        let new = Milestone.make(Achievements.badges, unlocked: [], readingDays: 0, streak: 0, enrollments: [], notes: 0)
        XCTAssertFalse(new.contains(where: \.isReached))
        XCTAssertNil(new.first?.detail)
    }

    /// „Alle 66 Bücher“: Die Gruppen enthalten jedes Buch genau einmal, in der Reihenfolge der Bibel.
    func testShelfGroups() {
        XCTAssertEqual(Shelf.oldGroups.flatMap(\.books).map(\.code), Bible.oldTestament.map(\.code))
        XCTAssertEqual(Shelf.newGroups.flatMap(\.books).map(\.code), Bible.newTestament.map(\.code))
        XCTAssertEqual(Shelf.oldGroups.map { $0.books.first?.code }, ["GEN", "JOS", "JOB", "ISA"])
        XCTAssertEqual(Shelf.newGroups.map { $0.books.first?.code }, ["MAT", "ROM"])
    }

    /// „Rückgängig“ bringt einen gelöschten Eintrag mit allen Angaben zurück und legt keinen zweiten an.
    func testUndoMark() throws {
        let c = try open()
        let mark = VerseMark(ref: VerseRef(book: "JHN", chapter: 3, verse: 16))
        mark.colorIndex = 2
        mark.note = "Merken"
        c.insert(mark)
        try c.save()
        let copy = MarkCopy(mark)
        mark.note = ""
        MarkCopy.restore([copy], in: c)
        XCTAssertEqual(try c.fetch(FetchDescriptor<VerseMark>()).map(\.note), ["Merken"])
        c.delete(mark)
        try c.save()
        MarkCopy.restore([copy], in: c)
        let back = try c.fetch(FetchDescriptor<VerseMark>())
        XCTAssertEqual(back.map(\.note), ["Merken"])
        XCTAssertEqual(back.first?.colorIndex, 2)
        XCTAssertEqual(back.first?.changedAt, copy.changedAt)
    }

    /// Bezahlseite: Die Dauer steht ungetrennt in einer eigenen Zeile.
    func testPlanColumnName() {
        XCTAssertEqual(PlusText.columnName("Pocieszenie w 7 dni"), "Pocieszenie\nw\u{00A0}7\u{00A0}dni")
        XCTAssertEqual(PlusText.columnName("Das Neue Testament in 90 Tagen"), "Das Neue Testament\nin\u{00A0}90\u{00A0}Tagen")
        XCTAssertEqual(PlusText.columnName("Die Bibel in einem Jahr"), "Die Bibel in einem\u{00A0}Jahr")
    }

    /// Beispieldaten: normal ohne Rückstand (Tag 5), mit `-shotBacklog` sind Tag 5 und 6 offen und heute ist Tag 7.
    func testDemoBacklog() throws {
        let suite = "bibel.backlog.\(UUID().uuidString)"
        let d = try XCTUnwrap(UserDefaults(suiteName: suite))
        defer { d.removePersistentDomain(forName: suite) }
        let c = try open()
        DemoData.seed(into: c, defaults: d)
        let plan = try XCTUnwrap(try c.fetch(FetchDescriptor<PlanEnrollment>()).first { $0.planID == "psalmen30" })
        XCTAssertEqual(plan.progress.scheduledDay(), 4)
        XCTAssertTrue(plan.progress.openDays().isEmpty)
        DemoData.addBacklog(in: c)
        XCTAssertEqual(plan.progress.scheduledDay(), 6)
        XCTAssertEqual(plan.progress.openDays(), [4, 5])
        XCTAssertEqual(plan.progress.currentDay, 4)
    }

    /// Fotos stehen immer auf dem 27. Dezember 2026.
    func testDemoClock() throws {
        let cal = Calendar.current
        let before = try XCTUnwrap(cal.date(from: DateComponents(year: 2026, month: 12, day: 20, hour: 22)))
        let after = try XCTUnwrap(cal.date(from: DateComponents(year: 2027, month: 1, day: 2, hour: 1)))
        XCTAssertEqual(DemoData.offset(from: before), 7)
        XCTAssertEqual(DemoData.offset(from: after), -6)
    }

    /// Das letzte Kapitel allein macht den Tag nicht fertig, wenn frühere noch offen sind.
    func testLastChapterDoesNotFinishDay() throws {
        let c = try open()
        let plan = PlanEnrollment(planID: "psalmen30")
        c.insert(plan)
        XCTAssertFalse(plan.markPart(day: 0, ChapterRef(book: "PSA", chapter: 5)))
        XCTAssertTrue(plan.completedDays.isEmpty)
        for n in 1...3 { XCTAssertFalse(plan.markPart(day: 0, ChapterRef(book: "PSA", chapter: n))) }
        XCTAssertTrue(plan.markPart(day: 0, ChapterRef(book: "PSA", chapter: 4)))
        XCTAssertEqual(plan.completedDays, [0])
    }

    /// Um Mitternacht wechselt der Tag in der offenen App.
    func testDayChange() {
        let nav = AppNav()
        let cal = Calendar.current
        let tomorrow = cal.date(byAdding: .day, value: 1, to: nav.today) ?? nav.today
        let before = DailyVerse.ref(for: nav.today)
        nav.refreshToday(now: tomorrow.addingTimeInterval(60))
        XCTAssertEqual(nav.today, tomorrow)
        XCTAssertNotEqual(DailyVerse.ref(for: nav.today), before)
    }

    /// Ein Plan zählt Kalendertage: In einer anderen Zeitzone ist derselbe Plan-Tag dran, vor und nach dem „Aufholen“.
    func testPlanStartAcrossTimeZones() throws {
        let berlin = try XCTUnwrap(TimeZone(identifier: "Europe/Berlin"))
        let newYork = try XCTUnwrap(TimeZone(identifier: "America/New_York"))
        let plan = PlanEnrollment(planID: "psalmen30")
        plan.startKey = "2026-12-20"
        for zone in [berlin, newYork] {
            var cal = Calendar(identifier: .gregorian)
            cal.timeZone = zone
            let now = try XCTUnwrap(cal.date(from: DateComponents(year: 2026, month: 12, day: 22, hour: 7)))
            let progress = PlanProgress(length: 30, startDate: plan.start(in: zone), completed: [0, 1])
            XCTAssertEqual(progress.scheduledDay(now: now, calendar: cal), 2, zone.identifier)
            XCTAssertEqual(progress.behind(now: now, calendar: cal), 0, zone.identifier)
        }
        let now = CoreClock.now
        plan.complete(day: 0)
        plan.catchUp(now: now)
        XCTAssertEqual(plan.progress.scheduledDay(now: now), 1)
        XCTAssertEqual(plan.progress.behind(now: now), 0)
        XCTAssertEqual(plan.startKey, DayKey.string(plan.startDate))
    }

    /// Pläne der alten Fassung bekommen beim ersten Start ihren Kalendertag.
    func testUpgradeFillsPlanStart() throws {
        let suite = "upgrade.\(UUID().uuidString)"
        let d = try XCTUnwrap(UserDefaults(suiteName: suite))
        defer { d.removePersistentDomain(forName: suite) }
        let c = try open()
        let start = Date(timeIntervalSince1970: 1_797_000_000)
        let plan = PlanEnrollment(planID: "anfang5", startDate: start)
        plan.startKey = ""
        c.insert(plan)
        try c.save()
        Upgrade.run(in: c, defaults: d, translation: .luther1912)
        XCTAssertEqual(plan.startKey, DayKey.string(start))
    }

    /// „Gebetsliste“ öffnet die Gebete, die Suche übersteht das Lesen eines Treffers, und ein Tipp auf den offenen Reiter
    /// führt an seinen Anfang.
    func testNavigationKeepsPlace() {
        let nav = AppNav()
        nav.openPrayers()
        XCTAssertEqual(nav.tab, "me")
        XCTAssertEqual(nav.mePath, [.prayers])
        nav.go("discover")
        nav.discoverPath = [.search]
        nav.searchQuery = "Hirte"
        nav.open(ChapterRef(book: "PSA", chapter: 23), verse: 1)
        nav.leaveReader()
        XCTAssertEqual(nav.tab, "discover")
        XCTAssertEqual(nav.discoverPath, [.search])
        XCTAssertEqual(nav.searchQuery, "Hirte")
        nav.go("discover")
        XCTAssertTrue(nav.discoverPath.isEmpty)
        XCTAssertEqual(nav.searchQuery, "")
        nav.plansPath = ["anfang5"]
        nav.choosePlan()
        XCTAssertEqual(nav.tab, "plans")
        XCTAssertTrue(nav.plansPath.isEmpty)
        nav.plansPath = ["anfang5"]
        nav.searchQuery = "Hirte"
        nav.mePath = [.settings]
        nav.forgetPlace()
        XCTAssertTrue(nav.plansPath.isEmpty)
        XCTAssertTrue(nav.mePath.isEmpty)
        XCTAssertEqual(nav.searchQuery, "")
    }

    /// Zweimal dieselbe Stelle öffnen kommt beide Male an.
    func testOpenCountsEveryJump() {
        let nav = AppNav()
        let place = ChapterRef(book: "JHN", chapter: 3)
        nav.open(place, verse: 16)
        let first = nav.openCount
        nav.open(place, verse: 3)
        XCTAssertEqual(nav.openCount, first + 1)
        XCTAssertEqual(nav.focusVerse, 3)
    }

    func testDeleteEverything() throws {
        let suite = "bibel.test.\(UUID().uuidString)"
        let d = try XCTUnwrap(UserDefaults(suiteName: suite))
        defer { d.removePersistentDomain(forName: suite) }
        d.set(["JHN:3"], forKey: RecentChapters.key)
        d.set("JHN", forKey: Prefs.lastBookKey)
        d.set(true, forKey: Prefs.reminderOnKey)
        d.set("de", forKey: AppLang.key)
        do {
            let c = try open()
            c.insert(VerseMark(ref: VerseRef(book: "JHN", chapter: 3, verse: 16)))
            c.insert(Prayer(text: "x"))
            c.insert(PlanEnrollment(planID: "anfang5"))
            ReadingLog.read([ChapterRef(book: "JHN", chapter: 3)], in: c)
            AppReset.deleteEverything(in: c, defaults: d)
        }
        let c = try open()
        XCTAssertEqual(try c.fetchCount(FetchDescriptor<VerseMark>()), 0)
        XCTAssertEqual(try c.fetchCount(FetchDescriptor<Prayer>()), 0)
        XCTAssertEqual(try c.fetchCount(FetchDescriptor<PlanEnrollment>()), 0)
        XCTAssertEqual(try c.fetchCount(FetchDescriptor<ReadingDay>()), 0)
        XCTAssertEqual(try c.fetchCount(FetchDescriptor<ReadChapter>()), 0)
        XCTAssertNil(d.object(forKey: RecentChapters.key))
        XCTAssertNil(d.object(forKey: Prefs.lastBookKey))
        XCTAssertNil(d.object(forKey: Prefs.reminderOnKey))
        XCTAssertEqual(d.string(forKey: AppLang.key), "de", "Sprache bleibt, so steht es in der Rückfrage")
    }

    /// Löschen misslingt: Einträge und Einstellungen bleiben, und die App sagt es.
    func testFailedDeleteEverythingKeepsAll() throws {
        struct Full: Error {}
        let suite = "bibel.test.\(UUID().uuidString)"
        let d = try XCTUnwrap(UserDefaults(suiteName: suite))
        defer { d.removePersistentDomain(forName: suite) }
        d.set("JHN", forKey: Prefs.lastBookKey)
        let notice = SaveNotice.shared
        notice.isShown = false
        defer { notice.isShown = false }
        let c = try open()
        c.insert(Prayer(text: "Für Mama"))
        XCTAssertTrue(c.keep())
        XCTAssertFalse(AppReset.deleteEverything(in: c, defaults: d) { _ in throw Full() })
        XCTAssertTrue(notice.isShown)
        XCTAssertEqual(try c.fetchCount(FetchDescriptor<Prayer>()), 1)
        XCTAssertEqual(d.string(forKey: Prefs.lastBookKey), "JHN")
    }

    func testNotesExport() throws {
        let c = try open()
        let mark = VerseMark(ref: VerseRef(book: "JHN", chapter: 3, verse: 16))
        c.insert(mark)
        mark.note = "Merken"
        let text = NotesExport.text([mark], translation: .luther1912)
        XCTAssertTrue(text.contains("Also hat Gott die Welt geliebt"))
        XCTAssertTrue(text.contains("Merken"))
    }

    /// Notiz an einem Vers, den eine Ausgabe auslässt: Das steht offen da, nicht als leere Anführungszeichen.
    func testVerseMissingInEdition() throws {
        let place = VerseRef(book: "MAT", chapter: 17, verse: 21)
        XCTAssertNil(try XCTUnwrap(Bible.text(.bsb)).text(place))
        XCTAssertEqual(Bible.textOrNote(place, in: .bsb), T("verse.missing"))
        XCTAssertNotEqual(Bible.textOrNote(place, in: .luther1912), T("verse.missing"))
        let c = try open()
        let mark = VerseMark(ref: place)
        c.insert(mark)
        mark.note = "Merken"
        XCTAssertTrue(NotesExport.text([mark], translation: .bsb).contains("\n\(T("verse.missing"))\nMerken"))
    }

    func testQuotationMarksPerLanguage() {
        XCTAssertEqual(Bible.quoted("x", language: "de"), "„x“")
        XCTAssertEqual(Bible.quoted("x", language: "en"), "“x”")
        XCTAssertEqual(Bible.quoted("x", language: "fr"), "«\u{00A0}x\u{00A0}»")
        XCTAssertEqual(Bible.quoted("x", language: "it"), "«x»")
        XCTAssertEqual(Bible.quoted("x", language: "pl"), "„x”")
    }
}

/// Erinnerung: Der Schalter stimmt mit dem überein, was iOS wirklich geplant hat.
@MainActor
final class ReminderTests: XCTestCase {
    actor FakeCenter: ReminderCenter {
        var allowed: Bool
        let answer: Bool
        var asked = 0
        var plans: [String: (hour: Int, minute: Int)] = [:]
        init(allowed: Bool, answer: Bool) { self.allowed = allowed; self.answer = answer }
        func allow() { allowed = true }
        func isAllowed() async -> Bool { allowed }
        func ask() async -> Bool { asked += 1; allowed = answer; return answer }
        func scheduleDaily(id: String, hour: Int, minute: Int, title: String, body: String) async { plans[id] = (hour, minute) }
        func cancel(_ id: String) async { plans[id] = nil }
        func planned(_ id: String) async -> (hour: Int, minute: Int)? { plans[id] }
        func count() -> Int { plans.count }
    }

    private func defaults() throws -> UserDefaults { try XCTUnwrap(UserDefaults(suiteName: "reminder.\(UUID().uuidString)")) }

    /// Die tägliche Erinnerung kommt auch, wenn die App gerade offen ist.
    func testReminderIsShownWhileTheAppIsOpen() {
        XCTAssertTrue(UNUserNotificationCenter.current().delegate === OpenAppReminders.shared)
    }

    func testAllowedPlansExactlyOne() async throws {
        let d = try defaults()
        let center = FakeCenter(allowed: false, answer: true)
        ReminderPlanner.set(true, defaults: d)
        d.set(20, forKey: Prefs.reminderHourKey)
        d.set(30, forKey: Prefs.reminderMinuteKey)
        let first = await ReminderPlanner.refresh(center: center, defaults: d)
        let second = await ReminderPlanner.refresh(center: center, defaults: d)
        XCTAssertEqual(first, .planned)
        XCTAssertEqual(second, .planned)
        let count = await center.count()
        let plan = await center.planned(ReminderPlanner.id)
        XCTAssertEqual(count, 1)
        XCTAssertEqual(plan?.hour, 20)
        XCTAssertEqual(plan?.minute, 30)
        XCTAssertTrue(d.bool(forKey: Prefs.reminderOnKey))
        ReminderPlanner.set(false, defaults: d)
        let off = await ReminderPlanner.refresh(center: center, defaults: d)
        let left = await center.count()
        XCTAssertEqual(off, .off)
        XCTAssertEqual(left, 0)
    }

    func testDeniedTurnsSwitchOffAndRecovers() async throws {
        let d = try defaults()
        let center = FakeCenter(allowed: false, answer: false)
        ReminderPlanner.set(true, defaults: d)
        let denied = await ReminderPlanner.refresh(center: center, defaults: d)
        XCTAssertEqual(denied, .blocked)
        XCTAssertFalse(d.bool(forKey: Prefs.reminderOnKey))
        XCTAssertTrue(d.bool(forKey: Prefs.reminderBlockedKey))
        _ = await ReminderPlanner.refresh(center: center, defaults: d)
        let asked = await center.asked
        XCTAssertEqual(asked, 1, "nach einem Nein nicht noch einmal fragen")
        await center.allow()
        let later = await ReminderPlanner.refresh(center: center, defaults: d)
        XCTAssertEqual(later, .planned)
        XCTAssertTrue(d.bool(forKey: Prefs.reminderOnKey))
        XCTAssertFalse(d.bool(forKey: Prefs.reminderBlockedKey))
    }
}

/// Vorlesen: Reihenfolge, Pause, Springen und Kapitelende, ohne Ton.
@MainActor
final class ReadAloudTests: XCTestCase {
    final class FakeSpeech: SpeechEngine {
        var onFinished: (() -> Void)?
        var spoken: [String] = []
        var language = ""
        var rate = 0.0
        var paused = false
        var hasVoice = true
        func canSpeak(_ language: String) -> Bool { hasVoice }
        func speak(_ text: String, language: String, rate: Double) { spoken.append(text); self.language = language; self.rate = rate; paused = false }
        func pause() { paused = true }
        func resume() { paused = false }
        func stop() {}
    }

    private let chapter = ChapterRef(book: "PSA", chapter: 117)

    func testReadsVerseByVerseToTheEnd() {
        let speech = FakeSpeech()
        let audio = ReadAloud(engine: speech)
        var ended: ChapterRef?
        audio.onChapterEnd = { ended = $0 }
        audio.start(chapter, lines: [(1, "eins"), (2, "zwei"), (3, "drei")], language: Translation.luther1912.speechLanguage, rate: 1)
        XCTAssertEqual(audio.verse, 1)
        XCTAssertEqual(speech.language, "de-DE")
        speech.onFinished?()
        XCTAssertEqual(audio.verse, 2)
        audio.togglePause()
        XCTAssertEqual(audio.state, .paused)
        XCTAssertTrue(speech.paused)
        audio.togglePause()
        speech.onFinished?()
        speech.onFinished?()
        XCTAssertEqual(speech.spoken, ["eins", "zwei", "drei"])
        XCTAssertEqual(ended, chapter)
        XCTAssertEqual(audio.state, .idle)
    }

    /// Als gehört zählt ein Kapitel nur, wenn jeder Vers zu hören war.
    func testOnlyWholeChapterCountsAsHeard() {
        func listen(from verse: Int? = nil, _ steps: (ReadAloud, FakeSpeech) -> Void) -> Bool {
            let speech = FakeSpeech()
            let audio = ReadAloud(engine: speech)
            var ended = false
            audio.onChapterEnd = { _ in ended = true }
            audio.start(chapter, lines: [(1, "eins"), (2, "zwei"), (3, "drei")], from: verse, language: "de-DE", rate: 1)
            steps(audio, speech)
            for _ in 0..<5 where !ended { speech.onFinished?() }
            XCTAssertTrue(ended)
            return audio.heardWhole
        }
        XCTAssertTrue(listen { _, _ in })
        XCTAssertTrue(listen(from: 1) { _, _ in })
        XCTAssertFalse(listen(from: 2) { _, _ in }, "mittendrin begonnen")
        XCTAssertFalse(listen { audio, _ in audio.skip(1) }, "Vers 1 übersprungen")
        XCTAssertTrue(listen(from: 2) { audio, _ in audio.skip(-1) }, "zurück an den Anfang und alles gehört")
        XCTAssertTrue(listen { audio, speech in speech.onFinished?(); audio.setRate(1.2) }, "Tempo ändern überspringt nichts")
    }

    func testStartAtVerseSkipAndRate() {
        let speech = FakeSpeech()
        let audio = ReadAloud(engine: speech)
        audio.start(chapter, lines: [(1, "eins"), (2, "zwei"), (3, "drei")], from: 2, language: "de-DE", rate: 1)
        XCTAssertEqual(audio.verse, 2)
        audio.skip(1)
        audio.skip(1)
        XCTAssertEqual(audio.verse, 3)
        audio.skip(-1)
        audio.setRate(1.2)
        XCTAssertEqual(speech.spoken, ["zwei", "drei", "zwei", "zwei"])
        XCTAssertEqual(speech.rate, 1.2)
        audio.stop()
        XCTAssertNil(audio.verse)
    }

    /// Anruf während des Vorlesens: Die App zeigt Pause, und „Weiter“ spricht den Vers von vorn.
    func testInterruptionPauses() {
        let speech = FakeSpeech()
        let audio = ReadAloud(engine: speech)
        audio.start(chapter, lines: [(1, "eins"), (2, "zwei")], language: "de-DE", rate: 1)
        speech.onFinished?()
        audio.interrupted()
        XCTAssertEqual(audio.state, .paused)
        XCTAssertTrue(speech.paused)
        XCTAssertEqual(audio.verse, 2)
        audio.togglePause()
        XCTAssertEqual(audio.state, .playing)
        XCTAssertEqual(speech.spoken, ["eins", "zwei", "zwei"])
        audio.stop()
        audio.interrupted()
        XCTAssertEqual(audio.state, .idle)
    }

    func testMissingVoiceIsSaid() {
        let speech = FakeSpeech()
        speech.hasVoice = false
        let audio = ReadAloud(engine: speech)
        audio.start(chapter, lines: [(1, "eins")], language: "pl-PL", rate: 1)
        XCTAssertTrue(audio.missingVoice)
        XCTAssertEqual(audio.state, .idle)
        XCTAssertTrue(speech.spoken.isEmpty)
        // Der Hinweis gehört zu diesem Kapitel und verschwindet beim Weiterblättern.
        audio.stop()
        XCTAssertFalse(audio.missingVoice)
    }
}

/// Texte des Kerns: Sprache der App statt der des iPhones, und keine Behauptung über Fotos oder KI-Dienste.
@MainActor
final class CoreTextTests: XCTestCase {
    func testCoreTextsFollowAppLanguage() {
        XCTAssertEqual(AppRecipe.coreTexts("fr")["period.year"], "an")
        XCTAssertEqual(AppRecipe.coreTexts("pl")["period.year"], "rok")
        XCTAssertEqual(AppRecipe.coreTexts("de")["period.year"], "Jahr")
    }

    func testNoPhotoOrAIClaims() {
        let d = UserDefaults.standard
        let before = d.string(forKey: AppLang.key)
        defer { d.set(before, forKey: AppLang.key) }
        for lang in AppLang.codes {
            d.set(lang, forKey: AppLang.key)
            for key in AppRecipe.ownCoreKeys {
                let text = AppRecipe.coreTexts(lang)[key] ?? ""
                XCTAssertFalse(text.isEmpty || text.hasPrefix("core."), "\(lang) \(key)")
                XCTAssertFalse(text.contains("OpenAI") || text.contains("Premium"), "\(lang) \(key)")
            }
        }
        XCTAssertEqual(AppRecipe.config.aiService.name, "Lucevia")
        XCTAssertFalse(AppRecipe.config.usesAI)
    }

    /// Erinnerung vor der ersten Abbuchung: zwei Tage vorher, bei ganz kurzem Test keine Zusage.
    func testTrialReminder() throws {
        let cal = Calendar.current
        let now = try XCTUnwrap(cal.date(from: DateComponents(year: 2026, month: 12, day: 22, hour: 12)))
        let reminder = PlusText.reminderDate(trialDays: 7, now: now)
        let charge = PlusText.chargeDay(trialDays: 7, now: now)
        XCTAssertEqual(cal.dateComponents([.day], from: reminder, to: charge).day, 2)
        XCTAssertTrue(PlusText.canRemind(trialDays: 7))
        XCTAssertFalse(PlusText.canRemind(trialDays: 2))
        XCTAssertFalse(PlusText.canRemind(trialDays: 0))
    }

    /// „Käufe wiederherstellen“: Ist der App Store nicht erreichbar, behauptet die App nicht, es gebe kein Abo.
    func testRestoreNotice() {
        XCTAssertNil(PlusText.restoreNotice(.restored))
        XCTAssertNil(PlusText.restoreNotice(.cancelled))
        let none = PlusText.restoreNotice(.notFound)
        let offline = PlusText.restoreNotice(.unreachable)
        XCTAssertNotNil(none)
        XCTAssertNotNil(offline)
        XCTAssertNotEqual(none?.message, offline?.message)
        XCTAssertEqual(offline?.title, T("restore.unreachable"))
    }

    /// Bezahlseite: Datum in der Sprache der App, und Französisch duzt überall.
    func testPlusPageLanguage() throws {
        let d = UserDefaults.standard
        let before = d.string(forKey: AppLang.key)
        defer { d.set(before, forKey: AppLang.key) }
        let now = try XCTUnwrap(Calendar.current.date(from: DateComponents(year: 2026, month: 12, day: 22, hour: 12)))
        d.set("fr", forKey: AppLang.key)
        XCTAssertEqual(PlusText.charge(trialDays: 7, now: now), "7 jours gratuits. Premier prélèvement le 29 décembre.")
        for key in ["plus.text", "plus.unlimited", "plus.sub", "plus.exampleThese", "book.noMarks", "days.none", "plans.freeNote", "prayer.freeNote", "plus.fine", "plus.remind", "plus.remindAsk", "plus.cancel", "plus.reminderBody", "paywall.free",
                    "core.paywall.unavailable", "core.settings.cancel.help", "core.settings.cancel.helpFree"] {
            XCTAssertNil(T(key).range(of: #"\b(vous|votre|vos)\b"#, options: [.regularExpression, .caseInsensitive]), key)
        }
        d.set("de", forKey: AppLang.key)
        XCTAssertEqual(PlusText.charge(trialDays: 7, now: now), "7 Tage gratis. Erste Abbuchung am 29. Dezember.")
        XCTAssertEqual(PlusText.firstCharge(price: "24,99 €", trialDays: 7, now: now),
                       "Erste Abbuchung am 29.\u{00A0}Dezember: 24,99\u{00A0}€.")
        // Große Schrift: Diese Zeile bleibt fest am Knopf.
        XCTAssertEqual(PlusText.renewal(price: "24,99 €", period: "Jahr", trialDays: 7), "danach 24,99\u{00A0}€ pro Jahr, verlängert sich")
        XCTAssertTrue(PlusText.renewal(price: "3,99 €", period: "Monat", trialDays: 0).hasSuffix("Monat, verlängert sich"))
    }

    /// Jede Antwort im Fragebogen ändert etwas: Umfang und Erfahrung führen zu verschiedenen Plänen.
    func testAnswersChangePlan() {
        func plan(_ experience: String, _ minutes: String) -> String {
            var a = OnboardingAnswers()
            a["experience"] = experience
            a["minutes"] = minutes
            return AppRecipe.suggestedPlan(a).id
        }
        XCTAssertNotEqual(plan("sometimes", "5"), plan("sometimes", "10"))
        XCTAssertNotEqual(plan("daily", "5"), plan("daily", "10"))
        XCTAssertNotEqual(plan("daily", "10"), plan("daily", "20"))
        XCTAssertNotEqual(plan("new", "5"), plan("daily", "5"))
    }

    // MARK: Geräte mit anderem Kalender

    private func islamic() throws -> Calendar {
        var calendar = Calendar(identifier: .islamicUmmAlQura)
        calendar.timeZone = try XCTUnwrap(TimeZone(identifier: "Asia/Riyadh"))
        calendar.firstWeekday = 7
        return calendar
    }

    /// 17. Dezember 2026, 12 Uhr in Greenwich.
    private var decemberNoon: Date { Date(timeIntervalSince1970: 1_797_508_800) }

    func testCalendarIsGregorianAndKeepsDevice() throws {
        let device = try islamic()
        XCTAssertEqual(device.inGregorian.identifier, .gregorian)
        XCTAssertEqual(device.inGregorian.timeZone, device.timeZone)
        XCTAssertEqual(device.inGregorian.firstWeekday, 7)
        var berlin = Calendar(identifier: .gregorian)
        berlin.timeZone = try XCTUnwrap(TimeZone(identifier: "Europe/Berlin"))
        berlin.firstWeekday = 2
        XCTAssertEqual(berlin.inGregorian, berlin, "Wo der Kalender stimmt, ändert sich nichts")
    }

    func testDatesAreGregorianInEveryLanguage() throws {
        let device = try islamic()
        let style = Date.FormatStyle.dateTime.day().month(.wide).year()
        for (code, month) in [("de_SA", "Dezember"), ("en_SA", "December"), ("fr_SA", "décembre"), ("en_SA@calendar=islamic-umalqura", "December")] {
            let text = decemberNoon.text(style, locale: Locale(identifier: code), device: device)
            XCTAssertTrue(text.contains(month) && text.contains("17") && text.contains("2026"), text)
        }
        XCTAssertEqual(PlusText.day(decemberNoon, device: device), PlusText.day(decemberNoon, device: Calendar(identifier: .gregorian)))
    }

    /// Tagesvers, Neujahr, Pläne und Wochen: auf jedem Gerät derselbe Tag.
    func testPlansAndDailyVerseIgnoreDeviceCalendar() throws {
        for identifier in [Calendar.Identifier.islamicUmmAlQura, .buddhist, .japanese, .persian] {
            var device = Calendar(identifier: identifier)
            device.timeZone = try XCTUnwrap(TimeZone(identifier: "Asia/Riyadh"))
            device.firstWeekday = 1
            let own = device.inGregorian
            XCTAssertEqual(DailyVerse.ref(for: decemberNoon, calendar: device), DailyVerse.ref(for: decemberNoon, calendar: own))
            XCTAssertEqual(DailyTopic.index(for: decemberNoon, calendar: device), DailyTopic.index(for: decemberNoon, calendar: own))
            let newYear = PlanProgress.nextNewYear(after: decemberNoon, calendar: device)
            XCTAssertEqual(newYear, own.date(from: DateComponents(year: 2027, month: 1, day: 1)))
            let progress = PlanProgress(length: 30, startDate: newYear, completed: [])
            XCTAssertEqual(progress.startText(now: decemberNoon, calendar: device)?.contains("2027"), true)
            XCTAssertEqual(ReadingStats.weeks(5, until: decemberNoon, calendar: device), ReadingStats.weeks(5, until: decemberNoon, calendar: own))
            XCTAssertEqual(DemoData.offset(from: decemberNoon, calendar: device), 10)
        }
    }

    // MARK: Kleinstes iPhone und größte Schrift

    func testLowScreensGetTheSmallBook() {
        XCTAssertTrue(PlusPage.isLow(screen: 667))
        for height in [812, 844, 852, 874, 932, 956] as [CGFloat] { XCTAssertFalse(PlusPage.isLow(screen: height)) }
    }

    /// Die drei Namen stehen gleich weit auseinander, und von jedem Bändchen führt ein Strich genau zu seinem Namen.
    func testPlanNamesStandInEqualColumnsJoinedToTheirRibbons() {
        XCTAssertTrue(PlusPage.isRoomy(screen: 912))
        XCTAssertFalse(PlusPage.isRoomy(screen: 812))
        for height in [812, 852, 874, 912] as [CGFloat] {
            let zoom = PlusPage.bookZoom(screen: height)
            for place in 0..<3 {
                let thread = PlusPage.thread(place, zoom: zoom, scale: 1).boundingRect
                let from = PlusPage.ribbonMiddle(place, zoom: zoom), to = PlusPage.columnMiddle(place)
                XCTAssertEqual(thread.minX, min(from, to), accuracy: 0.5)
                XCTAssertEqual(thread.maxX, max(from, to), accuracy: 0.5)
                XCTAssertLessThan(thread.width, PlusPage.columnWidth / 2, "Der Strich endet in der eigenen Spalte")
            }
        }
        // Das Buch selbst (90 Prozent der Bildhöhe) ist auf jedem Bildschirm 130 bis 135 Punkt hoch.
        for (width, height) in [(375, 812), (393, 852), (402, 874), (420, 912)] as [(CGFloat, CGFloat)] {
            let high: CGFloat = 183 * PlusPage.bookZoom(screen: height) * width / 393
            XCTAssertGreaterThanOrEqual(high, 129, "\(height)")
            XCTAssertLessThanOrEqual(high, 136, "\(height)")
        }
        let middles = (0..<3).map { PlusPage.columnMiddle($0) }
        XCTAssertEqual(middles[1] - middles[0], middles[2] - middles[1], accuracy: 0.01)
        XCTAssertGreaterThan(middles[1] - middles[0], PlusPage.nameWidth)
        XCTAssertGreaterThanOrEqual(middles[0] - PlusPage.nameWidth / 2, 24)
        XCTAssertLessThanOrEqual(middles[2] + PlusPage.nameWidth / 2, 393 - 24)
    }

    /// Die Tage der Woche sind Quadrate: Sieben und ihre Lücken füllen genau die Breite zwischen den Rändern.
    func testDaysOfTheWeekAreSquare() {
        XCTAssertEqual(PlanWeek.leafSide(screen: 420), 48, accuracy: 0.01)
        for width in [375, 393, 420, 440] as [CGFloat] {
            XCTAssertEqual(PlanWeek.leafSide(screen: width) * 7 + 6 * 6, width - 48, accuracy: 0.01)
        }
    }

    func testLargeTypeQuestionsHaveNoSymbols() {
        let plain = AppRecipe.withoutSymbols(AppRecipe.questions)
        XCTAssertEqual(plain.map(\.id), AppRecipe.questions.map(\.id))
        for (question, before) in zip(plain, AppRecipe.questions) {
            guard case .choice(let options) = question.kind, case .choice(let old) = before.kind else { return XCTFail(question.id) }
            XCTAssertEqual(options.map(\.id), old.map(\.id))
            XCTAssertEqual(options.map(\.title), old.map(\.title))
            XCTAssertTrue(options.allSatisfy { $0.systemImage == nil })
        }
    }

    /// Jede Zeile passt ganz in die Breite, dann trennt iOS kein Wort.
    func testLinesKeepWordsWhole() {
        let font = UIFont.systemFont(ofSize: 40)
        let text = "7 von 66 Büchern begonnen"
        let lines = WordFit.lines(text, font: font, room: 287)
        XCTAssertEqual(lines.replacingOccurrences(of: "\n", with: " "), text)
        for line in lines.components(separatedBy: "\n") {
            XCTAssertLessThanOrEqual((line as NSString).size(withAttributes: [.font: font]).width, 287, line)
        }
        XCTAssertGreaterThan(lines.components(separatedBy: "\n").count, 1)
        XCTAssertEqual(WordFit.lines(text, typeSize: .large), text)
    }
}
