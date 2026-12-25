import SwiftUI
import PhotoCore

/// Die Reihen eines Streifens: Jede Stimme hat ihre eigene, „Ich“ liegt immer unten. Zwei Reihen sind es mindestens, damit sich die
/// Höhe beim Vergeben der Namen nicht ändert. Ab vier Personen teilen sich alle weiteren die Reihe der dritten Stimme.
struct BandRows: Equatable {
    static let gap: CGFloat = 2
    let voices: [Band.Voice]
    /// Höhe einer Reihe. Drei Reihen sind flacher, der Streifen bleibt fast gleich hoch.
    let lane: CGFloat

    init(_ band: Band, lane: CGFloat) {
        func speaks(_ voice: Band.Voice) -> Bool { band.rowVoices.contains(voice) || band.spans.contains { $0.voice == voice } }
        voices = !speaks(.third) ? [.first, .me] : speaks(.me) ? [.first, .third, .me] : [.first, .third]
        self.lane = voices.count > 2 && lane >= 8 ? (lane * 0.66).rounded(.down) : lane
    }

    var height: CGFloat { CGFloat(voices.count) * (lane + Self.gap) - Self.gap }

    /// Oberkante der Reihe einer Stimme; ohne Namen liegt sie auf der Mittellinie.
    func top(of voice: Band.Voice) -> CGFloat {
        guard let row = voices.firstIndex(of: voice) else { return (height - lane) / 2 }
        return CGFloat(row) * (lane + Self.gap)
    }
}

/// Der Gesprächsstreifen, Markenzeichen von Fonotinta: ein Gespräch als Hin und Her. Jede Stimme hat ihre Reihe, „Ich“ die unterste;
/// grau in der Mitte liegt, wer noch keinen Namen hat. Er füllt immer die volle Breite: je Absatz ein Stück, genau so
/// lang, wie gesprochen wurde. Fähnchen schweben über markierten Stellen, der Ring zeigt die Stelle, um die es geht. Fundstellen
/// stehen in voller Farbe, der Rest tritt zurück. Der Faden zum Satz kommt von `SoundThread`.
struct ConversationBand: View {
    let band: Band
    /// Stelle des Rings in Sekunden; `nil` = kein Ring.
    var ring: Double?
    /// Fundstellen in Sekunden: Ihre Stücke bleiben voll gefärbt, alle anderen verblassen.
    var hits: [Double] = []
    /// Ein Absatz, um den es gerade geht: Sein Stück wird kräftiger, alle anderen bleiben, wie sie sind.
    var focus: Double?
    /// Höhe einer Reihe bei zwei Stimmen.
    var lane: CGFloat = 14
    var showsFlags = true
    /// Ganz am Anfang kein Ring: Er verdeckte sonst die ersten Stücke, und die Stelle ist ohnehin klar.
    var hidesRingAtStart = false
    /// In der Lupe steht in jedem Stück, wann der Absatz beginnt, dieselbe Zeit wie an ihm im Text. Hier: der Anfang des Ausschnitts in
    /// Sekunden; `nil` = keine Zeiten.
    var timesFrom: Double?

    /// Platz für die Fähnchen: 15 hoch, 5 über dem Streifen.
    static let flagRoom: CGFloat = 20
    static let ringRadius: CGFloat = 11
    /// Reihe der Miniatur in den Listen. Dort ohne Legende, deshalb nur zwei Farben: oben alle anderen, unten „Ich“ (`meAndOthers`).
    static let smallLane: CGFloat = 5
    private typealias P = AppRecipe.Palette

    /// Freier Raum über dem Streifen, damit Fähnchen und Ring ganz zu sehen sind.
    static func top(_ rows: BandRows, showsFlags: Bool, hasRing: Bool) -> CGFloat {
        max(showsFlags ? flagRoom : 0, hasRing ? max(0, ringRadius - rows.lane / 2) : 0)
    }

    static func height(of band: Band, lane: CGFloat, showsFlags: Bool, hasRing: Bool) -> CGFloat {
        let rows = BandRows(band, lane: lane)
        return top(rows, showsFlags: showsFlags, hasRing: hasRing) + rows.height + (hasRing ? max(0, ringRadius - rows.lane / 2) : 0)
    }

    var body: some View {
        Canvas { context, size in draw(in: context, size: size) }
            .frame(height: Self.height(of: band, lane: lane, showsFlags: showsFlags, hasRing: ring != nil))
            .frame(maxWidth: .infinity)
            .accessibilityHidden(true)
    }

    private func draw(in context: GraphicsContext, size: CGSize) {
        let layout = BandLayout(band)
        let rows = BandRows(band, lane: lane)
        let shownRing = hidesRingAtStart && (ring ?? 0) < 0.5 ? nil : ring
        let isSmall = lane <= Self.smallLane
        let least: CGFloat = isSmall ? 4 : 2
        let pieces = Self.calm(layout.pieces(of: band), width: size.width, isSmall: isSmall)
        let top = Self.top(rows, showsFlags: showsFlags, hasRing: ring != nil)
        let middle = top + rows.height / 2
        context.fill(Path(CGRect(x: 0, y: middle - 0.75, width: size.width, height: 1.5)), with: .color(P.line))
        let lit = hits.isEmpty ? nil : Set(hits.compactMap { layout.piece(at: $0, voice: band.voice(at: $0), in: pieces) })
        let aimed = focus.flatMap { layout.piece(at: $0, voice: band.voice(at: $0), in: pieces) }
        let ringPlace = shownRing.map { Self.place(of: $0, in: band, layout: layout, width: size.width, rows: rows, top: top) }
        let ringVoice = shownRing.map { band.voice(at: $0) ?? .unknown }
        let ringTop = shownRing.map { top + rows.top(of: band.voice(at: $0) ?? .unknown) }
        // Wo die Reihe vorher endete: Zwischen zwei Stücken bleibt immer eine sichtbare Lücke.
        var ends: [CGFloat: CGFloat] = [:]
        for (index, piece) in pieces.enumerated() {
            let laneY = top + rows.top(of: piece.voice)
            var rect = rect(of: piece, laneY: laneY, lane: rows.lane, width: size.width, least: least)
            if let end = ends[laneY], rect.minX < end + 1.8 {
                let from = min(end + 1.8, size.width - least)
                rect = CGRect(x: from, y: laneY, width: max(least, rect.maxX - from), height: rows.lane)
            }
            ends[laneY] = rect.maxX
            // Der Ring steht frei: In seiner Reihe bleiben neben ihm nur Stücke, die noch als Stück zu lesen sind; in den Reihen
            // darunter weicht das Stück, durch das sein Faden läuft.
            let hidden: ClosedRange<CGFloat>? = ringPlace.map { place in
                // Ohne Namen liegt der Ring zwischen den Reihen und weicht in beiden aus.
                let half: CGFloat = laneY == ringTop || ringVoice == .unknown ? Self.ringRadius + 1 : laneY > (ringTop ?? 0) ? 3.5 : 0
                return (place.x - half)...(place.x + half)
            }
            let parts = Self.parts(of: rect, without: hidden)
            for part in parts {
                draw(piece.voice, in: part, isLit: index == aimed ? true : lit.map { $0.contains(index) }, context: context)
            }
            // Am Stück mit dem Ring steht die Zeit schon groß darunter.
            if parts == [rect] { drawTime(of: piece, in: rect, layout: layout, context: context) }
        }
        drawEmptyPlaces(layout, in: context, width: size.width, top: top, height: rows.height)
        drawCuts(layout, in: context, width: size.width, middle: middle)
        if showsFlags { drawFlags(layout, in: context, width: size.width, top: top) }
        if let ring = shownRing, let ringPlace {
            Self.drawRing(at: ringPlace, color: Self.ringColor(band.voice(at: ring)), in: context)
        }
    }

    /// Was von einem Stück neben der verdeckten Stelle übrig bleibt; Splitter unter 4 Punkt entfallen.
    nonisolated static func parts(of rect: CGRect, without hidden: ClosedRange<CGFloat>?) -> [CGRect] {
        guard let hidden, rect.maxX > hidden.lowerBound, rect.minX < hidden.upperBound, hidden.upperBound > hidden.lowerBound else { return [rect] }
        let left = CGRect(x: rect.minX, y: rect.minY, width: max(0, hidden.lowerBound - rect.minX), height: rect.height)
        let right = CGRect(x: hidden.upperBound, y: rect.minY, width: max(0, rect.maxX - hidden.upperBound), height: rect.height)
        return [left, right].filter { $0.width >= 4 }
    }

    /// Splitter verschmelzen mit dem Nachbarn derselben Stimme. In der Miniatur gilt das für alles unter 9 Punkt, sonst wäre sie Rauschen.
    nonisolated static func calm(_ pieces: [BandLayout.Piece], width: CGFloat, isSmall: Bool = false) -> [BandLayout.Piece] {
        var result: [BandLayout.Piece] = []
        for piece in pieces {
            if let last = result.last, last.voice != .unknown, last.voice == piece.voice, isSmall || CGFloat(piece.from - last.to) * width < 3,
               min(last.to - last.from, piece.to - piece.from) * Double(width) < (isSmall ? 9 : 7) {
                result[result.count - 1].to = piece.to
            } else {
                result.append(piece)
            }
        }
        return result
    }

    /// `isLit`: `nil` = es gibt keine Fundstellen.
    private func draw(_ voice: Band.Voice, in rect: CGRect, isLit: Bool?, context: GraphicsContext) {
        let radius: CGFloat = rect.height >= 24 ? 6 : rect.height >= 13 ? 3.5 : 2.5
        var tone = Self.color(voice)
        // Das Grau ohne Namen ist selbst schon blass; eine Fundstelle braucht mehr Kraft.
        if isLit == true, voice == .unknown { tone = P.muted }
        context.fill(Path(roundedRect: rect, cornerRadius: min(radius, rect.width / 2)), with: .color(tone.opacity(isLit == false ? 0.3 : 1)))
    }

    /// Der Beginn des Absatzes, wenn er in sein Stück passt. Am Rand der Lupe und hinter einem Schnitt beginnt kein Absatz.
    private func drawTime(of piece: BandLayout.Piece, in rect: CGRect, layout: BandLayout, context: GraphicsContext) {
        guard let timesFrom else { return }
        let from = layout.time(at: piece.from)
        guard let span = band.spans.first(where: { abs($0.start - from) < 0.1 }), span.start > 0 || timesFrom == 0 else { return }
        let isPale = piece.voice == .third || piece.voice == .unknown
        // In drei flachen Reihen wäre die Zeit nicht mehr zu lesen.
        guard rect.height >= 12 else { return }
        let size: CGFloat = 11
        let text = context.resolve(Text(TimeText.clock(timesFrom + span.start + 0.01)).font(.system(size: size, weight: .semibold)).monospacedDigit()
            .foregroundColor(isPale ? P.ink : P.paper))
        guard text.measure(in: CGSize(width: 200, height: 40)).width + 12 <= rect.width else { return }
        context.draw(text, at: CGPoint(x: rect.minX + 6, y: rect.midY), anchor: .leading)
    }

    private func rect(of piece: BandLayout.Piece, laneY: CGFloat, lane: CGFloat, width: CGFloat, least: CGFloat) -> CGRect {
        let from = min(width * CGFloat(piece.from), width - least), to = width * CGFloat(piece.to)
        // Das letzte Stück endet genau am Rand.
        return CGRect(x: from, y: laneY, width: max(least, to - from - (to > width - 0.5 ? 0 : 1.8)), height: lane)
    }

    /// Hier fehlt der Ton: eine gestrichelte Lücke.
    private func drawCuts(_ layout: BandLayout, in context: GraphicsContext, width: CGFloat, middle: CGFloat) {
        let step = width / CGFloat(layout.fields)
        for cut in layout.cuts {
            let from = CGFloat(cut.lowerBound) * step, to = CGFloat(cut.upperBound) * step - 2
            context.fill(Path(CGRect(x: from - 1, y: middle - 1.5, width: to - from + 3, height: 3)), with: .color(P.paper))
            context.stroke(Self.dash(from: from, to: to, y: middle), with: .color(P.muted), style: StrokeStyle(lineWidth: 2, dash: [3, 3]))
        }
    }

    /// Ton ohne Text: ein leerer Rahmen.
    private func drawEmptyPlaces(_ layout: BandLayout, in context: GraphicsContext, width: CGFloat, top: CGFloat, height: CGFloat) {
        for hole in band.holes where hole.end - hole.start >= 0.01 {
            let from = width * CGFloat(layout.position(of: hole.start)), to = width * CGFloat(layout.position(of: min(hole.end, band.duration)))
            let frame = CGRect(x: from + 0.75, y: top + 0.75, width: max(6, to - from - 3), height: height - 1.5)
            context.fill(Path(roundedRect: frame.insetBy(dx: -1.5, dy: -0.75), cornerRadius: 3), with: .color(P.paper))
            context.stroke(Path(roundedRect: frame, cornerRadius: 3), with: .color(P.muted), lineWidth: 1.5)
        }
    }

    private func drawFlags(_ layout: BandLayout, in context: GraphicsContext, width: CGFloat, top: CGFloat) {
        for mark in band.marks {
            let x = Self.flagPlace(mark, in: band, layout: layout, width: width)
            context.fill(Self.flag(x: x, foot: top - 5, top: top - Self.flagRoom), with: .color(P.ink))
        }
    }

    /// Linke Kante eines Fähnchens.
    static func flagPlace(_ mark: Double, in band: Band, layout: BandLayout, width: CGFloat) -> CGFloat {
        min(width - 10, max(0, width * CGFloat(layout.position(of: band.middle(at: mark))) - 0.9))
    }

    /// Wo der Ring sitzt: in der Reihe dessen, der dort spricht, und nie am Rand abgeschnitten.
    static func place(of time: Double, in band: Band, layout: BandLayout, width: CGFloat, rows: BandRows, top: CGFloat) -> CGPoint {
        var x = width * CGFloat(layout.position(of: time))
        // Neben einem Schnitt rückt der Ring zur Seite, damit die gestrichelte Lücke zu sehen bleibt.
        for cut in layout.cuts {
            let from = width * CGFloat(cut.lowerBound) / CGFloat(layout.fields), to = width * CGFloat(cut.upperBound) / CGFloat(layout.fields)
            if x >= to - 0.5 { x = max(x, to + ringRadius) } else { x = min(x, from - ringRadius) }
            if x < to { break }
        }
        let voice = band.voice(at: time) ?? .unknown
        // Noch ohne Namen: Der Ring rückt hinter das letzte benannte Stück, damit jedes schon benannte sichtbar bleibt.
        if voice == .unknown, let last = layout.pieces(of: band).last(where: { $0.voice != .unknown && width * CGFloat($0.from) < x }) {
            x = max(x, width * CGFloat(last.to) + ringRadius + 1)
        }
        x = min(width - ringRadius, max(ringRadius, x))
        return CGPoint(x: x, y: top + rows.top(of: voice) + rows.lane / 2)
    }

    /// Farbe von Ring und Faden.
    static func ringColor(_ voice: Band.Voice?) -> Color {
        guard let voice, voice != .unknown else { return P.muted }
        return color(voice)
    }

    static func drawRing(at place: CGPoint, color: Color, in context: GraphicsContext) {
        func disc(_ radius: CGFloat) -> Path {
            Path(ellipseIn: CGRect(x: place.x - radius, y: place.y - radius, width: radius * 2, height: radius * 2))
        }
        context.fill(disc(ringRadius), with: .color(P.paper))
        context.fill(disc(9), with: .color(color))
        context.fill(disc(4.7), with: .color(P.paper))
    }

    nonisolated static func dash(from: CGFloat, to: CGFloat, y: CGFloat) -> Path {
        var line = Path()
        line.move(to: CGPoint(x: from, y: y))
        line.addLine(to: CGPoint(x: max(from + 1, to), y: y))
        return line
    }

    /// Das Fähnchen: Mast bis `foot`, Wimpel nach rechts.
    nonisolated static func flag(x: CGFloat, foot: CGFloat, top: CGFloat = 0, scale: CGFloat = 1) -> Path {
        var flag = Path()
        flag.addRect(CGRect(x: x, y: top, width: 1.8, height: foot - top))
        flag.move(to: CGPoint(x: x + 1.8, y: top))
        flag.addLine(to: CGPoint(x: x + 1.8 + 8 * scale, y: top + 3.8 * scale))
        flag.addLine(to: CGPoint(x: x + 1.8, y: top + 7.6 * scale))
        flag.closeSubpath()
        return flag
    }

    /// Beispiel für den Einstieg und die leere Startseite: die ersten 67 Sekunden des Arztgesprächs.
    static let sample = Band(spans: [Band.Span(start: 0, end: 15, voice: .first), Band.Span(start: 15, end: 21, voice: .me),
                                     Band.Span(start: 21, end: 34, voice: .first), Band.Span(start: 34, end: 45, voice: .me),
                                     Band.Span(start: 45, end: 57, voice: .first), Band.Span(start: 57, end: 67, voice: .me)],
                             marks: [], duration: 67)

    static func color(_ voice: Band.Voice) -> Color {
        switch voice {
        case .first: return P.brick
        case .me: return P.voice2
        case .third: return P.voiceThird
        case .unknown: return P.voice3
        }
    }
}

/// Über jeder Lücke im Streifen, was dort war und wann: „Unterbrochen um 8:14 Uhr“. Weicht den Fähnchen aus; wo kein Platz ist, bleibt nur
/// die gestrichelte Lücke, und der Text darunter sagt es.
struct CutLabels: View {
    struct Label: Equatable {
        /// Stelle in der Aufnahme.
        var time: Double
        var text: String
    }

    let band: Band
    let labels: [Label]
    /// Abstand zu jedem Fähnchen; drängt es sich, sagt es nur der Text darunter.
    private static let air: CGFloat = 14

    var body: some View {
        Canvas { context, size in
            let layout = BandLayout(band)
            var taken = band.marks.map { mark -> ClosedRange<CGFloat> in
                let x = ConversationBand.flagPlace(mark, in: band, layout: layout, width: size.width)
                return (x - Self.air)...(x + 10 + Self.air)
            }
            for label in labels {
                guard let middle = Self.middle(of: label.time, in: layout) else { continue }
                let text = context.resolve(Text(label.text).font(.caption.weight(.medium)).monospacedDigit().foregroundColor(AppRecipe.Palette.muted))
                let wide = text.measure(in: CGSize(width: size.width, height: 100)).width
                guard let x = Self.place(at: size.width * middle, width: wide, total: size.width, taken: taken) else { continue }
                context.draw(text, at: CGPoint(x: x, y: (ConversationBand.flagRoom - 5) / 2), anchor: .leading)
                taken.append((x - 6)...(x + wide + 6))
            }
        }
        .frame(height: ConversationBand.flagRoom)
        // Das Feld über dem Streifen wächst nicht mit.
        .dynamicTypeSize(...DynamicTypeSize.xLarge)
        .allowsHitTesting(false)
        .accessibilityHidden(true)
    }

    /// Mitte der gestrichelten Lücke als Anteil der Breite.
    nonisolated static func middle(of time: Double, in layout: BandLayout) -> CGFloat? {
        let place = layout.position(of: time) * Double(layout.fields)
        guard let cut = layout.cuts.last(where: { Double($0.lowerBound) <= place + 0.001 }) else { return nil }
        return CGFloat(cut.lowerBound + cut.upperBound) / 2 / CGFloat(layout.fields)
    }

    /// Linke Kante: mittig über der Lücke, sonst nach rechts oder links versetzt, zuletzt dicht neben ein Fähnchen, solange die Lücke
    /// darunter bleibt; `nil` = kein freier Platz.
    nonisolated static func place(at middle: CGFloat, width: CGFloat, total: CGFloat, taken: [ClosedRange<CGFloat>]) -> CGFloat? {
        guard width <= total else { return nil }
        func isFree(_ x: CGFloat) -> Bool { !taken.contains { $0.overlaps(x...(x + width)) } }
        let usual: [CGFloat] = [middle - width / 2, middle - 6, middle - width + 6].map { min(max(0, $0), total - width) }
        if let x = usual.first(where: isFree) { return x }
        let beside: [CGFloat] = taken.flatMap { [$0.upperBound + 0.5, $0.lowerBound - width - 0.5] }
        return beside.first { x in
            x >= 0 && x + width <= total && x <= middle && middle <= x + width && isFree(x)
        }
    }
}

/// Dasselbe Fähnchen als Zeichen neben Text.
struct FlagMark: Shape {
    func path(in rect: CGRect) -> Path {
        ConversationBand.flag(x: rect.minX, foot: rect.maxY, top: rect.minY, scale: (rect.width - 1.5) / 8)
    }
}

/// Das Fähnchen als Taste, Menüzeichen und Tipp: dieselbe Form wie im Streifen, als Umriss oder gefüllt.
struct FlagKey: View {
    var isFilled = false

    var body: some View {
        Canvas { context, size in
            let shape = Self.shape(height: size.height)
            let style = StrokeStyle(lineWidth: Self.line(size.height), lineCap: .round, lineJoin: .round)
            if isFilled { context.fill(shape.cloth, with: .foreground) }
            context.stroke(shape.pole, with: .foreground, style: style)
            context.stroke(shape.cloth, with: .foreground, style: style)
        }
        .accessibilityHidden(true)
    }

    nonisolated private static func line(_ height: CGFloat) -> CGFloat { height / 12 }

    /// Mast und Wimpel in den Maßen von `ConversationBand.flag`: 15 hoch, der Wimpel 8 lang und 7,6 hoch.
    nonisolated private static func shape(height: CGFloat) -> (pole: Path, cloth: Path) {
        let scale = (height - 2) / 15
        var pole = Path(), cloth = Path()
        pole.move(to: CGPoint(x: 1, y: 1))
        pole.addLine(to: CGPoint(x: 1, y: height - 1))
        cloth.move(to: CGPoint(x: 1, y: 1))
        cloth.addLine(to: CGPoint(x: 1 + 8 * scale, y: 1 + 3.8 * scale))
        cloth.addLine(to: CGPoint(x: 1, y: 1 + 7.6 * scale))
        cloth.closeSubpath()
        return (pole, cloth)
    }

    /// Für das Menü beim langen Druck, das nur Bilder nimmt; das System färbt es.
    static let menuIcon: UIImage = {
        let height: CGFloat = 20
        let image = UIGraphicsImageRenderer(size: CGSize(width: 13, height: height)).image { renderer in
            let context = renderer.cgContext, shape = FlagKey.shape(height: height)
            context.setLineWidth(FlagKey.line(height))
            context.setLineCap(.round)
            context.setLineJoin(.round)
            context.addPath(shape.pole.cgPath)
            context.addPath(shape.cloth.cgPath)
            context.strokePath()
        }
        return image.withRenderingMode(.alwaysTemplate)
    }()
}

/// Wer welche Farbe hat: ein Stück des Streifens und daneben der Name.
struct BandLegend: View {
    let people: [Band.Person]
    /// Nur in einer einzigen Zeile; passt sie nicht, steht nichts da.
    var isOneLine = false
    private typealias P = AppRecipe.Palette

    var body: some View {
        content
            .quietText()
            // Die Namen stehen auch an jedem Absatz.
            .accessibilityHidden(true)
    }

    @ViewBuilder
    private var content: some View {
        if isOneLine {
            ViewThatFits(in: .horizontal) {
                HStack(spacing: 18) { entries }.lineLimit(1).fixedSize()
                Color.clear.frame(width: 1, height: 0)
            }
        } else {
            ChipLayout(spacing: 18, rowSpacing: 2) { entries }
        }
    }

    private var entries: some View {
        ForEach(Self.groups(people), id: \.voice) { group in
            HStack(spacing: 7) {
                RoundedRectangle(cornerRadius: 3).fill(ConversationBand.color(group.voice)).frame(width: 16, height: 9)
                Text(group.names).font(.subheadline).foregroundStyle(P.muted)
                    .multilineTextAlignment(.leading)
            }
        }
    }

    struct Group: Equatable {
        let voice: Band.Voice
        let names: String
    }

    /// In der Folge der Reihen. Weitere Personen teilen sich den zweiten Ton, also stehen ihre Namen zusammen.
    static func groups(_ people: [Band.Person]) -> [Group] {
        [Band.Voice.first, .third, .me].compactMap { voice in
            let names = people.filter { $0.voice == voice }.map { Speaker.display($0.name) }
            return names.isEmpty ? nil : Group(voice: voice, names: names.joined(separator: ", "))
        }
    }

    /// Dieselben Namen zum Vorlesen, wo nur der Streifen zu sehen ist.
    static func spoken(_ people: [Band.Person]) -> String { groups(people).map(\.names).joined(separator: ", ") }
}

/// Dauer als leichte große Zahl, die Einheit kleiner und ruhiger: „19 Min.“, „4 Std. 28 Min.“.
struct DurationLabel: View {
    let seconds: Double
    @ScaledMetric private var size: CGFloat

    init(seconds: Double, size: CGFloat, style: Font.TextStyle = .title2) {
        self.seconds = seconds
        _size = ScaledMetric(wrappedValue: size, relativeTo: style)
    }

    var body: some View {
        parts.reduce(Text(verbatim: "")) { text, part in
            text + Text(verbatim: part.text)
                .font(.system(size: part.isNumber ? size : size * 0.6, weight: part.isNumber ? .light : .regular))
                .foregroundColor(part.isNumber ? AppRecipe.Palette.ink : AppRecipe.Palette.muted)
        }
        .monospacedDigit()
        .accessibilityLabel(DurationText.full(seconds))
    }

    /// Zahlen und Einheiten getrennt; die Wörter kommen aus der Übersetzung.
    private var parts: [(text: String, isNumber: Bool)] {
        var result: [(text: String, isNumber: Bool)] = []
        for character in DurationText.full(seconds) {
            // Zwischenräume gehören zur Einheit.
            let isNumber = character.isNumber
            if let last = result.last, last.isNumber == isNumber { result[result.count - 1].text.append(character) } else {
                result.append((String(character), isNumber))
            }
        }
        return result
    }
}

/// „19 Min.“, „81 Min.“ oder „4 Std. 28 Min.“, nie umbrochen.
enum DurationText {
    static func full(_ seconds: Double) -> String {
        let minutes = max(1, Int((seconds / 60).rounded()))
        // Bis 99 Minuten ohne Stunden: So lassen sich die Gespräche der Liste auf einen Blick vergleichen.
        let text = minutes < 100 ? T("folders.minutes", minutes)
            : minutes % 60 == 0 ? T("folders.hours", minutes / 60) : T("folders.hoursMinutes", minutes / 60, minutes % 60)
        return text.replacingOccurrences(of: " ", with: "\u{00A0}")
    }
}

/// Der wichtigste Satz eines Gesprächs: die erste markierte Stelle, sonst der erste Absatz, der etwas sagt.
struct Highlight: Equatable {
    /// Mitte des Absatzes; dort sitzt der Ring.
    var time: Double
    var speaker: String?
    var text: String
    var isMarked: Bool

    static func make(from segments: [Segment]) -> Highlight? {
        let telling = segments.filter { $0.text.count >= 15 }
        guard let segment = telling.first(where: \.marked) ?? telling.first else { return nil }
        return Highlight(time: (segment.start + segment.end) / 2, speaker: segment.speaker,
                         text: TranscriptSearch.sentences(segment.text, limit: 140), isMarked: segment.marked)
    }
}

/// Merkt sich die Bänder: Die Absätze liegen als JSON im Gespräch und sollen beim Blättern nicht jedes Mal neu gelesen werden.
@MainActor
enum BandCache {
    private struct Entry {
        let data: Data
        let gaps: Data?
        let duration: Double
        let band: Band
        let highlight: Highlight?
        let people: [Band.Person]
    }

    private static var stored: [UUID: Entry] = [:]

    static func forget(_ id: UUID) { stored[id] = nil }
    static func forgetAll() { stored = [:] }

    static func band(for conversation: Conversation) -> Band { entry(for: conversation).band }

    /// Der Satz, der auf der Startseite steht.
    static func highlight(for conversation: Conversation) -> Highlight? { entry(for: conversation).highlight }

    static func people(for conversation: Conversation) -> [Band.Person] { entry(for: conversation).people }

    private static func entry(for conversation: Conversation) -> Entry {
        if let hit = stored[conversation.id], hit.data == conversation.segmentsData, hit.gaps == conversation.gapsData, hit.duration == conversation.duration {
            return hit
        }
        let segments = conversation.segments
        let entry = Entry(data: conversation.segmentsData, gaps: conversation.gapsData, duration: conversation.duration,
                          band: Band.make(segments: segments, duration: conversation.duration, gaps: conversation.gaps),
                          highlight: Highlight.make(from: segments),
                          people: Band.people(in: segments))
        stored[conversation.id] = entry
        return entry
    }
}

/// Zeile eines Gesprächs: Name und Zeitpunkt, darunter sein Streifen als Miniatur und die Dauer. Oben eine Haarlinie.
struct ConversationRow: View {
    let conversation: Conversation
    let now: Date
    @Environment(\.dynamicTypeSize) private var typeSize
    private typealias P = AppRecipe.Palette

    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            Rectangle().fill(P.line).frame(height: 1)
            if typeSize.isAccessibilitySize {
                ConversationHeading(conversation: conversation, now: now).padding(.top, 20).padding(.bottom, 26)
            } else {
                ConversationHeading(conversation: conversation, now: now).padding(.top, 11)
                HStack(spacing: 14) {
                    ConversationBand(band: BandCache.band(for: conversation).meAndOthers, lane: ConversationBand.smallLane, showsFlags: false)
                    Text(DurationText.full(conversation.duration)).font(.subheadline).monospacedDigit().foregroundStyle(P.muted)
                        .lineLimit(1).fixedSize()
                }
                .frame(minHeight: 19)
                .padding(.top, 6).padding(.bottom, 11)
            }
        }
        .contentShape(Rectangle())
        .accessibilityElement(children: .combine)
        .accessibilityValue(BandLegend.spoken(BandCache.people(for: conversation)))
        .accessibilityAddTraits(.isButton)
    }
}

/// Name des Gesprächs und wann es war. Bei sehr großer Schrift stehen Tag und Dauer darunter, sonst der Tag rechts daneben.
struct ConversationHeading: View {
    let conversation: Conversation
    let now: Date
    /// Das neueste Gespräch der Startseite.
    var isLarge = false
    @Environment(\.dynamicTypeSize) private var typeSize
    private typealias P = AppRecipe.Palette

    var body: some View {
        if typeSize.isAccessibilitySize {
            VStack(alignment: .leading, spacing: 4) {
                name
                ViewThatFits(in: .horizontal) {
                    // Tag und Dauer in einer Zeile, wenn sie passen: Darunter bleibt mehr Platz für den Satz.
                    Text(when + ", " + DurationText.full(conversation.duration)).font(.subheadline).lineLimit(1).fixedSize()
                    VStack(alignment: .leading, spacing: 0) {
                        FitText(text: when, style: .subheadline, isStyleSize: true)
                        FitText(text: DurationText.full(conversation.duration), style: .subheadline, isStyleSize: true)
                    }
                }
                .monospacedDigit().foregroundStyle(P.muted)
            }
            .multilineTextAlignment(.leading)
        } else {
            HStack(alignment: .firstTextBaseline, spacing: 12) {
                name.frame(maxWidth: .infinity, alignment: .leading)
                Text(when).font(.subheadline).monospacedDigit().foregroundStyle(P.muted).lineLimit(1).fixedSize()
            }
            .multilineTextAlignment(.leading)
        }
    }

    private var name: some View {
        FitText(text: conversation.title, size: isLarge ? 23 : 18, weight: .semibold, style: isLarge ? .title2 : .headline).foregroundStyle(P.ink)
    }

    /// Tag und Uhrzeit brechen nur nach dem Komma um.
    private var when: String {
        let day = DayText.row(conversation.createdAt, now: now).replacingOccurrences(of: " ", with: "\u{00A0}")
        // Am Zeilenanfang groß, auch wo Wochentage sonst klein sind: „Poniedziałek“ neben „Dzisiaj“.
        return day.prefix(1).uppercased(with: AppLanguageChoice.locale) + day.dropFirst() + ", "
            + DayText.time(conversation.createdAt).replacingOccurrences(of: " ", with: "\u{00A0}")
    }
}

extension View {
    /// Zeile ohne Trennlinie auf dem Seitengrund, überall mit demselben Rand von 20 pt.
    func plainRow(top: CGFloat = 0, bottom: CGFloat = 0) -> some View {
        listRowSeparator(.hidden)
            .listRowBackground(AppRecipe.Palette.paper)
            .listRowInsets(EdgeInsets(top: top, leading: AppRecipe.margin, bottom: bottom, trailing: AppRecipe.margin))
    }
}
