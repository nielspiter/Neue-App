import XCTest
import SwiftData
@testable import Formwerk

/// Sicherung als Datei und Wiedereinlesen, dazu der von Hand nachgestellte Ausschnitt.
@MainActor
final class BackupTests: XCTestCase {
    private var folders: [URL] = []

    override func tearDown() async throws {
        for folder in folders { try? FileManager.default.removeItem(at: folder) }
        folders = []
    }

    private func folder() throws -> URL {
        let url = FileManager.default.temporaryDirectory.appendingPathComponent("backup-" + UUID().uuidString, isDirectory: true)
        try FileManager.default.createDirectory(at: url, withIntermediateDirectories: true)
        folders.append(url)
        return url
    }

    private func container() throws -> ModelContainer {
        try ModelContainer(for: FormStore.schema, configurations: [ModelConfiguration(schema: FormStore.schema, isStoredInMemoryOnly: true)])
    }

    private func filled(_ context: ModelContext, photos: URL) throws -> CheckIn {
        let front = try PhotoVault.save(Data([1, 2, 3]), in: photos)
        let side = try PhotoVault.save(Data([4, 5]), in: photos)
        let checkIn = CheckIn(date: Date(timeIntervalSince1970: 1_700_000_000.25), photoFile: front, extraFiles: [side],
                              analysis: nil, weightKg: 80.5)
        checkIn.bfLow = 16
        checkIn.bfHigh = 20
        checkIn.nudge = PhotoNudge().zoomed(by: 0.03).moved(x: 0.01, y: 0)
        context.insert(checkIn)
        context.insert(BodyMeasure(date: Date(timeIntervalSince1970: 1_700_000_100), waistCm: 84))
        context.insert(Workout(date: Date(timeIntervalSince1970: 1_700_000_200), focus: ["chest"]))
        try context.save()
        return checkIn
    }

    func testRestoreOnAnEmptyDeviceBringsEverythingBack() throws {
        let source = try container(), photos = try folder()
        let original = try filled(source.mainContext, photos: photos)
        let url = try Backup.write(Backup.archive(in: source.mainContext, folder: photos), to: try folder())
        let archive = try Backup.read(Data(contentsOf: url))

        let target = try container(), restored = try folder()
        let result = try Backup.restore(archive, in: target.mainContext, plan: nil, folder: restored)
        XCTAssertEqual(result, RestoreResult(added: 1, alreadyThere: 0, tooEarly: 0))
        let checkIn = try XCTUnwrap(target.mainContext.fetch(FetchDescriptor<CheckIn>()).first)
        XCTAssertEqual(checkIn.id, original.id)
        XCTAssertEqual(checkIn.date, original.date)
        XCTAssertEqual(PhotoVault.load(checkIn.photoFile, in: restored), Data([1, 2, 3]))
        XCTAssertEqual(checkIn.extraFileNames.compactMap { PhotoVault.load($0, in: restored) }, [Data([4, 5])])
        XCTAssertEqual(checkIn.weightKg, 80.5)
        XCTAssertEqual(checkIn.bfHigh, 20)
        XCTAssertEqual(checkIn.nudge, original.nudge)
        XCTAssertEqual(try target.mainContext.fetch(FetchDescriptor<BodyMeasure>()).map(\.waistCm), [84])
        XCTAssertEqual(try target.mainContext.fetch(FetchDescriptor<Workout>()).map(\.focus), ["chest"])

        // Zweimal dieselbe Datei: nichts doppelt.
        let again = try Backup.restore(archive, in: target.mainContext, plan: nil, folder: restored)
        XCTAssertEqual(again, RestoreResult(added: 0, alreadyThere: 1, tooEarly: 0))
        XCTAssertEqual(try target.mainContext.fetch(FetchDescriptor<CheckIn>()).count, 1)
        XCTAssertEqual(try target.mainContext.fetch(FetchDescriptor<BodyMeasure>()).count, 1)
        XCTAssertEqual(try target.mainContext.fetch(FetchDescriptor<Workout>()).count, 1)
    }

    func testAMissingPhotoStopsTheBackup() throws {
        let source = try container(), photos = try folder()
        let checkIn = try filled(source.mainContext, photos: photos)
        PhotoVault.remove([checkIn.photoFile], in: photos)
        XCTAssertThrowsError(try Backup.archive(in: source.mainContext, folder: photos)) {
            XCTAssertEqual($0 as? BackupError, .photoMissing)
        }
    }

    func testForeignAndNewerFilesAreRefused() throws {
        XCTAssertThrowsError(try Backup.read(Data("{}".utf8))) { XCTAssertEqual($0 as? BackupError, .unreadable) }
        XCTAssertThrowsError(try Backup.read(Data("kein JSON".utf8))) { XCTAssertEqual($0 as? BackupError, .unreadable) }
        var newer = BackupArchive()
        newer.version = BackupArchive.version + 1
        let data = try JSONEncoder().encode(newer)
        XCTAssertThrowsError(try Backup.read(data)) { XCTAssertEqual($0 as? BackupError, .newer) }
    }

    func testNudgeStaysWithinItsLimitsAndReturnsToNeutral() {
        var nudge = PhotoNudge()
        for _ in 0..<100 { nudge = nudge.zoomed(by: 0.03).moved(x: -0.01, y: 0.01) }
        XCTAssertEqual(nudge.scale, PhotoNudge.scales.upperBound)
        XCTAssertEqual(nudge.dx, PhotoNudge.shifts.lowerBound)
        XCTAssertEqual(nudge.dy, PhotoNudge.shifts.upperBound)
        XCTAssertEqual(PhotoNudge().moved(x: 0.01, y: 0).moved(x: -0.01, y: 0), PhotoNudge())
        let frame = CGRect(x: 10, y: 0, width: 80, height: 200)
        XCTAssertEqual(PhotoNudge().apply(to: frame, in: CGSize(width: 100, height: 200)), frame)
        let checkIn = CheckIn(analysis: nil)
        checkIn.nudge = PhotoNudge()
        XCTAssertNil(checkIn.nudgeData)
    }

    /// Im ganzen Bild liegt alles vom Scheitel bis zur Sohle innerhalb der Fläche.
    func testWholeBodyFitsTheArea() {
        let size = CGSize(width: 390, height: 500)
        let place = AlignedPhoto.place(in: size, full: true)
        XCTAssertGreaterThanOrEqual(place.crownY, 0)
        XCTAssertLessThanOrEqual(place.crownY + place.height, size.height)
    }
}
