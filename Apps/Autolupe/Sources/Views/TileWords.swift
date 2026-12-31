import UIKit

/// Schrift in den Kacheln der Tafel: Kein Wort wird abgeschnitten und nichts ist kleiner als 10 Punkt. Passt ein Text nicht in eine Zeile,
/// bekommt er mehrere; ein langes Wort wird nur an den Stellen getrennt, die in `tile.breaks` stehen („Waarschu-wingslamp“). Reine Rechnung (getestet).
enum TileWords {
    struct Fit: Equatable {
        let lines: [String]
        let size: CGFloat

        var lineHeight: CGFloat { (size * 1.2).rounded(.up) }
        var height: CGFloat { CGFloat(lines.count) * lineHeight }
    }

    static let smallest: CGFloat = 10

    /// Ein Stück Text und was dahinter kommt.
    private struct Piece {
        enum End { case space, hyphen, inside }
        let text: String
        let end: End
    }

    /// So wenige Zeilen und Trennungen wie möglich, darin die größte Schrift. `nil`, wenn es auch mit `most` Zeilen nicht passt.
    /// `height` ist der Platz für alle Zeilen zusammen.
    static func fit(_ text: String, width: CGFloat, largest: CGFloat, most: Int = 1, height: CGFloat = .infinity,
                    breaks: String = T("tile.breaks")) -> Fit? {
        let pieces: [Piece] = split(text, breaks)
        let room: CGFloat = width * 0.98
        guard !pieces.isEmpty, most > 0, room > 0 else { return nil }
        for count in 1...most {
            guard count <= pieces.count else { break }
            // Erst Umbrüche zwischen Wörtern, dann immer eine Trennung im Wort mehr.
            let layouts: [(lines: [String], inside: Int)] = cuts(pieces.count, count).map { arrange(pieces, $0) }
            for inside in 0..<count {
                let allowed: [[String]] = layouts.filter { $0.inside == inside }.map { $0.lines }
                guard !allowed.isEmpty else { continue }
                var size: CGFloat = count == 1 ? largest : min(largest, 12)
                while size >= smallest {
                    let widths: [(lines: [String], width: CGFloat)] = allowed.map { lines in
                        (lines, lines.map { measure($0, size) }.max() ?? 0)
                    }
                    if let best = widths.min(by: { $0.width < $1.width }), best.width <= room {
                        let found = Fit(lines: best.lines, size: size)
                        if count == 1 || found.height <= height { return found }
                    }
                    size -= 1
                }
            }
        }
        return nil
    }

    /// Zwei Namen nur, wenn beide in eine Zeile passen, sonst der wichtigste allein. Vorgelesen werden immer alle.
    static func names(_ names: [String], width: CGFloat, largest: CGFloat, most: Int = 1, height: CGFloat = .infinity,
                      breaks: String = T("tile.breaks")) -> Fit? {
        guard let first = names.first else { return nil }
        if names.count > 1, let both = fit(names.prefix(2).joined(separator: ", "), width: width, largest: largest, breaks: breaks) { return both }
        return fit(first, width: width, largest: largest, most: most, height: height, breaks: breaks)
    }

    /// Platz für die Schrift eines Streifens: gut die halbe Kachel, damit das Foto zu sehen bleibt. Zwei Zeilen gehen immer.
    static func room(height: CGFloat) -> CGFloat { max(24, height * 0.6) }
    static func mostLines(height: CGFloat) -> Int { Int(room(height: height) / 12) }

    private static func split(_ text: String, _ breaks: String) -> [Piece] {
        var parts: [String: [String]] = [:]
        for hint in breaks.split(separator: " ") {
            let word: [String] = hint.split(separator: "|").map(String.init)
            parts[word.joined()] = word
        }
        var pieces: [Piece] = []
        for word in text.split(separator: " ") {
            let halves: [String] = word.split(separator: "-").map(String.init)
            for (index, half) in halves.enumerated() {
                let isLast: Bool = index == halves.count - 1
                // Ein Komma hinter dem Wort zählt beim Nachsehen nicht mit.
                let bare: String = half.trimmingCharacters(in: .punctuationCharacters)
                var inner: [String] = half == bare ? parts[bare] ?? [half] : [half]
                let tail: String = inner.removeLast()
                pieces += inner.map { Piece(text: $0, end: .inside) }
                pieces.append(Piece(text: isLast ? tail : tail + "-", end: isLast ? .space : .hyphen))
            }
        }
        return pieces
    }

    /// Alle Arten, `count` Stücke auf `lines` Zeilen zu verteilen: die Stellen, hinter denen eine neue Zeile beginnt.
    private static func cuts(_ count: Int, _ lines: Int, from start: Int = 1) -> [[Int]] {
        guard lines > 1 else { return [[]] }
        guard start < count else { return [] }
        var all: [[Int]] = []
        for first in start..<count {
            for rest in cuts(count, lines - 1, from: first + 1) { all.append([first] + rest) }
        }
        return all
    }

    private static func arrange(_ pieces: [Piece], _ cuts: [Int]) -> (lines: [String], inside: Int) {
        var lines: [String] = []
        var inside = 0
        var line = ""
        for (index, piece) in pieces.enumerated() {
            line += piece.text
            let isLast: Bool = index == pieces.count - 1
            if isLast || cuts.contains(index + 1) {
                if !isLast, piece.end == .inside {
                    line += "-"
                    inside += 1
                }
                lines.append(line)
                line = ""
            } else if piece.end == .space {
                line += " "
            }
        }
        return (lines, inside)
    }

    private static func measure(_ text: String, _ size: CGFloat) -> CGFloat {
        (text as NSString).size(withAttributes: [.font: UIFont.systemFont(ofSize: size, weight: .semibold)]).width
    }
}
