import XCTest
import SwiftData
import PhotoCore
@testable import BibelGlaube

final class BibelGlaubeTests: XCTestCase {
    private func text(_ t: Translation) throws -> BibleText {
        try XCTUnwrap(Bible.text(t))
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
                    XCTAssertFalse(own.contains { $0.1.trimmingCharacters(in: .whitespaces).isEmpty }, "\(t) \(book.code) \(c)")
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
            for book in Bible.books {
                for c in 1...book.chapters {
                    for (v, line) in bible.verses(book.code, c) {
                        XCTAssertNil(line.range(of: #"\[\d+:\d+\]|\(H\d|<[a-z/]"#, options: .regularExpression), "\(t) \(book.code) \(c):\(v)")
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
        var merged = 0
        for t in Translation.allCases {
            let bible = try text(t)
            for book in Bible.books {
                for c in 1...book.chapters {
                    for (v, _) in bible.verses(book.code, c) {
                        let ref = VerseRef(book: book.code, chapter: c, verse: v)
                        let l = Numbering.local(ref, in: t)
                        // Wo zwei Verse unter einer Nummer stehen, führt die Nummer zum ersten der beiden.
                        let back = Numbering.shared(book.code, l.chapter, l.verse, in: t)
                        if back != ref {
                            merged += 1
                            XCTAssertTrue(back.map { $0 < ref && Numbering.local($0, in: t) == l } ?? false, "\(t) \(ref)")
                        }
                    }
                }
            }
        }
        XCTAssertLessThan(merged, 60, "nur einzelne zusammengezogene Verse")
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
            XCTAssertEqual(PlanDay(index: 0, chapters: Array(Bible.chapters(of: "PSA").prefix(5))).label, "Psalmen 1–5")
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
        XCTAssertEqual(days.first?.label, "\(Bible.book("PSA")!.name) 1–5")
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

    func testPlanLengthBuckets() {
        XCTAssertEqual(PlanLength.of(days: 5), .week)
        XCTAssertEqual(PlanLength.of(days: 7), .week)
        XCTAssertEqual(PlanLength.of(days: 21), .weeks)
        XCTAssertEqual(PlanLength.of(days: 30), .month)
        XCTAssertEqual(PlanLength.of(days: 365), .long)
        for length in PlanLength.allCases {
            XCTAssertFalse(PlanCatalog.all.filter { PlanLength.of(days: $0.length) == length }.isEmpty, "\(length)")
        }
    }

    /// Regal: 66 Bücher, so breit wie lang, genau passend in die Bildschirmbreite, zwischen 3 und 14 pt.
    func testShelfWidths() {
        XCTAssertEqual(Shelf.lengths.count, 66)
        for total in [335.0, 353.0, 390.0] {
            let w = Shelf.widths(total: total)
            XCTAssertEqual(w.count, 66)
            XCTAssertEqual(w.reduce(0, +) + 65 * Shelf.gap, total, accuracy: 0.1)
            XCTAssertGreaterThanOrEqual(w.min() ?? 0, Shelf.minWidth)
            XCTAssertLessThanOrEqual(w.max() ?? 99, Shelf.maxWidth)
        }
        let w = Shelf.widths(total: 353)
        let psalms = Bible.order["PSA"] ?? 0
        let jude = Bible.order["JUD"] ?? 0
        XCTAssertGreaterThan(w[psalms], w[jude] * 1.8, "Psalmen deutlich dicker als Judas")
        XCTAssertGreaterThan(Set(w.map { Int($0 * 10) }).count, 12, "nicht alle gleich dick")
    }

    /// Die Längen im Quelltext stammen wirklich aus dem Bibeltext.
    func testShelfLengthsMatchText() throws {
        let luther = try text(.luther1912)
        for (i, book) in Bible.books.enumerated() {
            let chars = (1...book.chapters).reduce(0) { $0 + luther.verses(book.code, $1).reduce(0) { $0 + $1.1.count } }
            XCTAssertEqual(Shelf.lengths[i], Double(chars) / 1000, accuracy: 2.5, book.code)
        }
    }

    func testShelfFractions() {
        let read = Set(Bible.chapters(of: "RUT")).union([ChapterRef(book: "PSA", chapter: 1), ChapterRef(book: "PSA", chapter: 2)])
        let f = Shelf.fractions(read: read)
        XCTAssertEqual(f[Bible.order["RUT"] ?? 0], 1)
        XCTAssertEqual(f[Bible.order["PSA"] ?? 0], 2.0 / 150, accuracy: 0.0001)
        XCTAssertEqual(f[Bible.order["GEN"] ?? 0], 0)
    }

    /// Wochenreihe: sieben Tage um den nächsten offenen Tag, am Ende des Plans entsprechend weniger.
    func testPlanWeek() {
        XCTAssertEqual(PlanWeek.days(length: 365, current: 0), 0..<7)
        XCTAssertEqual(PlanWeek.days(length: 365, current: 40), 35..<42)
        XCTAssertEqual(PlanWeek.days(length: 30, current: 29), 28..<30)
        XCTAssertEqual(PlanWeek.days(length: 5, current: 2), 0..<5)
        XCTAssertEqual(PlanWeek.days(length: 21, current: nil), 14..<21)
        XCTAssertEqual(PlanWeek.days(length: 0, current: nil), 0..<0)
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

    func testNotesExport() throws {
        let c = try open()
        let mark = VerseMark(ref: VerseRef(book: "JHN", chapter: 3, verse: 16))
        c.insert(mark)
        mark.note = "Merken"
        let text = NotesExport.text([mark], translation: .luther1912)
        XCTAssertTrue(text.contains("Also hat Gott die Welt geliebt"))
        XCTAssertTrue(text.contains("Merken"))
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

    func testMissingVoiceIsSaid() {
        let speech = FakeSpeech()
        speech.hasVoice = false
        let audio = ReadAloud(engine: speech)
        audio.start(chapter, lines: [(1, "eins")], language: "pl-PL", rate: 1)
        XCTAssertTrue(audio.missingVoice)
        XCTAssertEqual(audio.state, .idle)
        XCTAssertTrue(speech.spoken.isEmpty)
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
}
