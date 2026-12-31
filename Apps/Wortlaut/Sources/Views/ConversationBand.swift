import SwiftUI
import PhotoCore

/// Die Reihen eines Streifens: Jede Stimme hat ihre eigene, „Ich“ liegt immer unten. Zwei Reihen sind es mindestens, damit sich die
/// Höhe beim Vergeben der Namen nicht ändert. Ab vier Personen teilen sich alle weiteren die Reihe der dritten Stimme.
struct BandRows: Equatable {
    static let gap: CGFloat = 2
    let voices: [Band.Voice]
    /// Höhe einer Reihe. Drei Reihen sind flacher und alle gleich hoch, der Streifen bleibt fast so hoch wie mit zweien.
    let lane: CGFloat

    init(_ band: Band, lane: CGFloat) {
        func speaks(_ voice: Band.Voice) -> Bool { band.rowVoices.contains(voice) || band.spans.contains { $0.voice == voice } }
        voices = !speaks(.third) ? [.first, .me] : speaks(.me) ? [.first, .third, .me] : [.first, .third]
        self.lane = voices.count > 2 && lane >= 8 ? (lane * 0.7).rounded(.down) : lane
    }

    /// Drei große Reihen liegen dicht: Dort trägt das gehörte Stück nur den Punkt und wächst nicht über die Nachbarn hinaus.
    var growsMarker: Bool { voices.count < 3 || lane < 13 }

    var height: CGFloat { CGFloat(voices.count) * (lane + Self.gap) - Self.gap }

    /// Oberkante der Reihe einer Stimme; ohne Namen liegt sie auf der Mittellinie.
    func top(of voice: Band.Voice) -> CGFloat {
        guard let row = voices.firstIndex(of: voice) else { return (height - lane) / 2 }
        return CGFloat(row) * (lane + Self.gap)
    }
}

/// Der Gesprächsstreifen, Markenzeichen von Fonotinta: ein Gespräch als Hin und Her. Jede Stimme hat ihre Reihe, „Ich“ die unterste;
/// grau in der Mitte liegt, wer noch keinen Namen hat. Er füllt immer die volle Breite: je Absatz ein Stück, genau so
/// lang, wie gesprochen wurde. Fähnchen schweben über markierten Stellen. Das Stück, um das es geht, ist höher und
/// trägt den Punkt genau an der Stelle (`Marker`); so verdeckt nichts einen Redebeitrag. Fundstellen stehen in voller Farbe, der Rest tritt zurück. Der Faden zum Satz kommt von `SoundThread`.
struct ConversationBand: View, Animatable {
    let band: Band
    /// Stelle des Punkts in Sekunden; `nil` = keiner.
    var ring: Double?
    /// Fundstellen in Sekunden: Ihre Stücke bleiben voll gefärbt, alle anderen verblassen.
    var hits: [Double] = []
    /// Ein Absatz, um den es gerade geht: Sein Stück wird kräftiger, alle anderen bleiben, wie sie sind.
    var focus: Double?
    /// Höhe einer Reihe bei zwei Stimmen.
    var lane: CGFloat = 14
    var showsFlags = true
    /// `false`: Über einem zu schmalen Stück steht kein Punkt, dort endet schon die Spitze der Sprechblase.
    var showsTip = true
    /// Ganz am Anfang kein Punkt: Die Stelle ist ohnehin klar.
    var hidesRingAtStart = false
    /// In der Lupe steht in jedem Stück, wann der Absatz beginnt, dieselbe Zeit wie an ihm im Text. Hier: der Anfang des Ausschnitts in
    /// Sekunden; `nil` = keine Zeiten.
    var timesFrom: Double?
    /// Der eine große Moment der App: Bekommt ein Stück einen Namen, gleitet es aus der grauen Mitte in seine Reihe und wird zu Tinte.
    /// `before`: die Stücke davor; leer = nichts bewegt sich. `settle`: 0 = noch wie davor, 1 = angekommen.
    var before: [Band.Span] = []
    var settle: Double = 1
    /// Die neuen Namen waren schon als blasser Vorschlag zu sehen: Dann bleibt alles an seinem Platz, und nur die Tinte läuft hinein.
    var fillsInPlace = false
    /// Eigene Farbe eines Stücks nach Stimme und Zeit (neue Abschrift ab drei Personen); `nil` = die übliche.
    var tones: ((Band.Voice, Double) -> Color?)?

    var animatableData: Double {
        get { settle }
        set { settle = newValue }
    }

    /// Platz für die Fähnchen: 15 hoch, 5 über dem Streifen.
    static let flagRoom: CGFloat = 20
    /// Halbe Höhe, die für das hervorgehobene Stück frei bleibt.
    static let ringRadius: CGFloat = 11
    /// Ab hier so flach, dass kurze Stücke derselben Stimme verschmelzen.
    static let smallLane: CGFloat = 5
    /// Wo der Streifen nur zeigt und man nicht mit ihm arbeitet.
    static let quietLane: CGFloat = 8
    private typealias P = AppRecipe.Palette

    /// Freier Raum über dem Streifen, damit Fähnchen und das höhere Stück ganz zu sehen sind.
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
        // Bei drei Reihen hat jede dieselbe Grundlinie, sonst sähe nur die mittlere wie eine Spur aus.
        let lines = rows.voices.count > 2 ? rows.voices.map { top + rows.top(of: $0) + rows.lane / 2 } : [middle]
        for y in lines { context.fill(Path(CGRect(x: 0, y: y - 0.75, width: size.width, height: 1.5)), with: .color(P.line)) }
        let lit = hits.isEmpty ? nil : Set(hits.compactMap { layout.piece(at: $0, voice: band.voice(at: $0), in: pieces) })
        let aimed = focus.flatMap { layout.piece(at: $0, voice: band.voice(at: $0), in: pieces) }
        let rects = Self.rects(of: pieces, rows: rows, top: top, width: size.width, least: least)
        let marker = shownRing.flatMap { Self.marker(at: $0, in: band, layout: layout, pieces: pieces, rects: rects, width: size.width, grows: rows.growsMarker) }
        let moving = settle < 1 ? InkFlow.moving(pieces, layout: layout, before: before) : [:]
        let places: [Double] = moving.keys.sorted().map { pieces[$0].from }
        for (index, piece) in pieces.enumerated() where index != marker?.index {
            let isLit: Bool? = index == aimed ? true : lit.map { $0.contains(index) }
            if let old = moving[index] {
                let share: Double = InkFlow.share(settle, at: piece.from, first: places.first ?? 0, last: places.last ?? 0)
                let way: CGFloat = fillsInPlace ? 0 : (rows.top(of: old) - rows.top(of: piece.voice)) * CGFloat(1 - share)
                let rect: CGRect = rects[index].offsetBy(dx: 0, dy: way)
                if fillsInPlace {
                    draw(piece.voice, in: rect, isLit: false, context: context)
                } else {
                    draw(old, in: rect, isLit: isLit, context: context)
                }
                var ink = context
                ink.opacity = share
                draw(piece.voice, in: rect, isLit: isLit, context: ink)
                continue
            }
            draw(piece.voice, in: rects[index], isLit: isLit, own: own(piece, layout), context: context)
            drawTime(of: piece, in: rects[index], layout: layout, context: context)
        }
        drawEmptyPlaces(layout, in: context, width: size.width, top: top, height: rows.height)
        drawCuts(layout, in: context, width: size.width, middle: middle, cleared: lines.count > 1 ? rows.height : 3)
        if showsFlags { drawFlags(layout, in: context, width: size.width, top: top) }
        // Seine Zeit steht schon groß darunter.
        if let marker {
            Self.draw(marker, own: pieces.indices.contains(marker.index) ? own(pieces[marker.index], layout) : nil, in: context)
            let flags: [CGFloat] = showsFlags ? band.marks.map { Self.flagPlace($0, in: band, layout: layout, width: size.width) } : []
            if showsTip, let tip = Self.tip(of: marker, top: top, width: size.width, flags: flags) {
                context.fill(Path(ellipseIn: tip), with: .color(Self.ringColor(marker.voice)))
            }
        }
    }

    /// Wo die Stücke liegen, eines je `pieces`.
    static func rects(of pieces: [BandLayout.Piece], rows: BandRows, top: CGFloat, width: CGFloat, least: CGFloat) -> [CGRect] {
        // Wo die Reihe vorher endete: Zwischen zwei Stücken bleibt immer eine sichtbare Lücke.
        var ends: [CGFloat: CGFloat] = [:]
        return pieces.map { piece in
            let y = top + rows.top(of: piece.voice)
            let from = min(width * CGFloat(piece.from), width - least), to = width * CGFloat(piece.to)
            // Das letzte Stück endet genau am Rand.
            var rect = CGRect(x: from, y: y, width: max(least, to - from - (to > width - 0.5 ? 0 : 1.8)), height: rows.lane)
            if let end = ends[y], rect.minX < end + 1.8 {
                let start = min(end + 1.8, width - least)
                rect = CGRect(x: start, y: y, width: max(least, rect.maxX - start), height: rows.lane)
            }
            ends[y] = rect.maxX
            return rect
        }
    }

    /// Das hervorgehobene Stück: genau so breit wie der Absatz, nur etwas höher, mit dem Punkt darin.
    struct Marker: Equatable {
        var index: Int
        var voice: Band.Voice
        var rect: CGRect
        var dot: CGPoint
        /// 0 = Das Stück ist zu schmal für einen Punkt.
        var radius: CGFloat
    }

    static func marker(at time: Double, in band: Band, layout: BandLayout, pieces: [BandLayout.Piece], rects: [CGRect], width: CGFloat,
                       grows: Bool = true) -> Marker? {
        guard let index = layout.piece(at: time, voice: band.voice(at: time), in: pieces), rects.indices.contains(index) else { return nil }
        let own = rects[index]
        let rect = !grows ? own : own.insetBy(dx: 0, dy: -min(4, max(0, ringRadius - own.height / 2)))
        let wanted = min(own.height >= 24 ? 6.5 : 4.7, rect.width / 2 - 1.8)
        let radius: CGFloat = wanted >= 1.5 ? wanted : 0
        // Der Punkt und der Faden darunter bleiben ganz im Stück.
        let edge = radius > 0 ? radius + 1.8 : min(1.5, rect.width / 2)
        let x = max(rect.minX + edge, min(rect.maxX - edge, width * CGFloat(layout.position(of: time))))
        return Marker(index: index, voice: pieces[index].voice, rect: rect, dot: CGPoint(x: x, y: rect.midY), radius: radius)
    }

    /// Ist das Stück zu schmal für den Punkt, steht er in seiner Farbe darüber, im Platz der Fähnchen: So verdeckt er keinen Nachbarn. Steht
    /// dort schon ein Fähnchen, zeigt dieses die Stelle; `nil` = kein Punkt.
    static func tip(of marker: Marker, top: CGFloat, width: CGFloat, flags: [CGFloat]) -> CGRect? {
        let radius: CGFloat = 3.2
        guard marker.radius == 0, top >= 12 else { return nil }
        let x = min(max(marker.dot.x, radius), width - radius)
        guard !flags.contains(where: { x + radius > $0 - 2 && x - radius < $0 + 12 }) else { return nil }
        return CGRect(x: x - radius, y: top - 8 - radius, width: 2 * radius, height: 2 * radius)
    }

    /// Dasselbe Stück für den Faden, der daraus wächst.
    static func marker(at time: Double, in band: Band, lane: CGFloat, showsFlags: Bool, width: CGFloat) -> Marker? {
        let layout = BandLayout(band), rows = BandRows(band, lane: lane)
        let isSmall = lane <= smallLane
        let pieces = calm(layout.pieces(of: band), width: width, isSmall: isSmall)
        let rects = rects(of: pieces, rows: rows, top: top(rows, showsFlags: showsFlags, hasRing: true), width: width, least: isSmall ? 4 : 2)
        return marker(at: time, in: band, layout: layout, pieces: pieces, rects: rects, width: width, grows: rows.growsMarker)
    }

    private func own(_ piece: BandLayout.Piece, _ layout: BandLayout) -> Color? {
        guard let tones else { return nil }
        return tones(piece.voice, layout.time(at: (piece.from + piece.to) / 2))
    }

    private static func draw(_ marker: Marker, own: Color? = nil, in context: GraphicsContext) {
        let corner = min(marker.rect.height >= 24 ? 6 : 5, marker.rect.width / 2)
        context.fill(Path(roundedRect: marker.rect, cornerRadius: corner), with: .color(own ?? ringColor(marker.voice)))
        guard marker.radius > 0 else { return }
        let dot = CGRect(x: marker.dot.x, y: marker.dot.y, width: 0, height: 0).insetBy(dx: -marker.radius, dy: -marker.radius)
        context.fill(Path(ellipseIn: dot), with: .color(P.paper))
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
    private func draw(_ voice: Band.Voice, in rect: CGRect, isLit: Bool?, own: Color? = nil, context: GraphicsContext) {
        let radius: CGFloat = rect.height >= 24 ? 6 : rect.height >= 13 ? 3.5 : 2.5
        var tone: Color = own ?? Self.color(voice)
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

    /// Hier fehlt der Ton: eine gestrichelte Lücke.
    private func drawCuts(_ layout: BandLayout, in context: GraphicsContext, width: CGFloat, middle: CGFloat, cleared: CGFloat) {
        let step = width / CGFloat(layout.fields)
        for cut in layout.cuts {
            let from = CGFloat(cut.lowerBound) * step + 1, to = CGFloat(cut.upperBound) * step - 3
            context.fill(Path(CGRect(x: from - 2, y: middle - cleared / 2, width: to - from + 5, height: cleared)), with: .color(P.paper))
            context.stroke(Self.dash(from: from, to: to, y: middle), with: .color(P.muted), style: StrokeStyle(lineWidth: 3, dash: [4, 4]))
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

    /// Farbe des hervorgehobenen Stücks und seines Fadens.
    static func ringColor(_ voice: Band.Voice?) -> Color {
        guard let voice, voice != .unknown else { return P.muted }
        return color(voice)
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

    /// Beispiel für den Einstieg: die ersten 67 Sekunden des Arztgesprächs.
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

/// Wie die Tinte in den Streifen läuft (reine Rechnung). Ein Stück bewegt sich für sich; bekommen viele auf einmal einen Namen, läuft es wie
/// beim Schreiben von links nach rechts durch.
enum InkFlow {
    /// Die Dauer der ganzen Bewegung in Sekunden: ein Stück, viele Stücke.
    static let one: Double = 0.3
    static let many: Double = 0.8

    /// Welche Stücke vorher eine andere Stimme hatten, und welche.
    static func moving(_ pieces: [BandLayout.Piece], layout: BandLayout, before: [Band.Span]) -> [Int: Band.Voice] {
        guard !before.isEmpty else { return [:] }
        var result: [Int: Band.Voice] = [:]
        for (index, piece) in pieces.enumerated() {
            let time: Double = layout.time(at: (piece.from + piece.to) / 2)
            guard let old = before.last(where: { $0.start <= time && time <= $0.end })?.voice, old != piece.voice else { continue }
            result[index] = old
        }
        return result
    }

    /// Wie weit ein Stück an der Stelle `place` schon ist, 0…1. Das letzte beginnt nach der Hälfte der Zeit.
    static func share(_ settle: Double, at place: Double, first: Double, last: Double) -> Double {
        guard last > first else { return min(1, max(0, settle)) }
        let delay: Double = (place - first) / (last - first) * 0.5
        return min(1, max(0, (settle - delay) / 0.5))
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

/// „19 Min.“, „81 Min.“ oder „4 Std. 28 Min.“, nie umbrochen. Einzige Stelle für Dauern in Worten, immer kaufmännisch gerundet: 02:46 sind 3 Min.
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
    /// Mitte des Absatzes; dort sitzt der Punkt.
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
        /// Beginn des Absatzes, aus dem der Satz stammt.
        let highlightStart: Double?
        /// Derselbe Satz ohne Auslassung, für die Sprechblase.
        let highlightWhole: String?
        let people: [Band.Person]
    }

    private static var stored: [UUID: Entry] = [:]

    static func forget(_ id: UUID) { stored[id] = nil }
    static func forgetAll() { stored = [:] }

    static func band(for conversation: Conversation) -> Band { entry(for: conversation).band }

    /// Der Satz, der auf der Startseite steht.
    static func highlight(for conversation: Conversation) -> Highlight? { entry(for: conversation).highlight }

    /// „02:06“ am Satz der Startseite: dieselbe Zeit wie am Absatz in der Abschrift.
    static func highlightStart(for conversation: Conversation) -> Double? { entry(for: conversation).highlightStart }

    /// Der Satz der Startseite ganz, ohne „…“.
    static func highlightWhole(for conversation: Conversation) -> String? { entry(for: conversation).highlightWhole }

    static func people(for conversation: Conversation) -> [Band.Person] { entry(for: conversation).people }

    private static func entry(for conversation: Conversation) -> Entry {
        if let hit = stored[conversation.id], hit.data == conversation.segmentsData, hit.gaps == conversation.gapsData, hit.duration == conversation.duration {
            return hit
        }
        let segments = conversation.segments
        let highlight = Highlight.make(from: segments)
        let source: Segment? = highlight.flatMap { TranscriptView.paragraph(at: $0.time, in: segments) }
        let entry = Entry(data: conversation.segmentsData, gaps: conversation.gapsData, duration: conversation.duration,
                          band: Band.make(segments: segments, duration: conversation.duration, gaps: conversation.gaps),
                          highlight: highlight,
                          highlightStart: source?.start,
                          highlightWhole: source.map { TranscriptSearch.wholeSentences($0.text, limit: 140) },
                          people: Band.people(in: segments))
        stored[conversation.id] = entry
        return entry
    }
}

/// Der markierte Satz eines Gesprächs für die Listen, links die feine Linie in der Farbe der Stimme wie in der Abschrift. Er sagt, worum
/// es ging. Steht darunter der Streifen des Gesprächs (`ConversationRow`), entfällt die Linie.
struct SentenceLine: View {
    let conversation: Conversation
    var showsVoice = true
    @Environment(\.dynamicTypeSize) private var typeSize
    private typealias P = AppRecipe.Palette

    var body: some View {
        if let highlight = BandCache.highlight(for: conversation) {
            Text(highlight.text).font(.subheadline).foregroundStyle(P.ink)
                .lineLimit(typeSize.isAccessibilitySize ? 3 : 2)
                .multilineTextAlignment(.leading)
                .fixedSize(horizontal: false, vertical: true)
                .frame(maxWidth: .infinity, alignment: .leading)
                .padding(.leading, showsVoice ? 14 : 0)
                .overlay(alignment: .leading) { if showsVoice { Capsule().fill(color(highlight)).frame(width: 3).padding(.vertical, 2) } }
        } else {
            Color.clear.frame(maxWidth: .infinity).frame(height: 0)
        }
    }

    /// Ohne Legende nur zwei Farben: alle anderen und „Ich“.
    private func color(_ highlight: Highlight) -> Color {
        ConversationBand.color(BandCache.band(for: conversation).meAndOthers.voice(at: highlight.time) ?? .unknown)
    }
}

/// Zeile eines Gesprächs: Name und Zeitpunkt, darunter sein markierter Satz, dann klein sein eigener Streifen mit der Dauer. Oben eine Haarlinie.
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
                SentenceLine(conversation: conversation, showsVoice: false).padding(.top, 3)
                HStack(spacing: 20) {
                    // Ohne Legende nur zwei Farben: alle anderen und „Ich“.
                    ConversationBand(band: BandCache.band(for: conversation).meAndOthers, lane: ConversationBand.smallLane, showsFlags: false)
                    Text(DurationText.full(conversation.duration)).font(.subheadline).monospacedDigit().foregroundStyle(P.muted)
                        .lineLimit(1).fixedSize()
                }
                .padding(.top, 7).padding(.bottom, 13)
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
