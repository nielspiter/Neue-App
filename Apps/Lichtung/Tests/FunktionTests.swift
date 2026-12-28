import AVFoundation
import CoreImage
import CoreLocation
import Photos
import UIKit
import XCTest
@testable import Lichtung

// MARK: - FM2 Bereich „Unscharf“

final class UnscharfTests: XCTestCase {
    private func picture(_ name: String) throws -> CGImage {
        let path = try XCTUnwrap(Bundle.main.path(forResource: name, ofType: "jpg"), name)
        return try XCTUnwrap(UIImage(contentsOfFile: path)?.cgImage, name)
    }

    private func verdict(_ image: CGImage) -> Bool? {
        let gray = LibraryScanner.grayscale(image, maxSide: 256)
        return BlurCheck.isBlurred(gray.pixels, width: gray.width, height: gray.height)
    }

    /// Dasselbe Bild, so stark verwischt, wie es ein verwackeltes Handyfoto ist (0,8 % der langen Seite).
    private func blurred(_ image: CGImage) throws -> CGImage {
        let input = CIImage(cgImage: image)
        let soft = input.clampedToExtent().applyingGaussianBlur(sigma: Double(max(image.width, image.height)) * 0.008).cropped(to: input.extent)
        return try XCTUnwrap(CIContext().createCGImage(soft, from: input.extent))
    }

    func testSharpPhotosAreNeverCalledBlurryAndBlurredOnesAre() throws {
        for name in ["demo-markt", "demo-hund-1", "demo-fruehstueck", "demo-rad", "demo-balkon", "demo-segelboot-1", "demo-kaefer", "demo-konzert"] {
            let sharp = try picture(name)
            XCTAssertNotEqual(verdict(sharp), true, "\(name) ist scharf")
            XCTAssertEqual(verdict(try blurred(sharp)), true, "\(name) ist verwischt")
        }
    }

    /// Himmel, Nebel, weiße Wand, Nacht: wenig Kanten heißt nicht verwackelt.
    func testNoStatementWithoutEdges() {
        let side = 256
        XCTAssertNil(BlurCheck.isBlurred([UInt8](repeating: 128, count: side * side), width: side, height: side))
        let sky = (0..<(side * side)).map { UInt8(90 + ($0 / side) / 2) }
        XCTAssertNil(BlurCheck.isBlurred(sky, width: side, height: side))
        XCTAssertNil(BlurCheck.isBlurred([UInt8](repeating: 10, count: side * side), width: side, height: side))
        XCTAssertNil(BlurCheck.isBlurred([], width: 0, height: 0))
        // Eine einzige scharfe Kante im Bild genügt für „scharf“.
        let edge = (0..<(side * side)).map { UInt8($0 % side < side / 2 ? 60 : 180) }
        XCTAssertEqual(BlurCheck.isBlurred(edge, width: side, height: side), false)
    }

    private final class ShakySource: PhotoSource {
        static let start = DemoLibrary.date(2026, 10, 1)
        let shaky: Set<String>
        let list: [LibItem]
        private(set) var asked: [String] = []

        init(_ list: [LibItem], shaky: Set<String>) {
            self.list = list
            self.shaky = shaky
        }

        func items() -> [LibItem] { list }
        func size(of item: LibItem) async -> Int64? { 4_000_000 }
        func digest(of item: LibItem) async -> FileDigest? { nil }
        func thumbprint(of id: String) -> UInt64? { nil }
        func text(of id: String) async -> String? { "" }
        func look(at id: String) async -> ShotMetrics? {
            ShotMetrics(sharpness: 300, faceQuality: nil, eyesOpen: 0, faces: 0, brightness: 0.5)
        }
        func distance(_ a: String, _ b: String) -> Float? { 0.1 }
        func isBlurred(_ item: LibItem) async -> Bool? {
            asked.append(item.id)
            return shaky.contains(item.id)
        }
        func finish() {}
    }

    private func photo(_ id: String, hours: Double, favorite: Bool = false, screenshot: Bool = false, video: Bool = false, burst: Bool = false) -> LibItem {
        LibItem(id: id, bytes: 1_000_000, date: ShakySource.start.addingTimeInterval(-hours * 3_600), isVideo: video, duration: video ? 5 : 0,
                pixelWidth: 4032, pixelHeight: 3024, isScreenshot: screenshot, isFavorite: favorite, isEstimate: true, isBurst: burst)
    }

    /// Nur verwackelte Einzelfotos: keine scharfen, keine Favoriten, keine Screenshots, Videos, Stapel und nichts aus einer Serie.
    func testOnlySingleShakyPhotosAreFound() async {
        let all = [
            photo("wackel", hours: 1), photo("scharf", hours: 2), photo("herz", hours: 3, favorite: true), photo("schirm", hours: 4, screenshot: true),
            photo("film", hours: 5, video: true), photo("stapel", hours: 6, burst: true),
            photo("serie1", hours: 7), photo("serie2", hours: 7 + 2 / 3_600),
        ]
        let source = ShakySource(all, shaky: Set(all.map(\.id)).subtracting(["scharf"]))
        let report = await LibraryScanner(source: source).scan(now: ShakySource.start, readings: [:]) { _ in }
        XCTAssertEqual(report.series.count, 1)
        XCTAssertEqual(report.blurry.map(\.id), ["wackel"])
        XCTAssertEqual(Set(source.asked), ["wackel", "scharf"], "Mehr wird nicht geladen")
        XCTAssertEqual(report.blurUnchecked, 0)
        XCTAssertFalse(report.sum(.blurry).isEstimate, "Die Größe ist gemessen")
        // Nichts ist vorgewählt, und die große Zahl zählt es nicht mit.
        XCTAssertTrue(report.proposal(.blurry).isEmpty)
        XCTAssertEqual(report.count(.blurry), 1)
        XCTAssertFalse(LibraryReport.counted.contains(.blurry))
        XCTAssertFalse(report.passHints().keys.contains("wackel"))
        // Ohne Zeit bleibt es ungeprüft und wird gesagt.
        let hurried = await LibraryScanner(source: source, blurBudget: 0).scan(now: ShakySource.start, readings: [:]) { _ in }
        XCTAssertTrue(hurried.blurry.isEmpty)
        XCTAssertEqual(hurried.blurUnchecked, 2)
    }

    func testFavoritesKeptAndDeletedLeaveTheArea() {
        var report = LibraryReport()
        report.blurry = ["a", "b", "c", "d"].map { photo($0, hours: 1) }
        report.items = report.blurry
        var choices = Choices()
        choices.keep(["a"])
        choices.mark("b", because: [])
        XCTAssertEqual(report.applying(choices).blurry.map(\.id), ["c", "d"])
        report.sync(with: ["a": false, "b": false, "c": true])
        XCTAssertEqual(report.blurry.map(\.id), ["a", "b"], "c ist jetzt Favorit, d ist weg")
    }

    @MainActor func testAreaOnTheStartPage() {
        let demo = DemoLibrary.report()
        XCTAssertEqual(demo.blurry.count, 4)
        for item in demo.blurry { XCTAssertTrue(DemoMotif.at(item.demo?.palette ?? 0).showsBlur, item.id) }
        // Der Hauptknopf führt nie dorthin: Die App schlägt Unscharfes nicht von selbst vor.
        XCTAssertFalse(StartView.steps(demo).contains(.blurry))
        XCTAssertFalse(StartView.rows(demo).contains(.blurry))
        XCTAssertNotNil(StartView.size(.blurry, demo))
        // Unter „bleiben“ steht kein Bild, das zugleich zu prüfen ist.
        var only = LibraryReport()
        only.items = (0..<5).map { photo("n\($0)", hours: Double($0)) }
        only.blurry = [only.items[0]]
        XCTAssertFalse(StartView.newest(only, without: []).map(\.id).contains("n0"))
        XCTAssertNil(StartView.primary(only))
    }

    /// Dateien früherer Fassungen kennen „verwackelt“ noch nicht und bleiben lesbar.
    @MainActor func testOldFileCacheStillLoads() throws {
        struct Old: Codable { var changed: Double; var bytes: Int64? }
        let url = try XCTUnwrap(FileCache.url(in: ownFolder))
        CacheFile.save(["a": Old(changed: 3, bytes: 7)], to: url)
        let entry = try XCTUnwrap(FileCache.load(in: ownFolder)["a"])
        XCTAssertEqual(entry.bytes, 7)
        XCTAssertNil(entry.blurred)
    }
}

// MARK: - FM1 Große Videos verkleinern

@MainActor
final class VerkleinernTests: XCTestCase {
    /// Ersatz für die Mediathek: merkt sich, was gesichert wurde.
    private final class FakeVault: VideoVault {
        var source: StoredVideo?
        var failure: Error?
        /// Was nach dem Sichern in der Mediathek steht; nil = die gesicherte Datei mit Datum und Ort des Originals.
        var wrongPlace = false
        var wrongDate = false
        var damaged: AVAsset?
        let shelf: URL
        private(set) var saves = 0

        init(_ source: StoredVideo?, shelf: URL) {
            self.source = source
            self.shelf = shelf
        }

        func original(_ id: String) async throws -> StoredVideo {
            guard let source else { throw ShrinkFailure.notHere }
            return source
        }

        func save(_ file: URL, like id: String) async throws -> String {
            if let failure { throw failure }
            saves += 1
            try FileManager.default.copyItem(at: file, to: shelf)
            return "neu"
        }

        func saved(_ id: String) async -> StoredVideo? {
            guard let source else { return nil }
            return StoredVideo(asset: damaged ?? AVURLAsset(url: shelf), date: wrongDate ? .now : source.date,
                               place: wrongPlace ? nil : source.place)
        }
    }

    private let taken = DemoLibrary.date(2025, 7, 12, 18, 30)
    private let place = CLLocation(latitude: 46.6103, longitude: 13.8558)
    private var temp: URL { ownFolder.appendingPathComponent("zwischen", isDirectory: true) }
    private var shelf: URL { ownFolder.appendingPathComponent("gesichert.mov") }

    /// 4K-Video voller Rauschen (darum groß) mit Aufnahmedatum und Ort in der Datei.
    private func makeFilm(seconds: Int = 2) async throws -> URL {
        let url = ownFolder.appendingPathComponent("film-\(UUID().uuidString).mov")
        let writer = try AVAssetWriter(outputURL: url, fileType: .mov)
        let input = AVAssetWriterInput(mediaType: .video, outputSettings: [
            AVVideoCodecKey: AVVideoCodecType.h264, AVVideoWidthKey: 3840, AVVideoHeightKey: 2160,
            AVVideoCompressionPropertiesKey: [AVVideoAverageBitRateKey: 120_000_000],
        ])
        let adaptor = AVAssetWriterInputPixelBufferAdaptor(assetWriterInput: input, sourcePixelBufferAttributes: [
            kCVPixelBufferPixelFormatTypeKey as String: kCVPixelFormatType_32BGRA,
            kCVPixelBufferWidthKey as String: 3840, kCVPixelBufferHeightKey as String: 2160,
        ])
        let where_ = AVMutableMetadataItem()
        where_.identifier = .quickTimeMetadataLocationISO6709
        where_.dataType = kCMMetadataDataType_QuickTimeMetadataLocation_ISO6709 as String
        where_.value = "+46.6103+013.8558/" as NSString
        let when = AVMutableMetadataItem()
        when.identifier = .quickTimeMetadataCreationDate
        when.dataType = kCMMetadataBaseDataType_UTF8 as String
        when.value = "2025-07-12T18:30:00+0200" as NSString
        writer.metadata = [where_, when]
        writer.add(input)
        guard writer.startWriting() else { throw writer.error ?? ShrinkFailure.broken }
        writer.startSession(atSourceTime: .zero)
        for frame in 0..<(seconds * 15) {
            while !input.isReadyForMoreMediaData { try await Task.sleep(nanoseconds: 5_000_000) }
            var made: CVPixelBuffer?
            CVPixelBufferCreate(nil, 3840, 2160, kCVPixelFormatType_32BGRA, nil, &made)
            let buffer = try XCTUnwrap(made)
            CVPixelBufferLockBaseAddress(buffer, [])
            if let base = CVPixelBufferGetBaseAddress(buffer) { arc4random_buf(base, CVPixelBufferGetBytesPerRow(buffer) * 2160) }
            CVPixelBufferUnlockBaseAddress(buffer, [])
            adaptor.append(buffer, withPresentationTime: CMTime(value: CMTimeValue(frame), timescale: 15))
        }
        input.markAsFinished()
        await writer.finishWriting()
        guard writer.status == .completed else { throw writer.error ?? ShrinkFailure.broken }
        return url
    }

    /// Dasselbe Video mit Ton darunter.
    private func withSound(_ film: URL) async throws -> AVAsset {
        let sound = ownFolder.appendingPathComponent("ton-\(UUID().uuidString).caf")
        let format = try XCTUnwrap(AVAudioFormat(standardFormatWithSampleRate: 44_100, channels: 1))
        do {
            let file = try AVAudioFile(forWriting: sound, settings: format.settings)
            let buffer = try XCTUnwrap(AVAudioPCMBuffer(pcmFormat: format, frameCapacity: 88_200))
            buffer.frameLength = 88_200
            let samples = try XCTUnwrap(buffer.floatChannelData)
            for i in 0..<88_200 { samples[0][i] = sinf(Float(i) * 0.0627) * 0.4 }
            try file.write(from: buffer)
        }
        let both = AVMutableComposition()
        for (url, kind) in [(film, AVMediaType.video), (sound, .audio)] {
            let asset = AVURLAsset(url: url)
            let tracks = try await asset.loadTracks(withMediaType: kind)
            let track = try XCTUnwrap(tracks.first)
            let length = try await asset.load(.duration)
            let target = try XCTUnwrap(both.addMutableTrack(withMediaType: kind, preferredTrackID: kCMPersistentTrackID_Invalid))
            try target.insertTimeRange(CMTimeRange(start: .zero, duration: length), of: track, at: .zero)
        }
        return both
    }

    private func bytes(_ url: URL) throws -> Int64 { Int64(try XCTUnwrap(try url.resourceValues(forKeys: [.fileSizeKey]).fileSize)) }

    private func item(_ bytes: Int64) -> LibItem {
        LibItem(id: "v", bytes: bytes, date: taken, isVideo: true, duration: 2, pixelWidth: 3840, pixelHeight: 2160)
    }

    private func makeJob(_ vault: FakeVault, bytes: Int64, free: Int64 = 50_000_000_000) -> ShrinkJob {
        ShrinkJob(video: item(bytes), vault: vault, folder: temp, freeSpace: { free })
    }

    private var hasLeftovers: Bool { FileManager.default.fileExists(atPath: temp.path) }

    /// Der ganze Weg: kleiner, gleich lang, mit Ton, höchstens 1080p. Erst nach geprüftem Sichern kommt das Original zum Löschen zurück.
    func testFourKBecomesSmallerAndKeepsLengthAndSound() async throws {
        let film = try await makeFilm()
        let source = try await withSound(film)
        let before = try bytes(film)
        let vault = FakeVault(StoredVideo(asset: source, date: taken, place: place), shelf: shelf)
        let job = makeJob(vault, bytes: before)
        let early = await job.save()
        XCTAssertNil(early, "Vor dem Ergebnis gibt es nichts zu löschen")
        job.start()
        await job.finished()
        guard case .result(let after) = job.phase else { return XCTFail("\(job.phase)") }
        XCTAssertLessThan(after, before)
        XCTAssertEqual(vault.saves, 0, "Vor dem Ja kommt nichts in die Mediathek")

        let given = await job.save()
        let original = try XCTUnwrap(given)
        XCTAssertEqual(original.id, "v")
        XCTAssertEqual(original.bytes, before - after, "Die Bilanz zählt nur, was wirklich frei wird")
        XCTAssertEqual(vault.saves, 1)
        XCTAssertFalse(hasLeftovers, "Zwischendatei gelöscht")

        let small = AVURLAsset(url: shelf)
        let read = await VideoFacts.read(small), wanted = await VideoFacts.read(source)
        let facts = try XCTUnwrap(read)
        XCTAssertTrue(facts.keeps(try XCTUnwrap(wanted)))
        XCTAssertNotNil(facts.audioSeconds)
        let tracks = try await small.loadTracks(withMediaType: .video)
        let size = try await XCTUnwrap(tracks.first).load(.naturalSize)
        XCTAssertLessThanOrEqual(max(size.width, size.height), 1920)
        let again = await job.save()
        XCTAssertNil(again, "Nur einmal")
    }

    /// Datum und Ort stehen auch in der neuen Datei noch.
    func testFileKeepsDateAndPlace() async throws {
        let film = try await makeFilm(seconds: 1)
        let small = ownFolder.appendingPathComponent("klein.mov")
        try await VideoShrinker.export(AVURLAsset(url: film), to: small) { _ in }
        let details = try await AVURLAsset(url: small).load(.metadata)
        var texts: [String] = []
        for detail in details { if let text = try? await detail.load(.stringValue) { texts.append(text) } }
        XCTAssertTrue(texts.contains { $0.contains("46.6103") }, "\(texts)")
        XCTAssertTrue(texts.contains { $0.hasPrefix("2025-07-12") }, "\(texts)")
    }

    /// Stimmt an der gesicherten Fassung etwas nicht, wird das Original nicht zum Löschen freigegeben.
    func testOriginalStaysWhenTheSavedVersionIsNotProven() async throws {
        let film = try await makeFilm(seconds: 1)
        let source = StoredVideo(asset: AVURLAsset(url: film), date: taken, place: place)
        let before = try bytes(film)
        let broken = ownFolder.appendingPathComponent("kaputt.mov")
        try Data([1, 2, 3]).write(to: broken)
        let changes: [(FakeVault) -> Void] = [
            { $0.wrongPlace = true }, { $0.wrongDate = true }, { $0.damaged = AVURLAsset(url: broken) }, { $0.failure = CocoaError(.fileWriteUnknown) },
            { $0.failure = CocoaError(.fileWriteOutOfSpace) },
        ]
        let wanted: [ShrinkFailure] = [.unchecked, .unchecked, .unchecked, .notSaved, .noSpace]
        for (change, failure) in zip(changes, wanted) {
            try? FileManager.default.removeItem(at: shelf)
            let vault = FakeVault(source, shelf: shelf)
            change(vault)
            let job = makeJob(vault, bytes: before)
            job.start()
            await job.finished()
            let original = await job.save()
            XCTAssertNil(original, failure.rawValue)
            XCTAssertEqual(job.phase, .failed(failure))
            XCTAssertFalse(hasLeftovers)
            XCTAssertTrue(FileManager.default.fileExists(atPath: film.path), "Das Original ist unberührt")
        }
    }

    /// Kein Platz, nur in iCloud, kaum kleiner, abgebrochen: nichts gesichert, nichts übrig, nichts zu löschen.
    func testStoppingEarlyChangesNothing() async throws {
        let film = try await makeFilm(seconds: 1)
        let source = StoredVideo(asset: AVURLAsset(url: film), date: taken, place: place)
        let before = try bytes(film)

        let full = FakeVault(source, shelf: shelf)
        let noSpace = makeJob(full, bytes: before, free: 1_000_000)
        noSpace.start()
        await noSpace.finished()
        XCTAssertEqual(noSpace.phase, .failed(.noSpace))

        let cloud = makeJob(FakeVault(nil, shelf: shelf), bytes: before)
        cloud.start()
        await cloud.finished()
        XCTAssertEqual(cloud.phase, .failed(.notHere))

        let small = makeJob(FakeVault(source, shelf: shelf), bytes: 1_000)
        small.start()
        await small.finished()
        XCTAssertEqual(small.phase, .failed(.notSmaller))

        let vault = FakeVault(source, shelf: shelf)
        let stopped = makeJob(vault, bytes: before)
        stopped.start()
        stopped.stop()
        await stopped.finished()
        XCTAssertEqual(stopped.phase, .ready)

        // Ergebnis verworfen
        let discarded = makeJob(vault, bytes: before)
        discarded.start()
        await discarded.finished()
        discarded.stop()
        let original = await discarded.save()
        XCTAssertNil(original)
        XCTAssertEqual(vault.saves + full.saves, 0)
        XCTAssertFalse(hasLeftovers)
        XCTAssertEqual(try bytes(film), before)
    }

    func testLengthAndSoundMustMatch() {
        let original = VideoFacts(seconds: 60, audioSeconds: 60, isReadable: true)
        XCTAssertTrue(VideoFacts(seconds: 60.04, audioSeconds: 59.9, isReadable: true).keeps(original))
        XCTAssertFalse(VideoFacts(seconds: 58, audioSeconds: 58, isReadable: true).keeps(original), "zu kurz")
        XCTAssertFalse(VideoFacts(seconds: 60, audioSeconds: nil, isReadable: true).keeps(original), "ohne Ton")
        XCTAssertFalse(VideoFacts(seconds: 60, audioSeconds: 20, isReadable: true).keeps(original), "Ton bricht ab")
        XCTAssertFalse(VideoFacts(seconds: 60, audioSeconds: 60, isReadable: false).keeps(original), "nicht lesbar")
        XCTAssertTrue(VideoFacts(seconds: 60, audioSeconds: nil, isReadable: true).keeps(VideoFacts(seconds: 60, audioSeconds: nil, isReadable: true)))
        XCTAssertLessThan(VideoShrinker.neededSpace(seconds: 60, original: 10_000_000_000), 1_000_000_000)
        XCTAssertEqual(VideoShrinker.neededSpace(seconds: 60, original: 50_000_000), 250_000_000)
    }

    /// Das Original geht den einen Löschweg: iOS fragt, Gratis-Zähler und Bilanz zählen, ein „Nicht erlauben“ lässt alles stehen.
    func testDeletingTheOriginalGoesThroughTheOneWay() async throws {
        let suite = "lichtung.tests.verkleinern"
        let defaults = try XCTUnwrap(UserDefaults(suiteName: suite))
        defaults.removePersistentDomain(forName: suite)
        let library = FakeLibrary(["v"])
        let store = LibraryStore(demo: false, library: library, defaults: defaults, cancelReminder: {}, folder: ownFolder)
        var report = LibraryReport()
        report.videos = [item(900_000_000)]
        report.items = report.videos
        store.report = report
        var original = item(900_000_000)
        original.bytes = 600_000_000

        library.failure = NSError(domain: PHPhotosErrorDomain, code: PHPhotosError.Code.userCancelled.rawValue)
        let refused = await store.delete([original], area: .videos, premium: false)
        XCTAssertFalse(refused)
        XCTAssertEqual(library.photos.count, 1)
        XCTAssertFalse(store.deleteFailed)

        library.failure = nil
        let ok = await store.delete([original], area: .videos, premium: false)
        XCTAssertTrue(ok)
        XCTAssertEqual(store.ledger.totalFreed, 600_000_000)
        XCTAssertEqual(store.freeLeft, FreeAllowance.limit - 1)
        XCTAssertTrue(store.report?.videos.isEmpty ?? false)
    }

    func testEveryFailureHasItsOwnText() {
        for reason in ShrinkFailure.allCases {
            let key = "shrink.failed.\(reason.rawValue)"
            XCTAssertNotEqual(T(key), key)
        }
    }
}
