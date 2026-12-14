import Foundation

/// Ein erkanntes Wort mit Zeit (Sekunden ab Beginn der Aufnahme).
struct Word: Equatable, Sendable {
    var text: String
    var start: Double
    var end: Double
}

/// Baut aus erkannten Wörtern Absätze. Neuer Absatz nach einer Pause oder wenn ein Absatz zu lang wird
/// (Vorschlag für einen Sprecherwechsel; Namen vergibt der Nutzer von Hand).
enum Paragraphs {
    static let pause: Double = 1.6
    static let maxWords = 70

    static func build(_ words: [Word], pause: Double = Paragraphs.pause, maxWords: Int = Paragraphs.maxWords) -> [Segment] {
        var result: [Segment] = []
        var current: [Word] = []
        func flush() {
            guard let first = current.first, let last = current.last else { return }
            let text = current.map(\.text).joined(separator: " ").trimmingCharacters(in: .whitespaces)
            if !text.isEmpty { result.append(Segment(start: first.start, end: last.end, text: text)) }
            current = []
        }
        for word in words {
            if let last = current.last, word.start - last.end >= pause || current.count >= maxWords {
                flush()
            }
            current.append(word)
        }
        flush()
        return result
    }

    /// Übernimmt Namen und Markierungen aus alten Absätzen, wenn sie zeitlich überlappen (nach erneutem Aufbau).
    static func carryOver(from old: [Segment], to new: [Segment]) -> [Segment] {
        new.map { segment in
            var segment = segment
            if let match = old.first(where: { $0.start < segment.end && segment.start < $0.end }) {
                segment.speaker = match.speaker
                segment.marked = match.marked
            }
            return segment
        }
    }
}

/// Zeitangaben wie „12:02“ oder „1:31:20“.
enum TimeText {
    static func clock(_ seconds: Double) -> String {
        let total = max(0, Int(seconds.rounded(.down)))
        let h = total / 3600, m = (total % 3600) / 60, s = total % 60
        return h > 0 ? String(format: "%d:%02d:%02d", h, m, s) : String(format: "%d:%02d", m, s)
    }

    /// Untertitel-Zeit „00:01:02,500“.
    static func srt(_ seconds: Double) -> String {
        let ms = max(0, Int((seconds * 1000).rounded()))
        return String(format: "%02d:%02d:%02d,%03d", ms / 3_600_000, (ms / 60_000) % 60, (ms / 1000) % 60, ms % 1000)
    }
}

/// Volltextsuche über alle Abschriften.
enum TranscriptSearch {
    struct Source {
        var id: UUID
        var title: String
        var segments: [Segment]
    }

    struct Hit: Identifiable, Equatable {
        var id: String { "\(conversationID)-\(segmentIndex)" }
        var conversationID: UUID
        var title: String
        var segmentIndex: Int
        var time: Double
        var snippet: String
    }

    static func run(_ query: String, in sources: [Source], limit: Int = 200) -> [Hit] {
        let needle = query.trimmingCharacters(in: .whitespacesAndNewlines)
        guard needle.count >= 2 else { return [] }
        var hits: [Hit] = []
        for source in sources {
            let titleHit = source.title.range(of: needle, options: [.caseInsensitive, .diacriticInsensitive]) != nil
            var found = false
            for (index, segment) in source.segments.enumerated() {
                guard let range = segment.text.range(of: needle, options: [.caseInsensitive, .diacriticInsensitive]) else { continue }
                hits.append(Hit(conversationID: source.id, title: source.title, segmentIndex: index,
                                time: segment.start, snippet: snippet(segment.text, around: range)))
                found = true
                if hits.count >= limit { return hits }
            }
            if titleHit && !found {
                hits.append(Hit(conversationID: source.id, title: source.title, segmentIndex: 0,
                                time: 0, snippet: source.segments.first.map { String($0.text.prefix(80)) } ?? ""))
            }
        }
        return hits
    }

    /// Satzstück um den Treffer, höchstens etwa 40 Zeichen davor und 60 danach.
    static func snippet(_ text: String, around range: Range<String.Index>) -> String {
        let start = text.index(range.lowerBound, offsetBy: -40, limitedBy: text.startIndex) ?? text.startIndex
        let end = text.index(range.upperBound, offsetBy: 60, limitedBy: text.endIndex) ?? text.endIndex
        var piece = String(text[start..<end]).trimmingCharacters(in: .whitespaces)
        if start > text.startIndex { piece = "… " + piece }
        if end < text.endIndex { piece += " …" }
        return piece
    }
}

/// Gratis: unbegrenzt lange Aufnahmen, aber höchstens `freePerWeek` neue Gespräche je Kalenderwoche.
/// Die allererste Aufnahme ist immer möglich (Messlatte A1: erstes Ergebnis vor der Bezahlseite).
enum Allowance {
    static let freePerWeek = 3

    static func usedThisWeek(_ dates: [Date], now: Date = .now, calendar: Calendar = .current) -> Int {
        dates.filter { calendar.isDate($0, equalTo: now, toGranularity: .weekOfYear) }.count
    }

    static func canRecord(dates: [Date], hasAccess: Bool, now: Date = .now, calendar: Calendar = .current) -> Bool {
        hasAccess || dates.isEmpty || usedThisWeek(dates, now: now, calendar: calendar) < freePerWeek
    }

    static func leftThisWeek(dates: [Date], now: Date = .now, calendar: Calendar = .current) -> Int {
        max(0, freePerWeek - usedThisWeek(dates, now: now, calendar: calendar))
    }
}

/// Vorschlag für einen Titel aus den ersten Wörtern, sonst Datum.
enum TitleSuggestion {
    static func make(from segments: [Segment], date: Date, fallback: String) -> String {
        let words = segments.first?.text.split(separator: " ").prefix(5).joined(separator: " ") ?? ""
        let cleaned = words.trimmingCharacters(in: CharacterSet.punctuationCharacters.union(.whitespaces))
        return cleaned.count >= 8 ? cleaned : fallback
    }
}
