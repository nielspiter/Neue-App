import SwiftUI
import UIKit
import PhotoCore

/// Ein Kringel mit dem Tag des Fotos, auf dem er gezogen wurde.
struct DatedRing: Equatable {
    var outline: Outline
    var day: String
    var isNewest: Bool
}

/// Welche Kringel zusammen auf das neueste Foto gehören.
enum RingPick {
    /// Der neueste Kringel und davor der, auf dem das Urteil beruht (`base`, siehe `Spot.strictest`): So passen Satz und Bild zusammen.
    /// Ein Kringel auf anderem Ausschnitt gehört nicht an dieselbe Stelle der Wand und fehlt. Ohne Kringel auf dem neuesten Foto leer.
    /// `isSame`: Das Urteil heißt „gleich groß“. Dann sagt ein Kringel alles; zwei verschobene Linien sähen nach einem Unterschied aus.
    static func rings(_ timeline: [SpotCheck], base: SpotCheck?, isSame: Bool = false) -> [DatedRing] {
        guard let latest = timeline.last, let now = latest.outline, now.isUsable else { return [] }
        let newest = DatedRing(outline: now, day: ComparePhoto.day(latest), isNewest: true)
        guard !isSame, let base, base.id != latest.id, let old = base.outline, old.isComparable(to: now) else { return [newest] }
        return [DatedRing(outline: old, day: ComparePhoto.day(base), isNewest: false), newest]
    }
}

/// Lage des Fotos: Alle Kringel sind ganz und groß zu sehen, mit Luft unter der Uhr.
struct RingPlan {
    /// Lage des ganzen Fotos; es ist meist größer als die Fläche.
    let photo: CGRect

    private static let side: CGFloat = 14
    /// Ein großer Fleck wird höchstens auf das 1,8-Fache herangeholt.
    private static let zoom: CGFloat = 1.8
    /// Ein kleiner bis auf das 2,8-Fache, damit nicht fast nur leere Wand zu sehen ist; er füllt dann höchstens diesen Teil des Platzes.
    private static let closeZoom: CGFloat = 2.8
    private static let closeShare: CGFloat = 0.74

    /// - Parameter top: Höhe unter Uhr und Akku.
    init(image: CGSize, frame: CGSize, top: CGFloat, rings: [DatedRing]) {
        guard !rings.isEmpty, image.width > 0, image.height > 0, frame.width > 0, frame.height > 0 else {
            self.photo = PhotoFit.wall(image: image, frame: frame, focus: nil)
            return
        }
        let focus: CGRect = rings.dropFirst().reduce(rings[0].outline.bounds) { $0.union($1.outline.bounds) }
        self.photo = Self.place(image: image, frame: frame, top: top, focus: focus)
    }

    /// Foto so, dass alle Kringel ganz und mit Luft unter der Uhr zu sehen sind, in der Mitte der Fläche.
    private static func place(image: CGSize, frame: CGSize, top: CGFloat, focus: CGRect) -> CGRect {
        // Klarer Abstand zur Statusleiste: Auf dem iPhone SE stieß der Kringel sonst fast an die Uhr.
        let above: CGFloat = top + 30, below: CGFloat = 20
        let fill: CGFloat = max(frame.width / image.width, frame.height / image.height)
        let wide: CGFloat = max(0.001, focus.width * image.width), tall: CGFloat = max(0.001, focus.height * image.height)
        let byWidth: CGFloat = max(60, frame.width - 2 * side) / wide
        let byHeight: CGFloat = max(60, frame.height - above - below) / tall
        let close: CGFloat = min(fill * closeZoom, min(byWidth, byHeight) * closeShare)
        var scale: CGFloat = min(byWidth, byHeight, max(fill * zoom, close))
        // Kleiner als die Fläche wird das Foto nur, wenn der Kringel sonst auch ohne Luft ringsum nicht ganz zu sehen wäre.
        if scale < fill {
            let byTightHeight: CGFloat = max(byHeight, (frame.height - top - 16) / tall)
            scale = min(fill, byWidth, byTightHeight)
        }
        let size = CGSize(width: image.width * scale, height: image.height * scale)
        let half: CGFloat = wide * scale / 2
        let lowX: CGFloat = side + half
        let highX: CGFloat = max(lowX, frame.width - side - half)
        let middleX: CGFloat = min(max(frame.width / 2, lowX), highX)
        // Ist es eng, geht die Luft oben zuerst weg, nicht die Linie unten.
        let lowest: CGFloat = frame.height - 8 - tall * scale / 2
        let middleY: CGFloat = min(above + (frame.height - above - below) / 2, lowest)
        let x: CGFloat = shift(middleX - focus.midX * size.width, length: size.width, available: frame.width)
        let y: CGFloat = shift(middleY - focus.midY * size.height, length: size.height, available: frame.height)
        return CGRect(x: x, y: y, width: size.width, height: size.height)
    }

    /// Ist das Foto größer als die Fläche, bleibt kein Rand frei; ist es kleiner, bleibt es ganz in ihr.
    private static func shift(_ wanted: CGFloat, length: CGFloat, available: CGFloat) -> CGFloat {
        let low: CGFloat = min(0, available - length), high: CGFloat = max(0, available - length)
        return min(max(wanted, low), high)
    }
}

/// Neue Gestaltung: das neueste Foto bis unter die Uhr, darauf der Kringel von heute und gestrichelt der letzte Vergleich.
/// Kein Text auf dem Foto: Den Tag des gestrichelten Kringels nennt der Satz darunter, mit demselben Strich davor.
struct RingPicture: View {
    @Environment(\.colorScheme) private var scheme
    let image: UIImage
    let rings: [DatedRing]
    var top: CGFloat = 0

    var body: some View {
        GeometryReader { geo in
            let plan = RingPlan(image: image.size, frame: geo.size, top: top, rings: rings)
            ZStack(alignment: .topLeading) {
                Style.soft
                if !PhotoFit.covers(plan.photo, geo.size) { PhotoBackdrop(image: image, size: geo.size) }
                Image(uiImage: image).resizable()
                    .frame(width: plan.photo.width, height: plan.photo.height)
                    .offset(x: plan.photo.minX, y: plan.photo.minY)
                // Wie bisher: im Dunkeln das ganze Foto etwas dunkler, damit eine weiße Wand nicht blendet.
                if scheme == .dark { Color.black.opacity(0.2) }
                // Die gestrichelte Linie liegt oben: Fast gleiche Kringel verdecken sich sonst.
                ForEach(rings.indices.reversed(), id: \.self) { index in line(rings[index], photo: plan.photo) }
            }
            .frame(width: geo.size.width, height: geo.size.height, alignment: .topLeading)
            .clipped()
        }
        .accessibilityHidden(true)
    }

    @ViewBuilder private func line(_ ring: DatedRing, photo: CGRect) -> some View {
        if ring.isNewest {
            KringelLine(outline: ring.outline, photo: photo, width: 5)
        } else {
            let path = ring.outline.path(in: photo)
            path.stroke(Color.white, lineWidth: 5)
            path.stroke(Style.kringelOld, style: StrokeStyle(lineWidth: 3, dash: [8, 5]))
        }
    }
}
