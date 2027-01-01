import SwiftUI
import PhotoCore

/// Eine Sprechblase, deren Spitze genau auf eine Stelle darunter zeigt (neue Gestaltung).
struct BubbleShape: Shape {
    /// Endpunkt der Spitze; er darf unter der Fläche liegen.
    let tip: CGPoint
    var corner: CGFloat = 20
    /// Halbe Breite des Ansatzes.
    static let spread: CGFloat = 13

    /// Linke Kante des Ansatzes: möglichst mittig über der Spitze, aber nie in der runden Ecke.
    static func tailStart(tip: CGFloat, width: CGFloat, corner: CGFloat) -> CGFloat {
        let last: CGFloat = max(corner, width - corner - 2 * spread)
        return min(max(tip - spread, corner), last)
    }

    func path(in rect: CGRect) -> Path {
        let round: CGFloat = min(corner, rect.height / 2)
        let low: CGFloat = rect.maxY
        let from: CGFloat = rect.minX + Self.tailStart(tip: tip.x, width: rect.width, corner: round)
        let to: CGFloat = from + 2 * Self.spread
        let end = CGPoint(x: rect.minX + tip.x, y: rect.minY + tip.y)
        var path = Path()
        path.move(to: CGPoint(x: rect.minX + round, y: rect.minY))
        path.addArc(tangent1End: CGPoint(x: rect.maxX, y: rect.minY), tangent2End: CGPoint(x: rect.maxX, y: low), radius: round)
        path.addArc(tangent1End: CGPoint(x: rect.maxX, y: low), tangent2End: CGPoint(x: rect.minX, y: low), radius: round)
        path.addLine(to: CGPoint(x: to, y: low))
        if end.y > low + 1 {
            let bend: CGFloat = (end.y - low) * 0.45
            path.addCurve(to: end, control1: CGPoint(x: to - 6, y: low), control2: CGPoint(x: end.x + 2.5, y: end.y - bend))
            path.addCurve(to: CGPoint(x: from, y: low), control1: CGPoint(x: end.x - 2.5, y: end.y - bend), control2: CGPoint(x: from + 6, y: low))
        }
        path.addArc(tangent1End: CGPoint(x: rect.minX, y: low), tangent2End: CGPoint(x: rect.minX, y: rect.minY), radius: round)
        path.addArc(tangent1End: CGPoint(x: rect.minX, y: rect.minY), tangent2End: CGPoint(x: rect.maxX, y: rect.minY), radius: round)
        path.closeSubpath()
        return path
    }
}

/// Der gesprochene Satz in seiner Blase: klein, wer es wann gesagt hat, darunter der ganze Satz, nie gekürzt.
struct SpeechBubble: View {
    /// „Dr. Brandt, 02:06, markiert“; `nil`, wo dafür kein Platz ist.
    let caption: String?
    let text: String
    var size: CGFloat = 26
    var pad: CGFloat = 14
    var voice: Band.Voice = .first
    /// Startseite: eine ruhige Fläche ohne Verlauf, damit „Aufnehmen“ der stärkste Punkt der Seite bleibt.
    var isFlat = false
    /// Das Fähnchen der markierten Stelle, vor dem Namen.
    var hasFlag = false
    /// Endpunkt der Spitze aus Breite und Höhe der Blase.
    let tip: (CGSize) -> CGPoint

    /// Einzug des Textes in der Blase.
    static let inset: CGFloat = 18
    private typealias P = AppRecipe.Palette
    /// Kopiertinte als Fläche: in beiden Darstellungen dunkel genug für weiße Schrift (mindestens 6 : 1).
    private static let light = AppRecipe.dynamic(0x8C1C9A, 0x9A2BA8)
    static let deep = AppRecipe.dynamic(0x661072, 0x741A81)

    var body: some View {
        VStack(alignment: .leading, spacing: 2) {
            if let caption {
                HStack(alignment: .firstTextBaseline, spacing: 6) {
                    if hasFlag { Image(systemName: "flag.fill").font(.footnote).accessibilityHidden(true) }
                    Text(caption).font(.footnote.weight(.medium)).monospacedDigit()
                        .fixedSize(horizontal: false, vertical: true)
                        .quietText()
                }
            }
            FitText(text: text, size: size, weight: .medium, style: .title, inset: Self.inset * 2)
                .lineSpacing(size > 20 ? 2 : 0)
        }
        .multilineTextAlignment(.leading)
        .foregroundStyle(Color.white)
        .padding(.horizontal, Self.inset)
        .padding(.vertical, pad)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background {
            GeometryReader { geo in
                BubbleShape(tip: tip(geo.size)).fill(Self.fill(voice, isFlat: isFlat))
            }
        }
    }

    /// „Ich“ behält auch hier seine Farbe aus der Legende; alle anderen sprechen in Kopiertinte.
    static func fill(_ voice: Band.Voice, isFlat: Bool = false) -> LinearGradient {
        let colors: [Color] = voice == .me ? [P.fir, P.fir] : isFlat ? [light, light] : [light, deep]
        return LinearGradient(colors: colors, startPoint: .topLeading, endPoint: .bottomTrailing)
    }
}

/// Startseite: der wichtigste Satz des neuesten Gesprächs als Sprechblase, ihre Spitze an seiner Stelle im Streifen darunter.
struct BubbleOverBand: View {
    let band: Band
    /// Mitte des Absatzes, wie in `Highlight.time`.
    let time: Double
    let caption: String
    let text: String
    var isMarked = false
    var lane: CGFloat = ConversationBand.quietLane
    private static let gap: CGFloat = 6

    var body: some View {
        VStack(alignment: .leading, spacing: Self.gap) {
            SpeechBubble(caption: caption, text: text, size: Self.size(for: text), pad: 11, voice: band.voice(at: time) ?? .unknown,
                         isFlat: true, hasFlag: isMarked) { tip(in: $0) }
            ConversationBand(band: Self.withoutFlag(at: time, in: band), ring: time, lane: lane, showsTip: false)
        }
    }

    /// Lange Sätze stehen kleiner da, damit sie ganz zu lesen sind.
    static func size(for text: String) -> CGFloat {
        let count: Int = text.count
        return count <= 90 ? 23 : count <= 160 ? 20 : 18
    }

    /// Wo die Spitze steht, ist kein Platz für das Fähnchen derselben Stelle; dass sie markiert ist, sagt die Blase.
    static func withoutFlag(at time: Double, in band: Band) -> Band {
        let place: Double = band.middle(at: time)
        var result = band
        result.marks = band.marks.filter { abs(band.middle(at: $0) - place) > 0.01 }
        return result
    }

    private func tip(in size: CGSize) -> CGPoint {
        guard let marker = ConversationBand.marker(at: time, in: band, lane: lane, showsFlags: true, width: size.width) else { return .zero }
        return CGPoint(x: marker.dot.x, y: size.height + Self.gap + marker.rect.minY - 2)
    }
}

/// Bezahlseite: Aus dem gesprochenen Satz wird die Aufgabe. Die Spitze der Blase zeigt auf ihr Kästchen.
struct BubbleToTask: View {
    let caption: String?
    let quote: String
    let task: String
    /// Was die Aufgabe braucht: „mit Apple Intelligence, ab iOS 26“.
    let need: String?
    var quoteSize: CGFloat = 19
    var taskSize: CGFloat = 24
    var pad: CGFloat = 14
    var tail: CGFloat = 16
    /// Kleinste Bildschirme: die Aufgabe in einer Zeile.
    var isOneLine = false
    /// `false`: nur Kästchen und Aufgabe, wo für den Satz kein Platz ist.
    var showsQuote = true
    @Environment(\.dynamicTypeSize) private var typeSize
    @ScaledMetric(relativeTo: .title) private var hundred: CGFloat = 100
    private typealias P = AppRecipe.Palette

    /// Kleiner als das Kästchen in der App (28): Hier ist es ein Bild und nichts zum Antippen.
    static func side(_ typeSize: DynamicTypeSize) -> CGFloat { typeSize.isAccessibilitySize ? 30 : 22 }
    /// Zwischen Spitze und Kästchen.
    private static let air: CGFloat = 6
    private static let gap: CGFloat = 12
    private var side: CGFloat { Self.side(typeSize) }
    private var textInset: CGFloat { SpeechBubble.inset + side + Self.gap }

    var body: some View {
        let lift: CGFloat = halfCapital
        return VStack(alignment: .leading, spacing: 0) {
            if showsQuote {
                SpeechBubble(caption: caption, text: quote, size: quoteSize, pad: pad) { size in
                    CGPoint(x: SpeechBubble.inset + side / 2, y: size.height + tail)
                }
            }
            HStack(alignment: .firstTextBaseline, spacing: Self.gap) {
                box.alignmentGuide(.firstTextBaseline) { $0[VerticalAlignment.center] + lift }
                VStack(alignment: .leading, spacing: 2) {
                    title.foregroundStyle(P.ink).multilineTextAlignment(.leading)
                    if let need {
                        FitText(text: need, style: isOneLine ? .footnote : .subheadline, isStyleSize: true, inset: textInset).foregroundStyle(P.muted)
                    }
                }
            }
            .padding(.leading, showsQuote ? SpeechBubble.inset : 0)
            .padding(.top, showsQuote ? tail + Self.air : 0)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
    }

    @ViewBuilder private var title: some View {
        if isOneLine {
            Text(task).typo(taskSize, .semibold, relativeTo: .title).lineLimit(1).minimumScaleFactor(0.75)
        } else {
            FitText(text: task, size: taskSize, weight: .semibold, style: .title, inset: textInset)
        }
    }

    private var box: some View {
        RoundedRectangle(cornerRadius: side * 0.28, style: .continuous)
            .strokeBorder(P.brick, lineWidth: 2)
            .frame(width: side, height: side)
            .accessibilityHidden(true)
    }

    /// Halbe Höhe eines Großbuchstabens der ersten Zeile, rund 0,36 der Schriftgröße: So sitzt das Kästchen auf ihrer Mitte.
    private var halfCapital: CGFloat {
        guard typeSize.isAccessibilitySize else { return taskSize * 0.0036 * hundred }
        let line: CGFloat = TaskBox.lineHeight(of: task, size: taskSize, style: .title, isStyleSize: false, typeSize: typeSize, inset: textInset)
        return line * 0.3
    }
}
