import SwiftUI
import PhotoCore

/// Fertig gelesene Fotos, damit sie nicht bei jedem Zeichnen neu entpackt werden.
enum PhotoStore {
    private static let cache: NSCache<NSString, UIImage> = {
        let cache = NSCache<NSString, UIImage>()
        cache.countLimit = 24
        return cache
    }()

    private static let sharpCache: NSCache<NSString, UIImage> = {
        let cache = NSCache<NSString, UIImage>()
        cache.countLimit = 2
        return cache
    }()

    /// Längste Seite, in der ein Foto gespeichert wird: Auch ein kleines Ding daraus bleibt scharf.
    static let savedSide: CGFloat = 2048

    /// Das Foto in voller gespeicherter Auflösung, zum Ausschneiden und für nahe Ausschnitte.
    static func sharp(_ data: Data?) -> UIImage? {
        guard let data, !data.isEmpty else { return nil }
        let known = key(data) as NSString
        if let ready = sharpCache.object(forKey: known) { return ready }
        guard let image = ImagePrep.downsampled(data: data, maxSide: savedSide) else { return nil }
        sharpCache.setObject(image, forKey: known)
        return image
    }

    /// Kennung eines Fotos, ohne es ganz zu lesen.
    static func key(_ data: Data) -> String {
        var hasher = Hasher()
        hasher.combine(data.count)
        hasher.combine(Data(data.suffix(64)))
        hasher.combine(Data(data.dropFirst(data.count / 2).prefix(64)))
        return String(hasher.finalize())
    }

    static func image(_ data: Data?) -> UIImage? {
        guard let data, !data.isEmpty else { return nil }
        let known = key(data) as NSString
        if let ready = cache.object(forKey: known) { return ready }
        guard let image = ImagePrep.downsampled(data: data, maxSide: 1400) else { return nil }
        cache.setObject(image, forKey: known)
        return image
    }
}

/// Ein waagerechter Ausschnitt des sichtbaren Fotos. Alle Werte sind Anteile; ohne `left` und `width` die ganze Breite.
struct PhotoSlice: View {
    @Environment(\.colorScheme) private var scheme
    let image: UIImage
    var top: Double = 0
    var height: Double = 1
    var left: Double = 0
    var width: Double = 1

    var body: some View {
        let crop = PhotoCrop(size: image.size)
        Color.clear
            .aspectRatio(CGFloat(width / max(crop.ratio * height, 0.01)), contentMode: .fit)
            .frame(maxWidth: .infinity)
            .overlay {
                GeometryReader { geo in
                    let wide = geo.size.width / CGFloat(max(width, 0.01))
                    let full = wide * CGFloat(crop.full)
                    Image(uiImage: image)
                        .resizable()
                        .frame(width: wide, height: full)
                        .offset(x: -CGFloat(left) * wide, y: -CGFloat(crop.start + top * crop.share) * full)
                }
            }
            .clipped()
            .photoTone(scheme)
    }
}

extension View {
    /// Im Dunkeln etwas zurückgenommen, damit das Foto nicht blendet.
    func photoTone(_ scheme: ColorScheme) -> some View {
        colorMultiply(scheme == .dark ? Color(white: 0.86) : .white)
    }
}

/// Fläche, solange ein Raum kein Foto hat.
struct NoPhoto: View {
    let kind: String

    var body: some View {
        Rectangle().fill(Style.soft)
            .overlay {
                Image(systemName: AppRecipe.spaceSymbol(kind)).font(.system(size: 34)).foregroundStyle(Style.mute)
            }
            .accessibilityHidden(true)
    }
}

/// Hellt alles neben einem Ding auf, damit klar ist, was gemeint ist. Klarer Rand mit etwas Luft: Weich auslaufend sah er auf dunklen Fotos schmutzig aus.
struct Veil: View {
    let hole: CGRect

    var body: some View {
        Rectangle().fill(Style.page.opacity(0.84))
            .overlay(alignment: .topLeading) {
                let open = hole.insetBy(dx: -10, dy: -10)
                RoundedRectangle(cornerRadius: 14, style: .continuous)
                    .frame(width: open.width, height: open.height)
                    .offset(x: open.minX, y: open.minY)
                    .blendMode(.destinationOut)
            }
            .compositingGroup()
    }
}

/// Ein Ding für Listen: entlang seiner Kontur freigestellt, sonst ein Ausschnitt des Fotos. Ohne Foto das Zeichen des Raums.
struct ItemThumb: View {
    @Environment(\.colorScheme) private var scheme
    @Environment(\.displayScale) private var displayScale
    let image: UIImage?
    let box: PhotoBox?
    let kind: String
    let side: CGFloat
    var cutout: UIImage?
    /// Ecken des Fotoausschnitts. Neben eckigen Fotos 0.
    let corner: CGFloat

    var body: some View {
        Group {
            if let cutout {
                Image(uiImage: cutout).resizable().scaledToFit().frame(width: side, height: side)
            } else if let image {
                let closest = ThumbCrop.closest(pixels: image.size.width * image.scale, side: side, display: displayScale)
                let crop = ThumbCrop(photo: image.size, box: box, side: side, closest: closest)
                Image(uiImage: image)
                    .resizable()
                    .frame(width: crop.size.width, height: crop.size.height)
                    .offset(x: crop.offset.x, y: crop.offset.y)
                    .frame(width: side, height: side, alignment: .topLeading)
                    .clipShape(RoundedRectangle(cornerRadius: side * corner, style: .continuous))
                    .photoTone(scheme)
            } else {
                Image(systemName: AppRecipe.spaceSymbol(kind)).font(.system(size: 18)).foregroundStyle(Style.mute)
                    .frame(width: side, height: side)
                    .background(Style.soft)
            }
        }
        // Das Foto ragt über das Quadrat hinaus und darf keine Tipps der Nachbarzeilen annehmen.
        .allowsHitTesting(false)
        .accessibilityHidden(true)
    }

    init(image: UIImage?, box: PhotoBox?, kind: String = "other", side: CGFloat = 56, cutout: UIImage? = nil, corner: CGFloat = 0.12) {
        self.image = image
        self.corner = corner
        self.box = box
        self.kind = kind
        self.side = side
        self.cutout = cutout
    }
}

/// Bild eines Dings aus einem Raum: seine Lage im Vorher-Foto, sonst die seiner Zone. Freigestellt nur, wenn das für die ganze Liste geht.
struct ItemPicture: View {
    let item: PlanItem
    let space: Space
    let side: CGFloat
    /// Für alle Dinge einer Liste gleich, siehe `Cutouts.allClean`.
    let isFree: Bool

    var body: some View {
        if isFree {
            WithCutout(item: item, space: space) { cutout in thumb(cutout?.image) }
        } else {
            thumb(nil)
        }
    }

    private func thumb(_ cutout: UIImage?) -> some View {
        let place = item.box ?? space.zones.first { $0.name == item.zone }?.box
        return ItemThumb(image: PhotoStore.image(space.beforePhoto), box: place, kind: space.kind, side: side, cutout: cutout)
    }
}

/// Das Foto als Fortschritt: Geschaffte Zonen werden zu leeren Fächern, was noch zu sehen ist, ist noch zu tun.
struct ZonePhoto: View {
    let name: String
    let kind: String
    let image: UIImage?
    let zones: [Zone]
    let gone: Set<String>
    /// Zonen, die gerade verblassen, aber noch ihren Platz haben.
    var fading: Set<String> = []
    /// `true` = leere Fächer behalten ihre Höhe (Raster), `false` = sie werden flach.
    var keepsPlace = false
    var gap: CGFloat = 0
    /// Reihenfolge der Zonen; leer = keine Schilder.
    var numbers: [String] = []
    var labelInset: CGFloat = Style.gutter
    var shelfHeight: CGFloat = 60
    /// Nahaufnahmen je Zone: Ist nur noch eine Zone offen, zeigt das Foto sie groß.
    var closeUps: [String: PhotoBox] = [:]
    var closeUpHeight: CGFloat = 310
    /// Die Zonen mit ihrer wahren Lage: Ein Streifen zeigt dann keine geschaffte Zone neben sich.
    var places: [Zone] = []
    /// Das aufgeräumte Foto für die Nahaufnahme, nur im Beispiel.
    var tidy: TidyPhoto?
    /// Platz für Foto und Fächer zusammen: Die letzte offene Zone füllt ihn und ist ganz zu sehen. Null = `closeUpHeight` gilt.
    var room: CGSize = .zero
    /// Die Zone, die gerade dran ist: Der Rest des Fotos tritt leicht zurück. Leer = das ganze Foto wie aufgenommen.
    var focus: String?
    @Environment(\.dynamicTypeSize) private var typeSize
    @Environment(\.displayScale) private var displayScale

    /// In größter Schrift nähmen die Häkchen dem Foto und der Aufgabe den Platz; die Seite zeigt sie weiter unten.
    private var hidesDone: Bool { typeSize.isAccessibilitySize && !zones.allSatisfy { gone.contains($0.name) } }

    var body: some View {
        content
            .accessibilityElement(children: .ignore)
            .accessibilityLabel(spoken)
    }

    @ViewBuilder private var content: some View {
        if let image {
            let everythingGone = !zones.isEmpty && zones.allSatisfy { gone.contains($0.name) }
            switch ZoneLayout.of(zones) {
            case .bands(let bands):
                if keepsPlace, !hidesDone, let near = lastCloseUp { tileStack(image, near, bands) } else { bandStack(image, bands) }
            case .boxes where !everythingGone:
                if !keepsPlace, let near = lastCloseUp { lastOne(image, near) } else { areas(image) }
            default:
                whole(image, everythingGone: everythingGone)
            }
        } else {
            NoPhoto(kind: kind).frame(height: keepsPlace ? 160 : 220)
        }
    }

    // MARK: Streifen

    private func bandStack(_ image: UIImage, _ bands: [ZoneLayout.Band]) -> some View {
        let crop = PhotoCrop(size: image.size)
        let done = places.filter { gone.contains($0.name) }
        let last = lastZone(image, done: done, count: bands.filter { gone.contains($0.zone) }.count)
        // Ohne aufgeräumtes Foto bleibt Geschafftes auch im Ausschnitt abgedeckt.
        let veils: [Zone] = bands.filter { gone.contains($0.zone) }.map { band in
            Zone(name: band.zone, box: PhotoBox(left: 0, top: band.top, width: 1, height: band.height))
        }
        return VStack(spacing: gap) {
            ForEach(bands, id: \.zone) { band in
                let part = crop.visible(top: band.top, height: band.height)
                if let near = lastCloseUp, !gone.contains(band.zone) {
                    closeUp(image, last?.box ?? near, last, veils: veils)
                        .opacity(fading.contains(band.zone) ? 0 : 1)
                        .background(Style.soft)
                        .transition(.opacity)
                } else if last?.label?.zone == band.zone {
                    // Die Beschriftung steht im Foto.
                    EmptyView()
                } else if part.height > 0.01 {
                    bandView(image, band.zone, part.top, part.height, CGFloat(1 / (crop.ratio * part.height)))
                }
            }
        }
    }

    /// Kachel in „Räume“, nur noch eine Zone offen: Die geschafften sind flache Fächer, der offene Streifen bekommt den Rest der Höhe
    /// und zeigt die Zone samt Zimmer drumherum. Zusammen so hoch wie das ganze Foto.
    private func tileStack(_ image: UIImage, _ near: PhotoBox, _ bands: [ZoneLayout.Band]) -> some View {
        let ratio = PhotoCrop(size: image.size).ratio
        return Color.clear
            .aspectRatio(CGFloat(1 / ratio), contentMode: .fit)
            .frame(maxWidth: .infinity)
            .overlay {
                GeometryReader { geo in
                    let done = bands.filter { gone.contains($0.zone) }.count
                    let flat = TileFill.shelf(tile: geo.size.height, done: done)
                    let gaps = 2 * CGFloat(bands.count - 1)
                    let rest = max(0, geo.size.height - flat * CGFloat(done) - gaps)
                    VStack(spacing: 2) {
                        ForEach(bands, id: \.zone) { band in
                            if gone.contains(band.zone) {
                                FreeShelf(name: band.zone, isNarrow: true, inset: labelInset).frame(height: flat)
                            } else {
                                FocusPhoto(image: image, box: near, tidy: tidy, height: rest)
                            }
                        }
                    }
                }
            }
    }

    @ViewBuilder
    private func bandView(_ image: UIImage, _ zone: String, _ top: Double, _ height: Double, _ aspect: CGFloat) -> some View {
        if gone.contains(zone) {
            if hidesDone {
                EmptyView()
            } else if keepsPlace {
                Color.clear.aspectRatio(aspect, contentMode: .fit).frame(maxWidth: .infinity)
                    .overlay { if height > 0.1 { FreeShelf(name: zone, isNarrow: true, inset: labelInset) } else { Style.soft } }
            } else {
                shelf(zone)
            }
        } else {
            openBand(image, zone, top, height)
                .opacity(fading.contains(zone) ? 0 : 1)
                .background(Style.soft)
                .overlay { if let focus, focus != zone { Style.page.opacity(Self.dim) } }
                .overlay(alignment: .topLeading) { sign(zone).padding(12) }
                .transition(.opacity)
        }
    }

    @ViewBuilder
    private func openBand(_ image: UIImage, _ zone: String, _ top: Double, _ height: Double) -> some View {
        if let reach = Tally.reach(zone, zones: places, gone: gone) {
            // Näher heran, bei gleicher Höhe des Streifens.
            PhotoSlice(image: image, top: top, height: height * reach.width, left: reach.left, width: reach.width)
        } else {
            PhotoSlice(image: image, top: top, height: height)
        }
    }

    private func shelf(_ zone: String) -> some View {
        FreeShelf(name: zone, inset: labelInset).frame(height: typeSize.isAccessibilitySize ? 84 : shelfHeight)
    }

    @ViewBuilder
    private func sign(_ zone: String) -> some View {
        if let index = numbers.firstIndex(of: zone) { ZoneSign(number: index + 1, name: zone) }
    }

    /// So stark tritt der Rest des Fotos zurück.
    private static let dim = 0.4

    // MARK: Flächen entlang der Gegenstände

    private func areas(_ image: UIImage) -> some View {
        PhotoSlice(image: image)
            .overlay {
                GeometryReader { geo in
                    let whole = PhotoCrop(size: image.size).whole(width: geo.size.width)
                    let room = typeSize.isAccessibilitySize ? ZoneSpot.largeRoom(zones, whole: whole, size: geo.size) : ZoneSpot.room
                    ZStack(alignment: .topLeading) {
                        if let zone = zones.first(where: { $0.name == focus }) {
                            FocusVeil(shape: ZoneShape(zone: zone, whole: whole, reachesOut: true), strength: Self.dim)
                        }
                        ZStack {
                            ForEach(zones, id: \.name) { zone in
                                let isGone = gone.contains(zone.name) || fading.contains(zone.name)
                                ZoneFill(shape: ZoneShape(zone: zone, whole: whole, reachesOut: true), color: Style.soft).opacity(isGone ? 1 : 0)
                            }
                        }
                        .blur(radius: ZoneFill.softness)
                        ForEach(zones, id: \.name) { zone in
                            if gone.contains(zone.name) || fading.contains(zone.name) {
                                doneMark(zone, ZoneSpot.middle(zone, whole: whole, size: geo.size))
                            } else {
                                areaSign(zone, ZoneSpot.sign(zone, whole: whole, size: geo.size, room: room))
                            }
                        }
                    }
                    .frame(width: geo.size.width, height: geo.size.height, alignment: .topLeading)
                }
            }
            .clipped()
    }

    /// Haken und Name mitten in der leeren Fläche, auf kleinen Bildern nur der Haken.
    @ViewBuilder
    private func doneMark(_ zone: Zone, _ rect: CGRect) -> some View {
        if !hidesDone {
            ViewThatFits(in: .horizontal) {
                DoneLabel(text: zone.name).fixedSize()
                DoneMark()
            }
            .frame(width: rect.width, height: rect.height)
            .offset(x: rect.minX, y: rect.minY)
        }
    }

    /// Das Schild steht am Gegenstand; an einer schmalen Zone am rechten Rand wächst es nach links.
    private func areaSign(_ zone: Zone, _ spot: ZoneSpot) -> some View {
        sign(zone.name)
            .frame(width: spot.width, alignment: spot.isTrailing ? .trailing : .leading)
            .offset(x: spot.x, y: spot.y)
    }

    /// Nur noch eine Zone offen: die geschafften als leere Fächer, darunter der Rest nah und groß. Geschafftes bleibt auch dort abgedeckt.
    private func lastOne(_ image: UIImage, _ near: PhotoBox) -> some View {
        let done = zones.filter { gone.contains($0.name) }
        let below = done.filter { zone in zone.box.map { LastZone.isBelow($0, near) } ?? false }
        let above = done.filter { zone in !below.contains { $0.name == zone.name } }
        let last = lastZone(image, done: done, count: done.count)
        return VStack(spacing: gap) {
            if !hidesDone { ForEach(above, id: \.name) { zone in shelf(zone.name) } }
            closeUp(image, near, last, veils: done)
            if !hidesDone { ForEach(below, id: \.name) { zone in shelf(zone.name) } }
        }
    }

    /// Die letzte offene Zone. Hat das Schild der Zone darunter im Foto Platz, steht es dort.
    private func closeUp(_ image: UIImage, _ near: PhotoBox, _ last: LastZone?, veils: [Zone]) -> some View {
        FocusPhoto(image: image, box: near, veils: veils, tidy: tidy, showsAll: last != nil, height: last?.height ?? nearHeight)
            .overlay(alignment: .topLeading) {
                if let label = last?.label {
                    FreeTag(name: label.zone)
                        .frame(width: label.rect.width, height: label.rect.height)
                        .offset(x: label.rect.minX, y: label.rect.minY)
                }
            }
    }

    /// Maße der letzten offenen Zone, wenn die Seite ihren freien Platz nennt. In größter Schrift bleibt es beim flachen Ausschnitt.
    private func lastZone(_ image: UIImage, done: [Zone], count: Int) -> LastZone? {
        guard let near = lastCloseUp, room.width > 0, room.height > 0, !typeSize.isAccessibilitySize else { return nil }
        let one = shelfHeight + gap
        let nearest = FocusCrop.nearest(pixels: image.size.width * image.scale, width: room.width, display: displayScale)
        return LastZone(photo: image.size, near: near, done: done, shelves: one * CGFloat(count), shelf: one, room: room,
                        nearest: nearest, isTidy: tidy != nil)
    }

    private var nearHeight: CGFloat { typeSize.isAccessibilitySize ? 200 : closeUpHeight }

    /// Die Nahaufnahme der letzten offenen Zone, sonst `nil`.
    private var lastCloseUp: PhotoBox? {
        let open = zones.filter { !gone.contains($0.name) }
        return open.count == 1 ? closeUps[open[0].name] : nil
    }

    // MARK: Lage unbekannt

    @ViewBuilder
    private func whole(_ image: UIImage, everythingGone: Bool) -> some View {
        let done = zones.map(\.name).filter { gone.contains($0) }
        if keepsPlace {
            PhotoSlice(image: image).opacity(everythingGone ? 0.2 : 1)
        } else {
            VStack(alignment: .leading, spacing: 2) {
                if !hidesDone { ForEach(done, id: \.self) { zone in shelf(zone) } }
                if !everythingGone { PhotoSlice(image: image) }
            }
            .frame(maxWidth: .infinity, alignment: .leading)
        }
    }

    private var spoken: String {
        let done = zones.map(\.name).filter { gone.contains($0) }
        let layout = ZoneLayout.of(zones)
        let open = zones.map(\.name).filter { !gone.contains($0) }.map { zone in
            layout.place(of: zone).word.map { "\(zone) \($0)" } ?? zone
        }
        var parts = [name]
        if !done.isEmpty { parts.append(T("photo.a11y.done", done.joined(separator: ", "))) }
        if !open.isEmpty { parts.append(T("photo.a11y.open", open.joined(separator: ", "))) }
        return parts.joined(separator: ". ")
    }
}

/// Die Fläche einer Zone: ihr Umriss, sonst ihr Rechteck. `whole` ist das ganze Foto in den Maßen der Ansicht.
struct ZoneShape: Shape {
    let zone: Zone
    let whole: CGRect
    /// Für weiche Kanten: Was am Fotorand endet, geht darüber hinaus, sonst schiene dort das Foto durch.
    var reachesOut = false

    private func stretched(_ share: Double) -> CGFloat {
        guard reachesOut else { return CGFloat(share) }
        if share <= 0.005 { return -0.1 }
        return share >= 0.995 ? 1.1 : CGFloat(share)
    }

    func path(in rect: CGRect) -> Path {
        var path = Path()
        if let outline = zone.outline {
            let points: [CGPoint] = outline.map { point in
                CGPoint(x: whole.minX + whole.width * stretched(point[0] / 100), y: whole.minY + whole.height * stretched(point[1] / 100))
            }
            path.addLines(points)
            path.closeSubpath()
        } else if let box = zone.box {
            let left = stretched(box.left), right = stretched(box.right)
            let top = stretched(box.top), bottom = stretched(box.bottom)
            path.addRect(CGRect(x: whole.minX + whole.width * left, y: whole.minY + whole.height * top,
                                width: whole.width * (right - left), height: whole.height * (bottom - top)))
        }
        return path
    }
}

/// Nimmt alles neben einer Zone leicht zurück, mit weicher Grenze.
private struct FocusVeil: View {
    let shape: ZoneShape
    let strength: Double
    var color: Color = Style.page

    var body: some View {
        Rectangle().fill(color.opacity(strength))
            .overlay { shape.fill(Color.black).blur(radius: 5).blendMode(.destinationOut) }
            .compositingGroup()
            .allowsHitTesting(false)
    }
}

/// Gelber Umriss um die Zone, die dran ist, mit dunklem Saum: So hebt er sich von hellen und dunklen Fotos ab.
private struct FocusFrame: View {
    let shape: ZoneShape

    var body: some View {
        GeometryReader { geo in
            let edge: Path = TodayRoom.outline(shape.path(in: CGRect(origin: .zero, size: geo.size)), frame: geo.size)
            ZStack {
                edge.stroke(Style.onYellow.opacity(0.6), style: StrokeStyle(lineWidth: 6, lineJoin: .round))
                edge.stroke(Style.yellow, style: StrokeStyle(lineWidth: 3.5, lineJoin: .round))
            }
        }
        .allowsHitTesting(false)
    }
}

/// Gefüllte Zone mit schmalem Rand in derselben Farbe, damit zwischen zwei Nachbarn keine Haarlinie Foto stehen bleibt.
private struct ZoneFill: View {
    /// Weiche Kante über Fotos ohne aufgeräumte Fassung.
    static let softness: CGFloat = 4
    let shape: ZoneShape
    let color: Color

    var body: some View {
        ZStack {
            shape.fill(color)
            shape.stroke(color, lineWidth: 1.5)
        }
    }
}

/// Das aufgeräumte Foto, deckungsgleich mit dem Vorher-Foto, und die Zonen, die davor noch wie vorher aussehen.
struct TidyPhoto {
    let image: UIImage
    let open: [Zone]
}

/// Was von den offenen Zonen stehen bleibt, mit weicher Grenze zum aufgeräumten Foto.
private struct KeptMask: View {
    let zones: [Zone]
    let size: CGSize

    var body: some View {
        ZStack {
            ForEach(zones, id: \.name) { zone in
                ZoneShape(zone: zone, whole: CGRect(origin: .zero, size: size), reachesOut: true).fill(Color.black)
            }
        }
        .frame(width: size.width, height: size.height)
        .blur(radius: 1)
    }
}

/// Dasselbe Stück wie `PhotoSlice` des ganzen Fotos: aufgeräumt, davor nur die offenen Zonen wie vorher.
struct TidySlice: View {
    let before: UIImage
    let tidy: TidyPhoto
    var top: Double = 0
    var height: Double = 1

    var body: some View {
        PhotoSlice(image: tidy.image, top: top, height: height)
            .overlay {
                PhotoSlice(image: before, top: top, height: height).mask {
                    GeometryReader { geo in
                        let crop = PhotoCrop(size: before.size)
                        let whole = crop.whole(width: geo.size.width)
                        let above = CGFloat(top * crop.ratio) * geo.size.width
                        KeptMask(zones: tidy.open, size: whole.size).offset(y: whole.minY - above)
                    }
                }
            }
            .clipped()
            .allowsHitTesting(false)
    }
}

/// Beispielfoto auf leeren Seiten: Was geschafft ist, verschwindet daraus. Danach bleibt der aufgeräumte Zustand stehen.
struct ExampleFade<After: View>: View {
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    let before: UIImage
    var top: Double = 0
    var height: Double = 1
    @ViewBuilder let after: () -> After
    /// 0 = wie vorher, 1 = aufgeräumt.
    @State private var tidied: Double = 0

    var body: some View {
        PhotoSlice(image: before, top: top, height: height)
            .overlay { after().opacity(tidied) }
            .exampleTag()
            .accessibilityHidden(true)
            .onAppear {
                if reduceMotion { tidied = 1 } else { withAnimation(.easeInOut(duration: 0.9).delay(0.7)) { tidied = 1 } }
            }
    }
}

/// Die Beispiel-Zimmerecke, aus der verschwindet, was am Boden lag.
struct FloorExample: View {
    var top: Double = 0
    var height: Double = 1

    var body: some View {
        if let image = Demo.image(.cornerBefore), let tidy = Demo.floorDone {
            ExampleFade(before: image, top: top, height: height) { TidySlice(before: image, tidy: tidy, top: top, height: height) }
        }
    }
}

extension ZoneLayout.Place {
    /// „rechts“, für VoiceOver.
    var word: String? {
        switch self {
        case .top: return T("place.top")
        case .middle: return T("place.middle")
        case .bottom: return T("place.bottom")
        case .left: return T("place.left")
        case .right: return T("place.right")
        case .unknown: return nil
        }
    }
}

/// Schild im Foto: Nummer im Kreis und Name. Nummer 1 ist gelb. Es wächst mit der Schrift, solange die Zone dafür Platz hat.
struct ZoneSign: View {
    let number: Int
    let name: String

    var body: some View {
        ViewThatFits {
            ZoneSignFace(number: number, name: name).dynamicTypeSize(...DynamicTypeSize.accessibility3)
            ZoneSignFace(number: number, name: name).dynamicTypeSize(...DynamicTypeSize.accessibility1)
            ZoneSignFace(number: number, name: name).dynamicTypeSize(...DynamicTypeSize.xLarge)
        }
    }
}

private struct ZoneSignFace: View {
    let number: Int
    let name: String
    /// Wächst langsamer als der Text und bleibt so etwa eine Zeile hoch.
    @ScaledMetric(relativeTo: .largeTitle) private var circle: CGFloat = 28

    var body: some View {
        HStack(spacing: 8) {
            Text("\(number)")
                .foregroundStyle(.white)
                .frame(width: circle, height: circle)
                .background(Style.onYellow, in: Circle())
            Text(name).foregroundStyle(Style.onYellow).lineLimit(1).minimumScaleFactor(0.7)
                .padding(.trailing, 12)
        }
        .font(.subheadline.weight(.semibold))
        .background(number == 1 ? Style.yellow : .white, in: Capsule())
    }
}

/// Schild ohne Nummer („Vorher“, „Beispiel“).
struct PhotoTag: View {
    let text: String

    var body: some View {
        Text(text)
            .font(.subheadline.weight(.semibold))
            .foregroundStyle(Style.onYellow)
            .padding(.horizontal, 12)
            .frame(minHeight: 28)
            .background(.white, in: Capsule())
            // Feiner Rand, damit das Schild auch auf weißen Stellen des Fotos zu sehen ist.
            .overlay { Capsule().strokeBorder(Style.onYellow.opacity(0.1), lineWidth: 1) }
            .dynamicTypeSize(...DynamicTypeSize.xLarge)
    }
}

extension View {
    /// „Beispiel“ steht überall als dasselbe kleine Schild oben links im Bild.
    func exampleTag(_ isShown: Bool = true) -> some View {
        overlay(alignment: .topLeading) {
            if isShown { PhotoTag(text: T("example")).padding(12).allowsHitTesting(false) }
        }
    }
}

/// Gelbes Schild mit dem Namen der Zone, die jetzt dran ist. Eine Linie führt zu einem Punkt genau auf ihr. Es ist kein Knopf.
struct SpotFlag: View {
    let text: String
    let spot: CGPoint
    let frame: CGSize
    @ScaledMetric(relativeTo: .subheadline) private var unit: CGFloat = 15

    var body: some View {
        let size: CGFloat = min(unit, 20)
        let font: UIFont = .systemFont(ofSize: size, weight: .semibold)
        let words: CGFloat = (text as NSString).size(withAttributes: [.font: font]).width
        let box = CGSize(width: min((words + 26).rounded(.up), frame.width * 0.6), height: (size + 15).rounded(.up))
        let place: CGRect = TodayRoom.flag(spot, size: box, frame: frame)
        ZStack {
            line(to: place).stroke(Style.onYellow, lineWidth: 4)
            line(to: place).stroke(Color.white, lineWidth: 2)
            Circle().fill(Style.yellow)
                .overlay { Circle().strokeBorder(Style.onYellow, lineWidth: 2) }
                .frame(width: 14, height: 14)
                .position(spot)
            Text(text).font(.system(size: size, weight: .semibold)).foregroundStyle(Style.onYellow)
                .lineLimit(1)
                .minimumScaleFactor(0.75)
                .padding(.horizontal, 12)
                .frame(width: place.width, height: place.height)
                .background(Style.yellow, in: Capsule())
                .position(x: place.midX, y: place.midY)
        }
        .frame(width: frame.width, height: frame.height)
        .allowsHitTesting(false)
        .accessibilityHidden(true)
    }

    private func line(to place: CGRect) -> Path {
        let inner: CGRect = place.insetBy(dx: place.height / 2, dy: place.height / 2)
        let end = CGPoint(x: min(max(spot.x, inner.minX), inner.maxX), y: place.midY)
        var path = Path()
        path.move(to: spot)
        path.addLine(to: end)
        return path
    }
}

/// Ausschnitt um eine Zone oder ein Ding. `highlights` hellt alles daneben auf, mit Freisteller genau entlang der Kontur.
struct FocusPhoto: View {
    @Environment(\.colorScheme) private var scheme
    @Environment(\.displayScale) private var displayScale
    let image: UIImage
    let box: PhotoBox?
    var highlights = false
    var cutout: Cutout?
    /// Geschaffte Zonen: Auch im Ausschnitt ist dort nichts mehr zu sehen.
    var veils: [Zone] = []
    /// Im Beispiel statt der leeren Flächen das aufgeräumte Foto.
    var tidy: TidyPhoto?
    /// Diese Zone ist gelb umrandet und trägt ein Schild mit ihrem Namen, der Rest bleibt in voller Farbe. `nil` = das Foto wie aufgenommen.
    var marked: Zone?
    /// Die Zone ist von oben bis unten zu sehen, auch wenn sie schmal ist.
    var showsAll = false
    let height: CGFloat

    var body: some View {
        Color.clear
            .frame(maxWidth: .infinity)
            .frame(height: height)
            .overlay {
                GeometryReader { geo in
                    let area = box ?? PhotoBox(left: 0, top: 0, width: 1, height: 1)
                    let nearest = FocusCrop.nearest(pixels: image.size.width * image.scale, width: geo.size.width, display: displayScale)
                    let crop = FocusCrop(photo: image.size, box: area, frame: geo.size, nearest: nearest, showsAll: showsAll)
                    ZStack(alignment: .topLeading) {
                        if let tidy {
                            drawn(tidy.image, crop)
                            Image(uiImage: image)
                                .resizable()
                                .frame(width: crop.size.width, height: crop.size.height)
                                .mask { KeptMask(zones: tidy.open, size: crop.size) }
                                .offset(x: crop.offset.x, y: crop.offset.y)
                                .photoTone(scheme)
                        } else {
                            drawn(image, crop)
                            veil(crop)
                        }
                        if let marked {
                            let whole = CGRect(origin: crop.offset, size: crop.size)
                            let shape = ZoneShape(zone: marked, whole: whole, reachesOut: true)
                            // Nur ein Hauch dunkler: Milchig oder grau sah das Foto abgeschaltet aus.
                            FocusVeil(shape: shape, strength: 0.1, color: .black)
                                .frame(width: geo.size.width, height: geo.size.height)
                            FocusFrame(shape: shape)
                                .frame(width: geo.size.width, height: geo.size.height)
                        }
                        if highlights, let cutout {
                            let place = crop.rect(of: cutout.box)
                            Rectangle().fill(Style.page.opacity(0.84)).frame(width: geo.size.width, height: geo.size.height)
                            Image(uiImage: cutout.image)
                                .resizable()
                                .frame(width: place.width, height: place.height)
                                .offset(x: place.minX, y: place.minY)
                                // Im Dunkeln so gedämpft wie das Foto dahinter.
                                .photoTone(scheme)
                        } else if highlights, box != nil {
                            Veil(hole: crop.rect(of: area)).frame(width: geo.size.width, height: geo.size.height)
                        }
                        if let marked, let place = marked.box, let spot = TodayRoom.spot(crop.rect(of: place), frame: geo.size) {
                            SpotFlag(text: marked.name, spot: spot, frame: geo.size)
                        }
                    }
                    .frame(width: geo.size.width, height: geo.size.height, alignment: .topLeading)
                }
            }
            .clipped()
            .accessibilityHidden(true)
    }

    private func drawn(_ photo: UIImage, _ crop: FocusCrop) -> some View {
        Image(uiImage: photo)
            .resizable()
            .frame(width: crop.size.width, height: crop.size.height)
            .offset(x: crop.offset.x, y: crop.offset.y)
            .photoTone(scheme)
    }

    /// Alle geschafften Zonen zusammen weich, damit zwischen zwei Nachbarn kein Foto durchscheint.
    private func veil(_ crop: FocusCrop) -> some View {
        let whole = CGRect(origin: crop.offset, size: crop.size)
        return ZStack {
            ForEach(veils, id: \.name) { zone in
                ZoneFill(shape: ZoneShape(zone: zone, whole: whole, reachesOut: true), color: Style.soft)
            }
        }
        .blur(radius: ZoneFill.softness)
    }
}

/// Vorher und Nachher mit Schieber über die volle Breite. Nur der Griff nimmt das Ziehen an, damit die Seite weiter rollt.
struct BeforeAfterSlider: View {
    let before: UIImage?
    let after: UIImage?
    let kind: String
    /// Höhe bei 393 Punkt Breite. Auf der Seite des Raums flacher, damit die erste Aufgabe samt Zeit über der Leiste steht.
    var proportion: CGFloat = 446
    /// Beginnt in der Mitte: links ganz vorher, rechts ganz nachher, die Linie läuft im Beispiel durch kein Ding.
    @State private var split: CGFloat = Demo.split

    var body: some View {
        Color.clear
            // Etwas flacher als das Foto, damit der ganze Satz darunter über dem Knopf steht.
            .aspectRatio(393 / proportion, contentMode: .fit)
            .frame(maxWidth: .infinity)
            .overlay {
                GeometryReader { geo in
                    let width = max(geo.size.width, 1)
                    ZStack(alignment: .topLeading) {
                        photo(after, geo.size)
                        photo(before, geo.size)
                            .mask(alignment: .leading) { Rectangle().frame(width: width * split) }
                        handle(width: width, height: geo.size.height)
                    }
                    .contentShape(Rectangle())
                    .gesture(SpatialTapGesture().onEnded { value in
                        withAnimation(.easeOut(duration: 0.2)) { split = min(1, max(0, value.location.x / width)) }
                    })
                    .coordinateSpace(name: "slider")
                }
            }
            .clipped()
            .overlay(alignment: .bottomLeading) { sideTag("compare.before", isShown: split > 0.3) }
            .overlay(alignment: .bottomTrailing) { sideTag("compare.after", isShown: split < 0.7) }
            .accessibilityElement()
            .accessibilityLabel(T("compare.a11y"))
            .accessibilityValue(Text(Double(split), format: .percent.precision(.fractionLength(0))))
            .accessibilityAdjustableAction { direction in
                switch direction {
                case .increment: split = min(1, split + 0.1)
                case .decrement: split = max(0, split - 0.1)
                @unknown default: break
                }
            }
    }

    /// Das Schild steht nur da, solange von seiner Seite genug zu sehen ist.
    private func sideTag(_ key: String, isShown: Bool) -> some View {
        PhotoTag(text: T(key)).padding(12).opacity(isShown ? 1 : 0).allowsHitTesting(false)
    }

    @ViewBuilder
    private func photo(_ image: UIImage?, _ size: CGSize) -> some View {
        if let image {
            Image(uiImage: image).resizable().scaledToFill()
                .frame(width: size.width, height: size.height)
                .clipped()
        } else {
            NoPhoto(kind: kind).frame(width: size.width, height: size.height)
        }
    }

    private func handle(width: CGFloat, height: CGFloat) -> some View {
        // Am Rand bleibt der Griff ganz im Bild und die Linie fällt weg.
        let middle = min(max(width * split, 30), max(30, width - 30))
        let isInside = split > 0.005 && split < 0.995
        return ZStack {
            Rectangle().fill(.white).frame(width: 3).offset(x: width * split - middle).opacity(isInside ? 1 : 0)
            Image(systemName: "chevron.left.chevron.right")
                .font(.system(size: 15, weight: .semibold))
                .foregroundStyle(Style.onYellow)
                .frame(width: 44, height: 44)
                .background(.white, in: Circle())
        }
        .frame(width: 60, height: height)
        .contentShape(Rectangle())
        .offset(x: middle - 30)
        .highPriorityGesture(
            DragGesture(minimumDistance: 2, coordinateSpace: .named("slider"))
                .onChanged { value in split = min(1, max(0, value.location.x / width)) }
        )
    }
}

/// Zeitspanne einer Aufgabe und Sätze aus der Antwort der KI.
enum TimeText {
    static func range(_ task: PlanTask) -> String {
        task.minutesMin == task.minutesMax ? T("time.single", task.minutesMax) : T("time.range", task.minutesMin, task.minutesMax)
    }

    /// Zeit und Grund in einem Satz: „5 bis 10 Min., weil diese Fläche am schnellsten frei wird.“
    static func timed(_ task: PlanTask) -> String {
        let why = task.why.trimmingCharacters(in: .whitespacesAndNewlines)
        guard let first = why.first else { return range(task) }
        guard first.isLowercase else { return range(task) + " " + sentence(why) }
        return range(task) + ", " + why + (".!?".contains(why.last ?? " ") ? "" : ".")
    }

    /// „weil es schnell geht“ wird zu „Weil es schnell geht.“
    static func sentence(_ text: String) -> String {
        let trimmed = text.trimmingCharacters(in: .whitespacesAndNewlines)
        guard let first = trimmed.first else { return "" }
        let closed = ".!?".contains(trimmed.last ?? " ")
        return first.uppercased() + trimmed.dropFirst() + (closed ? "" : ".")
    }

    /// „15 Minuten“ oder „1 Stunde“.
    static func spoken(_ minutes: Int) -> String {
        minutes == 60 ? T("limit.hour") : T("minutes.many", minutes)
    }

    static func limit(_ minutes: Int) -> String {
        minutes == 60 ? T("limit.hour") : T("limit.minutes", minutes)
    }

    /// „höchstens 15 Min.“: das Limit neben der Zeit der Aufgabe.
    static func most(_ minutes: Int) -> String { T("limit.most") + " " + limit(minutes) }
}

/// „höchstens 15 Min.“ neben dem gelben Knopf: öffnet die Wahl. Das Wort trennt es von der Zeit der Aufgabe auf dem Knopf.
struct LimitFace: View {
    let minutes: Int

    var body: some View {
        VStack(spacing: 0) {
            Text(T("limit.most")).font(.caption)
            HStack(spacing: 4) {
                Text(TimeText.limit(minutes)).font(.subheadline.weight(.semibold))
                Image(systemName: "chevron.down").font(.system(size: 10, weight: .semibold))
            }
        }
        .lineLimit(1)
        .minimumScaleFactor(0.7)
        .foregroundStyle(Style.ink)
        .dynamicTypeSize(...DynamicTypeSize.xLarge)
        .padding(.horizontal, 12)
        .frame(minWidth: 88, maxWidth: 104, minHeight: 56, maxHeight: 56)
        .background(Style.soft, in: Capsule())
        .contentShape(Capsule())
    }
}

/// Dasselbe in größter Schrift als eine Zeile unter dem gelben Knopf.
struct LimitLine: View {
    let minutes: Int

    var body: some View {
        HStack(spacing: 8) {
            Text(TimeText.most(minutes)).font(.body).lineLimit(1).minimumScaleFactor(0.5)
            Image(systemName: "chevron.down").font(.footnote.weight(.semibold)).accessibilityHidden(true)
        }
        .foregroundStyle(Style.ink)
        .frame(maxWidth: .infinity, minHeight: 44)
        .contentShape(Rectangle())
    }
}

/// Wahl der längsten Zeit am Stück: 5, 15 oder 60 Minuten.
struct LimitMenu<Face: View>: View {
    @AppStorage(AppRecipe.limitKey) private var stored = 0
    /// „höchstens 15 Min.“ auch in der Auswahl, wenn die Seite selbst das Limit nicht nennt.
    let namesMost: Bool
    let face: (Int) -> Face

    init(namesMost: Bool = false, @ViewBuilder face: @escaping (Int) -> Face) {
        self.namesMost = namesMost
        self.face = face
    }

    var body: some View {
        let current = stored > 0 ? stored : AppRecipe.sessionMinutes
        Menu {
            Section(T("limit.title")) {
                Picker(T("limit.title"), selection: Binding(get: { current }, set: { stored = $0; Haptics.tick() })) {
                    ForEach(AppRecipe.limits, id: \.self) { Text(namesMost ? TimeText.most($0) : TimeText.limit($0)).tag($0) }
                }
            }
        } label: { face(current) }
        // In der neuen Fassung heißt der Knopf für VoiceOver und Sprachsteuerung so, wie er zu sehen ist.
        .accessibilityLabel(T(namesMost ? "limit.change" : "limit.title"))
        .accessibilityValue(TimeText.most(current))
    }
}
