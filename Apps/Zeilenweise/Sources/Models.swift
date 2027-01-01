import CryptoKit
import Foundation
import SwiftData
import UIKit

/// Ergebnis der KI (Schema `proxy/src/recipes/zeilenweise.ts`). Fehlende Felder werden still mit leeren Werten gefüllt,
/// damit eine halbe Antwort nie die ganze Lesung kostet.
struct HandwritingReading: Codable, Equatable {
    var isHandwriting: Bool
    var script: String
    var sourceLanguage: String
    var documentKind: String
    var approximateYear: String
    var title: String
    var lines: [ReadLine]
    var people: [Person]
    var events: [LifeEvent]
    var terms: [Term]
    var summary: String
    var note: String

    enum CodingKeys: String, CodingKey {
        case isHandwriting = "is_handwriting", script, sourceLanguage = "source_language", documentKind = "document_kind"
        case approximateYear = "approximate_year", title, lines, people, events, terms, summary, note
    }

    init(from decoder: Decoder) throws {
        let c = try decoder.container(keyedBy: CodingKeys.self)
        isHandwriting = (try? c.decodeIfPresent(Bool.self, forKey: .isHandwriting)) ?? true
        script = (try? c.decodeIfPresent(String.self, forKey: .script)) ?? "unknown"
        sourceLanguage = (try? c.decodeIfPresent(String.self, forKey: .sourceLanguage)) ?? ""
        documentKind = (try? c.decodeIfPresent(String.self, forKey: .documentKind)) ?? "other"
        approximateYear = (try? c.decodeIfPresent(String.self, forKey: .approximateYear)) ?? ""
        title = (try? c.decodeIfPresent(String.self, forKey: .title)) ?? ""
        lines = LineGeometry.repaired(Self.numbered((try? c.decodeIfPresent([ReadLine].self, forKey: .lines)) ?? []))
        people = (try? c.decodeIfPresent([Person].self, forKey: .people)) ?? []
        events = (try? c.decodeIfPresent([LifeEvent].self, forKey: .events)) ?? []
        terms = (try? c.decodeIfPresent([Term].self, forKey: .terms)) ?? []
        summary = (try? c.decodeIfPresent(String.self, forKey: .summary)) ?? ""
        note = (try? c.decodeIfPresent(String.self, forKey: .note)) ?? ""
    }

    private static func numbered(_ lines: [ReadLine]) -> [ReadLine] {
        var seen: [String: Int] = [:]
        return lines.map { line in
            var out = line
            out.copy = seen["\(line.page)-\(line.line)", default: 0]
            seen["\(line.page)-\(line.line)"] = out.copy + 1
            return out
        }
    }

    /// Prüfsumme der Lesung: Dieselbe Seite aus dem Zwischenspeicher zählt nur einmal.
    var fingerprint: String {
        let encoder = JSONEncoder()
        encoder.outputFormatting = .sortedKeys
        let data = (try? encoder.encode(self)) ?? Data()
        return SHA256.hash(data: data).prefix(12).map { String(format: "%02x", $0) }.joined()
    }

    /// Brauchbar, wenn mindestens ein Wort gelesen wurde. Eine Seite nur aus Lücken kostet keine Gratis-Seite.
    var isUsable: Bool { lines.contains { Words.isReadable($0.original) || Words.isReadable($0.modern) } }

    /// Schrift ist da, aber kein einziges Wort war zu lesen.
    var isUnreadable: Bool { !isUsable && lines.contains { !$0.original.isEmpty || !$0.modern.isEmpty || $0.legibility == .illegible } }

    var pageCount: Int { max(1, lines.map(\.page).max() ?? 1) }

    /// Wichtigste Person (für den Reiter in der Mappe): erste sicher gelesene, sonst die erste, sonst leer.
    var mainPerson: String { Person.main(people) }

    /// Name der Schrift zum Anzeigen, z. B. „Kurrent“.
    var scriptName: String { T("script.\(Self.scripts.contains(script) ? script : "unknown")") }
    static let scripts = ["kurrent", "suetterlin", "kanzlei", "latin_cursive", "modern_cursive", "print", "mixed", "unknown"]
}

enum Legibility: String, Codable {
    case sure, unsure, illegible
}

struct ReadLine: Codable, Equatable, Identifiable {
    var page: Int
    var line: Int
    /// Lage der Zeile im Foto der Seite (Anteil 0…1 der Bildhöhe).
    var top: Double
    var bottom: Double
    /// Linker und rechter Rand der Zeile (Anteil der Bildbreite): bei Spalten nur die eigene. `nil` bei älteren Lesungen.
    var left: Double?
    var right: Double?
    var original: String
    var modern: String
    var translation: String
    var legibility: Legibility
    var uncertainWords: [UncertainWord]

    /// Nennt die KI eine Zeilennummer zweimal (z. B. eine Randnotiz), bekommt die zweite Zeile hier eine Nummer, damit Änderungen
    /// nie beide treffen. Wird nicht gespeichert, sondern beim Lesen aus der Reihenfolge bestimmt.
    var copy = 0

    var id: String { copy == 0 ? "\(page)-\(line)" : "\(page)-\(line)-\(copy)" }

    enum CodingKeys: String, CodingKey {
        case page, line, top, bottom, left, right, original, modern, translation, legibility, uncertainWords = "uncertain_words"
    }

    init(page: Int, line: Int, top: Double, bottom: Double, original: String, modern: String, translation: String,
         legibility: Legibility, uncertainWords: [UncertainWord] = [], left: Double? = nil, right: Double? = nil) {
        self.left = left; self.right = right
        self.page = page; self.line = line; self.top = top; self.bottom = bottom; self.original = original
        self.modern = modern; self.translation = translation; self.legibility = legibility; self.uncertainWords = uncertainWords
    }

    init(from decoder: Decoder) throws {
        let c = try decoder.container(keyedBy: CodingKeys.self)
        // Zahlen kommen manchmal als 1.0: als Kommazahl lesen und runden.
        page = max(1, Int(((try? c.decodeIfPresent(Double.self, forKey: .page)) ?? 1).rounded()))
        line = max(1, Int(((try? c.decodeIfPresent(Double.self, forKey: .line)) ?? 1).rounded()))
        let rawTop = (try? c.decodeIfPresent(Double.self, forKey: .top)) ?? 0
        let rawBottom = (try? c.decodeIfPresent(Double.self, forKey: .bottom)) ?? 0
        (top, bottom) = LineGeometry.clamp(top: rawTop, bottom: rawBottom)
        left = (try? c.decodeIfPresent(Double.self, forKey: .left)) ?? nil
        right = (try? c.decodeIfPresent(Double.self, forKey: .right)) ?? nil
        original = (try? c.decodeIfPresent(String.self, forKey: .original)) ?? ""
        modern = (try? c.decodeIfPresent(String.self, forKey: .modern)) ?? ""
        translation = (try? c.decodeIfPresent(String.self, forKey: .translation)) ?? ""
        legibility = (try? c.decodeIfPresent(Legibility.self, forKey: .legibility)) ?? .unsure
        uncertainWords = (try? c.decodeIfPresent([UncertainWord].self, forKey: .uncertainWords)) ?? []
    }
}

extension ReadLine {
    /// Teil der Breite, in dem die Zeile steht, mit etwas Rand; `nil`, wenn die Auswertung keinen brauchbaren nennt.
    var span: ClosedRange<Double>? {
        guard let left, let right, left.isFinite, right.isFinite else { return nil }
        let from = max(0, min(left, right) - 0.01), to = min(1, max(left, right) + 0.01)
        return to - from >= 0.05 ? from...to : nil
    }
}

struct UncertainWord: Codable, Equatable, Identifiable {
    var text: String
    var readings: [WordReading]
    var term: String
    /// Genaue Stelle in Abschrift und heutiger Schreibweise (seit Rezept-Fassung 2; leer bei älteren Lesungen).
    var textOriginal = ""
    var nthOriginal = 1
    var textModern = ""
    var nthModern = 1
    var id: String { "\(text)|\(nthOriginal)" }

    init(text: String, readings: [WordReading], term: String, textOriginal: String = "", nthOriginal: Int = 1,
         textModern: String = "", nthModern: Int = 1) {
        self.text = text; self.readings = readings; self.term = term
        self.textOriginal = textOriginal; self.nthOriginal = nthOriginal; self.textModern = textModern; self.nthModern = nthModern
    }

    enum CodingKeys: String, CodingKey {
        case text, readings, term, textOriginal = "text_original", nthOriginal = "nth_original"
        case textModern = "text_modern", nthModern = "nth_modern"
    }

    /// Das Wort, wie es in der Abschrift steht.
    func placeInOriginal(of line: ReadLine) -> String { textOriginal.isEmpty ? text : textOriginal }

    /// Das Wort, wie es in der heutigen Zeile steht. Ältere Lesungen nennen es nicht eigens: Dann gilt dasselbe Wort oder,
    /// bei gleich vielen Wörtern, das Wort an derselben Stelle.
    func placeInModern(of line: ReadLine) -> String {
        if !textModern.isEmpty { return textModern }
        if Words.contains(text, in: line.modern) { return text }
        let old = Words.tokens(line.original), new = Words.tokens(line.modern)
        if old.count == new.count, let index = old.firstIndex(where: { Words.bare($0) == text }) { return Words.bare(new[index]) }
        return text
    }

    /// Ist das die zuerst gelesene Fassung des Worts?
    func isFirstReading(_ pick: String, in line: ReadLine) -> Bool { pick == text || pick == placeInOriginal(of: line) }

    /// Heutige Schreibweise einer gewählten Lesart.
    func modern(for pick: String, in line: ReadLine) -> String {
        if isFirstReading(pick, in: line) { return placeInModern(of: line) }
        guard let own = readings.first(where: { $0.text == pick })?.modern, !own.isEmpty else { return pick }
        return own
    }

    /// Lesarten zur Auswahl. Das zuerst gelesene Wort steht immer dabei, auch wenn die KI es nicht unter den Lesarten nennt.
    func options(in line: ReadLine, chosen: String?) -> [WordReading] {
        var list = readings
        if !list.contains(where: { isFirstReading($0.text, in: line) }) {
            list.insert(WordReading(text: placeInOriginal(of: line), confidence: "first"), at: 0)
        }
        if let chosen, !list.contains(where: { $0.text == chosen }), !isFirstReading(chosen, in: line) {
            list.append(WordReading(text: chosen, confidence: "own"))
        }
        return list
    }

    init(from decoder: Decoder) throws {
        let c = try decoder.container(keyedBy: CodingKeys.self)
        text = (try? c.decodeIfPresent(String.self, forKey: .text)) ?? ""
        readings = (try? c.decodeIfPresent([WordReading].self, forKey: .readings)) ?? []
        term = (try? c.decodeIfPresent(String.self, forKey: .term)) ?? ""
        textOriginal = (try? c.decodeIfPresent(String.self, forKey: .textOriginal)) ?? ""
        textModern = (try? c.decodeIfPresent(String.self, forKey: .textModern)) ?? ""
        nthOriginal = LineGeometry.count((try? c.decodeIfPresent(Double.self, forKey: .nthOriginal)) ?? 1)
        nthModern = LineGeometry.count((try? c.decodeIfPresent(Double.self, forKey: .nthModern)) ?? 1)
    }
}

struct WordReading: Codable, Equatable, Identifiable {
    var text: String
    var confidence: String
    /// Dieselbe Lesart in heutiger Schreibweise (seit Rezept-Fassung 2).
    var modern: String? = nil
    var id: String { text }
}

struct Person: Codable, Equatable, Identifiable {
    var name: String
    var role: String
    var uncertain: Bool
    var id: String { name + role }

    /// Wichtigste Person: erste sicher gelesene, sonst die erste, sonst leer.
    static func main(_ people: [Person]) -> String {
        (people.first { !$0.uncertain && !$0.name.isEmpty } ?? people.first)?.name ?? ""
    }
}

struct LifeEvent: Codable, Equatable, Identifiable {
    var kind: String
    var person: String
    var date: String
    var place: String
    var quote: String
    var uncertain: Bool
    /// Zeile, aus der das Ereignis stammt (seit Rezept-Fassung 2; 0 = unbekannt).
    var page = 0
    var line = 0
    var id: String { kind + person + date + place }

    init(kind: String, person: String, date: String, place: String, quote: String, uncertain: Bool, page: Int = 0, line: Int = 0) {
        self.kind = kind; self.person = person; self.date = date; self.place = place; self.quote = quote
        self.uncertain = uncertain; self.page = page; self.line = line
    }

    enum CodingKeys: String, CodingKey { case kind, person, date, place, quote, uncertain, page, line }

    init(from decoder: Decoder) throws {
        let c = try decoder.container(keyedBy: CodingKeys.self)
        kind = (try? c.decodeIfPresent(String.self, forKey: .kind)) ?? "other"
        person = (try? c.decodeIfPresent(String.self, forKey: .person)) ?? ""
        date = (try? c.decodeIfPresent(String.self, forKey: .date)) ?? ""
        place = (try? c.decodeIfPresent(String.self, forKey: .place)) ?? ""
        quote = (try? c.decodeIfPresent(String.self, forKey: .quote)) ?? ""
        uncertain = (try? c.decodeIfPresent(Bool.self, forKey: .uncertain)) ?? true
        page = LineGeometry.count((try? c.decodeIfPresent(Double.self, forKey: .page)) ?? 0)
        line = LineGeometry.count((try? c.decodeIfPresent(Double.self, forKey: .line)) ?? 0)
    }

    var label: String {
        T("event.\(["birth", "baptism", "marriage", "death", "burial", "residence", "occupation"].contains(kind) ? kind : "other")")
    }

    /// Datum zum Anzeigen: „1843-03-14“ → „14. März 1843“; Teilangaben bleiben, wie sie sind.
    var displayDate: String { Genealogy.displayDate(date) }
}

struct Term: Codable, Equatable, Identifiable {
    var term: String
    var meaning: String
    var id: String { term }
}

enum LineGeometry {
    /// Ganze Zahl aus der Antwort der KI (kommt manchmal als 1.0 oder unbrauchbar).
    static func count(_ value: Double) -> Int { value.isFinite ? Int(min(max(value, 0), 9999).rounded()) : 0 }

    /// Verschiebung so begrenzen, dass der Streifen im Bild bleibt.
    static func limited(offset: Double, top: Double, bottom: Double) -> Double {
        min(max(offset.isFinite ? offset : 0, -top), max(-top, 1 - bottom))
    }

    /// Bringt die Lage in 0…1 und sorgt für eine Mindesthöhe, damit nie ein leerer Streifen entsteht.
    static func clamp(top: Double, bottom: Double) -> (Double, Double) {
        var t = min(max(top.isFinite ? top : 0, 0), 1)
        var b = min(max(bottom.isFinite ? bottom : 0, 0), 1)
        if b < t { swap(&t, &b) }
        if b - t < 0.02 {
            let mid = (t + b) / 2
            t = max(0, mid - 0.03)
            b = min(1, mid + 0.03)
        }
        return (t, b)
    }

    /// Rand über und unter einer Zeile, wenn sich die Tinte nicht sicher abhebt und zum Suchen der Wörter: ein Zehntel ihrer Höhe.
    static func margin(top: Double, bottom: Double) -> Double { min(0.012, max(0.004, 0.1 * (bottom - top))) }

    /// Höhe eines Streifens in Zeilenhöhen: genug für Ober- und Unterlängen. Nur ungewöhnlich lange Striche machen ihn höher.
    static let windowHeight = 1.4

    /// Ausschnitt um die Tinte: mindestens `least` hoch, die Tinte in der Mitte, nie über das Bild (0 bis `limit`) hinaus.
    static func window(from: Double, to: Double, least: Double, limit: Double) -> ClosedRange<Double> {
        let middle = (from + to) / 2
        let high = min(limit, max(to - from, least))
        let top = min(limit - high, max(0, middle - high / 2))
        return top...(top + high)
    }

    /// Breite geteilt durch Höhe des Streifens, aus der Größe des Fotos. So steht die Höhe fast jeder Zeile fest, bevor das
    /// Foto geschnitten ist, und beim Lesen rückt kaum etwas nach.
    static func aspect(of page: CGSize, top: Double, bottom: Double) -> CGFloat {
        let height = CGFloat(min(1, windowHeight * (bottom - top))) * page.height
        return page.width > 0 && height > 0 ? page.width / height : 14
    }

    /// Nennt die Auswertung keine Lage (oben und unten 0)? `clamp` macht daraus den schmalen Streifen am oberen Rand.
    private static func isMissing(_ line: ReadLine) -> Bool { line.top <= 0.0001 && line.bottom <= 0.0301 }

    /// Ersatzweg für den Zeilenschnitt: Fehlen die Zeilenkoordinaten einer Seite ganz oder überwiegend, werden die Zeilen gleichmäßig
    /// über die Seite verteilt. Fehlen einzelne, kommen sie zwischen ihre Nachbarn. Genannte Lagen bleiben, wie sie sind.
    static func repaired(_ lines: [ReadLine]) -> [ReadLine] {
        var out = lines
        for page in Set(lines.map(\.page)) {
            let own = lines.indices.filter { lines[$0].page == page }
            var missing = Set(own.filter { isMissing(lines[$0]) })
            // Eine einzelne erste Zeile ganz oben kann wirklich dort stehen.
            if missing.count == 1, own.count > 1, missing.first == own.first { missing = [] }
            let middles = Set(own.map { Int(((lines[$0].top + lines[$0].bottom) * 500).rounded()) })
            if missing.count * 2 > own.count || (own.count > 2 && middles.count == 1) {
                spread(own, from: 0.04, to: 0.97, in: &out)
                continue
            }
            guard !missing.isEmpty else { continue }
            let known = own.filter { !missing.contains($0) }
            let usual = known.reduce(0) { $0 + lines[$1].bottom - lines[$1].top } / Double(max(1, known.count))
            var place = 0
            while place < own.count {
                guard missing.contains(own[place]) else { place += 1; continue }
                var end = place
                while end < own.count, missing.contains(own[end]) { end += 1 }
                let need = usual * Double(end - place)
                let before = place > 0 ? out[own[place - 1]].bottom : nil
                let after = end < own.count ? lines[own[end]].top : nil
                var from = before ?? max(0, (after ?? 1) - need)
                var to = after ?? min(1, from + need)
                // Kein Platz zwischen den Nachbarn: übliche Zeilenhöhe um die Mitte.
                if to - from < 0.3 * need {
                    let middle = (from + to) / 2
                    from = max(0, middle - need / 2)
                    to = min(1, middle + need / 2)
                }
                spread(Array(own[place..<end]), from: from, to: to, in: &out)
                place = end
            }
        }
        return out
    }

    private static func spread(_ indices: [Int], from: Double, to: Double, in lines: inout [ReadLine]) {
        let step = (to - from) / Double(max(1, indices.count))
        for (place, index) in indices.enumerated() {
            lines[index].top = from + Double(place) * step
            lines[index].bottom = from + Double(place + 1) * step
        }
    }

    /// Schneidet den Streifen einer Zeile aus dem Foto der Seite (mit etwas Rand oben und unten).
    static func strip(of image: UIImage, top: Double, bottom: Double, margin rand: Double? = nil) -> UIImage? {
        let upright = upright(image)
        let margin = rand ?? Self.margin(top: top, bottom: bottom)
        guard let cg = upright.cgImage else { return nil }
        let height = Double(cg.height)
        let y0 = max(0, (top - margin) * height)
        let y1 = min(height, (bottom + margin) * height)
        guard y1 - y0 >= 2 else { return nil }
        let rect = CGRect(x: 0, y: y0, width: Double(cg.width), height: y1 - y0).integral
        guard let cut = cg.cropping(to: rect) else { return nil }
        return UIImage(cgImage: cut, scale: upright.scale, orientation: .up)
    }

    /// Kamerafotos tragen ihre Drehung als Merkmal; zum Ausschneiden wird das Bild aufrecht gezeichnet.
    static func upright(_ image: UIImage) -> UIImage {
        guard image.imageOrientation != .up else { return image }
        let format = UIGraphicsImageRendererFormat()
        format.scale = image.scale
        return UIGraphicsImageRenderer(size: image.size, format: format).image { _ in
            image.draw(in: CGRect(origin: .zero, size: image.size))
        }
    }
}

enum Genealogy {
    private static let calendar = Calendar(identifier: .gregorian)

    /// „1843-03-14“ → langes Datum in der Sprache der App, „1843-03“ → „März 1843“; „1868“ oder „um 1870“ bleiben stehen.
    static func displayDate(_ raw: String) -> String {
        let parts = raw.split(separator: "-", omittingEmptySubsequences: false)
        guard let first = parts.first, first.count == 4, first.allSatisfy(\.isNumber) else { return raw }
        if parts.count == 2, let y = Int(first), let m = Int(parts[1]), (1...12).contains(m), y > 0,
           let date = calendar.date(from: DateComponents(year: y, month: m, day: 1)) { return date.longMonth }
        // Der 29. Februar 1700 stand im alten (julianischen) Kalender und ist kein Lesefehler. Nur Jahrhunderte weichen ab; in anderen
        // Schaltjahren träfe das Ersetzen von „28“ auch die Jahreszahl (1828).
        if parts.count == 3, let y = Int(first), y > 0, y % 100 == 0, Int(parts[1]) == 2, Int(parts[2]) == 29,
           let eve = calendar.date(from: DateComponents(year: y, month: 2, day: 28)) {
            return eve.longDay.replacingOccurrences(of: "28", with: "29")
        }
        guard parts.count == 3, let y = Int(parts[0]), let m = Int(parts[1]), let d = Int(parts[2]),
              let date = calendar.date(from: DateComponents(year: y, month: m, day: d)),
              // Verlesene Tage wie der 30. Februar bleiben stehen, statt still auf den 2. März zu rutschen.
              calendar.component(.day, from: date) == d, calendar.component(.month, from: date) == m else { return raw }
        return date.longDay
    }

    /// Gleiche Person: Alle Wörter des einen Namens stehen als ganze Wörter im anderen. „Anna“ passt zu „Anna Petersen“, nie zu
    /// „Johanna Petersen“; „J. F. Hansen“ und „Johann Friedrich Hansen“ gelten nicht als gleich (kein Raten).
    static func matches(_ person: String, _ key: String) -> Bool {
        func words(_ name: String) -> Set<String> { Set(Words.tokens(name.lowercased()).map(Words.bare).filter { !$0.isEmpty }) }
        let a = words(person), b = words(key)
        guard !a.isEmpty, !b.isEmpty else { return false }
        return a.isSubset(of: b) || b.isSubset(of: a)
    }
}

/// Eine gespeicherte Lesung in der Mappe. Fotos und Lesung bleiben nur auf diesem iPhone.
@Model
final class SavedDocument {
    var createdAt: Date
    var title: String
    /// Reiter in der Mappe (Person), änderbar.
    var person: String
    var readingData: Data
    @Attribute(.externalStorage) var pagesData: [Data]
    /// Zuletzt gelesene Zeile und ihre Seite (für „Weiterlesen ab Zeile …“).
    var lastLine: Int
    var lastPage: Int = 1
    var lastOpened: Date
    var targetLanguage: String
    /// Gewählte Lesarten aus älteren Fassungen der App (vor `editsData`): "<seite>-<zeile>|<wort>" → gewählter Text.
    var chosenReadings: [String: String]
    /// Alle Änderungen des Nutzers (`PageEdits` als JSON); `nil` bei Seiten aus älteren Fassungen.
    var editsData: Data? = nil
    /// Sprache, in der die Übersetzung gerade gezeigt wird; leer = heutige Schreibweise, `nil` = noch nichts gewählt.
    var shownLanguage: String? = nil
    /// Kennung des mitgelieferten Beispiels (`Samples`), leer bei eigenen Seiten. So steht ein Beispiel nie als eigene Seite da.
    var sampleID: String = ""

    init(reading: HandwritingReading, pages: [Data], targetLanguage: String, edits: PageEdits = PageEdits()) {
        createdAt = .now
        lastOpened = .now
        let text = PageText(reading, edits: edits, baseLanguage: targetLanguage)
        title = reading.title.isEmpty ? T("doc.untitled") : text.renamed(reading.title)
        person = text.mainPerson
        readingData = (try? JSONEncoder().encode(reading)) ?? Data()
        pagesData = pages
        lastLine = 1
        self.targetLanguage = targetLanguage
        chosenReadings = edits.chosen
        editsData = try? JSONEncoder().encode(edits)
    }

    var edits: PageEdits {
        if let editsData, let saved = try? JSONDecoder().decode(PageEdits.self, from: editsData) { return saved }
        var old = PageEdits()
        old.chosen = chosenReadings
        return old
    }

    /// Lesung mit allen Änderungen.
    var page: PageText? { reading.map { PageText($0, edits: edits, baseLanguage: targetLanguage) } }

    /// Änderungen sichern. Titel und Person der Mappe ziehen mit, solange der Nutzer sie nicht selbst anders benannt hat.
    func apply(_ edits: PageEdits) {
        if let before = page {
            let after = PageText(before.reading, edits: edits, baseLanguage: targetLanguage)
            if person == before.mainPerson { person = after.mainPerson }
            if title == before.renamed(before.reading.title) { title = after.renamed(before.reading.title) }
        }
        chosenReadings = edits.chosen
        editsData = try? JSONEncoder().encode(edits)
    }

    /// Kennung der zuletzt gelesenen Zeile.
    var lastLineID: String { "\(lastPage)-\(lastLine)" }

    /// Die Zeile, an der es weitergeht (gibt es sie nicht mehr, die nächste danach, sonst die letzte).
    static func current(in lines: [ReadLine], page: Int, line: Int) -> ReadLine? {
        lines.first { $0.page == page && $0.line >= line } ?? lines.first { $0.page > page } ?? lines.last
    }

    var reading: HandwritingReading? { try? JSONDecoder().decode(HandwritingReading.self, from: readingData) }

    var images: [UIImage] { pagesData.compactMap(UIImage.init(data:)) }

    /// Aus der Mappe gelöscht; ihre Angaben lassen sich dann nicht mehr lesen.
    var isGone: Bool { isDeleted || modelContext == nil }
}
