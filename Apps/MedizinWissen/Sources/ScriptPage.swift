import CoreImage
import CoreImage.CIFilterBuiltins
import SwiftUI
import UIKit
import Vision

/// Verweis auf eine Skriptseite. Das Foto wird erst beim Anzeigen geladen.
struct PageRef {
    let key: String
    let load: () -> Data?
}

extension Deck {
    /// Seite `number` zählt ab 1. Ob das Foto da ist, zeigt sich erst beim Laden: Alle Fotos nur zum Zählen zu lesen wäre langsam.
    func page(_ number: Int) -> PageRef {
        PageRef(key: "\(id.uuidString)-\(number)", load: { [weak self] in
            guard let self, !self.isGone, number >= 1, number <= self.photos.count else { return nil }
            return self.photos[number - 1]
        })
    }

    /// Fotografierte Seiten, aus denen Karten stammen.
    var pageNumbers: [Int] { Set(cards.filter { $0.fromMaterial && !$0.isOwn && $0.sourcePhoto >= 1 }.map(\.sourcePhoto)).sorted() }
}

extension StudyCard {
    /// Kurze Antwort für Listen; bei Fallfragen ohne Begründung die richtige Antwort selbst.
    var shortAnswer: String {
        back.isEmpty && options.indices.contains(correctIndex) ? options[correctIndex] : SourceFinder.firstSentence(back)
    }

    /// Seite, auf der die Antwort steht (`nil` bei eigenen Karten, Allgemeinwissen und wenn die KI ein Foto nannte, das es nicht gibt).
    var page: PageRef? { fromMaterial && !isOwn && sourcePhoto >= 1 ? deck?.page(sourcePhoto) : nil }
}

/// Geladene Seiten, hell oder für den Dunkelmodus umgerechnet.
enum PageStore {
    private static let cache: NSCache<NSString, UIImage> = {
        let cache = NSCache<NSString, UIImage>()
        cache.countLimit = 14
        return cache
    }()

    static func cached(_ key: String, dark: Bool, evened: Bool = false) -> UIImage? { cache.object(forKey: name(key, dark, evened)) }

    /// Was gerade umgerechnet wird: Fragt eine zweite Ansicht nach derselben Seite, wartet sie mit, statt noch einmal zu rechnen.
    @MainActor private static var running: [String: Task<UIImage?, Never>] = [:]

    /// Auf dem Hauptstrang, weil das Foto aus der Datenbank kommt; umgerechnet wird im Hintergrund.
    @MainActor
    static func image(_ ref: PageRef, dark: Bool, evened: Bool = false, priority: TaskPriority = .userInitiated) async -> UIImage? {
        if let image = cached(ref.key, dark: dark, evened: evened) { return image }
        let key = name(ref.key, dark, evened)
        if let task = running[key as String] { return await task.value }
        guard let data = ref.load() else { return nil }
        let task = Task.detached(priority: priority) { PagePhoto.prepare(data, dark: dark, evened: evened) }
        running[key as String] = task
        let image = await task.value
        running[key as String] = nil
        if let image { cache.setObject(image, forKey: key) }
        return image
    }

    /// Das unbearbeitete Foto, in Sekundenbruchteilen da: Es steht, bis die umgerechnete Seite fertig ist. Bleibt nicht im Speicher.
    @MainActor
    static func plain(_ ref: PageRef) async -> (image: UIImage, isPale: Bool)? {
        guard let data = ref.load() else { return nil }
        return await Task.detached(priority: .userInitiated) { () -> (image: UIImage, isPale: Bool)? in
            guard let image = PagePhoto.prepare(data, dark: false) else { return nil }
            return (image, PagePhoto.isPale(image))
        }.value
    }

    private static func name(_ key: String, _ dark: Bool, _ evened: Bool) -> NSString {
        "\(key)\(dark ? "-dark" : "")\(evened ? "-evened" : "")" as NSString
    }
}

/// Foto der Seite für die Anzeige aufbereiten.
enum PagePhoto {
    /// Ohne lineare Umrechnung, sonst würde umgekehrtes Papier grau statt dunkel.
    private static let context = CIContext(options: [.workingColorSpace: NSNull()])

    /// `evened` für Ausschnitte: helles Papier ohne Schatten. Ganze Seiten behalten das Licht des Fotos.
    static func prepare(_ data: Data, dark: Bool, evened: Bool = false) -> UIImage? {
        guard let photo = UIImage(data: data) else { return nil }
        guard dark || evened, let source = CIImage(image: photo), source.extent.width > 0 else { return photo.preparingForDisplay() ?? photo }
        // Beide Schritte in einem Durchgang rechnen: Einzeln dauerte die dunkle Seite doppelt so lange.
        let isBright = brightness(source) > 0.6
        var result = source
        if evened, isBright { result = self.evened(source) }
        if dark { result = darkened(result, isBright: isBright, paper: isBright ? SampleDeck.corners(of: data) ?? sheet(in: photo) : nil) }
        guard let output = context.createCGImage(result, from: source.extent) else { return photo }
        return UIImage(cgImage: output)
    }

    /// Helle Seite? Schnell und ohne Umrechnung, für das Foto, das bis zur fertigen Seite dasteht.
    static func isPale(_ image: UIImage) -> Bool {
        guard let photo = image.cgImage else { return true }
        let side = 8
        var pixels = [UInt8](repeating: 0, count: side * side)
        let isDrawn = pixels.withUnsafeMutableBytes { buffer -> Bool in
            guard let small = CGContext(data: buffer.baseAddress, width: side, height: side, bitsPerComponent: 8, bytesPerRow: side,
                                        space: CGColorSpaceCreateDeviceGray(), bitmapInfo: CGImageAlphaInfo.none.rawValue) else { return false }
            small.interpolationQuality = .medium
            small.draw(photo, in: CGRect(x: 0, y: 0, width: side, height: side))
            return true
        }
        guard isDrawn else { return true }
        let sum: Int = pixels.reduce(0) { $0 + Int($1) }
        return Double(sum) / Double(pixels.count * 255) > 0.6
    }

    /// Teilt das Foto durch sein eigenes Licht (hellster Wert ringsum, weichgezeichnet): Das Papier wird hell und gleichmäßig, Schrift und
    /// Stift bleiben. Ein Fünftel des Lichts bleibt stehen, damit es ein Foto bleibt. Nur für helle Seiten.
    private static func evened(_ source: CIImage) -> CIImage {
        let scale = 180 / source.extent.width
        let light = source
            .applyingFilter("CILanczosScaleTransform", parameters: [kCIInputScaleKey: scale, kCIInputAspectRatioKey: 1])
            .clampedToExtent()
            .applyingFilter("CIMorphologyMaximum", parameters: [kCIInputRadiusKey: 6])
            .applyingGaussianBlur(sigma: 10)
            .transformed(by: CGAffineTransform(scaleX: 1 / scale, y: 1 / scale))
            .cropped(to: source.extent)
        // Farbig abwedeln rechnet Foto / (1 - Vorlage); mit 0,8 - 0,8 · Licht wird daraus Foto / (0,2 + 0,8 · Licht).
        return scaled(light, by: -0.8, bias: (0.8, 0.8, 0.8))
            .applyingFilter("CIColorDodgeBlendMode", parameters: [kCIInputBackgroundImageKey: source])
            .applyingFilter("CIColorClamp")
            .cropped(to: source.extent)
    }

    /// Helle Seiten werden im Dunkelmodus umgekehrt (dunkles Papier, helle Schrift, Farben bleiben), dunkle Fotos nur gedämpft.
    /// `paper` sind die Ecken des Blatts: Der Tisch ringsum wird nicht umgekehrt, sondern nur dunkler.
    private static func darkened(_ source: CIImage, isBright: Bool, paper: [CGPoint]?) -> CIImage {
        guard isBright else { return scaled(source, by: 0.80, bias: (0, 0, 0)) }
        let inverted = source.applyingFilter("CIColorInvert").applyingFilter("CIHueAdjust", parameters: [kCIInputAngleKey: Double.pi])
        let sheet = scaled(inverted, by: 0.80, bias: (0.105, 0.112, 0.138))
        guard let paper, let mask = paperMask(paper, size: source.extent.size) else { return sheet }
        return sheet.applyingFilter("CIBlendWithMask", parameters: [
            kCIInputBackgroundImageKey: scaled(source, by: 0.42, bias: (0, 0, 0)), kCIInputMaskImageKey: mask
        ])
    }

    /// Weiß auf dem Blatt, sonst schwarz. Knapp innerhalb der Kante und weich, damit kein heller Saum bleibt.
    private static func paperMask(_ corners: [CGPoint], size: CGSize) -> CIImage? {
        guard corners.count == 4 else { return nil }
        let middle = CGPoint(x: corners.map(\.x).reduce(0, +) / 4, y: corners.map(\.y).reduce(0, +) / 4)
        let points = corners.map { corner in
            CGPoint(x: (middle.x + (corner.x - middle.x) * 0.992) * size.width, y: (middle.y + (corner.y - middle.y) * 0.992) * size.height)
        }
        let format = UIGraphicsImageRendererFormat()
        format.scale = 1
        format.opaque = true
        let drawn = UIGraphicsImageRenderer(size: size, format: format).image { context in
            UIColor.black.setFill()
            context.fill(CGRect(origin: .zero, size: size))
            let path = UIBezierPath()
            path.move(to: points[0])
            for point in points.dropFirst() { path.addLine(to: point) }
            path.close()
            UIColor.white.setFill()
            path.fill()
        }
        guard let mask = CIImage(image: drawn) else { return nil }
        return mask.clampedToExtent().applyingGaussianBlur(sigma: size.width * 0.002).cropped(to: mask.extent)
    }

    /// Ecken eines Blatts, das den größten Teil des Fotos füllt, im Uhrzeigersinn ab oben links. Sonst `nil`: Dann gilt das ganze Foto als Seite.
    static func sheet(in image: UIImage) -> [CGPoint]? {
        guard let source = image.cgImage else { return nil }
        let request = VNDetectRectanglesRequest()
        request.minimumAspectRatio = 0.5
        request.maximumAspectRatio = 1
        request.minimumSize = 0.6
        request.minimumConfidence = 0.7
        request.maximumObservations = 1
        try? VNImageRequestHandler(cgImage: source, options: [:]).perform([request])
        guard let found = request.results?.first else { return nil }
        // Vision zählt von unten.
        let corners = [found.topLeft, found.topRight, found.bottomRight, found.bottomLeft].map { CGPoint(x: $0.x, y: 1 - $0.y) }
        return area(corners) >= 0.6 ? corners : nil
    }

    /// Fläche eines Vierecks in Anteilen des Fotos.
    static func area(_ corners: [CGPoint]) -> CGFloat {
        let next = corners.dropFirst() + corners.prefix(1)
        return abs(zip(corners, next).reduce(CGFloat(0)) { $0 + $1.0.x * $1.1.y - $1.1.x * $1.0.y }) / 2
    }

    private static func scaled(_ image: CIImage, by factor: CGFloat, bias: (CGFloat, CGFloat, CGFloat)) -> CIImage {
        image.applyingFilter("CIColorMatrix", parameters: [
            "inputRVector": CIVector(x: factor, y: 0, z: 0, w: 0),
            "inputGVector": CIVector(x: 0, y: factor, z: 0, w: 0),
            "inputBVector": CIVector(x: 0, y: 0, z: factor, w: 0),
            "inputBiasVector": CIVector(x: bias.0, y: bias.1, z: bias.2, w: 0)
        ])
    }

    /// Mittlere Helligkeit 0…1.
    static func brightness(_ image: CIImage) -> Double {
        let filter = CIFilter.areaAverage()
        filter.inputImage = image
        filter.extent = image.extent
        guard let output = filter.outputImage else { return 1 }
        var pixel = [UInt8](repeating: 0, count: 4)
        context.render(output, toBitmap: &pixel, rowBytes: 4, bounds: CGRect(x: 0, y: 0, width: 1, height: 1),
                       format: .RGBA8, colorSpace: CGColorSpace(name: CGColorSpace.sRGB))
        return (Double(pixel[0]) + Double(pixel[1]) + Double(pixel[2])) / 765
    }
}

/// Eine Stelle auf der Seite. `rects` in Anteilen des Fotos, Ursprung oben links.
struct PageMark: Identifiable, Equatable {
    enum Look: Equatable {
        /// Ganz verdeckt; `lifted` = das Ende steht hoch (als Nächstes dran).
        case covered(lifted: Bool)
        /// Von rechts abgezogen, 0…1. Bei 1 bleibt nur der Marker.
        case peeled(CGFloat)
        /// Aufgedeckt, heller Textmarker.
        case known
        /// Später dran: ebenfalls verdeckt, aber grau, damit Grün allein die gesuchte Stelle zeigt.
        case resting
        /// Wie `resting`, in der neuen Gestaltung: eine stille Lücke im Papier mit feiner Linie, wie in einem Lückentext.
        case blank
    }

    let id: String
    var rects: [CGRect]
    var look: Look
    var label = ""
}

/// Klebestreifen über einer Antwort. Beim Abziehen rollt das rechte Ende nach links und zeigt seine helle Unterseite.
struct StripShape: View, Animatable {
    var size: CGSize
    var peeled: CGFloat
    var lifted = false
    /// Grau statt grün: noch verdeckt, aber gerade nicht gefragt.
    var resting = false
    /// Stille Lücke statt Streifen; verdeckt genauso vollständig.
    var blank = false
    /// Farbe des Papiers links und rechts an dieser Stelle; ohne sie ein fester Ton.
    var paper: [Color] = []
    @Environment(\.colorScheme) private var scheme

    var animatableData: CGFloat {
        get { peeled }
        set { peeled = newValue }
    }

    private var w: CGFloat { size.width }
    private var h: CGFloat { size.height }

    var body: some View {
        let dark = scheme == .dark
        Canvas { context, _ in
            guard peeled < 0.995 else { return }
            context.translateBy(x: h, y: h)
            if blank { drawBlank(in: context, dark: dark) } else { draw(in: &context, dark: dark) }
        }
        // Platz für das umgeschlagene Ende, das über den Streifen hinausragt.
        .frame(width: w + 2 * h, height: 3 * h)
        .allowsHitTesting(false)
    }

    private func drawBlank(in context: GraphicsContext, dark: Bool) {
        let tone = Color(hex: dark ? 0x282A2F : 0xEBECEE)
        let colors: [Color] = paper.isEmpty ? [tone, tone] : paper
        context.fill(Path(CGRect(x: 0, y: 0, width: w, height: h)),
                     with: .linearGradient(Gradient(colors: colors), startPoint: CGPoint(x: w * 0.25, y: 0), endPoint: CGPoint(x: w * 0.75, y: 0)))
        let line = CGRect(x: h * 0.05, y: h * 0.86, width: max(1, w - h * 0.1), height: 1)
        context.fill(Path(line), with: .color(Color(hex: dark ? 0x7C8291 : 0x8D94A3)))
    }

    private func draw(in context: inout GraphicsContext, dark: Bool) {
        let isLifted = lifted && peeled <= 0.001
        // Die Rundung des hochstehenden Endes bleibt auf dem Streifen, sonst deckt sie den Doppelpunkt dahinter zu.
        let edge = isLifted ? w - h * 0.05 : w * (1 - peeled)
        let slant = h * 0.07
        let curls = lifted || peeled > 0.001
        let flat = quad(CGPoint(x: slant, y: 0), CGPoint(x: edge, y: 0), CGPoint(x: edge, y: h), CGPoint(x: 0, y: h))
        var under = context
        under.translateBy(x: 0, y: max(0.6, h * 0.035))
        under.fill(flat, with: .color(Color(hex: resting ? 0x141822 : 0x0A3B20).opacity(0.22)))
        let top = resting ? Color(hex: dark ? 0x4A505E : 0xD3D8E1) : Color(hex: dark ? 0x2BC673 : 0x1BB25F)
        let bottom = resting ? Color(hex: dark ? 0x424856 : 0xC8CED9) : Color(hex: dark ? 0x1BA85A : 0x0F9A4A)
        context.fill(flat, with: .linearGradient(Gradient(colors: [top, bottom]), startPoint: .zero, endPoint: CGPoint(x: 0, y: h)))
        var shine = Path()
        shine.move(to: CGPoint(x: slant, y: 0.5))
        shine.addLine(to: CGPoint(x: edge, y: 0.5))
        context.stroke(shine, with: .color(.white.opacity(0.28)), lineWidth: max(0.6, h * 0.025))
        guard curls else { return }

        let flap = isLifted ? min(h * 0.62, w * 0.3) : min(w * peeled * 0.86, edge + h * 1.1)
        let rise = isLifted ? -h * 0.10 : -h * 0.28
        guard flap > 0.5 else { return }
        var shadow = Path()
        shadow.move(to: CGPoint(x: edge - h * 0.02, y: h * 0.04))
        shadow.addCurve(to: CGPoint(x: edge - h * 0.02, y: h), control1: CGPoint(x: edge + h * 0.10, y: h * 0.2),
                        control2: CGPoint(x: edge + h * 0.10, y: h * 0.8))
        shadow.addLine(to: CGPoint(x: edge - flap, y: h + rise * 0.55))
        shadow.addLine(to: CGPoint(x: edge - flap + slant * 1.5, y: rise))
        shadow.closeSubpath()
        context.drawLayer { layer in
            layer.addFilter(.blur(radius: h * 0.09))
            layer.translateBy(x: -h * 0.05, y: h * 0.13)
            layer.fill(shadow, with: .color(Color(hex: 0x06331A).opacity(0.34)))
        }
        var fold = Path()
        fold.move(to: CGPoint(x: edge, y: 0))
        fold.addCurve(to: CGPoint(x: edge, y: h), control1: CGPoint(x: edge + h * 0.13, y: h * 0.22),
                      control2: CGPoint(x: edge + h * 0.13, y: h * 0.78))
        fold.addLine(to: CGPoint(x: edge - flap, y: h + rise))
        fold.addLine(to: CGPoint(x: edge - flap + slant * 1.5, y: rise))
        fold.closeSubpath()
        // Unterseite von der Kante bis zum Ende.
        let tones: [UInt32] = dark ? [0x11713B, 0x7FE0AC, 0xA9EDC8, 0x8FE3B6] : [0x0A7A39, 0x8ADBB0, 0xC4F0D7, 0xA9E6C4]
        let places: [CGFloat] = [0, min(0.3, h * 0.16 / flap), min(0.55, h * 0.42 / flap), 1]
        let stops: [Gradient.Stop] = zip(tones, places).map { tone, place in Gradient.Stop(color: Color(hex: tone), location: place) }
        context.fill(fold, with: .linearGradient(Gradient(stops: stops), startPoint: CGPoint(x: edge + h * 0.1, y: 0),
                                                 endPoint: CGPoint(x: edge - flap, y: 0)))
    }

    private func quad(_ a: CGPoint, _ b: CGPoint, _ c: CGPoint, _ d: CGPoint) -> Path {
        var path = Path()
        path.addLines([a, b, c, d])
        path.closeSubpath()
        return path
    }
}

/// Farbe des Papiers rund um eine Stelle, aus dem Foto selbst: So ist eine stille Lücke wirklich leeres Papier und kein aufgeklebtes Rechteck.
@MainActor
enum PaperTone {
    private static let known = NSMapTable<UIImage, NSMutableDictionary>.weakToStrongObjects()
    private static let wide = 64
    private static let high = 16

    /// Linke und rechte Hälfte; leer, wenn sich das Foto nicht lesen lässt.
    static func colors(of image: UIImage, at rect: CGRect) -> [Color] {
        let key = NSCoder.string(for: rect) as NSString
        if let colors = known.object(forKey: image)?[key] as? [Color] { return colors }
        let colors = read(image, rect).map { Color(.sRGB, red: $0[0], green: $0[1], blue: $0[2], opacity: 1) }
        let all = known.object(forKey: image) ?? NSMutableDictionary()
        all[key] = colors
        known.setObject(all, forKey: image)
        return colors
    }

    /// Je Hälfte der mittlere Wert: Die Schrift bedeckt viel weniger als die halbe Fläche und zählt deshalb nicht mit.
    static func read(_ image: UIImage, _ rect: CGRect) -> [[Double]] {
        guard image.imageOrientation == .up, let photo = image.cgImage else { return [] }
        let size = CGSize(width: photo.width, height: photo.height)
        let area = CGRect(x: rect.minX * size.width, y: (rect.minY - rect.height * 0.15) * size.height,
                          width: rect.width * size.width, height: rect.height * 1.3 * size.height)
        guard area.width >= 2, area.height >= 2, let piece = photo.cropping(to: area.integral),
              let space = CGColorSpace(name: CGColorSpace.sRGB) else { return [] }
        var pixels = [UInt8](repeating: 0, count: wide * high * 4)
        let isDrawn = pixels.withUnsafeMutableBytes { buffer -> Bool in
            guard let small = CGContext(data: buffer.baseAddress, width: wide, height: high, bitsPerComponent: 8, bytesPerRow: wide * 4,
                                        space: space, bitmapInfo: CGImageAlphaInfo.noneSkipLast.rawValue) else { return false }
            // Einzelne Bildpunkte statt Mittelwerte, sonst mischte sich die Schrift hinein.
            small.interpolationQuality = .none
            small.draw(piece, in: CGRect(x: 0, y: 0, width: wide, height: high))
            return true
        }
        guard isDrawn else { return [] }
        return [0, wide / 2].map { from -> [Double] in
            (0..<3).map { channel -> Double in
                var values: [UInt8] = []
                for y in 0..<high {
                    for x in from..<(from + wide / 2) { values.append(pixels[(y * wide + x) * 4 + channel]) }
                }
                values.sort()
                return Double(values[values.count / 2]) / 255
            }
        }
    }
}

/// Eine Skriptseite mit ihren Klebestreifen und Markern.
struct ScriptPage: View {
    let image: UIImage
    let marks: [PageMark]
    let width: CGFloat
    /// Tipp auf einen Streifen.
    var onMark: ((String) -> Void)?
    /// Tipp daneben, Ort in Anteilen des Fotos.
    var onPaper: ((CGPoint) -> Void)?
    /// Streifen, der sich mit dem Finger abziehen lässt.
    var pullID: String?
    var onPull: (CGFloat) -> Void = { _ in }
    var onPullEnd: (CGFloat) -> Void = { _ in }
    /// Tipp auf diesen Streifen.
    var onPullTap: () -> Void = {}

    @Environment(\.colorScheme) private var scheme
    @Environment(\.photoTone) private var tone

    private var height: CGFloat { width * image.size.height / max(image.size.width, 1) }

    var body: some View {
        ZStack(alignment: .topLeading) {
            Image(uiImage: image)
                .resizable()
                .modifier(PhotoTone(tone: tone))
                .frame(width: width, height: height)
                .contentShape(Rectangle())
                .onTapGesture(coordinateSpace: .local) { point in
                    onPaper?(CGPoint(x: point.x / width, y: point.y / height))
                }
                .allowsHitTesting(onPaper != nil)
                .accessibilityHidden(true)
            ForEach(marks) { mark in
                ForEach(Array(mark.rects.enumerated()), id: \.offset) { index, rect in
                    strip(mark, box(for: rect), isFirst: index == 0, paper: paper(mark, rect))
                }
            }
        }
        .frame(width: width, height: height, alignment: .topLeading)
    }

    /// Nur für stille Lücken. Solange das Foto vorläufig getönt ist, passt seine eigene Farbe nicht.
    private func paper(_ mark: PageMark, _ rect: CGRect) -> [Color] {
        mark.look == .blank && tone == .none ? PaperTone.colors(of: image, at: rect) : []
    }

    /// Etwas größer als die erkannten Wörter, damit nichts hervorschaut.
    private func box(for rect: CGRect) -> CGRect { Self.box(for: rect, page: CGSize(width: width, height: height)) }

    /// Rechts endet der Streifen genau am Wort: Auf kleinen Seiten deckte schon ein Punkt mehr den Doppelpunkt dahinter zu.
    static func box(for rect: CGRect, page: CGSize) -> CGRect {
        let word = CGRect(x: rect.minX * page.width, y: rect.minY * page.height, width: rect.width * page.width, height: rect.height * page.height)
        let left = max(1, word.height * 0.05)
        let more = word.height * 0.07
        return CGRect(x: word.minX - left, y: word.minY - more, width: word.width + left, height: word.height + 2 * more)
    }

    @ViewBuilder
    private func strip(_ mark: PageMark, _ box: CGRect, isFirst: Bool, paper: [Color]) -> some View {
        RoundedRectangle(cornerRadius: 3, style: .continuous)
            .fill(scheme == .dark ? Color(hex: 0x34D27A, opacity: 0.30) : Color(hex: 0x26C468, opacity: 0.30))
            .opacity(showsMarker(mark.look) ? 1 : 0)
            .frame(width: box.width, height: box.height)
            // Als Auflage, nicht im ZStack: Der Streifen zeichnet über seinen Rand hinaus und würde den Marker dort auf drei Zeilen aufziehen.
            // Immer dieselbe Ansicht, damit der Streifen vom Verdecken bis zum Abziehen durchgehend läuft.
            .overlay {
                StripShape(size: box.size, peeled: share(mark.look), lifted: mark.look == .covered(lifted: true), resting: mark.look == .resting,
                           blank: mark.look == .blank, paper: paper)
            }
        .overlay { if let onMark { touch(mark, isFirst: isFirst, action: onMark) } }
        .overlay { if mark.id == pullID { pull(box) } }
        .offset(x: box.minX, y: box.minY)
    }

    private func share(_ look: PageMark.Look) -> CGFloat {
        switch look {
        case .covered, .resting, .blank: return 0
        case .peeled(let share): return share
        case .known: return 1
        }
    }

    private func showsMarker(_ look: PageMark.Look) -> Bool {
        switch look {
        case .covered, .resting, .blank: return false
        case .peeled, .known: return true
        }
    }

    private func touch(_ mark: PageMark, isFirst: Bool, action: @escaping (String) -> Void) -> some View {
        Button { action(mark.id) } label: { Color.clear.frame(minWidth: 44, minHeight: 44).contentShape(Rectangle()) }
            .buttonStyle(.plain)
            .accessibilityLabel(mark.label)
            .accessibilityHidden(!isFirst)
    }

    /// Nach links ziehen deckt auf; losgelassen wird in `onPullEnd` entschieden.
    private func pull(_ box: CGRect) -> some View {
        Color.clear
            .frame(minWidth: 44, minHeight: 56)
            .contentShape(Rectangle())
            .onTapGesture { onPullTap() }
            .gesture(
                DragGesture(minimumDistance: 12)
                    .onChanged { onPull(min(1, max(0, -$0.translation.width / max(box.width, 44)))) }
                    .onEnded { onPullEnd(min(1, max(0, -$0.translation.width / max(box.width, 44)))) }
            )
            .accessibilityHidden(true)
    }
}

/// Vorläufige Tönung des unbearbeiteten Fotos im Dunkelmodus, ungefähr wie die fertig umgerechnete Seite.
struct PhotoTone: ViewModifier {
    enum Tone { case none, inverted, dimmed }
    let tone: Tone

    @ViewBuilder
    func body(content: Content) -> some View {
        switch tone {
        case .none: content
        case .inverted: content.colorInvert().hueRotation(.degrees(180)).colorMultiply(Color(white: 0.8)).brightness(0.11)
        case .dimmed: content.colorMultiply(Color(white: 0.5))
        }
    }
}

private struct PhotoToneKey: EnvironmentKey {
    static let defaultValue = PhotoTone.Tone.none
}

extension EnvironmentValues {
    var photoTone: PhotoTone.Tone {
        get { self[PhotoToneKey.self] }
        set { self[PhotoToneKey.self] = newValue }
    }
}

/// Lädt eine Seite. Bis sie umgerechnet ist (im Dunkelmodus einige Sekunden), steht das unbearbeitete Foto da und nie nur eine leere Fläche.
struct PageLoader<Content: View>: View {
    let page: PageRef
    /// Höhe des leeren Blatts; ohne Angabe A4.
    var height: CGFloat? = nil
    /// Papier aufhellen (Ausschnitte).
    var isEvened = false
    /// Kleine Vorschauen warten, bis die große Seite umgerechnet ist.
    var priority: TaskPriority = .userInitiated
    @ViewBuilder let content: (UIImage) -> Content
    @Environment(\.colorScheme) private var scheme
    @State private var loaded: UIImage?
    @State private var loadedKey = ""
    @State private var plain: UIImage?
    @State private var plainKey = ""
    @State private var plainIsPale = true

    private var isDark: Bool { scheme == .dark }
    private var key: String { page.key + (isDark ? "-dark" : "") + (isEvened ? "-evened" : "") }
    private var image: UIImage? { PageStore.cached(page.key, dark: isDark, evened: isEvened) ?? (loadedKey == key ? loaded : nil) }

    private var tone: PhotoTone.Tone {
        guard image == nil, isDark else { return .none }
        // Bei ganzen Seiten liegt der Tisch mit im Bild; umgekehrt wäre er grell.
        return isEvened && plainIsPale ? .inverted : .dimmed
    }

    var body: some View {
        Group {
            if let shown = image ?? (plainKey == page.key ? plain : nil) {
                content(shown).environment(\.photoTone, tone)
            } else if let height {
                Rectangle().fill(Palette.card).frame(height: height)
            } else {
                Rectangle().fill(Palette.card).aspectRatio(1 / 1.414, contentMode: .fit)
            }
        }
        .task(id: key) {
            let wanted = key
            if self.image == nil, isDark || isEvened, let quick = await PageStore.plain(page), !Task.isCancelled {
                plain = quick.image
                plainIsPale = quick.isPale
                plainKey = page.key
            }
            guard !Task.isCancelled else { return }
            let ready = await PageStore.image(page, dark: isDark, evened: isEvened, priority: priority)
            // Gelingt das Umrechnen nicht, bleibt das unbearbeitete Foto stehen.
            guard !Task.isCancelled, let ready else { return }
            loaded = ready
            loadedKey = wanted
            plain = nil
        }
    }
}

/// Das ganze Foto der Seite, meist über die volle Breite des Bildschirms.
struct SheetView: View {
    let page: PageRef
    let marks: [PageMark]
    var label = ""
    var onMark: ((String) -> Void)?
    var onPaper: ((CGPoint) -> Void)?
    /// Bis an den Rand des Bildschirms; sonst so breit wie der Inhalt, mit runden Ecken.
    var bleeds = true

    var body: some View {
        PageLoader(page: page) { image in
            GeometryReader { geo in
                ScriptPage(image: image, marks: marks, width: geo.size.width, onMark: onMark, onPaper: onPaper)
            }
            .aspectRatio(image.size.width / max(image.size.height, 1), contentMode: .fit)
        }
        .clipShape(RoundedRectangle(cornerRadius: bleeds ? 0 : 12, style: .continuous))
        .padding(.horizontal, bleeds ? -Palette.margin : 0)
        .accessibilityElement(children: onMark == nil ? .ignore : .contain)
        .accessibilityLabel(label)
    }
}

/// Kleines Foto einer Seite mit ihren Streifen; füllt den Rahmen und beginnt oben.
struct PageTile: View {
    let page: PageRef
    let marks: [PageMark]
    /// Höhe zu Breite, passend zu A4 mit etwas Tisch.
    static let ratio: CGFloat = 1.43

    var body: some View {
        GeometryReader { geo in
            PageLoader(page: page, height: geo.size.height, priority: .utility) { image in
                let ratio = image.size.height / max(image.size.width, 1)
                ScriptPage(image: image, marks: marks, width: max(geo.size.width, geo.size.height / ratio))
            }
            .frame(width: geo.size.width, height: geo.size.height, alignment: .topLeading)
            .background(Palette.card)
            .clipShape(RoundedRectangle(cornerRadius: 6, style: .continuous))
        }
    }
}

/// Eine Seite, aus der Karten einer Runde stammen, mit den Streifen dieser Runde.
struct RoundPage: Identifiable {
    let page: PageRef
    let marks: [PageMark]
    var id: String { page.key }

    /// Seiten in der Reihenfolge der Karten. `look` bestimmt je Stelle, ob sie verdeckt oder aufgedeckt ist.
    static func of(_ cards: [StudyCard], look: ([StudyCard]) -> PageMark.Look = { _ in .covered(lifted: false) }) -> [RoundPage] {
        var order: [PageRef] = []
        var groups: [String: [StudyCard]] = [:]
        for card in cards where card.place != nil {
            guard let page = card.page else { continue }
            if groups[page.key] == nil { order.append(page) }
            groups[page.key, default: []].append(card)
        }
        return order.map { page in
            RoundPage(page: page, marks: Spot.group(groups[page.key] ?? []).map { spot in
                PageMark(id: spot.id, rects: spot.place.answer, look: look(spot.cards))
            })
        }
    }
}

/// Die Seiten einer Runde nebeneinander.
struct PageRow: View {
    let pages: [RoundPage]
    let height: CGFloat

    var body: some View {
        ScrollView(.horizontal, showsIndicators: false) {
            LazyHStack(spacing: 10) {
                ForEach(pages) { item in
                    PageTile(page: item.page, marks: item.marks).frame(width: height / PageTile.ratio, height: height)
                }
            }
            .padding(.horizontal, Palette.margin)
        }
        .frame(height: height)
        .padding(.horizontal, -Palette.margin)
        .accessibilityHidden(true)
    }
}

/// Ausschnitt der Seite in voller Deckung: ganze Zeilen, die gesuchte in der Mitte. Oben und unten endet er zwischen zwei Zeilen,
/// deshalb braucht er keinen Schleier und schneidet keine Schrift an. Die Höhe ergibt sich aus der Zahl der Zeilen.
struct PageWindow: View {
    let page: PageRef
    let marks: [PageMark]
    /// Stelle, um die es geht.
    let place: Place
    /// Gewünschte Höhe; gezeigt werden so viele ganze Zeilen, wie hineinpassen, mindestens drei.
    let target: CGFloat
    var zoom: CGFloat = 1.2
    /// Rechtes Ende der längsten Stelle dieser Seite (`Deck.reach`): Bis dorthin bleibt Rand, damit kein Streifen an den Bildschirmrand stößt.
    var reach: CGFloat = 0
    /// Abschnitt, in dem die Stelle steht: Dann beginnt der Ausschnitt mit seiner Überschrift statt mitten im Abschnitt davor.
    var section: PageSection?
    /// Alle Zeilen der Seite: Dann zeigt der Ausschnitt genau den Abschnitt der Stelle, so groß wie möglich (siehe `tall`).
    var rows: PageRows?
    /// Oben und unten läuft das Papier in die Oberfläche aus, statt mit einer Kante zu enden.
    var isSoft = false
    /// Höhe, solange das Foto noch geladen wird; ohne Angabe `target`.
    var placeholder: CGFloat?
    var pullID: String?
    var onPull: (CGFloat) -> Void = { _ in }
    var onPullEnd: (CGFloat) -> Void = { _ in }
    var onPullTap: () -> Void = {}

    var body: some View {
        PageLoader(page: page, height: placeholder ?? target, isEvened: true) { image in
            let strips = marks.flatMap(\.rects)
            WindowLayout(place: place, page: image.size, target: target, zoom: zoom, reach: reach, strips: strips, section: section, rows: rows) {
                GeometryReader { geo in
                    let crop = Self.crop(place, page: image.size, view: geo.size.width, target: target, zoom: zoom, reach: reach, strips: strips,
                                         section: section, rows: rows)
                    ScriptPage(image: image, marks: Self.inside(marks, crop), width: crop.page.width, pullID: pullID, onPull: onPull, onPullEnd: onPullEnd,
                               onPullTap: onPullTap)
                        .offset(x: crop.page.minX, y: crop.page.minY)
                        .frame(width: geo.size.width, height: geo.size.height, alignment: .topLeading)
                        .overlay { if isSoft { edges(Self.fades(rows, crop)) } }
                }
            }
            .clipped()
        }
    }

    private func edges(_ fades: (top: CGFloat, bottom: CGFloat)) -> some View {
        let colors: [Color] = [Palette.paper, Palette.paper.opacity(0)]
        return VStack(spacing: 0) {
            LinearGradient(colors: colors, startPoint: .top, endPoint: .bottom).frame(height: fades.top)
            Spacer(minLength: 0)
            LinearGradient(colors: colors, startPoint: .bottom, endPoint: .top).frame(height: fades.bottom)
        }
        .allowsHitTesting(false)
    }

    /// Streifen in halb angeschnittenen Nachbarzeilen weglassen, sonst steht am Rand nur eine Kante davon.
    static func inside(_ marks: [PageMark], _ crop: (page: CGRect, height: CGFloat)) -> [PageMark] {
        marks.filter { mark in
            mark.rects.contains { rect in
                let y = crop.page.minY + rect.midY * crop.page.height
                return y > 0 && y < crop.height
            }
        }
    }

    /// Lage der Seite (in Punkten): so groß, dass die Zeile die Breite füllt, aber höchstens `zoom`-fach, damit auch die Nachbarzeilen ganz bleiben.
    static func place(_ focus: CGRect, page: CGSize, view: CGFloat, lineY: CGFloat, zoom: CGFloat = 1.2, reach: CGFloat = 0) -> CGRect {
        var width = min(max((view - 44) / max(focus.width, 0.05), view * 1.06), view * zoom)
        if reach > focus.minX { width = min(width, max((view - 36) / (reach - focus.minX), view * 1.06)) }
        let height = width * page.height / max(page.width, 1)
        let x = min(0, max(view - width, 16 - focus.minX * width))
        return CGRect(x: x, y: lineY - focus.midY * height, width: width, height: height)
    }

    /// Höchstens so viele Nachbarzeilen je Seite.
    private static let most: CGFloat = 6

    /// Lage der Seite und Höhe des Ausschnitts. Eine Zeile samt Abstand gilt als vier Drittel ihrer Worthöhe; unten zählt die unterste Stelle,
    /// weil Zeilen im Foto nach unten hin größer werden. `strips` sind alle Streifen und Marker der Seite: In der äußersten Zeile soll keiner
    /// liegen, sonst wirkt er abgeschnitten.
    static func crop(_ place: Place, page: CGSize, view: CGFloat, target: CGFloat, zoom: CGFloat, reach: CGFloat = 0,
                     strips: [CGRect] = [], section: PageSection? = nil, rows: PageRows? = nil) -> (page: CGRect, height: CGFloat) {
        if let rows { return tall(place, rows: rows, page: page, view: view, target: target, zoom: zoom, strips: strips) }
        let line = place.line
        // Eine eingerückte Zeile darf die Überschrift links nicht aus dem Bild schieben.
        var focus = line
        if let left = section?.left, left < line.minX { focus = CGRect(x: left, y: line.minY, width: line.maxX - left, height: line.height) }
        let sheet = Self.place(focus, page: page, view: max(view, 100), lineY: 0, zoom: zoom, reach: reach)
        let word = max(place.answer.first?.height ?? line.height, 0.005)
        let pitch = word * 4 / 3
        let gap = (pitch - word) / 2
        let lastPitch = max(place.answer.last?.height ?? word, 0.005) * 4 / 3
        let lastGap = lastPitch / 8
        let total = max(3, (target / (pitch * max(sheet.height, 1))).rounded(.down))
        let rest = max(2, total - max(1, (line.height / pitch).rounded(.up)))
        // Eine Zeile vor dem Rand des Fotos ist Schluss, dort beginnt der Tisch. Mehr als `most` Zeilen je Seite wären ungenau:
        // Im schrägen Foto ändert sich ihr Abstand, und der Ausschnitt würde Schrift anschneiden.
        let roomAbove = min(most, max(0, ((line.minY - gap) / pitch).rounded(.down) - 1))
        let roomBelow = min(most, max(0, ((1 - line.maxY - lastGap) / lastPitch).rounded(.down) - 1))
        // Fehlen auf einer Seite Zeilen, rückt die andere nach: Der Ausschnitt bleibt von Karte zu Karte gleich hoch.
        var above = min((rest / 2).rounded(.down), roomAbove)
        var below = min(rest - above, roomBelow)
        above = min(rest - below, roomAbove)
        if !strips.isEmpty {
            below = settled(below, room: roomBelow) { count in
                isClear(line.maxY + lastGap + count * lastPitch, isTop: false, strips: strips)
            }
            above = min(max(above, rest - below), roomAbove)
            above = settled(above, room: roomAbove) { count in
                isClear(line.minY - gap - count * pitch, isTop: true, strips: strips)
            }
        }
        var top = line.minY - gap - above * pitch
        var bottom = line.maxY + lastGap + below * lastPitch
        if let section, let whole = edges(section, line: line, pitch: pitch, lastPitch: lastPitch, total: total, strips: strips) {
            top = whole.top
            bottom = whole.bottom
        }
        return (CGRect(x: sheet.minX, y: -top * sheet.height, width: sheet.width, height: sheet.height), (bottom - top) * sheet.height)
    }
}

extension PageWindow {
    /// Nur der Abschnitt mit der gesuchten Zeile, so groß, wie seine längste Zeile und `target` es zulassen. Passt er auch verkleinert nicht
    /// ganz hinein, zeigt der Ausschnitt in Lesegröße die Zeilen um die Stelle.
    static func tall(_ place: Place, rows: PageRows, page: CGSize, view: CGFloat, target: CGFloat, zoom: CGFloat,
                     strips: [CGRect] = []) -> (page: CGRect, height: CGFloat) {
        let line = place.line
        let shown: [CGRect] = rows.boxes.isEmpty ? [line] : Array(rows.boxes[rows.block(around: line)])
        let first: CGFloat = shown.first?.minY ?? line.minY
        let last: CGFloat = shown.last?.maxY ?? line.maxY
        let covers: [CGRect] = (strips + place.answer).filter { $0.midY >= first && $0.midY <= last }
        let left: CGFloat = min(line.minX, shown.map(\.minX).min() ?? line.minX)
        let right: CGFloat = (shown + covers).map(\.maxX).max() ?? line.maxX
        let focus = CGRect(x: left, y: line.minY, width: line.maxX - left, height: line.height)
        func fitted(_ zoom: CGFloat) -> (sheet: CGRect, found: (top: CGFloat, bottom: CGFloat, isWhole: Bool)) {
            let sheet = Self.place(focus, page: page, view: max(view, 100), lineY: 0, zoom: zoom, reach: right)
            return (sheet, rows.edges(around: line, limit: target / max(sheet.height, 1)))
        }
        var (sheet, found) = fitted(min(zoom, readable))
        for size in stride(from: zoom, through: smallest, by: -0.04) {
            let next = fitted(size)
            if next.found.isWhole { (sheet, found) = next; break }
        }
        let x = min(0, max(view - sheet.width, Palette.margin - left * sheet.width))
        let height = (found.bottom - found.top) * sheet.height
        return (CGRect(x: x, y: -found.top * sheet.height, width: sheet.width, height: sheet.height), height)
    }

    /// Breite der Seite im Verhältnis zum Bildschirm: gut lesbar, und das Kleinste, damit ein Abschnitt noch ganz hineinpasst.
    private static let readable: CGFloat = 1.27
    private static let smallest: CGFloat = 1.15

    /// Wie weit die Kanten oben und unten auslaufen dürfen, ohne die erste oder letzte Zeile zu berühren.
    static func fades(_ rows: PageRows?, _ crop: (page: CGRect, height: CGFloat)) -> (top: CGFloat, bottom: CGFloat) {
        guard let rows else { return (0, 0) }
        func middle(_ box: CGRect) -> CGFloat { crop.page.minY + box.midY * crop.page.height }
        let shown = rows.boxes.filter { middle($0) > 0 && middle($0) < crop.height }
        guard let first = shown.first, let last = shown.last else { return (0, 0) }
        let above: CGFloat = crop.page.minY + first.minY * crop.page.height
        let below: CGFloat = crop.height - (crop.page.minY + last.maxY * crop.page.height)
        return (min(16, max(0, above * 0.75)), min(16, max(0, below * 0.75)))
    }

    /// Ober- und Unterkante eines Ausschnitts, der mit der Überschrift beginnt und höchstens bis zum Ende des Abschnitts reicht.
    /// `nil`, wenn die Überschrift so weit oben steht, dass der Ausschnitt mehr als zwei Zeilen höher würde als gewünscht.
    static func edges(_ section: PageSection, line: CGRect, pitch: CGFloat, lastPitch: CGFloat, total: CGFloat,
                      strips: [CGRect]) -> (top: CGFloat, bottom: CGFloat)? {
        guard section.contains(line), pitch > 0, lastPitch > 0 else { return nil }
        let used = max(1, ((line.maxY - section.top) / pitch).rounded(.up))
        guard used <= total + 2 else { return nil }
        // Vor und nach einem Abschnitt ist eine Zeile frei, dort darf die Kante etwas mehr Abstand haben.
        let top = max(0, section.top - pitch * 0.3)
        let end = min(1, max(section.bottom, line.maxY) + lastPitch * 0.3)
        let left = max(0, ((section.bottom - line.maxY) / lastPitch).rounded())
        let wanted = max(1, total - used)
        guard left > wanted else { return (top, end) }
        let lastGap = lastPitch / 8
        let count = settled(wanted, room: left) { rows in
            isClear(line.maxY + lastGap + rows * lastPitch, isTop: false, strips: strips)
        }
        return (top, count >= left ? end : line.maxY + lastGap + count * lastPitch)
    }

    /// Zahl der Nachbarzeilen, bei der die Kante frei ist: lieber bis zu drei weniger als eine mehr. Geht es nicht, bleibt die Zahl.
    static func settled(_ count: CGFloat, room: CGFloat, isClear: (CGFloat) -> Bool) -> CGFloat {
        let steps: [CGFloat] = [0, -1, -2, -3, 1]
        for step in steps {
            let wanted = count + step
            if wanted >= 1, wanted <= room, isClear(wanted) { return wanted }
        }
        return count
    }

    /// Hat jeder sichtbare Streifen Abstand zur Kante? Unten etwas mehr als oben. Streifen jenseits der Kante dürfen nur nicht hineinragen.
    static func isClear(_ edge: CGFloat, isTop: Bool, strips: [CGRect]) -> Bool {
        strips.allSatisfy { strip in
            let isInside = isTop ? strip.midY > edge : strip.midY < edge
            let share: CGFloat = isInside ? (isTop ? 0.2 : 0.3) : 0.05
            let margin = strip.height * share
            return edge <= strip.minY - margin || edge >= strip.maxY + margin
        }
    }
}

/// Gibt dem Ausschnitt die Höhe seiner ganzen Zeilen.
private struct WindowLayout: Layout {
    let place: Place
    let page: CGSize
    let target: CGFloat
    let zoom: CGFloat
    let reach: CGFloat
    let strips: [CGRect]
    let section: PageSection?
    let rows: PageRows?

    func sizeThatFits(proposal: ProposedViewSize, subviews: Subviews, cache: inout ()) -> CGSize {
        let offered = proposal.width ?? 353
        let width = offered.isFinite ? offered : 353
        let crop = PageWindow.crop(place, page: page, view: width, target: target, zoom: zoom, reach: reach, strips: strips, section: section,
                                   rows: rows)
        return CGSize(width: width, height: crop.height)
    }

    func placeSubviews(in bounds: CGRect, proposal: ProposedViewSize, subviews: Subviews, cache: inout ()) {
        for subview in subviews { subview.place(at: bounds.origin, proposal: ProposedViewSize(bounds.size)) }
    }
}

extension View {
    /// Feine Kante oben und unten, wo die Seite an die Oberfläche stößt.
    func pageEdges() -> some View {
        overlay(alignment: .top) { Rectangle().fill(Palette.line).frame(height: 1) }
            .overlay(alignment: .bottom) { Rectangle().fill(Palette.line).frame(height: 1) }
    }
}

/// Die Zeile im Skript, die eine Antwort belegt, mit je einer Nachbarzeile. Nach einer Fallfrage (`peels`) reicht der Ausschnitt über die volle
/// Breite wie bei einer Karteikarte, und der Streifen zieht sich dort ab, sobald das Foto zu sehen ist.
struct SourceLine: View {
    let card: StudyCard
    var peels = false
    /// Weitere Streifen der Seite, die verdeckt bleiben.
    var others: [PageMark] = []
    /// Dieselbe Stelle stand schon unter der Frage und ist dort abgezogen: Dann liegt sie hier gleich offen.
    var startsOpen = false
    var section: PageSection?
    /// Das Foto steht da, der Streifen löst sich gleich.
    var onShown: () -> Void = {}
    let onOpen: () -> Void
    @Environment(\.dynamicTypeSize) private var typeSize
    @Environment(\.colorScheme) private var scheme
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @State private var peeled: CGFloat = 0

    var body: some View {
        if let page = card.page, let place = card.place {
            window(page, place)
                .contentShape(Rectangle())
                .onTapGesture(perform: onOpen)
                .accessibilityElement(children: .ignore)
                .accessibilityLabel(T("learn.window.open", card.sourceQuote))
                .accessibilityAddTraits(.isButton)
                .accessibilityAction { onOpen() }
                .task {
                    guard peels, peeled == 0 else { return }
                    _ = await PageStore.image(page, dark: scheme == .dark, evened: true)
                    // Erst wenn der Ausschnitt seine endgültige Höhe hat.
                    try? await Task.sleep(for: .milliseconds(80))
                    guard !Task.isCancelled else { return }
                    onShown()
                    if reduceMotion || startsOpen { peeled = 1; return }
                    try? await Task.sleep(for: .milliseconds(500))
                    withAnimation(.easeInOut(duration: 0.6)) { peeled = 1 }
                }
        }
    }

    private var marks: [PageMark] {
        guard let place = card.place else { return [] }
        var look = PageMark.Look.known
        if peels, !startsOpen { look = peeled > 0 ? .peeled(peeled) : .covered(lifted: true) }
        return others + [PageMark(id: "answer", rects: place.answer, look: look)]
    }

    @ViewBuilder
    private func window(_ page: PageRef, _ place: Place) -> some View {
        let isLarge = typeSize.isAccessibilitySize
        if peels {
            PageWindow(page: page, marks: marks, place: place, target: 140, zoom: isLarge ? 1.3 : 1.27,
                       reach: card.deck?.reach(page: card.sourcePhoto) ?? 0, section: section)
                .pageEdges()
                .padding(.horizontal, -Palette.margin)
        } else {
            let shape = RoundedRectangle(cornerRadius: 6, style: .continuous)
            PageWindow(page: page, marks: marks, place: place, target: 84, zoom: isLarge ? 1.3 : 1.2)
                .clipShape(shape)
                .overlay(shape.stroke(Palette.line, lineWidth: 1))
        }
    }
}

/// Die richtige Antwort einer Fallfrage unter ihrem Streifen: darunter steht nur der Buchstabe, damit Länge und Lage nichts verraten.
/// Beim Lernen steht das Ende hoch und lässt sich abziehen oder antippen; in der Prüfung (ohne `onOpen`) bleibt der Streifen bis zum Abgeben liegen.
struct SolutionStrip: View {
    let title: String
    var letter = ""
    var peeled: CGFloat = 0
    var onPull: (CGFloat) -> Void = { _ in }
    var onPullEnd: (CGFloat) -> Void = { _ in }
    var onOpen: (() -> Void)?

    private static let size = CGSize(width: 112, height: 30)

    var body: some View {
        PairRow {
            Text(title).font(.subheadline).foregroundStyle(Palette.muted).fixedSize(horizontal: false, vertical: true)
        } trailing: {
            strip
        }
        .frame(minHeight: 46)
        .contentShape(Rectangle())
        .onTapGesture { onOpen?() }
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(title)
        .accessibilityAddTraits(onOpen == nil ? [] : .isButton)
        .accessibilityHint(onOpen == nil ? "" : T("learn.reveal"))
        .accessibilityAction { onOpen?() }
    }

    private var strip: some View {
        ZStack(alignment: .leading) {
            RoundedRectangle(cornerRadius: 3, style: .continuous).fill(Palette.marker)
            Text(letter).font(.system(size: 18, weight: .semibold)).foregroundStyle(Palette.ink).padding(.leading, 10)
        }
        .opacity(peeled > 0 ? 1 : 0)
        .frame(width: Self.size.width, height: Self.size.height)
        .overlay { StripShape(size: Self.size, peeled: peeled, lifted: onOpen != nil) }
        .overlay { if onOpen != nil { pull } }
    }

    private var pull: some View {
        Color.clear
            .frame(minHeight: 46)
            .contentShape(Rectangle())
            .onTapGesture { onOpen?() }
            .gesture(
                DragGesture(minimumDistance: 12)
                    .onChanged { onPull(share($0)) }
                    .onEnded { onPullEnd(share($0)) }
            )
    }

    private func share(_ value: DragGesture.Value) -> CGFloat {
        min(1, max(0, -value.translation.width / Self.size.width))
    }
}

extension View {
    /// Wisch zur Seite über eine Antwort; Rollen nach oben oder unten zählt nicht.
    func onSideSwipe(_ action: @escaping () -> Void) -> some View {
        simultaneousGesture(DragGesture(minimumDistance: 24).onEnded { value in
            guard abs(value.translation.width) > 50, abs(value.translation.width) > abs(value.translation.height) * 1.5 else { return }
            action()
        })
    }
}

/// Eine aufgedeckte Stelle, aus der eigenen Seite ausgeschnitten. Ihr Streifen zieht sich beim Erscheinen ab, eine nach der anderen.
struct FoundPiece: View {
    let page: PageRef
    let place: Place
    var index = 0
    /// Breite zu Höhe der längsten Antwort der Runde (`FoundPiece.widest`).
    var widest: CGFloat = 0
    @Environment(\.dynamicTypeSize) private var typeSize
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @State private var peeled: CGFloat = 0

    /// Höhe einer Zeile und größte Breite.
    private var line: CGFloat { typeSize.isAccessibilitySize ? 40 : 27 }
    private var room: CGFloat { typeSize.isAccessibilitySize ? 330 : 250 }

    var body: some View {
        PageLoader(page: page, height: line, isEvened: true) { image in
            let shared = Self.shared(line, widest: widest, page: image.size, room: room)
            let crop = Self.crop(place, page: image.size, line: shared, room: room)
            ScriptPage(image: image, marks: [PageMark(id: "answer", rects: place.answer, look: .peeled(peeled))], width: crop.width)
                .offset(x: -crop.piece.minX, y: -crop.piece.minY)
                .frame(width: crop.piece.width, height: crop.piece.height, alignment: .topLeading)
                .clipShape(RoundedRectangle(cornerRadius: 3, style: .continuous))
        }
        .task {
            guard peeled == 0 else { return }
            if reduceMotion { peeled = 1; return }
            try? await Task.sleep(for: .milliseconds(350 + min(index, 8) * 160))
            withAnimation(.easeInOut(duration: 0.45)) { peeled = 1 }
        }
    }

    static func widest(_ places: [Place]) -> CGFloat {
        let shares = places.map { place -> CGFloat in
            let first = place.answer.first ?? place.line
            let all = place.answer.dropFirst().reduce(first) { $0.union($1) }
            return all.width / max(first.height, 0.001)
        }
        return shares.max() ?? 0
    }

    /// Zeilenhöhe für alle Stücke der Runde: so groß, dass auch das längste passt. Höchstens ein Drittel kleiner, sonst machte
    /// eine einzige sehr lange Antwort alle anderen winzig.
    static func shared(_ line: CGFloat, widest: CGFloat, page: CGSize, room: CGFloat) -> CGFloat {
        guard widest > 0 else { return line }
        let ratio = page.height / max(page.width, 1)
        let fitting = room * ratio / widest
        return min(line, max(line * 2 / 3, fitting))
    }

    /// Breite der ganzen Seite und das Stück darauf (in Punkten), so groß wie der Streifen.
    static func crop(_ place: Place, page: CGSize, line: CGFloat, room: CGFloat) -> (width: CGFloat, piece: CGRect) {
        let first = place.answer.first ?? place.line
        let all = place.answer.dropFirst().reduce(first) { $0.union($1) }
        let ratio = page.height / max(page.width, 1)
        let width = min(line / max(first.height * ratio, 0.001), room / max(all.width, 0.001))
        let word = first.height * width * ratio
        let piece = CGRect(x: all.minX * width, y: all.minY * width * ratio, width: all.width * width, height: all.height * width * ratio)
        return (width, piece.insetBy(dx: -max(1, word * 0.05), dy: -word * 0.07))
    }
}

/// Ergebnis einer Prüfung als Reihe über die ganze Breite: heller Marker = gewusst, Kreuz = falsch. Die genaue Zahl steht immer als Text daneben.
struct ResultStrips: View {
    /// Je Feld der gewusste Anteil, 0…1.
    let shares: [CGFloat]
    var height: CGFloat = 19
    /// Höchstens so viele Felder in einer Reihe.
    static let most = 10
    private static let gap: CGFloat = 5

    /// Bis zehn Fragen je Frage ein Feld; darüber steht jedes Feld für ein Zehntel, das letzte gewusste darf ein Teil sein.
    static func shares(correct: Int, total: Int) -> [CGFloat] {
        guard total > 0 else { return [] }
        let count = min(total, most)
        let known = CGFloat(correct) * CGFloat(count) / CGFloat(total)
        return (0..<count).map { min(1, max(0, known - CGFloat($0))) }
    }

    var body: some View {
        GeometryReader { geo in
            let count = CGFloat(max(shares.count, 1))
            let width = max(1, (geo.size.width - (count - 1) * Self.gap) / count)
            HStack(spacing: Self.gap) {
                ForEach(shares.indices, id: \.self) { i in field(shares[i], width: width) }
            }
        }
        .frame(height: height)
        .accessibilityHidden(true)
    }

    private func field(_ share: CGFloat, width: CGFloat) -> some View {
        let shape = RoundedRectangle(cornerRadius: 3, style: .continuous)
        return ZStack(alignment: .leading) {
            shape.fill(Palette.card)
            Rectangle().fill(Palette.marker).frame(width: width * share)
            if share <= 0 {
                Image(systemName: "xmark")
                    .font(.system(size: height * 0.55, weight: .bold))
                    .foregroundStyle(Palette.redText)
                    .frame(width: width)
            }
        }
        .frame(width: width, height: height)
        .clipShape(shape)
        .overlay { shape.stroke(Palette.line, lineWidth: share < 1 ? 1 : 0) }
    }
}

/// Kleines Zeichen für Listen: verdeckt (grüner Streifen), gewusst (heller Marker) oder falsch (Kreuz).
struct MiniStrip: View {
    enum Mark { case covered, known, wrong }
    let mark: Mark
    var width: CGFloat = 26
    var height: CGFloat = 13

    var body: some View {
        Group {
            switch mark {
            case .covered: StripShape(size: CGSize(width: width, height: height), peeled: 0).frame(width: width, height: height)
            case .known: RoundedRectangle(cornerRadius: 2).fill(Palette.marker).frame(width: width, height: height)
            case .wrong:
                Image(systemName: "xmark").font(.system(size: height * 0.92, weight: .bold)).foregroundStyle(Palette.redText).frame(width: width, height: height)
            }
        }
        .accessibilityHidden(true)
    }
}
