import SwiftUI
import UIKit
import PhotoCore

/// Das Fangfoto der neuen Gestaltung: randlos bis unter die Statusleiste und so nah am Fisch, dass er fast bis an die Ränder reicht. Der Fisch ist
/// immer ganz im Bild, auch unter dem Schließen-Knopf. Reine Rechnung, getestet.
enum BoldPhotoMath {
    /// Niedriger wird das Foto nie; reicht der Platz dann nicht, rollt die Seite.
    static let least: CGFloat = 226
    /// Auf dem kleinsten iPhone ist die Statusleiste niedriger, da reicht weniger.
    static let leastSmall: CGFloat = 176
    /// Höchstens dieser Teil des Bildschirms.
    static let share: CGFloat = 0.4

    static func lowest(_ screen: CGSize) -> CGFloat { screen.height < 700 ? leastSmall : least }

    /// Luft zwischen dem Maul und dem Bildrand, hinter dem Schwanzende etwas mehr.
    static let lead: CGFloat = 12
    static let trail: CGFloat = 16

    static func isLying(image: CGSize, ends: FishEnds) -> Bool {
        abs(CGFloat(ends.tailX - ends.mouthX)) * image.width >= abs(CGFloat(ends.tailY - ends.mouthY)) * image.height
    }

    /// Anteil der Bildbreite, den der Fisch braucht.
    private static func part(_ ends: FishEnds) -> CGFloat { max(abs(CGFloat(ends.tailX - ends.mouthX)), 0.01) }

    /// Übliche Höhe, wenn darunter genug Platz ist: höchstens so hoch, dass Maul und Schwanzende noch in die Breite passen. Ohne bekannte
    /// Enden so hoch wie das ganze Foto.
    static func usual(image: CGSize, ends: FishEnds?, screen: CGSize) -> CGFloat {
        guard image.width > 0 else { return lowest(screen) }
        let widest: CGFloat = ends.map { (screen.width - lead - trail) / part($0) } ?? screen.width
        return max(min(screen.height * share, widest * image.height / image.width), lowest(screen))
    }

    /// Lage des ganzen Bilds hinter der Fläche `box`: Es füllt sie, und der Fisch ist darin so groß wie möglich. `top` = Höhe der
    /// Statusleiste; der Fisch liegt in der Mitte der Fläche darunter, soweit das Bild reicht.
    static func frame(image: CGSize, ends: FishEnds, box: CGSize, top: CGFloat = 0) -> CGRect {
        guard image.width > 0, image.height > 0 else { return CGRect(origin: .zero, size: box) }
        let room: CGFloat = box.width - lead - trail
        let long: CGFloat = part(ends) * image.width
        let cover: CGFloat = max(box.width / image.width, box.height / image.height)
        let scale: CGFloat = max(cover, min(room / long, cover * 1.6))
        let size = CGSize(width: image.width * scale, height: image.height * scale)
        // Was nach `lead` und `trail` übrig ist, verteilt sich gleich auf beide Seiten. Schaut der Fisch nach rechts, tauschen sie die Seite.
        let rest: CGFloat = (room - long * scale) / 2
        let left: CGFloat = (ends.mouthX <= ends.tailX ? lead : trail) + rest
        let first: CGFloat = CGFloat(min(ends.mouthX, ends.tailX)) * size.width
        let x: CGFloat = min(max(left - first, box.width - size.width), 0)
        let middle: CGFloat = CGFloat(ends.mouthY + ends.tailY) / 2
        let y: CGFloat = min(max((top + box.height) / 2 - middle * size.height, box.height - size.height), 0)
        return CGRect(origin: CGPoint(x: x, y: y), size: size)
    }

    /// Maul und Schwanzende auf dem Bildschirm.
    static func points(_ ends: FishEnds, in frame: CGRect) -> [CGPoint] {
        let parts: [(x: Double, y: Double)] = [(ends.mouthX, ends.mouthY), (ends.tailX, ends.tailY)]
        return parts.map { CGPoint(x: frame.minX + CGFloat($0.x) * frame.width, y: frame.minY + CGFloat($0.y) * frame.height) }
    }

    /// Liegt der Fisch, und passt er auch dann noch ins Foto, wenn es am niedrigsten ist? Sonst steht das ganze Foto da, nichts ist abgeschnitten.
    static func fits(image: CGSize, ends: FishEnds, screen: CGSize, top: CGFloat = 0) -> Bool {
        guard image.width > 0, image.height > 0, isLying(image: image, ends: ends) else { return false }
        let area = CGSize(width: screen.width, height: lowest(screen))
        let whole = frame(image: image, ends: ends, box: area, top: top)
        let visible = CGRect(origin: .zero, size: area).insetBy(dx: 3, dy: 3)
        return points(ends, in: whole).allSatisfy { visible.contains($0) }
    }
}

/// Das Foto der Fangkarte, oben mit sanftem dunklen Verlauf für Uhr und Knopf. Es ist so hoch, dass die Worte darunter
/// (`below`) ganz über den festen Knöpfen stehen.
struct BoldHero: View {
    @Environment(\.fangFold) private var fold
    let image: UIImage
    let ends: FishEnds?
    let info: LengthInfo
    let minSize: Double
    /// Höhe der Statusleiste, unter die das Foto reicht.
    let top: CGFloat
    let below: CGFloat
    /// Striche an Maul und Schwanzende, verbunden durch eine feine Linie; `nil` = keine.
    var join: CGFloat? = nil
    /// Ist das Foto oben aus dem Bild gerollt?
    @Binding var isGone: Bool

    var body: some View {
        let screen: CGSize = FangScreen.bounds.size
        let fish: FishEnds? = ends.flatMap { BoldPhotoMath.fits(image: image.size, ends: $0, screen: screen, top: top) ? $0 : nil }
        let usual: CGFloat = BoldPhotoMath.usual(image: image.size, ends: fish, screen: screen)
        let height: CGFloat = FangFold.photo(usual: usual, least: BoldPhotoMath.lowest(screen), below: below, fold: fold)
        let box = CGSize(width: screen.width, height: height)
        ZStack(alignment: .topLeading) {
            if let fish { close(fish, box) } else { whole(box) }
            // Nur unter Uhr und Knopf; steht das Foto unter den Worten, braucht es keinen Verlauf.
            if top > 0 {
                LinearGradient(colors: [Color.black.opacity(0.5), Color.black.opacity(0)], startPoint: .top, endPoint: .bottom)
                    .frame(width: box.width, height: max(top + 36, 64))
            }
        }
        .frame(width: box.width, height: box.height, alignment: .topLeading)
        .clipped()
        .allowsHitTesting(false)
        .background { watch }
        // Das Foto selbst ist stumm, darum trägt die Hülle die Ansage.
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(HangingFish.spoken(info, minSize: minSize))
    }

    private var watch: some View {
        GeometryReader { geo in
            let gone: Bool = geo.frame(in: .named(FangFold.space)).maxY < top + 12
            Color.clear
                .onAppear { isGone = gone }
                .onChange(of: gone) { _, new in isGone = new }
        }
    }

    private func close(_ fish: FishEnds, _ box: CGSize) -> some View {
        let frame: CGRect = BoldPhotoMath.frame(image: image.size, ends: fish, box: box, top: top)
        return ZStack(alignment: .topLeading) {
            Image(uiImage: image)
                .resizable()
                .interpolation(.high)
                .frame(width: frame.width, height: frame.height)
                .offset(x: frame.minX, y: frame.minY)
            if let join {
                EndMarks(ends: fish, rect: frame, join: join).frame(width: box.width, height: box.height)
            }
        }
        .frame(width: box.width, height: box.height, alignment: .topLeading)
    }

    /// Wo der Fisch im Foto liegt, ist nicht bekannt: Dann ist das ganze Foto zu sehen, daneben füllt es sich selbst unscharf auf.
    private func whole(_ box: CGSize) -> some View {
        ZStack {
            Image(uiImage: image)
                .resizable()
                .scaledToFill()
                .frame(width: box.width, height: box.height)
                .blur(radius: 24)
                .overlay(Color.black.opacity(0.25))
            Image(uiImage: image)
                .resizable()
                .interpolation(.high)
                .scaledToFit()
                .frame(width: box.width, height: box.height)
        }
        .frame(width: box.width, height: box.height)
        .clipped()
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
