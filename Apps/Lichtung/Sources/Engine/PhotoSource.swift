import CryptoKit
import Foundation
import Photos
import UIKit
import Vision
import PhotoCore

/// Woher die Durchsicht ihre Bilder bekommt. Als Schnittstelle, damit der ganze Ablauf auch mit 6000 nachgebauten Bildern
/// geprüft werden kann (Lichtung-P6). Alle Aufrufe kommen nacheinander aus einer Durchsicht.
protocol PhotoSource: AnyObject {
    /// Alle Bilder und Videos, neueste zuerst. Größen sind hier geschätzt.
    func items() -> [LibItem]
    /// Echte Größe aller Teile auf diesem iPhone. nil = liegt nicht ganz hier; dann bleibt es bei der Schätzung.
    func size(of item: LibItem) async -> Int64?
    /// Prüfsumme über den ganzen Dateiinhalt. nil = liegt nicht ganz hier.
    func digest(of item: LibItem) async -> FileDigest?
    /// Grober Fingerabdruck des kleinen Vorschaubilds, nur zur Vorauswahl möglicher Kopien.
    func thumbprint(of id: String) -> UInt64?
    /// Text eines Screenshots. nil = nicht lesbar (z. B. nur in iCloud), leer = kein Text im Bild.
    func text(of id: String) async -> String?
    /// Messwerte eines Fotos; merkt sich die Bild-Merkmale für `distance`.
    func look(at id: String) async -> ShotMetrics?
    /// Unähnlichkeit zweier schon angesehener Fotos.
    func distance(_ a: String, _ b: String) -> Float?
    /// Ist ein einzelnes Foto als Ganzes verwackelt? nil = keine Aussage (nur in iCloud, zu dunkel, kaum Kanten).
    func isBlurred(_ item: LibItem) async -> Bool?
    /// In wie vielen eigenen Alben ein Bild liegt.
    func albums(of id: String) -> Int
    /// Gemessenes für das nächste Mal merken.
    func finish()
}

extension PhotoSource {
    func albums(of id: String) -> Int { 0 }
    func isBlurred(_ item: LibItem) async -> Bool? { nil }
}

struct FileDigest: Equatable {
    let sum: String
    let bytes: Int64
}

/// Schätzung der Dateigröße aus Maßen und Länge. Wird immer mit „ca.“ gezeigt.
enum SizeEstimate {
    static func photo(width: Int, height: Int, screenshot: Bool) -> Int64 {
        Int64(Double(width * height) * (screenshot ? 0.4 : 0.28))
    }

    static func video(width: Int, height: Int, seconds: Double) -> Int64 {
        let short = min(width, height)
        let perSecond: Double = short >= 2000 ? 3_000_000 : (short >= 1000 ? 1_300_000 : 500_000)
        return Int64(max(1, seconds) * perSecond)
    }
}

/// Ruft genau einmal zurück, spätestens nach `timeout`.
enum Timed {
    private final class Box<T>: @unchecked Sendable {
        private let lock = NSLock()
        private var continuation: CheckedContinuation<T?, Never>?
        private var cancel: (() -> Void)?

        init(_ continuation: CheckedContinuation<T?, Never>) { self.continuation = continuation }

        func finish(_ value: T?, timedOut: Bool = false) {
            lock.lock()
            let c = continuation
            let stop = cancel
            continuation = nil
            cancel = nil
            lock.unlock()
            guard let c else { return }
            if timedOut { stop?() }
            c.resume(returning: value)
        }

        func onCancel(_ action: @escaping () -> Void) {
            lock.lock()
            if continuation != nil { cancel = action }
            lock.unlock()
        }
    }

    static func value<T>(timeout: TimeInterval, start: (@escaping (T?) -> Void) -> (() -> Void)) async -> T? {
        await withCheckedContinuation { continuation in
            let box = Box<T>(continuation)
            DispatchQueue.global(qos: .utility).asyncAfter(deadline: .now() + timeout) { box.finish(nil, timedOut: true) }
            let cancel = start { box.finish($0) }
            box.onCancel(cancel)
        }
    }
}

/// Die echte Mediathek. Nur öffentliche Schnittstellen von Apple und nie ein Download aus iCloud:
/// Größe und Inhalt kommen aus den Dateien selbst (`PHAssetResourceManager`, bei Videos aus der Datei hinter `AVURLAsset`).
final class SystemPhotoSource: PhotoSource {
    /// Höchstens so lange auf ein einzelnes Bild warten (Lichtung-P7).
    static let imageTimeout: TimeInterval = 10

    private var assets: [String: PHAsset] = [:]
    private var prints: [String: VNFeaturePrintObservation] = [:]
    private var known: [String: FileCache.Entry]
    /// Kommen viele Bilder gar nicht (nur in iCloud), wird je Bild nur noch kurz gewartet, damit die Durchsicht endet.
    private var timeouts = 0
    private var timeout: TimeInterval { timeouts >= 10 ? 1 : Self.imageTimeout }

    /// `remembers` = false für eine einzelne Messung zwischendurch: ohne den Zwischenspeicher zu laden.
    init(remembers: Bool = true) { known = remembers ? FileCache.load() : [:] }

    /// Bilder und Videos der eigenen Mediathek, ohne geteilte Alben und ohne vom Computer Übertragenes: Beides kann die App nicht löschen.
    static func fetchOptions() -> PHFetchOptions {
        let options = PHFetchOptions()
        options.includeAssetSourceTypes = [.typeUserLibrary]
        options.predicate = NSPredicate(format: "mediaType == %d OR mediaType == %d", PHAssetMediaType.image.rawValue, PHAssetMediaType.video.rawValue)
        return options
    }

    func items() -> [LibItem] {
        let options = Self.fetchOptions()
        options.sortDescriptors = [NSSortDescriptor(key: "creationDate", ascending: false)]
        var result: [LibItem] = []
        let all = PHAsset.fetchAssets(with: options)
        result.reserveCapacity(all.count)
        assets.reserveCapacity(all.count)
        all.enumerateObjects { asset, _, _ in
            self.assets[asset.localIdentifier] = asset
            let measured = self.known[asset.localIdentifier].flatMap { $0.changed == Self.changed(asset) ? $0.bytes : nil }
            result.append(Self.item(for: asset).sized(measured))
        }
        return result
    }

    private func asset(_ id: String) -> PHAsset? {
        if let hit = assets[id] { return hit }
        let found = PHAsset.fetchAssets(withLocalIdentifiers: [id], options: nil).firstObject
        assets[id] = found
        return found
    }

    static func item(for asset: PHAsset) -> LibItem {
        let video = asset.mediaType == .video
        let screenshot = asset.mediaSubtypes.contains(.photoScreenshot)
        let bytes = video ? SizeEstimate.video(width: asset.pixelWidth, height: asset.pixelHeight, seconds: asset.duration)
            : SizeEstimate.photo(width: asset.pixelWidth, height: asset.pixelHeight, screenshot: screenshot)
        return LibItem(id: asset.localIdentifier, bytes: bytes, date: asset.creationDate, isVideo: video, duration: asset.duration,
                       pixelWidth: asset.pixelWidth, pixelHeight: asset.pixelHeight, isScreenshot: screenshot,
                       isFavorite: asset.isFavorite, isEstimate: true, isBurst: asset.representsBurst)
    }

    private static func changed(_ asset: PHAsset) -> Double { asset.modificationDate?.timeIntervalSince1970 ?? 0 }

    // MARK: Größe und Inhalt

    func size(of item: LibItem) async -> Int64? {
        guard let asset = asset(item.id) else { return nil }
        let stamp = Self.changed(asset)
        if let hit = known[item.id], hit.changed == stamp, let bytes = hit.bytes { return bytes }
        let bytes: Int64?
        if asset.mediaType == .video { bytes = await Self.videoSize(asset) } else { bytes = await Self.readAll(asset)?.bytes }
        guard let bytes else { return nil }
        remember(item.id, stamp) { $0.bytes = bytes }
        return bytes
    }

    func digest(of item: LibItem) async -> FileDigest? {
        guard let asset = asset(item.id) else { return nil }
        let stamp = Self.changed(asset)
        if let hit = known[item.id], hit.changed == stamp, let bytes = hit.bytes, let sum = hit.sum { return FileDigest(sum: sum, bytes: bytes) }
        guard let result = await Self.readAll(asset) else { return nil }
        remember(item.id, stamp) { $0.bytes = result.bytes; $0.sum = result.sum }
        return result
    }

    func albums(of id: String) -> Int {
        guard let asset = asset(id) else { return 0 }
        return PHAssetCollection.fetchAssetCollectionsContaining(asset, with: .album, options: nil).count
    }

    private func remember(_ id: String, _ stamp: Double, _ change: (inout FileCache.Entry) -> Void) {
        var entry = known[id].flatMap { $0.changed == stamp ? $0 : nil } ?? FileCache.Entry(changed: stamp)
        change(&entry)
        known[id] = entry
    }

    func finish() {
        // Gelöschte Bilder nicht weiter merken.
        if !assets.isEmpty { known = known.filter { assets[$0.key] != nil } }
        FileCache.save(known)
    }

    /// Liest alle Teile (Foto, Live-Video, Bearbeitung) von diesem iPhone und bildet Größe und Prüfsumme.
    private static func readAll(_ asset: PHAsset) async -> FileDigest? {
        let parts = PHAssetResource.assetResources(for: asset).sorted { $0.type.rawValue < $1.type.rawValue }
        guard !parts.isEmpty else { return nil }
        let reader = PartReader()
        for part in parts {
            reader.begin(kind: part.type.rawValue)
            let ok: Bool? = await Timed.value(timeout: 30) { finish in
                let options = PHAssetResourceRequestOptions()
                options.isNetworkAccessAllowed = false
                let manager = PHAssetResourceManager.default()
                let request = manager.requestData(for: part, options: options, dataReceivedHandler: { reader.add($0) },
                                                  completionHandler: { finish($0 == nil) })
                return { manager.cancelDataRequest(request) }
            }
            guard ok == true else { return nil }
        }
        return reader.result()
    }

    private final class PartReader: @unchecked Sendable {
        private let lock = NSLock()
        private var hash = SHA256()
        private var bytes: Int64 = 0

        func begin(kind: Int) {
            lock.lock()
            hash.update(data: Data("|\(kind)|".utf8))
            lock.unlock()
        }

        func add(_ data: Data) {
            lock.lock()
            hash.update(data: data)
            bytes += Int64(data.count)
            lock.unlock()
        }

        func result() -> FileDigest? {
            lock.lock()
            defer { lock.unlock() }
            guard bytes > 0 else { return nil }
            return FileDigest(sum: hash.finalize().map { String(format: "%02x", $0) }.joined(), bytes: bytes)
        }
    }

    /// Größe der Videodatei, ohne sie zu lesen. Bearbeitete Videos haben zwei Dateien: Original und Ergebnis.
    private static func videoSize(_ asset: PHAsset) async -> Int64? {
        guard let original = await fileSize(asset, .original) else { return nil }
        let edited = PHAssetResource.assetResources(for: asset).contains { $0.type == .fullSizeVideo }
        guard edited else { return original }
        guard let current = await fileSize(asset, .current) else { return nil }
        return original + current
    }

    private static func fileSize(_ asset: PHAsset, _ version: PHVideoRequestOptionsVersion) async -> Int64? {
        await Timed.value(timeout: imageTimeout) { finish in
            let options = PHVideoRequestOptions()
            options.isNetworkAccessAllowed = false
            options.version = version
            let manager = PHImageManager.default()
            let request = manager.requestAVAsset(forVideo: asset, options: options) { found, _, _ in
                guard let url = (found as? AVURLAsset)?.url,
                      let bytes = (try? url.resourceValues(forKeys: [.fileSizeKey]))?.fileSize, bytes > 0 else { finish(nil); return }
                finish(Int64(bytes))
            }
            return { manager.cancelImageRequest(request) }
        }
    }

    // MARK: Bilder

    func thumbprint(of id: String) -> UInt64? {
        guard let asset = asset(id) else { return nil }
        let stamp = Self.changed(asset)
        if let hit = known[id], hit.changed == stamp, let print = hit.print { return print }
        let options = PHImageRequestOptions()
        options.deliveryMode = .fastFormat
        options.resizeMode = .fast
        options.isNetworkAccessAllowed = false
        options.isSynchronous = true
        var small: CGImage?
        autoreleasepool {
            PHImageManager.default().requestImage(for: asset, targetSize: CGSize(width: 64, height: 64), contentMode: .aspectFit,
                                                  options: options) { image, _ in small = image?.cgImage }
        }
        guard let small, let print = Self.differenceHash(small) else { return nil }
        remember(id, stamp) { $0.print = print }
        return print
    }

    /// 64 Ja/Nein-Angaben „ist das linke Feld heller als das rechte“ aus einem 9 × 8 Felder kleinen Graubild.
    static func differenceHash(_ image: CGImage) -> UInt64? {
        let width = 9, height = 8
        var pixels = [UInt8](repeating: 0, count: width * height)
        let ok = pixels.withUnsafeMutableBytes { buffer -> Bool in
            guard let context = CGContext(data: buffer.baseAddress, width: width, height: height, bitsPerComponent: 8, bytesPerRow: width,
                                          space: CGColorSpaceCreateDeviceGray(), bitmapInfo: CGImageAlphaInfo.none.rawValue) else { return false }
            context.interpolationQuality = .medium
            context.draw(image, in: CGRect(x: 0, y: 0, width: width, height: height))
            return true
        }
        guard ok else { return nil }
        var hash: UInt64 = 0
        for y in 0..<height {
            for x in 0..<(width - 1) {
                hash = (hash << 1) | (pixels[y * width + x] > pixels[y * width + x + 1] ? 1 : 0)
            }
        }
        return hash
    }

    private func load(_ id: String, side: CGFloat) async -> TimedImage.Result {
        guard let asset = asset(id) else { return TimedImage.Result(image: nil) }
        let result = await Self.load(asset, side: side, timeout: timeout)
        if result.timedOut { timeouts += 1 }
        return result
    }

    func text(of id: String) async -> String? {
        let loaded = await load(id, side: 1600)
        // Was nicht in voller Größe vorliegt (nur iCloud), bleibt „noch nicht gelesen“.
        guard let cg = loaded.image, !loaded.degraded else { return nil }
        return LibraryScanner.recognizeText(cg)
    }

    func look(at id: String) async -> ShotMetrics? {
        let loaded = await load(id, side: 512)
        guard let cg = loaded.image else { return nil }
        if let print = LibraryScanner.featurePrint(cg) { prints[id] = print }
        var metrics = LibraryScanner.metrics(cg)
        metrics.reliable = !loaded.degraded
        return metrics
    }

    func isBlurred(_ item: LibItem) async -> Bool? {
        guard let asset = asset(item.id) else { return nil }
        let stamp = Self.changed(asset)
        if let hit = known[item.id], hit.changed == stamp, let answer = hit.blurred { return answer }
        let loaded = await load(item.id, side: 512)
        // Eine verkleinerte Fassung sieht immer weich aus: dann keine Aussage und nichts merken.
        guard let cg = loaded.image, !loaded.degraded, !loaded.timedOut else { return nil }
        let gray = LibraryScanner.grayscale(cg, maxSide: 256)
        // „Keine Aussage“ gilt als nicht verwackelt, damit das Bild nicht jedes Mal neu geladen wird.
        let answer = BlurCheck.isBlurred(gray.pixels, width: gray.width, height: gray.height) ?? false
        remember(item.id, stamp) { $0.blurred = answer }
        return answer
    }

    func distance(_ a: String, _ b: String) -> Float? {
        guard let first = prints[a], let second = prints[b] else { return nil }
        var d: Float = 0
        do { try first.computeDistance(&d, to: second) } catch { return nil }
        return d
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
}

// MARK: - Zwischenspeicher auf diesem iPhone (nicht im Backup)

/// Kleine Dateien im Ordner für Zwischenspeicher: von iOS verschlüsselt, nicht im Backup, bei „Alle Daten löschen“ entfernt.
enum CacheFile {
    /// `folder` nil = Zwischenspeicher der App. Die Tests geben jedem Test einen eigenen Ordner.
    static func url(_ name: String, in folder: URL? = nil) -> URL? {
        (folder ?? FileManager.default.urls(for: .cachesDirectory, in: .userDomainMask).first)?.appendingPathComponent(name)
    }

    static func load<T: Decodable>(_ type: T.Type, from url: URL?) -> T? {
        guard let url, let data = try? Data(contentsOf: url) else { return nil }
        return try? PropertyListDecoder().decode(type, from: data)
    }

    static func save<T: Encodable>(_ value: T, to url: URL?) {
        let encoder = PropertyListEncoder()
        encoder.outputFormat = .binary
        guard let url, let data = try? encoder.encode(value) else { return }
        try? data.write(to: url, options: [.atomic, .completeFileProtection])
    }

    static func remove(_ url: URL?) {
        if let url { try? FileManager.default.removeItem(at: url) }
    }
}

/// Gemessene Größe, Prüfsumme und Fingerabdruck je Bild. So liest jede weitere Durchsicht nur, was neu oder geändert ist.
enum FileCache {
    struct Entry: Codable, Equatable {
        var changed: Double
        var bytes: Int64?
        var sum: String?
        var print: UInt64?
        /// Ergebnis von `BlurCheck`; nil = noch nicht angesehen (auch in Dateien früherer Fassungen).
        var blurred: Bool?
    }

    static func url(in folder: URL? = nil) -> URL? { CacheFile.url("dateien-v1.plist", in: folder) }
    static func load(in folder: URL? = nil) -> [String: Entry] { CacheFile.load([String: Entry].self, from: url(in: folder)) ?? [:] }
    static func save(_ entries: [String: Entry], in folder: URL? = nil) { CacheFile.save(entries, to: url(in: folder)) }
    static func clear(in folder: URL? = nil) { CacheFile.remove(url(in: folder)) }
}

/// Die letzte Durchsicht. Beim nächsten Start ist sie sofort da, erneuert wird im Hintergrund (Nachprüfung 22.12.2026, Fehler 17).
enum ReportArchive {
    /// Bei jeder Änderung am Aufbau des Berichts oder an den Regeln für Vorschläge erhöhen.
    static let version = 3
    /// Dateien aller früheren Fassungen, berechnet statt aufgezählt, damit keine fehlt (Nachprüfung 28.12.2026, R3).
    static var old: [String] {
        (1...version).flatMap { v in (1...ReadingCache.version).map { name(v, $0) } }.filter { $0 != name(version, ReadingCache.version) }
    }

    private static func name(_ version: Int, _ reading: Int) -> String { "durchsicht-v\(version)-\(reading).plist" }
    static func url(in folder: URL? = nil) -> URL? { CacheFile.url(name(version, ReadingCache.version), in: folder) }

    static func load(from file: URL? = nil, in folder: URL? = nil, now: Date = .now, calendar: Calendar = TextLanguage.calendar) -> LibraryReport? {
        guard var report = CacheFile.load(LibraryReport.self, from: file ?? url(in: folder)) else { return nil }
        // Seither kann etwas abgelaufen sein, und der Durchgang meint den richtigen Monat.
        report.placeScreenshots(now: now, calendar: calendar)
        report.passMonth = PassMonth.preset(now: now, calendar: calendar)
        return report
    }

    static func save(_ report: LibraryReport, to file: URL? = nil, in folder: URL? = nil) {
        CacheFile.save(report, to: file ?? url(in: folder))
        removeOld(in: folder)
    }

    static func clear(in folder: URL? = nil) {
        CacheFile.remove(url(in: folder))
        removeOld(in: folder)
    }

    private static func removeOld(in folder: URL?) { for name in old { CacheFile.remove(CacheFile.url(name, in: folder)) } }
}
