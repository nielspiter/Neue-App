import SwiftUI
import UIKit
import PhotoCore

/// Das Fangfoto der neuen Gestaltung: über die volle Breite wie auf der bisherigen Karte, aber höher und so nah am Fisch, dass er fast bis an
/// die Ränder reicht. Fisch, Schätzspanne und Schonmaß sind immer ganz im Bild. Reine Rechnung, getestet.
enum BoldPhotoMath {
    /// Niedriger wird das Foto nie; reicht der Platz dann nicht, rollt die Seite.
    static let least: CGFloat = 200
    /// Auf dem kleinsten iPhone gibt es weiter nach, damit Gewässer und Verbleib über den beiden Knöpfen stehen.
    static let leastSmall: CGFloat = 170
    /// Eine Schätzung ist noch kein Ergebnis: Das Foto ist flacher, der nächste Schritt darunter führt.
    static let guessed: CGFloat = 240

    static func lowest(_ screen: CGSize) -> CGFloat { screen.height < 700 ? leastSmall : least }

    /// Luft zwischen dem Maul und dem Bildrand.
    static let lead: CGFloat = 12
    /// Luft hinter dem Schwanzende; liegt die Linie des Schonmaßes dahinter, deutlich mehr, damit sie nicht am Bildrand untergeht.
    static let trail: CGFloat = 16
    static let lineTrail: CGFloat = 48

    /// Was zu sehen sein muss, vom Maul (0) über das Schwanzende (1) bis `last`, und wie viel Luft dahinter bleibt.
    struct Reach: Equatable {
        var last: CGFloat = 1
        var trail: CGFloat = BoldPhotoMath.trail
    }

    static func isLying(image: CGSize, ends: FishEnds) -> Bool {
        abs(CGFloat(ends.tailX - ends.mouthX)) * image.width >= abs(CGFloat(ends.tailY - ends.mouthY)) * image.height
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

    /// Der ganze Fisch, dazu Schonmaß und oberes Ende der Schätzung, soweit das Foto dort hinreicht.
    static func reach(_ ends: FishEnds, minimum: CGFloat?, span: ClosedRange<CGFloat>?) -> Reach {
        var reach = Reach()
        if let end = span?.upperBound, end > 1, isInside(ends, end) { reach.last = end }
        if let minimum, minimum > 1, isInside(ends, minimum) {
            reach.last = max(reach.last, minimum)
            reach.trail = lineTrail
        }
        return reach
    }

    /// Anteil der Bildbreite, den `reach` braucht.
    private static func part(_ ends: FishEnds, _ reach: Reach) -> CGFloat {
        max(abs(spot(ends, reach.last).x - spot(ends, 0).x), 0.01)
    }

    /// Übliche Höhe, wenn darunter genug Platz ist: höchstens so hoch, dass Maul und letzte Linie noch in die Breite passen.
    static func usual(image: CGSize, ends: FishEnds, reach: Reach, screen: CGSize, isGuess: Bool = false) -> CGFloat {
        guard image.width > 0 else { return lowest(screen) }
        let widest: CGFloat = (screen.width - lead - reach.trail) / part(ends, reach)
        let most: CGFloat = isGuess ? guessed : screen.height * 0.42
        return max(min(most, widest * image.height / image.width), lowest(screen))
    }

    /// Lage des ganzen Bilds hinter der Fläche `box`: Es füllt sie, und der Fisch ist darin so groß wie möglich.
    static func frame(image: CGSize, ends: FishEnds, reach: Reach, box: CGSize) -> CGRect {
        guard image.width > 0, image.height > 0 else { return CGRect(origin: .zero, size: box) }
        let room: CGFloat = box.width - lead - reach.trail
        let long: CGFloat = part(ends, reach) * image.width
        let cover = max(box.width / image.width, box.height / image.height)
        let scale = max(cover, min(room / long, cover * 1.6))
        let size = CGSize(width: image.width * scale, height: image.height * scale)
        let first = spot(ends, 0), last = spot(ends, reach.last)
        // Was nach `lead` und `trail` übrig ist, verteilt sich gleich auf beide Seiten. Schaut der Fisch nach rechts, tauschen sie die Seite.
        let rest: CGFloat = (room - long * scale) / 2
        let left: CGFloat = (first.x <= last.x ? lead : reach.trail) + rest
        let x = min(max(left - min(first.x, last.x) * size.width, box.width - size.width), 0)
        let middle: CGFloat = (first.y + last.y) / 2
        let y = min(max(box.height / 2 - middle * size.height, box.height - size.height), 0)
        return CGRect(origin: CGPoint(x: x, y: y), size: size)
    }

    static func point(_ ends: FishEnds, _ share: CGFloat, in frame: CGRect) -> CGPoint {
        let part = spot(ends, share)
        return CGPoint(x: frame.minX + part.x * frame.width, y: frame.minY + part.y * frame.height)
    }

    /// Liegt der Fisch, und passt alles auch dann noch ins Foto, wenn es am niedrigsten ist? Sonst bleibt die bisherige Karte.
    static func fits(image: CGSize, ends: FishEnds, reach: Reach, screen: CGSize) -> Bool {
        guard image.width > 0, image.height > 0, isLying(image: image, ends: ends) else { return false }
        let area = CGSize(width: screen.width, height: lowest(screen))
        let whole = frame(image: image, ends: ends, reach: reach, box: area)
        let visible = CGRect(origin: .zero, size: area).insetBy(dx: 3, dy: 3)
        return [0, 1, reach.last].allSatisfy { visible.contains(point(ends, $0, in: whole)) }
    }

    /// Der Fisch mit Schonmaß und Schätzung; passt das zusammen nicht, nur der Fisch. `nil` = die bisherige Karte zeigen.
    static func shown(image: CGSize, ends: FishEnds, info: LengthInfo, minSize: Double, screen: CGSize) -> Reach? {
        let wanted = reach(ends, minimum: PhotoMinimum(info: info, minSize: minSize)?.share, span: PhotoFrame.spanShares(info))
        if fits(image: image, ends: ends, reach: wanted, screen: screen) { return wanted }
        return fits(image: image, ends: ends, reach: Reach(), screen: screen) ? Reach() : nil
    }
}

/// Das Foto mit Endstrichen, Schonmaß und Schätzspanne über die volle Breite. Es ist so hoch, dass die Worte darunter (`below`) ganz über
/// den festen Knöpfen stehen.
struct BoldHero: View {
    @Environment(\.fangFold) private var fold
    let image: UIImage
    let ends: FishEnds
    let reach: BoldPhotoMath.Reach
    let info: LengthInfo
    let minSize: Double
    let below: CGFloat

    var body: some View {
        let screen = FangScreen.bounds.size
        let usual = BoldPhotoMath.usual(image: image.size, ends: ends, reach: reach, screen: screen, isGuess: info.span != nil)
        let height = FangFold.photo(usual: usual, least: BoldPhotoMath.lowest(screen), below: below, fold: fold)
        let frame = BoldPhotoMath.frame(image: image.size, ends: ends, reach: reach, box: CGSize(width: screen.width, height: height))
        // Das Foto selbst ist stumm, darum trägt die Hülle die Ansage.
        ZStack {
            MeasuredPhoto(image: image, ends: ends, height: height, minimum: PhotoMinimum(info: info, minSize: minSize),
                          span: PhotoFrame.spanShares(info), frame: frame, isBold: true)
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
