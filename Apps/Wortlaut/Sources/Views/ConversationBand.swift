import SwiftUI
import PhotoCore

/// Das Gesprächsband, Markenzeichen von Fonotinta: ein Gespräch als Hin und Her. Die anderen stehen über der Mittellinie,
/// „Ich“ darunter; so liest man es auch ohne Farben. Länge maßstäblich zur Dauer, Stücke maßstäblich zur Redezeit,
/// markierte Stellen als Fähnchen darüber. In der Abschrift wandert ein Zeiger mit.
struct ConversationBand: View {
    let band: Band
    /// Anteil der verfügbaren Breite (längstes Gespräch der Liste = 1).
    var scale: Double = 1
    /// Zeigerstelle in Sekunden; `nil` = kein Zeiger.
    var pointer: Double?
    /// Höhe einer Spur; über und unter der Mittellinie liegt je eine.
    var lane: CGFloat = 9

    static let flagHeight: CGFloat = 11
    private typealias P = AppRecipe.Palette

    /// Beide Spuren und die Mittellinie.
    private var height: CGFloat { lane * 2 + 2 }

    var body: some View {
        GeometryReader { geo in
            let width = min(geo.size.width, max(28, geo.size.width * scale))
            Canvas { context, size in
                draw(in: context, size: size)
            }
            .frame(width: width)
        }
        .frame(height: height + Self.flagHeight + (pointer == nil ? 0 : 4))
        .accessibilityHidden(true)
    }

    private func draw(in context: GraphicsContext, size: CGSize) {
        let top = Self.flagHeight
        let middle = top + height / 2
        context.fill(Path(CGRect(x: 0, y: middle - 0.75, width: size.width, height: 1.5)), with: .color(P.line))

        let fields = max(1, Int(size.width / 6))
        let step = size.width / CGFloat(fields)
        for run in band.runs(fields: fields) {
            let width = max(2, CGFloat(run.to - run.from) * step - 1.5)
            let rect = CGRect(x: CGFloat(run.from) * step, y: laneTop(run.voice, middle: middle), width: width, height: lane)
            context.fill(Path(roundedRect: rect, cornerRadius: min(2, width / 2)), with: .color(Self.color(run.voice)))
        }
        drawHoles(in: context, size: size, top: top)
        for mark in band.marks {
            let x = min(size.width - 9, max(0, size.width * CGFloat(mark / band.duration)))
            context.fill(Self.flag(x: x, foot: middle), with: .color(P.ink))
        }
        if let pointer {
            let x = min(size.width - 2, max(2, size.width * CGFloat(pointer / band.duration)))
            let bar = CGRect(x: x - 1.5, y: top - 3, width: 3, height: height + 7)
            context.fill(Path(roundedRect: bar.insetBy(dx: -2, dy: 0), cornerRadius: 1.5), with: .color(P.paper))
            context.fill(Path(roundedRect: bar, cornerRadius: 1.5), with: .color(P.ink))
        }
    }

    /// Über der Linie die anderen, darunter „Ich“, auf der Linie Stimmen ohne Namen.
    private func laneTop(_ voice: Band.Voice, middle: CGFloat) -> CGFloat {
        switch voice {
        case .first, .third: return middle - 1 - lane
        case .me: return middle + 1
        case .unknown: return middle - lane / 2
        }
    }

    /// Lücken: ein Schnitt, wo Ton fehlt; ein leerer Rahmen, wo es Ton, aber keinen Text gibt.
    private func drawHoles(in context: GraphicsContext, size: CGSize, top: CGFloat) {
        for hole in band.holes {
            let from = size.width * CGFloat(hole.start / band.duration)
            let to = size.width * CGFloat(min(hole.end, band.duration) / band.duration)
            if to - from < 4 {
                let x = min(size.width - 4, max(4, from))
                context.fill(Path(CGRect(x: x - 4, y: top - 1, width: 8, height: height + 2)), with: .color(P.paper))
                for edge in [x - 3, x + 2] {
                    context.fill(Path(CGRect(x: edge, y: top - 1, width: 1, height: height + 2)), with: .color(P.muted))
                }
            } else {
                let frame = CGRect(x: from + 0.5, y: top + 0.5, width: to - from - 2, height: height - 1)
                context.fill(Path(roundedRect: frame, cornerRadius: 2), with: .color(P.paper))
                context.stroke(Path(roundedRect: frame, cornerRadius: 2), with: .color(P.muted), style: StrokeStyle(lineWidth: 1, dash: [3, 2]))
            }
        }
    }

    /// Das Fähnchen: Mast bis `foot`, Wimpel nach rechts. Auch auf der Bezahlseite.
    static func flag(x: CGFloat, foot: CGFloat) -> Path {
        var flag = Path()
        flag.addRect(CGRect(x: x, y: 0, width: 1.5, height: foot))
        flag.move(to: CGPoint(x: x + 1.5, y: 0))
        flag.addLine(to: CGPoint(x: x + 9, y: 3.5))
        flag.addLine(to: CGPoint(x: x + 1.5, y: 7))
        flag.closeSubpath()
        return flag
    }

    /// Beispiel für Einstieg, leeren Start und die Bezahlseite ohne Preise.
    static let sample = Band(spans: [Band.Span(start: 0, end: 18, voice: .first), Band.Span(start: 19, end: 26, voice: .me),
                                     Band.Span(start: 27, end: 47, voice: .first), Band.Span(start: 49, end: 53, voice: .me),
                                     Band.Span(start: 54, end: 66, voice: .first), Band.Span(start: 68, end: 79, voice: .me),
                                     Band.Span(start: 80, end: 100, voice: .first)],
                             marks: [30], duration: 100)

    static func color(_ voice: Band.Voice) -> Color {
        switch voice {
        case .first: return P.brick
        case .me: return P.voice2
        case .third: return P.voiceThird
        case .unknown: return P.voice3
        }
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
    }

    private static var stored: [UUID: Entry] = [:]

    static func forget(_ id: UUID) { stored[id] = nil }
    static func forgetAll() { stored = [:] }

    static func band(for conversation: Conversation) -> Band { entry(for: conversation).band }

    /// Der erste Satz, den der Nutzer selbst markiert hat.
    static func quote(for conversation: Conversation) -> String? { entry(for: conversation).quote }

    private static func entry(for conversation: Conversation) -> Entry {
        if let hit = stored[conversation.id], hit.data == conversation.segmentsData, hit.gaps == conversation.gapsData, hit.duration == conversation.duration {
            return hit
        }
        let segments = conversation.segments
        let entry = Entry(data: conversation.segmentsData, gaps: conversation.gapsData, duration: conversation.duration,
                          band: Band.make(segments: segments, duration: conversation.duration, gaps: conversation.gaps),
                          quote: segments.first { $0.marked && $0.text.count >= 15 }?.text)
        stored[conversation.id] = entry
        return entry
    }
}

/// Zeile eines Gesprächs an einer linken Kante: Titel, Angaben, Gesprächsband. Das neueste ist größer und zeigt den Satz,
/// den der Nutzer darin zuerst markiert hat.
struct ConversationRow: View {
    let conversation: Conversation
    /// Dauer des längsten Gesprächs der Liste: Maßstab der Bänder.
    let longest: Double
    var isNewest = false
    /// Im Ordner fehlt die Überschrift mit dem Tag; dann steht er in der Zeile.
    var showsDay = false
    private typealias P = AppRecipe.Palette

    var body: some View {
        VStack(alignment: .leading, spacing: 3) {
            Text(conversation.title)
                .font(AppRecipe.Typo.gantari(isNewest ? 24 : 19, .semibold, relativeTo: isNewest ? .title2 : .headline))
                .foregroundStyle(P.ink)
                .fixedSize(horizontal: false, vertical: true)
                .keepsWordsWhole()
            Text(meta).font(.subheadline).monospacedDigit().foregroundStyle(P.muted)
                .fixedSize(horizontal: false, vertical: true)
            ConversationBand(band: BandCache.band(for: conversation), scale: conversation.duration / max(longest, 1))
                .padding(.top, 3)
            if isNewest, let quote = BandCache.quote(for: conversation) {
                Text(AppLanguageChoice.quoted(TranscriptSearch.opening(quote, limit: 110)))
                    .font(.body).foregroundStyle(P.ink)
                    .fixedSize(horizontal: false, vertical: true)
                    .padding(.top, 6)
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(.vertical, 10)
        .contentShape(Rectangle())
        .accessibilityElement(children: .combine)
        .accessibilityAddTraits(.isButton)
    }

    private var meta: String {
        var parts = [conversation.createdAt.formatted(Date.FormatStyle(date: .omitted, time: .shortened, locale: AppLanguageChoice.locale)),
                     T("folders.minutes", max(1, Int((conversation.duration / 60).rounded())))]
        if showsDay { parts.insert(DayText.short(conversation.createdAt, now: .now), at: 0) }
        // Im Ordner steht sein Name schon oben.
        if !showsDay, let folder = conversation.folder { parts.append(folder.name) }
        return parts.joined(separator: " · ")
    }
}

extension View {
    /// Zeilen einer Einstellungsliste auf dem Seitengrund, mit den Haarlinien des Systems und dem Rand der App.
    func flatRows() -> some View {
        listRowBackground(AppRecipe.Palette.paper)
            .listRowSeparatorTint(AppRecipe.Palette.line)
            .listRowInsets(EdgeInsets(top: 12, leading: AppRecipe.margin, bottom: 12, trailing: AppRecipe.margin))
    }

    /// Zeile ohne Trennlinie auf dem Seitengrund, überall mit demselben Rand von 20 pt.
    func plainRow(top: CGFloat = 0, bottom: CGFloat = 0) -> some View {
        listRowSeparator(.hidden)
            .listRowBackground(AppRecipe.Palette.paper)
            .listRowInsets(EdgeInsets(top: top, leading: AppRecipe.margin, bottom: bottom, trailing: AppRecipe.margin))
    }
}
