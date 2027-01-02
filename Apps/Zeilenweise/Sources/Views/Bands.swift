import SwiftUI

/// Unsicheres Wort im Streifen: seine Lage als Anteil der Breite.
struct BandSpot: Identifiable {
    let word: UncertainWord
    let place: ClosedRange<CGFloat>
    var id: String { "\(word.text)|\(place.lowerBound)" }
}

/// Handschrift über die volle Textbreite: nur die Tinte auf dem Grund der Seite, sonst das Foto. Das Foto liegt auf einem Streifen in der
/// Farbe seines Papiers, der von Rand zu Rand reicht, und läuft weich in ihn aus: gerade Kanten, keine Kante des Ausschnitts. Vergrößert (`zoom`) steht ein Teil der Zeile (`part`) da.
struct PaperBand: View {
    @Environment(\.colorScheme) private var scheme
    /// `nil`, solange noch geschnitten wird; die Höhe steht schon fest.
    let cut: LineCut?
    let aspect: CGFloat
    /// Statt des Fotos nur die freigestellte Tinte.
    var ink: InkLine? = nil
    /// Die Tinte wird noch gerechnet: Bis dahin bleibt der Platz leer, statt kurz das Foto zu zeigen.
    var isWaiting = false
    /// Abgeblendete Teile, als Anteil von Breite und Höhe des Fotos.
    var dims: [CGRect] = []
    var zoom: CGFloat = 1
    /// Nur dieser Teil der Breite; der Rest ist nicht zu sehen.
    var part: ClosedRange<CGFloat>? = nil
    /// Nicht die Stelle, die gerade gelesen wird: Die Handschrift tritt zurück, gleich groß.
    var isPale = false
    /// Unsichere Wörter; antippen öffnet sie.
    var spots: [BandSpot] = []
    var onSpot: (UncertainWord) -> Void = { _ in }
    var width: CGFloat = StyleMetrics.screenWidth

    /// Die Handschrift beginnt und endet dort, wo auch der Text darunter steht.
    static let inset: CGFloat = StyleMetrics.margin
    private static let fade: CGFloat = 16
    /// So viel nimmt eine Stelle weg, die nicht zum Text darunter gehört, wie die Nachbarwörter im Wort-Detail.
    private static let veil = 0.65
    /// Zeilen, die gerade nicht gelesen werden, treten nur wenig zurück und bleiben gut lesbar.
    private static let rest = 0.75

    static func photoWidth(_ width: CGFloat, zoom: CGFloat) -> CGFloat { max(1, width - 2 * inset) * zoom }

    private var photoWidth: CGFloat { Self.photoWidth(width, zoom: zoom) }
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

    /// Was neben dem gezeigten Teil steht, verschwindet ganz.
    private var covered: [CGRect] {
        guard let part else { return [] }
        var out: [CGRect] = []
        if part.lowerBound > 0 { out.append(CGRect(x: 0, y: 0, width: part.lowerBound, height: 1)) }
        if part.upperBound < 1 { out.append(CGRect(x: part.upperBound, y: 0, width: 1 - part.upperBound, height: 1)) }
        return out
    }

    private var shownSpots: [BandSpot] {
        guard !isWaiting, cut != nil else { return [] }
        guard let part else { return spots }
        return spots.filter { $0.place.overlaps(part) }
    }

    private var strip: some View {
        ZStack(alignment: .leading) {
            Color.clear
            picture.opacity(isPale ? Self.rest : 1).padding(.leading, Self.inset)
            erasers.compositingGroup().blendMode(.destinationOut)
        }
        .frame(width: stripWidth, height: height)
        // Erst zusammensetzen: Ausgeblendet wird nur die Handschrift, nicht der Grund dahinter.
        .compositingGroup()
        .background { paper }
        .overlay(alignment: .topLeading) {
            ForEach(shownSpots) { spot in marker(spot) }
        }
    }

    /// Papier hinter dem Foto. Was abgeblendet ist, wird blasser, das Papier bleibt durchgehend.
    @ViewBuilder private var paper: some View {
        if ink == nil, !isWaiting {
            (cut?.paper ?? Ink.hair).overlay { if scheme == .dark, cut != nil { Color.black.opacity(0.16) } }
        }
    }

    @ViewBuilder private var picture: some View {
        if let ink {
            Image(uiImage: ink.image).renderingMode(.template).resizable().interpolation(.high).foregroundStyle(Ink.text)
                .frame(width: photoWidth, height: height)
        } else if let cut, !isWaiting {
            Image(uiImage: cut.image).resizable()
                .frame(width: photoWidth, height: height)
                .overlay { if scheme == .dark { Color.black.opacity(0.16) } }
        }
    }

    private func marker(_ spot: BandSpot) -> some View {
        SpotMarker(spot: spot, photoWidth: photoWidth, height: height, isOnPhoto: ink == nil, onSpot: onSpot)
    }

    /// Alles hier wird aus der Handschrift herausgenommen: Nachbarsätze zum Teil, Verdecktes ganz, beim Foto auch die Ränder.
    private var erasers: some View {
        ZStack(alignment: .topLeading) {
            Color.clear
            ForEach(dims.indices, id: \.self) { index in eraser(dims[index], strength: Self.veil) }
            ForEach(covered.indices, id: \.self) { index in eraser(covered[index], strength: 1) }
            if ink == nil { rim }
        }
        // Die Schleier reichen über das Bild hinaus: oben links anlegen, sonst rutscht alles nach oben.
        .frame(width: stripWidth, height: height, alignment: .topLeading)
    }

    /// Am Rand reicht der Schleier über das Bild hinaus, damit dort nichts stehen bleibt.
    private func eraser(_ part: CGRect, strength: Double) -> some View {
        let left = part.minX <= 0 ? -20 : Self.inset + part.minX * photoWidth
        let right = part.maxX >= 1 ? stripWidth + 20 : Self.inset + part.maxX * photoWidth
        let top = part.minY <= 0 ? -10 : part.minY * height
        let bottom = part.maxY >= 1 ? height + 10 : part.maxY * height
        return Color.black.opacity(strength)
            .frame(width: max(0, right - left), height: max(0, bottom - top))
            .blur(radius: 2)
            .offset(x: left, y: top)
    }

    /// Weicher Rand des Fotos, an den Seiten dort, wo der gezeigte Teil beginnt und endet.
    private var rim: some View {
        let from = (part?.lowerBound ?? 0) * photoWidth, to = (part?.upperBound ?? 1) * photoWidth
        let shown = max(1, to - from)
        let side = min(Self.fade, shown / 4), edge = min(8, 0.16 * height)
        return ZStack {
            HStack(spacing: 0) {
                LinearGradient(colors: [.black, .clear], startPoint: .leading, endPoint: .trailing).frame(width: side)
                Spacer(minLength: 0)
                LinearGradient(colors: [.clear, .black], startPoint: .leading, endPoint: .trailing).frame(width: side)
            }
            VStack(spacing: 0) {
                LinearGradient(colors: [.black, .clear], startPoint: .top, endPoint: .bottom).frame(height: edge)
                Spacer(minLength: 0)
                LinearGradient(colors: [.clear, .black], startPoint: .top, endPoint: .bottom).frame(height: edge)
            }
        }
        .frame(width: shown, height: height)
        .offset(x: Self.inset + from)
    }
}

/// Unsicheres Wort in der Handschrift, genau wie im Text darunter: zarter Bernstein und kurze Punkte unter dem Wort.
struct SpotMarker: View {
    let spot: BandSpot
    let photoWidth: CGFloat
    let height: CGFloat
    /// Auf dem Foto bleibt das Papier auch im Dunkeln hell.
    var isOnPhoto = true
    let onSpot: (UncertainWord) -> Void

    private var left: CGFloat { PaperBand.inset + spot.place.lowerBound * photoWidth - 4 }
    private var wide: CGFloat { (spot.place.upperBound - spot.place.lowerBound) * photoWidth + 8 }
    private var color: Color { isOnPhoto ? Ink.unsureLight : Ink.unsure }

    var body: some View {
        Button { onSpot(spot.word) } label: {
            ZStack(alignment: .bottom) {
                color.opacity(0.16)
                DotLine().stroke(color, style: DotLine.style).frame(height: 2)
            }
            .frame(width: wide, height: height)
            // Der schmale Streifen ist niedriger als ein Finger.
            .contentShape(Rectangle().inset(by: min(0, (height - 44) / 2)))
        }
        .buttonStyle(.plain)
        .offset(x: left)
    }
}

/// Eine Briefzeile in der Lesung: immer ganz und in jeder Fassung gleich groß, nur Ort und Datum rechts stehen links und größer. Kräftig sind nur die Wörter, die gerade gelesen werden.
struct LineStrip: View {
    let cut: LineCut?
    let aspect: CGFloat
    let ink: InkLine?
    let isWaiting: Bool
    let isActive: Bool
    /// Nur dieser Teil der Breite gehört zum Text darunter; der Rest der Zeile bleibt blass stehen.
    var span: ClosedRange<CGFloat>? = nil
    /// Der Rest der Zeile steht gar nicht da, statt blass zu sein.
    var trims = false
    let spots: [BandSpot]
    let onSpot: (UncertainWord) -> Void

    var body: some View {
        let dims = trims ? [] : cut?.beside(span) ?? []
        let short = span == nil ? cut?.short : nil
        PaperBand(cut: cut, aspect: aspect, ink: ink, isWaiting: isWaiting, dims: dims, zoom: short?.zoom ?? 1, part: short?.part ?? (trims ? cut?.trimmed(span) : nil) ?? cut?.row, isPale: !isActive, spots: spots, onSpot: onSpot)
    }
}

/// Waagerechte Linie in der Mitte.
struct DotLine: Shape {
    /// Gleiche Punkte wie die Unterstreichung im Text.
    static let style = StrokeStyle(lineWidth: 2, lineCap: .butt, dash: [2, 2])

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
    /// Der ganze Streifen tritt etwas zurück.
    var isPale = false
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
        PaperBand(cut: cut, aspect: cut?.aspect ?? usual, dims: dims(spotKey(key), cut), zoom: zoom, isPale: isPale)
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

/// Kleiner Ausschnitt: die Wörter, um die es geht, freigestellt und ohne Striche der Nachbarwörter, sonst die ganze Zeile. Hebt sich die
/// Tinte nicht sauber ab, das Foto mit weichem Rand.
struct SourceClip: View {
    @Environment(\.colorScheme) private var scheme
    let source: PageSource
    let line: ReadLine
    let slots: Range<Int>?
    /// Größte Höhe. Alle Wörter einer Seite stehen im selben Maßstab, damit kleine nicht unscharf groß gezogen werden.
    var maxHeight: CGFloat = 72
    /// Beim Foto: eng um die Schrift und immer genau `maxHeight` hoch, damit mehrere Ausschnitte gleich aussehen.
    var isEven = false
    @State private var cut: LineCut?
    @State private var ink: InkLine?
    @State private var clean: InkLine?
    @State private var isReady = false

    var body: some View {
        ZStack(alignment: .topLeading) {
            if isReady, let cut, let clean {
                writing(clean, cut)
            } else if isReady, let cut {
                clip(cut)
            } else {
                Color.clear.frame(width: 160, height: maxHeight)
            }
        }
        .accessibilityHidden(true)
        .task(id: CutStore.key(source, [line])) {
            let made = await CutStore.cut(source, [line])
            if slots != nil { ink = await CutStore.ink(source, line) }
            let writing = await CutStore.clean(source, line, slots: slots)
            guard !Task.isCancelled else { return }
            cut = made
            clean = writing
            isReady = true
        }
    }

    /// Nur die Tinte. Die Höhe der Zeile gibt den Maßstab vor, nicht das einzelne Wort.
    private func writing(_ clean: InkLine, _ cut: LineCut) -> some View {
        let wide = max(1, clean.width), high = max(1, clean.height)
        let finer = min(2, CGFloat(InkMask.cleanWidth) / max(1, cut.image.size.width))
        let usual = 1.5 * maxHeight / max(1, cut.image.size.height * finer)
        let scale = min(usual, maxHeight / high, StyleMetrics.contentWidth / wide)
        return Image(uiImage: clean.image).renderingMode(.template).resizable().interpolation(.high).foregroundStyle(Ink.text)
            .frame(width: wide * scale, height: high * scale)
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
        // Ist ein langes Wort flacher als die gemeinsame Höhe, zeigt der Ausschnitt oben und unten mehr vom Foto.
        let shift = (shown - high * scale) / 2 - top * scale
        return Image(uiImage: cut.image).resizable()
            .frame(width: size.width * scale, height: size.height * scale)
            .offset(x: -part.lowerBound * scale, y: shift)
            .frame(width: wide * scale, height: shown, alignment: .topLeading)
            .clipped()
            .overlay { if scheme == .dark { Color.black.opacity(0.16) } }
            .mask { SoftEdge(side: min(12, wide * scale / 6), edge: min(8, shown / 6)) }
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

/// Volle Fläche mit weich auslaufendem Rand, als Maske für Fotos.
struct SoftEdge: View {
    var side: CGFloat = 16
    var edge: CGFloat = 8

    var body: some View {
        HStack(spacing: 0) {
            LinearGradient(colors: [.clear, .black], startPoint: .leading, endPoint: .trailing).frame(width: side)
            Color.black
            LinearGradient(colors: [.black, .clear], startPoint: .leading, endPoint: .trailing).frame(width: side)
        }
        .mask {
            VStack(spacing: 0) {
                LinearGradient(colors: [.clear, .black], startPoint: .top, endPoint: .bottom).frame(height: edge)
                Color.black
                LinearGradient(colors: [.black, .clear], startPoint: .top, endPoint: .bottom).frame(height: edge)
            }
        }
    }
}

/// Ein Wort in der Mitte seiner Zeile, gepunktet wie jedes unsichere Wort; die Nachbarwörter sind abgeblendet.
struct WordBand: View {
    @Environment(\.colorScheme) private var scheme
    let source: PageSource
    let line: ReadLine
    let slots: Range<Int>?
    @State private var cut: LineCut?
    @State private var ink: InkLine?
    @State private var clean: InkLine?

    /// Nur mäßig größer als in der Lesung: Sonst wird ein kleines Foto weich.
    private static let maxHeight: CGFloat = 80
    private static let maxShare: CGFloat = 0.44
    /// Platz unter der Schrift für die Linie: Sie schneidet keine Unterlänge.
    private static let foot: CGFloat = 12

    var body: some View {
        Group {
            if let cut, let words = place {
                band(cut, words)
            } else {
                PaperBand(cut: cut, aspect: cut?.aspect ?? 11, ink: clean, isWaiting: cut == nil)
            }
        }
        .accessibilityHidden(true)
        .task(id: CutStore.key(source, [line])) {
            var found: InkLine?
            if slots != nil { found = await CutStore.ink(source, line) }
            let writing = await CutStore.clean(source, line)
            let made = await CutStore.cut(source, [line])
            guard !Task.isCancelled else { return }
            ink = found
            clean = writing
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
        let share = max(1, (word.to - word.from) * size.width)
        let usual = min(Self.maxHeight / max(1, size.height), Self.maxShare * width / share)
        let near = neighbours(word)
        // Etwas kleiner, wenn dafür beide Nachbarwörter ganz hinpassen.
        let both = StyleMetrics.contentWidth / max(1, (near.to - near.from) * size.width)
        let scale = both < usual && both >= 0.75 * usual ? both : usual
        let full = size.width * scale, high = size.height * scale
        let height = max(40, high + Self.foot)
        let shift = Self.shift(word: (word.from, word.to), near: near, full: full, width: width)
        let left = word.left * full + shift, right = word.right * full + shift
        // Nur ganze Wörter: Was am Rand angeschnitten wäre, steht nicht da.
        let margin = StyleMetrics.margin - 1
        let from = near.from * full + shift >= margin ? near.start * full + shift : left
        let to = near.to * full + shift <= width - margin ? near.end * full + shift : right
        return ZStack(alignment: .topLeading) {
            writing(cut).frame(width: full, height: high).offset(x: shift)
                .mask(alignment: .topLeading) { SoftEdge(side: 6, edge: 0).frame(width: max(1, to - from), height: high).offset(x: from) }
            // Die Nachbarwörter treten zurück.
            Ink.desk.opacity(0.65).frame(width: max(0, left), height: height)
            Ink.desk.opacity(0.65).frame(width: max(0, width - right), height: height).offset(x: right)
            DotLine().stroke(Ink.unsure, style: DotLine.style)
                .frame(width: (word.to - word.from) * full, height: 2)
                .offset(x: word.from * full + shift, y: high + 4)
        }
        .frame(width: width, height: height, alignment: .topLeading)
        .clipped()
    }

    /// Das Wort davor und danach: von wo bis wo sie reichen (`from`, `to`) und wo das übernächste beginnt (`start`, `end`), als Anteil der
    /// Breite. Ohne Nachbarn die Grenzen des Worts selbst.
    typealias Near = (from: CGFloat, to: CGFloat, start: CGFloat, end: CGFloat)

    private func neighbours(_ word: (from: CGFloat, to: CGFloat, left: CGFloat, right: CGFloat)) -> Near {
        var near: Near = (word.from, word.to, word.left, word.right)
        guard let ink, let slots, !slots.isEmpty, slots.upperBound <= ink.words.count, ink.width > 0 else { return near }
        let words = ink.words
        let before = slots.lowerBound - 1, after = slots.upperBound
        if before >= 0 {
            near.from = words[before].start / ink.width
            near.start = before > 0 ? (words[before - 1].end + words[before].start) / 2 / ink.width : 0
        }
        if after < words.count {
            near.to = words[after].end / ink.width
            near.end = after + 1 < words.count ? (words[after].end + words[after + 1].start) / 2 / ink.width : 1
        }
        return near
    }

    /// Verschiebung der Zeile: das Wort in der Mitte; passen beide Nachbarn ganz hin, rückt es dafür etwas zur Seite.
    static func shift(word: (from: CGFloat, to: CGFloat), near: Near, full: CGFloat, width: CGFloat) -> CGFloat {
        let middle = width / 2 - (word.from + word.to) / 2 * full
        let margin = StyleMetrics.margin
        guard (near.to - near.from) * full <= width - 2 * margin + 1 else { return middle }
        let least = margin - near.from * full
        let most = width - margin - near.to * full
        return max(least, min(most, middle))
    }

    @ViewBuilder private func writing(_ cut: LineCut) -> some View {
        if let clean {
            Image(uiImage: clean.image).renderingMode(.template).resizable().foregroundStyle(Ink.text)
        } else {
            Image(uiImage: cut.image).resizable()
                .overlay { if scheme == .dark { Color.black.opacity(0.16) } }
                .mask { SoftEdge() }
        }
    }
}
