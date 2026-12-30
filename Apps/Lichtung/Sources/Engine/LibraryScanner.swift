import Foundation
import Vision
import UIKit
import CoreGraphics
import CoreML
import PhotoCore

/// Sieht die Mediathek durch und findet abgelaufene Screenshots, Serien, Kopien, verwackelte Einzelfotos und große Videos.
/// Alles läuft mit Apples Bilderkennung auf dem Gerät, ohne Internet. Die Bilder kommen aus einer `PhotoSource`.
final class LibraryScanner {
    /// So viele Screenshots werden je Durchsicht neu gelesen. Der Rest ist als „noch nicht gelesen“ gekennzeichnet (Lichtung-P4).
    static let screenshotsPerRun = 400
    static let maxSeriesCandidates = 1500
    static let largeVideoBytes: Int64 = 100_000_000

    private let calendar = TextLanguage.calendar
    private let source: PhotoSource
    private let videoLimit: Int64
    /// So viele Sekunden darf jede der drei teuren Messungen je Durchsicht dauern (Videogrößen, Kopien, Größen der Vorschläge).
    /// Was nicht mehr drankommt, bleibt geschätzt („ca.“) oder ungeprüft und kommt beim nächsten Mal zuerst: Gemessenes ist gemerkt.
    private let budget: TimeInterval

    /// Die Suche nach verwackelten Einzelfotos bekommt höchstens so viele Sekunden, damit die Durchsicht kaum länger dauert. Angesehenes ist
    /// gemerkt, jede weitere Durchsicht kommt weiter zurück.
    private let blurBudget: TimeInterval

    /// Zwischenstände der Durchsicht (nach Screenshots, Kopien, Serien), damit erste Funde früh zu sehen sind.
    var onFound: ((LibraryReport) -> Void)?

    init(source: PhotoSource = SystemPhotoSource(), videoLimit: Int64 = LibraryScanner.largeVideoBytes, budget: TimeInterval = 90,
         blurBudget: TimeInterval = 20) {
        self.source = source
        self.videoLimit = videoLimit
        self.budget = budget
        self.blurBudget = blurBudget
    }

    // MARK: Ablauf

    func scan(now: Date, readings: [String: ScreenshotReading]? = nil, progress: @escaping (Double) -> Void) async -> LibraryReport {
        var report = LibraryReport()
        report.scannedAt = now
        report.passMonth = PassMonth.preset(now: now, calendar: calendar)

        // 1. Alle Bilder und Videos holen (neueste zuerst), ohne Obergrenze (Lichtung-P6)
        report.items = source.items()
        report.scannedCount = report.items.count
        let byID = Dictionary(report.items.map { ($0.id, $0) }, uniquingKeysWith: { a, _ in a })
        progress(0.05)

        // 2. Screenshots lesen: schon gelesene kommen aus dem Gedächtnis, neue höchstens `screenshotsPerRun` je Durchsicht
        let known = Set(report.items.lazy.filter(\.isScreenshot).map(\.id))
        report.readings = (readings ?? ReadingCache.load()).filter { known.contains($0.key) }
        report.placeScreenshots(now: now, calendar: calendar)
        let next = report.nextUnread(limit: Self.screenshotsPerRun)
        onFound?(report)
        // In Portionen, damit Abgelaufenes schon während des Lesens erscheint.
        let portion = 40
        for start in stride(from: 0, to: next.count, by: portion) {
            let batch = Array(next[start..<min(start + portion, next.count)])
            let fresh = await readMore(batch) { part in
                let done = Double(start) + part * Double(batch.count)
                progress(0.05 + 0.35 * done / Double(next.count))
            }
            report.take(fresh, tried: batch, now: now, calendar: calendar)
            onFound?(report)
        }

        // 3. Videos messen. Geht schnell, weil nur die Dateigröße abgefragt wird; längste zuerst.
        var sizes: [String: Int64] = [:]
        await measure(report.items.filter(\.isVideo).sorted { $0.duration > $1.duration }, into: &sizes)
        progress(0.45)

        // 4. Kopien: gleiche Maße und fast gleiches Vorschaubild, dann entscheidet der Dateiinhalt
        let candidates = report.items.compactMap { item -> SeriesCandidate? in
            guard !item.isVideo, !item.isScreenshot, !item.isBurst, let d = item.date else { return nil }
            return SeriesCandidate(id: item.id, date: d, pixelWidth: item.pixelWidth, pixelHeight: item.pixelHeight)
        }
        report.duplicates = await findCopies(candidates, byID: byID, sizes: &sizes, unchecked: &report.copiesUnchecked) { progress(0.45 + 0.2 * $0) }
        let extraIDs = Set(report.duplicates.flatMap(\.extras).map(\.id))
        onFound?(report)

        // 5. Serien: nur Bilder mit zeitlichem Nachbarn (≤ 10 s) brauchen Bild-Merkmale
        let neighbors = SeriesGrouping.neighbors(candidates)
        let near = Array(neighbors.suffix(Self.maxSeriesCandidates))
        report.seriesUnchecked = neighbors.count - near.count
        var metrics: [String: ShotMetrics] = [:]
        for (i, c) in near.enumerated() where !extraIDs.contains(c.id) {
            if let m = await source.look(at: c.id) { metrics[c.id] = m }
            if i % 10 == 0 { progress(0.65 + 0.25 * Double(i) / Double(max(1, near.count))) }
        }
        let groups = SeriesGrouping.group(near.filter { !extraIDs.contains($0.id) }) { self.source.distance($0.id, $1.id) }
        for group in groups {
            let members = group.compactMap { c -> SeriesMember? in
                guard let item = byID[c.id], let m = metrics[c.id] else { return nil }
                return SeriesMember(item: item, metrics: m)
            }
            if let first = members.first, let series = PhotoSeries.make(id: first.id, members: members) {
                report.series.append(series)
            }
        }
        report.series.sort { ($0.date ?? .distantPast) > ($1.date ?? .distantPast) }
        onFound?(report)
        progress(0.88)

        // 6. Verwackelte Einzelfotos, neueste zuerst. Was in einer Serie oder Kopien-Gruppe steht, wird dort beurteilt.
        let grouped = Set(report.series.flatMap { $0.members.map(\.id) } + report.duplicates.flatMap { $0.items.map(\.id) })
        let singles = candidates.compactMap { byID[$0.id] }.filter { !grouped.contains($0.id) && !$0.isFavorite }
        await findBlurry(singles, into: &report) { progress(0.88 + 0.07 * $0) }

        // 7. Echte Größen für alles, was vorgeschlagen wird. Der Rest der Mediathek bleibt geschätzt.
        var suggested = report.expired.map(\.item) + report.series.flatMap { $0.members.map(\.item) }
        suggested += report.oldScreenshots
        suggested += report.blurry
        await measure(suggested.filter { sizes[$0.id] == nil }, into: &sizes)
        report.apply(sizes: sizes)

        // 8. Große Videos, größte zuerst
        report.videos = report.items.filter { $0.isVideo && $0.bytes >= videoLimit }.sorted { $0.bytes > $1.bytes }
        report.scannedBytes = report.items.reduce(0) { $0 + $1.bytes }
        report.scannedIsEstimate = report.items.contains(where: \.isEstimate)
        report.motifs = report.linkedMotifs()
        source.finish()
        progress(1)
        return report
    }

    private func findBlurry(_ singles: [LibItem], into report: inout LibraryReport, progress: (Double) -> Void) async {
        let end = Date().addingTimeInterval(blurBudget)
        for (i, item) in singles.enumerated() {
            guard Date() < end else { report.blurUnchecked = singles.count - i; return }
            if await source.isBlurred(item) == true { report.blurry.append(item) }
            if i % 10 == 0 { progress(Double(i) / Double(max(1, singles.count))) }
        }
    }

    /// Misst der Reihe nach, bis die Zeit um ist.
    private func measure(_ items: [LibItem], into sizes: inout [String: Int64]) async {
        let end = Date().addingTimeInterval(budget)
        for item in items where Date() < end {
            if !item.isEstimate { sizes[item.id] = item.bytes; continue }
            if let bytes = await source.size(of: item) { sizes[item.id] = bytes }
        }
    }

    private func findCopies(_ candidates: [SeriesCandidate], byID: [String: LibItem], sizes: inout [String: Int64], unchecked: inout Int,
                            progress: (Double) -> Void) async -> [DuplicateGroup] {
        let end = Date().addingTimeInterval(budget)
        var prints: [String: UInt64] = [:]
        var late = Set<String>()
        for (i, c) in candidates.enumerated() {
            if Date() < end { if let print = source.thumbprint(of: c.id) { prints[c.id] = print } } else { late.insert(c.id) }
            if i % 50 == 0 { progress(0.7 * Double(i) / Double(max(1, candidates.count))); await Task.yield() }
        }
        let possible = SeriesGrouping.possibleCopies(candidates.filter { !late.contains($0.id) }) { prints[$0] }
        let toRead = candidates.filter { possible.contains($0.id) }
        var sums: [String: String] = [:]
        let readEnd = Date().addingTimeInterval(budget)
        for (i, c) in toRead.enumerated() {
            guard let item = byID[c.id] else { continue }
            if Date() < readEnd, let digest = await source.digest(of: item) {
                sums[c.id] = digest.sum
                sizes[c.id] = digest.bytes
            } else {
                late.insert(c.id)
            }
            if i % 20 == 0 { progress(0.7 + 0.3 * Double(i) / Double(max(1, toRead.count))) }
        }
        unchecked = late.count
        return SeriesGrouping.copies(toRead) { sums[$0] }
            .map { group in
                DuplicateGroup(items: DuplicateGroup.albumsFirst(group.compactMap { byID[$0] }) { self.source.albums(of: $0) })
            }
            .filter { !$0.extras.isEmpty }
            .sorted { ByteSum($0.extras).bytes > ByteSum($1.extras).bytes }
    }

    /// Text erkennen und Ablauf bestimmen; auch für „Weitere 400 lesen“. Gibt nur die neuen Ergebnisse zurück.
    func readMore(_ items: [LibItem], progress: (Double) -> Void) async -> [String: ScreenshotReading] {
        var result: [String: ScreenshotReading] = [:]
        for (i, item) in items.enumerated() {
            if i % 5 == 0 { progress(Double(i) / Double(max(1, items.count))) }
            guard let text = await source.text(of: item.id) else { continue }
            let captured = item.date ?? .now
            let finding = ExpiryParser.evaluate(text: text, captured: captured, calendar: calendar)
            result[item.id] = ScreenshotReading(finding: finding, headline: finding == nil ? "" : Self.headline(text),
                                                latest: ExpiryParser.furthestDay(in: text, captured: captured, calendar: calendar))
        }
        return result
    }

    // MARK: Einzelteile

    /// Text im Bild erkennen (8 Sprachen, soweit das iPhone sie kann).
    /// nil = Erkennung ging nicht (der Screenshot gilt dann als nicht gelesen), leer = kein Text im Bild.
    /// Mitte des Motivs für den Ausschnitt eines Vorschaubilds, von oben links, 0 bis 1: zuerst Gesichter, sonst was ins Auge fällt.
    static func focus(_ cg: CGImage) -> CGPoint? {
        let handler = VNImageRequestHandler(cgImage: cg, options: [:])
        let faces = VNDetectFaceRectanglesRequest()
        try? handler.perform([faces])
        var boxes = (faces.results ?? []).map(\.boundingBox)
        if boxes.isEmpty {
            let attention = VNGenerateAttentionBasedSaliencyImageRequest()
            try? handler.perform([attention])
            boxes = (attention.results?.first?.salientObjects ?? []).map(\.boundingBox)
        }
        guard let first = boxes.first else { return nil }
        let whole = boxes.dropFirst().reduce(first) { $0.union($1) }
        // Vision zählt von unten.
        return CGPoint(x: whole.midX, y: 1 - whole.midY)
    }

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
    /// Bei jeder Änderung an `ExpiryParser` oder `SureRule` erhöhen, dann wird neu gelesen.
    static let version = 9
    /// Dateien früherer Fassungen
    static var old: [String] { ["gelesen-v1.json", "gelesen-v2.json"] + (3..<version).map { "gelesen-v\($0).plist" } }

    static func url(in folder: URL? = nil) -> URL? { CacheFile.url("gelesen-v\(version).plist", in: folder) }
    static func load(from file: URL? = nil, in folder: URL? = nil) -> [String: ScreenshotReading] {
        CacheFile.load([String: ScreenshotReading].self, from: file ?? url(in: folder)) ?? [:]
    }
    static func save(_ readings: [String: ScreenshotReading], to file: URL? = nil, in folder: URL? = nil) {
        CacheFile.save(readings, to: file ?? url(in: folder))
    }

    static func clear(in folder: URL? = nil) {
        CacheFile.remove(url(in: folder))
        for name in old { CacheFile.remove(CacheFile.url(name, in: folder)) }
    }
}
