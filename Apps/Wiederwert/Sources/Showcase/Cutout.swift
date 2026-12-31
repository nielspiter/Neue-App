import CoreImage
import CryptoKit
import SwiftUI
import UIKit
import Vision
import PhotoCore

// Neue Gestaltung der Startseite (`LookVariant.bold`): Die Teile stehen freigestellt auf dem Seitengrund. Das Freistellen macht das iPhone
// selbst (Vision, nichts wird gesendet), im Hintergrund und je Foto einmal. Gelingt es nicht sauber, bleibt das gewohnte runde Foto.

/// Grobe Karte einer Maske und das Urteil, ob der Ausschnitt gut genug ist. Reine Rechnung, testbar.
struct CutoutMask: Equatable {
    enum Verdict: Equatable { case good, tooSmall, tooLarge, touchesEdge, frayed }

    /// Felder der längeren Seite.
    static let side = 128
    /// Gemessen an den Beispielfotos: Taschenuhr 0,07, Pullover 0,73.
    static let smallest = 0.03
    static let largest = 0.88
    /// So viel einer Bildkante darf die Maske berühren.
    static let edgeLimit = 0.06
    /// Höchstens so viele einzelne Stücke (ein Paar Schuhe sind zwei) und so viel Krümel.
    static let mostParts = 4
    static let crumbLimit = 0.12
    /// Umriss im Verhältnis zur Fläche: Kreis 4,5, Stuhl mit dünnen Beinen 23, Fetzen 37.
    static let roughLimit = 30.0
    /// Halb durchsichtige Felder im Verhältnis zu den festen.
    static let softLimit = 0.5

    let width: Int
    let height: Int
    /// Deckkraft je Feld, zeilenweise von oben links.
    let alpha: [UInt8]

    init(width: Int, height: Int, alpha: [UInt8]) {
        self.width = width
        self.height = height
        self.alpha = alpha
    }

    /// Aus einem Bild mit durchsichtigem Hintergrund.
    init?(_ image: CGImage) {
        let longest = max(image.width, image.height)
        guard longest > 0 else { return nil }
        let scale = Double(Self.side) / Double(longest)
        let columns = max(1, Int((Double(image.width) * scale).rounded()))
        let rows = max(1, Int((Double(image.height) * scale).rounded()))
        var bytes = [UInt8](repeating: 0, count: columns * rows * 4)
        let drawn: Bool = bytes.withUnsafeMutableBytes { buffer in
            guard let context = CGContext(data: buffer.baseAddress, width: columns, height: rows, bitsPerComponent: 8, bytesPerRow: columns * 4,
                                          space: CGColorSpaceCreateDeviceRGB(), bitmapInfo: CGImageAlphaInfo.premultipliedLast.rawValue)
            else { return false }
            context.interpolationQuality = .high
            context.draw(image, in: CGRect(x: 0, y: 0, width: columns, height: rows))
            return true
        }
        guard drawn else { return nil }
        width = columns
        height = rows
        alpha = stride(from: 3, to: bytes.count, by: 4).map { bytes[$0] }
    }

    private func isSolid(_ x: Int, _ y: Int) -> Bool { alpha[y * width + x] >= 128 }

    var verdict: Verdict {
        guard width > 1, height > 1, alpha.count == width * height else { return .tooSmall }
        let solid = alpha.filter { $0 >= 128 }.count
        let share = Double(solid) / Double(alpha.count)
        if share < Self.smallest { return .tooSmall }
        if share > Self.largest { return .tooLarge }
        if edgeShare > Self.edgeLimit { return .touchesEdge }
        let area = Double(solid)
        let sizes = partSizes()
        let big = sizes.filter { Double($0) >= 0.04 * area }
        let crumbs = 1 - Double(big.reduce(0, +)) / area
        let soft = Double(alpha.filter { $0 > 40 && $0 < 215 }.count) / area
        if big.isEmpty || big.count > Self.mostParts || crumbs > Self.crumbLimit { return .frayed }
        if outline / area.squareRoot() > Self.roughLimit || soft > Self.softLimit { return .frayed }
        return .good
    }

    /// Größter Anteil einer der vier Kanten, den die Maske berührt.
    var edgeShare: Double {
        let top = (0..<width).filter { isSolid($0, 0) }.count
        let bottom = (0..<width).filter { isSolid($0, height - 1) }.count
        let left = (0..<height).filter { isSolid(0, $0) }.count
        let right = (0..<height).filter { isSolid(width - 1, $0) }.count
        let across = Double(max(top, bottom)) / Double(width)
        let down = Double(max(left, right)) / Double(height)
        return max(across, down)
    }

    /// Übergänge zwischen Teil und Hintergrund.
    private var outline: Double {
        var count = 0
        for y in 0..<height {
            for x in 0..<width {
                let here = isSolid(x, y)
                if x + 1 < width, isSolid(x + 1, y) != here { count += 1 }
                if y + 1 < height, isSolid(x, y + 1) != here { count += 1 }
            }
        }
        return Double(count)
    }

    /// Größen der zusammenhängenden Stücke.
    func partSizes() -> [Int] {
        var seen = [Bool](repeating: false, count: alpha.count)
        var sizes: [Int] = []
        for start in alpha.indices where !seen[start] && alpha[start] >= 128 {
            var open: [Int] = [start]
            var size = 0
            seen[start] = true
            while let index = open.popLast() {
                size += 1
                let x = index % width, y = index / width
                var near: [Int] = []
                if x > 0 { near.append(index - 1) }
                if x + 1 < width { near.append(index + 1) }
                if y > 0 { near.append(index - width) }
                if y + 1 < height { near.append(index + width) }
                for next in near where !seen[next] && alpha[next] >= 128 {
                    seen[next] = true
                    open.append(next)
                }
            }
            sizes.append(size)
        }
        return sizes.sorted(by: >)
    }

    /// Wo das Teil liegt (0 bis 1), mit einem Feld Luft; `nil` = nirgends.
    var box: CGRect? {
        var minX = width, minY = height, maxX = -1, maxY = -1
        for y in 0..<height {
            for x in 0..<width where alpha[y * width + x] > 40 {
                minX = min(minX, x)
                maxX = max(maxX, x)
                minY = min(minY, y)
                maxY = max(maxY, y)
            }
        }
        guard maxX >= 0 else { return nil }
        let left = CGFloat(max(minX - 1, 0)) / CGFloat(width)
        let right = CGFloat(min(maxX + 2, width)) / CGFloat(width)
        let top = CGFloat(max(minY - 1, 0)) / CGFloat(height)
        let bottom = CGFloat(min(maxY + 2, height)) / CGFloat(height)
        return CGRect(x: left, y: top, width: right - left, height: bottom - top)
    }
}

/// Fertige Ausschnitte: Dateien im Zwischenspeicher der App (jederzeit neu berechenbar) und die gezeigten im Arbeitsspeicher.
/// Je Teil höchstens einer; ein neues Foto ersetzt ihn, mit dem Teil wird er gelöscht. Aus allen Fäden nutzbar.
final class CutoutStore: @unchecked Sendable {
    static let shared = CutoutStore(folder: defaultFolder)

    static var defaultFolder: URL {
        let caches = FileManager.default.urls(for: .cachesDirectory, in: .userDomainMask).first ?? FileManager.default.temporaryDirectory
        return caches.appendingPathComponent("Ausschnitte", isDirectory: true)
    }

    enum Found {
        case image(UIImage)
        /// Schon versucht, der Ausschnitt war nicht gut genug.
        case refused
        case unknown
    }

    /// Stand beim Beginn einer Rechnung. Wird das Teil inzwischen gelöscht, gilt ihr Ergebnis nicht mehr.
    struct Ticket: Equatable {
        fileprivate let all: Int
        fileprivate let own: Int
    }

    private final class Kept {
        let key: String
        let image: UIImage
        let side: CGFloat

        init(key: String, image: UIImage, side: CGFloat) {
            self.key = key
            self.image = image
            self.side = side
        }
    }

    private let folder: URL
    private let lock = NSLock()
    private var all = 0
    private var own: [UUID: Int] = [:]
    /// In diesem Start abgelegt.
    private var fresh: Set<UUID> = []
    private let memory: NSCache<NSString, Kept> = {
        let cache = NSCache<NSString, Kept>()
        cache.countLimit = 80
        return cache
    }()

    init(folder: URL) { self.folder = folder }

    /// Kennung eines Fotos, über Starts hinweg gleich.
    static func digest(_ data: Data) -> String {
        SHA256.hash(data: data).prefix(8).map { String(format: "%02x", $0) }.joined()
    }

    private func file(_ item: UUID, _ source: Data, _ ending: String) -> URL {
        folder.appendingPathComponent(item.uuidString + "-" + Self.digest(source) + "." + ending)
    }

    private func files(of item: UUID? = nil) -> [URL] {
        let found = (try? FileManager.default.contentsOfDirectory(at: folder, includingPropertiesForKeys: nil)) ?? []
        guard let item else { return found }
        return found.filter { $0.lastPathComponent.hasPrefix(item.uuidString) }
    }

    func ticket(_ item: UUID) -> Ticket {
        lock.lock()
        defer { lock.unlock() }
        return Ticket(all: all, own: own[item] ?? 0)
    }

    /// Schon geladen? Nur Arbeitsspeicher, darum auch beim Zeichnen erlaubt.
    func remembered(_ item: UUID, key: String) -> UIImage? {
        guard let kept = memory.object(forKey: item.uuidString as NSString), kept.key == key else { return nil }
        return kept.image
    }

    private func remember(_ image: UIImage, item: UUID, key: String, side: CGFloat) {
        memory.setObject(Kept(key: key, image: image, side: side), forKey: item.uuidString as NSString)
    }

    /// Auf der Platte nachsehen (nicht im Hauptfaden). `side`: gebrauchte Pixel der längeren Seite.
    func find(_ item: UUID, source: Data, key: String, side: CGFloat) -> Found {
        if let kept = memory.object(forKey: item.uuidString as NSString), kept.key == key, kept.side >= side { return .image(kept.image) }
        if let data = try? Data(contentsOf: file(item, source, "png")), let image = ImagePrep.downsampled(data: data, maxSide: side) {
            remember(image, item: item, key: key, side: side)
            return .image(image)
        }
        return FileManager.default.fileExists(atPath: file(item, source, "nein").path) ? .refused : .unknown
    }

    /// Ergebnis ablegen; `png == nil` = nicht gut genug, wird nicht noch einmal versucht. Ältere Ausschnitte des Teils verschwinden.
    @discardableResult
    func save(_ png: Data?, item: UUID, source: Data, ticket: Ticket) -> Bool {
        lock.lock()
        defer { lock.unlock() }
        guard ticket == Ticket(all: all, own: own[item] ?? 0) else { return false }
        try? FileManager.default.createDirectory(at: folder, withIntermediateDirectories: true)
        for old in files(of: item) { try? FileManager.default.removeItem(at: old) }
        let target = file(item, source, png == nil ? "nein" : "png")
        do {
            fresh.insert(item)
            try (png ?? Data()).write(to: target, options: [.atomic, .completeFileProtectionUntilFirstUserAuthentication])
            return true
        } catch {
            return false
        }
    }

    /// Mit dem Teil zusammen löschen.
    func forget(_ item: UUID) {
        lock.lock()
        defer { lock.unlock() }
        own[item] = (own[item] ?? 0) + 1
        for file in files(of: item) { try? FileManager.default.removeItem(at: file) }
        memory.removeObject(forKey: item.uuidString as NSString)
    }

    func removeAll() {
        lock.lock()
        defer { lock.unlock() }
        all += 1
        try? FileManager.default.removeItem(at: folder)
        memory.removeAllObjects()
    }

    /// Reste von Teilen, die es nicht mehr gibt. Was in diesem Start entstand, bleibt: Das Teil kann neuer sein als `items`.
    func keepOnly(_ items: Set<UUID>) {
        lock.lock()
        defer { lock.unlock() }
        for file in files() {
            let name = String(file.lastPathComponent.prefix(36))
            if let id = UUID(uuidString: name), items.contains(id) || fresh.contains(id) { continue }
            try? FileManager.default.removeItem(at: file)
        }
    }
}

/// Rechnet einen Ausschnitt nach dem anderen, nie mehrere zugleich (Speicher) und nie im Hauptfaden.
actor CutoutMaker {
    static let shared = CutoutMaker()

    enum Outcome {
        case cut(Data)
        case refused
        /// Das iPhone konnte es gerade nicht (im Simulator nie); beim nächsten Start neuer Versuch.
        case failed
    }

    private var failed: Set<String> = []

    func cut(_ source: Data, item: UUID, key: String, side: CGFloat, ticket: CutoutStore.Ticket, store: CutoutStore = .shared) -> UIImage? {
        let mark = item.uuidString + key
        guard !Task.isCancelled, !failed.contains(mark) else { return nil }
        switch store.find(item, source: source, key: key, side: side) {
        case .image(let image): return image
        case .refused: return nil
        case .unknown: break
        }
        let outcome: Outcome = autoreleasepool { Self.make(source) }
        switch outcome {
        case .failed:
            failed.insert(mark)
            return nil
        case .refused:
            store.save(nil, item: item, source: source, ticket: ticket)
            return nil
        case .cut(let png):
            guard store.save(png, item: item, source: source, ticket: ticket),
                  case .image(let image) = store.find(item, source: source, key: key, side: side) else { return nil }
            return image
        }
    }

    /// Pixel der längeren Seite: für die Maske und für den fertigen Ausschnitt.
    static let workSide: CGFloat = 1280
    static let keptSide: CGFloat = 1100

    static func make(_ data: Data) -> Outcome {
        guard let source = ImagePrep.downsampled(data: data, maxSide: workSide)?.cgImage else { return .failed }
        let request = VNGenerateForegroundInstanceMaskRequest()
        let handler = VNImageRequestHandler(cgImage: source, options: [:])
        do {
            try handler.perform([request])
            guard let found = request.results?.first, !found.allInstances.isEmpty else { return .refused }
            let buffer = try found.generateMaskedImage(ofInstances: found.allInstances, from: handler, croppedToInstancesExtent: false)
            let masked = CIImage(cvPixelBuffer: buffer)
            guard let full = CIContext().createCGImage(masked, from: masked.extent) else { return .failed }
            return trimmed(full)
        } catch {
            return .failed
        }
    }

    /// Beurteilen, eng beschneiden, verkleinern. `full` hat die Größe des Fotos und einen durchsichtigen Hintergrund.
    static func trimmed(_ full: CGImage) -> Outcome {
        guard let mask = CutoutMask(full), mask.verdict == .good, let box = mask.box else { return .refused }
        let wide = CGFloat(full.width), high = CGFloat(full.height)
        let area = CGRect(x: box.minX * wide, y: box.minY * high, width: box.width * wide, height: box.height * high).integral
        guard let piece = full.cropping(to: area) else { return .failed }
        let scale = min(1, keptSide / CGFloat(max(piece.width, piece.height)))
        let size = CGSize(width: (CGFloat(piece.width) * scale).rounded(), height: (CGFloat(piece.height) * scale).rounded())
        let format = UIGraphicsImageRendererFormat()
        format.scale = 1
        format.opaque = false
        let png = UIGraphicsImageRenderer(size: size, format: format).pngData { _ in
            UIImage(cgImage: piece).draw(in: CGRect(origin: .zero, size: size))
        }
        return .cut(png)
    }
}

/// Aus welchem Foto eines Teils ausgeschnitten wird.
@MainActor
enum CutoutSource {
    static func data(_ item: ClosetItem) -> Data? { item.showcasePhoto ?? item.photo }

    /// Billige Kennung fürs Zeichnen: ändert sich mit dem Hauptfoto, dem Zuschnitt und der Wahl des Studiofotos.
    static func key(_ item: ClosetItem, photo: Data?) -> String {
        let base = photo.map { ThumbCache.key($0, pixels: 0) } ?? "leer"
        let cropped = item.croppedPhoto?.count ?? 0
        return base + "-" + String(cropped) + (item.useStudioPhoto ? "-s" : "")
    }
}

/// Ein Teil ohne Hintergrund, unten auf der Seite stehend; ohne sauberen Ausschnitt das runde Foto.
struct CutoutPicture: View {
    /// Kennung des Teils (nach dem Foto die der Aufnahme).
    private let id: UUID
    /// Aus welchem Foto ausgeschnitten wird und was ohne Ausschnitt zu sehen ist.
    private let source: Data?
    private let photo: Data?
    private let key: String
    /// Möbel und Geräte zeigen auch ohne Ausschnitt das ganze Foto.
    private let whole: Bool
    private let box: CGSize
    private let onWeakness: (PhotoWeakness?) -> Void

    @MainActor
    init(item: ClosetItem, photo: Data?, box: CGSize, onWeakness: @escaping (PhotoWeakness?) -> Void = { _ in }) {
        id = item.id
        source = CutoutSource.data(item)
        self.photo = photo
        key = CutoutSource.key(item, photo: photo)
        whole = ItemShape.of(item.analysis).showsWhole
        self.box = box
        self.onWeakness = onWeakness
    }

    /// Ein Foto, zu dem es noch kein gespeichertes Teil gibt.
    @MainActor
    init(id: UUID, photo: Data?, shape: ItemShape, box: CGSize, onWeakness: @escaping (PhotoWeakness?) -> Void = { _ in }) {
        self.id = id
        source = photo
        self.photo = photo
        key = photo.map { ThumbCache.key($0, pixels: 0) } ?? "leer"
        whole = shape.showsWhole
        self.box = box
        self.onWeakness = onWeakness
    }

    private enum Stand { case cut(UIImage), photo }
    private struct Loaded {
        let key: String
        let stand: Stand
    }

    @State private var loaded: Loaded?
    @State private var look: PhotoLook?

    /// Größe eines Bildes, das ganz in `box` passt.
    nonisolated static func fitted(_ size: CGSize, in box: CGSize) -> CGSize {
        guard size.width > 0, size.height > 0 else { return .zero }
        let scale = min(box.width / size.width, box.height / size.height)
        return CGSize(width: size.width * scale, height: size.height * scale)
    }

    /// Verworfene Aufnahme: Ihr Ausschnitt geht mit.
    static func discard(_ id: UUID) { CutoutStore.shared.forget(id) }

    private func stand(_ key: String) -> Stand? {
        if let image = CutoutStore.shared.remembered(id, key: key) { return .cut(image) }
        guard let loaded, loaded.key == key else { return nil }
        return loaded.stand
    }

    var body: some View {
        ZStack(alignment: .bottom) {
            switch stand(key) {
            case .cut(let image)?: StandingPiece(image: image, size: Self.fitted(image.size, in: box))
            case .photo?: roundPhoto
            case nil: Color.clear
            }
        }
        .frame(width: box.width, height: box.height, alignment: .bottom)
        .accessibilityHidden(true)
        // Wird der Platz deutlich größer, noch einmal in höherer Auflösung laden.
        .task(id: key + "-" + String(Int(side / 400))) { await load() }
    }

    private var roundPhoto: some View {
        let width = min(box.width, box.height * 1.25)
        return SurfaceStyle.current.secondaryButtonFill.color
            .frame(width: width, height: box.height)
            .overlay {
                if let look {
                    if whole {
                        Image(uiImage: look.image).resizable().scaledToFit().padding(4)
                    } else {
                        Image(uiImage: look.image).resizable().scaledToFill()
                    }
                }
            }
            .clipShape(RoundedRectangle(cornerRadius: box.height < 80 ? 16 : 24, style: .continuous))
    }

    /// Schärfe wird erst an der großen Fassung geprüft (`PhotoLook`).
    private var points: CGFloat { box.height >= 140 ? 420 : box.height >= 80 ? 220 : 68 }

    /// Gebrauchte Pixel der längeren Seite.
    private var side: CGFloat { (max(box.width, box.height, 60) * 3).rounded(.up) }

    private func load() async {
        let id = self.id, key = self.key, side = self.side, source = self.source
        let store = CutoutStore.shared
        let ticket = store.ticket(id)
        var tries = false
        if let source {
            let found = await Task.detached(priority: .userInitiated) { store.find(id, source: source, key: key, side: side) }.value
            guard !Task.isCancelled else { return }
            switch found {
            case .image(let image): loaded = Loaded(key: key, stand: .cut(image))
            case .refused: loaded = Loaded(key: key, stand: .photo)
            case .unknown:
                loaded = Loaded(key: key, stand: .photo)
                tries = true
            }
        } else {
            loaded = Loaded(key: key, stand: .photo)
        }
        if let photo {
            let seen = await PhotoLook.load(for: photo, points: points)
            guard !Task.isCancelled else { return }
            look = seen
            onWeakness(seen?.weakness)
        }
        guard tries, let source,
              let image = await CutoutMaker.shared.cut(source, item: id, key: key, side: side, ticket: ticket),
              !Task.isCancelled else { return }
        WWMotion.change { loaded = Loaded(key: key, stand: .cut(image)) }
    }
}

/// Der Ausschnitt mit weichem Schatten am Boden. Im Dunkeln ein feiner heller Rand, damit auch schwarze Teile zu erkennen sind.
struct StandingPiece: View {
    let image: UIImage
    let size: CGSize
    @Environment(\.colorScheme) private var scheme

    var body: some View {
        let dark = scheme == .dark
        let ground = Color(red: 0.125, green: 0.141, blue: 0.184)
        Image(uiImage: image)
            .resizable()
            .frame(width: size.width, height: size.height)
            .shadow(color: .white.opacity(dark ? 0.55 : 0), radius: 0.8)
            .shadow(color: .white.opacity(dark ? 0.2 : 0), radius: 9)
            .background(alignment: .bottom) {
                Ellipse()
                    .fill(ground.opacity(dark ? 0 : 0.22))
                    .frame(width: size.width * 0.76, height: 9)
                    .blur(radius: 6)
                    .offset(y: 3)
            }
    }
}
