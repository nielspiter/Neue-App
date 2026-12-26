import SwiftUI

/// Unsicheres Wort im Streifen: seine Lage als Anteil der Breite.
struct BandSpot: Identifiable {
    let word: UncertainWord
    let place: ClosedRange<CGFloat>
    var id: String { "\(word.text)|\(place.lowerBound)" }
}

/// Streifen aus dem Originalfoto über die volle Breite: gerade Kanten, kein Schatten. Das Foto liegt 10 pt vom Rand und läuft ringsum
/// in die Farbe des Papiers aus, damit keine Kante des Ausschnitts zu sehen ist. Vergrößert (`zoom`) zeigt er einen Teil der Zeile (`part`).
struct PaperBand: View {
    @Environment(\.colorScheme) private var scheme
    /// `nil`, solange noch geschnitten wird; die Höhe steht schon fest.
    let cut: LineCut?
    let aspect: CGFloat
    /// Statt des Fotos nur die freigestellte Tinte.
    var ink: InkLine? = nil
    /// Abgeblendete Teile, als Anteil von Breite und Höhe des Fotos.
    var dims: [CGRect] = []
    var zoom: CGFloat = 1
    /// Nur dieser Teil der Breite; der Rest liegt unter Papier.
    var part: ClosedRange<CGFloat>? = nil
    /// Unsichere Wörter; antippen öffnet sie.
    var spots: [BandSpot] = []
    var onSpot: (UncertainWord) -> Void = { _ in }
    var width: CGFloat = StyleMetrics.screenWidth

    static let inset: CGFloat = 10
    /// Zeilen, die gerade nicht gelesen werden, stehen niedriger da.
    static let quiet: CGFloat = 0.84
    private static let fade: CGFloat = 14

    static func photoWidth(_ width: CGFloat, zoom: CGFloat) -> CGFloat { max(1, width - 2 * inset) * zoom }

    private var photoWidth: CGFloat { Self.photoWidth(width, zoom: zoom) }
    /// Reicht auch nach dem Verschieben bis zum rechten Rand, sonst endet das Papier als Stufe.
    private var stripWidth: CGFloat { max(width + shift, photoWidth + 2 * Self.inset) }
    private var height: CGFloat { max(20, (photoWidth / max(0.3, aspect)).rounded()) }
    private var shift: CGFloat { (part?.lowerBound ?? 0) * photoWidth }

    var body: some View {
        strip
            .offset(x: -shift)
            .frame(width: width, height: height, alignment: .leading)
            .clipped()
            .contentShape(Rectangle())
            .accessibilityHidden(true)
    }

    /// Was neben dem gezeigten Teil steht, liegt ganz unter Papier.
    private var covered: [CGRect] {
        guard let part else { return [] }
        var out: [CGRect] = []
        if part.lowerBound > 0 { out.append(CGRect(x: 0, y: 0, width: part.lowerBound, height: 1)) }
        if part.upperBound < 1 { out.append(CGRect(x: part.upperBound, y: 0, width: 1 - part.upperBound, height: 1)) }
        return out
    }

    private var shownSpots: [BandSpot] {
        guard let part else { return spots }
        return spots.filter { $0.place.overlaps(part) }
    }

    private var strip: some View {
        ZStack(alignment: .leading) {
            if let ink {
                Image(uiImage: ink.image).renderingMode(.template).resizable().foregroundStyle(Ink.text)
                    .frame(width: photoWidth, height: height).padding(.leading, Self.inset)
                dimming(Ink.desk)
            } else {
                let paper = cut?.paper ?? Ink.hair
                paper
                if let cut {
                    Image(uiImage: cut.image).resizable().frame(width: photoWidth, height: height)
                        .overlay { edges(paper) }
                        .padding(.leading, Self.inset)
                    dimming(paper)
                    if scheme == .dark { Color.black.opacity(0.16) }
                }
            }
        }
        .frame(width: stripWidth, height: height)
        // Erst zusammensetzen: Sonst blendet eine Deckkraft von außen Papier, Foto und Ränder einzeln ab, und die Kante des Fotos wird sichtbar.
        .compositingGroup()
        .overlay(alignment: .topLeading) {
            if cut != nil { ForEach(shownSpots) { spot in marker(spot) } }
        }
    }

    private func marker(_ spot: BandSpot) -> some View {
        SpotMarker(spot: spot, photoWidth: photoWidth, height: height, onSpot: onSpot)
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

    /// Am Rand des Fotos reicht der Schleier darüber hinaus, damit dort keine helle Kante bleibt.
    private func veil(_ part: CGRect) -> CGRect {
        let left = part.minX <= 0 ? -20 : Self.inset + part.minX * photoWidth
        let right = part.maxX >= 1 ? stripWidth + 20 : Self.inset + part.maxX * photoWidth
        let top = part.minY <= 0 ? -10 : part.minY * height, bottom = part.maxY >= 1 ? height + 10 : part.maxY * height
        return CGRect(x: left, y: top, width: max(0, right - left), height: max(0, bottom - top))
    }

    private func dimming(_ paper: Color) -> some View {
        ZStack(alignment: .topLeading) {
            Color.clear
            ForEach(dims.indices, id: \.self) { index in
                let part = veil(dims[index])
                paper.opacity(0.68).frame(width: part.width, height: part.height).blur(radius: 2).offset(x: part.minX, y: part.minY)
            }
            ForEach(covered.indices, id: \.self) { index in
                let part = veil(covered[index])
                paper.frame(width: part.width, height: part.height).blur(radius: 2).offset(x: part.minX, y: part.minY)
            }
        }
        .frame(width: stripWidth, height: height)
    }
}

/// Unsicheres Wort auf dem Foto, wie im Text darunter: zarter Bernstein und Punkte unter dem Wort.
struct SpotMarker: View {
    let spot: BandSpot
    let photoWidth: CGFloat
    let height: CGFloat
    let onSpot: (UncertainWord) -> Void

    private var left: CGFloat { PaperBand.inset + spot.place.lowerBound * photoWidth - 4 }
    private var wide: CGFloat { (spot.place.upperBound - spot.place.lowerBound) * photoWidth + 8 }

    var body: some View {
        Button { onSpot(spot.word) } label: {
            ZStack(alignment: .bottom) {
                Ink.unsureLight.opacity(0.2)
                DotLine().stroke(Ink.unsureLight, style: StrokeStyle(lineWidth: 2.5, lineCap: .round, dash: [0.1, 5]))
                    .frame(height: 3).padding(.horizontal, 2).padding(.bottom, 1)
            }
            .frame(width: wide, height: height)
            // Der schmale Streifen ist niedriger als ein Finger.
            .contentShape(Rectangle().inset(by: min(0, (height - 44) / 2)))
        }
        .buttonStyle(.plain)
        .offset(x: left)
    }
}

/// Streifen einer Briefzeile in der Lesung. Die gelesene steht groß und in zwei Stufen untereinander, sodass die ganze Handschrift zu
/// sehen ist; die übrigen sind niedrig und ruhig.
struct LineStrip: View {
    let cut: LineCut?
    let aspect: CGFloat
    let ink: InkLine?
    let isActive: Bool
    var dims: [CGRect] = []
    let spots: [BandSpot]
    let onSpot: (UncertainWord) -> Void

    var body: some View {
        if isActive {
            let steps = cut?.steps ?? LineCut.halves
            let zoom = LineCut.zoom(of: steps)
            VStack(spacing: 0) {
                ForEach(steps.indices, id: \.self) { index in
                    PaperBand(cut: cut, aspect: aspect, ink: ink, dims: dims, zoom: zoom, part: steps[index], spots: spots, onSpot: onSpot)
                }
            }
        } else {
            PaperBand(cut: cut, aspect: aspect, ink: ink, dims: dims, zoom: PaperBand.quiet, spots: spots, onSpot: onSpot).opacity(0.9)
        }
    }
}

/// Waagerechte Linie in der Mitte.
private struct DotLine: Shape {
    func path(in rect: CGRect) -> Path {
        var path = Path()
        path.move(to: CGPoint(x: rect.minX, y: rect.midY))
        path.addLine(to: CGPoint(x: rect.maxX, y: rect.midY))
        return path
    }
}

/// Streifen einer oder mehrerer Zeilen einer Seite; schneidet sich selbst zurecht.
struct SourceBand: View {
    let source: PageSource
    /// Zeilen derselben Seite, von oben nach unten.
    let lines: [ReadLine]
    /// Nur die Wörter dieses Ausschnitts bleiben kräftig: genau die, die darunter stehen.
    var passage: Passage? = nil
    var zoom: CGFloat = 1
    /// Form, solange noch geschnitten wird.
    var estimate: CGFloat? = nil
    /// Unsichere Wörter je Zeile.
    var spots: [String: [BandSpot]] = [:]
    var onSpot: (UncertainWord, ReadLine) -> Void = { _, _ in }
    /// Antippen und langes Drücken gelten der Briefzeile unter dem Finger.
    var onLine: ((ReadLine) -> Void)? = nil
    var onHold: (ReadLine) -> Void = { _ in }
    @State private var loaded: (key: String, cut: LineCut)?
    /// Gefundene Satzenden in der ersten und letzten Zeile (Anteil der Breite).
    @State private var ends: (key: String, start: CGFloat?, end: CGFloat?)?

    private func spotKey(_ key: String) -> String {
        "\(key)|\(passage?.start.map { "\($0.line.id)-\($0.number)" } ?? "")|\(passage?.end.map { "\($0.line.id)-\($0.number)" } ?? "")"
    }

    var body: some View {
        let key = CutStore.key(source, lines)
        let cut = loaded?.key == key ? loaded?.cut : CutStore.ready(source, lines)
        let usual = estimate ?? 11 / CGFloat(max(1, lines.count))
        PaperBand(cut: cut, aspect: cut?.aspect ?? usual, dims: dims(spotKey(key), cut), zoom: zoom)
            .overlay(alignment: .topLeading) {
                if let cut, let onLine { touches(cut, onLine) }
            }
            .task(id: spotKey(key)) {
                guard let made = await CutStore.cut(source, lines), !Task.isCancelled else { return }
                loaded = (key, made)
                var start: CGFloat?, end: CGFloat?
                if let spot = passage?.start { start = await CutStore.place(of: spot, in: source) }
                if let spot = passage?.end { end = await CutStore.place(of: spot, in: source) }
                guard !Task.isCancelled else { return }
                ends = (spotKey(key), start, end)
            }
    }

    /// Stelle der Seite als Anteil der Höhe des Streifens.
    private func share(_ value: Double, _ cut: LineCut) -> CGFloat {
        let size = cut.bottom - cut.top
        return size > 0 ? min(1, max(0, CGFloat((value - cut.top) / size))) : 0
    }

    /// Grenze zwischen dieser Zeile und der darüber; oben und unten reicht sie bis zum Rand.
    private func border(above index: Int, _ cut: LineCut) -> CGFloat {
        guard index > 0 else { return 0 }
        guard index < lines.count else { return 1 }
        let over = source.page.position(lines[index - 1]).bottom, under = source.page.position(lines[index]).top
        return share((over + under) / 2, cut)
    }

    private func touches(_ cut: LineCut, _ onLine: @escaping (ReadLine) -> Void) -> some View {
        GeometryReader { geo in
            let high = geo.size.height
            ZStack(alignment: .topLeading) {
                ForEach(Array(lines.enumerated()), id: \.element.id) { index, line in
                    let top = border(above: index, cut) * high, bottom = border(above: index + 1, cut) * high
                    Color.clear.frame(width: geo.size.width, height: max(1, bottom - top))
                        .contentShape(Rectangle())
                        .onTapGesture { onLine(line) }
                        .onLongPressGesture(minimumDuration: 0.45) { onHold(line) }
                        .offset(y: top)
                }
                ForEach(lines) { line in markers(line, cut, high) }
            }
        }
        .accessibilityHidden(true)
    }

    private func markers(_ line: ReadLine, _ cut: LineCut, _ high: CGFloat) -> some View {
        let place = source.page.position(line)
        let isOnly = lines.count == 1
        let top = isOnly ? 0 : share(place.top, cut) * high
        let bottom = isOnly ? high : share(place.bottom, cut) * high
        return ForEach(spots[line.id] ?? []) { spot in
            SpotMarker(spot: spot, photoWidth: PaperBand.photoWidth(StyleMetrics.screenWidth, zoom: zoom), height: max(1, bottom - top)) { onSpot($0, line) }
                .offset(y: top)
        }
    }

    /// Was vor dem ersten und nach dem letzten gezeigten Wort steht.
    private func dims(_ key: String, _ cut: LineCut?) -> [CGRect] {
        guard let cut, let passage, let first = lines.first, let last = lines.last else { return [] }
        let known = ends?.key == key ? ends : nil
        let start = known?.start ?? passage.start.flatMap { CutStore.measured($0, in: source) }
        let end = known?.end ?? passage.end.flatMap { CutStore.measured($0, in: source) }
        guard cut.bottom > cut.top else { return [] }
        var out: [CGRect] = []
        if let start {
            let low = lines.count == 1 ? 1 : share(source.page.position(first).bottom, cut)
            out.append(CGRect(x: 0, y: 0, width: start, height: low))
        }
        if let end {
            let high = lines.count == 1 ? 0 : share(source.page.position(last).top, cut)
            out.append(CGRect(x: end, y: high, width: 1 - end, height: 1 - high))
        }
        return out
    }
}

/// Höherer Ausschnitt einer Seite für die Mappe: ihr Anfang, groß genug zum Wiedererkennen.
struct CoverBand: View {
    let source: PageSource
    @State private var cut: LineCut?

    var body: some View {
        PaperBand(cut: cut, aspect: PaperCut.coverAspect)
            .task(id: source.id) {
                let made = await CutStore.cover(source)
                guard !Task.isCancelled else { return }
                cut = made
            }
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
    /// Eng um die Schrift und immer genau `maxHeight` hoch, damit mehrere Ausschnitte gleich aussehen.
    var isEven = false
    @State private var cut: LineCut?
    @State private var ink: InkLine?
    @State private var isReady = false

    var body: some View {
        ZStack(alignment: .topLeading) {
            if isReady, let cut {
                clip(cut)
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

    private func clip(_ cut: LineCut) -> some View {
        let size = cut.image.size
        let part = Self.part(slots, ink: ink, size: size)
        let wide = max(1, part.upperBound - part.lowerBound), full = max(1, size.width)
        let rows = isEven ? cut.inkHeight(from: part.lowerBound / full, to: part.upperBound / full) : 0...1
        let top = rows.lowerBound * size.height
        let high = max(1, (rows.upperBound - rows.lowerBound) * size.height)
        let scale = min(maxHeight / high, StyleMetrics.contentWidth / wide)
        let shown = isEven ? maxHeight : high * scale
        // Ist ein langes Wort flacher als die gemeinsame Höhe, zeigt der Ausschnitt oben und unten mehr vom Foto, sonst Papier.
        let shift = (shown - high * scale) / 2 - top * scale
        return Image(uiImage: cut.image).resizable()
            .frame(width: size.width * scale, height: size.height * scale)
            .offset(x: -part.lowerBound * scale, y: shift)
            .frame(width: wide * scale, height: shown, alignment: .topLeading)
            .background(cut.paper)
            .clipped()
            .overlay { if scheme == .dark { Color.black.opacity(0.16) } }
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

    private static let maxHeight: CGFloat = 104
    /// Platz unter der Schrift für die Linie: Sie schneidet keine Unterlänge.
    private static let foot: CGFloat = 14

    var body: some View {
        Group {
            if let cut, let words = place {
                band(cut, words)
            } else {
                PaperBand(cut: cut, aspect: cut?.aspect ?? 11)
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
        let full = size.width * scale, photo = size.height * scale, height = max(40, photo + Self.foot)
        let shift = width / 2 - (word.from + word.to) / 2 * full
        let left = word.left * full + shift, right = word.right * full + shift
        return ZStack(alignment: .topLeading) {
            cut.paper
            Image(uiImage: cut.image).resizable().frame(width: full, height: photo)
                .overlay(alignment: .bottom) {
                    // Das Foto läuft unten in das Papier aus, auf dem die Linie steht.
                    LinearGradient(colors: [cut.paper.opacity(0), cut.paper], startPoint: .top, endPoint: .bottom).frame(height: 5)
                }
                .offset(x: shift)
            cut.paper.opacity(0.6).frame(width: max(0, left))
            cut.paper.opacity(0.6).frame(width: max(0, width - right)).offset(x: right)
            if scheme == .dark { Color.black.opacity(0.16) }
            Capsule().fill(Ink.accent).frame(width: (word.to - word.from) * full, height: 3)
                .offset(x: word.from * full + shift, y: photo + 3)
        }
        .frame(width: width, height: height, alignment: .topLeading)
        .clipped()
    }
}
