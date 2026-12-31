import SwiftUI
import UIKit
import PhotoCore

/// Das Fangfoto der neuen Gestaltung. Liegt der Fisch in einem Querformat, wird das Foto auf großen iPhones gedreht, Maul oben: Es steht dann
/// hoch am linken Rand, die Zahl daneben. Sonst geht es über die volle Breite. Fisch, Schätzspanne und Schonmaß sind immer ganz im Bild.
/// Reine Rechnung, getestet.
enum BoldPhotoMath {
    enum Turn { case clockwise, counterclockwise }

    /// Ab dieser Bildschirmhöhe ist Platz für den stehenden Fisch.
    static let tall: CGFloat = 780
    /// Niedriger wird das Foto nie; reicht der Platz dann nicht, rollt die Seite.
    static let leastStanding: CGFloat = 260
    static let leastLying: CGFloat = 170
    /// Luft vor Maul und hinter dem letzten Strich, zusammen.
    static let air: CGFloat = 38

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

    static func isStanding(image: CGSize, ends: FishEnds) -> Bool {
        abs(CGFloat(ends.tailY - ends.mouthY)) * image.height > abs(CGFloat(ends.tailX - ends.mouthX)) * image.width
    }

    /// Eine Stelle auf dem Fisch (Maul 0, Schwanzende 1) als Anteil des Bilds.
    static func spot(_ ends: FishEnds, _ share: CGFloat) -> CGPoint {
        let x = CGFloat(ends.mouthX) + CGFloat(ends.tailX - ends.mouthX) * share
        let y = CGFloat(ends.mouthY) + CGFloat(ends.tailY - ends.mouthY) * share
        return CGPoint(x: x, y: y)
    }

    /// Liegt die Stelle noch auf dem Foto?
    static func isInside(_ ends: FishEnds, _ share: CGFloat) -> Bool {
        let point = spot(ends, share)
        return (0.01...0.985).contains(point.x) && (0.01...0.985).contains(point.y)
    }

    /// Was zu sehen sein muss: der ganze Fisch, dazu Schonmaß und oberes Ende der Schätzung, soweit das Foto dort hinreicht.
    static func reach(_ ends: FishEnds, minimum: CGFloat?, span: ClosedRange<CGFloat>?) -> ClosedRange<CGFloat> {
        var last: CGFloat = 1
        for share in [minimum, span?.upperBound].compactMap({ $0 }) where share > last && isInside(ends, share) { last = share }
        return 0...last
    }

    /// Anteil der Bildhöhe (stehend) oder Bildbreite (liegend), den `reach` braucht.
    private static func part(image: CGSize, ends: FishEnds, reach: ClosedRange<CGFloat>) -> CGFloat {
        let first = spot(ends, reach.lowerBound), last = spot(ends, reach.upperBound)
        let long: CGFloat = isStanding(image: image, ends: ends) ? abs(last.y - first.y) : abs(last.x - first.x)
        return max(long, 0.01)
    }

    /// Breite des stehenden Fotos bei dieser Höhe: höchstens zwei Drittel des Bildschirms, und so schmal, dass der Fisch ganz hineinpasst.
    static func standingWidth(image: CGSize, ends: FishEnds, reach: ClosedRange<CGFloat>, height: CGFloat, screen: CGSize) -> CGFloat {
        guard image.width > 0, image.height > 0 else { return 0 }
        let need: CGFloat = part(image: image, ends: ends, reach: reach) * image.height / image.width
        return min(screen.width * 0.66, height * 0.72, (height - air) / need)
    }

    /// Übliche Höhe, wenn darunter genug Platz ist. Liegend höchstens so hoch, dass Maul und Schwanz noch in die Breite passen.
    static func usual(image: CGSize, ends: FishEnds, reach: ClosedRange<CGFloat>, screen: CGSize) -> CGFloat {
        guard image.width > 0 else { return leastLying }
        if isStanding(image: image, ends: ends) { return max(screen.height * 0.56, leastStanding) }
        let widest: CGFloat = (screen.width - air) / part(image: image, ends: ends, reach: reach)
        return max(min(screen.height * 0.42, widest * image.height / image.width), leastLying)
    }

    /// Lage des ganzen Bilds hinter der Fläche `box`: Es füllt sie, und der Fisch ist darin so groß wie möglich.
    static func frame(image: CGSize, ends: FishEnds, reach: ClosedRange<CGFloat>, box: CGSize) -> CGRect {
        guard image.width > 0, image.height > 0 else { return CGRect(origin: .zero, size: box) }
        let stands = isStanding(image: image, ends: ends)
        let room: CGFloat = (stands ? box.height : box.width) - air
        let long: CGFloat = part(image: image, ends: ends, reach: reach) * (stands ? image.height : image.width)
        let cover = max(box.width / image.width, box.height / image.height)
        let scale = max(cover, min(room / long, cover * 1.6))
        let size = CGSize(width: image.width * scale, height: image.height * scale)
        let middle = spot(ends, (reach.lowerBound + reach.upperBound) / 2)
        let x = min(max(box.width / 2 - middle.x * size.width, box.width - size.width), 0)
        let y = min(max(box.height / 2 - middle.y * size.height, box.height - size.height), 0)
        return CGRect(origin: CGPoint(x: x, y: y), size: size)
    }

    static func point(_ ends: FishEnds, _ share: CGFloat, in frame: CGRect) -> CGPoint {
        let part = spot(ends, share)
        return CGPoint(x: frame.minX + part.x * frame.width, y: frame.minY + part.y * frame.height)
    }

    static func box(image: CGSize, ends: FishEnds, reach: ClosedRange<CGFloat>, height: CGFloat, screen: CGSize) -> CGSize {
        guard isStanding(image: image, ends: ends) else { return CGSize(width: screen.width, height: height) }
        return CGSize(width: standingWidth(image: image, ends: ends, reach: reach, height: height, screen: screen), height: height)
    }

    /// Passt alles auch dann noch ins Foto, wenn es am niedrigsten ist? Sonst bleibt die bisherige Karte.
    static func fits(image: CGSize, ends: FishEnds, reach: ClosedRange<CGFloat>, screen: CGSize) -> Bool {
        guard image.width > 0, image.height > 0 else { return false }
        let least = isStanding(image: image, ends: ends) ? leastStanding : leastLying
        let area = box(image: image, ends: ends, reach: reach, height: least, screen: screen)
        guard area.width >= 140 else { return false }
        let whole = frame(image: image, ends: ends, reach: reach, box: area)
        let visible = CGRect(origin: .zero, size: area).insetBy(dx: 3, dy: 3)
        return [0, 1, reach.upperBound].allSatisfy { visible.contains(point(ends, $0, in: whole)) }
    }
}

/// Fertiges Foto samt Maul und Schwanzende, einmal gerechnet.
struct BoldPhoto {
    let image: UIImage
    let ends: FishEnds

    var isStanding: Bool { BoldPhotoMath.isStanding(image: image.size, ends: ends) }

    /// Gedreht, wenn es passt, sonst wie aufgenommen; `nil` = die bisherige Karte zeigen.
    @MainActor
    static func make(_ image: UIImage, ends: FishEnds?, screen: CGSize) -> BoldPhoto? {
        guard let ends = ends?.checked else { return nil }
        if let turn = BoldPhotoMath.turn(image: image.size, ends: ends, screen: screen) {
            let size = CGSize(width: image.size.height, height: image.size.width)
            let new = BoldPhotoMath.turned(ends, turn)
            if BoldPhotoMath.fits(image: size, ends: new, reach: 0...1, screen: screen) {
                return BoldPhoto(image: rotate(image, turn), ends: new)
            }
        }
        guard BoldPhotoMath.fits(image: image.size, ends: ends, reach: 0...1, screen: screen) else { return nil }
        return BoldPhoto(image: image, ends: ends)
    }

    /// Der Fisch mit Schonmaß und Schätzung; passt das zusammen nicht, nur der Fisch.
    func reach(_ info: LengthInfo, minSize: Double, screen: CGSize) -> ClosedRange<CGFloat> {
        let wanted = BoldPhotoMath.reach(ends, minimum: PhotoMinimum(info: info, minSize: minSize)?.share, span: PhotoFrame.spanShares(info))
        return BoldPhotoMath.fits(image: image.size, ends: ends, reach: wanted, screen: screen) ? wanted : 0...1
    }

    /// Steht die Linie des Schonmaßes im sichtbaren Teil des Fotos?
    func showsMinimum(_ info: LengthInfo, minSize: Double, screen: CGSize) -> Bool {
        guard let minimum = PhotoMinimum(info: info, minSize: minSize) else { return false }
        return minimum.share <= reach(info, minSize: minSize, screen: screen).upperBound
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

/// Das Foto mit Endstrichen, Schonmaß und Schätzspanne: stehend am linken Rand mit `side` daneben, liegend über die volle Breite. Es ist so
/// hoch, dass die Worte darunter (`below`) ganz über den festen Knöpfen stehen.
struct BoldHero<Side: View>: View {
    @Environment(\.fangFold) private var fold
    let photo: BoldPhoto
    let info: LengthInfo
    let minSize: Double
    let below: CGFloat
    @ViewBuilder let side: Side

    var body: some View {
        let screen = FangScreen.bounds.size
        let reach = photo.reach(info, minSize: minSize, screen: screen)
        let usual = BoldPhotoMath.usual(image: photo.image.size, ends: photo.ends, reach: reach, screen: screen)
        let least = photo.isStanding ? BoldPhotoMath.leastStanding : BoldPhotoMath.leastLying
        let height = FangFold.photo(usual: usual, least: least, below: below, fold: fold)
        let box = BoldPhotoMath.box(image: photo.image.size, ends: photo.ends, reach: reach, height: height, screen: screen)
        if photo.isStanding {
            HStack(alignment: .top, spacing: 14) {
                picture(reach, box)
                    .clipShape(UnevenRoundedRectangle(bottomTrailingRadius: FangStyle.corner, topTrailingRadius: FangStyle.corner, style: .continuous))
                side.frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .topLeading)
            }
            .padding(.trailing, FangStyle.gutter)
            .frame(height: height)
        } else {
            picture(reach, box)
        }
    }

    private func picture(_ reach: ClosedRange<CGFloat>, _ box: CGSize) -> some View {
        let frame = BoldPhotoMath.frame(image: photo.image.size, ends: photo.ends, reach: reach, box: box)
        let found = PhotoMinimum(info: info, minSize: minSize)
        let minimum: PhotoMinimum? = found.flatMap { $0.share <= reach.upperBound ? $0 : nil }
        // Läuft die Linie quer über den stehenden Fisch, steht ihr Schild in zwei Zeilen: So verdeckt es ihn kaum.
        let stacks: Bool = photo.isStanding && (minimum.map { $0.share < 1 } ?? false)
        return ZStack {
            MeasuredPhoto(image: photo.image, ends: photo.ends, height: box.height, minimum: minimum, span: PhotoFrame.spanShares(info),
                          frame: frame, stacksLabel: stacks)
        }
        .frame(width: box.width, height: box.height)
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(HangingFish.spoken(info, minSize: minSize))
    }
}

/// Die große Länge neben dem stehenden Foto; eine Schätzung in zwei Zeilen, damit sie groß bleibt.
struct BoldSideNumber: View {
    let info: LengthInfo

    var body: some View {
        VStack(alignment: .leading, spacing: -10) {
            if let span = info.span {
                let ends = CatchTable.spanText(span)
                BigNumber(number: ends.low + "–", unit: "", size: 54)
                BigNumber(number: ends.high, unit: T("table.cm"), size: 54)
            } else {
                BigNumber(number: LengthLabel(info).number, unit: T("table.cm"), size: 59)
            }
        }
        .padding(.leading, 4)
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(LengthLabel(info).text)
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
