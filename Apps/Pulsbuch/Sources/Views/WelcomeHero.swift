import SwiftUI
import PhotoCore

/// Begrüßung: ein Messgerät, dessen zwei Zahlen zum Strich werden. Darunter in zwei Sätzen, was die App tut und was nicht.
struct WelcomeHero: View {
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @State private var progress: CGFloat = 0

    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            DeviceDrawing(progress: progress)
                .frame(height: DeviceDrawing.size.height)
                // Bis an den Bildschirmrand: Dort kommt der Schlauch ins Bild.
                .padding(.horizontal, -Praxis.gutter)
                // Unten bleibt Platz, damit der Schatten des Geräts ganz ausläuft.
                .padding(.bottom, 8)
                .accessibilityHidden(true)
            Text(T("q.welcome.title")).font(Praxis.title(36)).kerning(-0.8).foregroundStyle(Praxis.ink)
                .accessibilityAddTraits(.isHeader)
            Text(T("q.welcome.sub")).font(Praxis.text(17)).foregroundStyle(Praxis.ink)
            Text(T("disclaimer.short") + " " + T("q.welcome.foot")).font(Praxis.text(15, relativeTo: .footnote)).foregroundStyle(Praxis.mute)
        }
        .fixedSize(horizontal: false, vertical: true)
        .frame(maxWidth: .infinity, alignment: .leading)
        // Der Kern hält über dem Bild Platz für einen Titel frei; hier steht er unter dem Bild.
        .padding(.top, -64)
        .padding(.bottom, -16)
        .onAppear {
            guard !reduceMotion else { progress = 1; return }
            withAnimation(.easeOut(duration: 0.9).delay(0.35)) { progress = 1 }
        }
    }
}

/// Flach gezeichnetes Blutdruck-Messgerät mit 132 zu 84, daneben derselbe Wert als Strich.
private struct DeviceDrawing: View, Animatable {
    /// 0 bis 1: erst laufen die Linien vom Gerät zum Strich, dann wächst er.
    var progress: CGFloat

    var animatableData: CGFloat {
        get { progress }
        set { progress = newValue }
    }

    static let size = CGSize(width: 393, height: 380)
    private let casing = CGRect(x: 26, y: 12, width: 214, height: 322)
    /// Höhe der oberen und der unteren Kante der Ziffern, zugleich die Enden des Strichs.
    private let upper: CGFloat = 56
    private let lower: CGFloat = 228

    var body: some View {
        Canvas { context, _ in
            drawDevice(in: context)
            drawNumber([1, 3, 2], top: upper, in: context)
            drawNumber([8, 4], top: lower - 72, in: context)
            drawStroke(in: context)
        }
    }

    private func drawDevice(in context: GraphicsContext) {
        var hose = Path()
        hose.move(to: CGPoint(x: -8, y: 318))
        hose.addCurve(to: CGPoint(x: 34, y: 262), control1: CGPoint(x: 10, y: 318), control2: CGPoint(x: 14, y: 262))
        context.stroke(hose, with: .color(Praxis.dusk), style: StrokeStyle(lineWidth: 10, lineCap: .round))
        context.fill(Path(roundedRect: CGRect(x: 17, y: 252, width: 20, height: 20), cornerRadius: 5), with: .color(Praxis.data))

        let shell = Path(roundedRect: casing, cornerRadius: 40)
        var shaded = context
        shaded.addFilter(.shadow(color: Color.black.opacity(0.10), radius: 14, x: 0, y: 8))
        shaded.fill(shell, with: .color(Praxis.card))
        context.stroke(shell, with: .color(Praxis.tick), lineWidth: 1)
        let screen = CGRect(x: casing.minX + 18, y: casing.minY + 18, width: casing.width - 36, height: 224)
        context.fill(Path(roundedRect: screen, cornerRadius: 22), with: .color(Praxis.screen))
        label("SYS", at: CGPoint(x: casing.minX + 32, y: upper), in: context)
        label("DIA", at: CGPoint(x: casing.minX + 32, y: lower - 72), in: context)

        let center = CGPoint(x: casing.midX, y: casing.maxY - 40)
        context.fill(Path(ellipseIn: CGRect(x: center.x - 22, y: center.y - 22, width: 44, height: 44)), with: .color(Praxis.data))
        var power = Path()
        power.addArc(center: CGPoint(x: center.x, y: center.y + 1), radius: 8.5, startAngle: .degrees(-50), endAngle: .degrees(230), clockwise: false)
        power.move(to: CGPoint(x: center.x, y: center.y - 11))
        power.addLine(to: CGPoint(x: center.x, y: center.y - 1))
        context.stroke(power, with: .color(Praxis.paper), style: StrokeStyle(lineWidth: 2.2, lineCap: .round))
    }

    private func label(_ text: String, at point: CGPoint, in context: GraphicsContext) {
        context.draw(Text(verbatim: text).font(.system(size: 13, weight: .semibold)).foregroundColor(Praxis.mute), at: point, anchor: .topLeading)
    }

    private func drawStroke(in context: GraphicsContext) {
        let x: CGFloat = 288
        let reach = min(progress / 0.4, 1)
        let grown = min(max((progress - 0.4) / 0.6, 0), 1)
        let start = casing.maxX + 9
        for y in [upper + 1, lower - 1] {
            var line = Path()
            line.move(to: CGPoint(x: start, y: y))
            line.addLine(to: CGPoint(x: start + (x - 9 - start) * reach, y: y))
            context.stroke(line, with: .color(Praxis.rest), style: StrokeStyle(lineWidth: 1.6, lineCap: .round))
        }
        guard grown > 0 else { return }
        let bar = CGRect(x: x, y: upper, width: 24, height: max((lower - upper) * grown, 24))
        context.fill(Path(roundedRect: bar, cornerRadius: 12), with: .color(Praxis.data))
        name(T("value.top"), at: CGPoint(x: x + 34, y: upper), anchor: .topLeading, in: context)
        name(T("value.bottom"), at: CGPoint(x: x + 34, y: lower), anchor: .bottomLeading, in: context)
    }

    private func name(_ text: String, at point: CGPoint, anchor: UnitPoint, in context: GraphicsContext) {
        // Rechts bleiben etwa 60 Punkte; längere Wörter werden kleiner.
        let size = min(17, 17 * 64 / max(Praxis.width(text, 17), 1))
        context.draw(Text(verbatim: text).font(.system(size: size)).foregroundColor(Praxis.ink), at: point, anchor: anchor)
    }

    // MARK: Ziffern der Anzeige

    /// Sieben Balken: oben, rechts oben, rechts unten, unten, links unten, links oben, Mitte.
    private static let segments: [Int: String] = [1: "bc", 2: "abged", 3: "abgcd", 4: "fgbc", 8: "abcdefg"]

    private func drawNumber(_ digits: [Int], top: CGFloat, in context: GraphicsContext) {
        let width: CGFloat = 34
        let right = casing.maxX - 36
        for (index, digit) in digits.reversed().enumerated() {
            let x = right - CGFloat(index + 1) * width - CGFloat(index) * width * 0.3
            for segment in Self.segments[digit] ?? "" {
                context.fill(Self.shape(segment, in: CGRect(x: x, y: top, width: width, height: 72)), with: .color(Praxis.ink))
            }
        }
    }

    /// Ein Balken: Sechseck mit spitzen Enden, dazwischen ein schmaler Spalt.
    private static func shape(_ segment: Character, in rect: CGRect) -> Path {
        let thick: CGFloat = 7.6
        let half = thick / 2
        let space: CGFloat = 1.1
        let isFlat = segment == "a" || segment == "g" || segment == "d"
        let left = rect.minX + half
        let right = rect.maxX - half
        let top = rect.minY + half
        let middle = rect.midY
        let bottom = rect.maxY - half
        var from = CGPoint(x: left, y: top)
        var to = CGPoint(x: right, y: top)
        switch segment {
        case "g": from.y = middle; to.y = middle
        case "d": from.y = bottom; to.y = bottom
        case "b": from = CGPoint(x: right, y: top); to = CGPoint(x: right, y: middle)
        case "c": from = CGPoint(x: right, y: middle); to = CGPoint(x: right, y: bottom)
        case "f": to = CGPoint(x: left, y: middle)
        case "e": from = CGPoint(x: left, y: middle); to = CGPoint(x: left, y: bottom)
        default: break
        }
        var path = Path()
        if isFlat {
            from.x += space
            to.x -= space
            path.addLines([from, CGPoint(x: from.x + half, y: from.y - half), CGPoint(x: to.x - half, y: to.y - half), to,
                           CGPoint(x: to.x - half, y: to.y + half), CGPoint(x: from.x + half, y: from.y + half)])
        } else {
            from.y += space
            to.y -= space
            path.addLines([from, CGPoint(x: from.x + half, y: from.y + half), CGPoint(x: to.x + half, y: to.y - half), to,
                           CGPoint(x: to.x - half, y: to.y - half), CGPoint(x: from.x - half, y: from.y + half)])
        }
        path.closeSubpath()
        return path
    }
}
