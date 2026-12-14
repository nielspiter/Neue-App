import Foundation
import Photos
import Vision
import UIKit
import CoreGraphics

/// Liest die Fotos-Mediathek auf dem iPhone und findet abgelaufene Screenshots, Serien, Duplikate und große Videos.
/// Alles läuft mit Apples Bilderkennung auf dem Gerät, ohne Internet.
final class LibraryScanner {
    /// Höchstzahl der Bilder, die angesehen werden (neueste zuerst), damit die Durchsicht nicht ewig dauert.
    static let maxImages = 5000
    static let maxScreenshotsForText = 400
    static let maxSeriesCandidates = 1500
    static let largeVideoBytes: Int64 = 100_000_000

    private let calendar = Calendar.current

    // MARK: Ablauf

    func scan(now: Date, progress: @escaping (Double) -> Void) async -> LibraryReport {
        var report = LibraryReport()
        report.scannedAt = now

        // 1. Bilder holen (neueste zuerst)
        let imageOptions = PHFetchOptions()
        imageOptions.sortDescriptors = [NSSortDescriptor(key: "creationDate", ascending: false)]
        imageOptions.fetchLimit = Self.maxImages
        let imageResult = PHAsset.fetchAssets(with: .image, options: imageOptions)
        var images: [PHAsset] = []
        imageResult.enumerateObjects { asset, _, _ in images.append(asset) }

        let videoOptions = PHFetchOptions()
        videoOptions.sortDescriptors = [NSSortDescriptor(key: "creationDate", ascending: false)]
        let videoResult = PHAsset.fetchAssets(with: .video, options: videoOptions)
        var videos: [PHAsset] = []
        videoResult.enumerateObjects { asset, _, _ in videos.append(asset) }

        // 2. Echte Dateigrößen
        var items: [String: LibItem] = [:]
        var assetsByID: [String: PHAsset] = [:]
        let all = images + videos
        for (i, asset) in all.enumerated() {
            let item = Self.item(for: asset)
            items[asset.localIdentifier] = item
            assetsByID[asset.localIdentifier] = asset
            if i % 200 == 0 { progress(0.15 * Double(i) / Double(max(1, all.count))) }
        }
        report.scannedCount = all.count
        report.scannedBytes = items.values.reduce(0) { $0 + $1.bytes }

        // 3. Screenshots lesen
        let screenshots = images.filter { $0.mediaSubtypes.contains(.photoScreenshot) }
        let yearAgo = calendar.date(byAdding: .year, value: -1, to: now) ?? now
        for (i, asset) in screenshots.enumerated() {
            guard let item = items[asset.localIdentifier] else { continue }
            if i < Self.maxScreenshotsForText, let cg = await Self.cgImage(for: asset, side: 1600) {
                let text = Self.recognizeText(cg)
                let captured = asset.creationDate ?? now
                if let finding = ExpiryParser.evaluate(text: text, captured: captured, calendar: calendar),
                   finding.isExpired(now: now, calendar: calendar) {
                    report.expired.append(ExpiredShot(item: item, kind: finding.kind, expiresOn: finding.expiresOn,
                                                      dateFromText: finding.dateFromText, confidence: finding.confidence,
                                                      headline: Self.headline(text)))
                    continue
                }
                if !text.isEmpty, ExpiryParser.evaluate(text: text, captured: captured, calendar: calendar) != nil { continue }
            }
            if let d = asset.creationDate, d < yearAgo { report.oldScreenshots.append(item) }
            if i % 10 == 0 { progress(0.15 + 0.4 * Double(i) / Double(max(1, screenshots.count))) }
        }
        report.expired.sort { $0.expiresOn > $1.expiresOn }

        // 4. Serien: nur Bilder mit zeitlichem Nachbarn (≤ 10 s) brauchen Bild-Merkmale
        let photos = images.filter { !$0.mediaSubtypes.contains(.photoScreenshot) }
        let candidates = photos.compactMap { a -> SeriesCandidate? in
            guard let d = a.creationDate else { return nil }
            return SeriesCandidate(id: a.localIdentifier, date: d, pixelWidth: a.pixelWidth, pixelHeight: a.pixelHeight)
        }
        let near = Array(SeriesGrouping.neighbors(candidates).suffix(Self.maxSeriesCandidates))
        var prints: [String: VNFeaturePrintObservation] = [:]
        var metrics: [String: ShotMetrics] = [:]
        for (i, c) in near.enumerated() {
            guard let asset = assetsByID[c.id], let cg = await Self.cgImage(for: asset, side: 512) else { continue }
            if let p = Self.featurePrint(cg) { prints[c.id] = p }
            metrics[c.id] = Self.metrics(cg)
            if i % 10 == 0 { progress(0.55 + 0.3 * Double(i) / Double(max(1, near.count))) }
        }
        let distance: (SeriesCandidate, SeriesCandidate) -> Float? = { a, b in
            guard let pa = prints[a.id], let pb = prints[b.id] else { return nil }
            var d: Float = 0
            do { try pa.computeDistance(&d, to: pb) } catch { return nil }
            return d
        }

        // 5. Exakte Duplikate: gleiche Pixelgröße und gleiche Dateigröße, dann Bild-Merkmale fast gleich
        var buckets: [String: [SeriesCandidate]] = [:]
        for c in candidates {
            let bytes = items[c.id]?.bytes ?? 0
            buckets["\(c.pixelWidth)x\(c.pixelHeight)-\(bytes)", default: []].append(c)
        }
        var duplicateIDs = Set<String>()
        for (_, bucket) in buckets where bucket.count > 1 {
            for c in bucket.prefix(12) where prints[c.id] == nil {
                if let asset = assetsByID[c.id], let cg = await Self.cgImage(for: asset, side: 512), let p = Self.featurePrint(cg) {
                    prints[c.id] = p
                }
            }
            for group in SeriesGrouping.duplicates(Array(bucket.prefix(12)), distance: distance) {
                let groupItems = group.compactMap { items[$0] }
                if groupItems.count > 1 {
                    report.duplicates.append(DuplicateGroup(items: groupItems))
                    duplicateIDs.formUnion(group.dropFirst())
                }
            }
        }
        progress(0.9)

        // 6. Serien bilden und bestes Bild wählen
        let groups = SeriesGrouping.group(near.filter { !duplicateIDs.contains($0.id) }, distance: distance)
        for group in groups {
            let members = group.compactMap { c -> SeriesMember? in
                guard let item = items[c.id], let m = metrics[c.id] else { return nil }
                return SeriesMember(item: item, metrics: m)
            }
            guard members.count >= 2 else { continue }
            let best = SeriesGrouping.best(members.map(\.metrics))
            report.series.append(PhotoSeries(id: members[0].id, members: members, keepIndex: best.index, keepReasons: best.reasons))
        }
        report.series.sort { ($0.date ?? .distantPast) > ($1.date ?? .distantPast) }

        // 7. Große Videos, größte zuerst
        report.videos = videos.compactMap { items[$0.localIdentifier] }
            .filter { $0.bytes >= Self.largeVideoBytes }
            .sorted { $0.bytes > $1.bytes }

        // 8. Durchgang: alles aus dem laufenden Monat
        let monthStart = calendar.date(from: calendar.dateComponents([.year, .month], from: now)) ?? now
        report.monthItems = all.filter { ($0.creationDate ?? .distantPast) >= monthStart }
            .sorted { ($0.creationDate ?? .distantPast) > ($1.creationDate ?? .distantPast) }
            .compactMap { items[$0.localIdentifier] }
        progress(1)
        return report
    }

    // MARK: Einzelteile

    static func item(for asset: PHAsset) -> LibItem {
        LibItem(id: asset.localIdentifier, bytes: fileSize(asset), date: asset.creationDate,
                isVideo: asset.mediaType == .video, duration: asset.duration,
                pixelWidth: asset.pixelWidth, pixelHeight: asset.pixelHeight,
                isScreenshot: asset.mediaSubtypes.contains(.photoScreenshot))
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

    private final class Once { var done = false }

    /// Bild in kleiner Größe laden (nur was auf dem iPhone liegt, ohne iCloud-Download).
    static func cgImage(for asset: PHAsset, side: CGFloat) async -> CGImage? {
        await withCheckedContinuation { (continuation: CheckedContinuation<CGImage?, Never>) in
            let options = PHImageRequestOptions()
            options.deliveryMode = .highQualityFormat
            options.resizeMode = .fast
            options.isNetworkAccessAllowed = false
            options.isSynchronous = false
            let once = Once()
            PHImageManager.default().requestImage(for: asset, targetSize: CGSize(width: side, height: side),
                                                  contentMode: .aspectFit, options: options) { image, info in
                let degraded = (info?[PHImageResultIsDegradedKey] as? NSNumber)?.boolValue ?? false
                if degraded && image != nil { return }
                guard !once.done else { return }
                once.done = true
                continuation.resume(returning: image?.cgImage)
            }
        }
    }

    /// Text im Bild erkennen (8 Sprachen, soweit das iPhone sie kann).
    static func recognizeText(_ image: CGImage) -> String {
        let request = VNRecognizeTextRequest()
        request.recognitionLevel = .accurate
        request.usesLanguageCorrection = true
        let wanted = ["de", "en", "fr", "es", "it", "pt", "nl", "pl"]
        let supported = (try? request.supportedRecognitionLanguages()) ?? ["en-US"]
        let languages = supported.filter { wanted.contains(String($0.prefix(2))) }
        if !languages.isEmpty { request.recognitionLanguages = languages }
        let handler = VNImageRequestHandler(cgImage: image, options: [:])
        do { try handler.perform([request]) } catch { return "" }
        let lines = (request.results ?? []).compactMap { $0.topCandidates(1).first?.string }
        return lines.joined(separator: "\n")
    }

    /// Erste sinnvolle Zeile als Titel (z. B. „Bordkarte VIE → BER“).
    static func headline(_ text: String) -> String {
        let lines = text.split(separator: "\n").map { $0.trimmingCharacters(in: .whitespaces) }
        let good = lines.first { $0.count >= 4 && $0.rangeOfCharacter(from: .letters) != nil && !$0.contains(":") }
        return String((good ?? lines.first ?? "").prefix(40))
    }

    static func featurePrint(_ image: CGImage) -> VNFeaturePrintObservation? {
        let request = VNGenerateImageFeaturePrintRequest()
        request.revision = VNGenerateImageFeaturePrintRequestRevision2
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
