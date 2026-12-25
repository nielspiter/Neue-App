import SwiftUI
import PhotoCore

/// Der Gesprächsstreifen, Markenzeichen von Fonotinta: ein Gespräch als Hin und Her. Die anderen stehen über der Mittellinie,
/// „Ich“ darunter, grau in der Mitte, wer noch keinen Namen hat; so liest man es auch ohne Farben. Er füllt immer die
/// volle Breite. Fähnchen: markierte Stellen. In der Abschrift wandert ein Zeiger mit. Fundstellen stehen in voller
/// Farbe, der Rest tritt zurück. Beides ändert nur die Farbe: Die Stücke sind für ein Gespräch überall dieselben (`BandLayout`).
struct ConversationBand: View {
    let band: Band
    /// Zeigerstelle in Sekunden; `nil` = kein Zeiger.
    var pointer: Double?
    /// Fundstellen in Sekunden: Ihre Stücke bleiben voll gefärbt, alle anderen verblassen.
    var hits: [Double] = []
    /// Höhe einer Spur; über und unter der Mittellinie liegt je eine.
    var lane: CGFloat = 9
    /// Kleinere Fähnchen in ruhigen Listenzeilen.
    var flagScale: CGFloat = 1
    var showsFlags = true
    /// Weitere Personen im zweiten Ton. Nur dort, wo daneben steht, wem er gehört; sonst sind alle anderen Kopiertinte.
    var separatesOthers = false
    /// Farbe des Grundes, auf dem der Streifen liegt.
    var ground: Color = AppRecipe.Palette.paper

    static let flagHeight: CGFloat = 11
    private typealias P = AppRecipe.Palette

    /// Beide Spuren und die Mittellinie.
    private var lanes: CGFloat { lane * 2 + 2 }
    private var top: CGFloat { showsFlags ? Self.flagHeight * flagScale : pointer == nil ? 0 : 4 }
    private var bottom: CGFloat { pointer == nil ? 0 : 4 }

    var body: some View {
        let layout = BandLayout(band)
        Canvas { context, size in
            draw(layout, in: context, size: size)
        }
        .frame(height: lanes + top + bottom)
        .frame(maxWidth: .infinity)
        .accessibilityHidden(true)
    }

    private func draw(_ layout: BandLayout, in context: GraphicsContext, size: CGSize) {
        let middle = top + lanes / 2
        let step = size.width / CGFloat(layout.fields)
        context.fill(Path(CGRect(x: 0, y: middle - 0.75, width: size.width, height: 1.5)), with: .color(P.line))
        let lit = hits.isEmpty ? nil : Set(hits.compactMap { layout.run(at: $0, voice: band.voice(at: $0)) })
        Self.drawRuns(layout, in: context, step: step, lane: lane, middle: middle, separatesOthers: separatesOthers, lit: lit)
        drawEmptyPlaces(layout, in: context, width: size.width)
        for cut in layout.cuts {
            let from = CGFloat(cut.lowerBound) * step, to = CGFloat(cut.upperBound) * step - 2
            context.fill(Path(CGRect(x: from - 1, y: middle - 1.5, width: to - from + 3, height: 3)), with: .color(ground))
            context.stroke(Self.dash(from: from, to: to, y: middle), with: .color(P.muted), style: StrokeStyle(lineWidth: 2, dash: [3, 3]))
        }
        drawFlagsAndPointer(layout, in: context, size: size, middle: middle)
    }

    /// Die Stücke; gemeinsam für den vollen und den kurzen Streifen. Folgt in derselben Spur gleich das nächste, ist die Fuge breiter.
    /// `lit`: Nur diese Stücke stehen in voller Farbe.
    static func drawRuns(_ layout: BandLayout, in context: GraphicsContext, step: CGFloat, lane: CGFloat, middle: CGFloat,
                         separatesOthers: Bool = false, lit: Set<Int>? = nil) {
        for (index, run) in layout.runs.enumerated() {
            let top = laneTop(run.voice, lane: lane, middle: middle)
            var joint: CGFloat = 1
            if index + 1 < layout.runs.count {
                let next = layout.runs[index + 1]
                if next.from == run.to, laneTop(next.voice, lane: lane, middle: middle) == top { joint = 2 }
            }
            let width = max(1.5, CGFloat(run.to - run.from) * step - joint)
            let rect = CGRect(x: CGFloat(run.from) * step, y: top, width: width, height: lane)
            let isLit = lit?.contains(index) ?? true
            var tone = color(run.voice == .third && !separatesOthers ? .first : run.voice)
            // Das Grau ohne Namen ist selbst schon blass; eine Fundstelle braucht mehr Kraft.
            if lit != nil, isLit, run.voice == .unknown { tone = P.muted }
            context.fill(Path(roundedRect: rect, cornerRadius: min(lane > 14 ? 4 : 3, width / 2)), with: .color(tone.opacity(isLit ? 1 : 0.3)))
        }
    }

    /// Ton ohne Text: ein leerer Rahmen.
    private func drawEmptyPlaces(_ layout: BandLayout, in context: GraphicsContext, width: CGFloat) {
        for hole in band.holes where hole.end - hole.start >= 0.01 {
            let from = width * layout.position(of: hole.start), to = width * layout.position(of: min(hole.end, band.duration))
            let frame = CGRect(x: from + 0.75, y: top + 0.75, width: max(6, to - from - 3), height: lanes - 1.5)
            context.fill(Path(roundedRect: frame.insetBy(dx: -1.5, dy: -0.75), cornerRadius: 3), with: .color(ground))
            context.stroke(Path(roundedRect: frame, cornerRadius: 3), with: .color(P.muted), lineWidth: 1.5)
        }
    }

    private func drawFlagsAndPointer(_ layout: BandLayout, in context: GraphicsContext, size: CGSize, middle: CGFloat) {
        let place = pointer.map { min(size.width - 2, max(2, size.width * layout.position(of: $0))) }
        if showsFlags {
            for mark in band.marks {
                var x = min(size.width - 9.5 * flagScale, max(0, size.width * layout.position(of: mark)))
                // Zeiger und Fähnchen an derselben Stelle: das Fähnchen rückt daneben, sonst verschmelzen beide.
                if let place, abs(x - place) < 6 { x = min(size.width - 9.5 * flagScale, place + 5) }
                context.fill(Self.flag(x: x, foot: middle, scale: flagScale), with: .color(P.ink))
            }
        }
        if let place {
            let bar = CGRect(x: place - 1.5, y: top - 3, width: 3, height: lanes + 6)
            context.fill(Path(roundedRect: bar, cornerRadius: 1.5), with: .color(P.ink))
        }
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
        flag.addRect(CGRect(x: x, y: top, width: 1.5, height: foot - top))
        flag.move(to: CGPoint(x: x + 1.5, y: top))
        flag.addLine(to: CGPoint(x: x + 1.5 + 8 * scale, y: top + 3.6 * scale))
        flag.addLine(to: CGPoint(x: x + 1.5, y: top + 7.2 * scale))
        flag.closeSubpath()
        return flag
    }

    /// Beispiel für den Einstieg und die leere Startseite: Fähnchen, Pause und beide Seiten kommen einmal vor.
    static let sample = Band(spans: [Band.Span(start: 0, end: 6, voice: .first), Band.Span(start: 6, end: 9, voice: .me),
                                     Band.Span(start: 9, end: 17, voice: .first), Band.Span(start: 18, end: 22, voice: .me),
                                     Band.Span(start: 22, end: 28, voice: .first)],
                             marks: [11.2], duration: 28)

    static func color(_ voice: Band.Voice) -> Color {
        switch voice {
        case .first: return P.brick
        case .me: return P.voice2
        case .third: return P.voiceThird
        case .unknown: return P.voice3
        }
    }
}

/// Dasselbe Fähnchen als Zeichen neben Text.
struct FlagMark: Shape {
    func path(in rect: CGRect) -> Path {
        ConversationBand.flag(x: rect.minX, foot: rect.maxY, top: rect.minY, scale: (rect.width - 1.5) / 8)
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

/// Kurzer Streifen eines Gesprächs (Ordner, Ich): Seine Länge steht für die Dauer, ohne Fähnchen und Schnitte.
struct ShortBand: View {
    /// `nil` = mehrere ältere Gespräche zusammen, als graues Stück.
    let band: Band?
    let width: CGFloat
    var lane: CGFloat = 9

    var body: some View {
        Canvas { context, size in
            let middle = size.height / 2
            guard let band else {
                let rect = CGRect(x: 0, y: middle - lane / 2, width: size.width, height: lane)
                context.fill(Path(roundedRect: rect, cornerRadius: min(3, size.width / 2)), with: .color(AppRecipe.Palette.voice3))
                return
            }
            context.fill(Path(CGRect(x: 0, y: middle - 0.75, width: size.width, height: 1.5)), with: .color(AppRecipe.Palette.line))
            let layout = BandLayout.short(band, width: size.width)
            ConversationBand.drawRuns(layout, in: context, step: size.width / CGFloat(layout.fields), lane: lane, middle: middle)
        }
        .frame(width: max(5, width), height: lane * 2 + 2)
        .accessibilityHidden(true)
    }
}

/// Mehrere Gespräche nebeneinander in einem gemeinsamen Maßstab. Sind es viele, stehen die neuesten einzeln und der Rest
/// als ein graues Stück davor.
struct ShortBands: View {
    let conversations: [Conversation]
    /// Dauer, die der vollen Breite entspricht (längster Ordner).
    let full: Double
    /// So viele stehen höchstens einzeln.
    let limit: Int
    var joint: CGFloat = 8
    var lane: CGFloat = 9
    /// Ältestes links (Ich) oder neuestes links (Ordner).
    var oldestFirst = false

    private struct Item: Identifiable {
        let id: Int
        let band: Band?
        let duration: Double
    }

    var body: some View {
        let items = self.items
        GeometryReader { geo in
            let room = max(10, geo.size.width - CGFloat(items.count - 1) * joint)
            HStack(spacing: joint) {
                ForEach(items) { item in
                    ShortBand(band: item.band, width: room * CGFloat(item.duration / max(full, 1)), lane: lane)
                }
            }
        }
        .frame(height: lane * 2 + 2)
        .accessibilityHidden(true)
    }

    private var items: [Item] {
        let sorted = conversations.sorted { $0.createdAt > $1.createdAt }
        let single = sorted.count > limit ? limit - 1 : sorted.count
        var result = sorted.prefix(single).enumerated().map { Item(id: $0.offset, band: BandCache.band(for: $0.element), duration: $0.element.duration) }
        let rest = sorted.dropFirst(single).reduce(0) { $0 + $1.duration }
        if rest > 0 { result.append(Item(id: single, band: nil, duration: rest)) }
        return oldestFirst ? result.reversed() : result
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

/// „19 Min.“ oder „4 Std. 28 Min.“, nie umbrochen.
enum DurationText {
    static func full(_ seconds: Double) -> String {
        let minutes = max(1, Int((seconds / 60).rounded()))
        let text = minutes < 60 ? T("folders.minutes", minutes)
            : minutes % 60 == 0 ? T("folders.hours", minutes / 60) : T("folders.hoursMinutes", minutes / 60, minutes % 60)
        return text.replacingOccurrences(of: " ", with: "\u{00A0}")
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
        let quote: String?
        let people: [Band.Person]
    }

    private static var stored: [UUID: Entry] = [:]

    static func forget(_ id: UUID) { stored[id] = nil }
    static func forgetAll() { stored = [:] }

    static func band(for conversation: Conversation) -> Band { entry(for: conversation).band }

    /// Der erste Satz, den der Nutzer selbst markiert hat.
    static func quote(for conversation: Conversation) -> String? { entry(for: conversation).quote }

    static func people(for conversation: Conversation) -> [Band.Person] { entry(for: conversation).people }

    private static func entry(for conversation: Conversation) -> Entry {
        if let hit = stored[conversation.id], hit.data == conversation.segmentsData, hit.gaps == conversation.gapsData, hit.duration == conversation.duration {
            return hit
        }
        let segments = conversation.segments
        let entry = Entry(data: conversation.segmentsData, gaps: conversation.gapsData, duration: conversation.duration,
                          band: Band.make(segments: segments, duration: conversation.duration, gaps: conversation.gaps),
                          quote: segments.first { $0.marked && $0.text.count >= 15 }?.text,
                          people: Band.people(in: segments))
        stored[conversation.id] = entry
        return entry
    }
}

/// Zeile eines Gesprächs an einer linken Kante: Titel und Dauer auf einer Grundlinie, Angaben, Gesprächsstreifen. Das neueste
/// ist größer und zeigt den Satz, den der Nutzer darin zuerst markiert hat.
struct ConversationRow: View {
    let conversation: Conversation
    var isNewest = false
    /// Im Ordner fehlt die Überschrift mit dem Tag; dann steht er in der Zeile.
    var showsDay = false
    @Environment(\.dynamicTypeSize) private var typeSize
    /// Das Fähnchen vor dem Satz wächst mit der Schrift.
    @ScaledMetric(relativeTo: .body) private var flagWidth: CGFloat = 11
    @ScaledMetric(relativeTo: .body) private var textScale: CGFloat = 1
    /// Der Streifen wächst mit der Schrift, bis die Stücke fast doppelt so hoch sind.
    private var bandScale: CGFloat { min(1.8, max(1, textScale)) }
    private typealias P = AppRecipe.Palette

    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            heading
            Text(meta).font(.subheadline).monospacedDigit().foregroundStyle(P.muted)
                .fixedSize(horizontal: false, vertical: true)
                .quietText()
                .padding(.top, 2)
            ConversationBand(band: BandCache.band(for: conversation), lane: (isNewest ? 9 : 7) * bandScale,
                             flagScale: (isNewest ? 1 : 0.8) * bandScale, separatesOthers: isNewest)
                .padding(.top, 5)
            if isNewest {
                let people = BandCache.people(for: conversation)
                if !people.isEmpty { BandLegend(people: people).padding(.top, 8) }
            }
            if isNewest, let quote = BandCache.quote(for: conversation) {
                HStack(alignment: .firstTextBaseline, spacing: 10) {
                    FlagMark().fill(P.ink).frame(width: min(flagWidth, 22), height: min(flagWidth, 22) * 15 / 11)
                        .alignmentGuide(.firstTextBaseline) { $0[.bottom] - 1 }
                    Text(AppLanguageChoice.quoted(TranscriptSearch.opening(quote, limit: 110)))
                        .font(.body).foregroundStyle(P.ink)
                        .fixedSize(horizontal: false, vertical: true)
                }
                .padding(.top, 10)
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .contentShape(Rectangle())
        .accessibilityElement(children: .combine)
        .accessibilityAddTraits(.isButton)
    }

    @ViewBuilder private var heading: some View {
        if typeSize.isAccessibilitySize {
            title
            DurationLabel(seconds: conversation.duration, size: 22).padding(.top, 2)
        } else {
            HStack(alignment: .firstTextBaseline, spacing: 12) {
                title.frame(maxWidth: .infinity, alignment: .leading)
                DurationLabel(seconds: conversation.duration, size: isNewest ? 30 : 22)
                    .lineLimit(1).fixedSize()
            }
        }
    }

    private var title: some View {
        Text(conversation.title)
            .font(AppRecipe.Typo.gantari(isNewest ? 25 : 19, .semibold, relativeTo: isNewest ? .title2 : .headline))
            .foregroundStyle(P.ink)
            .fixedSize(horizontal: false, vertical: true)
            .keepsWordsWhole()
    }

    private var meta: String {
        var parts = [DayText.time(conversation.createdAt)]
        if showsDay { parts.insert(DayText.short(conversation.createdAt, now: AppClock.now), at: 0) }
        // Im Ordner steht sein Name schon oben.
        if !showsDay, let folder = conversation.folder { parts.append(folder.name) }
        return MetaText.joined(parts, typeSize: typeSize)
    }
}

/// Angaben in einer Zeile: Der Punkt steht nie am Zeilenende, bei sehr großer Schrift trennen Kommas.
enum MetaText {
    static func joined(_ parts: [String], typeSize: DynamicTypeSize) -> String {
        typeSize.isAccessibilitySize ? parts.joined(separator: ", ") : parts.joined(separator: " ·\u{00A0}")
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
