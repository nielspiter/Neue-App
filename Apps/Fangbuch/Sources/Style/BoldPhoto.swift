import SwiftUI
import UIKit
import PhotoCore

/// Das Fangfoto der neuen Gestaltung: über die volle Breite wie auf der bisherigen Karte, aber höher und so nah am Fisch, dass er fast bis an
/// die Ränder reicht. Der Fisch ist immer ganz im Bild. Reine Rechnung, getestet.
enum BoldPhotoMath {
    /// Niedriger wird das Foto nie; reicht der Platz dann nicht, rollt die Seite.
    static let least: CGFloat = 200
    /// Auf dem kleinsten iPhone gibt es weiter nach, damit Gewässer und Verbleib über den beiden Knöpfen stehen.
    static let leastSmall: CGFloat = 156
    /// Bei einer Schätzung höchstens so hoch, wo der Platz reicht: Darunter führt der nächste Schritt.
    static let guessed: CGFloat = 298

    static func lowest(_ screen: CGSize) -> CGFloat { screen.height < 700 ? leastSmall : least }

    /// Luft zwischen dem Maul und dem Bildrand, hinter dem Schwanzende etwas mehr.
    static let lead: CGFloat = 12
    static let trail: CGFloat = 16

    static func isLying(image: CGSize, ends: FishEnds) -> Bool {
        abs(CGFloat(ends.tailX - ends.mouthX)) * image.width >= abs(CGFloat(ends.tailY - ends.mouthY)) * image.height
    }

    /// Anteil der Bildbreite, den der Fisch braucht.
    private static func part(_ ends: FishEnds) -> CGFloat { max(abs(CGFloat(ends.tailX - ends.mouthX)), 0.01) }

    /// Übliche Höhe, wenn darunter genug Platz ist: höchstens so hoch, dass Maul und Schwanzende noch in die Breite passen.
    static func usual(image: CGSize, ends: FishEnds, screen: CGSize, isGuess: Bool = false) -> CGFloat {
        guard image.width > 0 else { return lowest(screen) }
        let widest: CGFloat = (screen.width - lead - trail) / part(ends)
        let share: CGFloat = screen.height * 0.42
        let most: CGFloat = isGuess ? min(guessed, share) : share
        return max(min(most, widest * image.height / image.width), lowest(screen))
    }

    /// Lage des ganzen Bilds hinter der Fläche `box`: Es füllt sie, und der Fisch ist darin so groß wie möglich.
    static func frame(image: CGSize, ends: FishEnds, box: CGSize) -> CGRect {
        guard image.width > 0, image.height > 0 else { return CGRect(origin: .zero, size: box) }
        let room: CGFloat = box.width - lead - trail
        let long: CGFloat = part(ends) * image.width
        let cover = max(box.width / image.width, box.height / image.height)
        let scale = max(cover, min(room / long, cover * 1.6))
        let size = CGSize(width: image.width * scale, height: image.height * scale)
        // Was nach `lead` und `trail` übrig ist, verteilt sich gleich auf beide Seiten. Schaut der Fisch nach rechts, tauschen sie die Seite.
        let rest: CGFloat = (room - long * scale) / 2
        let left: CGFloat = (ends.mouthX <= ends.tailX ? lead : trail) + rest
        let first: CGFloat = CGFloat(min(ends.mouthX, ends.tailX)) * size.width
        let x = min(max(left - first, box.width - size.width), 0)
        let middle: CGFloat = CGFloat(ends.mouthY + ends.tailY) / 2
        let y = min(max(box.height / 2 - middle * size.height, box.height - size.height), 0)
        return CGRect(origin: CGPoint(x: x, y: y), size: size)
    }

    /// Maul und Schwanzende auf dem Bildschirm.
    static func points(_ ends: FishEnds, in frame: CGRect) -> [CGPoint] {
        let parts: [(x: Double, y: Double)] = [(ends.mouthX, ends.mouthY), (ends.tailX, ends.tailY)]
        return parts.map { CGPoint(x: frame.minX + CGFloat($0.x) * frame.width, y: frame.minY + CGFloat($0.y) * frame.height) }
    }

    /// Liegt der Fisch, und passt er auch dann noch ins Foto, wenn es am niedrigsten ist? Sonst bleibt die bisherige Karte.
    static func fits(image: CGSize, ends: FishEnds, screen: CGSize) -> Bool {
        guard image.width > 0, image.height > 0, isLying(image: image, ends: ends) else { return false }
        let area = CGSize(width: screen.width, height: lowest(screen))
        let whole = frame(image: image, ends: ends, box: area)
        let visible = CGRect(origin: .zero, size: area).insetBy(dx: 3, dy: 3)
        return points(ends, in: whole).allSatisfy { visible.contains($0) }
    }
}

/// Das Foto über die volle Breite, nur mit den Strichen an Maul und Schwanzende, unter dem Fisch verbunden: Dort ist gemessen. Das Schonmaß steht in Worten in der
/// Antwort darüber. Es ist so hoch, dass die Worte darunter (`below`) ganz über den festen Knöpfen stehen.
struct BoldHero: View {
    @Environment(\.fangFold) private var fold
    let image: UIImage
    let ends: FishEnds
    let info: LengthInfo
    let minSize: Double
    /// So weit unter dem Fisch verbindet eine feine Linie beide Striche (`PhotoFrame.joinShare`).
    let join: CGFloat
    let below: CGFloat

    var body: some View {
        let screen = FangScreen.bounds.size
        let usual = BoldPhotoMath.usual(image: image.size, ends: ends, screen: screen, isGuess: info.span != nil)
        let height = FangFold.photo(usual: usual, least: BoldPhotoMath.lowest(screen), below: below, fold: fold)
        let frame = BoldPhotoMath.frame(image: image.size, ends: ends, box: CGSize(width: screen.width, height: height))
        // Das Foto selbst ist stumm, darum trägt die Hülle die Ansage.
        ZStack {
            MeasuredPhoto(image: image, ends: ends, height: height, frame: frame, join: join)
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
