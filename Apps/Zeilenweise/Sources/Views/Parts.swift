import SwiftUI
import UIKit

/// Lesbarkeits-Band: je Zeile ein Abschnitt. Sicher = helles Graublau, unsicher = Bernstein mit Punkten, unlesbar = Umriss mit
/// Schraffur. Muster statt nur Farbe, damit es auch in Graustufen lesbar ist.
struct LegibilityRuler: View {
    let lines: [ReadLine]
    /// Kennung der aktuellen Zeile (kleiner Zeiger über dem Band).
    var current: String? = nil
    var height: CGFloat = 10

    var body: some View {
        VStack(alignment: .leading, spacing: 4) {
            if let current, let index = lines.firstIndex(where: { $0.id == current }) {
                GeometryReader { geo in
                    let x = (CGFloat(index) + 0.5) * geo.size.width / CGFloat(max(1, lines.count))
                    Path { p in
                        p.move(to: CGPoint(x: x - 6, y: 0)); p.addLine(to: CGPoint(x: x + 6, y: 0))
                        p.addLine(to: CGPoint(x: x, y: 7)); p.closeSubpath()
                    }
                    .fill(Ink.accent)
                }
                .frame(height: 7)
            }
            Canvas { context, size in
                let count = CGFloat(max(1, lines.count))
                // Viele Zeilen: schmalere Fugen, damit die Abschnitte sichtbar bleiben.
                let gap: CGFloat = lines.count > 24 ? 1 : 3
                let width = max(1, (size.width - gap * (count - 1)) / count)
                for (i, line) in lines.enumerated() {
                    Self.drawSegment(line.legibility, in: CGRect(x: CGFloat(i) * (width + gap), y: 0, width: width, height: size.height), context: &context)
                }
            }
            .frame(height: height)
        }
        .accessibilityElement()
        .accessibilityLabel(Self.summary(lines))
    }

    static func drawSegment(_ legibility: Legibility, in rect: CGRect, context: inout GraphicsContext) {
        let shape = Path(roundedRect: rect, cornerRadius: min(3, rect.width / 3))
        switch legibility {
        case .sure:
            context.fill(shape, with: .color(Ink.sure))
        case .unsure:
            context.fill(shape, with: .color(Ink.unsure))
            var dots = Path()
            var x = rect.minX + 5
            while x < rect.maxX - 3 { dots.addEllipse(in: CGRect(x: x - 1.2, y: rect.midY - 1.2, width: 2.4, height: 2.4)); x += 6 }
            context.fill(dots, with: .color(.white))
        case .illegible:
            var hatch = Path()
            var x = rect.minX - rect.height
            while x < rect.maxX {
                hatch.move(to: CGPoint(x: x, y: rect.maxY)); hatch.addLine(to: CGPoint(x: x + rect.height, y: rect.minY)); x += 5
            }
            // Auf einer Kopie zuschneiden, sonst gilt der Zuschnitt auch für die folgenden Abschnitte.
            var clipped = context
            clipped.clip(to: shape)
            clipped.stroke(hatch, with: .color(Ink.illegible), lineWidth: 1.2)
            context.stroke(Path(roundedRect: rect.insetBy(dx: 0.5, dy: 0.5), cornerRadius: min(3, rect.width / 3)), with: .color(Ink.illegible), lineWidth: 1)
        }
    }

    static func summary(_ lines: [ReadLine]) -> String {
        let n = count(lines)
        return T("ruler.a11y", n.sure, n.unsure, n.illegible)
    }

    /// Legende als eine Zeile: „6 sicher · 2 unsicher · 1 unlesbar“.
    static func legend(_ lines: [ReadLine]) -> String {
        let n = count(lines)
        var parts = [T("ruler.sure", n.sure)]
        if n.unsure > 0 { parts.append(T("ruler.unsure", n.unsure)) }
        if n.illegible > 0 { parts.append(T("ruler.illegible", n.illegible)) }
        return parts.joined(separator: " · ")
    }

    private static func count(_ lines: [ReadLine]) -> (sure: Int, unsure: Int, illegible: Int) {
        (lines.filter { $0.legibility == .sure }.count, lines.filter { $0.legibility == .unsure }.count,
         lines.filter { $0.legibility == .illegible }.count)
    }
}

/// Legende unter dem Band, eine Zeile in der Zweitschrift.
struct RulerLegend: View {
    let lines: [ReadLine]
    var body: some View {
        Text(LegibilityRuler.legend(lines))
            .font(Typo.small)
            .foregroundStyle(Ink.muted)
            .lineLimit(1)
            .minimumScaleFactor(0.7)
            .accessibilityHidden(true)
    }
}

/// Handschrift einer Zeile, freigestellt in der Schriftfarbe der App. Solange (oder falls) sich keine Tinte abheben lässt,
/// steht der Ausschnitt in Graustufen da.
struct HandwritingStrip: View {
    let strips: PageStrips?
    let line: ReadLine
    var height: CGFloat = StyleMetrics.line
    var color: Color = Ink.text

    var body: some View {
        Group {
            switch strips?.state(of: line) {
            case .ink(let ink):
                Image(uiImage: ink.image).renderingMode(.template).resizable().scaledToFit().foregroundStyle(color)
            case .photo(let photo):
                Image(uiImage: photo).resizable().scaledToFit().saturation(0)
            case .loading, .missing, .none:
                Color.clear
            }
        }
        .frame(maxWidth: .infinity, minHeight: height, maxHeight: height, alignment: .leading)
        .accessibilityHidden(true)
    }
}

/// Streifen einer Seite: einmal ausschneiden, Tinte freistellen und behalten. Gerechnet wird im Hintergrund.
@MainActor
@Observable
final class PageStrips {
    enum State {
        case loading
        /// Kein Foto zu dieser Zeile.
        case missing
        case ink(InkLine)
        /// Tinte ließ sich nicht freistellen: Ausschnitt, wie er ist.
        case photo(UIImage)
    }

    private var states: [String: State] = [:]
    let pages: [UIImage]
    /// Lage je Zeile (mit der Verschiebung des Nutzers).
    @ObservationIgnored private var positions: [String: (top: Double, bottom: Double)] = [:]

    init(pages: [UIImage]) { self.pages = pages.map(LineGeometry.upright) }

    func state(of line: ReadLine) -> State { states[line.id] ?? .loading }

    func isReady(_ line: ReadLine) -> Bool { states[line.id] != nil }

    func ink(of line: ReadLine) -> InkLine? {
        if case .ink(let ink) = states[line.id] { return ink }
        return nil
    }

    /// Ausschnitt aus dem Foto, unverändert.
    func photo(of line: ReadLine) -> UIImage? {
        guard pages.indices.contains(line.page - 1) else { return nil }
        let place = positions[line.id] ?? (line.top, line.bottom)
        return LineGeometry.strip(of: pages[line.page - 1], top: place.top, bottom: place.bottom)
    }

    /// Bereitet die Zeilen vor. Schon fertige Zeilen mit unveränderter Lage werden nicht noch einmal gerechnet.
    func prepare(_ lines: [ReadLine], in text: PageText) async {
        for line in lines {
            let place = text.position(line)
            if let old = positions[line.id], old == place, states[line.id] != nil { continue }
            positions[line.id] = place
            guard let strip = photo(of: line) else { states[line.id] = .missing; continue }
            let words = line.original
            let made = await Task.detached(priority: .userInitiated) { InkMask.make(from: strip, text: words) }.value
            // Wurde die Zeile inzwischen weiter verschoben, gilt das neuere Ergebnis.
            guard !Task.isCancelled, let now = positions[line.id], now == place else {
                if Task.isCancelled { positions[line.id] = nil }
                return
            }
            states[line.id] = made.map { .ink($0) } ?? .photo(strip)
        }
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
                        .font(Typo.bold(16))
                        .lineLimit(1)
                        .foregroundStyle(selected ? Ink.text : Ink.muted)
                        .padding(.horizontal, 12)
                        .frame(minHeight: 44)
                        .background(selected ? Ink.tint : Ink.hair, in: Capsule())
                        .overlay(Capsule().stroke(selected ? Ink.accent : Color.clear, lineWidth: 1.5))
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

/// Druckschrift-Zeile mit gepunktet unterstrichenen unsicheren Wörtern (nicht nur Farbe).
struct MarkedLineText: View {
    let text: String
    let line: ReadLine
    let words: [UncertainWord]
    let font: Font

    var body: some View {
        Text(attributed)
            .font(font)
            .foregroundStyle(Ink.text)
            .fixedSize(horizontal: false, vertical: true)
    }

    private var attributed: AttributedString {
        let places = words.compactMap { Words.range(of: $0.placeInModern(of: line), nth: $0.nthModern, in: text) }
            .sorted { $0.lowerBound < $1.lowerBound }
        var out = AttributedString()
        var from = text.startIndex
        for place in places where place.lowerBound >= from {
            out += AttributedString(String(text[from..<place.lowerBound]))
            var marked = AttributedString(String(text[place]))
            marked.underlineStyle = Text.LineStyle(pattern: .dot, color: Ink.unsure)
            out += marked
            from = place.upperBound
        }
        out += AttributedString(String(text[from...]))
        return out
    }
}
