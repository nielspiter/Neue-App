import SwiftUI
import PhotoCore

/// Eine Körperlinie als Form: Scheitel oben, Fußsohle unten, Rumpfmitte in der Mitte der Fläche.
struct ContourShape: Shape {
    let outline: BodyOutline

    func path(in rect: CGRect) -> Path {
        var path = Path()
        guard outline.points.count > 2 else { return path }
        path.addLines(outline.points.map { Self.place(outline.inBody($0), in: rect) })
        path.closeSubpath()
        return path
    }

    /// Rand oben und unten, damit die dicke Linie nicht angeschnitten wird.
    static let inset: CGFloat = 4

    static func place(_ point: CGPoint, in rect: CGRect) -> CGPoint {
        let height = rect.height - inset * 2
        return CGPoint(x: rect.midX + point.x * height, y: rect.minY + inset + point.y * height)
    }
}

/// Linie aus Punkten in Körper-Maßen (Beispiel-Linie, Zwischenstand auf der Zeitleiste).
struct LineShape: Shape {
    let points: [CGPoint]

    func path(in rect: CGRect) -> Path {
        var path = Path()
        guard points.count > 2 else { return path }
        path.addLines(points.map { ContourShape.place($0, in: rect) })
        path.closeSubpath()
        return path
    }
}

/// Körperlinie genau über ihrem Foto, wenn das Foto die Fläche füllt (wie `scaledToFill`, mittig beschnitten).
struct PhotoLine: Shape {
    let outline: BodyOutline
    /// Breite durch Höhe des Fotos.
    let aspect: CGFloat

    func path(in rect: CGRect) -> Path {
        var path = Path()
        guard outline.points.count > 2 else { return path }
        let height = max(rect.height, rect.width / max(aspect, 0.01))
        let left = rect.minX + (rect.width - height * aspect) / 2
        let top = rect.minY + (rect.height - height) / 2
        path.addLines(outline.points.map { CGPoint(x: left + $0.x * height, y: top + $0.y * height) })
        path.closeSubpath()
        return path
    }
}

/// Markenzeichen: alle Körperlinien übereinander. Älteste dünn und hell, heute kräftig in der Aktionsfarbe.
struct ContourStack: View {
    @Environment(\.theme) private var theme
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    /// Älteste zuerst.
    let outlines: [BodyOutline]
    var draws = true
    /// `false`: Keine Linie steht hervor (die Aufnahmen lassen sich nicht vergleichen).
    var highlightsNewest = true
    @State private var shown: CGFloat = 0

    var body: some View {
        ZStack {
            if outlines.isEmpty {
                if let template = ExampleBody.template {
                    ContourShape(outline: template)
                        .stroke(Ink.lineOld, style: StrokeStyle(lineWidth: 1.5, lineCap: .round, dash: [5, 6]))
                }
            } else {
                ForEach(outlines.indices, id: \.self) { index in
                    line(index)
                }
            }
        }
        .onAppear {
            if reduceMotion || !draws { shown = 1 } else { withAnimation(.easeInOut(duration: 1.1)) { shown = 1 } }
        }
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(outlines.isEmpty ? T("contour.a11y.empty") : T("contour.a11y", outlines.count))
    }

    @ViewBuilder
    private func line(_ index: Int) -> some View {
        let isNewest = highlightsNewest && index == outlines.count - 1
        if isNewest {
            ContourShape(outline: outlines[index])
                .trim(from: 0, to: shown)
                .stroke(theme.accent, style: StrokeStyle(lineWidth: 2.5, lineCap: .round, lineJoin: .round))
        } else {
            ContourShape(outline: outlines[index])
                .stroke(Ink.line(index, of: highlightsNewest ? outlines.count - 1 : outlines.count), style: StrokeStyle(lineWidth: index == 0 ? 1 : 1.4, lineJoin: .round))
        }
    }
}

/// Maßlinien an Schultern und Taille mit der Veränderung. Nur zeigen, wenn beide Fotos gleich ausgerichtet sind.
struct ContourMeasures: View {
    let outline: BodyOutline
    let comparison: OutlineComparison

    var body: some View {
        GeometryReader { geo in
            let rect = CGRect(origin: .zero, size: geo.size)
            if let span = outline.shoulders, let change = comparison.shoulders {
                measure(span, change, title: T("measure.shoulders"), in: rect)
            }
            if let span = outline.waist, let change = comparison.waist {
                measure(span, change, title: T("measure.waist"), in: rect)
            }
        }
        .dynamicTypeSize(...DynamicTypeSize.large)
        .accessibilityHidden(true)
    }

    private func measure(_ span: BodyOutline.Span, _ change: OutlineComparison.Change, title: String, in rect: CGRect) -> some View {
        let left = ContourShape.place(outline.inBody(CGPoint(x: span.left, y: span.y)), in: rect)
        let right = ContourShape.place(outline.inBody(CGPoint(x: span.right, y: span.y)), in: rect)
        // Die Beschriftung steht rechts neben den Händen, die Maßlinie läuft dorthin aus.
        let labelX = min(rect.midX + rect.height * 0.215, rect.maxX - 74)
        return ZStack(alignment: .topLeading) {
            Path { path in
                path.move(to: left)
                path.addLine(to: right)
                for end in [left, right] {
                    path.move(to: CGPoint(x: end.x, y: end.y - 5))
                    path.addLine(to: CGPoint(x: end.x, y: end.y + 5))
                }
            }
            .stroke(Ink.text, lineWidth: 1)
            Path { path in
                path.move(to: right)
                path.addLine(to: CGPoint(x: labelX - 4, y: right.y))
            }
            .stroke(Ink.sub, style: StrokeStyle(lineWidth: 0.8, dash: [2, 3]))
            VStack(alignment: .leading, spacing: 0) {
                Text(title).font(.caption).foregroundStyle(Ink.sub)
                Text(change.text).font(.wide(.subheadline, .semibold)).monospacedDigit().foregroundStyle(Ink.text)
            }
            .lineLimit(1)
            .minimumScaleFactor(0.7)
            .frame(width: max(rect.maxX - labelX, 40), alignment: .leading)
            .position(x: labelX + max(rect.maxX - labelX, 40) / 2, y: right.y)
        }
    }
}

/// Foto, so verschoben und vergrößert, dass der Körper immer gleich groß an derselben Stelle steht.
/// Ohne Linie (Körper nicht gefunden) füllt das Foto die Fläche.
struct AlignedPhoto: View {
    let image: UIImage?
    let outline: BodyOutline?

    static let bodyShare: CGFloat = 0.9

    /// Rahmen des ganzen Fotos in einer Fläche der Größe `size`.
    static func frame(for outline: BodyOutline, in size: CGSize) -> CGRect {
        let height = size.height * bodyShare / CGFloat(max(outline.bodyHeight, 0.05))
        let top = size.height * (1 - bodyShare) / 2 - CGFloat(outline.top) * height
        return CGRect(x: size.width / 2 - CGFloat(outline.axis) * height, y: top, width: height * CGFloat(outline.aspect), height: height)
    }

    var body: some View {
        GeometryReader { geo in
            ZStack {
                Ink.hair
                if let image {
                    if let outline, !outline.isCutOff {
                        let frame = Self.frame(for: outline, in: geo.size)
                        Image(uiImage: image)
                            .resizable()
                            .frame(width: frame.width, height: frame.height)
                            .position(x: frame.midX, y: frame.midY)
                    } else {
                        Image(uiImage: image).resizable().scaledToFill()
                            .frame(width: geo.size.width, height: geo.size.height)
                    }
                }
            }
            .frame(width: geo.size.width, height: geo.size.height)
            .clipped()
        }
    }
}

/// Foto mit der gefundenen Körperlinie darüber (Ergebnis-Seite).
struct PhotoWithContour: View {
    @Environment(\.theme) private var theme
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    let image: UIImage
    let outline: BodyOutline?
    @State private var shown: CGFloat = 0

    var body: some View {
        GeometryReader { geo in
            ZStack {
                Image(uiImage: image).resizable().scaledToFill()
                    .frame(width: geo.size.width, height: geo.size.height)
                if let outline {
                    PhotoLine(outline: outline, aspect: image.size.width / max(image.size.height, 1))
                    .trim(from: 0, to: shown)
                    .stroke(theme.accent, style: StrokeStyle(lineWidth: 2, lineCap: .round, lineJoin: .round))
                    .onAppear {
                        if reduceMotion { shown = 1 } else { withAnimation(.easeInOut(duration: 1.2)) { shown = 1 } }
                    }
                }
            }
            .clipped()
        }
        .clipShape(RoundedRectangle(cornerRadius: 16, style: .continuous))
        .accessibilityHidden(true)
    }
}

/// Kleines Bild eines Check-ins in Listen: die gezeichnete Linie statt des Körperfotos. So liegt beim Blättern
/// kein Körperfoto offen. Ohne Linie steht ein leerer Rahmen da.
struct ContourThumb: View {
    let outline: BodyOutline?

    var body: some View {
        Group {
            if let outline {
                ContourShape(outline: outline).stroke(Ink.text, style: StrokeStyle(lineWidth: 1.4, lineJoin: .round))
            } else {
                RoundedRectangle(cornerRadius: 6, style: .continuous)
                    .strokeBorder(Ink.lineOld, style: StrokeStyle(lineWidth: 1, dash: [3, 3]))
                    .padding(6)
            }
        }
        .frame(width: 44, height: 72)
        .accessibilityHidden(true)
    }
}

/// Alle Linien zwischen Vorher und Nachher mit Zeitleiste darunter: Am Punkt ziehen, und die Linie wandert von Foto zu Foto.
struct LineTimeline: View {
    struct Entry: Equatable {
        let date: Date
        let outline: BodyOutline
    }

    @Environment(\.theme) private var theme
    /// Nur brauchbare Linien, älteste zuerst, mindestens zwei.
    let entries: [Entry]
    let comparison: OutlineComparison
    let showsNumbers: Bool

    /// 0 = Vorher, 1 = Nachher.
    @State private var position: Double = ScreenshotSupport.timeline ?? 1

    private var stops: [Double] { LineMorph.stops(entries.map(\.date)) }
    private var isAtEnd: Bool { position > 0.995 }

    var body: some View {
        let stops = self.stops
        let place = LineMorph.segment(at: position, stops: stops)
        let nearest = LineMorph.nearest(to: position, stops: stops)
        return VStack(alignment: .leading, spacing: 4) {
            figure(place)
            track(stops, nearest: nearest)
        }
        .onChange(of: nearest) { _, _ in Haptics.tick() }
    }

    private func figure(_ place: (index: Int, part: Double)) -> some View {
        ZStack {
            ForEach(entries.indices.dropLast(), id: \.self) { index in
                ContourShape(outline: entries[index].outline)
                    .stroke(Ink.line(index, of: entries.count - 1), style: StrokeStyle(lineWidth: index == 0 ? 1 : 1.4, lineJoin: .round))
            }
            if !isAtEnd, let last = entries.last {
                ContourShape(outline: last.outline)
                    .stroke(Ink.lineOld, style: StrokeStyle(lineWidth: 1, lineJoin: .round))
            }
            LineShape(points: LineMorph.points(from: entries[place.index].outline, to: entries[place.index + 1].outline, part: place.part))
                .stroke(theme.accent, style: StrokeStyle(lineWidth: 2.6, lineCap: .round, lineJoin: .round))
            if isAtEnd, showsNumbers, comparison.isComparable, let last = entries.last {
                ContourMeasures(outline: last.outline, comparison: comparison)
            }
        }
        .frame(height: 430)
        .overlay(alignment: .topLeading) {
            Text(caption(place)).font(.footnote).foregroundStyle(Ink.sub).lineLimit(2).frame(maxWidth: 110, alignment: .leading)
        }
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(T("contour.a11y", entries.count))
    }

    /// Nur an einem Termin steht ein Datum. Dazwischen ist die Linie gerechnet, und das steht auch da.
    private func caption(_ place: (index: Int, part: Double)) -> String {
        if place.part < 0.02 { return entries[place.index].date.longDay }
        if place.part > 0.98 { return entries[place.index + 1].date.longDay }
        return T("compare.between")
    }

    private func track(_ stops: [Double], nearest: Int) -> some View {
        GeometryReader { geo in
            let inset: CGFloat = 13
            let width = max(geo.size.width - inset * 2, 1)
            let knob = inset + width * CGFloat(position)
            ZStack {
                Path { path in
                    path.move(to: CGPoint(x: inset, y: 22))
                    path.addLine(to: CGPoint(x: inset + width, y: 22))
                    for stop in stops {
                        let x = inset + width * CGFloat(stop)
                        path.move(to: CGPoint(x: x, y: 13))
                        path.addLine(to: CGPoint(x: x, y: 31))
                    }
                }
                .stroke(Ink.sub, style: StrokeStyle(lineWidth: 1.5, lineCap: .round))
                Circle().fill(theme.accent)
                    .overlay { Circle().strokeBorder(Ink.ground, lineWidth: 3) }
                    .frame(width: 30, height: 30)
                    .position(x: knob, y: 22)
            }
            .contentShape(Rectangle())
            .gesture(
                DragGesture(minimumDistance: 0)
                    .onChanged { value in position = min(max(Double((value.location.x - inset) / width), 0), 1) }
                    .onEnded { _ in
                        let target = LineMorph.nearest(to: position, stops: stops)
                        withAnimation(.snappy) { position = stops[target] }
                    }
            )
        }
        .frame(height: 44)
        .accessibilityElement()
        .accessibilityLabel(T("compare.track"))
        .accessibilityValue(entries[nearest].date.longDay)
        .accessibilityAdjustableAction { direction in
            switch direction {
            case .increment: position = stops[min(nearest + 1, stops.count - 1)]
            case .decrement: position = stops[max(nearest - 1, 0)]
            @unknown default: break
            }
        }
    }
}
