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

/// Das eigene Foto über die volle Breite, der Fisch ganz und in der Mitte, mit Strichen an Maul und Schwanzende, wenn sie bekannt sind.
struct MeasuredPhoto: View {
    let image: UIImage
    var ends: FishEnds? = nil
    let height: CGFloat
    /// Untermaßig: Hier entscheidet jeder Zentimeter, darum laufen die Striche bis über das Maßband und die Länge ist direkt abzulesen.
    var reachesTape = false

    var body: some View {
        GeometryReader { geo in
            let rect = PhotoFrame.rect(image: image.size, box: geo.size, ends: ends)
            ZStack(alignment: .topLeading) {
                Image(uiImage: image)
                    .resizable()
                    .interpolation(.high)
                    .frame(width: rect.width, height: rect.height)
                    .offset(x: rect.minX, y: rect.minY)
                if let ends { EndMarks(ends: ends, rect: rect, reachesTape: reachesTape) }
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
    /// Quer über das ganze Foto statt nur so hoch wie die Schwanzflosse.
    var reachesTape = false

    var body: some View {
        Canvas { context, size in
            let frame = rect ?? CGRect(origin: .zero, size: size)
            let reach = reachesTape ? size.width + size.height : PhotoFrame.reach(ends, in: frame)
            // Über den Zahlen dünner, damit sie lesbar bleiben.
            let width: CGFloat = reachesTape ? 2 : 3
            for mark in PhotoFrame.marks(ends, in: frame, reach: reach) {
                var line = Path()
                line.move(to: mark.from)
                line.addLine(to: mark.to)
                context.stroke(line, with: .color(.black.opacity(0.35)), style: StrokeStyle(lineWidth: width + 2, lineCap: .round))
                context.stroke(line, with: .color(.white), style: StrokeStyle(lineWidth: width, lineCap: .round))
            }
        }
        .allowsHitTesting(false)
        .accessibilityHidden(true)
    }
}
