import AVFoundation
import CoreLocation
import Foundation
import Observation
import Photos

/// Warum ein Video nicht verkleinert wurde. Das Original ist in jedem Fall unverändert.
enum ShrinkFailure: String, Error, Equatable, CaseIterable {
    /// Liegt nur in iCloud. Heruntergeladen wird dafür nichts.
    case notHere
    /// Zeitlupe, Kino-Modus, räumliches Video: Beim Verkleinern ginge die Besonderheit verloren.
    case special
    case noSpace
    /// Das Ergebnis spart zu wenig.
    case notSmaller
    /// Umwandeln ging nicht, oder Bild, Länge oder Ton stimmen nicht.
    case broken
    case notSaved
    /// Gesichert, aber die Prüfung der gesicherten Fassung ging nicht.
    case unchecked
}

/// Was sich an einem Video nachprüfen lässt: Länge, Ton, lesbar.
struct VideoFacts: Equatable {
    var seconds: Double
    /// Länge der Tonspur; nil = ohne Ton.
    var audioSeconds: Double?
    /// Bilder vom Anfang und vom Ende und Ton vom Ende ließen sich wirklich lesen.
    var isReadable: Bool

    static let tolerance = 0.5

    /// Ist die neue Fassung so lang wie das Original und hat sie seinen Ton?
    func keeps(_ original: VideoFacts) -> Bool {
        guard isReadable, abs(seconds - original.seconds) <= Self.tolerance else { return false }
        guard let before = original.audioSeconds else { return true }
        guard let after = audioSeconds else { return false }
        return after >= before - Self.tolerance
    }

    static func read(_ asset: AVAsset) async -> VideoFacts? {
        guard let length = try? await asset.load(.duration), length.isNumeric, length.seconds > 0,
              let pictures = try? await asset.loadTracks(withMediaType: .video), !pictures.isEmpty,
              let sounds = try? await asset.loadTracks(withMediaType: .audio) else { return nil }
        var audio: Double?
        for track in sounds {
            if let range = try? await track.load(.timeRange), range.duration.isNumeric { audio = max(audio ?? 0, range.duration.seconds) }
        }
        var readable = await shows(asset, at: 0)
        if readable { readable = await shows(asset, at: length.seconds * 0.95) }
        if readable, let first = sounds.first { readable = plays(first, in: asset, until: length) }
        return VideoFacts(seconds: length.seconds, audioSeconds: audio, isReadable: readable)
    }

    private static func shows(_ asset: AVAsset, at seconds: Double) async -> Bool {
        let generator = AVAssetImageGenerator(asset: asset)
        generator.maximumSize = CGSize(width: 320, height: 320)
        generator.requestedTimeToleranceBefore = CMTime(seconds: 2, preferredTimescale: 600)
        generator.requestedTimeToleranceAfter = CMTime(seconds: 2, preferredTimescale: 600)
        return (try? await generator.image(at: CMTime(seconds: seconds, preferredTimescale: 600))) != nil
    }

    /// Liest die letzten zwei Sekunden Ton.
    private static func plays(_ track: AVAssetTrack, in asset: AVAsset, until end: CMTime) -> Bool {
        guard let reader = try? AVAssetReader(asset: asset) else { return false }
        let output = AVAssetReaderTrackOutput(track: track, outputSettings: [AVFormatIDKey: kAudioFormatLinearPCM])
        guard reader.canAdd(output) else { return false }
        reader.add(output)
        let start = max(0, end.seconds - 2)
        reader.timeRange = CMTimeRange(start: CMTime(seconds: start, preferredTimescale: 600), end: end)
        guard reader.startReading() else { return false }
        defer { reader.cancelReading() }
        while let part = output.copyNextSampleBuffer() {
            if CMSampleBufferGetNumSamples(part) > 0 { return true }
        }
        return false
    }
}

/// Ein Video der Mediathek mit dem, was beim Verkleinern erhalten bleiben muss.
struct StoredVideo {
    let asset: AVAsset
    let date: Date?
    let place: CLLocation?

    /// Gleiches Aufnahmedatum und gleicher Ort?
    func isTaken(like original: StoredVideo) -> Bool {
        if let wanted = original.date {
            guard let date, abs(date.timeIntervalSince(wanted)) < 1 else { return false }
        }
        if let wanted = original.place {
            guard let place, place.distance(from: wanted) < 25 else { return false }
        }
        return true
    }
}

/// Zugang zu den Videos der Mediathek. Löschen kann er nicht: Das geht nur über `LibraryStore.delete`.
protocol VideoVault: AnyObject {
    func original(_ id: String) async throws -> StoredVideo
    /// Sichert die Datei als neues Video mit Aufnahmedatum, Ort und Alben des Originals. Gibt seine Kennung zurück.
    func save(_ file: URL, like id: String) async throws -> String
    func saved(_ id: String) async -> StoredVideo?
}

/// Die echte Mediathek über PhotoKit.
final class SystemVideoVault: VideoVault {
    /// Räumliche Videos (`PHAssetMediaSubtype.spatialMedia`, im SDK erst ab neuerem iOS benannt).
    private static let spatial = PHAssetMediaSubtype(rawValue: 1 << 10)

    private static func fetch(_ id: String) -> PHAsset? { PHAsset.fetchAssets(withLocalIdentifiers: [id], options: nil).firstObject }

    func original(_ id: String) async throws -> StoredVideo {
        guard let asset = Self.fetch(id), asset.mediaType == .video else { throw ShrinkFailure.notHere }
        for kind in [PHAssetMediaSubtype.videoHighFrameRate, .videoCinematic, Self.spatial] where asset.mediaSubtypes.contains(kind) {
            throw ShrinkFailure.special
        }
        guard let stored = await Self.load(asset) else { throw ShrinkFailure.notHere }
        return stored
    }

    func saved(_ id: String) async -> StoredVideo? {
        guard let asset = Self.fetch(id) else { return nil }
        return await Self.load(asset)
    }

    /// Nur, was auf diesem iPhone liegt; bearbeitete Videos so, wie sie in Fotos aussehen.
    private static func load(_ asset: PHAsset) async -> StoredVideo? {
        let found: AVAsset? = await Timed.value(timeout: 30) { finish in
            let options = PHVideoRequestOptions()
            options.isNetworkAccessAllowed = false
            options.version = .current
            options.deliveryMode = .highQualityFormat
            let manager = PHImageManager.default()
            let request = manager.requestAVAsset(forVideo: asset, options: options) { video, _, _ in finish(video) }
            return { manager.cancelImageRequest(request) }
        }
        return found.map { StoredVideo(asset: $0, date: asset.creationDate, place: asset.location) }
    }

    private final class Created { var id: String? }

    func save(_ file: URL, like id: String) async throws -> String {
        guard let original = Self.fetch(id) else { throw ShrinkFailure.notSaved }
        var albums: [PHAssetCollection] = []
        PHAssetCollection.fetchAssetCollectionsContaining(original, with: .album, options: nil).enumerateObjects { album, _, _ in
            if album.canPerform(.addContent) { albums.append(album) }
        }
        let date = original.creationDate, place = original.location, targets = albums, created = Created()
        try await PHPhotoLibrary.shared().performChanges {
            let request = PHAssetCreationRequest.forAsset()
            let options = PHAssetResourceCreationOptions()
            // Verschieben statt kopieren: braucht den Platz nur einmal.
            options.shouldMoveFile = true
            request.addResource(with: .video, fileURL: file, options: options)
            request.creationDate = date
            request.location = place
            guard let new = request.placeholderForCreatedAsset else { return }
            created.id = new.localIdentifier
            for album in targets { PHAssetCollectionChangeRequest(for: album)?.addAssets([new] as NSArray) }
        }
        guard let id = created.id else { throw ShrinkFailure.notSaved }
        return id
    }
}

enum VideoShrinker {
    /// Höchstens so viel vom Original darf übrig bleiben, sonst lohnt es sich nicht.
    static let worthwhile = 0.8

    /// Ordner für die Zwischendatei. Er wird vor und nach jedem Verkleinern und beim Start der App geleert.
    static var folder: URL { FileManager.default.temporaryDirectory.appendingPathComponent("verkleinert", isDirectory: true) }
    static func clear(_ folder: URL = VideoShrinker.folder) { try? FileManager.default.removeItem(at: folder) }

    /// So viel Platz muss frei sein: reichlich für 1080p, nie mehr als das Original, dazu etwas Luft.
    static func neededSpace(seconds: Double, original: Int64) -> Int64 {
        min(original, Int64(seconds * 2_000_000)) + 200_000_000
    }

    static func freeSpace() -> Int64? {
        let home = URL(fileURLWithPath: NSHomeDirectory())
        return (try? home.resourceValues(forKeys: [.volumeAvailableCapacityForImportantUsageKey]))?.volumeAvailableCapacityForImportantUsage
    }

    /// Kodiert auf dem iPhone neu, höchstens 1080p, mit Ton und den Angaben aus der Datei.
    static func export(_ asset: AVAsset, to file: URL, progress: @escaping @Sendable (Double) -> Void) async throws {
        var preset = AVAssetExportPresetHEVC1920x1080
        let fits = await AVAssetExportSession.compatibility(ofExportPreset: preset, with: asset, outputFileType: .mov)
        if !fits { preset = AVAssetExportPreset1920x1080 }
        guard let session = AVAssetExportSession(asset: asset, presetName: preset) else { throw ShrinkFailure.broken }
        session.outputURL = file
        session.outputFileType = .mov
        if let details = try? await asset.load(.metadata), !details.isEmpty { session.metadata = details }
        try Task.checkCancellation()
        let watch = Task {
            while !Task.isCancelled {
                progress(Double(session.progress))
                try? await Task.sleep(nanoseconds: 300_000_000)
            }
        }
        defer { watch.cancel() }
        await withTaskCancellationHandler {
            await session.export()
        } onCancel: {
            session.cancelExport()
        }
        try Task.checkCancellation()
        guard session.status == .completed else { throw session.error ?? ShrinkFailure.broken }
    }

    /// Ist der Speicher voll?
    static func isFull(_ error: Error) -> Bool {
        let e = error as NSError
        if e.domain == AVFoundationErrorDomain, e.code == AVError.Code.diskFull.rawValue { return true }
        if e.domain == PHPhotosErrorDomain, e.code == PHPhotosError.Code.notEnoughSpace.rawValue { return true }
        if e.domain == NSCocoaErrorDomain, e.code == NSFileWriteOutOfSpaceError { return true }
        return (e.userInfo[NSUnderlyingErrorKey] as? Error).map(isFull) ?? false
    }
}

/// Ein Video verkleinern, Schritt für Schritt: umwandeln, prüfen, Größe zeigen, nach dem Ja sichern, das Gesicherte noch einmal prüfen.
/// Gelöscht wird hier nie. Erst wenn alles stimmt, gibt `save()` das Original zum Löschen frei; ohne diese Freigabe bleibt es.
@MainActor @Observable
final class ShrinkJob {
    enum Phase: Equatable {
        case ready, working, saving, saved
        /// Umgewandelt und geprüft; Größe der neuen Fassung.
        case result(Int64)
        case failed(ShrinkFailure)
    }

    let video: LibItem
    private(set) var phase: Phase = .ready
    private(set) var progress = 0.0
    @ObservationIgnored private let vault: VideoVault
    @ObservationIgnored private let folder: URL
    @ObservationIgnored private let freeSpace: () -> Int64?
    @ObservationIgnored private var task: Task<Void, Never>?
    @ObservationIgnored private var made: (file: URL, original: StoredVideo, facts: VideoFacts)?

    init(video: LibItem, vault: VideoVault = SystemVideoVault(), folder: URL = VideoShrinker.folder,
         freeSpace: @escaping () -> Int64? = VideoShrinker.freeSpace) {
        self.video = video
        self.vault = vault
        self.folder = folder
        self.freeSpace = freeSpace
    }

    var isBusy: Bool { phase == .working || phase == .saving }

    func start() {
        guard phase == .ready, task == nil else { return }
        // Beispieldaten haben keine Datei.
        if video.demo != nil {
            phase = .result(video.bytes / 100 * 38)
            return
        }
        phase = .working
        task = Task { await work() }
    }

    /// Bis zum Ergebnis oder Fehler warten (Tests).
    func finished() async { await task?.value }

    /// Abbrechen, verwerfen oder Seite geschlossen: Die Zwischendatei verschwindet, in der Mediathek ist nichts passiert.
    /// Läuft gerade das Sichern, räumt es selbst auf.
    func stop() {
        if phase == .working { task?.cancel() } else if phase != .saving { tidy() }
    }

    private func tidy() {
        made = nil
        VideoShrinker.clear(folder)
    }

    private func work() async {
        do {
            let original = try await vault.original(video.id)
            guard let facts = await VideoFacts.read(original.asset) else { throw ShrinkFailure.broken }
            if let free = freeSpace(), free < VideoShrinker.neededSpace(seconds: facts.seconds, original: video.bytes) { throw ShrinkFailure.noSpace }
            VideoShrinker.clear(folder)
            try FileManager.default.createDirectory(at: folder, withIntermediateDirectories: true)
            let file = folder.appendingPathComponent(UUID().uuidString + ".mov")
            try await VideoShrinker.export(original.asset, to: file) { [weak self] value in
                Task { @MainActor [weak self] in self?.progress = value }
            }
            guard let new = await VideoFacts.read(AVURLAsset(url: file)), new.keeps(facts) else { throw ShrinkFailure.broken }
            let bytes = Int64((try file.resourceValues(forKeys: [.fileSizeKey])).fileSize ?? 0)
            guard bytes > 0 else { throw ShrinkFailure.broken }
            guard Double(bytes) <= Double(video.bytes) * VideoShrinker.worthwhile else { throw ShrinkFailure.notSmaller }
            try Task.checkCancellation()
            made = (file, original, facts)
            phase = .result(bytes)
        } catch {
            let wasStopped = Task.isCancelled
            tidy()
            if wasStopped {
                phase = .ready
            } else {
                phase = .failed((error as? ShrinkFailure) ?? (VideoShrinker.isFull(error) ? .noSpace : .broken))
            }
        }
        task = nil
    }

    /// Nach dem Ja: neue Fassung sichern, dann das Gesicherte aus der Mediathek lesen und mit dem Original vergleichen (lesbar, Länge, Ton,
    /// Datum, Ort). Nur wenn alles stimmt, kommt das Original zurück und darf nach der iOS-Rückfrage gelöscht werden. Seine Größe ist dann
    /// um die neue Fassung kleiner, denn nur der Unterschied wird frei.
    func save() async -> LibItem? {
        guard case .result(let bytes) = phase else { return nil }
        var gone = video
        gone.bytes = max(0, video.bytes - bytes)
        if video.demo != nil {
            phase = .saved
            return gone
        }
        guard let made else { return nil }
        phase = .saving
        defer { tidy() }
        do {
            let id = try await vault.save(made.file, like: video.id)
            guard let stored = await fetch(id), stored.isTaken(like: made.original),
                  let facts = await VideoFacts.read(stored.asset), facts.keeps(made.facts) else {
                phase = .failed(.unchecked)
                return nil
            }
            phase = .saved
            return gone
        } catch {
            phase = .failed(VideoShrinker.isFull(error) ? .noSpace : .notSaved)
            return nil
        }
    }

    /// Direkt nach dem Sichern ist die Datei manchmal noch nicht zu lesen: höchstens dreimal nachsehen.
    private func fetch(_ id: String) async -> StoredVideo? {
        for attempt in 0..<3 {
            if attempt > 0 { try? await Task.sleep(nanoseconds: 500_000_000) }
            if let found = await vault.saved(id) { return found }
        }
        return nil
    }
}
