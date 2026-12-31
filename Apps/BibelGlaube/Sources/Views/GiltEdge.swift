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

    /// Dasselbe Buch ganz im Bild, für die Stelle neben der Zahl (neue Gestaltung).
    static let wholeSize = CGSize(width: 210, height: 150)
    static let wholeEdges: [[CGPoint]] = [
        [CGPoint(x: 28.9, y: 48.33), CGPoint(x: 29.12, y: 61.56), CGPoint(x: 29.34, y: 74.7), CGPoint(x: 29.56, y: 87.77),
         CGPoint(x: 29.78, y: 100.76)],
        [CGPoint(x: 125.73, y: 62.05), CGPoint(x: 125.67, y: 76.08), CGPoint(x: 125.61, y: 90.02), CGPoint(x: 125.54, y: 103.88),
         CGPoint(x: 125.48, y: 117.65)],
        [CGPoint(x: 193.3, y: 40.1), CGPoint(x: 193.05, y: 52.84), CGPoint(x: 192.8, y: 65.5), CGPoint(x: 192.56, y: 78.1),
         CGPoint(x: 192.31, y: 90.62)]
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
    static func path(_ runs: [Range<Int>], total: Int, edges: [[CGPoint]] = GiltEdge.edges) -> Path {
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

    /// Platz eines Kapitels als Anteil: 0 = 1. Mose 1, fast 1 = Offenbarung 22.
    static func share(_ ref: ChapterRef) -> Double? {
        places[ref].map { (Double($0) + 0.5) / Double(Bible.totalChapters) }
    }

    static func runs(read: Set<ChapterRef>) -> [Range<Int>] {
        LeafStrip.runs(Set(read.compactMap { places[$0] }), count: Bible.totalChapters)
    }
}

/// Das Bild dazu: weißer Schnitt unten, goldener darüber, sichtbar nur durch die Streifen der gelesenen Kapitel.
struct GiltBook: View {
    let read: Set<ChapterRef>
    /// Ganz im Bild statt rechts angeschnitten.
    var isWhole = false

    var body: some View {
        let runs = GiltEdge.runs(read: read)
        let size = isWhole ? GiltEdge.wholeSize : GiltEdge.size
        let name = isWhole ? "buch-ich" : "buch-schnitt"
        Color.clear
            .aspectRatio(size.width / size.height, contentMode: .fit)
            .overlay { BookScene(name: name + "-weiss") }
            .overlay {
                BookScene(name: name + "-gold").mask { GiltShape(runs: runs, isWhole: isWhole) }
            }
            .accessibilityHidden(true)
    }
}

private struct GiltShape: Shape {
    let runs: [Range<Int>]
    let isWhole: Bool

    func path(in rect: CGRect) -> Path {
        let scale = rect.width / (isWhole ? GiltEdge.wholeSize : GiltEdge.size).width
        let edges = isWhole ? GiltEdge.wholeEdges : GiltEdge.edges
        return GiltEdge.path(runs, total: Bible.totalChapters, edges: edges)
            .applying(CGAffineTransform(scaleX: scale, y: scale))
            .applying(CGAffineTransform(translationX: rect.minX, y: rect.minY))
    }
}

/// Reiter am Schnitt der geschlossenen Bibel („Markierungen und Notizen“): Jeder steckt an der Stelle seines Verses in der Bibel, in der
/// Farbe der Markierung (grau = Notiz oder Lesezeichen ohne Farbe).
struct BibleTab: Hashable {
    /// Platz des Kapitels in der ganzen Bibel, 0 bis 1.
    let share: Double
    /// Index in `MarkColor.all`, -1 = ohne Farbe.
    let color: Int

    /// Mehr Reiter wären im Bild nicht mehr zu unterscheiden.
    static let most = 24
    /// Nebeneinander versetzt, damit auch Verse aus demselben Buch zu sehen sind (Anteil der vorderen Kante, rechts vom Lesebändchen).
    static let places: [CGFloat] = [0.50, 0.68, 0.86, 0.59, 0.77]

    /// Je Kapitel und Farbe ein Reiter, in Bibel-Reihenfolge.
    static func make(_ marks: [VerseMark]) -> [BibleTab] {
        var seen: Set<BibleTab> = []
        for mark in marks where !mark.isEmpty {
            guard let share = GiltEdge.share(ChapterRef(book: mark.book, chapter: mark.chapter)) else { continue }
            seen.insert(BibleTab(share: share, color: mark.isHighlighted ? min(mark.colorIndex, MarkColor.all.count - 1) : -1))
        }
        return Array(seen.sorted { ($0.share, $0.color) < ($1.share, $1.color) }.prefix(most))
    }

    /// Umriss in den Maßen des Bildes: Er kommt zwischen den Seiten heraus und hängt ein Stück herab.
    static func path(_ share: Double, slot: Int) -> Path {
        let left = GiltEdge.point(GiltEdge.edges[0], share), right = GiltEdge.point(GiltEdge.edges[1], share)
        let place = places[slot % places.count]
        let start = CGPoint(x: left.x + (right.x - left.x) * place, y: left.y + (right.y - left.y) * place)
        let width: CGFloat = 24
        let fall: CGFloat = width * (right.y - left.y) / (right.x - left.x)
        func at(_ x: CGFloat, _ y: CGFloat) -> CGPoint { CGPoint(x: start.x + x, y: start.y + y) }
        var path = Path()
        path.move(to: start)
        path.addLine(to: at(width, fall))
        path.addQuadCurve(to: at(width - 4, fall + 5), control: at(width - 3, fall + 2))
        path.addLine(to: at(width - 5, fall + 19))
        path.addLine(to: at(-5, 19))
        path.addLine(to: at(-4, 5))
        path.addQuadCurve(to: start, control: at(-3, 2))
        path.closeSubpath()
        return path
    }
}

/// Die geschlossene Bibel mit einem Reiter je markierter Stelle, rechts angeschnitten.
struct TabbedBook: View {
    let tabs: [BibleTab]

    var body: some View {
        BookScene(name: "buch-schnitt-weiss")
            .overlay {
                Canvas { context, size in
                    let scale = size.width / GiltEdge.size.width
                    context.scaleBy(x: scale, y: scale)
                    for (slot, tab) in tabs.enumerated() {
                        let path = BibleTab.path(tab.share, slot: slot)
                        context.drawLayer { shadow in
                            shadow.addFilter(.blur(radius: 1.6))
                            shadow.fill(path.applying(CGAffineTransform(translationX: -2, y: 2.5)), with: .color(.black.opacity(0.18)))
                        }
                        context.fill(path, with: .color(MarkColor.tab(tab.color)))
                    }
                }
            }
            .accessibilityHidden(true)
    }
}
