import SwiftUI
import PhotoCore

/// Der Gedanke der App: Aus einem Stück Ton läuft ein Faden zu genau dem Satz, der dort gesagt wurde. Oben der Streifen mit dem
/// Ring an der Stelle, darunter der Inhalt, links daran der Faden bis zu seiner letzten Zeile.
struct SoundThread<Content: View>: View {
    let band: Band
    /// Stelle des Rings in Sekunden; `nil` = nur der Streifen, der Inhalt steht ohne Faden darunter.
    let ring: Double?
    var lane: CGFloat = 14
    var showsFlags = true
    var separatesOthers = false
    /// So weit unter dem Streifen läuft der Faden nach links.
    var depth: CGFloat = 16
    /// Tipp auf den Streifen, als Zeit im Gespräch.
    var onTap: ((Double) -> Void)?
    @ViewBuilder let content: Content

    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            ThreadStrip(band: band, ring: ring, lane: lane, showsFlags: showsFlags, separatesOthers: separatesOthers, onTap: onTap)
            content
                .frame(maxWidth: .infinity, alignment: .leading)
                .padding(.leading, ring == nil ? 0 : ThreadPath.indent)
                .padding(.top, depth + 14)
        }
        .overlay {
            if let ring {
                ThreadCanvas(band: band, ring: ring, lane: lane, showsFlags: showsFlags, separatesOthers: separatesOthers, depth: depth)
            }
        }
    }
}

/// Der Streifen allein; ein Tipp meldet die Stelle.
struct ThreadStrip: View {
    let band: Band
    let ring: Double?
    var lane: CGFloat = 14
    var showsFlags = true
    var separatesOthers = false
    var onTap: ((Double) -> Void)?

    var body: some View {
        let strip = ConversationBand(band: band, ring: ring, lane: lane, showsFlags: showsFlags, separatesOthers: separatesOthers)
        if let onTap {
            GeometryReader { geo in
                strip
                    .contentShape(Rectangle())
                    .onTapGesture { place in
                        guard geo.size.width > 0 else { return }
                        onTap(BandLayout(band).time(at: Double(place.x / geo.size.width)))
                    }
            }
            .frame(height: ConversationBand.height(lane: lane, showsFlags: showsFlags, hasRing: ring != nil))
        } else {
            strip
        }
    }
}

/// Zeichnet Faden und Ring über Streifen und Inhalt. Fängt keine Berührungen ab.
struct ThreadCanvas: View {
    let band: Band
    let ring: Double
    var lane: CGFloat = 14
    var showsFlags = true
    var separatesOthers = false
    var depth: CGFloat = 16
    /// Der Inhalt darunter führt den Faden selbst weiter (Abschrift): Dann läuft er bis zur Unterkante.
    var runsOut = false

    var body: some View {
        Canvas { context, size in
            let top = ConversationBand.top(lane: lane, showsFlags: showsFlags, hasRing: true)
            let place = ConversationBand.place(of: ring, in: band, layout: BandLayout(band), width: size.width, lane: lane, middle: top + lane + 1)
            let color = ConversationBand.ringColor(band.voice(at: ring), separatesOthers: separatesOthers)
            let path = ThreadPath.path(from: place, turn: top + lane * 2 + 2 + depth, to: runsOut ? size.height + 2 : size.height - 4)
            context.stroke(path, with: .color(color), style: StrokeStyle(lineWidth: 3, lineCap: .round, lineJoin: .round))
            ConversationBand.drawRing(at: place, color: color, in: context)
        }
        .allowsHitTesting(false)
        .accessibilityHidden(true)
    }
}

/// Der Weg des Fadens, überall derselbe.
enum ThreadPath {
    /// Abstand des Textes zum linken Rand.
    static let indent: CGFloat = 22

    /// Vom Punkt senkrecht nach unten, bei `turn` im Bogen nach links bis zum Rand, dann senkrecht am Text entlang.
    static func path(from dot: CGPoint, turn: CGFloat, to bottom: CGFloat) -> Path {
        let left: CGFloat = 1.5
        var path = Path()
        path.move(to: dot)
        // Steht der Punkt schon am linken Rand, läuft der Faden fast gerade hinunter.
        let arc = min(14, max(0, (dot.x - left) / 2))
        path.addLine(to: CGPoint(x: dot.x, y: turn - arc))
        path.addQuadCurve(to: CGPoint(x: dot.x - arc, y: turn), control: CGPoint(x: dot.x, y: turn))
        path.addLine(to: CGPoint(x: left + arc, y: turn))
        path.addQuadCurve(to: CGPoint(x: left, y: turn + arc), control: CGPoint(x: left, y: turn))
        path.addLine(to: CGPoint(x: left, y: max(turn + arc, bottom)))
        return path
    }
}

/// Kopf eines Satzes am Faden: „Dr. Brandt  markiert“.
struct ThreadCaption: View {
    let name: String
    var detail: String?
    /// Noch niemand benannt.
    var isUnnamed = false
    private typealias P = AppRecipe.Palette

    var body: some View {
        ViewThatFits(in: .horizontal) {
            HStack(alignment: .firstTextBaseline, spacing: 7) { parts }
            VStack(alignment: .leading, spacing: 0) { parts }
        }
        .font(.footnote)
        .monospacedDigit()
    }

    @ViewBuilder private var parts: some View {
        Text(name).fontWeight(isUnnamed ? .regular : .semibold).foregroundStyle(isUnnamed ? P.muted : P.ink)
        if let detail { Text(detail).foregroundStyle(P.muted) }
    }
}

extension Text {
    /// Der große Satz am Faden (Gantari). Er wächst mit, bis noch zwei, drei Wörter in eine Zeile passen, und wird nie gekürzt.
    func threadSentence(_ size: CGFloat, spacing: CGFloat = 3) -> some View {
        font(AppRecipe.Typo.gantari(size, .regular, relativeTo: .title))
            .foregroundStyle(AppRecipe.Palette.ink)
            .lineSpacing(spacing)
            .multilineTextAlignment(.leading)
            .fixedSize(horizontal: false, vertical: true)
            // Größer passten lange Wörter („Eisentabletten“) nicht mehr in eine Zeile.
            .quietText()
    }
}
