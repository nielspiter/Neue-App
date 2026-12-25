import SwiftUI
import PhotoCore

/// Der Gesprächsstreifen, Markenzeichen von Fonotinta: ein Gespräch als Hin und Her. Die anderen stehen über der Mittellinie,
/// „Ich“ darunter, grau in der Mitte, wer noch keinen Namen hat. Er füllt immer die volle Breite: je Absatz ein Stück, genau so
/// lang, wie gesprochen wurde. Fähnchen schweben über markierten Stellen, der Ring zeigt die Stelle, um die es geht. Fundstellen
/// stehen in voller Farbe, der Rest tritt zurück. Der Faden zum Satz kommt von `SoundThread`.
struct ConversationBand: View {
    let band: Band
    /// Stelle des Rings in Sekunden; `nil` = kein Ring.
    var ring: Double?
    /// Fundstellen in Sekunden: Ihre Stücke bleiben voll gefärbt, alle anderen verblassen.
    var hits: [Double] = []
    /// Höhe einer Spur; über und unter der Mittellinie liegt je eine.
    var lane: CGFloat = 14
    var showsFlags = true
    /// Weitere Personen im zweiten Ton. Nur dort, wo daneben steht, wem er gehört; sonst sind alle anderen Kopiertinte.
    var separatesOthers = false

    /// Platz für die Fähnchen: 15 hoch, 5 über dem Streifen.
    static let flagRoom: CGFloat = 20
    static let ringRadius: CGFloat = 11
    private typealias P = AppRecipe.Palette

    /// Freier Raum über dem Streifen, damit Fähnchen und Ring ganz zu sehen sind.
    static func top(lane: CGFloat, showsFlags: Bool, hasRing: Bool) -> CGFloat {
        max(showsFlags ? flagRoom : 0, hasRing ? max(0, ringRadius - lane / 2) : 0)
    }

    static func height(lane: CGFloat, showsFlags: Bool, hasRing: Bool) -> CGFloat {
        top(lane: lane, showsFlags: showsFlags, hasRing: hasRing) + lane * 2 + 2 + (hasRing ? max(0, ringRadius - lane / 2) : 0)
    }

    var body: some View {
        Canvas { context, size in draw(in: context, size: size) }
            .frame(height: Self.height(lane: lane, showsFlags: showsFlags, hasRing: ring != nil))
            .frame(maxWidth: .infinity)
            .accessibilityHidden(true)
    }

    private func draw(in context: GraphicsContext, size: CGSize) {
        let layout = BandLayout(band)
        let pieces = Self.calm(layout.pieces(of: band), width: size.width, separatesOthers: separatesOthers)
        let top = Self.top(lane: lane, showsFlags: showsFlags, hasRing: ring != nil)
        let middle = top + lane + 1
        context.fill(Path(CGRect(x: 0, y: middle - 0.75, width: size.width, height: 1.5)), with: .color(P.line))
        let lit = hits.isEmpty ? nil : Set(hits.compactMap { layout.piece(at: $0, voice: band.voice(at: $0), in: pieces) })
        let ringPlace = ring.map { Self.place(of: $0, in: band, layout: layout, width: size.width, lane: lane, middle: middle) }
        let ringTop = ring.map { Self.laneTop(band.voice(at: $0) ?? .unknown, lane: lane, middle: middle) }
        // Wo die Spur vorher endete: Zwischen zwei Stücken bleibt immer eine sichtbare Lücke.
        var ends: [CGFloat: CGFloat] = [:]
        for (index, piece) in pieces.enumerated() {
            let laneY = Self.laneTop(piece.voice, lane: lane, middle: middle)
            var rect = rect(of: piece, laneY: laneY, width: size.width)
            if let end = ends[laneY], rect.minX < end + 1.8 {
                let from = min(end + 1.8, size.width - 2)
                rect = CGRect(x: from, y: laneY, width: max(2, rect.maxX - from), height: lane)
            }
            ends[laneY] = rect.maxX
            // Der Ring steht frei: In seiner Spur bleiben neben ihm nur Stücke, die noch als Stück zu lesen sind; in der
            // anderen Spur weicht das Stück, durch das sein Faden läuft.
            let hidden: ClosedRange<CGFloat>? = ringPlace.map { place in
                let half: CGFloat = laneY == ringTop ? Self.ringRadius + 1 : laneY > (ringTop ?? 0) ? 3.5 : 0
                return (place.x - half)...(place.x + half)
            }
            for part in Self.parts(of: rect, without: hidden) {
                draw(piece.voice, in: part, isLit: lit.map { $0.contains(index) }, context: context)
            }
        }
        drawEmptyPlaces(layout, in: context, width: size.width, top: top)
        drawCuts(layout, in: context, width: size.width, middle: middle)
        if showsFlags { drawFlags(layout, in: context, width: size.width, top: top) }
        if let ring, let ringPlace {
            Self.drawRing(at: ringPlace, color: Self.ringColor(band.voice(at: ring), separatesOthers: separatesOthers), in: context)
        }
    }

    /// Was von einem Stück neben der verdeckten Stelle übrig bleibt; Splitter unter 4 Punkt entfallen.
    nonisolated static func parts(of rect: CGRect, without hidden: ClosedRange<CGFloat>?) -> [CGRect] {
        guard let hidden, rect.maxX > hidden.lowerBound, rect.minX < hidden.upperBound, hidden.upperBound > hidden.lowerBound else { return [rect] }
        let left = CGRect(x: rect.minX, y: rect.minY, width: max(0, hidden.lowerBound - rect.minX), height: rect.height)
        let right = CGRect(x: hidden.upperBound, y: rect.minY, width: max(0, rect.maxX - hidden.upperBound), height: rect.height)
        return [left, right].filter { $0.width >= 4 }
    }

    /// Splitter verschmelzen mit dem Nachbarn, der in derselben Farbe daneben liegt.
    nonisolated static func calm(_ pieces: [BandLayout.Piece], width: CGFloat, separatesOthers: Bool) -> [BandLayout.Piece] {
        func tone(_ voice: Band.Voice) -> Band.Voice { voice == .third && !separatesOthers ? .first : voice }
        var result: [BandLayout.Piece] = []
        for piece in pieces {
            if let last = result.last, last.voice != .unknown, tone(last.voice) == tone(piece.voice), CGFloat(piece.from - last.to) * width < 3,
               min(last.to - last.from, piece.to - piece.from) * Double(width) < 7 {
                result[result.count - 1].to = piece.to
            } else {
                result.append(piece)
            }
        }
        return result
    }

    /// `isLit`: `nil` = es gibt keine Fundstellen.
    private func draw(_ voice: Band.Voice, in rect: CGRect, isLit: Bool?, context: GraphicsContext) {
        let radius: CGFloat = lane >= 24 ? 6 : lane >= 13 ? 3.5 : 2.5
        var tone = Self.color(voice == .third && !separatesOthers ? .first : voice)
        // Das Grau ohne Namen ist selbst schon blass; eine Fundstelle braucht mehr Kraft.
        if isLit == true, voice == .unknown { tone = P.muted }
        context.fill(Path(roundedRect: rect, cornerRadius: min(radius, rect.width / 2)), with: .color(tone.opacity(isLit == false ? 0.3 : 1)))
    }

    private func rect(of piece: BandLayout.Piece, laneY: CGFloat, width: CGFloat) -> CGRect {
        let from = width * CGFloat(piece.from), to = width * CGFloat(piece.to)
        // Das letzte Stück endet genau am Rand.
        return CGRect(x: from, y: laneY, width: max(2, to - from - (to > width - 0.5 ? 0 : 1.8)), height: lane)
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
    private func drawEmptyPlaces(_ layout: BandLayout, in context: GraphicsContext, width: CGFloat, top: CGFloat) {
        let lanes = lane * 2 + 2
        for hole in band.holes where hole.end - hole.start >= 0.01 {
            let from = width * CGFloat(layout.position(of: hole.start)), to = width * CGFloat(layout.position(of: min(hole.end, band.duration)))
            let frame = CGRect(x: from + 0.75, y: top + 0.75, width: max(6, to - from - 3), height: lanes - 1.5)
            context.fill(Path(roundedRect: frame.insetBy(dx: -1.5, dy: -0.75), cornerRadius: 3), with: .color(P.paper))
            context.stroke(Path(roundedRect: frame, cornerRadius: 3), with: .color(P.muted), lineWidth: 1.5)
        }
    }

    private func drawFlags(_ layout: BandLayout, in context: GraphicsContext, width: CGFloat, top: CGFloat) {
        for mark in band.marks {
            let x = min(width - 10, max(0, width * CGFloat(layout.position(of: band.middle(at: mark))) - 0.9))
            context.fill(Self.flag(x: x, foot: top - 5, top: top - Self.flagRoom), with: .color(P.ink))
        }
    }

    /// Wo der Ring sitzt: in der Spur dessen, der dort spricht, und nie am Rand abgeschnitten.
    static func place(of time: Double, in band: Band, layout: BandLayout, width: CGFloat, lane: CGFloat, middle: CGFloat) -> CGPoint {
        var x = width * CGFloat(layout.position(of: time))
        // Neben einem Schnitt rückt der Ring zur Seite, damit die gestrichelte Lücke zu sehen bleibt.
        for cut in layout.cuts {
            let from = width * CGFloat(cut.lowerBound) / CGFloat(layout.fields), to = width * CGFloat(cut.upperBound) / CGFloat(layout.fields)
            if x >= to - 0.5 { x = max(x, to + ringRadius) } else { x = min(x, from - ringRadius) }
            if x < to { break }
        }
        x = min(width - ringRadius, max(ringRadius, x))
        return CGPoint(x: x, y: laneTop(band.voice(at: time) ?? .unknown, lane: lane, middle: middle) + lane / 2)
    }

    /// Farbe von Ring und Faden.
    static func ringColor(_ voice: Band.Voice?, separatesOthers: Bool) -> Color {
        guard let voice, voice != .unknown else { return P.muted }
        return color(voice == .third && !separatesOthers ? .first : voice)
    }

    static func drawRing(at place: CGPoint, color: Color, in context: GraphicsContext) {
        func disc(_ radius: CGFloat) -> Path {
            Path(ellipseIn: CGRect(x: place.x - radius, y: place.y - radius, width: radius * 2, height: radius * 2))
        }
        context.fill(disc(ringRadius), with: .color(P.paper))
        context.fill(disc(9), with: .color(color))
        context.fill(disc(4.7), with: .color(P.paper))
    }

    /// Über der Linie die anderen, darunter „Ich“, auf der Linie Stimmen ohne Namen.
    nonisolated static func laneTop(_ voice: Band.Voice, lane: CGFloat, middle: CGFloat) -> CGFloat {
        switch voice {
        case .first, .third: return middle - 1 - lane
        case .me: return middle + 1
        case .unknown: return middle - lane / 2
        }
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

/// Wer im Streifen oben und unten liegt, in Worten: „Oben Dr. Brandt, unten Sie“.
enum BandWho {
    /// `nil`, wenn noch niemand außer „Ich“ benannt ist.
    static func text(_ people: [Band.Person]) -> String? {
        let others = people.filter { $0.voice != .me }.map(\.name)
        guard !others.isEmpty else { return nil }
        let names = others.joined(separator: ", ")
        return people.contains { $0.voice == .me } ? T("band.who", names) : T("band.who.others", names)
    }

    /// Einmalige Erklärung am allerersten Gespräch.
    static func firstTime(_ people: [Band.Person]) -> String {
        let others = people.filter { $0.voice != .me }.map(\.name)
        guard !others.isEmpty else { return T("home.strip.unnamed") }
        return T("home.strip.names", others.joined(separator: ", "))
    }
}

/// Dasselbe Fähnchen als Zeichen neben Text.
struct FlagMark: Shape {
    func path(in rect: CGRect) -> Path {
        ConversationBand.flag(x: rect.minX, foot: rect.maxY, top: rect.minY, scale: (rect.width - 1.5) / 8)
    }
}

/// Die Taste zum Markieren trägt dasselbe Fähnchen wie der Streifen, als Umriss oder gefüllt.
struct FlagKey: View {
    var isFilled = false

    var body: some View {
        Canvas { context, size in
            var pole = Path()
            pole.move(to: CGPoint(x: 1, y: 1))
            pole.addLine(to: CGPoint(x: 1, y: size.height - 1))
            var cloth = Path()
            cloth.move(to: CGPoint(x: 1, y: 2))
            cloth.addLine(to: CGPoint(x: size.width - 1, y: 8.5))
            cloth.addLine(to: CGPoint(x: 1, y: 15))
            let style = StrokeStyle(lineWidth: 2, lineCap: .round, lineJoin: .round)
            if isFilled { context.fill(cloth, with: .foreground) }
            context.stroke(pole, with: .foreground, style: style)
            context.stroke(cloth, with: .foreground, style: style)
        }
        .accessibilityHidden(true)
    }
}

/// Wer welche Farbe hat: ein Stück des Streifens in seiner Spur (die anderen oben, Ich unten), daneben der Name.
struct BandLegend: View {
    let people: [Band.Person]
    private typealias P = AppRecipe.Palette

    var body: some View {
        ChipLayout(spacing: 14, rowSpacing: 2) {
            ForEach(groups, id: \.voice) { group in
                HStack(spacing: 6) {
                    RoundedRectangle(cornerRadius: 2.5).fill(ConversationBand.color(group.voice))
                        .frame(width: 14, height: 7)
                        .offset(y: group.voice == .me ? 3 : -3)
                    Text(group.names).font(.footnote).foregroundStyle(P.ink)
                        .multilineTextAlignment(.leading)
                }
            }
        }
        .dynamicTypeSize(...DynamicTypeSize.accessibility1)
        // Die Namen stehen auch an jedem Absatz.
        .accessibilityHidden(true)
    }

    private struct Group {
        let voice: Band.Voice
        let names: String
    }

    /// Weitere Personen teilen sich den zweiten Ton, also stehen ihre Namen zusammen.
    private var groups: [Group] {
        var result: [Group] = []
        for voice in [Band.Voice.first, .third, .me] {
            let names = people.filter { $0.voice == voice }.map { Speaker.display($0.name) }
            if !names.isEmpty { result.append(Group(voice: voice, names: names.joined(separator: ", "))) }
        }
        return result
    }
}

/// Dauer als leichte große Zahl, die Einheit kleiner und ruhiger: „19 Min.“, „4 Std. 28 Min.“.
struct DurationLabel: View {
    let seconds: Double
    let size: CGFloat
    var style: Font.TextStyle = .title2

    var body: some View {
        parts.reduce(Text(verbatim: "")) { text, part in
            text + Text(verbatim: part.text)
                .font(AppRecipe.Typo.gantari(part.isNumber ? size : size * 0.68, part.isNumber ? .light : .regular, relativeTo: style))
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

/// Zeile eines Gesprächs: Titel und Dauer auf einer Grundlinie, darunter „Gestern, 14:15“. Oben eine Haarlinie.
struct ConversationRow: View {
    let conversation: Conversation
    let now: Date
    @Environment(\.dynamicTypeSize) private var typeSize
    private typealias P = AppRecipe.Palette

    var body: some View {
        VStack(spacing: 0) {
            Rectangle().fill(P.line).frame(height: 1)
            ConversationHeading(conversation: conversation, now: now, size: 18, number: 21)
                .padding(.vertical, typeSize.isAccessibilitySize ? 16 : 9)
        }
        .contentShape(Rectangle())
        .accessibilityElement(children: .combine)
        .accessibilityAddTraits(.isButton)
    }
}

/// Titel, Dauer und Zeitpunkt. Bei sehr großer Schrift steht die Dauer in der Zeile darunter.
struct ConversationHeading: View {
    let conversation: Conversation
    let now: Date
    /// Schriftgröße des Titels und der Dauer.
    let size: CGFloat
    let number: CGFloat
    @Environment(\.dynamicTypeSize) private var typeSize
    private typealias P = AppRecipe.Palette

    var body: some View {
        VStack(alignment: .leading, spacing: 1) {
            HStack(alignment: .firstTextBaseline, spacing: 12) {
                Text(conversation.title)
                    .font(AppRecipe.Typo.gantari(size, .semibold, relativeTo: size > 20 ? .title2 : .headline))
                    .foregroundStyle(P.ink)
                    .fixedSize(horizontal: false, vertical: true)
                    .keepsWordsWhole()
                    .frame(maxWidth: .infinity, alignment: .leading)
                if !typeSize.isAccessibilitySize {
                    DurationLabel(seconds: conversation.duration, size: number).lineLimit(1).fixedSize()
                }
            }
            Text(meta).font(.subheadline).monospacedDigit().foregroundStyle(P.muted)
                .fixedSize(horizontal: false, vertical: true)
        }
        .multilineTextAlignment(.leading)
    }

    private var meta: String {
        let when = DayText.row(conversation.createdAt, now: now) + ", " + DayText.time(conversation.createdAt)
        return typeSize.isAccessibilitySize ? when + ", " + DurationText.full(conversation.duration) : when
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
