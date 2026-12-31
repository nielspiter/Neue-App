import Foundation
import PhotoCore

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
            // Der Name kommt vom Absatz mit der längsten gemeinsamen Zeit.
            func overlap(_ other: Segment) -> Double { min(other.end, segment.end) - max(other.start, segment.start) }
            if let match = old.filter({ overlap($0) > 0 }).max(by: { overlap($0) < overlap($1) }) {
                segment.speaker = match.speaker
                segment.marked = match.marked
            }
            return segment
        }
    }
}

/// Wen ein vergebener Name noch betrifft.
enum SpeakerScope: Equatable {
    /// Nur diesen Absatz.
    case one
    /// Alle Absätze, die bisher denselben Namen haben.
    case sameName
    /// Diesen und alle folgenden Absätze ohne Namen.
    case unnamedAfter

    /// Wie viele weitere Absätze außer diesem betroffen wären.
    static func others(of id: UUID, scope: SpeakerScope, in segments: [Segment]) -> Int {
        guard let index = segments.firstIndex(where: { $0.id == id }) else { return 0 }
        switch scope {
        case .one: return 0
        case .sameName:
            guard let name = segments[index].speaker, !name.isEmpty else { return 0 }
            return segments.filter { $0.speaker == name }.count - 1
        case .unnamedAfter: return segments.dropFirst(index + 1).filter { ($0.speaker ?? "").isEmpty }.count
        }
    }

    /// Alle Namen in der Reihenfolge ihres Auftretens.
    static func names(in segments: [Segment]) -> [String] {
        var result: [String] = []
        for case let name? in segments.map(\.speaker) where !name.isEmpty && !result.contains(name) { result.append(name) }
        return result
    }

    /// Gibt den Absätzen ohne Namen ab `id` abwechselnd die beiden bekannten Namen, beginnend mit dem, der davor nicht sprach.
    /// Schon vergebene Namen bleiben. `nil`, wenn es nicht genau zwei Personen gibt oder davor niemand benannt ist.
    static func alternating(from id: UUID, in segments: [Segment]) -> [Segment]? {
        let names = Self.names(in: segments)
        guard names.count == 2, let index = segments.firstIndex(where: { $0.id == id }), (segments[index].speaker ?? "").isEmpty,
              var last = segments[..<index].last(where: { !($0.speaker ?? "").isEmpty })?.speaker else { return nil }
        var result = segments
        for i in index..<result.count {
            if let name = result[i].speaker, !name.isEmpty { last = name; continue }
            last = last == names[0] ? names[1] : names[0]
            result[i].speaker = last
        }
        return result
    }

    /// Wer im Wechsel vorgeschlagen wurde, liegt nach einem ausgelassenen Wechsel durchgehend falsch: vertauscht die beiden Namen nach `id`,
    /// aber nur an den noch ungeprüften Absätzen `ids`. `nil`, wenn es nicht genau zwei Personen gibt oder dahinter nichts zu tauschen ist.
    static func swapped(after id: UUID, among ids: Set<UUID>, in segments: [Segment]) -> [Segment]? {
        let names = Self.names(in: segments)
        guard names.count == 2, let index = segments.firstIndex(where: { $0.id == id }) else { return nil }
        var result = segments
        var hasChanged = false
        for i in result.indices.dropFirst(index + 1) where ids.contains(result[i].id) {
            guard let name = result[i].speaker, !name.isEmpty else { continue }
            result[i].speaker = name == names[0] ? names[1] : names[0]
            hasChanged = true
        }
        return hasChanged ? result : nil
    }

    /// Absätze, über die gewischt wurde. Sind darunter welche ohne Namen, gelten nur diese; vergebene Namen bleiben dann stehen.
    static func touched(from: Double, to: Double, in segments: [Segment]) -> [UUID] {
        let start = min(from, to), end = max(from, to)
        let inside = segments.filter { $0.end > start && $0.start < end }
        let open = inside.filter { ($0.speaker ?? "").isEmpty }
        return (open.isEmpty ? inside : open).map(\.id)
    }

    static func assign(_ name: String, to ids: [UUID], in segments: [Segment]) -> [Segment] {
        let chosen = Set(ids)
        return segments.map { segment in
            guard chosen.contains(segment.id) else { return segment }
            var named = segment
            named.speaker = name
            return named
        }
    }

    static func assign(_ name: String?, to id: UUID, scope: SpeakerScope, in segments: [Segment]) -> [Segment] {
        guard let index = segments.firstIndex(where: { $0.id == id }) else { return segments }
        var result = segments
        let old = segments[index].speaker
        result[index].speaker = name
        switch scope {
        case .one: break
        case .sameName:
            guard let old, !old.isEmpty else { break }
            for i in result.indices where result[i].speaker == old { result[i].speaker = name }
        case .unnamedAfter:
            for i in result.indices.dropFirst(index + 1) where (result[i].speaker ?? "").isEmpty { result[i].speaker = name }
        }
        return result
    }
}

/// Zeitangaben wie „12:02“ oder „1:31:20“.
enum TimeText {
    static func clock(_ seconds: Double) -> String {
        let total = max(0, Int(seconds.rounded(.down)))
        let h = total / 3600, m = (total % 3600) / 60, s = total % 60
        return h > 0 ? String(format: "%d:%02d:%02d", h, m, s) : String(format: "%02d:%02d", m, s)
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
                                time: 0, snippet: source.segments.first.map { opening($0.text) } ?? ""))
            } else if !found, let index = source.segments.firstIndex(where: {
                $0.speaker.map(Speaker.display)?.range(of: needle, options: [.caseInsensitive, .diacriticInsensitive]) != nil
            }) {
                // Ein Sprecher heißt so: seine erste Stelle zeigen.
                let segment = source.segments[index]
                hits.append(Hit(conversationID: source.id, title: source.title, segmentIndex: index,
                                time: segment.start, snippet: opening(segment.text)))
            }
        }
        return hits
    }

    /// Anfang eines Absatzes, an einer Wortgrenze gekürzt.
    static func opening(_ text: String, limit: Int = 80) -> String {
        guard text.count > limit else { return text }
        let cut = text.prefix(limit)
        return (cut.lastIndex(of: " ").map { String(cut[..<$0]) } ?? String(cut)) + " …"
    }

    /// Ganze Sätze vom Anfang, so viele hineinpassen. Ist schon der erste zu lang, an einer Wortgrenze gekürzt.
    static func sentences(_ text: String, limit: Int) -> String {
        guard text.count > limit else { return text }
        var end: String.Index?
        var index = text.startIndex
        let last = text.index(text.startIndex, offsetBy: limit)
        while index < last {
            let next = text.index(after: index)
            if ".!?".contains(text[index]), next < text.endIndex, text[next] == " ", text.distance(from: text.startIndex, to: index) > 14 {
                end = next
            }
            index = next
        }
        return end.map { String(text[..<$0]) } ?? opening(text, limit: limit)
    }

    /// Der erste Satz. Ein Punkt ganz am Anfang („Dr. …“) beendet ihn nicht; ohne Satzende ist es der ganze Text.
    static func firstSentence(_ text: String) -> String {
        var index = text.startIndex
        var count = 0
        while index < text.endIndex {
            let next = text.index(after: index)
            if count > 14, ".!?".contains(text[index]), next < text.endIndex, text[next] == " " { return String(text[..<next]) }
            index = next
            count += 1
        }
        return text
    }

    /// Wie `sentences`, aber ein langer erster Satz bleibt ganz. Nur wo die Erkennung gar kein Satzende gesetzt hat, wird ein sehr langer
    /// Absatz (`most`) an einer Wortgrenze gekürzt.
    static func wholeSentences(_ text: String, limit: Int, most: Int = 400) -> String {
        let short = sentences(text, limit: limit)
        if text.hasPrefix(short) { return short }
        return opening(firstSentence(text), limit: most)
    }

    /// Satzstück um den Treffer, höchstens etwa 40 Zeichen davor und 60 danach, an Wortgrenzen.
    static func snippet(_ text: String, around range: Range<String.Index>) -> String {
        var start = text.index(range.lowerBound, offsetBy: -40, limitedBy: text.startIndex) ?? text.startIndex
        // Fehlen nur wenige Zeichen bis zum Anfang, den ganzen Anfang zeigen.
        if text.distance(from: text.startIndex, to: start) <= 20 { start = text.startIndex }
        let end = text.index(range.upperBound, offsetBy: 60, limitedBy: text.endIndex) ?? text.endIndex
        var from = start, to = end
        if from > text.startIndex, let space = text[from..<range.lowerBound].firstIndex(of: " ") { from = text.index(after: space) }
        if to < text.endIndex, let space = text[range.upperBound..<to].lastIndex(of: " ") { to = space }
        var piece = String(text[from..<to]).trimmingCharacters(in: .whitespaces)
        if start > text.startIndex { piece = "… " + piece }
        if end < text.endIndex { piece += " …" }
        return piece
    }
}

/// Gratis: unbegrenzt lange Aufnahmen, aber höchstens `freePerWeek` neue Gespräche je Kalenderwoche.
/// Die allererste Aufnahme ist immer möglich (Messlatte A1: erstes Ergebnis vor der Bezahlseite).
enum Allowance {
    static let freePerWeek = 3

    static func usedThisWeek(_ dates: [Date], now: Date = .now, calendar: Calendar = TextLanguage.calendar) -> Int {
        dates.filter { calendar.isDate($0, equalTo: now, toGranularity: .weekOfYear) }.count
    }

    static func canRecord(dates: [Date], hasAccess: Bool, now: Date = .now, calendar: Calendar = TextLanguage.calendar) -> Bool {
        hasAccess || dates.isEmpty || usedThisWeek(dates, now: now, calendar: calendar) < freePerWeek
    }

    static func leftThisWeek(dates: [Date], now: Date = .now, calendar: Calendar = TextLanguage.calendar) -> Int {
        max(0, freePerWeek - usedThisWeek(dates, now: now, calendar: calendar))
    }
}

extension Allowance {
    /// Jede Aufnahme zählt für ihre Woche, auch wenn das Gespräch danach gelöscht wird. Gemerkt wird nur der Zeitpunkt.
    static let logKey = "wortlaut.recordedAt"

    static func note(_ date: Date, defaults: UserDefaults = .standard) {
        let limit = date.addingTimeInterval(-14 * 86_400)
        // Dieselbe Aufnahme zählt nur einmal, auch wenn sie erst beim zweiten Versuch oder nach einem Absturz gespeichert wird.
        let kept = logged(defaults: defaults).filter { $0 > limit && abs($0.timeIntervalSince(date)) >= 1 }
        defaults.set((kept + [date]).map(\.timeIntervalSince1970), forKey: logKey)
    }

    static func logged(defaults: UserDefaults = .standard) -> [Date] {
        ((defaults.array(forKey: logKey) as? [Double]) ?? []).map(Date.init(timeIntervalSince1970:))
    }

    /// Vorhandene Gespräche und gemerkte Aufnahmen zusammen, jede nur einmal.
    static func counted(_ conversations: [Date], logged: [Date]) -> [Date] {
        logged + conversations.filter { date in !logged.contains { abs($0.timeIntervalSince(date)) < 1 } }
    }
}
