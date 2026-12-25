import SwiftUI

/// Streifen aus dem Originalfoto über die volle Breite: gerade Kanten, kein Schatten. Das Foto liegt 10 pt vom Rand und läuft ringsum
/// in die Farbe des Papiers aus, damit keine Kante des Ausschnitts zu sehen ist.
struct PaperBand: View {
    @Environment(\.colorScheme) private var scheme
    /// `nil`, solange noch geschnitten wird; die Höhe steht schon fest.
    let cut: LineCut?
    let aspect: CGFloat
    /// Statt des Fotos nur die freigestellte Tinte.
    var ink: InkLine? = nil
    /// Abgeblendete Teile, als Anteil der Höhe.
    var dims: [ClosedRange<CGFloat>] = []
    var width: CGFloat = StyleMetrics.screenWidth

    static let inset: CGFloat = 10
    private static let fade: CGFloat = 14

    private var photoWidth: CGFloat { max(1, width - 2 * Self.inset) }
    private var height: CGFloat { max(20, (photoWidth / max(0.3, aspect)).rounded()) }

    var body: some View {
        ZStack {
            if let ink {
                Image(uiImage: ink.image).renderingMode(.template).resizable().foregroundStyle(Ink.text)
                    .frame(width: photoWidth, height: height)
                dimming(Ink.desk)
            } else {
                let paper = cut?.paper ?? Ink.hair
                paper
                if let cut {
                    Image(uiImage: cut.image).resizable().frame(width: photoWidth, height: height)
                        .overlay { edges(paper) }
                    dimming(paper)
                    if scheme == .dark { Color.black.opacity(0.16) }
                }
            }
        }
        .frame(width: width, height: height)
        .clipped()
        .accessibilityHidden(true)
    }

    private func edges(_ paper: Color) -> some View {
        let clear = paper.opacity(0)
        let rim = min(6, 0.12 * height)
        return ZStack {
            HStack(spacing: 0) {
                LinearGradient(colors: [paper, clear], startPoint: .leading, endPoint: .trailing).frame(width: Self.fade)
                Spacer(minLength: 0)
                LinearGradient(colors: [clear, paper], startPoint: .leading, endPoint: .trailing).frame(width: Self.fade)
            }
            VStack(spacing: 0) {
                LinearGradient(colors: [paper, clear], startPoint: .top, endPoint: .bottom).frame(height: rim)
                Spacer(minLength: 0)
                LinearGradient(colors: [clear, paper], startPoint: .top, endPoint: .bottom).frame(height: rim)
            }
        }
    }

    private func dimming(_ paper: Color) -> some View {
        ZStack(alignment: .top) {
            Color.clear
            ForEach(dims.indices, id: \.self) { index in
                paper.opacity(0.55)
                    .frame(height: max(0, dims[index].upperBound - dims[index].lowerBound) * height)
                    .offset(y: dims[index].lowerBound * height)
            }
        }
        .frame(width: width, height: height)
    }
}

/// Streifen einer oder mehrerer Zeilen einer Seite; schneidet sich selbst zurecht.
struct SourceBand: View {
    let source: PageSource
    /// Zeilen derselben Seite, von oben nach unten.
    let lines: [ReadLine]
    /// Nur diese Zeile bleibt kräftig, ihre Nachbarn sind abgeblendet.
    var current: ReadLine? = nil
    @State private var loaded: (key: String, cut: LineCut)?

    var body: some View {
        let key = CutStore.key(source, lines)
        let cut = loaded?.key == key ? loaded?.cut : CutStore.ready(source, lines)
        PaperBand(cut: cut, aspect: cut?.aspect ?? 14 / CGFloat(max(1, lines.count)), dims: dims)
            .task(id: key) {
                guard let made = await CutStore.cut(source, lines), !Task.isCancelled else { return }
                loaded = (key, made)
            }
    }

    private var dims: [ClosedRange<CGFloat>] {
        guard let current, lines.count > 1 else { return [] }
        let all = CutStore.place(lines, in: source.page), own = source.page.position(current)
        let margin = LineGeometry.margin(top: all.top, bottom: all.bottom)
        let from = max(0, all.top - margin), size = min(1, all.bottom + margin) - from
        guard size > 0 else { return [] }
        let top = min(1, max(0, CGFloat((own.top - from) / size))), bottom = min(1, max(top, CGFloat((own.bottom - from) / size)))
        return [0...top, bottom...1].filter { $0.upperBound - $0.lowerBound > 0.02 }
    }
}

/// Kleiner Ausschnitt mit geraden Kanten: die Wörter, um die es geht, sonst die ganze Zeile.
struct SourceClip: View {
    @Environment(\.colorScheme) private var scheme
    let source: PageSource
    let line: ReadLine
    let slots: Range<Int>?
    /// Größte Höhe; schmale Ausschnitte werden bis dahin vergrößert.
    var maxHeight: CGFloat = 72
    /// Größte Breite für einzelne Wörter, die dafür höher werden dürfen; `nil` = Breite des Inhalts.
    var maxWidth: CGFloat? = nil
    @State private var cut: LineCut?
    @State private var ink: InkLine?
    @State private var isReady = false

    var body: some View {
        ZStack(alignment: .topLeading) {
            if isReady, let cut {
                let part = Self.part(slots, ink: ink, size: cut.image.size)
                let high = max(1, cut.image.size.height), wide = max(1, part.upperBound - part.lowerBound)
                // Ein kurzes Wort darf höher werden, sonst ist die Schrift kaum zu erkennen.
                let grown = maxWidth == nil ? maxHeight / high : max(maxHeight / high, min(108 / high, 140 / wide))
                let scale = min(grown, (maxWidth ?? StyleMetrics.contentWidth) / wide)
                Image(uiImage: cut.image).resizable()
                    .frame(width: cut.image.size.width * scale, height: cut.image.size.height * scale)
                    .offset(x: -part.lowerBound * scale)
                    .frame(width: (part.upperBound - part.lowerBound) * scale, height: cut.image.size.height * scale, alignment: .topLeading)
                    .clipped()
                    .overlay { if scheme == .dark { Color.black.opacity(0.16) } }
            } else {
                Ink.hair.frame(width: 160, height: maxHeight)
            }
        }
        .accessibilityHidden(true)
        .task(id: CutStore.key(source, [line])) {
            let made = await CutStore.cut(source, [line])
            if slots != nil { ink = await CutStore.ink(source, line) }
            guard !Task.isCancelled else { return }
            cut = made
            isReady = true
        }
    }

    /// Ausschnitt in Bildpunkten: die Wörter mit etwas Rand, nie in das Nachbarwort hinein.
    static func part(_ slots: Range<Int>?, ink: InkLine?, size: CGSize) -> Range<CGFloat> {
        guard let ink, !ink.words.isEmpty else { return 0..<max(1, size.width) }
        let scale = size.width / max(1, ink.width)
        let rand = 0.3 * ink.height
        guard let slots, slots.lowerBound >= 0, slots.upperBound <= ink.words.count, !slots.isEmpty else {
            return max(0, ink.left - rand) * scale..<max(1, min(ink.width, ink.right + rand)) * scale
        }
        let first = ink.words[slots.lowerBound].start, last = ink.words[slots.upperBound - 1].end
        let before = slots.lowerBound > 0 ? ink.words[slots.lowerBound - 1].end : 0
        let after = slots.upperBound < ink.words.count ? ink.words[slots.upperBound].start : ink.width
        let from = max(0, before + 2, first - rand), to = min(ink.width, after - 2, last + rand)
        let left = min(from, first), right = max(to, last)
        return left * scale..<max(left + 1, right) * scale
    }
}

/// Ein Wort groß in der Mitte eines Streifens, unterstrichen; die Nachbarwörter sind abgeblendet.
struct WordBand: View {
    @Environment(\.colorScheme) private var scheme
    let source: PageSource
    let line: ReadLine
    let slots: Range<Int>?
    @State private var cut: LineCut?
    @State private var ink: InkLine?

    private static let maxHeight: CGFloat = 96

    var body: some View {
        Group {
            if let cut, let words = place {
                band(cut, words)
            } else {
                PaperBand(cut: cut, aspect: cut?.aspect ?? 14)
            }
        }
        .accessibilityHidden(true)
        .task(id: CutStore.key(source, [line])) {
            cut = CutStore.ready(source, [line])
            var found: InkLine?
            if slots != nil { found = await CutStore.ink(source, line) }
            let made = await CutStore.cut(source, [line])
            guard !Task.isCancelled else { return }
            ink = found
            cut = made
        }
    }

    /// Lage des Worts und die Grenzen zu den Nachbarn, als Anteil der Breite.
    private var place: (from: CGFloat, to: CGFloat, left: CGFloat, right: CGFloat)? {
        guard let ink, let slots, !slots.isEmpty, slots.upperBound <= ink.words.count, ink.width > 0 else { return nil }
        let first = ink.words[slots.lowerBound].start, last = ink.words[slots.upperBound - 1].end
        let left = slots.lowerBound > 0 ? (ink.words[slots.lowerBound - 1].end + first) / 2 : 0
        let right = slots.upperBound < ink.words.count ? (last + ink.words[slots.upperBound].start) / 2 : ink.width
        guard last > first else { return nil }
        return (first / ink.width, last / ink.width, left / ink.width, right / ink.width)
    }

    private func band(_ cut: LineCut, _ word: (from: CGFloat, to: CGFloat, left: CGFloat, right: CGFloat)) -> some View {
        let width = StyleMetrics.screenWidth, size = cut.image.size
        let scale = min(Self.maxHeight / max(1, size.height), 0.62 * width / max(1, (word.to - word.from) * size.width))
        let full = size.width * scale, height = max(40, size.height * scale)
        let shift = width / 2 - (word.from + word.to) / 2 * full
        let left = word.left * full + shift, right = word.right * full + shift
        return ZStack(alignment: .topLeading) {
            cut.paper
            Image(uiImage: cut.image).resizable().frame(width: full, height: size.height * scale).offset(x: shift)
            cut.paper.opacity(0.6).frame(width: max(0, left))
            cut.paper.opacity(0.6).frame(width: max(0, width - right)).offset(x: right)
            if scheme == .dark { Color.black.opacity(0.16) }
            Capsule().fill(Ink.accent).frame(width: (word.to - word.from) * full, height: 3)
                .offset(x: word.from * full + shift, y: height - 11)
        }
        .frame(width: width, height: height, alignment: .topLeading)
        .clipped()
    }
}
