import Foundation
import UniformTypeIdentifiers

/// Reviergrenze aus einer KML- oder GPX-Datei. Gelesen wird nur auf dem iPhone, und nichts davon ist gespeichert, bevor es auf der Karte zu sehen war
/// und bestätigt wurde. Eine Datei, die sich nicht ganz lesen lässt, wird abgelehnt statt halb übernommen.
enum BorderFile {
    struct Shape: Equatable {
        var name: String
        var points: [Coord]
        /// Die Fläche hat Löcher. Ein Revier kennt keine: Das steht in der Vorschau dabei.
        var hasHoles = false
    }

    enum Problem: Error, Equatable {
        case unopened, unreadable, noBorder, tooBig

        var text: String {
            switch self {
            case .unopened: return T("file.unopened")
            case .unreadable: return T("draw.file.unreadable")
            case .noBorder: return T("draw.file.noBorder")
            case .tooBig: return T("draw.file.tooBig")
            }
        }
    }

    static let types: [UTType] = [UTType(filenameExtension: "kml"), UTType(filenameExtension: "gpx"), .xml].compactMap { $0 }
    static let maxBytes = 10_000_000
    /// Aufgezeichnete Wege haben Tausende Punkte; für eine Grenze reichen so viele, auf den Meter genau.
    static let maxPoints = 500
    /// Kleiner ist ein Versehen, größer kein Revier.
    static let sizes = 0.1...200_000.0

    /// Die Auswahl kam mit einem Fehler zurück. `nil`: selbst abgebrochen.
    static func pickFailure(_ error: Error) -> String? {
        (error as? CocoaError)?.code == .userCancelled ? nil : Problem.unopened.text
    }

    static func load(_ url: URL) throws -> [Shape] {
        let scoped = url.startAccessingSecurityScopedResource()
        defer { if scoped { url.stopAccessingSecurityScopedResource() } }
        if let size = try? url.resourceValues(forKeys: [.fileSizeKey]).fileSize, size > maxBytes { throw Problem.tooBig }
        guard let data = try? Data(contentsOf: url) else { throw Problem.unopened }
        return try read(data)
    }

    /// Alle Flächen der Datei, die größte zuerst. Ohne gezeichnete Fläche gelten Wege: Wer die Grenze abgeht, zeichnet einen Weg auf.
    static func read(_ data: Data) throws -> [Shape] {
        guard data.count <= maxBytes else { throw Problem.tooBig }
        let reader = Reader(), parser = XMLParser(data: data)
        parser.delegate = reader
        guard parser.parse(), !reader.isBroken, reader.isKnown else { throw Problem.unreadable }
        let source = reader.areas.isEmpty ? reader.lines : reader.areas
        let shapes = source.compactMap { shape -> Shape? in
            var clean = shape
            clean.points = simplified(closed(shape.points))
            return clean.points.count >= 3 && sizes.contains(Geo.hectares(clean.points)) ? clean : nil
        }
        guard !shapes.isEmpty else { throw Problem.noBorder }
        return shapes.sorted { Geo.hectares($0.points) > Geo.hectares($1.points) }
    }

    /// Ohne doppelte Punkte. Der Schlusspunkt fällt weg, wenn er auf dem ersten liegt: Die App schließt die Grenze selbst.
    private static func closed(_ points: [Coord]) -> [Coord] {
        var result: [Coord] = []
        for p in points where result.last != p { result.append(p) }
        while result.count > 1, let first = result.first, let last = result.last, first.distance(to: last) < 1 { result.removeLast() }
        return result
    }

    /// Lässt Punkte weg, die fast auf der Linie zwischen ihren Nachbarn liegen, bis höchstens `maxPoints` übrig sind.
    static func simplified(_ points: [Coord]) -> [Coord] {
        var result = points, tolerance = 1.0
        while result.count > maxPoints {
            result = thinned(points, tolerance: tolerance)
            tolerance *= 2
        }
        return result
    }

    private static func thinned(_ points: [Coord], tolerance: Double) -> [Coord] {
        guard let first = points.first else { return points }
        let perLat = 111_320.0, perLon = perLat * cos(first.lat * .pi / 180), n = points.count
        let xy = points.map { (x: ($0.lon - first.lon) * perLon, y: ($0.lat - first.lat) * perLat) }
        // Der Ring wird am ersten und am fernsten Punkt geteilt; dazwischen das Verfahren von Douglas und Peucker.
        let far = xy.indices.max { hypot(xy[$0].x, xy[$0].y) < hypot(xy[$1].x, xy[$1].y) } ?? 0
        var keep = Set([0, far]), parts = [(from: 0, to: far), (from: far, to: n)]
        while let part = parts.popLast() {
            guard part.to - part.from > 1 else { continue }
            let a = xy[part.from], b = xy[part.to % n]
            let dx = b.x - a.x, dy = b.y - a.y, square = dx * dx + dy * dy
            var worst = 0.0, index = part.from
            for i in (part.from + 1)..<part.to {
                let p = xy[i]
                let share = square > 0 ? min(max(((p.x - a.x) * dx + (p.y - a.y) * dy) / square, 0), 1) : 0
                let away = hypot(p.x - a.x - share * dx, p.y - a.y - share * dy)
                if away > worst { worst = away; index = i }
            }
            guard worst > tolerance else { continue }
            keep.insert(index)
            parts.append((from: part.from, to: index))
            parts.append((from: index, to: part.to))
        }
        return keep.sorted().map { points[$0] }
    }

    /// KML: `Polygon` und `LineString`. GPX: `trk` (alle Stücke zusammen) und `rte`. Einzelne Punkte sind keine Grenze.
    private final class Reader: NSObject, XMLParserDelegate {
        private(set) var areas: [Shape] = []
        private(set) var lines: [Shape] = []
        private(set) var isKnown = false
        private(set) var isBroken = false

        private var path: [String] = []
        private var text = ""
        private var name = ""
        private var areasBefore = 0
        private var linesBefore = 0
        private var outer: [Coord] = []
        private var hasHoles = false
        private var track: [Coord] = []

        private static let items: Set<String> = ["Placemark", "trk", "rte"]

        /// Manche Programme schreiben „kml:Polygon“.
        private func local(_ element: String) -> String { element.split(separator: ":").last.map(String.init) ?? element }

        private func fail(_ parser: XMLParser) {
            isBroken = true
            parser.abortParsing()
        }

        private func coord(_ lat: Double?, _ lon: Double?) -> Coord? {
            guard let lat, let lon, (-90.0...90.0).contains(lat), (-180.0...180.0).contains(lon) else { return nil }
            return Coord(lat: lat, lon: lon)
        }

        func parser(_ parser: XMLParser, didStartElement elementName: String, namespaceURI: String?, qualifiedName qName: String?,
                    attributes attributeDict: [String: String] = [:]) {
            let element = local(elementName)
            if path.isEmpty { isKnown = element == "kml" || element == "gpx" }
            path.append(element)
            text = ""
            switch element {
            case "Placemark", "trk", "rte":
                name = ""
                areasBefore = areas.count
                linesBefore = lines.count
                track = []
            case "Polygon":
                outer = []
                hasHoles = false
            case "trkpt", "rtept":
                guard let c = coord(attributeDict["lat"].flatMap(Double.init), attributeDict["lon"].flatMap(Double.init)) else { return fail(parser) }
                track.append(c)
            default: break
            }
        }

        func parser(_ parser: XMLParser, foundCharacters string: String) {
            if path.last == "coordinates" || path.last == "name" { text += string }
        }

        func parser(_ parser: XMLParser, foundCDATA CDATABlock: Data) {
            if path.last == "coordinates" || path.last == "name" { text += String(decoding: CDATABlock, as: UTF8.self) }
        }

        func parser(_ parser: XMLParser, didEndElement elementName: String, namespaceURI: String?, qualifiedName qName: String?) {
            let element = local(elementName)
            path.removeLast()
            switch element {
            case "name":
                if let parent = path.last, Self.items.contains(parent) { name = text.trimmingCharacters(in: .whitespacesAndNewlines) }
            case "coordinates":
                guard let points = coordinates(text) else { return fail(parser) }
                if path.contains("innerBoundaryIs") {
                    hasHoles = true
                } else if path.contains("Polygon") {
                    outer = points
                } else if path.last == "LineString" || path.last == "LinearRing" {
                    lines.append(Shape(name: "", points: points))
                }
            case "Polygon":
                areas.append(Shape(name: "", points: outer, hasHoles: hasHoles))
            case "Placemark", "trk", "rte":
                if !track.isEmpty { lines.append(Shape(name: "", points: track)) }
                track = []
                for i in areas.indices where i >= areasBefore { areas[i].name = name }
                for i in lines.indices where i >= linesBefore { lines[i].name = name }
            default: break
            }
            text = ""
        }

        /// „Länge,Breite,Höhe“, durch Leerraum getrennt. Ein unlesbarer Punkt macht die ganze Datei ungültig.
        private func coordinates(_ text: String) -> [Coord]? {
            var points: [Coord] = []
            for part in text.split(whereSeparator: \.isWhitespace) {
                let numbers = part.split(separator: ",").map { Double($0) }
                guard numbers.count >= 2, let c = coord(numbers[1], numbers[0]) else { return nil }
                points.append(c)
            }
            return points
        }
    }
}
