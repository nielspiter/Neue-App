import SwiftUI
import PhotoCore

/// Der Gedanke der App: Aus einem Stück Ton läuft ein Faden zu genau dem Satz, der dort gesagt wurde. Oben der Streifen mit dem
/// Punkt an der Stelle, darunter der Inhalt, links daran der Faden bis zu seiner letzten Zeile.
struct SoundThread<Content: View>: View {
    let band: Band
    /// Stelle des Punkts in Sekunden; `nil` = nur der Streifen, der Inhalt steht ohne Faden darunter.
    let ring: Double?
    var lane: CGFloat = 14
    var showsFlags = true
    /// So weit unter dem Streifen läuft der Faden nach links.
    var depth: CGFloat = 16
    /// Dicke des Fadens.
    var weight: CGFloat = 3
    @ViewBuilder let content: Content

    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            ConversationBand(band: band, ring: ring, lane: lane, showsFlags: showsFlags)
            content
                .frame(maxWidth: .infinity, alignment: .leading)
                .padding(.leading, ring == nil ? 0 : ThreadPath.indent)
                .padding(.top, depth + 14)
        }
        .overlayPreferenceValue(ThreadEnd.self) { box in
            if let ring {
                GeometryReader { geo in
                    ThreadCanvas(band: band, ring: ring, lane: lane, showsFlags: showsFlags, depth: depth, box: box.map { geo[$0] }, weight: weight)
                }
                .allowsHitTesting(false)
            }
        }
    }
}

/// Ein Kästchen meldet hier die Mitte seiner linken Kante: Dort endet der Faden.
struct ThreadEnd: PreferenceKey {
    static var defaultValue: Anchor<CGPoint>? { nil }
    static func reduce(value: inout Anchor<CGPoint>?, nextValue: () -> Anchor<CGPoint>?) { value = value ?? nextValue() }
}

/// Zeichnet den Faden vom hervorgehobenen Stück des Streifens über den Inhalt. Fängt keine Berührungen ab.
struct ThreadCanvas: View {
    let band: Band
    let ring: Double
    var lane: CGFloat = 14
    var showsFlags = true
    var depth: CGFloat = 16
    /// Der Inhalt darunter führt den Faden selbst weiter (Abschrift): Dann läuft er bis zur Unterkante.
    var runsOut = false
    /// Der Faden endet in diesem Kästchen (Mitte seiner linken Kante) statt an der letzten Zeile.
    var box: CGPoint?
    /// So weit rechts beginnt der Streifen, wenn links davon Namen stehen.
    var inset: CGFloat = 0
    var weight: CGFloat = 3

    var body: some View {
        Canvas { context, size in
            let rows = BandRows(band, lane: lane)
            let top = ConversationBand.top(rows, showsFlags: showsFlags, hasRing: true)
            guard let marker = ConversationBand.marker(at: ring, in: band, lane: lane, showsFlags: showsFlags, width: size.width - inset) else { return }
            let color = ConversationBand.ringColor(marker.voice)
            // Er beginnt an der Unterkante: Der Punkt darüber bleibt frei.
            // In ein Stück, das zu schmal für den Punkt ist, läuft er ganz hinein: Sonst stünde seine Kante unten über.
            let start = CGPoint(x: inset + marker.dot.x, y: marker.radius > 0 ? marker.rect.maxY - 1 : min(marker.rect.minY + 1.5, marker.rect.maxY - 1))
            let path = ThreadPath.path(from: start, turn: top + rows.height + depth, to: runsOut ? size.height + 2 : size.height - 4, box: box)
            context.stroke(path, with: .color(color), style: StrokeStyle(lineWidth: weight, lineCap: .round, lineJoin: .round))
        }
        .allowsHitTesting(false)
        .accessibilityHidden(true)
    }
}

/// Das Ende des Fadens in der Zusammenfassung: am Text hinab und, bei einer Aufgabe, in ihr Kästchen. Den Anfang zeichnet der feste Kopf.
struct ThreadTail: View {
    let color: Color
    /// Schließt oben an den Faden im Kopf an.
    let isAttached: Bool
    /// Mitte der linken Kante des Kästchens; `nil` = bis zur letzten Zeile.
    let box: CGPoint?

    var body: some View {
        Canvas { context, size in
            context.stroke(ThreadPath.tail(from: isAttached ? -2 : 18, to: size.height - 4, box: box), with: .color(color),
                           style: StrokeStyle(lineWidth: 3, lineCap: .round, lineJoin: .round))
        }
        .accessibilityHidden(true)
    }
}

/// Der Weg des Fadens, überall derselbe.
enum ThreadPath {
    /// Abstand des Textes zum linken Rand.
    static let indent: CGFloat = 22
    /// Mitte der Linie am linken Rand.
    private static let left: CGFloat = 1.5

    /// Wo der Faden unter einem Absatz beginnt: in dessen Mitte. Liegt sie fast schon am linken Rand, läuft er gleich dort gerade hinab;
    /// ein Schwung über wenige Punkte sähe aus wie ein Knick.
    static func start(_ middle: CGFloat) -> CGFloat { middle - left < 9 ? left : middle }

    /// Vom Punkt senkrecht nach unten, bei `turn` im Bogen nach links bis zum Rand, dann senkrecht am Text entlang.
    /// Mit `box` biegt er am Ende nach rechts in die Mitte des Kästchens.
    static func path(from dot: CGPoint, turn: CGFloat, to bottom: CGFloat, box: CGPoint? = nil) -> Path {
        var path = Path()
        path.move(to: dot)
        let arc: CGFloat = 14
        // Steht der Punkt schon fast am linken Rand, ist für zwei Bögen kein Platz: Der Faden schwingt weich hinüber.
        if dot.x - left < 2 * arc {
            path.addLine(to: CGPoint(x: dot.x, y: max(dot.y, turn - arc)))
            path.addCurve(to: CGPoint(x: left, y: turn + arc), control1: CGPoint(x: dot.x, y: turn), control2: CGPoint(x: left, y: turn))
            finish(&path, from: turn + arc, to: bottom, box: box)
            return path
        }
        // Nie nach oben: Bei einem hohen Stück in der untersten von drei Reihen liefe er sonst in den Punkt zurück.
        path.addLine(to: CGPoint(x: dot.x, y: max(dot.y, turn - arc)))
        path.addQuadCurve(to: CGPoint(x: dot.x - arc, y: turn), control: CGPoint(x: dot.x, y: turn))
        path.addLine(to: CGPoint(x: left + arc, y: turn))
        path.addQuadCurve(to: CGPoint(x: left, y: turn + arc), control: CGPoint(x: left, y: turn))
        finish(&path, from: turn + arc, to: bottom, box: box)
        return path
    }

    /// Nur das Stück am Text entlang, ab `top`.
    static func tail(from top: CGFloat, to bottom: CGFloat, box: CGPoint? = nil) -> Path {
        var path = Path()
        path.move(to: CGPoint(x: left, y: top))
        finish(&path, from: top, to: bottom, box: box)
        return path
    }

    private static func finish(_ path: inout Path, from top: CGFloat, to bottom: CGFloat, box: CGPoint?) {
        guard let box else {
            path.addLine(to: CGPoint(x: left, y: max(top, bottom)))
            return
        }
        let bend = min(12, max(0, box.y - top), max(0, box.x - left))
        path.addLine(to: CGPoint(x: left, y: box.y - bend))
        path.addQuadCurve(to: CGPoint(x: left + bend, y: box.y), control: CGPoint(x: left, y: box.y))
        path.addLine(to: CGPoint(x: box.x, y: box.y))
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

/// Der große Satz am Faden. Er wächst bis zur größten Stufe mit.
struct ThreadSentence: View {
    let text: String
    let size: CGFloat
    var spacing: CGFloat = 3
    var style: Font.TextStyle = .title
    /// Einzug zusätzlich zu dem des Fadens.
    var inset: CGFloat = 0
    var weight: Font.Weight = .regular

    var body: some View {
        FitText(text: text, size: size, weight: weight, style: style, inset: ThreadPath.indent + inset)
            .foregroundStyle(AppRecipe.Palette.ink)
            .lineSpacing(spacing)
            .multilineTextAlignment(.leading)
    }
}

/// Aufgabe mit Kästchen, in dem der Faden endet. Das Kästchen sitzt in jeder Schriftgröße links neben dem Satz, auf der Mitte
/// seiner ersten Zeile.
struct TaskAtThread<Box: View, Detail: View>: View {
    let text: String
    let size: CGFloat
    var weight: Font.Weight = .regular
    @ViewBuilder let box: Box
    @ViewBuilder let detail: Detail
    @Environment(\.dynamicTypeSize) private var typeSize
    @ScaledMetric(relativeTo: .title) private var hundred: CGFloat = 100

    var body: some View {
        HStack(alignment: .top, spacing: TaskBox.gap) {
            box.anchorPreference(key: ThreadEnd.self, value: .leading) { $0 }
                .padding(.top, max(0, (firstLine - TaskBox.side(typeSize)) / 2))
            words
        }
    }

    /// Einzug des Satzes neben dem Kästchen.
    private var inset: CGFloat { TaskBox.side(typeSize) + TaskBox.gap }

    /// Höhe der ersten Zeile, rund 1,25 der Schriftgröße. Bei sehr großer Schrift macht `FitText` den Satz oft kleiner als gewünscht.
    private var firstLine: CGFloat {
        guard typeSize.isAccessibilitySize else { return size * 0.0125 * hundred }
        return TaskBox.lineHeight(of: text, size: size, style: .title, isStyleSize: false, typeSize: typeSize, inset: ThreadPath.indent + inset)
    }

    private var words: some View {
        VStack(alignment: .leading, spacing: 3) {
            ThreadSentence(text: text, size: size, inset: inset, weight: weight)
            detail
        }
        .frame(maxWidth: .infinity, alignment: .leading)
    }
}

/// Das Kästchen einer Aufgabe.
struct TaskBox: View {
    var isDone = false
    /// Abstand zum Satz daneben.
    static let gap: CGFloat = 14
    static func side(_ typeSize: DynamicTypeSize) -> CGFloat { typeSize.isAccessibilitySize ? 36 : 28 }

    /// Zeilenhöhe eines Satzes, wie `FitText` ihn bei sehr großer Schrift setzt.
    @MainActor
    static func lineHeight(of text: String, size: CGFloat = 17, style: Font.TextStyle, isStyleSize: Bool, typeSize: DynamicTypeSize, inset: CGFloat) -> CGFloat {
        let width: CGFloat = UIScreen.main.bounds.width - AppRecipe.margin * 2 - inset
        let fitted: CGFloat = WordFit.size(of: text, size: size, weight: .regular, style: style, isStyleSize: isStyleSize, typeSize: typeSize, width: width)
        return fitted * 1.2
    }
    @Environment(\.dynamicTypeSize) private var typeSize
    private typealias P = AppRecipe.Palette

    var body: some View {
        let side: CGFloat = Self.side(typeSize)
        let shape = RoundedRectangle(cornerRadius: side * 0.28, style: .continuous)
        ZStack {
            shape.fill(isDone ? P.ink : P.card)
            if isDone {
                Image(systemName: "checkmark").font(.system(size: side * 0.54, weight: .bold)).foregroundStyle(P.paper)
            } else {
                shape.strokeBorder(P.ink, lineWidth: 1.8)
            }
        }
        .frame(width: side, height: side)
    }
}
