import SwiftUI
import UIKit
import Vision
import PhotoCore

/// Was das iPhone über ein Foto weiß, um den Streifen richtig auszuschneiden. Alles auf dem Gerät gerechnet.
struct SmileLook: Equatable, Sendable {
    /// Mund im Bild (0 bis 1, Ursprung oben links, in der gezeigten Richtung). `nil` = nicht gefunden.
    var mouth: CGRect?
    /// Das Blatt liegt im gespeicherten Foto rechts: gespiegelt zeigen, so wie der Nutzer sich in der Vorschau gesehen hat.
    var isMirrored = false
    /// Links liegt eine helle, gleichmäßige Fläche: Das Datum steht direkt darauf.
    var hasPaper = false
    /// Äußerer Lippenrand, in der gezeigten Richtung. `nil` = nicht gefunden.
    var lips: LipLine?
}

struct SmilePicture: @unchecked Sendable {
    let image: UIImage
    let look: SmileLook
}

/// Ausschnitt eines Fotos für einen Streifen: gleiche Mundbreite an gleicher Stelle, damit Streifen untereinander vergleichbar sind.
enum StripCrop {
    /// Mundbreite im Verhältnis zur Streifenbreite.
    static let mouthShare: CGFloat = 0.56
    /// Mundmitte im Verhältnis zur Streifenbreite.
    static let mouthX: CGFloat = 0.61

    /// Lage und Größe des ganzen Fotos relativ zum Streifen. Der Streifen ist immer ganz gefüllt.
    static func frame(image: CGSize, mouth: CGRect?, strip: CGSize, anchorY: CGFloat = 0.5,
                      share: CGFloat = StripCrop.mouthShare, middleX: CGFloat = StripCrop.mouthX) -> CGRect {
        guard image.width > 0, image.height > 0, strip.width > 0, strip.height > 0 else { return CGRect(origin: .zero, size: strip) }
        let fill = max(strip.width / image.width, strip.height / image.height)
        var scale = fill
        var center = CGPoint(x: 0.5, y: 0.5)
        var targetX: CGFloat = 0.5
        if let mouth, mouth.width > 0.05 {
            scale = min(max(strip.width * share / (mouth.width * image.width), fill), fill * 4)
            center = CGPoint(x: mouth.midX, y: mouth.midY)
            targetX = middleX
        }
        let size = CGSize(width: image.width * scale, height: image.height * scale)
        let x = min(max(strip.width * targetX - center.x * size.width, strip.width - size.width), 0)
        let y = min(max(strip.height * anchorY - center.y * size.height, strip.height - size.height), 0)
        return CGRect(x: x, y: y, width: size.width, height: size.height)
    }

    /// Nah (neue Seite „Heute“): Der Mund füllt die Breite, vom Blatt bleibt links ein schmaler Rand zum Farbvergleich.
    static let closeShare: CGFloat = 0.82
    static let closeX: CGFloat = 0.55

    /// Ist der Streifen niedriger als der Mund, fehlt eher etwas von der Unterlippe als von den Schneidezähnen. Ist er höher,
    /// rückt der Mund etwas nach oben: lieber Kinn im Bild als Nase.
    static func closeFrame(image: CGSize, mouth: CGRect?, strip: CGSize, share: CGFloat = StripCrop.closeShare, lift: CGFloat = 0) -> CGRect {
        var anchorY: CGFloat = 0.5
        if let mouth, mouth.width > 0.05, image.width > 0, strip.height > 0 {
            let ratio: CGFloat = (mouth.height * image.height) / (mouth.width * image.width)
            let hidden: CGFloat = strip.width * share * ratio - strip.height
            let shift: CGFloat = hidden > 0 ? 0.15 : 0.1
            anchorY += shift * hidden / strip.height
        }
        return frame(image: image, mouth: mouth, strip: strip, anchorY: anchorY - lift, share: share, middleX: closeX)
    }

    /// Zwei Streifen untereinander: Der Mund rückt etwas nach oben, damit das Schild mit Tag und Stufe unter den Zähnen liegt. Sehr niedrige
    /// Streifen haben dafür keinen Platz.
    static func pairLift(_ strip: CGSize) -> CGFloat { strip.height >= 90 ? 0.07 : 0 }

    /// Mundbreite in zwei Streifen untereinander („Heute“, Vergleich): nah, aber höchstens so groß, dass die Zähne ganz zu sehen sind.
    static func pairShare(image: CGSize, mouth: CGRect?, strip: CGSize) -> CGFloat {
        guard let mouth, mouth.width > 0.05, mouth.height > 0, image.width > 0, image.height > 0, strip.width > 0 else { return mouthShare }
        let ratio: CGFloat = (mouth.height * image.height) / (mouth.width * image.width)
        let fitting: CGFloat = strip.height * 1.3 / (strip.width * ratio)
        return min(max(fitting, 0.5), closeShare)
    }

    /// Wo der Mund im Streifen liegt. Wurde im Foto keiner gefunden: die übliche Lage eines Lächelns neben dem Blatt.
    static func mouthFrame(image: CGSize, mouth: CGRect?, strip: CGSize) -> CGRect {
        guard let mouth, mouth.width > 0.05 else {
            let width = strip.width * 0.65, height = width * 0.49
            let middleX = strip.width * 0.63, middleY = strip.height / 2 + strip.width * 0.024
            return CGRect(x: middleX - width / 2, y: middleY - height / 2, width: width, height: height)
        }
        let photo = frame(image: image, mouth: mouth, strip: strip)
        return CGRect(x: photo.minX + mouth.minX * photo.width, y: photo.minY + mouth.minY * photo.height,
                      width: mouth.width * photo.width, height: mouth.height * photo.height)
    }
}

/// Sucht Mund und Blatt im Foto.
enum SmileFinder {
    static func picture(_ image: UIImage) -> SmilePicture {
        let upright = ImagePrep.resized(image, maxSide: 1400)
        return SmilePicture(image: upright, look: look(upright))
    }

    /// Klein und ohne die langsame Suche nach dem Mund: steht da, bis das untersuchte Foto fertig ist.
    static func preview(_ data: Data) -> SmilePicture? {
        guard let image = ImagePrep.downsampled(data: data, maxSide: 480) else { return nil }
        return withSampleLips(SmilePicture(image: image, look: look(image, findsMouth: false)), data: data)
    }

    /// Beispielfotos sind reine Mund-Ausschnitte: Dort findet das iPhone kein Gesicht, der Lippenrand ist gemessen.
    static func withSampleLips(_ found: SmilePicture, data: Data) -> SmilePicture {
        guard !found.look.isMirrored, let lips = Sample.lips(of: data) else { return found }
        var look = found.look
        look.lips = lips
        return SmilePicture(image: found.image, look: look)
    }

    static func look(_ image: UIImage, findsMouth: Bool = true) -> SmileLook {
        guard let cg = image.cgImage else { return SmileLook() }
        let contour = findsMouth ? findLips(in: cg) : nil
        let mouth = contour.flatMap { box(of: $0) }
        let lips = contour.flatMap { LipLine(contour: $0) }
        guard let grid = LumaGrid(cg) else { return SmileLook(mouth: mouth, lips: lips) }
        let size = CGSize(width: cg.width, height: cg.height)
        let flipped = mouth.map { CGRect(x: 1 - $0.maxX, y: $0.minY, width: $0.width, height: $0.height) }
        let left = grid.isPaper(paperArea(image: size, mouth: mouth))
        let area = paperArea(image: size, mouth: flipped)
        let right = grid.isPaper(CGRect(x: 1 - area.maxX, y: area.minY, width: area.width, height: area.height))
        let isMirrored = !left && right
        return SmileLook(mouth: isMirrored ? flipped : mouth, isMirrored: isMirrored, hasPaper: left || right,
                         lips: isMirrored ? lips?.mirrored : lips)
    }

    /// Wo im Foto das Datum zu stehen kommt (0 bis 1).
    static func paperArea(image: CGSize, mouth: CGRect?) -> CGRect {
        let strip = CGSize(width: 393, height: 150)
        let frame = StripCrop.frame(image: image, mouth: mouth, strip: strip)
        guard frame.width > 0, frame.height > 0 else { return CGRect(x: 0, y: 0, width: 0.2, height: 1) }
        return CGRect(x: (12 - frame.minX) / frame.width, y: (45 - frame.minY) / frame.height, width: 84 / frame.width, height: 60 / frame.height)
    }

    /// Umriss der Lippen (0 bis 1, Ursprung oben links).
    private static func findLips(in image: CGImage) -> [CGPoint]? {
        let request = VNDetectFaceLandmarksRequest()
        try? VNImageRequestHandler(cgImage: image, options: [:]).perform([request])
        let faces: [VNFaceObservation] = request.results ?? []
        guard let face = faces.max(by: { $0.boundingBox.width < $1.boundingBox.width }),
              let lips = face.landmarks?.outerLips, lips.pointCount > 2 else { return nil }
        let box = face.boundingBox
        return lips.normalizedPoints.map { point in
            CGPoint(x: box.minX + CGFloat(point.x) * box.width, y: 1 - (box.minY + CGFloat(point.y) * box.height))
        }
    }

    private static func box(of contour: [CGPoint]) -> CGRect? {
        let xs = contour.map { $0.x }
        let ys = contour.map { $0.y }
        guard let x0 = xs.min(), let x1 = xs.max(), let y0 = ys.min(), let y1 = ys.max(), x1 > x0 else { return nil }
        return CGRect(x: x0, y: y0, width: x1 - x0, height: y1 - y0)
    }
}

/// Helligkeit eines Fotos in 64 mal 64 Feldern, um eine helle, gleichmäßige Fläche zu erkennen.
struct LumaGrid {
    static let side = 64
    let values: [Double]

    init(values: [Double]) { self.values = values }

    init?(_ image: CGImage) {
        let side = Self.side
        var pixels = [UInt8](repeating: 0, count: side * side * 4)
        let isDrawn: Bool = pixels.withUnsafeMutableBytes { buffer in
            guard let context = CGContext(data: buffer.baseAddress, width: side, height: side, bitsPerComponent: 8, bytesPerRow: side * 4,
                                          space: CGColorSpaceCreateDeviceRGB(),
                                          bitmapInfo: CGImageAlphaInfo.premultipliedLast.rawValue) else { return false }
            context.interpolationQuality = .medium
            context.draw(image, in: CGRect(x: 0, y: 0, width: side, height: side))
            return true
        }
        guard isDrawn else { return nil }
        values = (0..<side * side).map { index in
            let red = Double(pixels[index * 4]), green = Double(pixels[index * 4 + 1]), blue = Double(pixels[index * 4 + 2])
            return (0.299 * red + 0.587 * green + 0.114 * blue) / 255
        }
    }

    /// Hell genug für dunkle Schrift und fast ohne Zeichnung.
    func isPaper(_ area: CGRect) -> Bool {
        let side = Self.side
        func cell(_ value: CGFloat) -> Int { min(max(Int(value * CGFloat(side)), 0), side - 1) }
        guard area.width > 0, area.height > 0, values.count == side * side else { return false }
        var picked: [Double] = []
        for row in cell(area.minY)...cell(area.maxY) {
            for column in cell(area.minX)...cell(area.maxX) { picked.append(values[row * side + column]) }
        }
        let mean = picked.reduce(0, +) / Double(picked.count)
        let spread = (picked.map { ($0 - mean) * ($0 - mean) }.reduce(0, +) / Double(picked.count)).squareRoot()
        return mean > 0.6 && spread < 0.05
    }
}

/// Fertig untersuchte Fotos, damit Rollen und Seitenwechsel flüssig bleiben. Nur im Arbeitsspeicher.
@MainActor
enum SmileAlbum {
    private final class Entry {
        let picture: SmilePicture
        init(_ picture: SmilePicture) { self.picture = picture }
    }

    private static let cache: NSCache<NSString, Entry> = {
        let cache = NSCache<NSString, Entry>()
        cache.countLimit = 30
        return cache
    }()

    /// Laufende Untersuchungen: Steht dasselbe Foto groß und klein auf einer Seite, wird es nur einmal untersucht.
    private static var running: [String: Task<SmilePicture?, Never>] = [:]

    static func clear() {
        cache.removeAllObjects()
        running.removeAll()
    }

    static func cached(_ id: String) -> SmilePicture? { cache.object(forKey: id as NSString)?.picture }

    static func picture(_ id: String, data: Data?) async -> SmilePicture? {
        if let ready = cached(id) { return ready }
        guard let data else { return nil }
        if let current = running[id] { return await current.value }
        let task = Task.detached(priority: .userInitiated) { () -> SmilePicture? in
            guard let image = ImagePrep.downsampled(data: data, maxSide: 1400) else { return nil }
            return SmileFinder.withSampleLips(SmileFinder.picture(image), data: data)
        }
        running[id] = task
        let picture = await task.value
        running[id] = nil
        if let picture { cache.setObject(Entry(picture), forKey: id as NSString) }
        return picture
    }

    /// Lädt das Foto eines Eintrags, gerechnet wird im Hintergrund. Die Suche nach dem Mund kann beim ersten Mal Sekunden dauern:
    /// Mit `hasPreview` steht so lange schon eine kleine Vorschau da.
    static func load(_ check: SmileCheck, hasPreview: Bool, show: (SmilePicture) -> Void) async {
        // Zwischen Aufbau und Start der Aufgabe kann das Foto gelöscht worden sein.
        guard !check.isGone else { return }
        let id: String = check.id.uuidString
        if let ready = cached(id) { return show(ready) }
        guard let data = check.photo else { return }
        if hasPreview {
            let small = await Task.detached(priority: .userInitiated) { SmileFinder.preview(data) }.value
            if let small, !Task.isCancelled { show(small) }
        }
        if let full = await picture(id, data: data), !Task.isCancelled { show(full) }
    }
}

/// Beispielbilder der App, mit KI erzeugt, das Blatt ist nachgestellt (siehe BILDNACHWEISE.md). Überall als Beispiel beschriftet.
enum Sample: String {
    case first = "beispiel-1", second = "beispiel-2", lamplit = "beispiel-3-lampe", fourth = "beispiel-4", today = "demo-scan"
    /// Andere Menschen als in der Reihe: Einstieg (dasselbe Lächeln am Fenster und unter der Lampe) und erster Tag.
    case welcomeWindow = "einstieg-fenster", welcomeLamp = "einstieg-lampe", firstDay = "erster-tag"

    var data: Data? {
        Bundle.main.url(forResource: rawValue, withExtension: "jpg").flatMap { try? Data(contentsOf: $0) }
    }

    /// Die Beispiele sind schon ausgeschnitten: Mund in der Mitte, Blatt links.
    var picture: SmilePicture? {
        data.flatMap { UIImage(data: $0) }.map { SmilePicture(image: $0, look: SmileLook(hasPaper: true)) }
    }
}

/// Fotostreifen: randlos, ohne Ecken. Das Datum steht auf dem Blatt im Foto; ohne Blatt bekommt es einen weißen Grund.
struct SmileStrip: View {
    let picture: SmilePicture?
    let height: CGFloat
    var label: String?
    var note: String?
    var isSmall = false
    /// Höhe der Mundmitte im Streifen (0 bis 1).
    var anchorY: CGFloat = 0.5
    /// Höhe der Beschriftung im Streifen (0 bis 1).
    var labelY: CGFloat = 0.5
    /// Kamera: gleiches weißes Schild wie „Jetzt“ darunter, auch wenn das Datum auf dem Blatt stünde.
    var hasTag = false
    /// Neue Seite „Heute“: Datum als kleines Schild unten links im Foto statt auf dem Blatt.
    var hasCornerDate = false
    /// Der Mund füllt die Breite (`StripCrop.closeFrame`).
    var isClose = false

    var body: some View {
        photo
            .frame(height: height)
            .frame(maxWidth: .infinity)
            .clipped()
            .overlay(alignment: .leading) {
                if let label, !hasCornerDate {
                    caption(label)
                        .offset(y: (labelY - 0.5) * height)
                        .padding(.leading, needsGround || picture == nil ? 12 : Smile.margin)
                }
            }
            .overlay(alignment: .bottomLeading) {
                if let label, hasCornerDate { CornerDate(text: label) }
            }
            .contentShape(Rectangle())
    }

    private func place(_ picture: SmilePicture, in strip: CGSize) -> CGRect {
        let size: CGSize = picture.image.size
        guard isClose else { return StripCrop.frame(image: size, mouth: picture.look.mouth, strip: strip, anchorY: anchorY) }
        return StripCrop.closeFrame(image: size, mouth: picture.look.mouth ?? picture.look.lips?.box, strip: strip)
    }

    @ViewBuilder
    private var photo: some View {
        if let picture {
            GeometryReader { geo in
                let frame = place(picture, in: geo.size)
                Image(uiImage: picture.image)
                    .resizable()
                    .frame(width: frame.width, height: frame.height)
                    .scaleEffect(x: picture.look.isMirrored ? -1 : 1, y: 1)
                    .offset(x: frame.minX, y: frame.minY)
            }
            .allowsHitTesting(false)
        } else {
            Smile.soft
        }
    }

    private func caption(_ text: String) -> some View {
        VStack(alignment: .leading, spacing: 0) {
            // Klein genug, dass „28. Nov.“ und „Späteres Foto“ vor der Blattkante enden.
            Text(text).font(isSmall ? .footnote.weight(.semibold) : .title3.weight(.semibold))
            if let note { Text(note).font(.footnote.weight(.medium)) }
        }
        .lineLimit(2)
        .minimumScaleFactor(0.7)
        .foregroundStyle(picture == nil ? Smile.ink : Smile.paperInk)
        .padding(needsGround ? 8 : 0)
        .background(needsGround ? Color.white : Color.clear, in: RoundedRectangle(cornerRadius: 8, style: .continuous))
        .frame(maxWidth: 100, alignment: .leading)
        // Das Blatt im Foto wächst nicht mit: Bei großer Schrift steht das Datum über dem Streifen (siehe `CheckStrip`).
        .dynamicTypeSize(...DynamicTypeSize.xLarge)
    }

    private var needsGround: Bool { picture.map { hasTag || !$0.look.hasPaper } ?? false }
}

/// Datum als kleines Schild unten links im Foto. Dunkel, weil es halb auf dem weißen Blatt und halb auf der Haut liegt.
struct CornerDate: View {
    let text: String
    /// Auf niedrigen Streifen kleiner und näher am Rand, damit die Zähne frei bleiben.
    var isSmall = false

    var body: some View {
        Text(text)
            .font((isSmall ? Font.footnote : .subheadline).weight(.semibold))
            .lineLimit(1)
            .foregroundStyle(Color.white)
            .padding(.horizontal, 8)
            .padding(.vertical, isSmall ? 2 : 4)
            .background(Smile.paperInk, in: RoundedRectangle(cornerRadius: 6, style: .continuous))
            .padding(.leading, Smile.margin)
            .padding(.bottom, isSmall ? 5 : 10)
            .dynamicTypeSize(...DynamicTypeSize.xxLarge)
    }
}

/// Datum über einem Streifen bei Bedienungshilfe-Schriften. Es bleibt kleiner als der Seitentitel (höchstens 50 pt).
struct StripDate: View {
    let text: String
    /// Geschätzte Stufe hinter dem Datum, in derselben Zeile.
    var value: String?

    init(_ text: String, value: String? = nil) {
        self.text = text
        self.value = value
    }

    var body: some View {
        HStack(alignment: .firstTextBaseline, spacing: 12) {
            Text(text).font(.headline).foregroundStyle(Smile.ink)
            if let value { Text(value).font(.body).foregroundStyle(Smile.mute).lineLimit(1).minimumScaleFactor(0.6) }
        }
        .dynamicTypeSize(...DynamicTypeSize.accessibility2)
    }
}

/// Unter zwei Fotos: für jeden Tag die geschätzte Stufe und ihre Spanne auf der schmalen Leiste aus dem Verlauf.
struct ShadeSteps: View {
    @Environment(\.dynamicTypeSize) private var typeSize
    struct Side {
        let label: String
        let stage: Int
        let range: ClosedRange<Int>
    }

    let before: Side
    let after: Side

    private var isLarge: Bool { typeSize.isAccessibilitySize }
    private var ladderWidth: CGFloat { isLarge ? 240 : 150 }

    var body: some View {
        let layout = isLarge ? AnyLayout(VStackLayout(alignment: .leading, spacing: 16)) : AnyLayout(HStackLayout(spacing: 20))
        layout {
            column(before, isNewest: false)
            column(after, isNewest: true)
        }
        .padding(.horizontal, Smile.margin)
        .padding(.top, 12)
        .dynamicTypeSize(...DynamicTypeSize.accessibility2)
    }

    private func column(_ side: Side, isNewest: Bool) -> some View {
        VStack(alignment: .leading, spacing: 4) {
            HStack(alignment: .firstTextBaseline, spacing: 8) {
                Text(T("history.step", side.stage)).font(.title3.weight(.semibold)).foregroundStyle(Smile.ink)
                Text(side.label).font(.footnote).foregroundStyle(Smile.mute)
            }
            MiniLadder(stage: side.stage, width: ladderWidth, isNewest: isNewest, range: side.range)
            HStack(spacing: 4) {
                Text(T("ladder.light"))
                Spacer(minLength: 0)
                Text(T("ladder.dark"))
            }
            .font(.caption).foregroundStyle(Smile.mute)
            .frame(width: ladderWidth)
            Text(T("shade.estimated", side.range.lowerBound, side.range.upperBound)).font(.footnote).foregroundStyle(Smile.mute)
        }
        .lineLimit(1)
        .minimumScaleFactor(0.6)
        .frame(maxWidth: .infinity, alignment: .leading)
        .accessibilityElement(children: .combine)
    }
}

/// Vergleich zweier Fotos auf einer gemeinsamen Farbleiste: links das frühere, rechts das neue, darunter beide Spannen.
struct SharedLadder: View {
    @Environment(\.dynamicTypeSize) private var typeSize
    let before: ShadeSteps.Side
    let after: ShadeSteps.Side

    private var isLarge: Bool { typeSize.isAccessibilitySize }

    var body: some View {
        VStack(alignment: .leading, spacing: 10) {
            let layout = isLarge ? AnyLayout(VStackLayout(alignment: .leading, spacing: 12)) : AnyLayout(HStackLayout(spacing: 20))
            layout {
                column(before, alignment: .leading)
                column(after, alignment: isLarge ? .leading : .trailing)
            }
            .dynamicTypeSize(...DynamicTypeSize.accessibility2)
            ShadeLadder(range: after.range, label: after.label, earlier: before.range, earlierLabel: before.label)
        }
    }

    private func column(_ side: ShadeSteps.Side, alignment: HorizontalAlignment) -> some View {
        VStack(alignment: alignment, spacing: 2) {
            HStack(alignment: .firstTextBaseline, spacing: 8) {
                Text(side.label).font(.footnote).foregroundStyle(Smile.mute)
                Text(T("history.step", side.stage)).font(.title3.weight(.semibold)).foregroundStyle(Smile.ink)
            }
            Text(T("shade.estimated", side.range.lowerBound, side.range.upperBound)).font(.footnote).foregroundStyle(Smile.mute)
        }
        .lineLimit(1)
        .minimumScaleFactor(0.6)
        .frame(maxWidth: .infinity, alignment: alignment == .trailing ? .trailing : .leading)
        .accessibilityElement(children: .combine)
    }
}

extension SmileCheck {
    var shadeSide: ShadeSteps.Side {
        ShadeSteps.Side(label: Day.short(date), stage: stage, range: shadeRange)
    }
}

/// Umriss eines lächelnden Mundes, zum Ausrichten über dem laufenden Bild: spitze Mundwinkel und Lippenbogen wie beim Lächeln.
/// Die Seite legt ihn mit etwas Luft um die Lippen (`CapturePage.outline`).
struct MouthOutline: Shape {
    func path(in rect: CGRect) -> Path {
        func point(_ x: CGFloat, _ y: CGFloat) -> CGPoint { CGPoint(x: rect.minX + x * rect.width, y: rect.minY + y * rect.height) }
        var path = Path()
        path.move(to: point(0, 0.14))
        path.addCurve(to: point(0.5, 0.04), control1: point(0.2, 0.1), control2: point(0.38, -0.05))
        path.addCurve(to: point(1, 0.14), control1: point(0.62, -0.05), control2: point(0.8, 0.1))
        path.addCurve(to: point(0.5, 1), control1: point(0.88, 0.62), control2: point(0.7, 1))
        path.addCurve(to: point(0, 0.14), control1: point(0.3, 1), control2: point(0.12, 0.62))
        path.closeSubpath()
        return path
    }
}

/// Streifen eines gespeicherten Fotos. Bei Bedienungshilfe-Schriften steht das Datum ganz über dem Foto.
struct CheckStrip: View {
    @Environment(\.dynamicTypeSize) private var typeSize
    let check: SmileCheck
    let height: CGFloat
    var isSmall = false
    var note: String?
    var label: String?
    var anchorY: CGFloat = 0.5
    var labelY: CGFloat = 0.5
    var hasTag = false
    /// Neue Seite „Heute“: kleines Schild unten links und sofort eine Vorschau.
    var hasCornerDate = false
    var isClose = false
    /// Nur bei Bedienungshilfe-Schriften, neben dem Datum.
    var value: String?
    @State private var picture: SmilePicture?

    private var title: String { label ?? Day.short(check.date) }

    /// Gerade gelöscht: Bis die Liste ohne das Foto dasteht, bleibt nur sein Platz.
    var body: some View {
        if check.isGone { Color.clear.frame(height: height) } else { strip }
    }

    private var strip: some View {
        VStack(alignment: .leading, spacing: 6) {
            if typeSize.isAccessibilitySize {
                StripDate(title, value: value).padding(.horizontal, Smile.margin)
            }
            SmileStrip(picture: SmileAlbum.cached(check.id.uuidString) ?? picture, height: height,
                       label: typeSize.isAccessibilitySize ? nil : title, note: note, isSmall: isSmall, anchorY: anchorY, labelY: labelY, hasTag: hasTag,
                       hasCornerDate: hasCornerDate, isClose: isClose)
        }
        .task(id: check.id) {
            await SmileAlbum.load(check, hasPreview: hasCornerDate) { found in
                // Von der Vorschau zum gefundenen Mund gleitet das Bild, statt zu springen.
                let isFirst: Bool = picture == nil
                withAnimation(isFirst || UIAccessibility.isReduceMotionEnabled ? nil : .smooth(duration: 0.35)) { picture = found }
            }
        }
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(spoken)
    }

    private var spoken: String {
        let value = check.countsInTrend ? T("strip.a11y.range", check.lowStage, check.highStage) : T("history.notCounted")
        return [Day.long(check.date), value, T("comparability.\(check.comparability.rawValue)")].joined(separator: ", ")
    }
}

/// Platz für ein Foto, das noch kommt: links das weiße Blatt mit dem Datum, rechts, wo sonst das Lächeln ist, was zu tun ist.
struct SheetStrip<Content: View>: View {
    @Environment(\.dynamicTypeSize) private var typeSize
    let label: String
    let height: CGFloat
    let content: Content

    init(label: String, height: CGFloat, @ViewBuilder content: () -> Content) {
        self.label = label
        self.height = height
        self.content = content()
    }

    private var isLarge: Bool { typeSize.isAccessibilitySize }

    var body: some View {
        VStack(spacing: 0) {
            Rule()
            if isLarge { stacked } else { sideBySide }
        }
        .accessibilityElement(children: .combine)
    }

    private var sideBySide: some View {
        HStack(spacing: 0) {
            Text(label).font(.title3.weight(.semibold)).foregroundStyle(Smile.ink)
                .lineLimit(2).minimumScaleFactor(0.7)
                .frame(width: 104, alignment: .leading)
                .padding(.leading, Smile.margin)
            details.padding(.leading, 28)
        }
        .padding(.vertical, 12)
        .frame(maxWidth: .infinity, minHeight: height, alignment: .leading)
        .background { PhotoSpace().fill(Smile.soft) }
    }

    private var stacked: some View {
        VStack(alignment: .leading, spacing: 6) {
            StripDate(label)
            details
        }
        .padding(.vertical, 16)
        .padding(.leading, Smile.margin)
        .frame(maxWidth: .infinity, alignment: .leading)
    }

    private var details: some View {
        VStack(alignment: .leading, spacing: 2) { content }
            .fixedSize(horizontal: false, vertical: true)
            .frame(maxWidth: .infinity, alignment: .leading)
            .padding(.trailing, Smile.margin)
    }
}

/// Rechts neben dem Blatt: der Name des Fotos und wie es aussehen soll. Bei größter Schrift reicht der Text.
struct SheetSample: View {
    @Environment(\.dynamicTypeSize) private var typeSize
    let sample: Sample
    let title: String
    let detail: String
    @State private var picture: SmilePicture?

    var body: some View {
        if typeSize.isAccessibilitySize {
            SheetText(title: title, detail: detail)
        } else {
            HStack(spacing: 8) {
                SheetText.stack(title: title, detail: T("sample.label"))
                // Das ganze Beispielfoto (1400 × 820), rechts am Rand wie jedes Foto der App.
                SmileStrip(picture: picture, height: 70).frame(width: 120)
            }
            .padding(.trailing, -Smile.margin)
            .onAppear { if picture == nil { picture = sample.picture } }
            .accessibilityElement(children: .ignore)
            .accessibilityLabel([title, detail].joined(separator: ". "))
        }
    }
}

extension SheetStrip where Content == SheetText {
    init(label: String, height: CGFloat, title: String, detail: String) {
        self.init(label: label, height: height) { SheetText(title: title, detail: detail) }
    }
}

/// Leeres Blatt als Knopf: links steht, was auf das Blatt kommt, rechts, wohin der Tipp führt.
struct SheetButton: View {
    let label: String
    let height: CGFloat
    let title: String
    let detail: String
    let action: () -> Void

    var body: some View {
        Button {
            Haptics.tick()
            action()
        } label: {
            SheetStrip(label: label, height: height) {
                SheetText(title: title, detail: detail).padding(.trailing, 20)
            }
            .multilineTextAlignment(.leading)
            .overlay(alignment: .trailing) {
                RowSymbol().padding(.trailing, Smile.margin)
            }
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
    }
}

struct SheetText: View {
    let title: String
    let detail: String

    static func stack(title: String, detail: String) -> some View {
        VStack(alignment: .leading, spacing: 2) { SheetText(title: title, detail: detail) }
            .frame(maxWidth: .infinity, alignment: .leading)
    }

    var body: some View {
        Text(title).font(.body.weight(.semibold)).foregroundStyle(Smile.ink)
        Text(detail).font(.subheadline).foregroundStyle(Smile.mute)
    }
}

/// Fläche rechts vom Blatt, mit der leicht schrägen Kante, die das Blatt auch im Foto hat.
private struct PhotoSpace: Shape {
    func path(in rect: CGRect) -> Path {
        var path = Path()
        path.move(to: CGPoint(x: rect.minX + 138, y: rect.minY))
        path.addLine(to: CGPoint(x: rect.maxX, y: rect.minY))
        path.addLine(to: CGPoint(x: rect.maxX, y: rect.maxY))
        path.addLine(to: CGPoint(x: rect.minX + 126, y: rect.maxY))
        path.closeSubpath()
        return path
    }
}

/// Zwei Beispielstreifen untereinander (Einstieg und Bezahlseite).
struct SamplePair: View {
    let top: Sample
    let bottom: Sample
    let topLabel: String
    let bottomLabel: String
    let topHeight: CGFloat
    let bottomHeight: CGFloat
    var isSmall = false
    var topAnchor: CGFloat = 0.5
    @State private var pictures: [SmilePicture?] = []

    var body: some View {
        VStack(spacing: 0) {
            SmileStrip(picture: pictures.first ?? nil, height: topHeight, label: topLabel, isSmall: isSmall, anchorY: topAnchor, labelY: topAnchor)
            SmileStrip(picture: pictures.last ?? nil, height: bottomHeight, label: bottomLabel, isSmall: isSmall)
        }
        .onAppear { if pictures.isEmpty { pictures = [top.picture, bottom.picture] } }
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(T("sample.a11y", topLabel, bottomLabel))
    }
}

extension Color {
    /// Farbe einer Stufe der Leiste (nur Darstellung).
    static func shade(_ stage: Int) -> Color {
        let c = ShadeScale.color(of: stage)
        return Color(red: c.red, green: c.green, blue: c.blue)
    }
}

/// Die Farbleiste: 16 Felder von hell nach dunkel, die heutige Spanne kräftig eingerahmt, die erste Spanne fein.
struct ShadeLadder: View {
    let range: ClosedRange<Int>
    var label: String?
    var earlier: ClosedRange<Int>?
    var earlierLabel: String?

    var body: some View {
        VStack(alignment: .leading, spacing: 6) {
            GeometryReader { geo in
                let cell = geo.size.width / CGFloat(ShadeScale.count)
                ZStack(alignment: .topLeading) {
                    bar.frame(height: 22).offset(y: 29)
                    if let earlier {
                        box(earlier, cell: cell, color: Smile.mute, line: 1.5)
                        if let earlierLabel { mark(earlierLabel, for: earlier, cell: cell, width: geo.size.width, isStrong: false) }
                    }
                    box(range, cell: cell, color: Smile.accent, line: 2.5)
                    if let label { mark(label, for: range, cell: cell, width: geo.size.width, isStrong: true) }
                }
            }
            .frame(height: 58)
            HStack {
                Text(T("ladder.light"))
                Spacer()
                Text(T("ladder.dark"))
            }
            .font(.footnote)
            .foregroundStyle(Smile.mute)
        }
        // Die Beschriftungen gehören zu festen Feldern der Leiste; die Aussage steht groß im Titel.
        .dynamicTypeSize(...DynamicTypeSize.xLarge)
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(T("ladder.a11y", range.lowerBound, range.upperBound))
    }

    private var bar: some View {
        HStack(spacing: 0) {
            ForEach(1...ShadeScale.count, id: \.self) { Color.shade($0) }
        }
        .clipShape(RoundedRectangle(cornerRadius: 5, style: .continuous))
        .overlay { RoundedRectangle(cornerRadius: 5, style: .continuous).strokeBorder(Color.black.opacity(0.1), lineWidth: 1) }
    }

    /// Rahmen in der Farbe seiner Beschriftung. Er liegt auf einem Streifen Seitenfarbe, damit er sich hell wie dunkel von
    /// den hellen Feldern abhebt.
    private func box(_ span: ClosedRange<Int>, cell: CGFloat, color: Color, line: CGFloat) -> some View {
        SpanFrame(color: color, line: line, gap: 2)
            .frame(width: CGFloat(span.count) * cell, height: 22 + 10)
            .offset(x: CGFloat(span.lowerBound - 1) * cell, y: 29 - 5)
    }

    /// Beschriftung über der Mitte der Spanne, am Rand nach innen geschoben. Liegen beide Spannen fast übereinander,
    /// weicht die ältere zur Seite.
    private func mark(_ text: String, for span: ClosedRange<Int>, cell: CGFloat, width: CGFloat, isStrong: Bool) -> some View {
        var middle = (CGFloat(span.lowerBound + span.upperBound) / 2 - 0.5) * cell
        if !isStrong {
            let main = (CGFloat(range.lowerBound + range.upperBound) / 2 - 0.5) * cell
            let gap: CGFloat = 62
            if abs(middle - main) < gap { middle = middle < main || main + gap > width - 30 ? main - gap : main + gap }
        }
        return Text(text)
            .font(.footnote.weight(isStrong ? .semibold : .regular))
            .foregroundStyle(isStrong ? Smile.accent : Smile.mute)
            .lineLimit(1)
            .fixedSize()
            .frame(width: 80)
            .offset(x: min(max(middle, 30), width - 30) - 40)
    }
}

/// Rahmen um eine Spanne: Linie, innen ein schmaler Streifen in der Seitenfarbe.
private struct SpanFrame: View {
    let color: Color
    let line: CGFloat
    let gap: CGFloat

    var body: some View {
        ZStack {
            RoundedRectangle(cornerRadius: 6, style: .continuous).strokeBorder(Smile.page, lineWidth: line + gap)
            RoundedRectangle(cornerRadius: 6, style: .continuous).strokeBorder(color, lineWidth: line)
        }
    }
}

/// Kleine Farbleiste. Im Verlauf rahmt sie die geschätzte Stufe ein, unter zwei Fotos die ganze Spanne.
struct MiniLadder: View {
    let stage: Int
    let width: CGFloat
    /// Das neueste Foto trägt die Akzentfarbe, wie „heute“ auf der großen Leiste.
    var isNewest = false
    var range: ClosedRange<Int>?

    private var cell: CGFloat { width / CGFloat(ShadeScale.count) }
    private var frameWidth: CGFloat { max(CGFloat(range?.count ?? 1) * cell, 11) }
    /// Mitte des Rahmens in Feldern.
    private var middle: CGFloat {
        guard let range else { return CGFloat(stage) - 0.5 }
        return CGFloat(range.lowerBound + range.upperBound) / 2 - 0.5
    }

    var body: some View {
        ZStack(alignment: .topLeading) {
            HStack(spacing: 0) {
                ForEach(1...ShadeScale.count, id: \.self) { Color.shade($0) }
            }
            .frame(width: width, height: 10)
            .clipShape(RoundedRectangle(cornerRadius: 3, style: .continuous))
            .overlay { RoundedRectangle(cornerRadius: 3, style: .continuous).strokeBorder(Color.black.opacity(0.15), lineWidth: 1) }
            .offset(y: 4)
            SpanFrame(color: isNewest ? Smile.accent : Smile.mute, line: 2, gap: 1)
                .frame(width: frameWidth, height: 18)
                .offset(x: min(max(middle * cell - frameWidth / 2, 0), width - frameWidth))
        }
        .frame(width: width, height: 18, alignment: .topLeading)
        .accessibilityHidden(true)
    }
}
