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
    /// Das Original wurde in Fotos geändert, während die neue Fassung wartete.
    case changed
    /// Gesichert, aber die Prüfung der gesicherten Fassung ging nicht.
    case unchecked
}

/// Ein kleines Graubild aus dem Video und der Zeitpunkt, zu dem es wirklich gehört.
struct VideoLook: Equatable {
    static let side = 16
    var time: Double
    var gray: [UInt8]

    /// Zeigt die neue Fassung hier dasselbe? Steht dort ein früheres Bild (eingefroren), ein schwarzes oder ein ganz anderes: nein.
    func shows(_ original: VideoLook) -> Bool {
        guard time >= original.time - VideoFacts.tolerance, !gray.isEmpty, gray.count == original.gray.count else { return false }
        var gap = 0
        for (new, old) in zip(gray, original.gray) { gap += abs(Int(new) - Int(old)) }
        guard gap <= 32 * gray.count else { return false }
        // Dunkle Aufnahmen liegen nah an Schwarz: Dort muss wenigstens die Zeichnung noch da sein.
        let before = Self.contrast(original.gray)
        return before <= 24 || Self.contrast(gray) >= before / 2
    }

    private static func contrast(_ gray: [UInt8]) -> Int { Int(gray.max() ?? 0) - Int(gray.min() ?? 0) }
}

/// Was sich an einem Video nachprüfen lässt: Länge, Bildspur bis zum Ende, Auflösung, Inhalt, Ton.
struct VideoFacts: Equatable {
    var seconds: Double
    /// Beginn und Ende der Bildspur. Die Gesamtlänge allein sagt nichts darüber: Der Ton kann weiterlaufen.
    var pictureStart: Double
    var pictureEnd: Double
    /// Zeitpunkt des letzten Bildes, das sich wirklich entschlüsseln ließ.
    var lastPicture: Double
    var pictureTracks = 1
    /// Lange und kurze Seite in Pixeln.
    var longSide: Double
    var shortSide: Double
    /// Bis hierhin ließ sich der Ton lesen; nil = ohne Ton.
    var audioSeconds: Double?
    /// Über die ganze Länge verteilte Bilder.
    var looks: [VideoLook]
    /// Alle verteilten Bilder, die letzten Sekunden der Bildspur und das Ende des Tons ließen sich wirklich lesen.
    var isReadable: Bool

    static let tolerance = 0.5

    /// Ist die neue Fassung nachweislich so lang wie das Original, bis zum Ende bebildert, scharf genug und mit seinem Ton?
    /// Im Zweifel nein: Auch ein Original, das sich nicht ganz lesen ließ, taugt nicht zum Vergleich.
    func keeps(_ original: VideoFacts) -> Bool {
        guard isReadable, original.isReadable, abs(seconds - original.seconds) <= Self.tolerance else { return false }
        guard pictureStart <= original.pictureStart + Self.tolerance, pictureEnd >= original.pictureEnd - Self.tolerance,
              lastPicture >= original.lastPicture - Self.tolerance else { return false }
        guard isSharp(for: original) else { return false }
        guard !looks.isEmpty, looks.count == original.looks.count, zip(looks, original.looks).allSatisfy({ $0.shows($1) }) else { return false }
        guard let before = original.audioSeconds else { return true }
        guard let after = audioSeconds else { return false }
        return after >= before - Self.tolerance
    }

    /// Versprochen ist 1080p: weniger darf es nur sein, wenn schon das Original weniger hat.
    private func isSharp(for original: VideoFacts) -> Bool {
        guard original.longSide > 0, original.shortSide > 0 else { return false }
        let scale = min(1, 1920 / original.longSide, 1080 / original.shortSide) * 0.95
        return longSide >= original.longSide * scale && shortSide >= original.shortSide * scale
    }

    /// Verteilte Zeitpunkte, der letzte kurz vor dem Ende. Alle 30 Sekunden einer, mindestens 5, höchstens 20.
    static func times(from start: Double, to end: Double) -> [Double] {
        let last = max(start, end - tolerance - 0.1)
        let count = min(20, max(5, Int((last - start) / 30) + 1))
        return (0..<count).map { start + (last - start) * Double($0) / Double(count - 1) }
    }

    /// `original`: Die neue Fassung wird genau an den Stellen angesehen, an denen auch das Original angesehen wurde.
    static func read(_ asset: AVAsset, like original: VideoFacts? = nil) async -> VideoFacts? {
        guard let length = try? await asset.load(.duration), length.isNumeric, length.seconds > 0,
              let pictures = try? await asset.loadTracks(withMediaType: .video), let picture = pictures.first,
              let range = try? await picture.load(.timeRange), range.start.isNumeric, range.end.isNumeric, range.duration.seconds > 0,
              let size = try? await picture.load(.naturalSize),
              let sounds = try? await asset.loadTracks(withMediaType: .audio) else { return nil }
        let start = range.start.seconds, end = range.end.seconds
        let wanted = original.map { times(from: $0.pictureStart, to: $0.pictureEnd) } ?? times(from: start, to: end)
        let looks = await look(at: wanted, in: asset)
        let last = lastPicture(of: picture, in: asset, until: end)
        // Hat das Video mehrere Tonspuren, zählt nur, was sich bis zum Ende abspielen lässt.
        var audio: Double?
        for track in sounds {
            guard let sound = try? await track.load(.timeRange), sound.end.isNumeric, sound.end.seconds > (audio ?? 0) else { continue }
            let tail = readTail(of: track, in: asset, settings: [AVFormatIDKey: kAudioFormatLinearPCM], from: sound.end.seconds - 2, to: sound.end.seconds)
            if tail.isWhole, tail.last != nil { audio = sound.end.seconds }
        }
        return VideoFacts(seconds: length.seconds, pictureStart: start, pictureEnd: end, lastPicture: last ?? 0, pictureTracks: pictures.count,
                          longSide: Double(max(abs(size.width), abs(size.height))), shortSide: Double(min(abs(size.width), abs(size.height))),
                          audioSeconds: audio, looks: looks,
                          isReadable: looks.count == wanted.count && last != nil && (sounds.isEmpty || audio != nil))
    }

    /// Genau diese Zeitpunkte, ohne Spielraum: Mit Spielraum käme aus beiden Fassungen ein verschiedenes Bild.
    private static func look(at times: [Double], in asset: AVAsset) async -> [VideoLook] {
        let generator = AVAssetImageGenerator(asset: asset)
        generator.maximumSize = CGSize(width: 320, height: 320)
        generator.appliesPreferredTrackTransform = true
        generator.requestedTimeToleranceBefore = .zero
        generator.requestedTimeToleranceAfter = .zero
        var looks: [VideoLook] = []
        for time in times {
            guard let found = try? await generator.image(at: CMTime(seconds: time, preferredTimescale: 600)), found.actualTime.isNumeric,
                  let tones = gray(found.image) else { return looks }
            looks.append(VideoLook(time: found.actualTime.seconds, gray: tones))
        }
        return looks
    }

    private static func gray(_ image: CGImage) -> [UInt8]? {
        let side = VideoLook.side
        var pixels = [UInt8](repeating: 0, count: side * side)
        let ok = pixels.withUnsafeMutableBytes { buffer -> Bool in
            guard let context = CGContext(data: buffer.baseAddress, width: side, height: side, bitsPerComponent: 8, bytesPerRow: side,
                                          space: CGColorSpaceCreateDeviceGray(), bitmapInfo: CGImageAlphaInfo.none.rawValue) else { return false }
            context.interpolationQuality = .medium
            context.draw(image, in: CGRect(x: 0, y: 0, width: side, height: side))
            return true
        }
        return ok ? pixels : nil
    }

    /// Entschlüsselt die letzten zwei Sekunden der Bildspur. Bildschirmaufnahmen stehen am Ende oft still und haben dort kein eigenes Bild:
    /// dann weiter zurück. Findet sich auch in der letzten Minute keins oder bricht das Lesen ab, gilt die Bildspur als nicht belegt.
    private static func lastPicture(of track: AVAssetTrack, in asset: AVAsset, until end: Double) -> Double? {
        let settings: [String: Any] = [kCVPixelBufferPixelFormatTypeKey as String: kCVPixelFormatType_420YpCbCr8BiPlanarVideoRange]
        for window in [2.0, 10, 60] {
            let tail = readTail(of: track, in: asset, settings: settings, from: end - window, to: end)
            guard tail.isWhole else { return nil }
            if let last = tail.last { return last }
        }
        return nil
    }

    /// Liest einen Abschnitt einer Spur ganz durch. `isWhole` = ohne Fehler bis zum Schluss, `last` = Zeitpunkt des letzten Stücks.
    private static func readTail(of track: AVAssetTrack, in asset: AVAsset, settings: [String: Any], from start: Double,
                                 to end: Double) -> (isWhole: Bool, last: Double?) {
        guard let reader = try? AVAssetReader(asset: asset) else { return (false, nil) }
        let output = AVAssetReaderTrackOutput(track: track, outputSettings: settings)
        output.alwaysCopiesSampleData = false
        guard reader.canAdd(output) else { return (false, nil) }
        reader.add(output)
        reader.timeRange = CMTimeRange(start: CMTime(seconds: max(0, start), preferredTimescale: 600), end: CMTime(seconds: end, preferredTimescale: 600))
        guard reader.startReading() else { return (false, nil) }
        defer { reader.cancelReading() }
        var last: Double?
        while let part = output.copyNextSampleBuffer() {
            guard CMSampleBufferGetNumSamples(part) > 0 else { continue }
            let time = CMSampleBufferGetPresentationTimeStamp(part)
            if time.isNumeric { last = max(last ?? time.seconds, time.seconds) }
        }
        return (reader.status == .completed, last)
    }
}

/// Ein Video der Mediathek mit dem, was beim Verkleinern erhalten bleiben muss.
struct StoredVideo {
    let asset: AVAsset
    let date: Date?
    let place: CLLocation?
    /// Letzte Änderung in Fotos. Eine andere heißt: Die neue Fassung stammt nicht mehr vom jetzigen Stand.
    var changed: Date?
    /// Hat in Fotos eine unbearbeitete Aufnahme hinter der bearbeiteten.
    var isEdited = false
    /// Eigene Alben, die die neue Fassung aufnehmen können (Kennung → Name).
    var albums: [String: String] = [:]
    /// Namen der Alben, in die sich nichts aufnehmen lässt, etwa vom Computer übertragene.
    var closedAlbums: [String] = []
    /// Bei begrenztem Zugriff zeigt iOS der App keine Alben. Dann bleibt keins erhalten.
    var seesAlbums = true

    /// Steht die neue Fassung wirklich in allen Alben, die sie aufnehmen können?
    func isInAlbums(of original: StoredVideo) -> Bool { original.albums.keys.allSatisfy { albums[$0] != nil } }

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
        guard let video = found else { return nil }
        var stored = StoredVideo(asset: video, date: asset.creationDate, place: asset.location, changed: asset.modificationDate)
        stored.isEdited = PHAssetResource.assetResources(for: asset).contains { $0.type == .fullSizeVideo || $0.type == .adjustmentData }
        stored.seesAlbums = PHPhotoLibrary.authorizationStatus(for: .readWrite) == .authorized
        for album in albums(of: asset) {
            if album.canPerform(.addContent) {
                stored.albums[album.localIdentifier] = album.localizedTitle ?? ""
            } else if let title = album.localizedTitle {
                stored.closedAlbums.append(title)
            }
        }
        return stored
    }

    private static func albums(of asset: PHAsset) -> [PHAssetCollection] {
        var found: [PHAssetCollection] = []
        PHAssetCollection.fetchAssetCollectionsContaining(asset, with: .album, options: nil).enumerateObjects { album, _, _ in found.append(album) }
        return found
    }

    private final class Created { var id: String? }

    func save(_ file: URL, like id: String) async throws -> String {
        guard let original = Self.fetch(id) else { throw ShrinkFailure.notSaved }
        let targets = Self.albums(of: original).filter { $0.canPerform(.addContent) }
        let date = original.creationDate, place = original.location, created = Created()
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
    /// Kennung der neuen Fassung in Fotos, sobald sie dort liegt, auch wenn die Prüfung danach scheitert.
    private(set) var savedID: String?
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

    /// Das geprüfte Original, solange das Ergebnis wartet.
    var original: StoredVideo? { made?.original }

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
            guard let facts = await VideoFacts.read(original.asset), facts.isReadable else { throw ShrinkFailure.broken }
            // Mehrere Bildspuren: Beim Umwandeln bliebe nur eine.
            guard facts.pictureTracks == 1 else { throw ShrinkFailure.special }
            // Mit „iPhone-Speicher optimieren“ kann hier nur eine kleine Fassung liegen. Aus ihr darf nie der Ersatz fürs Original werden.
            guard facts.longSide >= Double(max(video.pixelWidth, video.pixelHeight)) * 0.9 else { throw ShrinkFailure.notHere }
            if let free = freeSpace(), free < VideoShrinker.neededSpace(seconds: facts.seconds, original: video.bytes) { throw ShrinkFailure.noSpace }
            VideoShrinker.clear(folder)
            try FileManager.default.createDirectory(at: folder, withIntermediateDirectories: true)
            let file = folder.appendingPathComponent(UUID().uuidString + ".mov")
            try await VideoShrinker.export(original.asset, to: file) { [weak self] value in
                Task { @MainActor [weak self] in self?.progress = value }
            }
            guard let new = await VideoFacts.read(AVURLAsset(url: file), like: facts), new.keeps(facts) else { throw ShrinkFailure.broken }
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

    /// Nach dem Ja: neue Fassung sichern, dann das Gesicherte aus der Mediathek lesen und mit dem Original vergleichen (Bild
    /// bis zum Ende, Länge, Ton, Datum, Ort, Alben). Wurde das Original inzwischen bearbeitet, bleibt es. Nur wenn alles stimmt, kommt das
    /// Original zurück und darf nach der iOS-Rückfrage gelöscht werden. Seine Größe ist dann
    /// um die neue Fassung kleiner, denn nur der Unterschied wird frei.
    func save() async -> LibItem? {
        guard case .result(let bytes) = phase else { return nil }
        var gone = video
        gone.bytes = max(0, video.bytes - bytes)
        if video.demo != nil {
            savedID = video.id + ".neu"
            phase = .saved
            return gone
        }
        guard let made else { return nil }
        phase = .saving
        defer { tidy() }
        do {
            // Zwischen Ergebnis und Ja kann viel Zeit liegen. Vorher nachsehen, sonst läge umsonst eine zweite Fassung in Fotos.
            guard try await vault.original(video.id).changed == made.original.changed else { throw ShrinkFailure.changed }
            let id = try await vault.save(made.file, like: video.id)
            savedID = id
            guard let stored = await fetch(id), stored.isTaken(like: made.original), stored.isInAlbums(of: made.original),
                  let facts = await VideoFacts.read(stored.asset, like: made.facts), facts.keeps(made.facts),
                  let now = try? await vault.original(video.id), now.changed == made.original.changed else {
                phase = .failed(.unchecked)
                return nil
            }
            phase = .saved
            return gone
        } catch {
            phase = .failed((error as? ShrinkFailure) ?? (VideoShrinker.isFull(error) ? .noSpace : .notSaved))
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
