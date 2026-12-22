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

        let fields = max(1, Int(size.width / 4))
        let step = size.width / CGFloat(fields)
        for run in band.runs(fields: fields) {
            let rect = CGRect(x: CGFloat(run.from) * step, y: top, width: CGFloat(run.to - run.from) * step - 1.5, height: Self.height)
            context.fill(Path(roundedRect: rect, cornerRadius: min(3, rect.width / 2)), with: .color(Self.color(run.voice)))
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
    private static var stored: [UUID: (data: Data, duration: Double, me: String, band: Band)] = [:]

    static func band(for conversation: Conversation) -> Band {
        let me = T("speaker.me")
        if let hit = stored[conversation.id], hit.data == conversation.segmentsData, hit.duration == conversation.duration, hit.me == me {
            return hit.band
        }
        let band = Band.make(segments: conversation.segments, duration: conversation.duration, me: me)
        stored[conversation.id] = (conversation.segmentsData, conversation.duration, me, band)
        return band
    }
}

/// Zeile eines Gesprächs: links die Uhrzeit, rechts Titel, Dauer mit Ordner und das Gesprächsband.
struct ConversationRow: View {
    let conversation: Conversation
    /// Dauer des längsten Gesprächs der Liste: Maßstab der Bänder.
    let longest: Double
    private typealias P = AppRecipe.Palette

    var body: some View {
        HStack(alignment: .firstTextBaseline, spacing: 0) {
            Text(conversation.createdAt.formatted(Date.FormatStyle(date: .omitted, time: .shortened, locale: AppLanguageChoice.locale)))
                .font(.subheadline).monospacedDigit()
                .foregroundStyle(P.muted)
                .lineLimit(1)
                .minimumScaleFactor(0.7)
                .frame(width: 58, alignment: .leading)
            VStack(alignment: .leading, spacing: 3) {
                Text(conversation.title)
                    .font(AppRecipe.Typo.gantari(18, .semibold, relativeTo: .headline))
                    .foregroundStyle(P.ink).lineLimit(2)
                Text(meta).font(.subheadline).foregroundStyle(P.muted).lineLimit(1)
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
