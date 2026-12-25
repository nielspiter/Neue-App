import SwiftUI

/// Die richtige Messhaltung als ruhige Zeichnung: sitzend, Rücken angelehnt, beide Füße flach, der Arm liegt auf dem Tisch, die Manschette
/// sitzt auf Herzhöhe. Dieselben Farben und runden Striche wie überall, das Messgerät zeigt den Strich der App. In Worten steht die Haltung
/// unter „So messen Sie richtig“, darum bleibt das Bild für VoiceOver still.
struct PostureFigure: View {
    /// Maße, in denen gezeichnet ist.
    static let size = CGSize(width: 340, height: 262)
    let width: CGFloat

    var body: some View {
        let scale = width / Self.size.width
        Canvas { context, _ in
            var field = context
            field.scaleBy(x: scale, y: scale)
            drawPerson(in: field)
            drawArm(in: field)
        }
        .frame(width: width, height: Self.size.height * scale)
        .accessibilityHidden(true)
    }

    private func drawPerson(in field: GraphicsContext) {
        // Boden, Stuhl, Tisch
        line([point(36, 252), point(312, 252)], 2, Praxis.rest, in: field)
        line([point(82, 86), point(82, 247)], 7, Praxis.faint, in: field)
        line([point(82, 196), point(166, 196)], 7, Praxis.faint, in: field)
        line([point(160, 198), point(160, 247)], 7, Praxis.faint, in: field)
        line([point(292, 148), point(292, 247)], 7, Praxis.faint, in: field)
        // Beine, beide Füße flach auf dem Boden
        line([point(140, 178), point(200, 178), point(208, 236)], 22, Praxis.rest, in: field)
        field.fill(Self.backShoe, with: .color(Praxis.rest))
        line([point(114, 177), point(192, 177), point(195, 236)], 27, Praxis.paper, in: field)
        line([point(114, 179), point(188, 179), point(192, 234)], 25, Praxis.data, in: field)
        field.fill(Self.frontShoe, with: .color(Praxis.data))
        line([point(179, 233), point(205, 233)], 2.5, Praxis.paper, cap: .butt, in: field)
        // Kopf und Rumpf, der Rücken liegt an der Lehne
        line([point(117, 58), point(115, 88)], 17, Praxis.faint, cap: .butt, in: field)
        field.fill(Self.face, with: .color(Praxis.faint))
        field.fill(Self.hair, with: .color(Praxis.data))
        field.fill(Self.shirt, with: .color(Praxis.dusk))
    }

    private func drawArm(in field: GraphicsContext) {
        // Tischplatte, darauf der abgelegte Arm
        box(CGRect(x: 152, y: 141, width: 164, height: 7), corner: 3.5, Praxis.rest, in: field)
        line([point(116, 104), point(160, 130), point(190, 130)], 22, Praxis.paper, in: field)
        line([point(116, 104), point(161, 130), point(190, 130)], 17, Praxis.faint, in: field)
        field.fill(Self.hand, with: .color(Praxis.faint))
        line([point(116, 104), point(128, 111.2)], 26, Praxis.paper, in: field)
        line([point(116, 104), point(128, 111.2)], 21, Praxis.dusk, in: field)
        // Manschette am Oberarm, auf Herzhöhe
        line([point(132.3, 113.7), point(153.2, 126.3)], 30, Praxis.paper, cap: .butt, in: field)
        line([point(134.5, 115), point(151, 125)], 25, Praxis.data, cap: .butt, in: field)
        // Schlauch und Messgerät
        field.stroke(Self.tube, with: .color(Praxis.data), style: StrokeStyle(lineWidth: 2.5, lineCap: .round))
        box(CGRect(x: 246, y: 103, width: 52, height: 38), corner: 10, Praxis.shellTop, in: field)
        field.stroke(Path(roundedRect: CGRect(x: 246, y: 103, width: 52, height: 38), cornerRadius: 10), with: .color(Praxis.shellEdge), lineWidth: 1.5)
        box(CGRect(x: 253, y: 109.5, width: 38, height: 25), corner: 5.5, Praxis.screenTop, in: field)
        box(CGRect(x: 269, y: 113, width: 6, height: 18), corner: 3, Praxis.data, in: field)
    }

    private func line(_ points: [CGPoint], _ width: CGFloat, _ color: Color, cap: CGLineCap = .round, in field: GraphicsContext) {
        var path = Path()
        path.addLines(points)
        field.stroke(path, with: .color(color), style: StrokeStyle(lineWidth: width, lineCap: cap, lineJoin: .round))
    }

    private func box(_ rect: CGRect, corner: CGFloat, _ color: Color, in field: GraphicsContext) {
        field.fill(Path(roundedRect: rect, cornerRadius: corner), with: .color(color))
    }

    // MARK: Umrisse

    private static var backShoe: Path {
        var path = Path()
        path.move(to: point(197, 251))
        path.addLine(to: point(197, 234))
        path.addLine(to: point(220, 234))
        path.addCurve(to: point(242, 251), control1: point(233, 235), control2: point(241, 242))
        path.closeSubpath()
        return path
    }

    private static var frontShoe: Path {
        var path = Path()
        path.move(to: point(179.5, 251))
        path.addLine(to: point(179.5, 233))
        path.addLine(to: point(204.5, 233))
        path.addCurve(to: point(227, 251), control1: point(218, 234), control2: point(226, 241))
        path.closeSubpath()
        return path
    }

    private static var face: Path {
        var path = Path()
        path.move(to: point(103, 40))
        path.addCurve(to: point(125, 17), control1: point(103, 25), control2: point(112, 17))
        path.addCurve(to: point(144, 37), control1: point(137, 17), control2: point(144, 25))
        path.addCurve(to: point(147, 47), control1: point(144, 41), control2: point(147, 45))
        path.addCurve(to: point(144, 51), control1: point(147, 49), control2: point(144, 49))
        path.addCurve(to: point(130, 65), control1: point(144, 60), control2: point(139, 65))
        path.addCurve(to: point(103, 40), control1: point(113, 65), control2: point(103, 56))
        path.closeSubpath()
        return path
    }

    private static var hair: Path {
        var path = Path()
        path.move(to: point(107, 60))
        path.addCurve(to: point(98, 31), control1: point(98, 52), control2: point(95, 42))
        path.addCurve(to: point(126, 11), control1: point(102, 17), control2: point(113, 10))
        path.addCurve(to: point(145, 27), control1: point(137, 12), control2: point(145, 18))
        path.addCurve(to: point(122, 34), control1: point(137, 32), control2: point(128, 30))
        path.addCurve(to: point(117, 48), control1: point(119, 37), control2: point(121, 44))
        path.addCurve(to: point(107, 60), control1: point(113, 52), control2: point(113, 57))
        path.closeSubpath()
        return path
    }

    private static var shirt: Path {
        var path = Path()
        path.move(to: point(88, 112))
        path.addCurve(to: point(114, 82), control1: point(88, 92), control2: point(98, 82))
        path.addCurve(to: point(142, 110), control1: point(131, 82), control2: point(142, 92))
        path.addCurve(to: point(139, 177), control1: point(142, 130), control2: point(138, 150))
        path.addCurve(to: point(126, 191.5), control1: point(139, 187), control2: point(134, 191.5))
        path.addLine(to: point(103, 191.5))
        path.addCurve(to: point(88.5, 177), control1: point(93, 191.5), control2: point(88.5, 186))
        path.closeSubpath()
        return path
    }

    private static var hand: Path {
        var path = Path()
        path.move(to: point(186, 121.5))
        path.addLine(to: point(206, 121.5))
        path.addCurve(to: point(226, 126.5), control1: point(214, 121.5), control2: point(218, 125.5))
        path.addCurve(to: point(235, 133.5), control1: point(232, 127), control2: point(235, 130))
        path.addCurve(to: point(227, 138.5), control1: point(235, 137), control2: point(232, 138.5))
        path.addLine(to: point(186, 138.5))
        path.closeSubpath()
        return path
    }

    private static var tube: Path {
        var path = Path()
        path.move(to: point(152, 118))
        path.addCurve(to: point(247, 122), control1: point(176, 104), control2: point(214, 122))
        return path
    }
}

private func point(_ x: CGFloat, _ y: CGFloat) -> CGPoint { CGPoint(x: x, y: y) }
