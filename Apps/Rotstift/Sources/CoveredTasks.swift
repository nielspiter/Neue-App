import UIKit

/// Aufgaben unter einem schwarzen Balken der Schwärzung. Die App erfährt vom Kern nur das fertige Foto, deshalb sucht sie die
/// Balken darauf selbst. Wo eine Antwort steht, sagt die KI; eine ganz verdeckte Antwort hat keine Stelle, dann zählt, ob zwischen
/// den Nachbaraufgaben ein Balken liegt. Folge ist immer nur eine Rückfrage, nie ein Urteil.
enum CoveredTasks {
    /// Balken je Seite in Anteilen des Bildes, oben links gezählt.
    static func bars(in images: [UIImage]) -> [[CGRect]] {
        images.map { image in InkEdge.gray(image).map { bars(pixels: $0, width: InkEdge.width) } ?? [] }
    }

    /// Gleichmäßig schwarze Rechtecke. Tinte und Druck sind schmaler, ein dunkler Tisch höher oder ungleichmäßig.
    static func bars(pixels: [UInt8], width: Int) -> [CGRect] {
        let height = width > 0 ? pixels.count / width : 0
        guard height > 0 else { return [] }
        let black: UInt8 = 12
        let shortest = max(width / 25, 3)
        var open: [(left: Int, right: Int, top: Int, bottom: Int)] = []
        var done = open
        for y in 0...height {
            var runs: [(Int, Int)] = []
            var start: Int?
            if y < height {
                for x in 0...width {
                    if x < width, pixels[y * width + x] <= black { start = start ?? x; continue }
                    if let from = start, x - from >= shortest { runs.append((from, x)) }
                    start = nil
                }
            }
            var next: [(left: Int, right: Int, top: Int, bottom: Int)] = []
            for bar in open {
                if let index = runs.firstIndex(where: { abs($0.0 - bar.left) <= 1 && abs($0.1 - bar.right) <= 1 }) {
                    runs.remove(at: index)
                    next.append((bar.left, bar.right, bar.top, y + 1))
                } else { done.append(bar) }
            }
            open = next + runs.map { (left: $0.0, right: $0.1, top: y, bottom: y + 1) }
        }
        return done.filter { $0.bottom - $0.top >= 2 && $0.bottom - $0.top <= height * 3 / 10 }.map {
            CGRect(x: Double($0.left) / Double(width), y: Double($0.top) / Double(height),
                   width: Double($0.right - $0.left) / Double(width), height: Double($0.bottom - $0.top) / Double(height))
        }
    }

    /// Welche Aufgaben unter einem Balken liegen können.
    static func find(_ tasks: [TaskResult], bars: [[CGRect]]) -> [Int] {
        guard bars.contains(where: { !$0.isEmpty }) else { return [] }
        return tasks.indices.filter { index in
            if let mark = tasks[index].mark { return isUnder(mark, bars) }
            // Nichts gelesen und keine Stelle: Steht dort, wo die Aufgabe sein müsste, ein Balken?
            guard tasks[index].studentAnswer.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty else { return false }
            let before = tasks[..<index].last { $0.mark != nil }?.mark
            let after = tasks[(index + 1)...].first { $0.mark != nil }?.mark
            return hasBar(after: before, before: after, bars)
        }
    }

    private static func isUnder(_ mark: TaskMark, _ bars: [[CGRect]]) -> Bool {
        guard bars.indices.contains(mark.pageIndex) else { return false }
        return bars[mark.pageIndex].contains { mark.y >= $0.minY && mark.y <= $0.maxY && mark.xEnd >= $0.minX && mark.x <= $0.maxX }
    }

    private static func hasBar(after start: TaskMark?, before end: TaskMark?, _ bars: [[CGRect]]) -> Bool {
        let (first, last) = (start?.pageIndex ?? 0, end?.pageIndex ?? bars.count - 1)
        return bars.indices.contains { page in
            guard page >= first, page <= last else { return false }
            return bars[page].contains { bar in
                let isAfter = page > first || start.map { bar.midY > $0.y } ?? true
                let isBefore = page < last || end.map { bar.midY < $0.y } ?? true
                // Zwei Spalten: Die nächste Aufgabe steht wieder oben, der Balken liegt unter der einen oder über der anderen.
                if let start, let end, start.page == end.page, end.y < start.y { return isAfter || isBefore }
                return isAfter && isBefore
            }
        }
    }
}
