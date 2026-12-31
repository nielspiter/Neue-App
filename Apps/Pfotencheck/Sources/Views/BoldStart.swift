import SwiftUI
import UIKit
import PhotoCore

// Neue Gestaltung von „Start“ (`LookVariant.bold`): das eigene Tierfoto über die ganze Breite, ein Ring an der Stelle und daneben groß,
// wie eine Lupe, das Foto genau dieser Stelle. Fehlt eins von beidem, gilt die bisherige Gestaltung.

/// Was die Lupe zeigt und was daneben steht.
struct BoldSpot {
    /// Das ganze Foto des Tiers.
    let photo: PetLook
    /// Freigestellt; dient nur, wenn Kopf und Stelle nicht zusammen ins Bild passen.
    var cutout: PetLook?
    let point: PhotoPoint
    /// Foto der Stelle. `nil` = nichts offen: Die Lupe vergrößert dann nur das Tierfoto.
    var detail: UIImage?
    let color: Color
    let name: String
    let source: String
    /// Was an der Stelle auffällt, im Wortlaut des gespeicherten Ergebnisses.
    var finding = ""

    /// Ein Befund, kein bloßer Vorschlag.
    var isFinding: Bool { detail != nil }
}

/// Maße der Seite. Vorlage ist das iPhone Air (420 breit); auf kleinen iPhones rückt alles zusammen.
struct BoldStartMetrics: Equatable {
    let isCompact: Bool
    let loupe: CGFloat
    let leastPicture: CGFloat
    let mostPicture: CGFloat
    let captionTop: CGFloat
    let headingTop: CGFloat
    let gap: CGFloat
    let bottom: CGFloat
    /// Ungefähre Bildhöhe, nur um die Seite der Lupe zu wählen.
    let likelyPicture: CGFloat

    init(height: CGFloat, isLarge: Bool) {
        let small: Bool = isLarge || height < 690
        isCompact = small
        loupe = small ? 130 : 184
        leastPicture = isLarge ? 200 : (small ? 150 : 215)
        mostPicture = isLarge ? 200 : 400
        captionTop = small ? 10 : 12
        headingTop = small ? 8 : 12
        gap = small ? 8 : 12
        bottom = small ? 8 : 10
        let free: CGFloat = height - 466
        likelyPicture = min(mostPicture, max(leastPicture, free))
    }

    /// So weit ragt die Lupe unter das Bild.
    var overhang: CGFloat { loupe * BoldStartMath.below }
}

/// Lage von Foto, Ring und Lupe. Reine Rechnung.
enum BoldStartMath {
    struct Place: Equatable {
        var stage: PhotoStage
        var usesCutout: Bool
        var ring: CGPoint
        var loupe: CGPoint
        var diameter: CGFloat
    }

    /// Anteil der Lupe, der unter das Bild ragt (Entwurf: 74 von 184).
    static let below: CGFloat = 0.402
    static let margin: CGFloat = 20
    static let ring: CGFloat = 36
    /// Halbmesser des Rings samt hellem Rand.
    static let ringReach: CGFloat = 21

    /// Das Foto füllt die Fläche; Kopf und Stelle liegen möglichst beide darin. In einer niedrigen Fläche (iPhone SE) wird es dafür etwas
    /// schmaler und rückt an den Rand, die Lupe steht dann auf der freien Seite.
    static func cover(_ anchors: PetAnchors, spot: PhotoPoint, size: CGSize) -> (stage: PhotoStage, fits: Bool) {
        let aspect: CGFloat = max(CGFloat(anchors.aspect), 0.1)
        let full: CGFloat = max(size.width, size.height * aspect)
        let wide: CGRect = focus(anchors, spot: spot, width: full, height: full / aspect)
        var width: CGFloat = full
        var fits: Bool = wide.height <= size.height + 12 && wide.width <= size.width + 12
        if !fits, full <= size.width + 0.5 {
            // Nie schmaler, als das Foto zum Füllen der Höhe braucht: sonst bliebe unten ein leerer Streifen.
            let filling: CGFloat = size.height * aspect / full
            let share: CGFloat = min(1, max(size.height / wide.height, filling))
            if share >= 0.55 {
                width = full * share
                fits = true
            }
        }
        let height: CGFloat = width / aspect
        let at = CGPoint(x: width * CGFloat(spot.x), y: height * CGFloat(spot.y))
        let box: CGRect = focus(anchors, spot: spot, width: width, height: height)
        // Passt nicht beides, bleibt die Stelle im Bild und darüber so viel vom Tier wie möglich.
        let wantedY: CGFloat = fits ? size.height / 2 - box.midY : size.height - 40 - at.y
        let y: CGFloat = min(0, max(size.height - height, wantedY))
        var x: CGFloat = spot.x > 0.5 ? size.width - width : 0
        if width >= size.width {
            let wantedX: CGFloat = size.width / 2 - (fits ? box.midX : at.x)
            x = min(0, max(size.width - width, wantedX))
        }
        return (PhotoStage(frame: CGRect(x: x, y: y, width: width, height: height)), fits)
    }

    /// Kopf und Stelle mit etwas Luft, in den Maßen des gezeigten Fotos.
    private static func focus(_ anchors: PetAnchors, spot: PhotoPoint, width: CGFloat, height: CGFloat) -> CGRect {
        let at = CGPoint(x: width * CGFloat(spot.x), y: height * CGFloat(spot.y))
        let box = CGRect(x: at.x - 30, y: at.y - 30, width: 60, height: 60)
        guard let head = anchors.head?.rect else { return box }
        let face = CGRect(x: width * head.minX, y: height * head.minY, width: width * head.width, height: height * head.height)
        return box.union(face)
    }

    static func loupeCenter(_ size: CGSize, diameter: CGFloat, isRight: Bool) -> CGPoint {
        let radius: CGFloat = diameter / 2
        let x: CGFloat = isRight ? size.width - margin - radius : margin + radius
        return CGPoint(x: x, y: size.height + diameter * below - radius)
    }

    /// Freier Weg zwischen Ring und Lupe.
    static func gap(_ ring: CGPoint, _ loupe: CGPoint, diameter: CGFloat) -> CGFloat {
        let distance: CGFloat = hypot(ring.x - loupe.x, ring.y - loupe.y)
        return distance - diameter / 2 - ringReach
    }

    /// Die Lupe steht rechts. Läge sie dort auf der Stelle oder ganz dicht daran, steht sie links.
    static func isRight(_ anchors: PetAnchors, spot: PhotoPoint, hasCutout: Bool, size: CGSize, diameter: CGFloat) -> Bool {
        let covered = cover(anchors, spot: spot, size: size)
        if !covered.fits && hasCutout { return true }
        let ring: CGPoint = covered.stage.place(spot)
        let right: CGFloat = gap(ring, loupeCenter(size, diameter: diameter, isRight: true), diameter: diameter)
        let left: CGFloat = gap(ring, loupeCenter(size, diameter: diameter, isRight: false), diameter: diameter)
        return right >= 60 || right >= left
    }

    static func place(_ anchors: PetAnchors, spot: PhotoPoint, hasCutout: Bool, size: CGSize, diameter: CGFloat, isRight: Bool) -> Place {
        let widest: CGFloat = min(diameter, size.height * 0.8)
        let covered = cover(anchors, spot: spot, size: size)
        if !covered.fits && hasCutout {
            // Das ganze Tier neben der Lupe: Nur so sind Kopf und Pfote beide zu sehen.
            let free: CGFloat = max(size.width - widest - margin - 28, 80)
            let box = CGRect(x: 16, y: 10, width: free, height: max(size.height - 20, 40))
            let stage = PhotoStage.whole(anchors, isCutout: true, in: box, alignment: .center)
            return Place(stage: stage, usesCutout: true, ring: stage.place(spot), loupe: loupeCenter(size, diameter: widest, isRight: true),
                         diameter: widest)
        }
        let ring: CGPoint = covered.stage.place(spot)
        var best = Place(stage: covered.stage, usesCutout: false, ring: ring, loupe: .zero, diameter: widest)
        for share in [CGFloat(1), 0.85, 0.7] {
            let wide: CGFloat = widest * share
            best.diameter = wide
            best.loupe = loupeCenter(size, diameter: wide, isRight: isRight)
            if gap(ring, best.loupe, diameter: wide) >= 14 { break }
        }
        return best
    }

    /// Lage des vergrößerten Tierfotos in der Lupe: der Punkt in der Mitte, ein knapper halber Kopf in der Breite.
    static func zoomed(_ stage: PhotoStage, anchors: PetAnchors, point: PhotoPoint, side: CGFloat) -> CGRect {
        let base: CGFloat = stage.frame.width
        var width: CGFloat = base * 1.8
        if let head = anchors.head { width = side / max(0.45 * CGFloat(head.width), 0.05) }
        width = min(max(width, base * 1.3), base * 4)
        let height: CGFloat = width / max(CGFloat(anchors.aspect), 0.1)
        // Am Bildrand rückt der Ausschnitt nach innen, statt eine leere Ecke zu zeigen.
        let x: CGFloat = min(0, max(side - width, side / 2 - width * CGFloat(point.x)))
        let y: CGFloat = min(0, max(side - height, side / 2 - height * CGFloat(point.y)))
        return CGRect(x: x, y: y, width: width, height: height)
    }
}

/// Foto, Ring, Linie und Lupe. Die Lupe ragt unten aus der Fläche heraus.
struct BoldStage<Others: View>: View {
    let spot: BoldSpot
    let size: CGSize
    let diameter: CGFloat
    let isRight: Bool
    let onTap: (PhotoPoint) -> Void
    let onOpen: () -> Void
    /// Ringe weiterer offener Stellen.
    @ViewBuilder let others: (BoldStartMath.Place) -> Others

    var body: some View {
        let place = BoldStartMath.place(spot.photo.anchors, spot: spot.point, hasCutout: spot.cutout != nil, size: size, diameter: diameter,
                                        isRight: isRight)
        ZStack(alignment: .topLeading) {
            picture(place)
            line(place)
            others(place)
            SpotRing(color: spot.color, diameter: BoldStartMath.ring, width: spot.isFinding ? 4.5 : 3)
                .position(place.ring)
                .allowsHitTesting(false)
            if !spot.isFinding { tag(place) }
            Button(action: onOpen) { loupe(place) }
                .buttonStyle(.plain)
                .position(place.loupe)
                // Dasselbe steht in Worten daneben.
                .accessibilityHidden(true)
        }
        .frame(width: size.width, height: size.height, alignment: .topLeading)
    }

    @ViewBuilder
    private func picture(_ place: BoldStartMath.Place) -> some View {
        let look: PetLook = place.usesCutout ? spot.cutout ?? spot.photo : spot.photo
        PetPhoto(look: look, stage: place.stage, onTap: onTap)
            .frame(width: size.width, height: size.height)
            .background(StageBackdrop())
            .clipped()
            .contentShape(Rectangle())
    }

    /// Vom Rand des Rings bis unter die Lupe.
    private func line(_ place: BoldStartMath.Place) -> some View {
        let dx: CGFloat = place.loupe.x - place.ring.x
        let dy: CGFloat = place.loupe.y - place.ring.y
        let length: CGFloat = max(hypot(dx, dy), 1)
        let start = CGPoint(x: place.ring.x + dx / length * 17, y: place.ring.y + dy / length * 17)
        let path = Path { path in
            path.move(to: start)
            path.addLine(to: place.loupe)
        }
        let width: CGFloat = spot.isFinding ? 3 : 2
        return ZStack {
            path.stroke(Palette.rim, lineWidth: width + 4)
            path.stroke(spot.color, lineWidth: width)
        }
        .allowsHitTesting(false)
        .accessibilityHidden(true)
    }

    private func loupe(_ place: BoldStartMath.Place) -> some View {
        let inner: CGFloat = place.diameter - (spot.isFinding ? 22 : 16)
        return ZStack {
            Circle().fill(Palette.page)
            Circle().fill(spot.color).padding(4)
            // Durchsichtige Ränder eines freigestellten Fotos sollen nicht in der Ringfarbe erscheinen.
            Circle().fill(Palette.field).frame(width: inner, height: inner)
            loupeImage(place, inner)
                .frame(width: inner, height: inner)
                .clipShape(Circle())
        }
        .frame(width: place.diameter, height: place.diameter)
        .contentShape(Circle())
    }

    @ViewBuilder
    private func loupeImage(_ place: BoldStartMath.Place, _ side: CGFloat) -> some View {
        if let detail = spot.detail {
            Image(uiImage: detail).resizable().scaledToFill()
        } else {
            let frame: CGRect = BoldStartMath.zoomed(place.stage, anchors: spot.photo.anchors, point: spot.point, side: side)
            Color.clear.overlay(alignment: .topLeading) {
                Image(uiImage: spot.photo.image).resizable()
                    .frame(width: frame.width, height: frame.height)
                    .offset(x: frame.minX, y: frame.minY)
            }
        }
    }

    /// „Als Nächstes“ am Ring: ein Vorschlag, kein Befund.
    private func tag(_ place: BoldStartMath.Place) -> some View {
        let isAbove: Bool = place.ring.y >= 52
        let y: CGFloat = place.ring.y + (isAbove ? -38 : 38)
        let x: CGFloat = min(max(place.ring.x, 78), max(size.width - 78, 78))
        return Text(T("home.next"))
            .font(AppFont.text(.footnote, .semibold))
            .foregroundStyle(Palette.ink)
            .lineLimit(1)
            .minimumScaleFactor(0.7)
            .padding(.horizontal, 11)
            .padding(.vertical, 5)
            .background(Palette.page, in: Capsule())
            .frame(maxWidth: 148)
            .dynamicTypeSize(...DynamicTypeSize.xLarge)
            .position(x: x, y: y)
            .allowsHitTesting(false)
            .accessibilityHidden(true)
    }
}

/// Neben der Lupe: welche Stelle, von wann das Foto ist und was daran auffällt.
struct BoldCaption: View {
    let spot: BoldSpot

    var body: some View {
        VStack(alignment: .leading, spacing: 1) {
            Text(spot.name).font(AppFont.strong).foregroundStyle(Palette.ink)
            Text(spot.source).font(AppFont.small).foregroundStyle(Palette.muted)
            if !spot.finding.isEmpty {
                Text(spot.finding).font(AppFont.small).foregroundStyle(Palette.ink).padding(.top, 3)
            }
        }
        .multilineTextAlignment(.leading)
        .fixedSize(horizontal: false, vertical: true)
        .frame(maxWidth: .infinity, alignment: .leading)
        .contentShape(Rectangle())
    }
}
