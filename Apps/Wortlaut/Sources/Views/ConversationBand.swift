import SwiftUI
import PhotoCore

/// Das Gesprächsband, Markenzeichen von Fonotinta: Länge maßstäblich zur Dauer, Stücke maßstäblich zur Redezeit,
/// Pausen als feine Linie, markierte Stellen als Fähnchen darüber. In der Abschrift wandert ein Zeiger mit.
struct ConversationBand: View {
    let band: Band
    /// Anteil der verfügbaren Breite (längstes Gespräch der Liste = 1).
    var scale: Double = 1
    /// Zeigerstelle in Sekunden; `nil` = kein Zeiger.
    var pointer: Double?

    static let height: CGFloat = 10
    static let flagHeight: CGFloat = 11
    private typealias P = AppRecipe.Palette

    var body: some View {
        GeometryReader { geo in
            let width = min(geo.size.width, max(28, geo.size.width * scale))
            Canvas { context, size in
                draw(in: context, size: size)
            }
            .frame(width: width)
        }
        .frame(height: Self.height + Self.flagHeight + (pointer == nil ? 0 : 5))
        .accessibilityHidden(true)
    }

    private func draw(in context: GraphicsContext, size: CGSize) {
        let top = Self.flagHeight
        let middle = top + Self.height / 2
        context.fill(Path(CGRect(x: 0, y: middle - 1, width: size.width, height: 2)), with: .color(P.line))

        let fields = max(1, Int(size.width / 6))
        let step = size.width / CGFloat(fields)
        for run in band.runs(fields: fields) {
            let rect = CGRect(x: CGFloat(run.from) * step, y: top, width: CGFloat(run.to - run.from) * step - 1.5, height: Self.height)
            context.fill(Path(roundedRect: rect, cornerRadius: min(3, rect.width / 2)), with: .color(Self.color(run.voice)))
        }
        // Lücken: ein Schnitt, wo Ton fehlt; ein leerer Rahmen, wo es Ton, aber keinen Text gibt.
        for hole in band.holes {
            let from = size.width * CGFloat(hole.start / band.duration)
            let to = size.width * CGFloat(min(hole.end, band.duration) / band.duration)
            if to - from < 4 {
                let x = min(size.width - 4, max(4, from))
                context.fill(Path(CGRect(x: x - 4, y: top - 1, width: 8, height: Self.height + 2)), with: .color(P.paper))
                for edge in [x - 3, x + 2] {
                    context.fill(Path(CGRect(x: edge, y: top - 2, width: 1, height: Self.height + 4)), with: .color(P.muted))
                }
            } else {
                let frame = CGRect(x: from + 0.5, y: top + 0.5, width: to - from - 2, height: Self.height - 1)
                context.fill(Path(roundedRect: frame, cornerRadius: 3), with: .color(P.paper))
                context.stroke(Path(roundedRect: frame, cornerRadius: 3), with: .color(P.muted), style: StrokeStyle(lineWidth: 1, dash: [3, 2]))
            }
        }
        for mark in band.marks {
            let x = min(size.width - 8, max(0, size.width * CGFloat(mark / band.duration)))
            var flag = Path()
            flag.addRect(CGRect(x: x, y: 0, width: 1.5, height: top + 1))
            flag.move(to: CGPoint(x: x + 1.5, y: 0))
            flag.addLine(to: CGPoint(x: x + 8, y: 3))
            flag.addLine(to: CGPoint(x: x + 1.5, y: 6))
            flag.closeSubpath()
            context.fill(flag, with: .color(P.ink))
        }
        if let pointer {
            let x = min(size.width - 2, max(2, size.width * CGFloat(pointer / band.duration)))
            let bar = CGRect(x: x - 1.5, y: top - 5, width: 3, height: Self.height + 10)
            context.fill(Path(roundedRect: bar.insetBy(dx: -2, dy: -2), cornerRadius: 3.5), with: .color(P.paper))
            context.fill(Path(roundedRect: bar, cornerRadius: 1.5), with: .color(P.ink))
        }
    }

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
    private static var stored: [UUID: (data: Data, gaps: Data?, duration: Double, band: Band)] = [:]

    static func forget(_ id: UUID) { stored[id] = nil }
    static func forgetAll() { stored = [:] }

    static func band(for conversation: Conversation) -> Band {
        if let hit = stored[conversation.id], hit.data == conversation.segmentsData, hit.gaps == conversation.gapsData, hit.duration == conversation.duration {
            return hit.band
        }
        let band = Band.make(segments: conversation.segments, duration: conversation.duration, gaps: conversation.gaps)
        stored[conversation.id] = (conversation.segmentsData, conversation.gapsData, conversation.duration, band)
        return band
    }
}

/// Zeile eines Gesprächs: links die Uhrzeit, rechts Titel, Dauer mit Ordner und das Gesprächsband.
struct ConversationRow: View {
    let conversation: Conversation
    /// Dauer des längsten Gesprächs der Liste: Maßstab der Bänder.
    let longest: Double
    @Environment(\.dynamicTypeSize) private var typeSize
    private typealias P = AppRecipe.Palette

    var body: some View {
        // Bei sehr großer Schrift steht die Uhrzeit über dem Titel.
        let layout = typeSize.isAccessibilitySize ? AnyLayout(VStackLayout(alignment: .leading, spacing: 2)) : AnyLayout(HStackLayout(alignment: .firstTextBaseline, spacing: 0))
        layout {
            Text(conversation.createdAt.formatted(Date.FormatStyle(date: .omitted, time: .shortened, locale: AppLanguageChoice.locale)))
                .font(.subheadline).monospacedDigit()
                .foregroundStyle(P.muted)
                .lineLimit(1)
                .minimumScaleFactor(0.7)
                .frame(width: typeSize.isAccessibilitySize ? nil : 58, alignment: .leading)
            VStack(alignment: .leading, spacing: 3) {
                Text(conversation.title)
                    .font(AppRecipe.Typo.gantari(18, .semibold, relativeTo: .headline))
                    .foregroundStyle(P.ink).lineLimit(typeSize.isAccessibilitySize ? 4 : 2)
                Text(meta).font(.subheadline).foregroundStyle(P.muted).lineLimit(typeSize.isAccessibilitySize ? nil : 1)
                ConversationBand(band: BandCache.band(for: conversation), scale: conversation.duration / max(longest, 1))
            }
            .frame(maxWidth: .infinity, alignment: .leading)
        }
        .padding(.vertical, 9)
        .contentShape(Rectangle())
        .accessibilityElement(children: .combine)
        .accessibilityAddTraits(.isButton)
    }

    private var meta: String {
        var parts = [T("folders.minutes", max(1, Int((conversation.duration / 60).rounded())))]
        if let folder = conversation.folder { parts.append(folder.name) }
        return parts.joined(separator: " · ")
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
