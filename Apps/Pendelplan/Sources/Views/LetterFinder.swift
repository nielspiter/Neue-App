import SwiftUI
import UIKit
import Vision

/// Wo eine Angabe auf dem Foto steht, als Anteil von Breite und Höhe, gemessen von oben links.
struct LetterSpot: Equatable, Sendable {
    /// Die ganze Zeile.
    let line: CGRect
    /// Nur die Uhrzeit oder das Datum; nil, wenn sie auf dem Foto nicht einzeln lesbar sind.
    let value: CGRect?
}

/// Findet die Zeile des Briefs, aus der eine Angabe stammt. Die Texterkennung läuft nur auf dem iPhone (Vision), dabei wird nichts
/// übertragen. Ohne Fund zeigt die Seite das ganze Foto und den gelesenen Satz.
enum LetterFinder {
    /// Wörter und Zahlen in Kleinschreibung.
    static func words(_ text: String) -> [String] {
        text.lowercased().split { !$0.isLetter && !$0.isNumber }.map(String.init)
    }

    /// Die Zeile, die am besten zum gelesenen Satz passt: mindestens zwei gemeinsame Wörter und die Hälfte der Zeile. Eine Zeile mit
    /// der gesuchten Angabe geht vor.
    static func bestLine(quote: String, pattern: String, lines: [String]) -> Int? {
        let wanted = Set(words(quote))
        guard !wanted.isEmpty else { return nil }
        var best: (index: Int, score: Int)?
        for (index, line) in lines.enumerated() {
            let own = words(line)
            let hits = own.filter(wanted.contains).count
            guard hits >= 2, hits * 2 >= own.count else { continue }
            let score = hits + (valueRange(in: line, pattern: pattern) == nil ? 0 : 3)
            if score > (best?.score ?? 0) { best = (index, score) }
        }
        return best?.index
    }

    /// Längste Fundstelle der Angabe in einer Zeile.
    static func valueRange(in line: String, pattern: String) -> Range<String.Index>? {
        guard let expression = try? NSRegularExpression(pattern: pattern, options: [.caseInsensitive]) else { return nil }
        let matches = expression.matches(in: line, range: NSRange(line.startIndex..., in: line))
        let longest = matches.max { $0.range.length < $1.range.length }
        return longest.flatMap { Range($0.range, in: line) }
    }

    /// Wo die Angabe steht, wenn die Erkennung sie nicht lesen konnte (verwischt, geknickt): gleich hinter dem Wort, das im gelesenen
    /// Satz davor steht. `start` ist das Ende dieses Worts, `count` die Zahl der Zeichen der Angabe.
    static func gap(in line: String, quote: String, pattern: String) -> (start: String.Index, count: Int)? {
        guard let value = valueRange(in: quote, pattern: pattern) else { return nil }
        let before = Array(words(String(quote[..<value.lowerBound])).suffix(2))
        guard !before.isEmpty else { return nil }
        var tokens: [(word: String, end: String.Index)] = []
        var index = line.startIndex
        while index < line.endIndex {
            guard line[index].isLetter || line[index].isNumber else { index = line.index(after: index); continue }
            let start = index
            while index < line.endIndex, line[index].isLetter || line[index].isNumber { index = line.index(after: index) }
            tokens.append((line[start..<index].lowercased(), index))
        }
        guard tokens.count >= before.count else { return nil }
        for last in stride(from: tokens.count - 1, through: before.count - 1, by: -1)
        where tokens[(last - before.count + 1)...last].map(\.word) == before {
            return (tokens[last].end, quote.distance(from: value.lowerBound, to: value.upperBound))
        }
        return nil
    }

    /// Die Zeile samt der Stelle rechts neben ihr, wo die Angabe steht, die Vision ausgelassen hat. Folgt der Neigung der Zeile.
    static func extended(line: CGRect, length: Int, count: Int, rise: CGFloat) -> LetterSpot {
        let letter = line.width / CGFloat(max(length, 1))
        let start = line.maxX + letter * 0.7
        let width = min(letter * CGFloat(count), 1 - start)
        guard width > letter else { return LetterSpot(line: line, value: nil) }
        // `rise`: wie weit die Zeile über ihre Breite steigt; der Kasten der Zeile enthält diese Höhe mit.
        let slope = rise / max(line.width, 0.01)
        let height = max(line.height - abs(rise), line.height * 0.4)
        let middle = line.midY - slope * (line.width / 2 + letter * 0.7 + width / 2)
        let value = CGRect(x: start, y: middle - height / 2, width: width, height: height)
        return LetterSpot(line: line.union(value), value: value)
    }

    /// „19:00“, „19.00 Uhr“, „19 Uhr“, „19h“, „7 pm“; eine Zahl allein nur, wenn kein Datum daraus wird.
    static func timePattern(minutes: Int) -> String {
        let hour = minutes / 60
        let minute = String(format: "%02d", minutes % 60)
        let unit = "\\s?(?:uhr|heures?|h|u|godz)\\b"
        let full = "0?\(hour)\\s?[:.h]\\s?\(minute)(?:\(unit))?(?!\\d)"
        let half = hour % 12 == 0 ? 12 : hour % 12
        let twelve = "0?\(half)(?:\\s?[:.]\\s?\(minute))\(minute == "00" ? "?" : "")\\s?[ap]\\.?m\\b"
        var options = [full, twelve]
        if minute == "00" { options += ["0?\(hour)\(unit)", "0?\(hour)(?![\\d:.,/]|\\s?\\p{L})"] }
        return "(?<![\\d:.,/])(?:" + options.joined(separator: "|") + ")"
    }

    /// „18. März“, „18.03.“, „18/3“, „March 18“. `month` ist der Name des Monats in der Sprache der App.
    static func dayPattern(_ day: CivilDay, month: String) -> String {
        let name = NSRegularExpression.escapedPattern(for: String(month.prefix(3))) + "\\p{L}*"
        let number = "0?\(day.day)(?:\\.|st|nd|rd|th|er|º)?"
        return "(?<!\\d)(?:\(number)\\s?(?:de\\s)?\(name)|\(name)\\s\(number)(?!\\d)|0?\(day.day)\\s?[./-]\\s?0?\(day.month)(?!\\d))"
    }

    @MainActor
    static func pattern(_ draft: EventDraft) -> String {
        draft.hasTime ? timePattern(minutes: draft.minutes) : dayPattern(draft.day, month: Fmt.monthName(draft.day))
    }

    static func find(in image: UIImage, quote: String, pattern: String, language: String) async -> LetterSpot? {
        guard !quote.isEmpty, let source = image.cgImage else { return nil }
        let orientation = CGImagePropertyOrientation(image.imageOrientation)
        return await Task.detached(priority: .userInitiated) {
            search(source, orientation: orientation, quote: quote, pattern: pattern, language: language)
        }.value
    }

    private static func search(_ source: CGImage, orientation: CGImagePropertyOrientation, quote: String, pattern: String,
                               language: String) -> LetterSpot? {
        let request = VNRecognizeTextRequest()
        request.recognitionLevel = .accurate
        let supported = (try? request.supportedRecognitionLanguages()) ?? []
        let wanted = [language, "de", "en"].compactMap { code in supported.first { $0.hasPrefix(code) } }
        if !wanted.isEmpty { request.recognitionLanguages = wanted }
        guard (try? VNImageRequestHandler(cgImage: source, orientation: orientation).perform([request])) != nil else { return nil }
        var found: [(box: CGRect, rise: CGFloat, text: VNRecognizedText)] = []
        for result in request.results ?? [] {
            if let text = result.topCandidates(1).first { found.append((box: result.boundingBox, rise: result.topRight.y - result.topLeft.y, text: text)) }
        }
        guard let index = bestLine(quote: quote, pattern: pattern, lines: found.map { $0.text.string }) else { return nil }
        let hit = found[index]
        let string = hit.text.string
        var range = valueRange(in: string, pattern: pattern)
        if range == nil, let gap = gap(in: string, quote: quote, pattern: pattern) {
            let rest = string[gap.start...].drop { !$0.isLetter && !$0.isNumber }
            // Steht hinter dem Wort nichts mehr, hat Vision die Angabe ganz ausgelassen.
            guard rest.count > 1 else { return extended(line: flipped(hit.box), length: string.count, count: gap.count, rise: hit.rise) }
            range = rest.startIndex..<(string.index(rest.startIndex, offsetBy: gap.count, limitedBy: string.endIndex) ?? string.endIndex)
        }
        let value = range.flatMap { try? hit.text.boundingBox(for: $0) }
        return LetterSpot(line: flipped(hit.box), value: value.map { flipped($0.boundingBox) })
    }

    /// Vision misst von unten links.
    static func flipped(_ box: CGRect) -> CGRect {
        CGRect(x: box.minX, y: 1 - box.maxY, width: box.width, height: box.height)
    }
}

extension CGImagePropertyOrientation {
    init(_ orientation: UIImage.Orientation) {
        switch orientation {
        case .up: self = .up
        case .down: self = .down
        case .left: self = .left
        case .right: self = .right
        case .upMirrored: self = .upMirrored
        case .downMirrored: self = .downMirrored
        case .leftMirrored: self = .leftMirrored
        case .rightMirrored: self = .rightMirrored
        @unknown default: self = .up
        }
    }
}

/// Lage des Fotos in einem Ausschnitt voller Breite: Die gesuchte Zeile reicht von Rand zu Rand und liegt etwas unter der Mitte.
struct LetterCrop: Equatable {
    /// Größe des ganzen Fotos und seine linke obere Ecke im Ausschnitt.
    let size: CGSize
    let origin: CGPoint
    /// Zeile im Ausschnitt.
    let line: CGRect
    /// Rahmen um die Angabe, immer innerhalb des Seitenrands.
    let mark: CGRect

    init(spot: LetterSpot, image: CGSize, room: CGSize, margin: CGFloat = Style.gutter) {
        let inner = max(room.width - 2 * margin, 1)
        let width = min(max(inner / max(spot.line.width, 0.05), room.width), room.width * 2.6)
        let height = width * image.height / max(image.width, 1)
        size = CGSize(width: width, height: height)
        // Nie über den Rand des Fotos hinaus, sonst entstünde eine leere Kante.
        let left = min(max(margin - spot.line.minX * width, room.width - width), 0)
        let top = min(max(room.height * 0.56 - spot.line.midY * height, room.height - height), 0)
        origin = CGPoint(x: left, y: top)
        func place(_ box: CGRect) -> CGRect {
            CGRect(x: left + box.minX * width, y: top + box.minY * height, width: box.width * width, height: box.height * height)
        }
        line = place(spot.line)
        let wide = place(spot.value ?? spot.line).insetBy(dx: -6, dy: -5)
        let start = max(wide.minX, margin)
        let end = min(wide.maxX, room.width - margin)
        mark = CGRect(x: start, y: wide.minY, width: max(end - start, 0), height: wide.height)
    }
}

/// Der Ausschnitt des Briefs: Nachbarzeilen blasser, um die Angabe ein Rahmen. Hell läuft das Papier oben und unten aus; dunkel bleibt es
/// weiß bis zur Kante, sonst stünde schwarze Schrift auf Schwarz.
struct LetterCutout: View {
    @Environment(\.colorScheme) private var scheme
    let image: UIImage
    let spot: LetterSpot
    let height: CGFloat

    var body: some View {
        GeometryReader { proxy in
            let crop = LetterCrop(spot: spot, image: image.size, room: proxy.size)
            ZStack(alignment: .topLeading) {
                Image(uiImage: image)
                    .resizable()
                    .frame(width: crop.size.width, height: crop.size.height)
                    .offset(x: crop.origin.x, y: crop.origin.y)
                veil(crop.line, height: proxy.size.height)
                RoundedRectangle(cornerRadius: 9, style: .continuous)
                    .strokeBorder(Style.onLight, lineWidth: 2.5)
                    .frame(width: crop.mark.width, height: crop.mark.height)
                    .offset(x: crop.mark.minX, y: crop.mark.minY)
            }
            .frame(width: proxy.size.width, height: proxy.size.height, alignment: .topLeading)
            .clipped()
            .mask {
                if scheme == .dark { Rectangle() } else { fade }
            }
        }
        .frame(height: height)
    }

    private var fade: some View {
        let stops = [Gradient.Stop(color: .clear, location: 0), Gradient.Stop(color: .black, location: 0.2),
                     Gradient.Stop(color: .black, location: 0.8), Gradient.Stop(color: .clear, location: 1)]
        return LinearGradient(gradient: Gradient(stops: stops), startPoint: .top, endPoint: .bottom)
    }

    private func veil(_ line: CGRect, height: CGFloat) -> some View {
        func part(_ y: CGFloat) -> CGFloat { min(max(y / max(height, 1), 0), 1) }
        let pale = Color.white.opacity(0.4)
        let clear = Color.white.opacity(0)
        let stops = [Gradient.Stop(color: pale, location: part(line.minY - 40)), Gradient.Stop(color: clear, location: part(line.minY - 22)),
                     Gradient.Stop(color: clear, location: part(line.maxY + 22)), Gradient.Stop(color: pale, location: part(line.maxY + 40))]
        return LinearGradient(gradient: Gradient(stops: stops), startPoint: .top, endPoint: .bottom)
    }
}
