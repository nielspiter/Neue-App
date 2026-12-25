import SwiftUI
import PhotoCore

/// Goldschnitt auf „Ich“: die ganze geschlossene Bibel. Ihr Schnitt ist golden, wo Kapitel gelesen sind, und zwar genau an deren
/// Stelle zwischen 1. Mose 1 (oben) und Offenbarung 22 (unten). Reine Rechnung, getestet; keine Schrift im Bild.
enum GiltEdge {
    /// Maß des Bildes in Punkt.
    static let size = CGSize(width: 393, height: 256)

    /// Drei senkrechte Kanten des Buchblocks (links, Ecke, rechts), je fünf Punkte von oben nach unten, aus derselben Rechnung wie die
    /// Bilder.
    static let edges: [[CGPoint]] = [
        [CGPoint(x: 41.91, y: 64.5), CGPoint(x: 42.25, y: 94.6), CGPoint(x: 42.59, y: 124.57), CGPoint(x: 42.93, y: 154.41),
         CGPoint(x: 43.27, y: 184.12)],
        [CGPoint(x: 266.24, y: 86.03), CGPoint(x: 266.07, y: 117.89), CGPoint(x: 265.91, y: 149.6), CGPoint(x: 265.75, y: 181.16),
         CGPoint(x: 265.59, y: 212.58)],
        [CGPoint(x: 443.34, y: 39.58), CGPoint(x: 442.83, y: 67.64), CGPoint(x: 442.33, y: 95.59), CGPoint(x: 441.82, y: 123.43),
         CGPoint(x: 441.32, y: 151.15)]
    ]

    /// Mindesthöhe eines Streifens (1,6 pt), damit auch ein einzelnes Kapitel zu sehen ist.
    static let least: Double = 1.6 / 114

    /// Punkt auf einer Kante. Die ersten 5,5 % liegen unter dem Deckel.
    static func point(_ edge: [CGPoint], _ share: Double) -> CGPoint {
        let place = min(3.9999, max(0, (0.055 + 0.925 * share) * 4))
        let index = Int(place)
        let part = CGFloat(place - Double(index))
        let a = edge[index], b = edge[index + 1]
        return CGPoint(x: a.x + (b.x - a.x) * part, y: a.y + (b.y - a.y) * part)
    }

    /// Anfang und Ende eines Streifens (0 bis 1), nie dünner als `least` und nie außerhalb des Buchs.
    static func band(_ run: Range<Int>, total: Int) -> (from: Double, to: Double) {
        var from = Double(run.lowerBound) / Double(total)
        var to = Double(run.upperBound) / Double(total)
        if to - from < least {
            from = min(max(0, (from + to - least) / 2), 1 - least)
            to = from + least
        }
        return (from, to)
    }

    /// `runs`: zusammenhängende gelesene Kapitel, Platz in `Bible.allChapters` (`LeafStrip.runs`).
    static func path(_ runs: [Range<Int>], total: Int) -> Path {
        var path = Path()
        guard total > 0 else { return path }
        for run in runs {
            let share = band(run, total: total)
            let top: [CGPoint] = edges.map { point($0, share.from) }
            let bottom: [CGPoint] = edges.reversed().map { point($0, share.to) }
            path.addLines(top + bottom)
            path.closeSubpath()
        }
        return path
    }

    /// Platz jedes Kapitels in der ganzen Bibel.
    private static let places: [ChapterRef: Int] = Dictionary(
        Bible.allChapters.enumerated().map { ($0.element, $0.offset) }, uniquingKeysWith: { first, _ in first })

    static func runs(read: Set<ChapterRef>) -> [Range<Int>] {
        LeafStrip.runs(Set(read.compactMap { places[$0] }), count: Bible.totalChapters)
    }
}

/// Das Bild dazu: weißer Schnitt unten, goldener darüber, sichtbar nur durch die Streifen der gelesenen Kapitel.
struct GiltBook: View {
    let read: Set<ChapterRef>

    var body: some View {
        let runs = GiltEdge.runs(read: read)
        Color.clear
            .aspectRatio(GiltEdge.size.width / GiltEdge.size.height, contentMode: .fit)
            .overlay { BookScene(name: "buch-schnitt-weiss") }
            .overlay {
                BookScene(name: "buch-schnitt-gold").mask { GiltShape(runs: runs) }
            }
            .accessibilityHidden(true)
    }
}

private struct GiltShape: Shape {
    let runs: [Range<Int>]

    func path(in rect: CGRect) -> Path {
        let scale = rect.width / GiltEdge.size.width
        return GiltEdge.path(runs, total: Bible.totalChapters)
            .applying(CGAffineTransform(scaleX: scale, y: scale))
            .applying(CGAffineTransform(translationX: rect.minX, y: rect.minY))
    }
}
