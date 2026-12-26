import SwiftUI
import UIKit
import PhotoCore

/// Bild des Tiers mit seinen Punkten, bereit zum Zeichnen.
struct PetLook {
    let image: UIImage
    let isCutout: Bool
    let anchors: PetAnchors

    init(image: UIImage, isCutout: Bool, anchors: PetAnchors) {
        self.image = image
        self.isCutout = isCutout
        self.anchors = anchors
    }

    init?(_ pet: Pet?) {
        guard let pet, let anchors = pet.anchors else { return nil }
        if let cut = PictureCache.image(pet.portraitID + ".cut", data: { pet.cutout }) {
            self.init(image: cut, isCutout: true, anchors: anchors)
        } else if let photo = PictureCache.image(pet.portraitID, data: { pet.portrait }) {
            self.init(image: photo, isCutout: false, anchors: anchors)
        } else {
            return nil
        }
    }

    init?(_ portrait: Portrait) {
        if let cut = portrait.cutout.flatMap({ UIImage(data: $0) }) {
            self.init(image: cut, isCutout: true, anchors: portrait.anchors)
        } else if let photo = UIImage(data: portrait.photo) {
            self.init(image: photo, isCutout: false, anchors: portrait.anchors)
        } else {
            return nil
        }
    }
}

/// Entpackte Bilder, damit beim Zeichnen nicht jedes Mal neu entpackt wird. Jedes Foto hat eine eigene Kennung.
enum PictureCache {
    private static let store = NSCache<NSString, UIImage>()

    static func image(_ key: String, data: () -> Data?) -> UIImage? {
        if let known = store.object(forKey: key as NSString) { return known }
        guard let image = data().flatMap({ UIImage(data: $0) }) else { return nil }
        store.setObject(image, forKey: key as NSString)
        return image
    }

    static func photo(_ check: HealthCheck) -> UIImage? { image("check." + check.id.uuidString) { check.photo } }
    static func clear() { store.removeAllObjects() }
}

/// Wo das Foto auf der Seite liegt. Rechnet Punkte des Fotos in Punkte der Seite um und zurück.
struct PhotoStage: Equatable {
    /// Lage des ganzen Fotos; darf über den sichtbaren Teil hinausgehen.
    var frame: CGRect
    /// Sichtbarer Teil bei einem Foto ohne Ausschnitt (Radius 24); `nil` = freigestellt, nichts abschneiden.
    var clip: CGRect?

    func place(_ point: PhotoPoint) -> CGPoint {
        CGPoint(x: frame.minX + frame.width * CGFloat(point.x), y: frame.minY + frame.height * CGFloat(point.y))
    }

    func point(_ place: CGPoint) -> PhotoPoint {
        PhotoPoint(x: Double((place.x - frame.minX) / max(frame.width, 1)), y: Double((place.y - frame.minY) / max(frame.height, 1)))
    }

    /// Ringe wachsen mit dem Tier: Auf einem kleinen Tier sind sie kleiner, sonst verdeckt der Ring am Maul das ganze Maul.
    func ringScale(_ anchors: PetAnchors) -> CGFloat {
        let tall: CGFloat = frame.height * CGFloat(anchors.subject.height)
        return min(1, max(0.55, tall / 560))
    }

    /// Kopf groß: füllt drei Viertel der Breite, der Körper läuft unten aus dem Feld. `below`: So hoch reicht der Knopf oben rechts, darunter beginnt der Kopf.
    static func head(_ anchors: PetAnchors, isCutout: Bool, in size: CGSize, below: CGFloat = 0) -> PhotoStage {
        let head: CGRect = anchors.face.rect, subject: CGRect = anchors.subject.rect
        let aspect = CGFloat(anchors.aspect)
        guard isCutout else {
            let top: CGFloat = min(60, size.height * 0.16)
            let clip = CGRect(x: 24, y: top, width: size.width - 48, height: size.height - top - 16)
            return cover(clip, box: anchors.face, aspect: anchors.aspect)
        }
        let wanted: CGFloat = min(size.width * 0.738, size.height * 0.66) / max(head.width, 0.02)
        let tallest: CGFloat = size.height * 0.6 / max(head.height, 0.02) * aspect
        let width: CGFloat = min(wanted, tallest)
        let height: CGFloat = width / aspect
        let x: CGFloat = size.width * 0.605 - width * head.midX
        // Reicht der Körper nicht bis zum unteren Rand, rückt das Tier nach unten: Es soll nie in der Luft hängen.
        let y: CGFloat = max(max(size.height * 0.152, below) - height * head.minY, size.height - height * subject.maxY)
        return PhotoStage(frame: CGRect(x: x, y: y, width: width, height: height))
    }

    /// Ganzes Tier so groß wie möglich in den Rahmen, unten bündig.
    static func whole(_ anchors: PetAnchors, isCutout: Bool, in box: CGRect, alignment: HorizontalAlignment = .trailing) -> PhotoStage {
        let subject: CGRect = isCutout ? anchors.subject.rect : PhotoBox.full.rect
        let aspect = CGFloat(anchors.aspect)
        let width: CGFloat = min(box.width / max(subject.width, 0.02), box.height / max(subject.height, 0.02) * aspect)
        let height: CGFloat = width / aspect
        let free: CGFloat = box.width - width * subject.width
        let shift: CGFloat = alignment == .trailing ? free : (alignment == .leading ? 0 : free / 2)
        let x: CGFloat = box.minX + shift - width * subject.minX
        let frame = CGRect(x: x, y: box.maxY - height * subject.maxY, width: width, height: height)
        return PhotoStage(frame: frame, clip: isCutout ? nil : frame)
    }

    /// Nur der Kopf in der Breite von `box`, oben bündig; der Körper läuft nach unten weiter. Ohne erkannten Kopf `nil`.
    static func closeUp(_ anchors: PetAnchors, in box: CGRect, clip: CGRect? = nil) -> PhotoStage? {
        guard let head = anchors.head?.rect else { return nil }
        let aspect = CGFloat(anchors.aspect)
        let width: CGFloat = min(box.width / max(head.width, 0.02), box.height / max(head.height, 0.02) * aspect)
        let height: CGFloat = width / aspect
        return PhotoStage(frame: CGRect(x: box.midX - width * head.midX, y: box.minY - height * head.minY, width: width, height: height), clip: clip)
    }

    /// Füllt `clip` ganz aus und hält die Mitte von `box` so mittig, wie es das Foto zulässt.
    static func cover(_ clip: CGRect, box: PhotoBox, aspect: Double) -> PhotoStage {
        let rect: CGRect = box.rect, aspect = CGFloat(aspect)
        let wanted: CGFloat = min(clip.width / max(rect.width, 0.02), clip.height / max(rect.height, 0.02) * aspect)
        let width: CGFloat = max(wanted, clip.width, clip.height * aspect)
        let height: CGFloat = width / aspect
        let x: CGFloat = min(clip.minX, max(clip.maxX - width, clip.midX - width * rect.midX))
        let y: CGFloat = min(clip.minY, max(clip.maxY - height, clip.midY - height * rect.midY))
        return PhotoStage(frame: CGRect(x: x, y: y, width: width, height: height), clip: clip)
    }
}

extension PhotoBox {
    var rect: CGRect { CGRect(x: CGFloat(x), y: CGFloat(y), width: CGFloat(width), height: CGFloat(height)) }
}

extension PetAnchors {
    /// Kopf im Foto; nicht erkannt: das obere, quadratische Stück des Tiers.
    var face: PhotoBox {
        if let head { return head }
        return PhotoBox(x: subject.x, y: subject.y, width: subject.width, height: min(subject.height, subject.width * aspect))
    }

    /// Kopf mit Luft für einen runden Ausschnitt: Der Kreis nimmt von den Ecken weg, und dort sitzen die Ohren.
    var roundFace: PhotoBox {
        let box = face
        let sideways: Double = box.width * 0.125
        let upward: Double = box.height * 0.125
        return PhotoBox(x: box.x - sideways, y: box.y - upward, width: box.width + 2 * sideways, height: box.height + 2 * upward)
    }
}

/// Das eigene Tier auf der Seite. Tippen liefert den Punkt im Foto.
struct PetPhoto: View {
    let look: PetLook
    let stage: PhotoStage
    /// Der Körper ist unten abgeschnitten: Dort läuft das Bild weich aus.
    var fadesBelow = false
    var onTap: ((PhotoPoint) -> Void)?

    var body: some View {
        faded
            .contentShape(Rectangle())
            .gesture(SpatialTapGesture().onEnded { value in
                let point = stage.point(value.location)
                if point.x >= 0, point.x <= 1, point.y >= 0, point.y <= 1 { onTap?(point) }
            }, including: onTap == nil ? .none : .all)
            .accessibilityHidden(true)
    }

    @ViewBuilder
    private var faded: some View {
        let field = Color.clear.overlay(alignment: .topLeading) { picture }
        if fadesBelow {
            field.mask {
                LinearGradient(stops: [.init(color: .black, location: 0), .init(color: .black, location: 0.82), .init(color: .clear, location: 1)],
                               startPoint: .top, endPoint: .bottom)
            }
        } else {
            field
        }
    }

    @ViewBuilder
    private var picture: some View {
        let image = Image(uiImage: look.image).resizable()
            .frame(width: stage.frame.width, height: stage.frame.height)
            .offset(x: stage.frame.minX, y: stage.frame.minY)
        if let clip = stage.clip {
            image.mask(alignment: .topLeading) {
                RoundedRectangle(cornerRadius: 24, style: .continuous)
                    .frame(width: clip.width, height: clip.height)
                    .offset(x: clip.minX, y: clip.minY)
            }
        } else {
            image
        }
    }
}

/// Der Ring: hier ist die Stelle. Seine Farbe ist die Dringlichkeit, Grau heißt erledigt, Blau gerade gewählt.
struct SpotRing: View {
    let color: Color
    let diameter: CGFloat
    var width: CGFloat = 4.5
    /// Breite des hellen Rands innen und außen.
    var rim: CGFloat = 2.5

    var body: some View {
        ZStack {
            Circle().strokeBorder(Palette.rim, lineWidth: width + rim * 2)
            Circle().strokeBorder(color, lineWidth: width).padding(rim)
        }
        .frame(width: diameter + rim * 2, height: diameter + rim * 2)
        .accessibilityHidden(true)
    }
}

/// Kleiner offener Ring: hier kann man hintippen. An jeder Stelle gleich und ohne Farbe; in der Mitte bleibt das Tier zu sehen.
struct SpotDot: View {
    var body: some View {
        ZStack {
            Circle().strokeBorder(Palette.rim, lineWidth: 4)
            Circle().strokeBorder(Palette.muted, lineWidth: 1.3).padding(1.35)
        }
        .frame(width: 17, height: 17)
        .accessibilityHidden(true)
    }
}

/// Namen neben den Punkten, schon vor dem ersten Tippen: je Punkt ein Wort am Rand mit einer Linie zu seinem Punkt.
struct AnchorNames: View {
    struct Item: Identifiable, Equatable {
        let area: BodyArea
        let side: BodySide?
        let target: CGPoint
        let isLeft: Bool
        let isOn: Bool
        var y: CGFloat
        /// Knick der Linie: Zum Auge kommt sie von oben über die Stirn, nicht quer über das Ohr.
        var via: CGPoint?
        var id: String { "\(area.rawValue).\(side?.rawValue ?? "")" }
    }

    let items: [Item]
    let species: Species
    let width: CGFloat
    let onChoose: (BodyArea, BodySide?) -> Void

    private static let label: CGFloat = 80
    private static let margin: CGFloat = 14
    /// So viel Platz braucht eine Seite mit Namen.
    static let room: CGFloat = 100

    /// So weit unter der Pfote steht ihr Name: Die Linie läuft unter Hinterpfote und Schwanzspitze hindurch, nicht daran entlang.
    static let pawDrop: CGFloat = 32

    typealias Mark = (area: BodyArea, side: BodySide?, at: CGPoint, isOn: Bool)

    /// Höhe der Namen der Augen über dem Kopf; `nil`, wenn dort kein Platz ist.
    static func eyeHeight(_ look: PetLook, stage: PhotoStage) -> CGFloat? {
        guard look.isCutout, let head = look.anchors.head else { return nil }
        let top: CGFloat = stage.place(PhotoPoint(x: head.x, y: head.y)).y
        let height: CGFloat = top - 14
        return height >= 20 ? height : nil
    }

    private static func height(_ mark: Mark, eyes: CGFloat?) -> CGFloat {
        if mark.area == .eye, let eyes { return eyes }
        let drop: CGFloat = mark.area == .paw ? pawDrop : 0
        return mark.at.y + drop
    }

    /// Linke Punkte links, rechte rechts; auf jeder Seite so weit auseinander, dass man jedes Wort einzeln trifft.
    static func place(_ points: [Mark], in size: CGSize, eyesAt: CGFloat? = nil) -> [Item] {
        let xs = points.map { $0.at.x }
        guard let low = xs.min(), let high = xs.max() else { return [] }
        let middle: CGFloat = points.count > 1 ? (low + high) / 2 : size.width / 2
        let gap: CGFloat = 46, edge: CGFloat = 22
        let eyeXs: [CGFloat] = points.filter { $0.area == .eye }.map { $0.at.x }
        let between: CGFloat = (eyeXs.max() ?? 0) - (eyeXs.min() ?? 0)
        var result: [Item] = []
        for left in [true, false] {
            let marks: [Mark] = points.filter { ($0.at.x < middle) == left }
            // Liegen beide Augen auf einer Seite, wären zwei Linien von oben nicht zu unterscheiden.
            let eyes: CGFloat? = marks.filter { $0.area == .eye }.count == 1 ? eyesAt : nil
            var side = marks
                .map { Item(area: $0.area, side: $0.side, target: $0.at, isLeft: left, isOn: $0.isOn, y: height($0, eyes: eyes)) }
                .sorted { $0.y < $1.y }
            for index in side.indices { side[index].y = max(side[index].y, index == 0 ? edge : side[index - 1].y + gap) }
            for index in side.indices.reversed() {
                side[index].y = min(side[index].y, index == side.count - 1 ? size.height - edge : side[index + 1].y - gap)
            }
            if eyes != nil, let index = side.firstIndex(where: { $0.area == .eye }) {
                let inward: CGFloat = between * (left ? 0.3 : -0.3)
                side[index].via = CGPoint(x: side[index].target.x + inward, y: side[index].y)
            }
            result += side
        }
        return result
    }

    var body: some View {
        ZStack(alignment: .topLeading) {
            Color.clear.allowsHitTesting(false)
            ForEach(items) { entry($0) }
        }
        .dynamicTypeSize(...DynamicTypeSize.xLarge)
    }

    /// Neben dem Tier ist wenig Platz: „Pfote rechts“ statt „Pfote und Krallen rechts“.
    private func name(_ item: Item) -> String {
        let full = Spots.name(area: item.area, side: item.side, region: nil, species: species)
        guard item.area == .paw else { return full }
        return full.replacingOccurrences(of: Spots.areaName(.paw, species), with: T(species == .bird ? "area.paw.bird.short" : "area.paw.short"))
    }

    @ViewBuilder
    private func entry(_ item: Item) -> some View {
        let isOn = item.isOn
        let inner: CGFloat = Self.margin + Self.label + 3
        LinkLine(from: CGPoint(x: item.isLeft ? inner : width - inner, y: item.y), to: item.target, via: item.via, endGap: isOn ? 22 : 11,
                 color: isOn ? Palette.action : Palette.done, width: isOn ? 2 : 1.2)
            .id("\(item.id)\(isOn)")
        Button { onChoose(item.area, item.side) } label: {
            Text(name(item)).font(AppFont.text(.subheadline, .semibold))
                .foregroundStyle(isOn ? Palette.action : Palette.ink)
                .lineLimit(3)
                .minimumScaleFactor(0.75)
                .multilineTextAlignment(item.isLeft ? .trailing : .leading)
                .padding(.horizontal, 4)
                .padding(.vertical, 2)
                // Über einem Foto ohne Ausschnitt bleibt das Wort lesbar; auf der Seite ist die Fläche unsichtbar.
                .background(Palette.page.opacity(0.9), in: RoundedRectangle(cornerRadius: 8, style: .continuous))
                .frame(width: Self.label, alignment: item.isLeft ? .trailing : .leading)
                .frame(minHeight: 44)
                .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .position(x: item.isLeft ? Self.margin + Self.label / 2 : width - Self.margin - Self.label / 2, y: item.y)
    }
}

/// Alle erkannten Punkte des Tiers, ohne die gerade gewählte Stelle.
struct AnchorDots: View {
    let anchors: PetAnchors
    let stage: PhotoStage
    var except: PhotoPoint?
    /// Auf einem kleinen Bild je Bereich nur ein Ring, sonst lägen Auge und Ohr übereinander.
    var isSparse = false

    private var shown: [PhotoPoint] {
        guard isSparse else { return anchors.named.map(\.point) }
        return [BodyArea.eye, .ear, .mouth, .paw].compactMap { anchors.point($0, side: nil) }
    }

    var body: some View {
        ZStack(alignment: .topLeading) {
            Color.clear
            ForEach(Array(shown.enumerated()), id: \.offset) { _, point in
                if isShown(point) { SpotDot().position(stage.place(point)) }
            }
        }
        .allowsHitTesting(false)
        .accessibilityHidden(true)
    }

    private func isShown(_ point: PhotoPoint) -> Bool {
        if let except, anchors.distance(except, point) < 0.03 { return false }
        guard let clip = stage.clip else { return true }
        return clip.contains(stage.place(point))
    }
}

/// Runder Fotoausschnitt mit Ring: das Foto dieser Stelle.
struct SpotPhoto: View {
    let image: UIImage?
    let color: Color
    let diameter: CGFloat
    var width: CGFloat = 4.5

    /// Höchstens so groß, dass kein Bildpunkt vergrößert wird: ein kleines Foto bleibt klein und dafür scharf.
    static func sharp(_ wanted: CGFloat, image: UIImage, scale: CGFloat) -> CGFloat {
        let pixels: CGFloat = min(image.size.width, image.size.height) * image.scale
        return min(wanted, max(120, pixels / max(scale, 1)))
    }

    var body: some View {
        ZStack {
            if let image {
                Image(uiImage: image).resizable().scaledToFill()
                    .frame(width: diameter, height: diameter)
                    .clipShape(Circle())
            } else {
                Circle().fill(Palette.field)
                Circle().fill(color).frame(width: diameter * 0.2, height: diameter * 0.2)
            }
            SpotRing(color: color, diameter: diameter, width: width)
        }
        .frame(width: diameter, height: diameter)
        .accessibilityHidden(true)
    }
}

/// Kreis ohne Ring: das Gesicht eines Tiers. Ohne Foto eine Pfote.
struct PetFace: View {
    let pet: Pet
    let diameter: CGFloat

    /// Das ganze Foto, nicht der Ausschnitt.
    private var look: PetLook? {
        if let example = DemoPet.faces[pet.portraitID] { return example }
        guard let anchors = pet.anchors, let image = PictureCache.image(pet.portraitID, data: { pet.portrait }) else { return nil }
        return PetLook(image: image, isCutout: false, anchors: anchors)
    }

    var body: some View {
        ZStack {
            if let look {
                let circle = CGRect(x: 0, y: 0, width: diameter, height: diameter)
                let stage = PhotoStage.cover(circle, box: look.anchors.roundFace, aspect: look.anchors.aspect)
                Color.clear.overlay(alignment: .topLeading) {
                    Image(uiImage: look.image).resizable()
                        .frame(width: stage.frame.width, height: stage.frame.height)
                        .offset(x: stage.frame.minX, y: stage.frame.minY)
                }
            } else {
                Palette.field
                Image(systemName: "pawprint").font(.system(size: diameter * 0.34)).foregroundStyle(Palette.muted)
            }
        }
        .frame(width: diameter, height: diameter)
        .clipShape(Circle())
        .accessibilityHidden(true)
    }
}

/// Feld hinter dem Tier. Im Dunkeln ein ruhiger Lichtkreis, sonst verschwindet dunkles Fell.
struct StageBackdrop: View {
    @Environment(\.colorScheme) private var scheme

    var body: some View {
        if scheme == .dark {
            Palette.stage.overlay {
                RadialGradient(stops: [
                    .init(color: Color(hex: 0x5B6E84), location: 0), .init(color: Color(hex: 0x2A3746), location: 0.7),
                    .init(color: Color(hex: 0x1B2530), location: 1)
                ], center: UnitPoint(x: 0.62, y: 0.58), startRadius: 0, endRadius: 235)
            }
        } else {
            Palette.stage
        }
    }
}

/// Linie zwischen zwei zusammengehörenden Dingen; endet am Rand der Kreise und wächst beim Erscheinen.
struct LinkLine: View {
    let from: CGPoint
    let to: CGPoint
    /// Knick auf dem Weg; `nil` = gerade.
    var via: CGPoint?
    var startGap: CGFloat = 0
    var endGap: CGFloat = 0
    let color: Color
    var width: CGFloat = 2
    var delay: Double = 0
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @State private var shown = false

    var body: some View {
        Path { path in
            // Mit Knick beginnt die Linie ohne Abstand und das letzte Stück endet am Kreis.
            let start: CGPoint = via ?? from
            let gap: CGFloat = via == nil ? startGap : 0
            let length = max(hypot(to.x - start.x, to.y - start.y), 1)
            let dx = (to.x - start.x) / length, dy = (to.y - start.y) / length
            guard length > gap + endGap else { return }
            if via != nil {
                path.move(to: from)
                path.addLine(to: start)
            } else {
                path.move(to: CGPoint(x: start.x + dx * gap, y: start.y + dy * gap))
            }
            path.addLine(to: CGPoint(x: to.x - dx * endGap, y: to.y - dy * endGap))
        }
        .trim(from: 0, to: shown || reduceMotion ? 1 : 0)
        .stroke(color, style: StrokeStyle(lineWidth: width, lineCap: .round))
        .allowsHitTesting(false)
        .accessibilityHidden(true)
        .onAppear { withAnimation(.easeOut(duration: 0.25).delay(delay)) { shown = true } }
    }
}
