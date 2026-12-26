import Foundation
import PhotoCore

/// Vers des Tages: feste, eigene Auswahl von 60 Versen, die auch allein verständlich sind. Kein Vers kommt zweimal
/// innerhalb von 60 Tagen (außer rund um den Jahreswechsel).
enum DailyVerse {
    static func ref(for date: Date = CoreClock.now, calendar: Calendar = .current) -> VerseRef {
        let day = calendar.ordinality(of: .day, in: .year, for: date) ?? 1
        let year = calendar.component(.year, from: date)
        // Jahr mischt die Reihenfolge leicht, damit nicht jedes Jahr am gleichen Tag derselbe Vers kommt.
        let index = (day - 1 + year * 7) % list.count
        return list[index]
    }

    static let list: [VerseRef] = [
        VerseRef(book: "PSA", chapter: 23, verse: 1),
        VerseRef(book: "ISA", chapter: 41, verse: 10),
        VerseRef(book: "MAT", chapter: 11, verse: 28),
        VerseRef(book: "JHN", chapter: 3, verse: 16),
        VerseRef(book: "PHP", chapter: 4, verse: 6),
        VerseRef(book: "PHP", chapter: 4, verse: 7),
        VerseRef(book: "PSA", chapter: 46, verse: 1),
        VerseRef(book: "PSA", chapter: 121, verse: 2),
        VerseRef(book: "ROM", chapter: 8, verse: 28),
        VerseRef(book: "JHN", chapter: 14, verse: 27),
        VerseRef(book: "ISA", chapter: 40, verse: 31),
        VerseRef(book: "PSA", chapter: 27, verse: 1),
        VerseRef(book: "LAM", chapter: 3, verse: 26),
        VerseRef(book: "PRO", chapter: 3, verse: 5),
        VerseRef(book: "JOS", chapter: 1, verse: 9),
        VerseRef(book: "MAT", chapter: 6, verse: 34),
        VerseRef(book: "2CO", chapter: 12, verse: 9),
        VerseRef(book: "PSA", chapter: 37, verse: 5),
        VerseRef(book: "1PE", chapter: 5, verse: 7),
        VerseRef(book: "ROM", chapter: 15, verse: 13),
        VerseRef(book: "HEB", chapter: 11, verse: 1),
        VerseRef(book: "JHN", chapter: 8, verse: 12),
        VerseRef(book: "PSA", chapter: 119, verse: 105),
        VerseRef(book: "MAT", chapter: 5, verse: 9),
        VerseRef(book: "1CO", chapter: 13, verse: 13),
        VerseRef(book: "GAL", chapter: 5, verse: 22),
        VerseRef(book: "EPH", chapter: 2, verse: 8),
        VerseRef(book: "COL", chapter: 3, verse: 23),
        VerseRef(book: "JAS", chapter: 1, verse: 5),
        VerseRef(book: "1JN", chapter: 4, verse: 18),
        VerseRef(book: "REV", chapter: 21, verse: 4),
        VerseRef(book: "PSA", chapter: 139, verse: 14),
        VerseRef(book: "ISA", chapter: 43, verse: 1),
        VerseRef(book: "MIC", chapter: 6, verse: 8),
        VerseRef(book: "JER", chapter: 29, verse: 11),
        VerseRef(book: "PSA", chapter: 34, verse: 18),
        VerseRef(book: "PSA", chapter: 91, verse: 11),
        VerseRef(book: "MAT", chapter: 7, verse: 7),
        VerseRef(book: "JHN", chapter: 15, verse: 5),
        VerseRef(book: "ROM", chapter: 12, verse: 12),
        VerseRef(book: "2TI", chapter: 1, verse: 7),
        VerseRef(book: "PSA", chapter: 103, verse: 2),
        VerseRef(book: "PSA", chapter: 16, verse: 11),
        VerseRef(book: "NUM", chapter: 6, verse: 24),
        VerseRef(book: "DEU", chapter: 31, verse: 6),
        VerseRef(book: "PSA", chapter: 4, verse: 8),
        VerseRef(book: "ISA", chapter: 26, verse: 3),
        VerseRef(book: "MAT", chapter: 28, verse: 20),
        VerseRef(book: "JHN", chapter: 11, verse: 25),
        VerseRef(book: "ROM", chapter: 5, verse: 8),
        VerseRef(book: "1TH", chapter: 5, verse: 16),
        VerseRef(book: "HEB", chapter: 13, verse: 5),
        VerseRef(book: "PSA", chapter: 62, verse: 1),
        VerseRef(book: "ZEP", chapter: 3, verse: 17),
        VerseRef(book: "PSA", chapter: 118, verse: 24),
        VerseRef(book: "ECC", chapter: 3, verse: 1),
        VerseRef(book: "PSA", chapter: 55, verse: 22),
        VerseRef(book: "LUK", chapter: 1, verse: 37),
        VerseRef(book: "JHN", chapter: 16, verse: 33),
        VerseRef(book: "PHP", chapter: 4, verse: 13)
    ]
}

/// Thema des Tages (reine Rechnung, getestet).
enum DailyTopic {
    static func index(for date: Date, calendar: Calendar = .current) -> Int {
        let day = calendar.ordinality(of: .day, in: .year, for: date) ?? 1
        return (day - 1 + calendar.component(.year, from: date)) % VerseTopic.all.count
    }

    /// Vers zum Zeigen: der erste mit höchstens 90 Zeichen, sonst der kürzeste.
    static func verse(_ topic: VerseTopic, text: (VerseRef) -> String?) -> VerseRef? {
        let known = topic.refs.compactMap { ref in text(ref).map { (ref: ref, length: $0.count) } }
        return known.first { $0.length <= 90 }?.ref ?? shortest(topic, text: text)
    }

    /// Der kürzeste Vers des Themas: Er steht in der Liste ganz da.
    static func shortest(_ topic: VerseTopic, text: (VerseRef) -> String?) -> VerseRef? {
        topic.refs.compactMap { ref in text(ref).map { (ref: ref, length: $0.count) } }.min { $0.length < $1.length }?.ref
    }
}

/// Vers bei „Tag geschafft“: zuerst eine eigene Markierung aus den Kapiteln des Tages, sonst einer aus der Tagesvers-Liste,
/// sonst der erste Vers des Tages.
enum TakeawayVerse {
    static func pick(_ chapters: [ChapterRef], marks: [VerseRef]) -> VerseRef? {
        func isToday(_ ref: VerseRef) -> Bool { chapters.contains(ChapterRef(book: ref.book, chapter: ref.chapter)) }
        if let own = marks.filter(isToday).min() { return own }
        if let known = DailyVerse.list.filter(isToday).min() { return known }
        return chapters.first.map { VerseRef(book: $0.book, chapter: $0.chapter, verse: 1) }
    }
}
