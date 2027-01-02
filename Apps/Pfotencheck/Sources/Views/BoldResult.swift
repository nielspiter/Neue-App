import SwiftUI
import UIKit
import PhotoCore

// Neue Gestaltung (`LookVariant.bold`) des Ergebnisses: Der Ring um die Stelle ist zugleich die Skala der Dringlichkeit.

/// Die vier Stufen auf dem unteren Bogen des Rings. „Notiz offen“ und „Unklar“ sind keine Stufen der Skala, dort bleibt der Ring ganz.
enum UrgencyScale {
    static let levels: [Urgency] = [.watch, .soon, .today, .emergency]
    static func index(_ level: Urgency) -> Int? { levels.firstIndex(of: level) }

    /// Kanten der vier gleich breiten Abschnitte, gemessen von der Mitte; außen etwas über den Rand.
    static func edges(width: CGFloat) -> [CGFloat] {
        let half: CGFloat = width / 2
        return [-half - 6, -half / 2, 0, half / 2, half + 6]
    }

    /// So viel höher als der tiefste Punkt liegt der Bogen, wenn man von der Mitte um `x` zur Seite geht.
    static func rise(_ x: CGFloat, radius: CGFloat) -> CGFloat {
        let side: CGFloat = min(abs(x), radius)
        return radius - (radius * radius - side * side).squareRoot()
    }

    struct Label: Identifiable, Equatable {
        let id: Int
        let isCurrent: Bool
        /// Lage unter dem Bild; 0 ist dessen Unterkante. Die äußeren Wörter stehen höher, weil der Bogen dort steigt.
        let frame: CGRect
    }

    /// Lage der Wörter. Hätten nicht alle vier Platz (große Schrift, lange Wörter), steht nur die gültige Stufe da.
    static func labels(width: CGFloat, current: Int, sizes: [CGSize]) -> [Label] {
        let all: [Label] = sizes.indices.map { label($0, width: width, current: current, size: sizes[$0]) }
        for left in all {
            for right in all where right.id > left.id {
                if left.frame.insetBy(dx: -4, dy: 0).intersects(right.frame) { return all.filter(\.isCurrent) }
            }
        }
        return all
    }

    private static func label(_ index: Int, width: CGFloat, current: Int, size: CGSize) -> Label {
        let edge: CGFloat = 12
        let middle: CGFloat = width * (CGFloat(index) * 2 + 1) / 8
        let furthest: CGFloat = max(edge, width - edge - size.width)
        let left: CGFloat = min(max(middle - size.width / 2, edge), furthest)
        // Am tiefsten liegt der Bogen über dem Rand des Wortes, der der Mitte am nächsten ist.
        let fromLeft: CGFloat = left - width / 2
        let fromRight: CGFloat = width / 2 - (left + size.width)
        let nearest: CGFloat = max(0, fromLeft, fromRight)
        let line: CGFloat = index == current ? 7 : 3.5
        let top: CGFloat = line - LensArc.inset + 4 - rise(nearest, radius: LensArc.radius(width: width))
        return Label(id: index, isCurrent: index == current, frame: CGRect(origin: CGPoint(x: left, y: top), size: size))
    }

    /// Platz, den die Wörter unter dem Bild brauchen.
    static func height(_ labels: [Label]) -> CGFloat { max(0, labels.map(\.frame.maxY).max() ?? 0) }
}

/// Ein Abschnitt der Skala auf dem Bogen von `LensArc`.
struct ScaleArc: Shape {
    let index: Int

    func path(in rect: CGRect) -> Path {
        guard rect.width > 100 else { return Path() }
        let radius: CGFloat = LensArc.radius(width: rect.width)
        let center = CGPoint(x: rect.midX, y: rect.maxY - LensArc.inset - radius)
        let edges: [CGFloat] = UrgencyScale.edges(width: rect.width)
        // Winkel von der Senkrechten aus; zwischen zwei Abschnitten bleibt eine kleine Lücke.
        let gap = 0.019
        let from: Double = Double(asin(edges[index] / radius)) + gap
        let to: Double = Double(asin(edges[index + 1] / radius)) - gap
        var path = Path()
        path.addArc(center: center, radius: radius, startAngle: .radians(.pi / 2 - to), endAngle: .radians(.pi / 2 - from), clockwise: false)
        return path
    }
}

/// Das Foto über die volle Breite, darunter der Bogen: mit Skala, wenn es eine Stufe gibt, sonst der ganze Ring in einer Farbe.
struct ScalePicture: View {
    let image: UIImage
    let level: Urgency
    let action: () -> Void
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @State private var isShown = false

    static let quiet = Palette.dynamic(0xCBD5E1, 0x4A5766)

    var body: some View {
        Button(action: action) {
            Color.clear
                .overlay { Image(uiImage: image).resizable().scaledToFill() }
                .clipShape(LensArc())
                .overlay { ring }
                .contentShape(LensArc())
        }
        .buttonStyle(.plain)
        .accessibilityLabel(T("result.photo"))
        .opacity(isShown ? 1 : 0)
        .onAppear { withAnimation(reduceMotion ? nil : .easeOut(duration: 0.3)) { isShown = true } }
        .clipped()
    }

    @ViewBuilder
    private var ring: some View {
        if let current = UrgencyScale.index(level) {
            ZStack {
                LensArc().stroke(Palette.page, lineWidth: 12)
                ForEach(UrgencyScale.levels.indices, id: \.self) { index in
                    ScaleArc(index: index)
                        .stroke(index == current ? level.color : Self.quiet, lineWidth: index == current ? 14 : 7)
                }
            }
        } else {
            ZStack {
                LensArc().stroke(Palette.rim, lineWidth: 12)
                LensArc().stroke(level.color, lineWidth: 7)
            }
        }
    }
}

/// Die Wörter unter dem Bogen. Vorgelesen wird die Überschrift darunter, sie sagt dasselbe als Satz.
struct ScaleLabels: View {
    let current: Int
    let width: CGFloat
    @ScaledMetric(relativeTo: .body) private var unit: CGFloat = 1

    var body: some View {
        let fit = Self.fit(UrgencyScale.levels.map(\.short), current: current, width: width, unit: unit)
        let labels: [UrgencyScale.Label] = fit.labels
        ZStack(alignment: .topLeading) {
            Color.clear
            ForEach(labels) { label in
                Text(UrgencyScale.levels[label.id].short)
                    .font(.system(size: label.isCurrent ? fit.large : fit.small, weight: label.isCurrent ? .bold : .medium))
                    .foregroundStyle(label.isCurrent ? Palette.ink : Palette.muted)
                    .lineLimit(1)
                    .fixedSize()
                    .position(x: label.frame.midX, y: label.frame.midY)
            }
        }
        .frame(width: width, height: UrgencyScale.height(labels))
        .accessibilityHidden(true)
    }

    /// Wörter so groß, dass alle vier Platz haben: 16 und 18 Punkt, in einer engen Sprache 14 und 17.
    static func fit(_ words: [String], current: Int, width: CGFloat, unit: CGFloat = 1) -> (labels: [UrgencyScale.Label], small: CGFloat, large: CGFloat) {
        func labels(_ small: CGFloat, _ large: CGFloat) -> [UrgencyScale.Label] {
            let sizes: [CGSize] = words.indices.map { size(words[$0], points: $0 == current ? large : small, isCurrent: $0 == current) }
            return UrgencyScale.labels(width: width, current: current, sizes: sizes)
        }
        let wide: [UrgencyScale.Label] = labels(16 * unit, 18 * unit)
        if wide.count == words.count { return (wide, 16 * unit, 18 * unit) }
        return (labels(14 * unit, 17 * unit), 14 * unit, 17 * unit)
    }

    /// Gemessen mit 6 % Luft.
    static func size(_ text: String, points: CGFloat, isCurrent: Bool) -> CGSize {
        let font = UIFont.systemFont(ofSize: points, weight: isCurrent ? .bold : .medium)
        let measured: CGSize = (text as NSString).size(withAttributes: [.font: font])
        return CGSize(width: (measured.width * 1.06).rounded(.up), height: font.lineHeight.rounded(.up))
    }
}

/// Erste Seite des Ergebnisses: Das Bild (erste Teilansicht) bekommt den Platz, den die Blöcke darunter lassen. Was auch neben dem kleinsten
/// Bild nicht mehr ganz passt, beginnt unter dem Ausschnitt, keine Zeile steht halb über den Knöpfen.
struct PictureFirst: Layout {
    let viewport: CGFloat
    let least: CGFloat
    let most: CGFloat
    /// Bei sehr großer Schrift aus: kleinstes Bild, alles direkt untereinander.
    let fills: Bool
    /// Unten läuft der Inhalt weich aus, dort steht nichts.
    static let edge: CGFloat = 20

    struct Plan: Equatable {
        let picture: CGFloat
        let tops: [CGFloat]
        let total: CGFloat
    }

    static func plan(_ heights: [CGFloat], viewport: CGFloat, least: CGFloat, most: CGFloat, fills: Bool) -> Plan {
        let room: CGFloat = viewport - edge
        var used: CGFloat = 0
        var fitting = 0
        for height in heights {
            guard least + used + height <= room else { break }
            used += height
            fitting += 1
        }
        let isFitted: Bool = fills && fitting > 0
        let picture: CGFloat = isFitted ? min(max(most, least), room - used) : least
        var tops: [CGFloat] = []
        var y: CGFloat = picture
        for (index, height) in heights.enumerated() {
            if isFitted, index == fitting { y = max(y, viewport) }
            tops.append(y)
            y += height
        }
        return Plan(picture: picture, tops: tops, total: isFitted ? max(y, viewport) : y)
    }

    private func plan(_ subviews: Subviews, width: CGFloat) -> Plan {
        let heights: [CGFloat] = subviews.dropFirst().map { $0.sizeThatFits(ProposedViewSize(width: width, height: nil)).height }
        return Self.plan(heights, viewport: viewport, least: least, most: most, fills: fills)
    }

    func sizeThatFits(proposal: ProposedViewSize, subviews: Subviews, cache: inout ()) -> CGSize {
        let width: CGFloat = proposal.width ?? 0
        return CGSize(width: width, height: plan(subviews, width: width).total)
    }

    func placeSubviews(in bounds: CGRect, proposal: ProposedViewSize, subviews: Subviews, cache: inout ()) {
        guard let first = subviews.first else { return }
        let result: Plan = plan(subviews, width: bounds.width)
        first.place(at: bounds.origin, proposal: ProposedViewSize(width: bounds.width, height: result.picture))
        for (view, top) in zip(subviews.dropFirst(), result.tops) {
            view.place(at: CGPoint(x: bounds.minX, y: bounds.minY + top), proposal: ProposedViewSize(width: bounds.width, height: nil))
        }
    }
}

extension View {
    /// Ein Block auf der ersten Seite.
    func resultBlock(top: CGFloat) -> some View {
        fixedSize(horizontal: false, vertical: true)
            .frame(maxWidth: .infinity, alignment: .leading)
            .padding(.horizontal, 24)
            .padding(.top, top)
    }
}
