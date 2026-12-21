import Foundation
import Photos
import Vision
import UIKit
import CoreGraphics
import CoreML

/// Liest die Fotos-Mediathek auf dem iPhone und findet abgelaufene Screenshots, Serien, Duplikate und große Videos.
/// Alles läuft mit Apples Bilderkennung auf dem Gerät, ohne Internet.
final class LibraryScanner {
    /// Die ganze Mediathek wird angesehen, in Blöcken dieser Größe (Lichtung-P6).
    static let blockSize = 500
    /// So viele Screenshots werden je Durchsicht neu gelesen. Der Rest ist als „noch nicht gelesen“ gekennzeichnet (Lichtung-P4).
    static let screenshotsPerRun = 400
    static let maxSeriesCandidates = 1500
    static let largeVideoBytes: Int64 = 100_000_000
    /// Höchstens so lange auf ein einzelnes Bild warten (Lichtung-P7).
    static let imageTimeout: TimeInterval = 10

    private let calendar = Calendar.current
    private let videoLimit: Int64
    /// Kommen viele Bilder gar nicht (nur in iCloud), wird je Bild nur noch kurz gewartet, damit die Durchsicht endet.
    private var timeouts = 0
    private var timeout: TimeInterval { timeouts >= 10 ? 1 : Self.imageTimeout }

    init(videoLimit: Int64 = LibraryScanner.largeVideoBytes) {
        self.videoLimit = videoLimit
    }

    private func load(_ asset: PHAsset, side: CGFloat) async -> TimedImage.Result {
        let result = await Self.load(asset, side: side, timeout: timeout)
        if result.timedOut { timeouts += 1 }
        return result
    }

    // MARK: Ablauf

    func scan(now: Date, progress: @escaping (Double) -> Void) async -> LibraryReport {
        var report = LibraryReport()
        report.scannedAt = now
        report.passMonth = PassMonth.preset(now: now, calendar: calendar)

        // 1. Alle Bilder und Videos holen (neueste zuerst)
        let options = PHFetchOptions()
        options.sortDescriptors = [NSSortDescriptor(key: "creationDate", ascending: false)]
        var all: [PHAsset] = []
        PHAsset.fetchAssets(with: options).enumerateObjects { asset, _, _ in
            if asset.mediaType == .image || asset.mediaType == .video { all.append(asset) }
        }

        // 2. Echte Dateigrößen, blockweise
        var items: [String: LibItem] = [:]
        var assetsByID: [String: PHAsset] = [:]
        items.reserveCapacity(all.count)
        var start = 0
        while start < all.count {
            let end = min(all.count, start + Self.blockSize)
            autoreleasepool {
                for asset in all[start..<end] {
                    let item = Self.item(for: asset)
                    items[item.id] = item
                    assetsByID[item.id] = asset
                    report.items.append(item)
                }
            }
            start = end
            progress(0.2 * Double(end) / Double(max(1, all.count)))
            await Task.yield()
        }
        report.scannedCount = all.count
        report.scannedBytes = report.items.reduce(0) { $0 + $1.bytes }

        // 3. Screenshots lesen: schon gelesene kommen aus dem Gedächtnis, neue höchstens `screenshotsPerRun` je Durchsicht
        let known = Set(report.items.lazy.filter(\.isScreenshot).map(\.id))
        report.readings = ReadingCache.load().filter { known.contains($0.key) }
        report.placeScreenshots(now: now, calendar: calendar)
        let next = report.nextUnread(limit: Self.screenshotsPerRun)
        report.take(await read(next, assets: assetsByID) { progress(0.2 + 0.4 * $0) }, tried: next, now: now, calendar: calendar)
        ReadingCache.save(report.readings)

        // 4. Serien: nur Bilder mit zeitlichem Nachbarn (≤ 10 s) brauchen Bild-Merkmale
        let candidates = all.compactMap { a -> SeriesCandidate? in
            guard a.mediaType == .image, !a.mediaSubtypes.contains(.photoScreenshot), let d = a.creationDate else { return nil }
            return SeriesCandidate(id: a.localIdentifier, date: d, pixelWidth: a.pixelWidth, pixelHeight: a.pixelHeight)
        }
        let neighbors = SeriesGrouping.neighbors(candidates)
        let near = Array(neighbors.suffix(Self.maxSeriesCandidates))
        report.seriesUnchecked = neighbors.count - near.count
        var prints: [String: VNFeaturePrintObservation] = [:]
        var metrics: [String: ShotMetrics] = [:]
        for (i, c) in near.enumerated() {
            guard let asset = assetsByID[c.id] else { continue }
            let loaded = await load(asset, side: 512)
            guard let cg = loaded.image else { continue }
            if let p = Self.featurePrint(cg) { prints[c.id] = p }
            var m = Self.metrics(cg)
            m.reliable = !loaded.degraded
            metrics[c.id] = m
            if i % 10 == 0 { progress(0.6 + 0.3 * Double(i) / Double(max(1, near.count))) }
        }

        // 5. Exakte Duplikate: gleiche Pixelgröße und gleiche Dateigröße, dann Bild-Merkmale fast gleich
        var buckets: [String: [SeriesCandidate]] = [:]
        for c in candidates {
            let bytes = items[c.id]?.bytes ?? 0
            buckets["\(c.pixelWidth)x\(c.pixelHeight)-\(bytes)", default: []].append(c)
        }
        for (_, bucket) in buckets where bucket.count > 1 {
            // Ältestes zuerst: Das Original bleibt.
            for c in bucket.sorted(by: { $0.date < $1.date }).prefix(12) where prints[c.id] == nil {
                guard let asset = assetsByID[c.id], let cg = await load(asset, side: 512).image else { continue }
                if let p = Self.featurePrint(cg) { prints[c.id] = p }
            }
        }
        let distance: (SeriesCandidate, SeriesCandidate) -> Float? = { a, b in
            guard let pa = prints[a.id], let pb = prints[b.id] else { return nil }
            var d: Float = 0
            do { try pa.computeDistance(&d, to: pb) } catch { return nil }
            return d
        }
        var duplicateIDs = Set<String>()
        for (_, bucket) in buckets where bucket.count > 1 {
            let oldestFirst = Array(bucket.sorted { $0.date < $1.date }.prefix(12))
            for group in SeriesGrouping.duplicates(oldestFirst, distance: distance) {
                let found = DuplicateGroup(items: group.compactMap { items[$0] })
                if !found.extras.isEmpty {
                    report.duplicates.append(found)
                    duplicateIDs.formUnion(found.extras.map(\.id))
                }
            }
        }
        report.duplicates.sort { ($0.items.first?.date ?? .distantPast) > ($1.items.first?.date ?? .distantPast) }
        progress(0.95)

        // 6. Serien bilden und bestes Bild wählen
        let groups = SeriesGrouping.group(near.filter { !duplicateIDs.contains($0.id) }, distance: distance)
        for group in groups {
            let members = group.compactMap { c -> SeriesMember? in
                guard let item = items[c.id], let m = metrics[c.id] else { return nil }
                return SeriesMember(item: item, metrics: m)
            }
            if let first = members.first, let series = PhotoSeries.make(id: first.id, members: members) {
                report.series.append(series)
            }
        }
        report.series.sort { ($0.date ?? .distantPast) > ($1.date ?? .distantPast) }

        // 7. Große Videos, größte zuerst
        report.videos = report.items.filter { $0.isVideo && $0.bytes >= videoLimit }.sorted { $0.bytes > $1.bytes }
        progress(1)
        return report
    }

    /// Liest weitere Screenshots („Weitere 400 lesen“). Gibt nur die neuen Ergebnisse zurück.
    func readMore(_ items: [LibItem], progress: @escaping (Double) -> Void) async -> [String: ScreenshotReading] {
        var assets: [String: PHAsset] = [:]
        PHAsset.fetchAssets(withLocalIdentifiers: items.map(\.id), options: nil).enumerateObjects { a, _, _ in assets[a.localIdentifier] = a }
        return await read(items, assets: assets, progress: progress)
    }

    /// Text erkennen und Ablauf bestimmen. Was nicht in voller Größe vorliegt (nur iCloud), bleibt „noch nicht gelesen“.
    private func read(_ items: [LibItem], assets: [String: PHAsset], progress: (Double) -> Void) async -> [String: ScreenshotReading] {
        var result: [String: ScreenshotReading] = [:]
        for (i, item) in items.enumerated() {
            if i % 5 == 0 { progress(Double(i) / Double(max(1, items.count))) }
            guard let asset = assets[item.id] else { continue }
            let loaded = await load(asset, side: 1600)
            guard let cg = loaded.image, !loaded.degraded, let text = Self.recognizeText(cg) else { continue }
            let finding = ExpiryParser.evaluate(text: text, captured: item.date ?? .now, calendar: calendar)
            result[item.id] = ScreenshotReading(finding: finding, headline: finding == nil ? "" : Self.headline(text))
        }
        return result
    }

    // MARK: Einzelteile

    static func item(for asset: PHAsset) -> LibItem {
        LibItem(id: asset.localIdentifier, bytes: fileSize(asset), date: asset.creationDate,
                isVideo: asset.mediaType == .video, duration: asset.duration,
                pixelWidth: asset.pixelWidth, pixelHeight: asset.pixelHeight,
                isScreenshot: asset.mediaSubtypes.contains(.photoScreenshot), isFavorite: asset.isFavorite)
    }

    /// Summe der echten Dateigrößen aller Teile (Foto, Live-Video, bearbeitete Fassung). Fehlt die Angabe, wird geschätzt.
    static func fileSize(_ asset: PHAsset) -> Int64 {
        let selector = NSSelectorFromString("fileSize")
        var total: Int64 = 0
        for resource in PHAssetResource.assetResources(for: asset) where resource.responds(to: selector) {
            if let number = resource.value(forKey: "fileSize") as? NSNumber { total += number.int64Value }
        }
        if total > 0 { return total }
        // Schätzung, wenn iOS keine Größe nennt
        if asset.mediaType == .video { return Int64(max(1, asset.duration) * 1_500_000) }
        return Int64(Double(asset.pixelWidth * asset.pixelHeight) * 0.3)
    }

    /// Bild in kleiner Größe laden, höchstens `timeout` Sekunden. Ohne `network` nur, was auf dem iPhone liegt.
    static func load(_ asset: PHAsset, side: CGFloat, timeout: TimeInterval = imageTimeout, network: Bool = false) async -> TimedImage.Result {
        await TimedImage.load(timeout: timeout) { deliver in
            let options = PHImageRequestOptions()
            options.deliveryMode = .highQualityFormat
            options.resizeMode = .fast
            options.isNetworkAccessAllowed = network
            options.isSynchronous = false
            let manager = PHImageManager.default()
            let request = manager.requestImage(for: asset, targetSize: CGSize(width: side, height: side),
                                               contentMode: .aspectFit, options: options) { image, info in
                func flag(_ key: String) -> Bool { (info?[key] as? NSNumber)?.boolValue ?? false }
                let degraded = flag(PHImageResultIsDegradedKey)
                // Liegt das Bild nur in iCloud (und darf nicht geladen werden), kommt nach der kleinen Fassung nichts mehr.
                let ends = !degraded || info?[PHImageErrorKey] != nil || flag(PHImageCancelledKey)
                    || (!network && flag(PHImageResultIsInCloudKey))
                deliver(image?.cgImage, degraded, ends)
            }
            return { manager.cancelImageRequest(request) }
        }
    }

    /// Text im Bild erkennen (8 Sprachen, soweit das iPhone sie kann).
    /// nil = Erkennung ging nicht (der Screenshot gilt dann als nicht gelesen), leer = kein Text im Bild.
    static func recognizeText(_ image: CGImage) -> String? {
        let request = VNRecognizeTextRequest()
        request.recognitionLevel = .accurate
        request.usesLanguageCorrection = true
        let wanted = ["de", "en", "fr", "es", "it", "pt", "nl", "pl"]
        let supported = (try? request.supportedRecognitionLanguages()) ?? ["en-US"]
        let languages = supported.filter { wanted.contains(String($0.prefix(2))) }
        if !languages.isEmpty { request.recognitionLanguages = languages }
        let handler = VNImageRequestHandler(cgImage: image, options: [:])
        do { try handler.perform([request]) } catch { return nil }
        let lines = (request.results ?? []).compactMap { $0.topCandidates(1).first?.string }
        return lines.joined(separator: "\n")
    }

    /// Erste sinnvolle Zeile als Titel (z. B. „Bordkarte VIE → BER“).
    static func headline(_ text: String) -> String {
        let lines = text.split(separator: "\n").map { $0.trimmingCharacters(in: .whitespaces) }
        let good = lines.first { $0.count >= 4 && $0.rangeOfCharacter(from: .letters) != nil && !$0.contains(":") }
        return String((good ?? lines.first ?? "").prefix(40))
    }

    /// Der Simulator hat keinen Bild-Beschleuniger; dort rechnet die Bilderkennung auf dem Prozessor. Auf dem iPhone ohne Wirkung.
    private static func useCPUInSimulator(_ request: VNRequest) {
        #if targetEnvironment(simulator)
        for device in MLComputeDevice.allComputeDevices {
            if case .cpu = device { request.setComputeDevice(device, for: .main); return }
        }
        #endif
    }

    static func featurePrint(_ image: CGImage) -> VNFeaturePrintObservation? {
        let request = VNGenerateImageFeaturePrintRequest()
        request.revision = VNGenerateImageFeaturePrintRequestRevision2
        useCPUInSimulator(request)
        let handler = VNImageRequestHandler(cgImage: image, options: [:])
        do { try handler.perform([request]) } catch { return nil }
        return request.results?.first
    }

    /// Schärfe, Helligkeit, Gesichter und offene Augen.
    static func metrics(_ image: CGImage) -> ShotMetrics {
        let gray = grayscale(image, maxSide: 256)
        let sharp = SeriesGrouping.laplacianVariance(gray.pixels, width: gray.width, height: gray.height)
        let brightness = gray.pixels.isEmpty ? 0.5 : Double(gray.pixels.reduce(0) { $0 + Int($1) }) / Double(gray.pixels.count) / 255

        let quality = VNDetectFaceCaptureQualityRequest()
        let landmarks = VNDetectFaceLandmarksRequest()
        useCPUInSimulator(quality)
        useCPUInSimulator(landmarks)
        let handler = VNImageRequestHandler(cgImage: image, options: [:])
        try? handler.perform([quality, landmarks])
        let qualities: [Double] = (quality.results ?? []).compactMap { observation -> Double? in
            guard let value = observation.faceCaptureQuality else { return nil }
            return Double(value)
        }
        let faces = landmarks.results ?? []
        var open = 0
        for face in faces {
            if let l = face.landmarks?.leftEye, let r = face.landmarks?.rightEye,
               eyeOpenness(l.normalizedPoints) > 0.2, eyeOpenness(r.normalizedPoints) > 0.2 {
                open += 1
            }
        }
        return ShotMetrics(sharpness: sharp, faceQuality: qualities.isEmpty ? nil : qualities.reduce(0, +) / Double(qualities.count),
                           eyesOpen: open, faces: faces.count, brightness: brightness)
    }

    /// Höhe zu Breite der Augen-Umrisslinie (geschlossen ≈ 0,1, offen ≈ 0,3).
    static func eyeOpenness(_ points: [CGPoint]) -> Double {
        guard let minX = points.map(\.x).min(), let maxX = points.map(\.x).max(),
              let minY = points.map(\.y).min(), let maxY = points.map(\.y).max(), maxX > minX else { return 0 }
        return Double((maxY - minY) / (maxX - minX))
    }

    static func grayscale(_ image: CGImage, maxSide: Int) -> (pixels: [UInt8], width: Int, height: Int) {
        let scale = min(1, Double(maxSide) / Double(max(image.width, image.height, 1)))
        let w = max(3, Int(Double(image.width) * scale))
        let h = max(3, Int(Double(image.height) * scale))
        var pixels = [UInt8](repeating: 0, count: w * h)
        let ok = pixels.withUnsafeMutableBytes { buffer -> Bool in
            guard let context = CGContext(data: buffer.baseAddress, width: w, height: h, bitsPerComponent: 8, bytesPerRow: w,
                                          space: CGColorSpaceCreateDeviceGray(), bitmapInfo: CGImageAlphaInfo.none.rawValue) else { return false }
            context.interpolationQuality = .medium
            context.draw(image, in: CGRect(x: 0, y: 0, width: w, height: h))
            return true
        }
        if ok { return (pixels, w, h) }
        return ([UInt8](), 0, 0)
    }
}

/// Merkt sich gelesene Screenshots auf diesem iPhone (Zwischenspeicher, nicht im Backup), damit jeder nur einmal gelesen wird.
enum ReadingCache {
    /// Bei jeder Änderung an `ExpiryParser` erhöhen, dann wird neu gelesen.
    static let version = 2

    private static var url: URL? {
        FileManager.default.urls(for: .cachesDirectory, in: .userDomainMask).first?.appendingPathComponent("gelesen-v\(version).json")
    }

    static func load(from file: URL? = nil) -> [String: ScreenshotReading] {
        guard let url = file ?? url, let data = try? Data(contentsOf: url) else { return [:] }
        return (try? JSONDecoder().decode([String: ScreenshotReading].self, from: data)) ?? [:]
    }

    static func save(_ readings: [String: ScreenshotReading], to file: URL? = nil) {
        guard let url = file ?? url, let data = try? JSONEncoder().encode(readings) else { return }
        try? data.write(to: url, options: [.atomic, .completeFileProtection])
    }

    static func clear() {
        if let url { try? FileManager.default.removeItem(at: url) }
    }
}
