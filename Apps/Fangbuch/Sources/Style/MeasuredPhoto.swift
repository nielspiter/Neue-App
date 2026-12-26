import SwiftUI
import UIKit
import PhotoCore

/// Maul und Schwanzende auf dem Foto, als Anteil von Breite und Höhe (0 bis 1, links oben ist 0). Kommt aus der Auswertung, auf dem
/// Foto stehen dort zwei Striche: So sieht man, was am Maßband abgelesen ist.
struct FishEnds: Codable, Equatable {
    var mouthX: Double
    var mouthY: Double
    var tailX: Double
    var tailY: Double

    enum CodingKeys: String, CodingKey {
        case mouthX = "mouth_x", mouthY = "mouth_y", tailX = "tail_x", tailY = "tail_y"
    }

    /// Nur, was glaubhaft ist: beide Punkte im Bild und weit genug auseinander. Lieber kein Strich als ein falscher (getestet).
    var checked: FishEnds? {
        guard [mouthX, mouthY, tailX, tailY].allSatisfy({ $0.isFinite && (0...1).contains($0) }) else { return nil }
        return hypot(tailX - mouthX, tailY - mouthY) >= 0.25 ? self : nil
    }
}

/// Ausschnitt und Striche eines Fangfotos. Reine Rechnung, getestet.
enum PhotoFrame {
    /// Lage des ganzen Bilds hinter der Fläche `box`: Es füllt sie, und der Fisch liegt in der Mitte, soweit das Bild reicht.
    static func rect(image: CGSize, box: CGSize, ends: FishEnds?) -> CGRect {
        guard image.width > 0, image.height > 0 else { return CGRect(origin: .zero, size: box) }
        let scale = max(box.width / image.width, box.height / image.height)
        let size = CGSize(width: image.width * scale, height: image.height * scale)
        let middle = CGPoint(x: CGFloat(ends.map { ($0.mouthX + $0.tailX) / 2 } ?? 0.5), y: CGFloat(ends.map { ($0.mouthY + $0.tailY) / 2 } ?? 0.5))
        let x = min(max(box.width / 2 - middle.x * size.width, box.width - size.width), 0)
        let y = min(max(box.height / 2 - middle.y * size.height, box.height - size.height), 0)
        return CGRect(origin: CGPoint(x: x, y: y), size: size)
    }

    /// Halbe Länge der Striche als Anteil der Fischlänge: so hoch wie die Schwanzflosse. Sie zeigen auf das Maßband, enden aber davor,
    /// damit die Zahl darauf lesbar bleibt.
    static let share: CGFloat = 0.095

    /// Halbe Länge eines Strichs in Punkten, kurz bis vor das Maßband.
    static func reach(_ ends: FishEnds, in rect: CGRect) -> CGFloat {
        hypot(CGFloat(ends.tailX - ends.mouthX) * rect.width, CGFloat(ends.tailY - ends.mouthY) * rect.height) * share
    }

    /// Je ein Strich durch Maul und Schwanzende, quer zum Fisch, nach beiden Seiten `reach` lang.
    static func marks(_ ends: FishEnds, in rect: CGRect, reach: CGFloat) -> [(from: CGPoint, to: CGPoint)] {
        let mouth = CGPoint(x: rect.minX + CGFloat(ends.mouthX) * rect.width, y: rect.minY + CGFloat(ends.mouthY) * rect.height)
        let tail = CGPoint(x: rect.minX + CGFloat(ends.tailX) * rect.width, y: rect.minY + CGFloat(ends.tailY) * rect.height)
        let long = hypot(tail.x - mouth.x, tail.y - mouth.y)
        guard long > 1 else { return [] }
        let across = CGPoint(x: -(tail.y - mouth.y) / long * reach, y: (tail.x - mouth.x) / long * reach)
        return [mouth, tail].map {
            (from: CGPoint(x: $0.x - across.x, y: $0.y - across.y), to: CGPoint(x: $0.x + across.x, y: $0.y + across.y))
        }
    }
}

/// Das Schonmaß im Foto: an welcher Stelle des Fischs es liegt, Maul ist 0, Schwanzende 1. Reine Rechnung, getestet.
struct PhotoMinimum: Equatable {
    let cm: Double
    let share: CGFloat
    let isBelow: Bool

    /// `nil` ohne Länge oder Schonmaß, und wenn eine Schätzung das Schonmaß berührt: Dann wäre eine Linie genauer als das Wissen.
    init?(info: LengthInfo, minSize: Double) {
        guard minSize > 0, let best = info.best, best > 0 else { return nil }
        if let span = info.span, span.contains(minSize) { return nil }
        cm = minSize
        share = CGFloat(minSize / best)
        isBelow = TapeMath.isBelow(info, minSize: minSize)
    }
}

extension PhotoFrame {
    /// Liegen Maul und Schwanzende im sichtbaren Ausschnitt? Nur dann lässt sich im Foto etwas ablesen.
    static func shows(_ ends: FishEnds, image: CGSize, box: CGSize) -> Bool {
        let frame = rect(image: image, box: box, ends: ends)
        let area = CGRect(origin: .zero, size: box)
        let mouth = CGPoint(x: frame.minX + CGFloat(ends.mouthX) * frame.width, y: frame.minY + CGFloat(ends.mouthY) * frame.height)
        let tail = CGPoint(x: frame.minX + CGFloat(ends.tailX) * frame.width, y: frame.minY + CGFloat(ends.tailY) * frame.height)
        return area.contains(mouth) && area.contains(tail)
    }

    /// Linie des Schonmaßes quer über das ganze Foto und die Mitte ihres Schilds; `nil`, wenn sie neben dem Bild läge.
    static func minimumLine(_ ends: FishEnds, share: CGFloat, in rect: CGRect, box: CGSize) -> (from: CGPoint, to: CGPoint, label: CGPoint)? {
        let mouth = CGPoint(x: rect.minX + CGFloat(ends.mouthX) * rect.width, y: rect.minY + CGFloat(ends.mouthY) * rect.height)
        let tail = CGPoint(x: rect.minX + CGFloat(ends.tailX) * rect.width, y: rect.minY + CGFloat(ends.tailY) * rect.height)
        let along = CGPoint(x: tail.x - mouth.x, y: tail.y - mouth.y)
        let long = hypot(along.x, along.y)
        guard long > 1 else { return nil }
        let middle = CGPoint(x: mouth.x + along.x * share, y: mouth.y + along.y * share)
        guard CGRect(origin: .zero, size: box).insetBy(dx: 4, dy: 4).contains(middle) else { return nil }
        let across = CGPoint(x: -along.y / long, y: along.x / long)
        let reach = box.width + box.height
        let from = CGPoint(x: middle.x - across.x * reach, y: middle.y - across.y * reach)
        let to = CGPoint(x: middle.x + across.x * reach, y: middle.y + across.y * reach)
        // Das Schild sitzt auf der Linie: bei liegendem Fisch am oberen Rand, bei stehendem am rechten.
        guard abs(across.y) >= abs(across.x) else {
            let right = box.width - labelRoom.width
            return (from, to, CGPoint(x: right, y: middle.y + (right - middle.x) * across.y / across.x))
        }
        let top = labelRoom.height
        let x = middle.x + (top - middle.y) * across.x / across.y
        let least = min(labelRoom.width, box.width / 2)
        return (from, to, CGPoint(x: min(max(x, least), box.width - least), y: top))
    }

    /// Abstand der Schildmitte zum Rand: halbe Breite samt Seitenrand, halbe Höhe samt Luft.
    static let labelRoom = CGSize(width: 78, height: 24)
}

/// Das eigene Foto über die volle Breite, der Fisch ganz und in der Mitte, mit kurzen Strichen an Maul und Schwanzende, wenn sie bekannt
/// sind. Mit `minimum` läuft das Schonmaß als einzige durchgehende Linie über Fisch und Maßband.
struct MeasuredPhoto: View {
    let image: UIImage
    var ends: FishEnds? = nil
    let height: CGFloat
    var minimum: PhotoMinimum? = nil

    var body: some View {
        GeometryReader { geo in
            let rect = PhotoFrame.rect(image: image.size, box: geo.size, ends: ends)
            ZStack(alignment: .topLeading) {
                Image(uiImage: image)
                    .resizable()
                    .interpolation(.high)
                    .frame(width: rect.width, height: rect.height)
                    .offset(x: rect.minX, y: rect.minY)
                if let ends {
                    EndMarks(ends: ends, rect: rect)
                    if let minimum { MinimumMark(ends: ends, minimum: minimum, rect: rect, box: geo.size) }
                }
            }
            .frame(width: geo.size.width, height: geo.size.height, alignment: .topLeading)
            .clipped()
        }
        .frame(height: height)
        .accessibilityHidden(true)
    }
}

/// Die beiden Striche. Weiß mit dunklem Rand, damit sie auf Gras, Matte und Kies zu sehen sind.
struct EndMarks: View {
    let ends: FishEnds
    /// Lage des ganzen Bilds; `nil` = es füllt die Fläche genau.
    var rect: CGRect? = nil

    var body: some View {
        Canvas { context, size in
            let frame = rect ?? CGRect(origin: .zero, size: size)
            let reach = PhotoFrame.reach(ends, in: frame)
            for mark in PhotoFrame.marks(ends, in: frame, reach: reach) {
                var line = Path()
                line.move(to: mark.from)
                line.addLine(to: mark.to)
                context.stroke(line, with: .color(.black.opacity(0.35)), style: StrokeStyle(lineWidth: 4, lineCap: .round))
                context.stroke(line, with: .color(.white), style: StrokeStyle(lineWidth: 2, lineCap: .round))
            }
        }
        .allowsHitTesting(false)
        .accessibilityHidden(true)
    }
}

/// Das Schonmaß im Foto: eine durchgehende Linie mit Schild „Schonmaß 26 cm“, rot nur, wenn der Fisch sicher darunter liegt.
struct MinimumMark: View {
    let ends: FishEnds
    let minimum: PhotoMinimum
    let rect: CGRect
    let box: CGSize

    /// Auf dem Foto immer das kräftige Rot, auch im Dunkelmodus.
    private static let red = Color(red: 0.776, green: 0.157, blue: 0.157)

    var body: some View {
        if let place = PhotoFrame.minimumLine(ends, share: minimum.share, in: rect, box: box) {
            ZStack(alignment: .topLeading) {
                Canvas { context, _ in
                    var line = Path()
                    line.move(to: place.from)
                    line.addLine(to: place.to)
                    context.stroke(line, with: .color(edge), lineWidth: 4)
                    context.stroke(line, with: .color(tint), lineWidth: 2)
                }
                Text(T("board.a11y.min", CatchInsights.cm(minimum.cm).glued))
                    .font(.system(size: 13, weight: .semibold))
                    .foregroundStyle(minimum.isBelow ? Color.white : Color.black)
                    .lineLimit(1)
                    .minimumScaleFactor(0.7)
                    .padding(.horizontal, 10)
                    .frame(height: 28)
                    .background(Capsule().fill(tint))
                    .frame(width: (PhotoFrame.labelRoom.width - 8) * 2)
                    .position(place.label)
            }
            .allowsHitTesting(false)
            .accessibilityHidden(true)
        }
    }

    private var tint: Color { minimum.isBelow ? Self.red : .white }
    private var edge: Color { minimum.isBelow ? .white.opacity(0.7) : .black.opacity(0.35) }
}

/// Fang mit Foto als Hauptbild: Fisch, Maßband und Schonmaß in einem Bild, darunter links die Art, rechts die Länge.
struct MeasuredHero<Head: View>: View {
    let image: UIImage
    let ends: FishEnds
    let info: LengthInfo
    var minSize: Double = 0
    let height: CGFloat
    /// Woher die Länge kommt.
    let note: String
    /// Weg zum Nachmessen, `nil` = keiner.
    var action: (() -> Void)? = nil
    /// Die Zahl führt zum Nachmessen; sonst steht unter der Art ein Knopf.
    var tapsNumber = false
    @ViewBuilder let head: Head

    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            // Das Foto selbst ist stumm, darum trägt die Hülle die Ansage.
            ZStack { MeasuredPhoto(image: image, ends: ends, height: height, minimum: PhotoMinimum(info: info, minSize: minSize)) }
                .accessibilityElement(children: .ignore)
                .accessibilityLabel(HangingFish.spoken(info, minSize: minSize))
            words
                .padding(.horizontal, FangStyle.gutter)
                .padding(.top, 8)
                // Art und Länge teilen sich die Breite. Ab den Bedienungshilfen-Größen stehen sie untereinander (`largeTop`).
                .dynamicTypeSize(...DynamicTypeSize.xLarge)
        }
    }

    private var words: some View {
        HStack(alignment: .top, spacing: 12) {
            VStack(alignment: .leading, spacing: 4) {
                head
                if let action, !tapsNumber { MeasureAgainButton(action: action) }
            }
            .padding(.top, 8)
            // Ein langer Name wird kleiner, die Länge behält ihren Platz.
            .frame(minWidth: 140, maxWidth: .infinity, alignment: .leading)
            VStack(alignment: .trailing, spacing: 0) {
                LengthNumber(info: info, size: info.span == nil ? CardLayout.measured : CardLayout.guessed, note: note,
                             action: tapsNumber ? action : nil)
                if !note.isEmpty {
                    Text(note)
                        .font(FangStyle.font(15))
                        .foregroundStyle(FangStyle.sub)
                        .multilineTextAlignment(.trailing)
                }
            }
            .fixedSize(horizontal: false, vertical: true)
            .layoutPriority(1)
        }
    }
}
