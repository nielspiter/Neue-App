import CoreImage
import CoreImage.CIFilterBuiltins
import SwiftData
import UIKit
import Vision
import PhotoCore

/// Schneidet den Fisch auf dem iPhone aus dem Fangfoto aus, damit er am Lineal liegen kann. Nichts wird dafür gesendet, das Foto
/// bleibt unverändert. Gelingt es nicht sicher (Fisch angeschnitten, in der Hand, kein Umriss), gibt es `nil`: Dann zeigt die App das
/// Foto oder die Zeichnung der Art.
enum CatchCutout {
    /// Breite des gespeicherten Bilds.
    static let width: CGFloat = 1000

    /// Rechnet abseits der Oberfläche; `nil` = kein sauberer Umriss.
    static func make(from image: UIImage) async -> Data? {
        guard let source = ImagePrep.resized(image, maxSide: 1600).cgImage else { return nil }
        return await Task.detached(priority: .utility) { cut(source) }.value
    }

    private static func cut(_ source: CGImage) -> Data? {
        let request = VNGenerateForegroundInstanceMaskRequest()
        let handler = VNImageRequestHandler(cgImage: source)
        // Im Simulator und auf Geräten ohne passende Recheneinheit scheitert die Anfrage: dann bleibt es beim Foto.
        guard (try? handler.perform([request])) != nil, let result = request.results?.first else { return nil }
        // Die größte Maske zählt. Ist sie kein ganzer Fisch, wird nicht die nächstkleinere (Hand, Maßband) dazu gemacht.
        var largest: (mask: CutoutMask, buffer: CVPixelBuffer)?
        for instance in result.allInstances {
            guard let buffer = try? result.generateScaledMaskForImage(forInstances: IndexSet(integer: instance), from: handler),
                  let mask = CutoutMask(buffer), mask.count > (largest?.mask.count ?? 0) else { continue }
            largest = (mask, buffer)
        }
        guard let largest, let pose = CutoutPose(largest.mask) else { return nil }
        return render(source, buffer: largest.buffer, pose: pose)
    }

    /// Fisch gedreht, beschnitten, Kopf links, mit 1 px weichem Rand als PNG.
    private static func render(_ source: CGImage, buffer: CVPixelBuffer, pose: CutoutPose) -> Data? {
        let photo = CIImage(cgImage: source)
        let raw = CIImage(cvPixelBuffer: buffer)
        guard raw.extent.width > 0, raw.extent.height > 0 else { return nil }
        let fitted = raw.transformed(by: CGAffineTransform(scaleX: photo.extent.width / raw.extent.width,
                                                           y: photo.extent.height / raw.extent.height))
        let soft = fitted.clampedToExtent().applyingGaussianBlur(sigma: 1).cropped(to: photo.extent)
        let blend = CIFilter.blendWithMask()
        blend.inputImage = photo
        blend.backgroundImage = CIImage(color: .clear).cropped(to: photo.extent)
        blend.maskImage = soft
        guard let cut = blend.outputImage else { return nil }

        // Core Image rechnet mit der y-Achse nach oben, die Maske nach unten: Der Winkel dreht sich im Vorzeichen um.
        let center = CGPoint(x: pose.center.x * photo.extent.width, y: (1 - pose.center.y) * photo.extent.height)
        var move = CGAffineTransform(translationX: -center.x, y: -center.y).concatenating(CGAffineTransform(rotationAngle: pose.angle))
        if pose.mirrored { move = move.concatenating(CGAffineTransform(scaleX: -1, y: 1)) }
        // Die Ausmaße der Lage stehen in Bildbreiten.
        let unit = photo.extent.width
        let box = pose.box
        let left = pose.mirrored ? -box.maxX : box.minX
        let target = CGRect(x: left * unit, y: -box.maxY * unit, width: box.width * unit, height: box.height * unit)
        let scale = min(width / target.width, 1)
        let turned = cut.transformed(by: move).cropped(to: target)
            .transformed(by: CGAffineTransform(translationX: -target.minX, y: -target.minY))
            .transformed(by: CGAffineTransform(scaleX: scale, y: scale))
        let size = CGRect(x: 0, y: 0, width: (target.width * scale).rounded(.down), height: (target.height * scale).rounded(.down))
        guard size.width >= 60, size.height >= 8, let output = CIContext().createCGImage(turned, from: size) else { return nil }
        return UIImage(cgImage: output).pngData()
    }

    /// Freistellen für einen gespeicherten Fang, einmal. Der Fang kann inzwischen gelöscht sein, dann wird nichts geschrieben.
    @MainActor
    static func attach(to item: Catch, in context: ModelContext) async {
        guard !item.cutoutTried else { return }
        guard let photo = item.photo, let image = UIImage(data: photo) else {
            item.cutoutTried = true
            return
        }
        let uid = item.uid
        let data = await make(from: image)
        guard CatchStore.exists(uid: uid, in: context) else { return }
        item.cutout = data
        item.cutoutTried = true
        try? context.save()
    }

    /// Ältere und eingelesene Fänge nach und nach freistellen, neueste zuerst.
    @MainActor
    static func fillIn(context: ModelContext) async {
        var request = FetchDescriptor<Catch>(predicate: #Predicate<Catch> { !$0.cutoutTried },
                                             sortBy: [SortDescriptor(\.date, order: .reverse)])
        request.fetchLimit = 60
        let items = (try? context.fetch(request)) ?? []
        for item in items {
            guard !Task.isCancelled else { return }
            if item.modelContext == nil || item.isDeleted { continue }
            await attach(to: item, in: context)
        }
        if context.hasChanges { try? context.save() }
    }
}

/// Maske als grobes Raster: genug für Lage und Umriss, schnell zu rechnen.
struct CutoutMask {
    let width: Int
    let height: Int
    /// Zeilenweise von oben, `true` = Fisch.
    let cells: [Bool]
    /// Höhe des Bilds im Verhältnis zur Breite.
    let aspect: Double

    var count: Int { cells.reduce(0) { $0 + ($1 ? 1 : 0) } }

    init(width: Int, height: Int, cells: [Bool], aspect: Double) {
        self.width = width
        self.height = height
        self.cells = cells
        self.aspect = aspect
    }

    /// Aus der Maske von Vision (eine Fließkommazahl je Bildpunkt), auf höchstens 200 Spalten verkleinert.
    init?(_ buffer: CVPixelBuffer) {
        guard CVPixelBufferGetPixelFormatType(buffer) == kCVPixelFormatType_OneComponent32Float else { return nil }
        CVPixelBufferLockBaseAddress(buffer, .readOnly)
        defer { CVPixelBufferUnlockBaseAddress(buffer, .readOnly) }
        guard let base = CVPixelBufferGetBaseAddress(buffer) else { return nil }
        let full = (width: CVPixelBufferGetWidth(buffer), height: CVPixelBufferGetHeight(buffer))
        let rowBytes = CVPixelBufferGetBytesPerRow(buffer)
        let step = max(full.width / 200, 1)
        let columns = full.width / step
        let rows = full.height / step
        guard columns > 10, rows > 10 else { return nil }
        var cells: [Bool] = []
        cells.reserveCapacity(columns * rows)
        for row in 0..<rows {
            let line = base.advanced(by: row * step * rowBytes).assumingMemoryBound(to: Float32.self)
            for column in 0..<columns { cells.append(line[column * step] > 0.5) }
        }
        self.init(width: columns, height: rows, cells: cells, aspect: Double(full.height) / Double(full.width))
    }
}

/// Lage des Fischs in der Maske: Mitte, Drehung, Ausmaße und ob der Kopf rechts liegt. Reine Logik, getestet.
struct CutoutPose: Equatable {
    /// Schwerpunkt, 0 bis 1 in Breite und Höhe des Bilds, y nach unten.
    let center: CGPoint
    /// Neigung der Längsachse gegen die Waagerechte (Bogenmaß, y nach unten).
    let angle: Double
    /// Ausmaße um den Schwerpunkt entlang der Längsachse, in Bildbreiten.
    let box: CGRect
    /// Kopf liegt rechts, das Bild wird gespiegelt.
    let mirrored: Bool

    /// `nil`, wenn die Maske kein ganzer Fisch von der Seite sein kann: berührt den Bildrand, steht zu steil oder hat kein
    /// passendes Verhältnis von Länge zu Höhe.
    init?(_ mask: CutoutMask) {
        var sum = 0.0, sumX = 0.0, sumY = 0.0
        let unit = 1 / Double(mask.width)
        var points: [(x: Double, y: Double)] = []
        for row in 0..<mask.height {
            for column in 0..<mask.width where mask.cells[row * mask.width + column] {
                if row == 0 || column == 0 || row == mask.height - 1 || column == mask.width - 1 { return nil }
                let x = (Double(column) + 0.5) * unit
                let y = (Double(row) + 0.5) * unit
                points.append((x, y))
                sum += 1
                sumX += x
                sumY += y
            }
        }
        // Kleiner als zwei Prozent des Bilds: kein Fangfoto, an dem man eine Länge sehen könnte.
        guard sum > Double(mask.cells.count) * 0.02 else { return nil }
        let middle = (x: sumX / sum, y: sumY / sum)
        var xx = 0.0, yy = 0.0, xy = 0.0
        for point in points {
            let dx = point.x - middle.x, dy = point.y - middle.y
            xx += dx * dx
            yy += dy * dy
            xy += dx * dy
        }
        let tilt = 0.5 * atan2(2 * xy, xx - yy)
        guard abs(tilt) <= 35 * Double.pi / 180 else { return nil }
        let c = cos(tilt), s = sin(tilt)
        var left = Double.infinity, right = -Double.infinity, upper = Double.infinity, lower = -Double.infinity
        for point in points {
            let dx = point.x - middle.x, dy = point.y - middle.y
            let along = dx * c + dy * s
            let across = dy * c - dx * s
            left = min(left, along)
            right = max(right, along)
            upper = min(upper, across)
            lower = max(lower, across)
        }
        let length = right - left + unit
        let depth = lower - upper + unit
        guard length / depth >= 1.8, length / depth <= 12 else { return nil }
        center = CGPoint(x: middle.x, y: middle.y / mask.aspect)
        angle = tilt
        box = CGRect(x: left - unit / 2, y: upper - unit / 2, width: length, height: depth)
        // Der Rumpf ist vorn schwerer als am Schwanz: Der Schwerpunkt liegt zum Kopf hin.
        mirrored = -left > right
    }
}
