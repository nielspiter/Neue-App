import SwiftUI
import PhotoCore

/// Lage der Röhre auf der neuen Bezahlseite: Bahnen übereinander, verbunden durch halbe Kreise.
struct PipeLayout: Equatable {
    /// Zwei oder drei Bahnen.
    let runs: Int
    /// Dicke der Röhre.
    let lane: CGFloat
    /// Luft zwischen zwei Bahnen.
    let gap: CGFloat

    /// Bis zu diesem Anteil der Breite reicht der graue, kostenlose Teil.
    static let freeShare: CGFloat = 0.64

    var height: CGFloat { CGFloat(runs) * lane + CGFloat(runs - 1) * gap }
    /// Halbmesser der Bögen in der Mitte der Röhre.
    var bend: CGFloat { (lane + gap) / 2 }

    /// Mitte einer Bahn.
    func middle(_ run: Int) -> CGFloat { lane / 2 + CGFloat(run) * (lane + gap) }
    /// Hier beginnt der rechte Bogen; die Röhre bleibt im Seitenrand.
    func right(_ width: CGFloat) -> CGFloat { width - AppRecipe.margin - lane / 2 - bend }
    func left() -> CGFloat { AppRecipe.margin + lane / 2 + bend }
    func freeEnd(_ width: CGFloat) -> CGFloat { min(width * Self.freeShare, right(width)) }
}

/// Die ganze Röhre ab `start`: nach rechts, im Bogen zurück und am Rand hinaus.
private struct PipeShape: Shape {
    let layout: PipeLayout
    let start: CGFloat

    func path(in rect: CGRect) -> Path {
        let right = layout.right(rect.width), left = layout.left(), r = layout.bend
        var path = Path()
        path.move(to: CGPoint(x: start, y: layout.middle(0)))
        path.addLine(to: CGPoint(x: right, y: layout.middle(0)))
        path.addArc(center: CGPoint(x: right, y: layout.middle(0) + r), radius: r, startAngle: .degrees(-90), endAngle: .degrees(90), clockwise: false)
        guard layout.runs > 2 else {
            path.addLine(to: CGPoint(x: -layout.lane, y: layout.middle(1)))
            return path
        }
        path.addLine(to: CGPoint(x: left, y: layout.middle(1)))
        path.addArc(center: CGPoint(x: left, y: layout.middle(1) + r), radius: r, startAngle: .degrees(-90), endAngle: .degrees(-270), clockwise: true)
        path.addLine(to: CGPoint(x: rect.width + layout.lane, y: layout.middle(2)))
        return path
    }
}

/// Das graue Stück am Anfang.
private struct FreeShape: Shape {
    let layout: PipeLayout

    func path(in rect: CGRect) -> Path {
        var path = Path()
        path.move(to: CGPoint(x: -layout.lane, y: layout.middle(0)))
        path.addLine(to: CGPoint(x: layout.freeEnd(rect.width), y: layout.middle(0)))
        return path
    }
}

/// Gratis gegen Plus als eine Röhre: Das kurze graue Stück sind die Gespräche je Woche ohne Abo, danach geht es in Kopiertinte ohne Ende weiter.
struct PlusPipe: View {
    let layout: PipeLayout
    @Environment(\.colorScheme) private var scheme
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    /// Die eine ruhige Bewegung der Seite: Der Teil mit Plus läuft einmal aus dem grauen Stück heraus.
    @State private var reach: CGFloat = 0

    private typealias P = AppRecipe.Palette
    private var isDark: Bool { scheme == .dark }
    private var isStill: Bool { reduceMotion || UserDefaults.standard.object(forKey: "shotStage") != nil }
    private var shown: CGFloat { isStill ? 1 : reach }
    private var freeText: String { T("plus.pipe.free", Allowance.freePerWeek) }

    /// Rand, Fläche und Glanz der Röhre.
    private struct Tone {
        let edge: Color
        let face: Color
        let shine: Color
        let shadow: Color
    }

    private var plus: Tone {
        isDark ? Tone(edge: Color(hex: 0x8F3D9C), face: Color(hex: 0xC266D0), shine: Color(hex: 0xF0BDF7), shadow: Color.black.opacity(0.6))
            : Tone(edge: Color(hex: 0x5E0B69), face: Color(hex: 0x8C1C9A), shine: Color(hex: 0xD88BE3), shadow: Color(hex: 0x4A0A55, opacity: 0.24))
    }

    private var free: Tone {
        isDark ? Tone(edge: Color(hex: 0x30343E), face: Color(hex: 0x4A505C), shine: Color(hex: 0x8A919F), shadow: Color.black.opacity(0.6))
            : Tone(edge: Color(hex: 0xA9B0BD), face: Color(hex: 0xC9CED8), shine: Color.white, shadow: Color(hex: 0x4A5468, opacity: 0.24))
    }

    var body: some View {
        GeometryReader { g in
            let width = g.size.width, end = layout.freeEnd(width)
            ZStack(alignment: .topLeading) {
                tube(PipeShape(layout: layout, start: end).trim(from: 0, to: shown), plus)
                tube(FreeShape(layout: layout), free)
                word(freeText, P.ink)
                    .frame(width: max(end - AppRecipe.margin + 4, 40), height: layout.lane, alignment: .leading)
                    .offset(x: AppRecipe.margin)
                word(T("plus.pipe.plus"), isDark ? Color(hex: 0x0B0B0F) : Color.white)
                    .frame(width: max(layout.right(width) - layout.left(), 40), height: layout.lane)
                    .offset(x: layout.left(), y: layout.middle(1) - layout.lane / 2)
                    .opacity(shown)
            }
            .frame(width: width, height: layout.height, alignment: .topLeading)
        }
        .frame(height: layout.height)
        .onAppear {
            guard !isStill else { return }
            withAnimation(.easeInOut(duration: 1.2).delay(0.25)) { reach = 1 }
        }
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(freeText + ". " + T("plus.pipe.plus") + ".")
    }

    private func word(_ text: String, _ color: Color) -> some View {
        Text(text).typo(16, .semibold, relativeTo: .callout).foregroundStyle(color)
            .lineLimit(1)
            .minimumScaleFactor(0.72)
    }

    /// Licht von oben links: Schatten, Rand, hellere Fläche und ein schmaler Glanz.
    private func tube(_ shape: some Shape, _ tone: Tone) -> some View {
        let w = layout.lane, unit = w / 46
        func line(_ share: CGFloat) -> StrokeStyle { StrokeStyle(lineWidth: w * share, lineCap: .round, lineJoin: .round) }
        return ZStack {
            shape.stroke(tone.shadow, style: line(0.9)).blur(radius: 11 * unit).offset(x: 8 * unit, y: 16 * unit)
            shape.stroke(tone.edge, style: line(1))
            shape.stroke(tone.face, style: line(0.62)).blur(radius: 3.5 * unit).offset(x: -0.03 * w, y: -0.09 * w)
            shape.stroke(tone.shine, style: line(0.09)).blur(radius: 2.2 * unit).offset(x: -0.12 * w, y: -0.27 * w).opacity(isDark ? 0.75 : 0.6)
        }
        .accessibilityHidden(true)
    }
}
