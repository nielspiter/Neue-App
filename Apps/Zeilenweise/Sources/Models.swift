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
        lines = (try? c.decodeIfPresent([ReadLine].self, forKey: .lines)) ?? []
        people = (try? c.decodeIfPresent([Person].self, forKey: .people)) ?? []
        events = (try? c.decodeIfPresent([LifeEvent].self, forKey: .events)) ?? []
        terms = (try? c.decodeIfPresent([Term].self, forKey: .terms)) ?? []
        summary = (try? c.decodeIfPresent(String.self, forKey: .summary)) ?? ""
        note = (try? c.decodeIfPresent(String.self, forKey: .note)) ?? ""
    }

    /// Brauchbar, wenn mindestens eine Zeile gelesen wurde. Sonst kostet die Seite keine Gratis-Seite.
    var isUsable: Bool { lines.contains { !$0.original.isEmpty || !$0.modern.isEmpty } }

    var pageCount: Int { max(1, lines.map(\.page).max() ?? 1) }

    /// Anzahl Zeilen je Lesbarkeit (für das Lineal und seine Legende).
    var counts: (sure: Int, unsure: Int, illegible: Int) {
        (lines.filter { $0.legibility == .sure }.count,
         lines.filter { $0.legibility == .unsure }.count,
         lines.filter { $0.legibility == .illegible }.count)
    }

    /// Wichtigste Person (für den Reiter in der Mappe): erste sicher gelesene, sonst die erste, sonst leer.
    var mainPerson: String {
        (people.first { !$0.uncertain && !$0.name.isEmpty } ?? people.first)?.name ?? ""
    }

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
    var original: String
    var modern: String
    var translation: String
    var legibility: Legibility
    var uncertainWords: [UncertainWord]

    var id: String { "\(page)-\(line)" }

    enum CodingKeys: String, CodingKey {
        case page, line, top, bottom, original, modern, translation, legibility, uncertainWords = "uncertain_words"
    }

    init(page: Int, line: Int, top: Double, bottom: Double, original: String, modern: String, translation: String,
         legibility: Legibility, uncertainWords: [UncertainWord] = []) {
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
        original = (try? c.decodeIfPresent(String.self, forKey: .original)) ?? ""
        modern = (try? c.decodeIfPresent(String.self, forKey: .modern)) ?? ""
        translation = (try? c.decodeIfPresent(String.self, forKey: .translation)) ?? ""
        legibility = (try? c.decodeIfPresent(Legibility.self, forKey: .legibility)) ?? .unsure
        uncertainWords = (try? c.decodeIfPresent([UncertainWord].self, forKey: .uncertainWords)) ?? []
    }
}

struct UncertainWord: Codable, Equatable, Identifiable {
    var text: String
    var readings: [WordReading]
    var term: String
    var id: String { text }

    init(text: String, readings: [WordReading], term: String) {
        self.text = text; self.readings = readings; self.term = term
    }

    enum CodingKeys: String, CodingKey { case text, readings, term }

    init(from decoder: Decoder) throws {
        let c = try decoder.container(keyedBy: CodingKeys.self)
        text = (try? c.decodeIfPresent(String.self, forKey: .text)) ?? ""
        readings = (try? c.decodeIfPresent([WordReading].self, forKey: .readings)) ?? []
        term = (try? c.decodeIfPresent(String.self, forKey: .term)) ?? ""
    }
}

struct WordReading: Codable, Equatable, Identifiable {
    var text: String
    var confidence: String
    var id: String { text }

    /// Balken von 5 Feldern: hoch 4, mittel 3, niedrig 1.
    var bars: Int {
        switch confidence {
        case "high": return 4
        case "medium": return 3
        default: return 1
        }
    }
}

struct Person: Codable, Equatable, Identifiable {
    var name: String
    var role: String
    var uncertain: Bool
    var id: String { name + role }
}

struct LifeEvent: Codable, Equatable, Identifiable {
    var kind: String
    var person: String
    var date: String
    var place: String
    var quote: String
    var uncertain: Bool
    var id: String { kind + person + date + place }

    /// Genealogisches Zeichen statt Symbol im Farbkreis: * Geburt, ~ Taufe, ⚭ Heirat, † Tod, □ Begräbnis.
    var sign: String {
        switch kind {
        case "birth": return "*"
        case "baptism": return "~"
        case "marriage": return "⚭"
        case "death": return "†"
        case "burial": return "□"
        case "residence": return "⌂"
        case "occupation": return "⚒"
        default: return "·"
        }
    }

    var label: String {
        T("event.\(["birth", "baptism", "marriage", "death", "burial", "residence", "occupation"].contains(kind) ? kind : "other")")
    }

    /// Datum zum Anzeigen: „1843-03-14“ → „14.03.1843“; Teilangaben bleiben, wie sie sind.
    var displayDate: String { Genealogy.displayDate(date) }
}

struct Term: Codable, Equatable, Identifiable {
    var term: String
    var meaning: String
    var id: String { term }
}

enum LineGeometry {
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

    /// Schneidet den Streifen einer Zeile aus dem Foto der Seite (mit etwas Rand oben und unten).
    static func strip(of image: UIImage, top: Double, bottom: Double, margin: Double = 0.006) -> UIImage? {
        let upright = upright(image)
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

/// Ein Ereignis mit der Seite, aus der es stammt.
struct EventItem: Identifiable {
    let event: LifeEvent
    let document: SavedDocument
    var id: String { event.id }
}

enum Genealogy {
    /// „1843-03-14“ → Tagesdatum in der Sprache der App; „1868“ oder „um 1870“ bleiben stehen.
    static func displayDate(_ raw: String) -> String {
        let parts = raw.split(separator: "-")
        guard parts.count == 3, let y = Int(parts[0]), let m = Int(parts[1]), let d = Int(parts[2]),
              let date = Calendar(identifier: .gregorian).date(from: DateComponents(year: y, month: m, day: d)) else { return raw }
        return date.shortDay
    }

    /// Ereignisse einer Person aus allen Seiten, ohne Doppelte, nach Datum.
    static func events(of name: String, in documents: [SavedDocument]) -> [EventItem] {
        let key = name.lowercased()
        guard !key.isEmpty else { return [] }
        var seen = Set<String>()
        var out: [EventItem] = []
        for document in documents {
            guard let reading = document.reading else { continue }
            for event in reading.events where Self.matches(event.person, key) {
                let id = event.kind + event.date
                if seen.insert(id).inserted { out.append(EventItem(event: event, document: document)) }
            }
        }
        return out.sorted { $0.event.date < $1.event.date }
    }

    /// Gleiche Person: „Heinrich Hansen“ passt zu „Hansen, Heinrich“ nicht, aber „Johann Friedrich Hansen“ zu „J. F. Hansen“ auch nicht –
    /// darum nur enthalten-in in beide Richtungen, ohne zu raten.
    static func matches(_ person: String, _ key: String) -> Bool {
        let p = person.lowercased()
        guard !p.isEmpty else { return false }
        return p.contains(key) || key.contains(p)
    }

    /// Text für „Liste kopieren“: eine Zeile je Ereignis, Unsicheres mit „?“.
    static func listText(name: String, events: [EventItem]) -> String {
        ([name] + events.map { item in
            let event = item.event
            return "\(event.sign) \(event.displayDate)\(event.uncertain ? " ?" : "") \(event.place) – \(event.label) (\(item.document.title))"
        }).joined(separator: "\n")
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
    /// Zuletzt gelesene Zeile (für „Weiterlesen ab Zeile …“).
    var lastLine: Int
    var lastOpened: Date
    var targetLanguage: String
    /// Gewählte Lesarten: "<seite>-<zeile>|<wort>" → gewählter Text.
    var chosenReadings: [String: String]

    init(reading: HandwritingReading, pages: [Data], targetLanguage: String, chosen: [String: String] = [:]) {
        createdAt = .now
        lastOpened = .now
        title = reading.title.isEmpty ? T("doc.untitled") : reading.title
        person = reading.mainPerson
        readingData = (try? JSONEncoder().encode(reading)) ?? Data()
        pagesData = pages
        lastLine = 1
        self.targetLanguage = targetLanguage
        chosenReadings = chosen
    }

    var reading: HandwritingReading? { try? JSONDecoder().decode(HandwritingReading.self, from: readingData) }

    var images: [UIImage] { pagesData.compactMap(UIImage.init(data:)) }
}

/// Wahl einer Lesart in einer Zeile anwenden: das unsichere Wort im Text durch die gewählte Lesart ersetzen.
enum Readings {
    static func key(_ line: ReadLine, _ word: UncertainWord) -> String { "\(line.id)|\(word.text)" }

    static func apply(_ text: String, line: ReadLine, chosen: [String: String]) -> String {
        var out = text
        for word in line.uncertainWords {
            if let pick = chosen[key(line, word)], !pick.isEmpty, pick != word.text {
                out = out.replacingOccurrences(of: word.text, with: pick)
            }
        }
        return out
    }
}
