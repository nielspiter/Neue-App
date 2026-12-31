import SwiftUI
import PhotoCore

// Neue Gestaltung des Pults (`LookVariant.bold`) für den Zustand: noch kein Stück. Alles andere steht in `PultSaeulen.swift`.

/// Leeres Pult: in drei Bildern, was aus dem eigenen Blatt wird.
struct PultWeg: View {
    @Environment(\.dynamicTypeSize) private var typeSize
    private var large: Bool { typeSize.isAccessibilitySize }

    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            row(1, T("pult.empty.text")) { ScanSketch() }
            Hairline()
            row(2, T("pult.empty.plan")) { PlanSketch() }
            Hairline()
            row(3, T("pult.empty.tempo")) {
                LadderStaff(ladder: TempoLadder(start: 60, target: 84), state: SectionState(status: .shaky, currentBpm: 68),
                            noteHeight: Stil.isSmall ? 34 : 46, thickness: 3.5, showsLabels: false)
            }
        }
    }

    private func row<Picture: View>(_ number: Int, _ text: String, @ViewBuilder picture: () -> Picture) -> some View {
        HStack(alignment: .center, spacing: 18) {
            if !large { picture().frame(width: Stil.isSmall ? 100 : 132, height: Stil.isSmall ? 75 : 99).accessibilityHidden(true) }
            VStack(alignment: .leading, spacing: 0) {
                Text(verbatim: "\(number)").stil(.body, .medium, Stil.accent)
                Text(text).stil()
            }
            Spacer(minLength: 0)
        }
        .padding(.vertical, Stil.isSmall || large ? 10 : 18)
        .accessibilityElement(children: .ignore)
        .accessibilityLabel("\(number). \(text)")
    }
}

/// Fünf Notenlinien mit Taktstrichen, `top` als Anteil der Höhe des Bildes.
private func staffPath(_ size: CGSize, left: CGFloat, right: CGFloat, top: CGFloat) -> Path {
    let pitch: CGFloat = size.height * 0.046
    let y: CGFloat = size.height * top, x: CGFloat = size.width * left, width: CGFloat = size.width * (right - left)
    var path = Path()
    for line in 0..<5 {
        let at: CGFloat = y + CGFloat(line) * pitch
        path.move(to: CGPoint(x: x, y: at))
        path.addLine(to: CGPoint(x: x + width, y: at))
    }
    for bar in 0...4 {
        let at: CGFloat = x + width * CGFloat(bar) / 4
        path.move(to: CGPoint(x: at, y: y))
        path.addLine(to: CGPoint(x: at, y: y + 4 * pitch))
    }
    return path
}

/// Ein Blatt im Sucher der Kamera.
private struct ScanSketch: View {
    var body: some View {
        Canvas { ctx, size in
            let rows: [CGFloat] = [0.17, 0.41, 0.65]
            for top in rows {
                ctx.stroke(staffPath(size, left: 0.18, right: 0.82, top: top), with: .color(Stil.muted), lineWidth: 1)
            }
            let box = CGRect(origin: .zero, size: size).insetBy(dx: 3, dy: 3), arm: CGFloat = size.height * 0.2
            var path = Path()
            let corners: [(CGFloat, CGFloat, CGFloat, CGFloat)] = [(box.minX, box.minY, arm, arm), (box.maxX, box.minY, -arm, arm),
                                                                  (box.minX, box.maxY, arm, -arm), (box.maxX, box.maxY, -arm, -arm)]
            for (x, y, dx, dy) in corners {
                path.move(to: CGPoint(x: x + dx, y: y))
                path.addLine(to: CGPoint(x: x, y: y))
                path.addLine(to: CGPoint(x: x, y: y + dy))
            }
            ctx.stroke(path, with: .color(Stil.accent), style: StrokeStyle(lineWidth: 3, lineCap: .round, lineJoin: .round))
        }
    }
}

/// Dasselbe Blatt, in zwei Abschnitte geteilt; Klammern wie auf dem Pult, der zweite ist dran.
private struct PlanSketch: View {
    var body: some View {
        Canvas { ctx, size in
            let parts: [[CGFloat]] = [[0.05, 0.27], [0.56, 0.78]]
            for (part, tops) in parts.enumerated() {
                for top in tops {
                    ctx.stroke(staffPath(size, left: 0.16, right: 0.98, top: top), with: .color(part == 0 ? Stil.muted : Stil.ink), lineWidth: 1)
                }
                let from: CGFloat = size.height * tops[0], to: CGFloat = size.height * (tops[1] + 0.184)
                var path = Path()
                path.move(to: CGPoint(x: size.width * 0.09, y: from))
                path.addLine(to: CGPoint(x: size.width * 0.03, y: from))
                path.addLine(to: CGPoint(x: size.width * 0.03, y: to))
                path.addLine(to: CGPoint(x: size.width * 0.09, y: to))
                ctx.stroke(path, with: .color(part == 0 ? Stil.ink : Stil.accent), style: StrokeStyle(lineWidth: 4, lineCap: .round, lineJoin: .round))
            }
        }
    }
}
