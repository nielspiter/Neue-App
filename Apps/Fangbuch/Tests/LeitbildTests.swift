import XCTest
import CoreLocation
import ImageIO
import SwiftData
import PhotoCore
@testable import Fangbuch

/// Wirkung der Aufgaben P1–P8 und D1–D5 (Bericht 22.12.2026): nie zu günstig, nichts erfunden, Sicherung wirklich lesbar.
final class LeitbildTests: XCTestCase {
    /// Diese Tests prüfen das Verhalten ohne Beleg; die ausgelieferten Belege hält `LieferstandTests` fest.
    override func setUp() {
        super.setUp()
        useUnprovenTables()
    }
    private let calendar: Calendar = {
        var calendar = Calendar(identifier: .gregorian)
        calendar.timeZone = TimeZone(identifier: "Europe/Berlin")!
        return calendar
    }()

    private func day(_ d: Int, _ m: Int, _ y: Int = 2026) -> Date {
        calendar.date(from: DateComponents(year: y, month: m, day: d, hour: 12))!
    }

    private func outcome(_ species: FishSpecies, _ region: FishingRegion, _ date: Date, _ length: LengthInfo) -> RuleOutcome {
        RuleCheck.evaluate(species: species, region: region, date: date, length: length, calendar: calendar)
    }

    private func entry(_ species: FishSpecies, _ length: Double, water: String = "", note: String = "", photo: Data? = nil,
                       date: Date = Date(timeIntervalSince1970: 1_780_000_000)) -> Catch {
        ManualEntryView.makeCatch(species: species, region: .by, lengthCm: length, bait: .worm, rig: "", water: water, note: note,
                                  released: true, photo: photo, date: date)
    }

    private func freshDefaults(_ name: String = #function) -> UserDefaults {
        let suite = "LeitbildTests." + name
        let defaults = UserDefaults(suiteName: suite)!
        defaults.removePersistentDomain(forName: suite)
        return defaults
    }

    // MARK: P1 Regeln

    /// Grün gibt es in keinem Land für eine Art, die nicht ausdrücklich in der Tabelle steht.
    func testUnlistedSpeciesIsNeverGreen() throws {
        for region in FishingRegion.allCases {
            let table = RulesTables.table(for: region, now: day(1, 7))
            for species in FishSpecies.allCases where table?.rules[species] == nil {
                for length in [LengthInfo.unknown, .measured(20), .measured(300)] {
                    XCTAssertEqual(outcome(species, region, day(1, 7), length).verdict, .notVerified, "\(region) \(species)")
                }
            }
        }
    }

    /// Unter dem kleinsten Schonmaß, das irgendwo in der Region gilt, heißt es „zurück“, dazwischen „Gewässer prüfen“.
    func testBelowEveryMinimumIsUndersized() {
        XCTAssertEqual(outcome(.zander, .bw, day(1, 7), .measured(40)).verdict, .undersized)
        XCTAssertEqual(outcome(.zander, .bw, day(1, 7), .measured(47)).verdict, .checkArea)
        XCTAssertEqual(outcome(.brown_trout, .bw, day(1, 7), .measured(18)).verdict, .undersized)
        XCTAssertEqual(outcome(.brown_trout, .bw, day(1, 7), .measured(30)).verdict, .checkArea)
        XCTAssertEqual(outcome(.eel, .ni, day(1, 7), .measured(25)).verdict, .undersized)
    }

    /// Hessen nennt den Karpfen nur als Wildform: außerhalb des Fensters und in der Schonzeit „prüfen“, mit Hinweis.
    func testHesseCarpIsWildFormOnly() {
        for result in [outcome(.carp, .he, day(1, 4), .measured(50)), outcome(.carp, .he, day(1, 7), .measured(30)),
                       outcome(.carp, .he, day(1, 7), .measured(80))] {
            XCTAssertEqual(result.verdict, .checkArea)
            XCTAssertEqual(result.areaNote, "area.he.carp")
        }
        XCTAssertNotEqual(T("area.he.carp"), "area.he.carp")
    }

    /// „Heute“ verschweigt weder Gewässer-Schonzeiten noch ungeprüfte Zielfische.
    func testTodayNamesAreaSeasonsAndUnknownTargets() {
        let lines = SeasonToday.hints(targets: [.eel, .pike], region: .by, now: day(30, 11), calendar: calendar)
        XCTAssertEqual(lines, [T("season.today.area", FishSpecies.eel.title)])
        let unknown = SeasonToday.hints(targets: [.perch, .pike], region: .nw, now: day(1, 7), calendar: calendar)
        XCTAssertEqual(unknown, [T("season.today.unknown", FishSpecies.perch.title)])
        // Rapfen in Niedersachsen: ganzjährig geschont, muss als geschont dastehen.
        XCTAssertEqual(SeasonToday.closed(targets: [.asp], region: .ni, now: day(1, 7), calendar: calendar), [.asp])
        XCTAssertFalse(SeasonBandMath.areaSegments([.range(MonthDay(1, 10), MonthDay(31, 12), area: "area.by.erw")]).isEmpty)
    }

    /// Datum in Regeln in der gewählten App-Sprache.
    func testRuleDatesFollowAppLanguage() {
        let defaults = UserDefaults.standard
        let before = defaults.string(forKey: FangLanguage.key)
        defer { defaults.set(before, forKey: FangLanguage.key) }
        defaults.set("de", forKey: FangLanguage.key)
        XCTAssertTrue(MonthDay(15, 2).text.contains("Februar"), MonthDay(15, 2).text)
        defaults.set("fr", forKey: FangLanguage.key)
        XCTAssertTrue(MonthDay(15, 2).text.contains("février"), MonthDay(15, 2).text)
    }

    /// Alte Einträge mit falschem Grün werden beim Start berichtigt.
    @MainActor
    func testStoredGreenIsCorrectedAtStart() throws {
        let container = try ModelContainer(for: Catch.self, configurations: ModelConfiguration(isStoredInMemoryOnly: true))
        let item = ManualEntryView.makeCatch(species: .perch, region: .nw, lengthCm: 30, bait: .worm, rig: "", water: "", note: "",
                                             released: false, photo: nil, date: day(1, 7))
        item.verdictRaw = Verdict.legal.rawValue
        container.mainContext.insert(item)
        try container.mainContext.save()
        Achievements.refreshVerdicts(context: container.mainContext)
        XCTAssertEqual(item.verdict, .notVerified)
    }

    // MARK: P2 Fang ohne Foto

    /// Ohne eingetragene Länge ist sie unbekannt: kein Messwert, kein Rekord, kein Urteil „maßig“.
    func testManualEntryNeverInventsALength() {
        useProvenTables()
        let item = entry(.pike, 0, date: day(15, 11))
        XCTAssertFalse(item.measured)
        XCTAssertFalse(item.countsAsRecord)
        XCTAssertEqual(item.lengthInfo, .unknown)
        XCTAssertEqual(item.displayLength, T("length.unknown"))
        XCTAssertEqual(item.verdict, .measure)
        XCTAssertEqual(entry(.pike, 64, date: day(15, 11)).verdict, .legal)
    }

    @MainActor
    func testLengthInput() {
        XCTAssertEqual(LengthEntry.parse("63,5"), 63.5)
        XCTAssertEqual(LengthEntry.parse(" 63.5 "), 63.5)
        XCTAssertNil(LengthEntry.parse(""))
        XCTAssertNil(LengthEntry.parse("0"))
        XCTAssertNil(LengthEntry.parse("abc"))
        XCTAssertEqual(LengthEntry.parse("999"), 250)
    }

    /// Am Wasser ohne Netz: Der Ort bleibt am Fang, auch wenn kein Wetter kommt. Die Notiz ist auffindbar.
    func testPlaceSurvivesWithoutWeather() {
        let item = entry(.perch, 25, water: "Isar", note: "Schilfkante")
        item.store(place: CLLocationCoordinate2D(latitude: 48.14, longitude: 11.58))
        XCTAssertFalse(item.hasWeather)
        XCTAssertNotNil(WaterGuide.center([item]))
        XCTAssertEqual(CatchInsights.search([item], for: "schilf").count, 1)
    }

    // MARK: P3 Sichern

    /// Sicherung schreiben, in ein leeres Fangbuch auf der Festplatte einlesen, App „neu starten“, wieder lesen.
    @MainActor
    func testBackupSurvivesNewPhoneAndRestart() throws {
        let photo = Data([1, 2, 3, 4])
        let source = try ModelContainer(for: Catch.self, configurations: ModelConfiguration(isStoredInMemoryOnly: true))
        let pike = entry(.pike, 64, water: "Ammersee", note: "Kante; tief", photo: photo)
        pike.store(place: CLLocationCoordinate2D(latitude: 48, longitude: 11))
        let perch = entry(.perch, 0, water: "Isar")
        source.mainContext.insert(pike)
        source.mainContext.insert(perch)
        let data = try CatchBackup.encode(CatchBackup.make([pike, perch], profile: AnglerProfile(region: .by, targets: [.pike]),
                                                           clubRules: ["pike": ClubRule(minSizeCm: 60)]))

        let file = FileManager.default.temporaryDirectory.appendingPathComponent("backup-\(UUID().uuidString).store")
        defer {
            for ending in ["", "-shm", "-wal"] { try? FileManager.default.removeItem(atPath: file.path + ending) }
        }
        let decoded = try CatchBackup.decode(data)
        XCTAssertEqual(decoded.region, "by")
        XCTAssertEqual(decoded.targets, ["pike"])
        XCTAssertEqual(decoded.clubRules["pike"]?.minSizeCm, 60)
        do {
            let phone = try ModelContainer(for: Catch.self, configurations: ModelConfiguration(url: file))
            XCTAssertEqual(try CatchBackup.restore(decoded, into: phone.mainContext), .init(added: 2, skipped: 0))
            // Zweimal einlesen legt nichts doppelt an.
            XCTAssertEqual(try CatchBackup.restore(decoded, into: phone.mainContext), .init(added: 0, skipped: 2))
        }
        let restarted = try ModelContainer(for: Catch.self, configurations: ModelConfiguration(url: file))
        let read = try restarted.mainContext.fetch(FetchDescriptor<Catch>())
        XCTAssertEqual(read.count, 2)
        let again = try XCTUnwrap(read.first { $0.fishSpecies == .pike })
        XCTAssertEqual(again.uid, pike.uid)
        XCTAssertEqual(again.lengthCm, 64)
        XCTAssertTrue(again.measured)
        XCTAssertEqual(again.water, "Ammersee")
        XCTAssertEqual(again.note, "Kante; tief")
        XCTAssertEqual(again.photo, photo)
        XCTAssertEqual(again.latitude, 48)
        XCTAssertEqual(again.date, pike.date)
        XCTAssertEqual(read.first { $0.fishSpecies == .perch }?.lengthInfo, .unknown)
    }

    func testForeignFileIsRefused() throws {
        XCTAssertThrowsError(try CatchBackup.decode(Data("{\"a\":1}".utf8)))
        XCTAssertThrowsError(try CatchBackup.decode(Data("kein JSON".utf8)))
        var file = CatchBackup.make([], profile: AnglerProfile(region: .by), clubRules: [:])
        file.version = 99
        XCTAssertThrowsError(try CatchBackup.decode(CatchBackup.encode(file))) { error in
            XCTAssertEqual(error as? CatchBackup.BackupError, .tooNew)
        }
    }

    /// Tabelle: eine Zeile je Fang, Sonderzeichen sicher, keine Koordinaten.
    func testTableExport() {
        let item = entry(.pike, 64, water: "See; Nord", note: "sagte \"groß\"")
        item.store(place: CLLocationCoordinate2D(latitude: 48.14, longitude: 11.58))
        let text = CatchBackup.table([item, entry(.perch, 0)], calendar: calendar)
        XCTAssertEqual(text.components(separatedBy: "\r\n").filter { !$0.isEmpty }.count, 3)
        XCTAssertTrue(text.contains("\"See; Nord\""), text)
        XCTAssertTrue(text.contains("\"sagte \"\"groß\"\"\""), text)
        XCTAssertFalse(text.contains("48"), "Koordinaten gehören nicht in die Tabelle")
        XCTAssertEqual(Array(CatchBackup.tableData([item]).prefix(3)), [0xEF, 0xBB, 0xBF])
    }

    /// Eigener Text, der wie eine Formel beginnt, bleibt in Excel Text.
    func testTableKeepsNotesAsText() {
        let text = CatchBackup.table([entry(.pike, 64, water: "=1+1", note: "-2 m tief")], calendar: calendar)
        XCTAssertTrue(text.contains(";'=1+1;"), text)
        XCTAssertTrue(text.contains(";'-2 m tief;"), text)
    }

    func testYearsForTheCatchList() {
        let items = [entry(.pike, 60, date: day(1, 6, 2025)), entry(.pike, 60, date: day(1, 6, 2026)), entry(.pike, 60, date: day(2, 6, 2025))]
        XCTAssertEqual(CatchInsights.years(items, calendar: calendar), [2026, 2025])
        XCTAssertTrue(CatchInsights.seasonList(items, year: 2025, calendar: calendar).contains("2025"))
    }

    // MARK: P4 Teilen

    func testSharingNamesNoWaterByDefault() {
        let item = entry(.pike, 64, water: "Geheimweiher")
        item.store(place: CLLocationCoordinate2D(latitude: 48.14, longitude: 11.58))
        XCTAssertFalse(item.shareText.contains("Geheimweiher"))
        XCTAssertTrue(item.sharingText(withWater: true).contains("Geheimweiher"))
        XCTAssertFalse(item.sharingText(withWater: true).contains("48"))
    }

    /// Das gespeicherte und geteilte Bild trägt keine Standortdaten der Kamera mehr.
    func testStoredPhotoHasNoLocation() throws {
        let image = UIGraphicsImageRenderer(size: CGSize(width: 40, height: 30)).image { context in
            UIColor.blue.setFill()
            context.fill(CGRect(x: 0, y: 0, width: 40, height: 30))
        }
        let raw = NSMutableData()
        let target = try XCTUnwrap(CGImageDestinationCreateWithData(raw, "public.jpeg" as CFString, 1, nil))
        let gps: [CFString: Any] = [kCGImagePropertyGPSLatitude: 48.1, kCGImagePropertyGPSLatitudeRef: "N",
                                    kCGImagePropertyGPSLongitude: 11.5, kCGImagePropertyGPSLongitudeRef: "E"]
        CGImageDestinationAddImage(target, try XCTUnwrap(image.cgImage), [kCGImagePropertyGPSDictionary: gps] as CFDictionary)
        XCTAssertTrue(CGImageDestinationFinalize(target))
        func hasPlace(_ data: Data) -> Bool {
            guard let source = CGImageSourceCreateWithData(data as CFData, nil),
                  let info = CGImageSourceCopyPropertiesAtIndex(source, 0, nil) as? [CFString: Any] else { return false }
            return info[kCGImagePropertyGPSDictionary] != nil
        }
        XCTAssertTrue(hasPlace(raw as Data), "Vorlage muss einen Ort haben, sonst prüft der Test nichts")
        let stored = try XCTUnwrap(ImagePrep.thumbnailJPEG(try XCTUnwrap(UIImage(data: raw as Data))))
        XCTAssertFalse(hasPlace(stored))
    }

    // MARK: P5 Erinnerungen

    private final class Box: @unchecked Sendable {
        var ids: [String] = []
        var dates: [Date] = []
        var cancelled: [String] = []
    }

    private func port(_ box: Box, allowed: Bool) -> SeasonReminders.Port {
        SeasonReminders.Port(permission: { allowed },
                             schedule: { id, date, _, _ in box.ids.append(id); box.dates.append(date) },
                             cancel: { box.cancelled += $0 })
    }

    func testRemindersArePlannedAndCounted() async {
        useProvenTables()
        let defaults = freshDefaults()
        defaults.set(true, forKey: SeasonReminders.enabledKey)
        let box = Box()
        let now = day(1, 1, 2027)
        let state = await SeasonReminders.reschedule(profile: AnglerProfile(region: .by, targets: [.pike, .zander]), now: now,
                                                     port: port(box, allowed: true), defaults: defaults)
        XCTAssertEqual(box.ids.count, 4, "Beginn und Ende für zwei Arten")
        XCTAssertTrue(box.dates.allSatisfy { $0 > now })
        guard case .planned(let count, let next) = state else { return XCTFail("geplant erwartet") }
        XCTAssertEqual(count, 4)
        XCTAssertEqual(next, box.dates.min())
        XCTAssertTrue(defaults.bool(forKey: SeasonReminders.enabledKey))
        // Ausschalten nimmt genau diese Termine zurück.
        SeasonReminders.cancelAll(port: port(box, allowed: true), defaults: defaults)
        XCTAssertEqual(Set(box.cancelled), Set(box.ids))
    }

    func testReminderSwitchGoesBackWhenNothingIsPlanned() async {
        useProvenTables()
        let defaults = freshDefaults()
        let box = Box()
        defaults.set(true, forKey: SeasonReminders.enabledKey)
        let denied = await SeasonReminders.reschedule(profile: AnglerProfile(region: .by, targets: [.pike]),
                                                      port: port(box, allowed: false), defaults: defaults)
        XCTAssertEqual(denied, .denied)
        XCTAssertFalse(defaults.bool(forKey: SeasonReminders.enabledKey))
        defaults.set(true, forKey: SeasonReminders.enabledKey)
        let nothing = await SeasonReminders.reschedule(profile: AnglerProfile(region: .sh, targets: [.pike]),
                                                       port: port(box, allowed: true), defaults: defaults)
        XCTAssertEqual(nothing, .nothing)
        XCTAssertFalse(defaults.bool(forKey: SeasonReminders.enabledKey))
        XCTAssertTrue(box.ids.isEmpty)
    }

    // MARK: P6 Beißzeit

    func testBestTimeOnlyFromFiveCatches() {
        let items = (0..<5).map { entry(.pike, 60, date: day(1, 6).addingTimeInterval(Double($0) * 60)) }
        XCTAssertNil(CatchInsights.ownBestWindows(Array(items.prefix(4)), calendar: calendar))
        XCTAssertEqual(CatchInsights.ownBestWindows(items, calendar: calendar)?.first?.count, 5)
    }

    // MARK: P8 Versprechen, Löschen, Sprache

    /// „Art nicht bestätigt“ zählt nirgends als Art.
    func testUnconfirmedIsNotASpecies() {
        let sure = entry(.pike, 60)
        let unsure = entry(.perch, 30)
        unsure.confidence = "medium"
        XCTAssertEqual(CatchInsights.speciesCount([sure, unsure]), 1)
        XCTAssertEqual(SeasonGoals.goals([sure, unsure]).first { $0.id == "species" }?.value, 1)
    }

    func testDeleteAllClearsEverythingItNames() {
        let defaults = freshDefaults()
        for key in LocalData.keys { defaults.set("x", forKey: key) }
        LocalData.clear(defaults)
        for key in LocalData.keys { XCTAssertNil(defaults.object(forKey: key), key) }
        XCTAssertTrue(LocalData.keys.contains(ClubRules.storageKey))
        XCTAssertEqual(AppRecipe.config.texts["settings.delete.message"]?.isEmpty, false)
    }

    /// Die gewählte Sprache gilt ab dem nächsten Start auch für die Kern-Seiten; „Wie das iPhone“ nimmt sie zurück.
    func testLanguageChoiceReachesCorePages() {
        let defaults = freshDefaults()
        defaults.set("pl", forKey: FangLanguage.key)
        FangLanguage.syncSystem(defaults)
        XCTAssertEqual(defaults.stringArray(forKey: "AppleLanguages"), ["pl"])
        defaults.set("", forKey: FangLanguage.key)
        FangLanguage.syncSystem(defaults)
        XCTAssertFalse(defaults.bool(forKey: FangLanguage.systemKey))
        XCTAssertNotEqual(defaults.stringArray(forKey: "AppleLanguages"), ["pl"])
    }

    func testSamplePricesMatchDecision() {
        XCTAssertEqual(AppRecipe.config.subscriptions.sampleYearlyPrice, 24.99)
        XCTAssertEqual(AppRecipe.config.subscriptions.sampleMonthlyPrice, 4.99)
    }

    // MARK: D2, D3, D5

    /// Lineal: immer Luft hinter Fisch, Spanne und Schonmaß; das Schonmaß wird im richtigen Moment überfahren.
    func testMeasureTape() {
        XCTAssertEqual(TapeMath.top(length: 36), 40)
        XCTAssertEqual(TapeMath.top(length: 52, range: 49...55, minSize: 26), 60)
        XCTAssertEqual(TapeMath.top(length: 31, minSize: 45), 60)
        XCTAssertEqual(TapeMath.top(length: 0), 40)
        XCTAssertEqual(TapeMath.top(length: 300), 350)
        XCTAssertEqual(TapeMath.position(78, max: 100), 0.78, accuracy: 0.0001)
        XCTAssertEqual(TapeMath.position(180, max: 100), 1)
        XCTAssertEqual(TapeMath.position(20, max: 0), 0)
        XCTAssertEqual(TapeMath.value(at: 0.5, top: 60), 30)
        XCTAssertEqual(TapeMath.value(at: 0, top: 60), 0.5, "nie null, das hieße „nicht gemessen“")
        XCTAssertEqual(TapeMath.tickStep(scale: 8), 1)
        XCTAssertEqual(TapeMath.tickStep(scale: 1.5), 5)
        XCTAssertEqual([8, 3, 2, 0.9, 0.3].map { TapeMath.labelStep(scale: $0) }, [10, 10, 20, 50, 100])
        XCTAssertTrue(TapeMath.crosses(from: 49.5, to: 50, minSize: 50))
        XCTAssertFalse(TapeMath.crosses(from: 51, to: 52, minSize: 50))
        XCTAssertFalse(TapeMath.crosses(from: 10, to: 90, minSize: 0))
    }

    func testCatchRowSubline() {
        XCTAssertEqual(CatchTable.subline(bait: .softbait, released: true), Bait.softbait.title + ", " + T("table.released"))
        XCTAssertEqual(CatchTable.subline(bait: .other, released: false), "")
    }

    /// Ohne geprüfte Tabelle verspricht der Plan keine amtliche Prüfung.
    @MainActor
    func testPlanPromisesTableOnlyWhereThereIsOne() {
        XCTAssertTrue(SeasonPlanView.steps(for: .by).contains(T("plan.how.2")))
        XCTAssertFalse(SeasonPlanView.steps(for: .sh).contains(T("plan.how.2")))
    }
}
