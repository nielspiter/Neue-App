import XCTest
import SwiftData
import PhotoCore
@testable import GainPlate

/// Paket P6: Fortschrittsfotos aus drei Winkeln (Nr. 31) und 24 Messstellen (Nr. 32), beides in der Sicherung.
final class P6BodyTests: XCTestCase {
    private var containers: [ModelContainer] = []
    private var suites: [String] = []
    private var folders: [URL] = []

    override func tearDown() {
        suites.forEach { UserDefaults.standard.removePersistentDomain(forName: $0) }
        folders.forEach { try? FileManager.default.removeItem(at: $0) }
        containers = []
        super.tearDown()
    }

    @MainActor
    private func context(_ name: String) throws -> ModelContext {
        let schema = Schema(GainPlateStore.modelTypes)
        let made = try ModelContainer(for: schema, configurations: [ModelConfiguration(name, isStoredInMemoryOnly: true)])
        containers.append(made)
        return made.mainContext
    }

    private func defaults() -> UserDefaults {
        let suite = "p6-test-\(UUID().uuidString)"
        suites.append(suite)
        return UserDefaults(suiteName: suite)!
    }

    private func photos() -> ProgressPhotoFiles {
        let url = FileManager.default.temporaryDirectory.appendingPathComponent("p6-photos-\(UUID().uuidString)")
        folders.append(url)
        return ProgressPhotoFiles(folder: url)
    }

    private struct Shot {
        let name: String
        let angle: ProgressPhotoAngle
        let day: Int
        var date: Date { Date(timeIntervalSince1970: 1_800_000_000 + Double(day) * 86_400) }
    }

    // MARK: Winkel: alte Daten

    func testAngleDecodingOfOldAndUnknownValues() throws {
        XCTAssertEqual(ProgressPhotoAngle(stored: nil), .front)
        XCTAssertEqual(ProgressPhotoAngle(stored: ""), .front)
        XCTAssertEqual(ProgressPhotoAngle(stored: "diagonal"), .front)
        XCTAssertEqual(ProgressPhotoAngle(stored: "side"), .side)
        XCTAssertEqual(ProgressPhotoAngle(stored: "back"), .back)
        XCTAssertEqual(ProgressPhotoAngle.allCases, [.front, .side, .back])

        // Ein Foto von vor P6 (ohne Winkel angelegt) gilt als vorne.
        let old = ProgressPhoto(date: .now, fileName: "alt.jpg")
        XCTAssertEqual(old.angle, "front")
        XCTAssertEqual(old.photoAngle, .front)
        old.photoAngle = .back
        XCTAssertEqual(old.angle, "back")

        // Eintrag einer Sicherung von vor P6: kein Feld „angle“.
        let json = Data(#"{"fileName":"alt.jpg","fileData":"/9g="}"#.utf8)
        let record = try JSONDecoder().decode(ProgressPhotoRecord.self, from: json)
        XCTAssertNil(record.angle)
        XCTAssertEqual(record.model().photoAngle, .front)
        XCTAssertEqual(record.model().fileName, "alt.jpg")

        let unknown = try JSONDecoder().decode(ProgressPhotoRecord.self, from: Data(#"{"fileName":"x.jpg","angle":"oben"}"#.utf8))
        XCTAssertEqual(unknown.model().photoAngle, .front)
        let side = try JSONDecoder().decode(ProgressPhotoRecord.self, from: Data(#"{"fileName":"x.jpg","angle":"side"}"#.utf8))
        XCTAssertEqual(side.model().photoAngle, .side)
    }

    @MainActor
    func testOldBackupWithoutAngleRestoresAsFront() throws {
        let json = Data(#"{"progressPhotos":[{"date":1800000000000,"fileName":"alt.jpg","fileData":"/9g="}]}"#.utf8)
        let file = try BackupCrypto.seal(json, password: "altes-passwort", rounds: 1_000)
        let payload = try BackupArchive.read(file, password: "altes-passwort")
        let target = try context("old")
        try BackupArchive.restore(payload, into: target, photos: photos(), defaults: defaults())
        let photo = try XCTUnwrap(target.fetch(FetchDescriptor<ProgressPhoto>()).first)
        XCTAssertEqual(photo.photoAngle, .front)
    }

    // MARK: Winkel: Galerie und Vergleich

    func testGalleryFiltersPerAngleAndComparesSameAngle() throws {
        let shots = [
            Shot(name: "f2", angle: .front, day: 20), Shot(name: "s1", angle: .side, day: 1),
            Shot(name: "f1", angle: .front, day: 0), Shot(name: "s2", angle: .side, day: 30),
            Shot(name: "f3", angle: .front, day: 40)
        ]
        let front = ProgressPhotoGallery.photos(shots, angle: .front, angleOf: { $0.angle }, date: { $0.date })
        XCTAssertEqual(front.map(\.name), ["f1", "f2", "f3"])
        let side = ProgressPhotoGallery.photos(shots, angle: .side, angleOf: { $0.angle }, date: { $0.date })
        XCTAssertEqual(side.map(\.name), ["s1", "s2"])
        XCTAssertTrue(ProgressPhotoGallery.photos(shots, angle: .back, angleOf: { $0.angle }, date: { $0.date }).isEmpty)

        let counts = ProgressPhotoGallery.counts(shots, angleOf: { $0.angle })
        XCTAssertEqual(counts[.front], 3)
        XCTAssertEqual(counts[.side], 2)
        XCTAssertEqual(counts[.back], 0)

        // Vergleich: erstes und neuestes Foto desselben Winkels, nie gemischt.
        let pair = try XCTUnwrap(ProgressPhotoGallery.comparePair(shots, angle: .side, angleOf: { $0.angle }, date: { $0.date }))
        XCTAssertEqual(pair.first.name, "s1")
        XCTAssertEqual(pair.last.name, "s2")
        let frontPair = try XCTUnwrap(ProgressPhotoGallery.comparePair(shots, angle: .front, angleOf: { $0.angle }, date: { $0.date }))
        XCTAssertEqual(frontPair.first.name, "f1")
        XCTAssertEqual(frontPair.last.name, "f3")
        XCTAssertNil(ProgressPhotoGallery.comparePair(shots, angle: .back, angleOf: { $0.angle }, date: { $0.date }))
        // Vorher-Nachher nimmt dieselbe gefilterte Liste.
        let ba = try XCTUnwrap(BeforeAfter.pair(side, date: { $0.date }))
        XCTAssertEqual(ba.before.angle, .side)
        XCTAssertEqual(ba.after.angle, .side)

        // Ohne eigene Wahl: vorne, wenn dort Fotos liegen, sonst der erste Winkel mit Fotos.
        XCTAssertEqual(ProgressPhotoGallery.defaultAngle(shots, angleOf: { $0.angle }), .front)
        XCTAssertEqual(ProgressPhotoGallery.defaultAngle(shots.filter { $0.angle == .side }, angleOf: { $0.angle }), .side)
        XCTAssertEqual(ProgressPhotoGallery.defaultAngle([Shot](), angleOf: { $0.angle }), .front)
    }

    // MARK: 24 Messstellen

    /// Schlüssel der Bezeichnung je Stelle (wie in `MeasureChange.Part.title`).
    private let siteKeys: [MeasureChange.Part: String] = [
        .neck: "bodyx.site.neck", .shoulders: "bodyx.site.shoulders", .chest: "measure.chest",
        .underChest: "p6.site.underChest", .arm: "measure.arm",
        .upperArmLeft: "p6.site.upperArmLeft", .upperArmLeftFlexed: "p6.site.upperArmLeftFlexed",
        .upperArmRight: "p6.site.upperArmRight", .upperArmRightFlexed: "p6.site.upperArmRightFlexed",
        .forearmLeft: "bodyx.site.forearmLeft", .forearmRight: "bodyx.site.forearmRight", .wrist: "bodyx.site.wrist",
        .upperAbdomen: "p6.site.upperAbdomen", .waist: "measure.waist", .abdomen: "bodyx.site.abdomen",
        .lowerAbdomen: "p6.site.lowerAbdomen", .hips: "bodyx.site.hips",
        .thigh: "measure.thigh", .thighLeft: "bodyx.site.thighLeft", .thighRight: "bodyx.site.thighRight",
        .calfLeft: "bodyx.site.calfLeft", .calfRight: "bodyx.site.calfRight",
        .ankleLeft: "p6.site.ankleLeft", .ankleRight: "p6.site.ankleRight"
    ]

    func testTwentyFourSitesWithUniqueIdsOrderAndGroups() {
        let parts = MeasureChange.Part.allCases
        XCTAssertEqual(parts.count, 24)
        XCTAssertEqual(Set(parts.map(\.id)).count, 24, "eindeutige Kennungen")
        XCTAssertEqual(Set(parts.map(\.rawValue)), Set(siteKeys.keys.map(\.rawValue)))
        // Bisherige Kennungen bleiben (gespeicherte Auswahl „verfolgte Maße“).
        for old in ["neck", "shoulders", "chest", "arm", "upperArmLeft", "upperArmRight", "forearmLeft", "forearmRight",
                    "wrist", "waist", "abdomen", "hips", "thigh", "thighLeft", "thighRight", "calfLeft", "calfRight"] {
            XCTAssertNotNil(MeasureChange.Part(rawValue: old), old)
        }
        // Gruppen von oben nach unten, jede Stelle in genau einer Gruppe, Reihenfolge wie `allCases`.
        XCTAssertEqual(MeasureGroup.allCases.flatMap(\.parts), parts)
        XCTAssertEqual(MeasureGroup.allCases.map { $0.parts.count }.reduce(0, +), 24)
        XCTAssertEqual(MeasureChange.Part.underChest.group, .upperBody)
        XCTAssertEqual(MeasureChange.Part.upperArmRightFlexed.group, .arms)
        XCTAssertEqual(MeasureChange.Part.lowerAbdomen.group, .middle)
        XCTAssertEqual(MeasureChange.Part.ankleLeft.group, .legs)
        let grouped = MeasureGroup.grouped([.ankleRight, .neck, .wrist])
        XCTAssertEqual(grouped.map { $0.group }, [.upperBody, .arms, .legs])
        XCTAssertEqual(BodyMath.decodeTracked("ankleLeft,upperArmLeftFlexed,neck"), [.neck, .upperArmLeftFlexed, .ankleLeft])
        // Texte im Code gefunden (kein roher Schlüssel) und je Stelle verschieden.
        for part in parts {
            XCTAssertFalse(part.title.isEmpty)
            XCTAssertNotEqual(part.title, siteKeys[part] ?? "", "Text fehlt: \(part)")
            XCTAssertFalse(part.howTo.hasPrefix("p6.") || part.howTo.hasPrefix("bodyx."), "Messtipp fehlt: \(part)")
        }
        XCTAssertEqual(Set(parts.map(\.title)).count, 24, "Bezeichnungen eindeutig")
        for group in MeasureGroup.allCases { XCTAssertFalse(group.title.hasPrefix("p6.")) }
    }

    func testSiteTextsExistInGermanAndEnglish() throws {
        let bundle = Bundle(for: PlanStore.self)
        let howKeys = ["p6.how.underChest", "p6.how.upperArmFlexed", "p6.how.upperAbdomen", "p6.how.lowerAbdomen", "p6.how.ankle"]
        let otherKeys = ["p6.group.upperBody", "p6.group.arms", "p6.group.middle", "p6.group.legs",
                         "p6.angle.front", "p6.angle.side", "p6.angle.back", "p6.photos.angle", "p6.photos.add",
                         "p6.photos.none", "p6.photos.hint", "p6.photos.a11y", "p6.photos.angle.count"]
        for lang in ["de", "en"] {
            let path = try XCTUnwrap(bundle.path(forResource: lang, ofType: "lproj"), lang)
            let table = try XCTUnwrap(Bundle(path: path), lang)
            func text(_ key: String) -> String? {
                let value = table.localizedString(forKey: key, value: "__fehlt__", table: nil)
                return value == "__fehlt__" || value.isEmpty ? nil : value
            }
            var titles = Set<String>()
            for part in MeasureChange.Part.allCases {
                let key = try XCTUnwrap(siteKeys[part], "\(part)")
                let value = try XCTUnwrap(text(key), "\(lang): \(key)")
                titles.insert(value)
            }
            XCTAssertEqual(titles.count, 24, "\(lang): Bezeichnungen eindeutig")
            for key in howKeys + otherKeys { XCTAssertNotNil(text(key), "\(lang): \(key)") }
        }
    }

    // MARK: Sicherung

    @MainActor
    func testBackupRoundTripKeepsAngleAndNewSites() throws {
        let source = try context("p6-source")
        let sourcePhotos = photos()
        let day = Date(timeIntervalSince1970: 1_800_000_000)

        let measure = BodyMeasure(date: day, arm: 33, chest: 98, waist: 80, thigh: 55)
        for (index, part) in MeasureChange.Part.allCases.enumerated() { measure.set(part, Double(20 + index)) }
        source.insert(measure)
        for (offset, angle) in [(0, ProgressPhotoAngle.front), (1, ProgressPhotoAngle.side), (2, ProgressPhotoAngle.back)] {
            guard let name = sourcePhotos.save(Data([0xFF, 0xD8, UInt8(offset)])) else { return XCTFail("Foto") }
            source.insert(ProgressPhoto(date: day.addingTimeInterval(Double(offset) * 86_400), fileName: name, angle: angle))
        }
        try source.save()

        let file = try BackupArchive.make(context: source, password: "p6-passwort-lang", rounds: 1_000,
                                          photos: sourcePhotos, defaults: defaults())
        let payload = try BackupArchive.read(file, password: "p6-passwort-lang")
        XCTAssertEqual(Set(payload.progressPhotos.compactMap(\.angle)), ["front", "side", "back"])

        let target = try context("p6-target")
        let targetPhotos = photos()
        try BackupArchive.restore(payload, into: target, photos: targetPhotos, defaults: defaults())

        let restoredPhotos = try target.fetch(FetchDescriptor<ProgressPhoto>(sortBy: [SortDescriptor(\.date)]))
        XCTAssertEqual(restoredPhotos.map(\.photoAngle), [.front, .side, .back])
        for (offset, photo) in restoredPhotos.enumerated() {
            XCTAssertEqual(targetPhotos.load(photo.fileName), Data([0xFF, 0xD8, UInt8(offset)]), "Bilddatei mitgenommen")
        }

        let restored = try XCTUnwrap(target.fetch(FetchDescriptor<BodyMeasure>()).first)
        for (index, part) in MeasureChange.Part.allCases.enumerated() {
            XCTAssertEqual(restored.value(part), Double(20 + index), "\(part)")
        }
        XCTAssertEqual(restored.allValues.count, 24)
    }

    // MARK: Export

    func testExportIncludesNewSites() {
        let values: [MeasureChange.Part: Double] = [.chest: 98, .upperArmLeftFlexed: 36, .ankleRight: 22]
        let parts = FullExport.measureParts([(date: Date(timeIntervalSince1970: 1_800_000_000), values: values)])
        XCTAssertEqual(parts, [.chest, .upperArmLeftFlexed, .ankleRight])
    }
}
