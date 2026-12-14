import SwiftUI
import UIKit

/// Lesbarkeits-Lineal (Markenzeichen V2): je Zeile ein Segment. Sicher = Tinte, unsicher = Ocker mit Punkten,
/// unlesbar = Rot mit Schraffur. Muster statt nur Farbe, damit es auch in Graustufen lesbar ist.
struct LegibilityRuler: View {
    let lines: [ReadLine]
    var current: Int? = nil
    var height: CGFloat = 14
    var compact = false

    var body: some View {
        VStack(alignment: .leading, spacing: 4) {
            if let current, !compact {
                GeometryReader { geo in
                    let count = max(1, lines.count)
                    let index = lines.firstIndex { $0.line >= current } ?? 0
                    let x = (CGFloat(index) + 0.5) * geo.size.width / CGFloat(count)
                    Path { p in
                        p.move(to: CGPoint(x: x - 6, y: 0)); p.addLine(to: CGPoint(x: x + 6, y: 0)); p.addLine(to: CGPoint(x: x, y: 7)); p.closeSubpath()
                    }
                    .fill(Ink.accent)
                }
                .frame(height: 7)
            }
            Canvas { context, size in
                let count = max(1, lines.count)
                let gap: CGFloat = compact ? 1 : 3
                let width = (size.width - gap * CGFloat(count - 1)) / CGFloat(count)
                for (i, line) in lines.enumerated() {
                    let rect = CGRect(x: CGFloat(i) * (width + gap), y: 0, width: width, height: size.height)
                    Self.drawSegment(line.legibility, in: rect, context: &context)
                }
            }
            .frame(height: height)
        }
        .accessibilityElement()
        .accessibilityLabel(Self.summary(lines))
    }

    static func drawSegment(_ legibility: Legibility, in rect: CGRect, context: inout GraphicsContext) {
        switch legibility {
        case .sure:
            context.fill(Path(rect), with: .color(Ink.text))
        case .unsure:
            context.fill(Path(rect), with: .color(Ink.unsure))
            var dots = Path()
            var y = rect.minY + 3
            while y < rect.maxY - 1 {
                var x = rect.minX + 3
                while x < rect.maxX - 1 { dots.addEllipse(in: CGRect(x: x - 1, y: y - 1, width: 2, height: 2)); x += 5 }
                y += 5
            }
            context.fill(dots, with: .color(.white.opacity(0.85)))
        case .illegible:
            context.stroke(Path(rect.insetBy(dx: 0.5, dy: 0.5)), with: .color(Ink.illegible), lineWidth: 1)
            var hatch = Path()
            var x = rect.minX - rect.height
            while x < rect.maxX {
                hatch.move(to: CGPoint(x: x, y: rect.maxY)); hatch.addLine(to: CGPoint(x: x + rect.height, y: rect.minY)); x += 4
            }
            // Auf einer Kopie zuschneiden, sonst gilt der Zuschnitt auch für die folgenden Segmente.
            var clipped = context
            clipped.clip(to: Path(rect))
            clipped.stroke(hatch, with: .color(Ink.illegible), lineWidth: 1.5)
        }
    }

    static func summary(_ lines: [ReadLine]) -> String {
        let sure = lines.filter { $0.legibility == .sure }.count
        let unsure = lines.filter { $0.legibility == .unsure }.count
        let bad = lines.filter { $0.legibility == .illegible }.count
        return T("ruler.a11y", sure, unsure, bad)
    }
}

/// Legende unter dem Lineal: „11 sicher · 2 unsicher · 1 unlesbar“, jeweils mit Muster-Kästchen.
struct RulerLegend: View {
    let lines: [ReadLine]
    var body: some View {
        let sure = lines.filter { $0.legibility == .sure }.count
        let unsure = lines.filter { $0.legibility == .unsure }.count
        let bad = lines.filter { $0.legibility == .illegible }.count
        HStack(spacing: 14) {
            item(.sure, T("ruler.sure", sure))
            if unsure > 0 { item(.unsure, T("ruler.unsure", unsure)) }
            if bad > 0 { item(.illegible, T("ruler.illegible", bad)) }
        }
        .font(Typo.monoSmall)
        .foregroundStyle(Ink.muted)
        .accessibilityHidden(true)
    }

    private func item(_ legibility: Legibility, _ text: String) -> some View {
        HStack(spacing: 5) {
            Canvas { context, size in
                LegibilityRuler.drawSegment(legibility, in: CGRect(origin: .zero, size: size), context: &context)
            }
            .frame(width: 13, height: 13)
            Text(text)
        }
    }
}

/// Bildstreifen der Originalzeile (Markenzeichen V1) auf heller Unterlage.
struct LineStrip: View {
    let image: UIImage?
    var height: CGFloat = 40

    var body: some View {
        ZStack(alignment: .leading) {
            Rectangle().fill(Ink.strip)
            if let image {
                Image(uiImage: image)
                    .resizable()
                    .scaledToFill()
                    .frame(height: height, alignment: .leading)
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .clipped()
            }
        }
        .frame(height: height)
        .clipped()
        .accessibilityHidden(true)
    }
}

/// Streifen einer Lesung einmal ausschneiden und behalten (Ausschneiden kostet Zeit bei großen Fotos).
@MainActor
final class StripCache {
    private var strips: [String: UIImage] = [:]
    private let pages: [UIImage]

    init(pages: [UIImage]) { self.pages = pages.map(LineGeometry.upright) }

    func strip(for line: ReadLine) -> UIImage? {
        if let hit = strips[line.id] { return hit }
        guard line.page - 1 < pages.count, line.page >= 1 else { return nil }
        let cut = LineGeometry.strip(of: pages[line.page - 1], top: line.top, bottom: line.bottom)
        strips[line.id] = cut
        return cut
    }
}

/// Reiter wie bei Karteikarten. Bricht bei langen Namen (FR, PL, NL) in mehrere Zeilen um.
struct IndexTabs: View {
    let titles: [String]
    @Binding var selection: String

    var body: some View {
        FlowTabs(spacing: 4) {
            ForEach(titles, id: \.self) { title in
                let selected = title == selection
                Button {
                    selection = title
                } label: {
                    Text(title)
                        .font(Typo.caps(16))
                        .lineLimit(1)
                        .foregroundStyle(selected ? Ink.text : Ink.muted)
                        .padding(.horizontal, 12)
                        .frame(minHeight: 44)
                        .background(selected ? Ink.sheet : Ink.hair.opacity(0.6))
                        .overlay(alignment: .top) { Rectangle().fill(selected ? Ink.text : Ink.rule).frame(height: selected ? 2 : 1) }
                }
                .buttonStyle(.plain)
                .accessibilityAddTraits(selected ? .isSelected : [])
            }
        }
    }
}

/// Einfaches Umbrechen nebeneinander (wie Fließtext).
struct FlowTabs: Layout {
    var spacing: CGFloat = 8

    func sizeThatFits(proposal: ProposedViewSize, subviews: Subviews, cache: inout ()) -> CGSize {
        let width = proposal.width ?? 360
        var x: CGFloat = 0, y: CGFloat = 0, row: CGFloat = 0
        for view in subviews {
            let size = view.sizeThatFits(ProposedViewSize(width: width, height: nil))
            if x > 0 && x + size.width > width { x = 0; y += row + spacing; row = 0 }
            x += size.width + spacing
            row = max(row, size.height)
        }
        return CGSize(width: width, height: y + row)
    }

    func placeSubviews(in bounds: CGRect, proposal: ProposedViewSize, subviews: Subviews, cache: inout ()) {
        var x = bounds.minX, y = bounds.minY, row: CGFloat = 0
        for view in subviews {
            let size = view.sizeThatFits(ProposedViewSize(width: bounds.width, height: nil))
            if x > bounds.minX && x + size.width > bounds.maxX { x = bounds.minX; y += row + spacing; row = 0 }
            view.place(at: CGPoint(x: x, y: y), proposal: ProposedViewSize(size))
            x += size.width + spacing
            row = max(row, size.height)
        }
    }
}

/// Eigenes Strich-Zeichen je Art der Seite (Brief, Kirchenbuch …) statt Symbol im Farbkreis.
struct KindMark: View {
    let kind: String
    var body: some View {
        Image(systemName: Self.symbol(kind))
            .font(.system(size: 17, weight: .regular))
            .foregroundStyle(Ink.text)
            .frame(width: 26)
            .accessibilityHidden(true)
    }

    static func symbol(_ kind: String) -> String {
        switch kind {
        case "letter": return "envelope"
        case "postcard": return "rectangle.and.pencil.and.ellipsis"
        case "church_record": return "book.closed"
        case "civil_record", "certificate": return "seal"
        case "recipe": return "fork.knife"
        case "diary": return "text.book.closed"
        default: return "doc.text"
        }
    }
}

/// Unsichere Wörter einer Zeile zum Antippen: gepunktete Unterstreichung + „?“, nicht nur Farbe.
struct MarkedLineText: View {
    let text: String
    let words: [UncertainWord]
    let font: Font
    var color: Color = Ink.text
    var onWord: (UncertainWord) -> Void = { _ in }

    var body: some View {
        Text(attributed)
            .font(font)
            .foregroundStyle(color)
            .tint(color)
            .environment(\.openURL, OpenURLAction { url in
                guard url.scheme == "zw", let index = Int(url.lastPathComponent), words.indices.contains(index) else { return .discarded }
                onWord(words[index])
                return .handled
            })
            .fixedSize(horizontal: false, vertical: true)
    }

    private var attributed: AttributedString {
        var out = AttributedString(text)
        for (index, word) in words.enumerated() where !word.text.isEmpty {
            guard let range = out.range(of: word.text) else { continue }
            out[range].link = URL(string: "zw://word/\(index)")
            out[range].underlineStyle = Text.LineStyle(pattern: .dot, color: Ink.unsure)
            var mark = AttributedString("?")
            mark.foregroundColor = Ink.unsure
            mark.link = URL(string: "zw://word/\(index)")
            out.insert(mark, at: range.upperBound)
        }
        return out
    }
}
