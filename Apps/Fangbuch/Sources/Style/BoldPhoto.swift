import SwiftUI
import UIKit
import PhotoCore

/// Das Fangfoto der neuen Gestaltung: randlos von oben bis zu den Worten. Liegt der Fisch in einem Querformat, wird das Foto gedreht, Maul oben:
/// So ist er auf dem Bildschirm doppelt so groß. Reine Rechnung, getestet.
enum BoldPhotoMath {
    enum Turn { case clockwise, counterclockwise }

    struct Place: Equatable {
        /// Sichtbare Höhe des Fotos.
        let height: CGFloat
        /// Höhe des ganzen Bilds in voller Breite.
        let full: CGFloat
        /// So weit ist das Bild nach unten (oder nach oben) geschoben.
        let shift: CGFloat
    }

    /// Weicher Übergang in den Grund am unteren Rand.
    static let fade: CGFloat = 28
    /// Ab dieser Bildschirmhöhe ist Platz für den stehenden Fisch.
    static let tall: CGFloat = 780

    /// Oben Uhr und Kamera-Insel, geschätzt nach der Höhe des iPhones.
    static func topInset(_ screen: CGSize) -> CGFloat { screen.height >= tall ? 59 : 20 }

    /// Nur Querformate mit liegendem Fisch auf großen iPhones.
    static func turn(image: CGSize, ends: FishEnds, screen: CGSize) -> Turn? {
        guard screen.height >= tall, image.width > image.height else { return nil }
        let across = CGFloat(abs(ends.tailX - ends.mouthX)) * image.width
        let down = CGFloat(abs(ends.tailY - ends.mouthY)) * image.height
        guard across > down * 2 else { return nil }
        return ends.mouthX < ends.tailX ? .clockwise : .counterclockwise
    }

    static func turned(_ ends: FishEnds, _ turn: Turn) -> FishEnds {
        switch turn {
        case .clockwise: return FishEnds(mouthX: 1 - ends.mouthY, mouthY: ends.mouthX, tailX: 1 - ends.tailY, tailY: ends.tailX)
        case .counterclockwise: return FishEnds(mouthX: ends.mouthY, mouthY: 1 - ends.mouthX, tailX: ends.tailY, tailY: 1 - ends.tailX)
        }
    }

    /// Lage des Fotos über den Worten. `words` = Höhe, die unten für Worte und Knöpfe frei bleibt. `nil`, wenn Maul oder Schwanzende nicht
    /// ins Bild passen: Dann bleibt die bisherige Karte.
    static func place(image: CGSize, ends: FishEnds, screen: CGSize, words: CGFloat = 346) -> Place? {
        guard image.width > 0, image.height > 0 else { return nil }
        let full = screen.width * image.height / image.width
        let first = CGFloat(min(ends.mouthY, ends.tailY)) * full
        let last = CGFloat(max(ends.mouthY, ends.tailY)) * full
        let inset = topInset(screen)
        let room = screen.height - words
        guard full > room else { return Place(height: full, full: full, shift: 0) }
        // Ein stehender Fisch darf bis zu 40 Punkte mehr bekommen, wenn er sonst nicht ganz zu sehen wäre.
        let need = last - first + inset - 10 + 20
        guard need <= room + 40 else { return nil }
        let height = max(room, need)
        let wanted = (inset + height - fade) / 2 - (first + last) / 2
        let shift = min(max(wanted, height - full), 24)
        guard first + shift >= min(inset - 12, first), last + shift <= height - 16 else { return nil }
        return Place(height: height, full: full, shift: shift)
    }

    /// Steht die Linie des Schonmaßes im sichtbaren Teil des Fotos?
    static func showsMinimum(_ minimum: PhotoMinimum, ends: FishEnds, place: Place, width: CGFloat) -> Bool {
        let box = CGSize(width: width, height: place.full)
        guard PhotoFrame.minimumLine(ends, share: minimum.share, in: CGRect(origin: .zero, size: box), box: box) != nil else { return false }
        let y = CGFloat(ends.mouthY + (ends.tailY - ends.mouthY) * Double(minimum.share)) * place.full + place.shift
        return y >= 0 && y <= place.height - fade
    }
}

/// Fertiges Foto samt Lage, einmal gerechnet.
struct BoldPhoto {
    let image: UIImage
    let ends: FishEnds
    let place: BoldPhotoMath.Place

    /// Gedreht, wenn es passt, sonst wie aufgenommen; `nil` = die bisherige Karte zeigen.
    @MainActor
    static func make(_ image: UIImage, ends: FishEnds?, screen: CGSize) -> BoldPhoto? {
        guard let ends = ends?.checked else { return nil }
        if let turn = BoldPhotoMath.turn(image: image.size, ends: ends, screen: screen) {
            let size = CGSize(width: image.size.height, height: image.size.width)
            let new = BoldPhotoMath.turned(ends, turn)
            if let place = BoldPhotoMath.place(image: size, ends: new, screen: screen) {
                return BoldPhoto(image: rotate(image, turn), ends: new, place: place)
            }
        }
        guard let place = BoldPhotoMath.place(image: image.size, ends: ends, screen: screen) else { return nil }
        return BoldPhoto(image: image, ends: ends, place: place)
    }

    /// Nur für die Anzeige, höchstens 1800 Punkte lang; gespeichert wird immer das Original.
    @MainActor
    private static func rotate(_ image: UIImage, _ turn: BoldPhotoMath.Turn) -> UIImage {
        let pixels = CGSize(width: image.size.width * image.scale, height: image.size.height * image.scale)
        let shrink = min(1, 1800 / max(pixels.width, pixels.height, 1))
        let wide = pixels.width * shrink, tall = pixels.height * shrink
        let format = UIGraphicsImageRendererFormat()
        format.scale = 1
        format.opaque = true
        return UIGraphicsImageRenderer(size: CGSize(width: tall, height: wide), format: format).image { context in
            let canvas = context.cgContext
            canvas.interpolationQuality = .high
            switch turn {
            case .clockwise:
                canvas.translateBy(x: tall, y: 0)
                canvas.rotate(by: .pi / 2)
            case .counterclockwise:
                canvas.translateBy(x: 0, y: wide)
                canvas.rotate(by: -.pi / 2)
            }
            image.draw(in: CGRect(x: 0, y: 0, width: wide, height: tall))
        }
    }
}

/// Das randlose Foto mit Endstrichen, Schonmaß und Schätzspanne; unten läuft es in den Grund aus.
struct BoldPhotoView: View {
    let photo: BoldPhoto
    let info: LengthInfo
    let minSize: Double

    var body: some View {
        let place = photo.place
        let start = min(max(place.shift, 0) / 120, 1)
        ZStack(alignment: .top) {
            Color.black
            MeasuredPhoto(image: photo.image, ends: photo.ends, height: place.full, minimum: PhotoMinimum(info: info, minSize: minSize),
                          span: PhotoFrame.spanShares(info))
                .offset(y: place.shift)
            // Rückt das Foto nach unten, geht sein oberer Rand im Dunkeln auf.
            LinearGradient(stops: [.init(color: .black.opacity(start > 0 ? 1 : 0.45), location: start), .init(color: .black.opacity(0), location: 1)],
                           startPoint: .top, endPoint: .bottom)
                .frame(height: 120)
        }
        .frame(height: place.height, alignment: .top)
        .clipped()
        .overlay(alignment: .bottom) {
            LinearGradient(colors: [FangStyle.paper.opacity(0), FangStyle.paper], startPoint: .top, endPoint: .bottom)
                .frame(height: BoldPhotoMath.fade)
        }
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(HangingFish.spoken(info, minSize: minSize))
    }
}

/// Zweiter Knopf neben dem Hauptknopf: helles Petrol.
struct FangSoftButtonStyle: ButtonStyle {
    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .font(FangStyle.font(17, .semibold))
            .lineLimit(2)
            .minimumScaleFactor(0.7)
            .multilineTextAlignment(.center)
            .foregroundStyle(FangStyle.chartreuse)
            .padding(.horizontal, 14)
            .padding(.vertical, 8)
            .frame(maxWidth: .infinity, minHeight: 56)
            .background(Capsule().fill(FangStyle.petrolSoft))
            .opacity(configuration.isPressed ? 0.7 : 1)
            .contentShape(Capsule())
    }
}
