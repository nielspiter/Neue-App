import SwiftUI

/// Die richtige Messhaltung als freigestelltes Bild: Der Rücken ist angelehnt, beide Füße stehen flach, der Arm liegt auf dem Tisch, die
/// Manschette sitzt auf Herzhöhe. Der weiche Bodenschatten gehört zum Bild. Beispielbild, mit KI erzeugt; die Frau gibt es nicht. Für VoiceOver bleibt es still, die Haltung steht in Worten daneben.
struct PostureFigure: View {
    /// Maße der Bilddatei, in denen auch die Punkte unten vermessen sind.
    static let size = CGSize(width: 832, height: 918)
    let height: CGFloat

    var body: some View {
        Image("haltung").resizable().interpolation(.high)
            .frame(width: height * Self.size.width / Self.size.height, height: height)
            .accessibilityHidden(true)
    }
}

/// Dasselbe Bild mit vier Hinweisen. Jede feine Linie endet mit einem Punkt genau an der Stelle, um die es geht. Größte Schrift: Die Hinweise
/// stehen als Zeilen unter dem Bild, daneben wäre kein Platz.
struct PostureGuide: View {
    /// Maße, in denen gezeichnet ist: links Platz für einen Hinweis, rechts reicht das Bild bis an den Rand.
    static let size = CGSize(width: 353, height: 306)
    let width: CGFloat
    @Environment(\.dynamicTypeSize) private var dynamicTypeSize

    /// Stellen im Bild, in Punkten der Bilddatei.
    enum Spot {
        /// Wo der Rücken die Lehne berührt.
        static let back = CGPoint(x: 68, y: 395)
        /// Auf der Manschette, nahe ihrer Unterkante.
        static let cuff = CGPoint(x: 262, y: 312)
        /// Der Unterarm auf dem Tisch.
        static let arm = CGPoint(x: 440, y: 374)
        /// Spitze des vorderen Schuhs am Boden.
        static let foot = CGPoint(x: 486, y: 889)
        /// So weit reicht die Linie der Füße, kurz vor das Tischbein.
        static let table = CGPoint(x: 774, y: 889)
        /// Das hintere Tischbein: Davor endet das Wort zu den Füßen.
        static let leg: CGFloat = 722
    }

    private static let scale = size.height / PostureFigure.size.height
    private static let left = size.width - PostureFigure.size.width * scale

    /// Eine Stelle des Bilds in den Maßen der Zeichnung.
    static func place(_ spot: CGPoint) -> CGPoint { CGPoint(x: left + spot.x * scale, y: spot.y * scale) }

    private struct Label: Identifiable {
        let id: String
        let text: String
        let frame: CGRect
        let alignment: Alignment
        let from: CGPoint
        let to: CGPoint
    }

    private static var labels: [Label] {
        let back = place(Spot.back), cuff = place(Spot.cuff), arm = place(Spot.arm), foot = place(Spot.foot)
        let table = place(Spot.table).x, leg = place(CGPoint(x: Spot.leg, y: 0)).x
        return [
            Label(id: "back", text: T("posture.back"), frame: CGRect(x: 0, y: back.y - 62, width: 78, height: 57), alignment: .bottomLeading,
                  from: CGPoint(x: 0, y: back.y), to: back),
            Label(id: "cuff", text: T("posture.heart"), frame: CGRect(x: cuff.x + 7, y: 0, width: size.width - cuff.x - 7, height: 55), alignment: .topLeading,
                  from: CGPoint(x: cuff.x, y: 3), to: cuff),
            Label(id: "arm", text: T("posture.arm"), frame: CGRect(x: arm.x + 7, y: 67, width: size.width - arm.x - 7, height: 46), alignment: .topLeading,
                  from: CGPoint(x: arm.x, y: 70), to: arm),
            Label(id: "feet", text: T("posture.feet"), frame: CGRect(x: foot.x + 13, y: foot.y - 42, width: leg - foot.x - 13, height: 38), alignment: .bottomLeading,
                  from: CGPoint(x: table, y: foot.y), to: foot)
        ]
    }

    var body: some View {
        let labels = Self.labels
        Group {
            if dynamicTypeSize.isAccessibilitySize { large(labels) } else { drawing(labels) }
        }
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(labels.map(\.text).joined(separator: ". "))
    }

    private func drawing(_ labels: [Label]) -> some View {
        let scale = width / Self.size.width
        // Wird die Zeichnung auf kleinen iPhones schmaler, bleibt die Schrift lesbar; passt sie nicht, rückt sie zusammen.
        let text = max(15 * scale, 13)
        return ZStack(alignment: .topLeading) {
            PostureFigure(height: Self.size.height * scale).offset(x: Self.left * scale)
            Canvas { context, _ in
                for label in labels {
                    let from = CGPoint(x: label.from.x * scale, y: label.from.y * scale)
                    let to = CGPoint(x: label.to.x * scale, y: label.to.y * scale)
                    var line = Path()
                    line.move(to: from)
                    line.addLine(to: to)
                    context.stroke(line, with: .color(Praxis.ink), lineWidth: 1.2)
                    context.fill(Path(ellipseIn: CGRect(x: to.x - 2.6, y: to.y - 2.6, width: 5.2, height: 5.2)), with: .color(Praxis.ink))
                }
            }
            ForEach(labels) { label in
                Text(label.text).font(.system(size: text)).foregroundStyle(Praxis.ink)
                    .lineLimit(3).minimumScaleFactor(0.7)
                    .multilineTextAlignment(.leading)
                    .frame(width: label.frame.width * scale, height: label.frame.height * scale, alignment: label.alignment)
                    .offset(x: label.frame.minX * scale, y: label.frame.minY * scale)
            }
        }
        .frame(width: width, height: Self.size.height * scale, alignment: .topLeading)
    }

    private func large(_ labels: [Label]) -> some View {
        VStack(alignment: .leading, spacing: 16) {
            PostureFigure(height: min(width * PostureFigure.size.height / PostureFigure.size.width, Self.size.height)).frame(maxWidth: .infinity)
            ForEach(labels) { label in
                Text(label.text).font(Praxis.text(17)).foregroundStyle(Praxis.ink)
                    .fixedSize(horizontal: false, vertical: true)
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .padding(.top, 12)
                    .overlay(alignment: .top) { Rectangle().fill(Praxis.line).frame(height: 1) }
            }
        }
    }
}

/// Der Arm aus der Nähe: Zwei Finger liegen zwischen der Unterkante der Manschette und der Ellenbeuge. Der Satz dazu steht auf der freien Fläche.
/// Beispielbild, mit KI erzeugt.
struct CuffPhoto: View {
    static let size = CGSize(width: 1200, height: 800)
    /// Freie Fläche rechts über dem Unterarm, in Punkten der Bilddatei.
    static let free = CGRect(x: 705, y: 50, width: 465, height: 360)
    @Environment(\.dynamicTypeSize) private var dynamicTypeSize

    var body: some View {
        let isLarge = dynamicTypeSize.isAccessibilitySize
        VStack(alignment: .leading, spacing: 12) {
            Image("manschette").resizable().aspectRatio(Self.size.width / Self.size.height, contentMode: .fit)
                .overlay {
                    GeometryReader { geo in
                        let scale = geo.size.width / Self.size.width
                        if !isLarge {
                            Text(T("posture.cuff")).font(.system(size: 15)).foregroundStyle(Praxis.photoInk)
                                .lineLimit(5).minimumScaleFactor(0.7)
                                .frame(width: Self.free.width * scale, height: Self.free.height * scale, alignment: .leading)
                                .offset(x: Self.free.minX * scale, y: Self.free.minY * scale)
                        }
                    }
                }
                .clipShape(RoundedRectangle(cornerRadius: Praxis.radius))
            if isLarge {
                Text(T("posture.cuff")).font(Praxis.text(17)).foregroundStyle(Praxis.ink).fixedSize(horizontal: false, vertical: true)
            }
        }
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(T("posture.cuff"))
    }
}
