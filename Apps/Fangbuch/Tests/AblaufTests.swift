import XCTest
import SwiftData
import UIKit
import PhotoCore
@testable import Fangbuch

/// Lauf 2 (P9 bis P15, dazu P1, P2, P5, P8). Die Wege „messen“, „ohne Foto speichern“ und „löschen“ laufen hier über dieselben
/// Bausteine, die auch die Ansichten benutzen (`MeasureDraft`, `makeCatch`, `DeletionRequest`, `CatchStore`), bis zur Datei auf
/// der Platte und nach einem neuen Öffnen zurück.
@MainActor
final class AblaufTests: XCTestCase {
    /// Diese Tests prüfen das Verhalten ohne Beleg; die ausgelieferten Belege hält `LieferstandTests` fest.
    override func setUp() {
        super.setUp()
        useUnprovenTables()
    }
    private struct SaveError: Error {}

    private let calendar: Calendar = {
        var calendar = Calendar(identifier: .gregorian)
        calendar.timeZone = TimeZone(identifier: "Europe/Berlin")!
        return calendar
    }()

    private func day(_ d: Int, _ m: Int, _ y: Int = 2026) -> Date {
        calendar.date(from: DateComponents(year: y, month: m, day: d, hour: 12))!
    }

    private func demo() throws -> CatchAnalysis {
        let url = try XCTUnwrap(Bundle.main.url(forResource: "DemoCatch", withExtension: "json"))
        return try JSONDecoder().decode(CatchAnalysis.self, from: Data(contentsOf: url))
    }

    private func outcome(_ species: FishSpecies, _ region: FishingRegion, _ date: Date, _ length: LengthInfo,
                         water: String = "") -> RuleOutcome {
        RuleCheck.evaluate(species: species, region: region, date: date, length: length, water: water, calendar: calendar)
    }

    private func manual(_ species: FishSpecies, _ length: Double, region: FishingRegion = .by, water: String = "",
                        photo: Data? = nil, date: Date? = nil) -> Catch {
        ManualEntryView.makeCatch(species: species, region: region, lengthCm: length, bait: .worm, rig: "", water: water, note: "",
                                  released: true, photo: photo, date: date ?? day(15, 11))
    }

    private func fromPhoto(_ measure: MeasureDraft, analysis: CatchAnalysis, date: Date) -> Catch {
        CatchResultView.makeCatch(analysis: analysis, chosen: .pike, name: FishSpecies.pike.title, region: .by, measure: measure,
                                  bait: .softbait, rig: "", water: "Ammersee", note: "", released: true, photo: nil, date: date)
    }

    /// Eigener Ordner je Test: Fangbuch-Datei samt ausgelagerten Bildern.
    private func folder() throws -> URL {
        let url = FileManager.default.temporaryDirectory.appendingPathComponent("ablauf-" + UUID().uuidString)
        try FileManager.default.createDirectory(at: url, withIntermediateDirectories: true)
        addTeardownBlock { try? FileManager.default.removeItem(at: url) }
        return url
    }

    /// Bleiben bis zum Testende am Leben, damit gelesene Fänge gültig bleiben. Jedes `open` liest neu von der Platte.
    private var containers: [ModelContainer] = []

    private func open(_ folder: URL) throws -> ModelContainer {
        let container = try ModelContainer(for: Catch.self,
                                           configurations: ModelConfiguration(url: folder.appendingPathComponent("fangbuch.store")))
        containers.append(container)
        return container
    }

    private func stored(_ folder: URL) throws -> [Catch] {
        try open(folder).mainContext.fetch(FetchDescriptor<Catch>())
    }

    private func freshDefaults(_ name: String = #function) -> UserDefaults {
        let suite = "AblaufTests." + name
        let defaults = UserDefaults(suiteName: suite)!
        defaults.removePersistentDomain(forName: suite)
        return defaults
    }

    // MARK: P9 Eine Schätzung wird nie von selbst zur Messung

    /// Messfeld geöffnet, nichts getippt, gespeichert: Es bleibt die Schätzung.
    func testOpeningTheMeasureFieldIsNotAMeasurement() throws {
        useProvenTables()
        let analysis = try demo()
        var measure = MeasureDraft()
        XCTAssertEqual(measure.info(for: analysis), analysis.lengthInfo)
        measure.isOn = true
        XCTAssertEqual(measure.typed, 0, "Feld beginnt leer, nicht mit der Schätzung")
        XCTAssertFalse(measure.isMeasured)
        XCTAssertEqual(measure.info(for: analysis), analysis.lengthInfo)

        let place = try folder()
        do {
            let phone = try open(place)
            try CatchStore.add(fromPhoto(measure, analysis: analysis, date: day(15, 11)), to: phone.mainContext)
        }
        let item = try XCTUnwrap(try stored(place).first)
        XCTAssertFalse(item.measured)
        XCTAssertEqual(item.lengthCm, 64)
        XCTAssertFalse(item.countsAsRecord)
        XCTAssertNotEqual(item.verdict, .legal, "Schätzung gibt nie Grün")
        XCTAssertEqual(CatchInsights.records([item]).first?.longestCm, 0, "kein Rekord aus einer Schätzung")
    }

    /// Selbst getippte Zahl: gemessen, Grün und Rekord, auch nach dem Neustart.
    func testTypedLengthIsStoredAsMeasured() throws {
        useProvenTables()
        let analysis = try demo()
        var measure = MeasureDraft()
        measure.isOn = true
        measure.typed = try XCTUnwrap(LengthEntry.parse("63,5"))
        let place = try folder()
        do {
            let phone = try open(place)
            try CatchStore.add(fromPhoto(measure, analysis: analysis, date: day(15, 11)), to: phone.mainContext)
        }
        let item = try XCTUnwrap(try stored(place).first)
        XCTAssertTrue(item.measured)
        XCTAssertEqual(item.lengthCm, 63.5)
        XCTAssertTrue(item.countsAsRecord)
        XCTAssertEqual(item.verdict, .legal)
        // Feld wieder geschlossen: Die Zahl zählt nicht mehr.
        measure.isOn = false
        XCTAssertFalse(fromPhoto(measure, analysis: analysis, date: day(15, 11)).measured)
    }

    /// Ohne Größenbezug im Bild bleibt die Länge unbekannt, auch mit geöffnetem Feld.
    func testNoReferenceStaysUnknown() throws {
        var analysis = try demo()
        analysis.hasReference = false
        var measure = MeasureDraft()
        measure.isOn = true
        XCTAssertEqual(measure.info(for: analysis), .unknown)
        XCTAssertEqual(LengthLabel(measure.info(for: analysis)).origin, .none)
        let item = fromPhoto(measure, analysis: analysis, date: day(15, 11))
        XCTAssertEqual(item.lengthCm, 0)
        XCTAssertFalse(item.measured)
    }

    /// Nachträglich im Fang: Das leere Feld ändert nichts, erst eine bestätigte Zahl zählt, bis in die Datei.
    func testMeasuringLaterReachesTheFile() throws {
        let place = try folder()
        do {
            let phone = try open(place)
            let item = fromPhoto(MeasureDraft(), analysis: try demo(), date: day(15, 11))
            try CatchStore.add(item, to: phone.mainContext)
            item.confirmMeasured(0)
            XCTAssertFalse(item.measured)
            item.confirmMeasured(71)
            XCTAssertTrue(item.changeLength(to: 0), "leeres Feld beim Tippen")
            XCTAssertEqual(item.lengthCm, 71, "alter Messwert bleibt")
            try phone.mainContext.save()
        }
        let item = try XCTUnwrap(try stored(place).first)
        XCTAssertTrue(item.measured)
        XCTAssertEqual(item.lengthCm, 71)
        XCTAssertEqual(CatchInsights.records([item]).first?.longestCm, 71)
    }

    // MARK: P2 Fang ohne Foto

    func testManualCatchReachesTheFile() throws {
        useProvenTables()
        let picture = UIGraphicsImageRenderer(size: CGSize(width: 60, height: 40)).image { context in
            UIColor.green.setFill()
            context.fill(CGRect(x: 0, y: 0, width: 60, height: 40))
        }
        let photo = try XCTUnwrap(ManualEntryView.storedPhoto(from: try XCTUnwrap(picture.pngData())))
        XCTAssertNil(ManualEntryView.storedPhoto(from: Data("kein Bild".utf8)), "unlesbares Bild wird gemeldet, nicht verschluckt")
        let place = try folder()
        do {
            let phone = try open(place)
            // Das Bundesland der Eingabe zählt, nicht das aus dem Fragebogen.
            try CatchStore.add(manual(.zander, 45, region: .nw, water: "Möhnesee", photo: photo, date: day(1, 7, 2027)),
                               to: phone.mainContext)
            try CatchStore.add(manual(.pike, 0), to: phone.mainContext)
        }
        let read = try stored(place)
        XCTAssertEqual(read.count, 2)
        let zander = try XCTUnwrap(read.first { $0.fishSpecies == .zander })
        XCTAssertEqual(zander.region, .nw)
        XCTAssertEqual(zander.verdict, .legal)
        XCTAssertEqual(zander.water, "Möhnesee")
        XCTAssertEqual(zander.photo, photo)
        let pike = try XCTUnwrap(read.first { $0.fishSpecies == .pike })
        XCTAssertFalse(pike.measured)
        XCTAssertEqual(pike.lengthInfo, .unknown)
    }

    // MARK: Von Hand nach gescheiterter Bestimmung

    private func shot() -> UIImage {
        let format = UIGraphicsImageRendererFormat()
        format.scale = 1
        return UIGraphicsImageRenderer(size: CGSize(width: 60, height: 40), format: format).image { context in
            UIColor.green.setFill()
            context.fill(CGRect(x: 0, y: 0, width: 60, height: 40))
        }
    }

    /// Kein Netz: Foto, Zeit und eigene Worte kommen mit. Eine Art wird nie vorgeschlagen, ohne sie lässt sich nichts speichern.
    func testManualEntryStartsWithTheFailedPhoto() {
        let now = day(1, 7, 2027), earlier = day(28, 6, 2027)
        let camera = ManualStart(image: shot(), note: "am Steg", origin: .camera, now: now)
        XCTAssertNotNil(camera.photo)
        XCTAssertEqual(camera.date, now)
        XCTAssertTrue(camera.isHere)
        XCTAssertFalse(camera.asksWhen)
        XCTAssertNil(camera.stamp)
        XCTAssertEqual(camera.note, "am Steg")
        XCTAssertFalse(ManualEntryView.canSave(nil, photoLoading: false, asksWhen: camera.asksWhen), "keine Art, kein Eintrag")

        let library = ManualStart(image: shot(), note: "", origin: .library(PhotoStamp(date: earlier)), now: now)
        XCTAssertEqual(library.date, earlier, "Schonzeit nach dem Aufnahmetag, nicht nach heute")
        XCTAssertFalse(library.isHere)
        XCTAssertFalse(library.asksWhen)

        let unknown = ManualStart(image: shot(), note: "", origin: .library(.none), now: now)
        XCTAssertTrue(unknown.asksWhen)
        XCTAssertFalse(unknown.isHere)
        XCTAssertFalse(ManualEntryView.canSave(.pike, photoLoading: false, asksWhen: unknown.asksWhen), "erst die Fangzeit")
    }

    /// Was eingetragen ist, geht nicht durch einen Wisch nach unten verloren; eine leere Seite schließt weiter damit.
    func testManualEntryKnowsWhenInputWouldBeLost() {
        func has(_ species: FishSpecies? = nil, length: Double = 0, photo: Bool = false, date: Bool = false, texts: [String] = []) -> Bool {
            ManualEntryView.hasInput(species: species, lengthCm: length, hasPhoto: photo, dateTouched: date, texts: texts)
        }
        XCTAssertFalse(has())
        XCTAssertFalse(has(texts: ["", " \n"]))
        XCTAssertTrue(has(.pike))
        XCTAssertTrue(has(length: 46))
        XCTAssertTrue(has(photo: true))
        XCTAssertTrue(has(date: true))
        XCTAssertTrue(has(texts: ["", "am Steg"]))
    }

    /// Schonzeit und Schonmaß gelten für diesen Eintrag voll, und ohne bestimmte Art gibt es nie eine Entwarnung.
    func testManualEntryAfterFailureKeepsTheRules() throws {
        useProvenTables()
        let summer = ManualStart(image: shot(), note: "", origin: .camera, now: day(1, 7, 2027))
        let spring = ManualStart(image: shot(), note: "", origin: .library(PhotoStamp(date: day(1, 3, 2027))), now: day(1, 7, 2027))
        func verdict(_ species: FishSpecies, _ length: Double, _ start: ManualStart) -> Verdict {
            manual(species, length, photo: start.photo, date: start.date).verdict
        }
        XCTAssertEqual(verdict(.pike, 70, spring), .closedSeason)
        XCTAssertEqual(verdict(.pike, 40, summer), .undersized)
        XCTAssertEqual(verdict(.pike, 70, summer), .legal)
        XCTAssertNotEqual(verdict(.pike, 0, summer), .legal, "ohne Länge keine Entwarnung")
        XCTAssertEqual(verdict(.other, 70, summer), .notVerified)
        let other = RuleCheck.evaluate(species: .other, region: .by, date: summer.date, length: .measured(70))
        XCTAssertFalse(VerdictText.isClear(other, length: .measured(70)))
    }

    /// Foto am See ohne Netz, eingetragen erst abends zuhause: Zeit von der Aufnahme, Gewässer, Ort und Wetter bleiben offen.
    func testLateEntryKeepsTheTimeOfTheShot() {
        let shotAt = day(30, 4, 2027), home = shotAt.addingTimeInterval(20 * 3600)
        let clock = ShotClock(), capture = UUID()
        clock.analysisStarts(shotAt)
        XCTAssertEqual(clock.time(of: capture), .at(shotAt))
        // „Noch einmal versuchen“ mit demselben Foto ändert die Aufnahmezeit nicht.
        clock.analysisStarts(home)
        XCTAssertEqual(clock.time(of: capture), .at(shotAt))

        let late = ManualStart(image: shot(), note: "", origin: .camera, now: home, shot: clock.time(of: capture))
        XCTAssertEqual(late.date, shotAt, "Schonzeit vom Fangtag, auch wenn sie inzwischen vorbei ist")
        XCTAssertFalse(late.isHere, "kein Ort und kein Wetter von zuhause")
        XCTAssertFalse(late.asksWhen)
        XCTAssertEqual(CatchMoment.known(.camera, now: home, shot: .at(shotAt)), CatchMoment(date: shotAt, source: .earlier))

        let soon = ManualStart(image: shot(), note: "", origin: .camera, now: shotAt.addingTimeInterval(120), shot: .at(shotAt))
        XCTAssertEqual(soon.date, shotAt)
        XCTAssertTrue(soon.isHere)
        // Am See geöffnet, zuhause gesichert.
        let open = CatchMoment(date: shotAt, source: .camera)
        XCTAssertTrue(open.isHere(at: shotAt.addingTimeInterval(120)))
        XCTAssertFalse(open.isHere(at: home))
    }

    /// Während der Auswertung in den Hintergrund: Kurz danach zählt die erste Zeit, nach langer Pause fragt die App.
    func testUnknownShotTimeIsAsked() {
        let shotAt = day(1, 7, 2027)
        let short = ShotClock()
        short.analysisStarts(shotAt)
        short.leftApp()
        short.analysisStarts(shotAt.addingTimeInterval(60))
        XCTAssertEqual(short.time(of: UUID()), .at(shotAt))
        // Das nächste Foto hat wieder seine eigene Zeit.
        let next = shotAt.addingTimeInterval(3600)
        short.leftApp()
        short.analysisStarts(next)
        XCTAssertEqual(short.time(of: UUID()), .at(next))

        let long = ShotClock()
        long.analysisStarts(shotAt)
        long.leftApp()
        long.analysisStarts(next)
        let unsure = long.time(of: UUID())
        XCTAssertEqual(unsure, .unsure)
        XCTAssertNil(CatchMoment.known(.camera, now: next, shot: unsure))
        let start = ManualStart(image: shot(), note: "", origin: .camera, now: next, shot: unsure)
        XCTAssertTrue(start.asksWhen)
        XCTAssertFalse(start.isHere)
        XCTAssertFalse(ManualEntryView.canSave(.pike, photoLoading: false, asksWhen: start.asksWhen))
    }

    /// Der Tipp nennt den Knopf für das Maßband-Foto genau so, wie er in der Kamera heißt.
    func testTipNamesTheButtonForMorePhotos() throws {
        for language in ["de", "en", "fr", "es", "it", "pt", "nl", "pl"] {
            let path = try XCTUnwrap(Bundle.main.path(forResource: language, ofType: "lproj"))
            let tip = try XCTUnwrap(Bundle(path: path)).localizedString(forKey: "scan.tip.more", value: "", table: nil)
            CoreText.apply(language: language)
            XCTAssertTrue(tip.contains(CoreText.current("capture.moreShots")), "\(language): \(tip)")
        }
        CoreText.apply(language: nil)
        XCTAssertTrue(AppRecipe.scanConfig(profile: AnglerProfile(region: .by)).tips.contains(T("scan.tip.more")))
    }

    /// Jede Auswertung meldet ihren Beginn.
    func testScanReportsItsStart() {
        var starts = 0
        let config = AppRecipe.scanConfig(profile: AnglerProfile(region: .by), onStart: { starts += 1 })
        _ = config.context()
        XCTAssertEqual(starts, 1)
    }

    /// Kamera, Auslöser, Speichern: Nach dem ersten Foto beginnt die Auswertung, die Zusatzfotos bleiben möglich.
    func testFirstShotStartsTheAnalysis() {
        let config = AppRecipe.scanConfig(profile: AnglerProfile(region: .by))
        XCTAssertTrue(config.autoAnalyzeAfterFirstShot)
        XCTAssertEqual(config.extraShots.count, 2)
    }

    /// Speichern gescheitert: Fehler kommt an, im Fangbuch steht nichts Halbes.
    func testFailedSaveLeavesNothingBehind() throws {
        let place = try folder()
        do {
            let phone = try open(place)
            XCTAssertThrowsError(try CatchStore.add(manual(.pike, 60), to: phone.mainContext, commit: { _ in throw SaveError() }))
            XCTAssertEqual(try phone.mainContext.fetchCount(FetchDescriptor<Catch>()), 0)
            try phone.mainContext.save()
        }
        XCTAssertTrue(try stored(place).isEmpty)
    }

    // MARK: Löschen mit Rückfrage (P14)

    func testDeletingAsksFirstAndReachesTheFile() throws {
        let place = try folder()
        do {
            let phone = try open(place)
            let keep = manual(.pike, 60), remove = manual(.zander, 60)
            try CatchStore.add(keep, to: phone.mainContext)
            try CatchStore.add(remove, to: phone.mainContext)
            var request = DeletionRequest()
            request.ask(remove)
            XCTAssertTrue(request.isAsking)
            XCTAssertEqual(try phone.mainContext.fetchCount(FetchDescriptor<Catch>()), 2, "die Frage allein löscht nichts")
            request.cancel()
            XCTAssertFalse(request.isAsking)
            XCTAssertEqual(try phone.mainContext.fetchCount(FetchDescriptor<Catch>()), 2)
            request.ask(remove)
            let asked = try XCTUnwrap(request.item)
            try request.confirm(asked, in: phone.mainContext)
            XCTAssertFalse(request.isAsking)
        }
        XCTAssertEqual(try stored(place).map(\.fishSpecies), [.pike])
    }

    func testFailedDeleteKeepsTheCatch() throws {
        let place = try folder()
        do {
            let phone = try open(place)
            let item = manual(.pike, 60)
            try CatchStore.add(item, to: phone.mainContext)
            var request = DeletionRequest()
            request.ask(item)
            XCTAssertThrowsError(try request.confirm(item, in: phone.mainContext, commit: { _ in throw SaveError() }))
            XCTAssertEqual(try phone.mainContext.fetchCount(FetchDescriptor<Catch>()), 1)
        }
        XCTAssertEqual(try stored(place).count, 1)
    }

    /// Wetter kommt erst nach dem Löschen: Der Fang gilt als weg, es wird nichts mehr hineingeschrieben.
    func testDeletedCatchIsGoneForLateWeather() throws {
        let phone = try open(try folder())
        let item = manual(.pike, 60)
        let uid = item.uid
        XCTAssertFalse(uid.isEmpty)
        try CatchStore.add(item, to: phone.mainContext)
        XCTAssertTrue(CatchStore.exists(uid: uid, in: phone.mainContext))
        try CatchStore.delete([item], from: phone.mainContext)
        XCTAssertFalse(CatchStore.exists(uid: uid, in: phone.mainContext))
    }

    // MARK: P8 Alle Daten löschen

    private final class Cancelled: @unchecked Sendable { var ids: [String] = [] }

    func testDeleteEverythingRemovesCatchesPicturesAndReminders() throws {
        let place = try folder()
        let defaults = freshDefaults()
        for key in LocalData.keys { defaults.set("x", forKey: key) }
        defaults.set(["season.pike.0.start"], forKey: SeasonReminders.idsKey)
        let cancelled = Cancelled()
        let port = SeasonReminders.Port(permission: { true }, schedule: { _, _, _, _ in }, cancel: { cancelled.ids += $0 })
        // Groß genug, dass iOS das Bild neben die Datenbank auslagert.
        let photo = Data((0..<600_000).map { _ in UInt8.random(in: 0...255) })
        func pictures() -> [String] {
            let all = FileManager.default.enumerator(atPath: place.path)?.allObjects as? [String] ?? []
            return all.filter { file in
                file.contains("_EXTERNAL_DATA/") && (try? Data(contentsOf: place.appendingPathComponent(file)).count) ?? 0 >= photo.count
            }
        }
        let badges = BadgeStore(badges: AppRecipe.badges)
        do {
            let phone = try open(place)
            try CatchStore.add(manual(.pike, 60, photo: photo), to: phone.mainContext)
            try CatchStore.add(manual(.zander, 60), to: phone.mainContext)
            XCTAssertEqual(pictures().count, 1, "Vorlage: Das Bild liegt als eigene Datei da")

            // Zuerst mit Speicherfehler: Alles bleibt stehen.
            XCTAssertThrowsError(try CatchStore.deleteEverything(context: phone.mainContext, badges: badges, defaults: defaults,
                                                                 port: port, commit: { _ in throw SaveError() }))
            XCTAssertEqual(try phone.mainContext.fetchCount(FetchDescriptor<Catch>()), 2)
            XCTAssertNotNil(defaults.object(forKey: WaterView.waterKey))
            XCTAssertTrue(cancelled.ids.isEmpty)

            try CatchStore.deleteEverything(context: phone.mainContext, badges: badges, defaults: defaults, port: port)
        }
        XCTAssertTrue(try stored(place).isEmpty)
        XCTAssertTrue(pictures().isEmpty, "Bilddateien müssen mit weg sein")
        XCTAssertEqual(cancelled.ids, ["season.pike.0.start"])
        XCTAssertNil(defaults.object(forKey: SeasonReminders.idsKey))
        for key in LocalData.keys { XCTAssertNil(defaults.object(forKey: key), key) }
    }

    /// Sicherung lesbar, Speichern gescheitert: eigene Meldung, nichts Halbes im Fangbuch.
    func testRestoreTellsReadingAndSavingApart() throws {
        let phone = try open(try folder())
        let file = CatchBackup.make([manual(.pike, 60)], profile: AnglerProfile(region: .by), clubRules: [:])
        XCTAssertThrowsError(try CatchBackup.restore(file, into: phone.mainContext, commit: { _ in throw SaveError() }))
        XCTAssertEqual(try phone.mainContext.fetchCount(FetchDescriptor<Catch>()), 0)
        XCTAssertEqual(BackupView.message(reading: CatchBackup.BackupError.tooNew), T("backup.tooNew"))
        XCTAssertEqual(BackupView.message(reading: CatchBackup.BackupError.notOurs), T("backup.unreadable"))
        XCTAssertEqual(BackupView.message(reading: CocoaError(.fileReadNoPermission)), T("backup.unopened"))
        let broken = DecodingError.valueNotFound(String.self, DecodingError.Context(codingPath: [], debugDescription: "test"))
        XCTAssertEqual(BackupView.message(reading: broken), T("backup.unreadable"))
        XCTAssertNotEqual(T("backup.restore.failed"), T("backup.unreadable"))
    }

    // MARK: P10 Bodensee und Küste

    func testLakeConstanceAndCoastGetNoAnswer() {
        useProvenTables()
        for water in ["Bodensee", "Obersee (Bodensee)", "Überlinger See", "ueberlinger see", "Lake Constance", "Lago di Costanza"] {
            for region in [FishingRegion.bw, .by] {
                let result = outcome(.pike, region, day(1, 7), .measured(70), water: water)
                XCTAssertEqual(result.verdict, .notVerified, "\(water) \(region)")
                XCTAssertEqual(result.areaNote, "scope.lake.here")
                XCTAssertNil(result.rule, "keine Zahl aus der Landestabelle zeigen")
            }
        }
        XCTAssertEqual(outcome(.pike, .by, day(1, 7), .measured(70), water: "Ammersee").verdict, .legal)
        for water in ["Nordsee", "Küste vor Cuxhaven", "Wattenmeer", "Jadebusen"] {
            // Auch kein „geschont“ aus der Binnen-Tabelle.
            XCTAssertEqual(outcome(.pike, .ni, day(1, 3), .measured(70), water: water).verdict, .notVerified, water)
        }
        XCTAssertEqual(outcome(.pike, .ni, day(1, 3), .measured(70), water: "Dümmer").verdict, .closedSeason)
    }

    func testWhitefishAlwaysPointsToTheLakeRules() {
        for region in [FishingRegion.bw, .by] {
            let result = outcome(.whitefish, region, day(1, 7), .measured(40))
            XCTAssertEqual(result.verdict, .checkArea)
            XCTAssertEqual(result.areaNote, "scope.lake.whitefish")
        }
    }

    /// Der Hinweis auf den Geltungsbereich steht an jeder betroffenen Tabelle, in jeder Sprache übersetzt.
    func testScopeNotesExist() {
        XCTAssertEqual(RulesTables.bavaria.scopeNote, "scope.lake")
        XCTAssertEqual(RulesTables.badenWuerttemberg.scopeNote, "scope.lake")
        XCTAssertEqual(RulesTables.lowerSaxony.scopeNote, "scope.inland")
        for key in ["scope.lake", "scope.lake.here", "scope.lake.whitefish", "scope.inland", "scope.coast.here", "rules.before"] {
            XCTAssertNotEqual(T(key), key)
        }
    }

    /// Gewässer nachträglich eingetragen: Das gespeicherte Urteil folgt.
    func testStoredVerdictFollowsTheWater() {
        useProvenTables()
        let item = manual(.pike, 70, date: day(15, 11))
        XCTAssertEqual(item.verdict, .legal)
        item.water = "Bodensee"
        item.refreshVerdict()
        XCTAssertEqual(item.verdict, .notVerified)
    }

    // MARK: P11, P12 Termine und Fassungen

    /// Die Tabellen gelten bis 31.12.2027: kein Termin für 2028.
    func testNoReminderBeyondTheTable() {
        useProvenTables()
        let late = RuleCheck.upcomingSeasonEvents(targets: [.pike, .zander, .brown_trout], region: .by, after: day(1, 12, 2027),
                                                  calendar: calendar)
        XCTAssertTrue(late.isEmpty, "\(late)")
        let autumn = RuleCheck.upcomingSeasonEvents(targets: [.brown_trout], region: .by, after: day(1, 9, 2027), calendar: calendar)
        XCTAssertEqual(autumn.count, 1)
        XCTAssertEqual(autumn.first?.starts, true)
    }

    func testNoReminderFromUnprovenRules() async {
        useProvenTables()
        XCTAssertTrue(RuleCheck.upcomingSeasonEvents(targets: [.pike], region: .ni, after: day(1, 1, 2027), calendar: calendar).isEmpty)
        XCTAssertTrue(RuleCheck.upcomingSeasonEvents(targets: [.dace], region: .by, after: day(1, 1, 2027), calendar: calendar).isEmpty)
        let defaults = freshDefaults()
        defaults.set(true, forKey: SeasonReminders.enabledKey)
        let port = SeasonReminders.Port(permission: { true }, schedule: { _, _, _, _ in XCTFail("nichts planen") }, cancel: { _ in })
        let state = await SeasonReminders.reschedule(profile: AnglerProfile(region: .ni, targets: [.pike]), now: day(1, 1, 2027),
                                                     port: port, defaults: defaults)
        XCTAssertEqual(state, .nothing)
        XCTAssertFalse(defaults.bool(forKey: SeasonReminders.enabledKey))
    }

    /// Ein alter Fang wird nicht mit einer Fassung beurteilt, die damals nicht galt.
    func testOldCatchIsNotJudgedByANewerVersion() {
        useProvenTables()
        let old = outcome(.zander, .nw, day(15, 4, 2024), .measured(60))
        XCTAssertEqual(old.verdict, .notVerified)
        XCTAssertEqual(old.areaNote, "rules.before")
        XCTAssertEqual(outcome(.pike, .by, day(31, 5, 2025), .measured(70)).verdict, .notVerified)
        XCTAssertEqual(outcome(.pike, .by, day(1, 6, 2025), .measured(70)).verdict, .legal)
        XCTAssertEqual(outcome(.pike, .by, day(1, 7, 2028), .measured(70)).verdict, .notVerified)
    }

    /// 29. Februar gehört zu einer Schonzeit bis Ende Februar.
    func testLeapDayBelongsToTheSeason() {
        let trout = SeasonRule.range(MonthDay(1, 10), MonthDay(28, 2))
        XCTAssertTrue(trout.contains(MonthDay(28, 2)))
        XCTAssertTrue(trout.contains(MonthDay(29, 2)))
        XCTAssertFalse(trout.contains(MonthDay(1, 3)))
        XCTAssertEqual(outcome(.brown_trout, .bw, day(29, 2, 2024), .measured(40)).verdict, .closedSeason)
    }

    // MARK: P13 Eigene Regel

    /// Neue Vereinsregel: Alle gespeicherten Fänge der Art werden sofort neu eingeordnet, beim Löschen der Regel zurück.
    func testClubRuleUpdatesStoredCatches() throws {
        useProvenTables()
        let key = ClubRules.storageKey
        let before = UserDefaults.standard.string(forKey: key)
        defer { UserDefaults.standard.set(before, forKey: key) }
        UserDefaults.standard.removeObject(forKey: key)
        let place = try folder()
        do {
            let phone = try open(place)
            let item = manual(.pike, 55)
            try CatchStore.add(item, to: phone.mainContext)
            XCTAssertEqual(item.verdict, .legal)
            ClubRules.set(ClubRule(minSizeCm: 60), for: .pike, context: phone.mainContext)
            XCTAssertEqual(item.verdict, .undersized)
        }
        let phone = try open(place)
        let item = try XCTUnwrap(try phone.mainContext.fetch(FetchDescriptor<Catch>()).first)
        XCTAssertEqual(item.verdict, .undersized, "auch in der Datei")
        ClubRules.set(nil, for: .pike, context: phone.mainContext)
        XCTAssertEqual(item.verdict, .legal)
    }

    // MARK: P1, P15 Belegte und unbelegte Einträge

    /// Kein Eintrag ohne Beleg wird je grün, in keinem Land, an keinem Tag im Jahr, bei keiner Länge.
    func testNoGreenWithoutProof() {
        assertNoGreenWithoutProof()
        // Auch neben belegten Einträgen derselben Tabelle.
        useProvenTables()
        assertNoGreenWithoutProof()
    }

    private func assertNoGreenWithoutProof() {
        for region in FishingRegion.allCases {
            guard let table = RulesTables.table(for: region, now: day(1, 1, 2027)) else { continue }
            for species in table.rules.keys where table.proof(for: species) == nil {
                for month in 1...12 {
                    for length in [LengthInfo.unknown, .estimated(low: 60, mid: 65, high: 70), .measured(30), .measured(55), .measured(120)] {
                        let result = outcome(species, region, day(10, month, 2027), length)
                        XCTAssertFalse(result.verdict.isGreen, "\(region) \(species) \(month)")
                        XCTAssertNotEqual(result.verdict, .measure, "Messen führt hier nie zu Grün")
                        XCTAssertTrue(result.unproven)
                    }
                }
            }
        }
    }

    func testProofsAreCompleteAndDated() throws {
        XCTAssertEqual(FishingRegion.by.coverage, .unproven, "ohne Beleg")
        useProvenTables()
        for table in [RulesTables.bavaria, RulesTables.badenWuerttemberg, RulesTables.hesse, RulesTables.lowerSaxony,
                      RulesTables.northRhineWestphalia] + Array(ProvenTables.all.values) {
            XCTAssertNotNil(RegionTable.date(table.validFrom, endOfDay: false), table.source)
            for (species, proof) in table.proofs {
                XCTAssertNotNil(table.rules[species], "Beleg ohne Eintrag: \(species)")
                XCTAssertNotNil(RegionTable.date(proof.checked, endOfDay: false))
                XCTAssertFalse(proof.place.isEmpty)
            }
        }
        XCTAssertEqual(FishingRegion.by.coverage, .partial)
        XCTAssertEqual(FishingRegion.nw.coverage, .full)
        XCTAssertEqual(FishingRegion.nw.symbol, "checkmark.seal.fill")
        XCTAssertEqual(FishingRegion.bw.coverage, .unproven)
        XCTAssertEqual(FishingRegion.sh.coverage, .none)
        XCTAssertNotEqual(FishingRegion.by.symbol, "checkmark.seal.fill", "kein Siegel für teilweise belegte Regeln")
    }

    /// Prüftag nur für belegte Arten, unbelegte stehen mit Namen da.
    func testDateOnlyForProvenSpecies() {
        let by = ProvenTables.bavaria
        XCTAssertEqual(SeasonToday.proofLines([.pike], table: by), [T("season.today.proven", ProvenTables.checked)])
        XCTAssertEqual(SeasonToday.footer([.pike], table: by), T("season.today.proven", ProvenTables.checked))
        XCTAssertEqual(by.coverageText, T("rules.coverage", by.source, by.version, 8, 11))
        XCTAssertEqual(SeasonToday.proofLines([.dace], table: by), [T("season.today.unproven", FishSpecies.dace.title)])
        XCTAssertEqual(SeasonToday.proofLines([.pike, .dace], table: by).count, 2)
        XCTAssertEqual(SeasonToday.proofLines([.other], table: by), [])
    }

    /// „Heute“ sagt nie, dass keine Schonzeit gilt: Es nennt die laufende oder die nächste laut Tabelle.
    func testTodayNeverClearsUnprovenTargets() {
        useProvenTables()
        let now = day(1, 8, 2027)
        let next = SeasonToday.line(targets: [.pike], region: .by, now: now)
        XCTAssertTrue(next.contains(FishSpecies.pike.title), next)
        let running = SeasonToday.line(targets: [.pike], region: .by, now: day(1, 3, 2027))
        XCTAssertEqual(running.components(separatedBy: "\n").first, T("season.row.closed", FishSpecies.pike.title))
        XCTAssertEqual(SeasonToday.line(targets: [.pike], region: .other, now: now), T("region.notVerified"))
    }

    // MARK: P6 Vorlesen

    func testVoiceOverNamesNoBestTimeBelowFiveCatches() {
        var counts = Array(repeating: 0, count: 24)
        counts[19] = 4
        XCTAssertEqual(BiteClock.accessibilityText(counts), T("bite.tooFew", 4, CatchInsights.minimumForBest))
        counts[20] = 1
        XCTAssertNotEqual(BiteClock.accessibilityText(counts), T("bite.tooFew", 5, CatchInsights.minimumForBest))
    }
}
