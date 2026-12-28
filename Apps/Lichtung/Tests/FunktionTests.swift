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
        /// Passiert, sobald die neue Fassung gesichert ist.
        var onSave: ((FakeVault) -> Void)?
        var savedAlbums: [String: String]?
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
            onSave?(self)
            return "neu"
        }

        func saved(_ id: String) async -> StoredVideo? {
            guard let source else { return nil }
            return StoredVideo(asset: damaged ?? AVURLAsset(url: shelf), date: wrongDate ? .now : source.date,
                               place: wrongPlace ? nil : source.place, albums: savedAlbums ?? source.albums)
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

    /// Zwei Sekunden Ton.
    private func makeSound() throws -> URL {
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
        return sound
    }

    /// Dasselbe Video mit Ton darunter.
    private func withSound(_ film: URL) async throws -> AVAsset {
        let sound = try makeSound()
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
        let source = StoredVideo(asset: AVURLAsset(url: film), date: taken, place: place, albums: ["a": "Urlaub"])
        let before = try bytes(film)
        let broken = ownFolder.appendingPathComponent("kaputt.mov")
        try Data([1, 2, 3]).write(to: broken)
        let changes: [(FakeVault) -> Void] = [
            { $0.wrongPlace = true }, { $0.wrongDate = true }, { $0.damaged = AVURLAsset(url: broken) }, { $0.failure = CocoaError(.fileWriteUnknown) },
            { $0.failure = CocoaError(.fileWriteOutOfSpace) },
            // Nicht im Album gelandet; Original bearbeitet, während gesichert wurde.
            { $0.savedAlbums = [:] }, { $0.onSave = { $0.source?.changed = .now } },
        ]
        let wanted: [ShrinkFailure] = [.unchecked, .unchecked, .unchecked, .notSaved, .noSpace, .unchecked, .unchecked]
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
            XCTAssertEqual(job.savedID, failure == .unchecked ? "neu" : nil, "Nur was in Fotos liegt, lässt sich wieder entfernen")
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

    /// Angaben eines 60-Sekunden-Videos in 4K, einzeln veränderbar.
    private func facts(_ change: (inout VideoFacts) -> Void = { _ in }) -> VideoFacts {
        let gray = (0..<256).map { UInt8($0 % 16 * 8 + 60) }
        var facts = VideoFacts(seconds: 60, pictureStart: 0, pictureEnd: 60, lastPicture: 59.96, longSide: 3840, shortSide: 2160, audioSeconds: 60,
                               looks: VideoFacts.times(from: 0, to: 60).map { VideoLook(time: $0, gray: gray) }, isReadable: true)
        change(&facts)
        return facts
    }

    func testLengthAndSoundMustMatch() {
        let original = facts()
        XCTAssertTrue(facts { $0.seconds = 60.04; $0.audioSeconds = 59.9 }.keeps(original))
        XCTAssertFalse(facts { $0.seconds = 58; $0.audioSeconds = 58 }.keeps(original), "zu kurz")
        XCTAssertFalse(facts { $0.audioSeconds = nil }.keeps(original), "ohne Ton")
        XCTAssertFalse(facts { $0.audioSeconds = 20 }.keeps(original), "Ton bricht ab")
        XCTAssertFalse(facts { $0.isReadable = false }.keeps(original), "nicht lesbar")
        XCTAssertTrue(facts { $0.audioSeconds = nil }.keeps(facts { $0.audioSeconds = nil }))
        XCTAssertLessThan(VideoShrinker.neededSpace(seconds: 60, original: 10_000_000_000), 1_000_000_000)
        XCTAssertEqual(VideoShrinker.neededSpace(seconds: 60, original: 50_000_000), 250_000_000)
    }

    /// Länge und Ton stimmen, das Bild nicht: Das Original bleibt.
    func testPictureMustLastUntilTheEnd() {
        let original = facts()
        XCTAssertTrue(facts { $0.longSide = 1920; $0.shortSide = 1080 }.keeps(original))
        XCTAssertFalse(facts { $0.pictureEnd = 57 }.keeps(original), "Bildspur endet nach 95 %")
        XCTAssertFalse(facts { $0.pictureStart = 3 }.keeps(original), "Bild beginnt zu spät")
        XCTAssertFalse(facts { $0.lastPicture = 57 }.keeps(original), "Spur lang genug, aber das letzte Bild steht still")
        XCTAssertFalse(facts { $0.looks[3].time = 1 }.keeps(original), "mittendrin eingefroren")
        XCTAssertFalse(facts { $0.looks[2].gray = [UInt8](repeating: 0, count: 256) }.keeps(original), "mittendrin schwarz")
        XCTAssertFalse(facts { $0.looks.removeLast() }.keeps(original), "ein Bild fehlt")
        XCTAssertFalse(facts { $0.looks = [] }.keeps(facts { $0.looks = [] }), "nichts angesehen")
        XCTAssertFalse(facts { $0.longSide = 854; $0.shortSide = 480 }.keeps(original), "unter 1080p")
        XCTAssertTrue(facts { $0.longSide = 854; $0.shortSide = 480 }.keeps(facts { $0.longSide = 854; $0.shortSide = 480 }))
        XCTAssertFalse(facts().keeps(facts { $0.isReadable = false }), "Original nicht lesbar: kein Vergleich, kein Löschen")
        // Dunkle Aufnahme: Schwarz liegt nah daran und reicht trotzdem nicht.
        let night = (0..<256).map { UInt8($0 % 16 * 3) }
        let dark = facts { for i in $0.looks.indices { $0.looks[i].gray = night } }
        XCTAssertTrue(dark.keeps(dark))
        XCTAssertFalse(facts { for i in $0.looks.indices { $0.looks[i].gray = [UInt8](repeating: 0, count: 256) } }.keeps(dark))
        // Das letzte angesehene Bild liegt auch bei einer Stunde kurz vor dem Ende.
        let hour = VideoFacts.times(from: 0, to: 3600)
        XCTAssertEqual(hour.count, 20)
        XCTAssertEqual(hour.last ?? 0, 3599.4, accuracy: 0.01)
        XCTAssertEqual(VideoFacts.times(from: 0, to: 0.3).last, 0)
    }

    /// Echte Dateien: Der Ton läuft vier Sekunden, das Bild nur zwei. Die Gesamtlänge ist dieselbe wie beim ganzen Video.
    func testRealFileWithShortPictureTrackIsRefused() async throws {
        let whole = AVMutableComposition(), cut = AVMutableComposition()
        let film = AVURLAsset(url: try await makeFilm(seconds: 4))
        let noise = AVURLAsset(url: try makeSound())
        let sounds = try await noise.loadTracks(withMediaType: .audio), films = try await film.loadTracks(withMediaType: .video)
        let sound = try XCTUnwrap(sounds.first), picture = try XCTUnwrap(films.first)
        let two = CMTime(value: 2, timescale: 1)
        for (target, seconds) in [(whole, 4), (cut, 2)] {
            let pictures = try XCTUnwrap(target.addMutableTrack(withMediaType: .video, preferredTrackID: kCMPersistentTrackID_Invalid))
            try pictures.insertTimeRange(CMTimeRange(start: .zero, duration: CMTime(value: CMTimeValue(seconds), timescale: 1)), of: picture, at: .zero)
            let tones = try XCTUnwrap(target.addMutableTrack(withMediaType: .audio, preferredTrackID: kCMPersistentTrackID_Invalid))
            for start in [CMTime.zero, two] { try tones.insertTimeRange(CMTimeRange(start: .zero, duration: two), of: sound, at: start) }
        }
        let first = await VideoFacts.read(whole)
        let original = try XCTUnwrap(first)
        XCTAssertTrue(original.isReadable)
        XCTAssertGreaterThan(original.lastPicture, 3.5)
        let second = await VideoFacts.read(cut, like: original)
        let short = try XCTUnwrap(second)
        XCTAssertEqual(short.seconds, original.seconds, accuracy: 0.1)
        XCTAssertFalse(short.keeps(original))
        XCTAssertTrue(original.keeps(original))
    }

    /// Während das Ergebnis wartet, wird das Original bearbeitet oder liegt nur noch in iCloud: Es wird nichts gesichert und nichts freigegeben.
    func testOriginalChangedWhileWaitingStays() async throws {
        let film = try await makeFilm(seconds: 1)
        let source = StoredVideo(asset: AVURLAsset(url: film), date: taken, place: place, changed: taken)
        let edits: [((FakeVault) -> Void, ShrinkFailure)] = [({ $0.source?.changed = .now }, .changed), ({ $0.source = nil }, .notHere)]
        for (edit, failure) in edits {
            let vault = FakeVault(source, shelf: shelf)
            let job = makeJob(vault, bytes: try bytes(film))
            job.start()
            await job.finished()
            edit(vault)
            let original = await job.save()
            XCTAssertNil(original)
            XCTAssertEqual(job.phase, .failed(failure))
            XCTAssertEqual(vault.saves, 0)
            XCTAssertNil(job.savedID)
        }
    }

    /// Auf dem iPhone liegt nur eine kleine Fassung eines 4K-Videos: Aus ihr wird kein Ersatz.
    func testSmallLocalVersionIsNotTheOriginal() async throws {
        let film = try await makeFilm(seconds: 1)
        let vault = FakeVault(StoredVideo(asset: AVURLAsset(url: film), date: taken, place: place), shelf: shelf)
        var video = item(try bytes(film))
        video = LibItem(id: video.id, bytes: video.bytes, date: taken, isVideo: true, duration: 1, pixelWidth: 7680, pixelHeight: 4320)
        let job = ShrinkJob(video: video, vault: vault, folder: temp, freeSpace: { 50_000_000_000 })
        job.start()
        await job.finished()
        XCTAssertEqual(job.phase, .failed(.notHere))
    }

    /// Vor dem Ja steht da, was in diesem Fall noch verloren geht.
    func testLossesAreNamed() {
        let asset = AVMutableComposition()
        XCTAssertEqual(ShrinkSheet.losses(nil), [T("shrink.loss")])
        XCTAssertEqual(ShrinkSheet.losses(StoredVideo(asset: asset, date: nil, place: nil)), [T("shrink.loss")])
        let edited = StoredVideo(asset: asset, date: nil, place: nil, isEdited: true, closedAlbums: ["Vom Mac", "Oma"])
        XCTAssertEqual(ShrinkSheet.losses(edited), [T("shrink.loss"), T("shrink.loss.albums", "Vom Mac, Oma"), T("shrink.loss.edited")])
        XCTAssertEqual(ShrinkSheet.losses(StoredVideo(asset: asset, date: nil, place: nil, seesAlbums: false)), [T("shrink.loss.limited")])
        for key in ["shrink.loss.limited", "shrink.loss.albums", "shrink.loss.edited", "shrink.both.title", "shrink.both.body", "shrink.both.keep",
                    "shrink.both.remove"] { XCTAssertNotEqual(T(key), key) }
    }

    private func makeStore(_ library: FakeLibrary, _ suite: String) throws -> LibraryStore {
        let defaults = try XCTUnwrap(UserDefaults(suiteName: suite))
        defaults.removePersistentDomain(forName: suite)
        let store = LibraryStore(demo: false, library: library, defaults: defaults, cancelReminder: {}, folder: ownFolder)
        var report = LibraryReport()
        report.videos = [item(900_000_000)]
        report.items = report.videos
        store.report = report
        return store
    }

    /// Gratis-Grenze erreicht: Das Grenz-Blatt kommt vor dem Verkleinern, und nichts bleibt zum späteren Löschen gemerkt.
    func testFreeLimitIsCheckedBeforeShrinking() async throws {
        let library = FakeLibrary(["v", "neu"])
        let store = try makeStore(library, "lichtung.tests.verkleinern.grenze")
        XCTAssertTrue(store.mayReplace(premium: false))
        XCTAssertFalse(store.limitReached)
        store.allowance.used = FreeAllowance.limit
        XCTAssertFalse(store.mayReplace(premium: false))
        XCTAssertTrue(store.limitReached)
        XCTAssertTrue(store.mayReplace(premium: true))
        store.limitReached = false
        // Endet das Abo währenddessen: kein Löschen, kein Vormerken, sondern „beide sind da“.
        let ok = await store.replace(item(900_000_000), with: "neu", premium: false)
        XCTAssertFalse(ok)
        XCTAssertNil(store.pending)
        XCTAssertFalse(store.limitReached)
        XCTAssertEqual(store.bothKept, BothKept(original: "v", copy: "neu"))
        XCTAssertTrue(library.deleteCalls.isEmpty)
    }

    /// „Nicht erlauben“: Die App sagt, dass beide da sind, und entfernt auf Wunsch nur die neue Fassung, ohne sie zu zählen.
    func testRefusingKeepsBothAndTheCopyCanGo() async throws {
        let library = FakeLibrary(["v", "neu"])
        let store = try makeStore(library, "lichtung.tests.verkleinern.beide")
        library.failure = NSError(domain: PHPhotosErrorDomain, code: PHPhotosError.Code.userCancelled.rawValue)
        let refused = await store.replace(item(900_000_000), with: "neu", premium: false)
        XCTAssertFalse(refused)
        let both = try XCTUnwrap(store.bothKept)
        XCTAssertFalse(store.deleteFailed)
        XCTAssertEqual(library.photos.count, 2)

        library.failure = nil
        let removed = await store.removeCopy(both)
        XCTAssertTrue(removed)
        XCTAssertNil(store.bothKept)
        XCTAssertEqual(Set(library.photos.keys), ["v"], "Das Original bleibt")
        XCTAssertEqual(store.freeLeft, FreeAllowance.limit)
        XCTAssertEqual(store.ledger.totalFreed, 0)
        XCTAssertEqual(store.report?.videos.map(\.id), ["v"])
    }

    /// Nie verschwindet die letzte Fassung: weder das Original ohne die neue noch die neue ohne das Original.
    func testTheLastVersionIsNeverDeleted() async throws {
        let onlyOriginal = FakeLibrary(["v"])
        let store = try makeStore(onlyOriginal, "lichtung.tests.verkleinern.letzte")
        let replaced = await store.replace(item(900_000_000), with: "neu", premium: false)
        XCTAssertFalse(replaced)
        XCTAssertTrue(onlyOriginal.deleteCalls.isEmpty, "Die neue Fassung ist weg, das Original bleibt")
        XCTAssertNil(store.bothKept)
        XCTAssertTrue(store.libraryChanged)
        let itself = await store.replace(item(900_000_000), with: "v", premium: false)
        XCTAssertFalse(itself)
        XCTAssertTrue(onlyOriginal.deleteCalls.isEmpty)

        let onlyCopy = FakeLibrary(["neu"])
        let other = try makeStore(onlyCopy, "lichtung.tests.verkleinern.letzte2")
        let removed = await other.removeCopy(BothKept(original: "v", copy: "neu"))
        XCTAssertFalse(removed)
        XCTAssertTrue(onlyCopy.deleteCalls.isEmpty)
        XCTAssertTrue(other.libraryChanged)

        let good = FakeLibrary(["v", "neu"])
        let third = try makeStore(good, "lichtung.tests.verkleinern.letzte3")
        let ok = await third.replace(item(900_000_000), with: "neu", premium: false)
        XCTAssertTrue(ok)
        XCTAssertEqual(Set(good.photos.keys), ["neu"])
        XCTAssertNil(third.bothKept)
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
