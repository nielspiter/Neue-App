import XCTest
import SwiftData
import SwiftUI
import PhotoCore
import Security
import UserNotifications
@testable import Aspekta

/// Wirkung der Funktionen: Speichern, Ändern, Löschen, Mitteilungen, Eingaben, Startseite, Sprache, Export.
@MainActor
final class FunktionsTests: XCTestCase {
    private var defaults: UserDefaults!
    private var container: ModelContainer!
    private var context: ModelContext { container.mainContext }
    private let suite = "aspekta.tests"

    override func setUp() async throws {
        UserDefaults().removePersistentDomain(forName: suite)
        defaults = UserDefaults(suiteName: suite)
        container = try ModelContainer(for: DiaryEntry.self, Companion.self, configurations: ModelConfiguration(isStoredInMemoryOnly: true))
    }

    override func tearDown() async throws {
        UserDefaults.standard.removeObject(forKey: AspektaLanguage.key)
        UserDefaults().removePersistentDomain(forName: suite)
    }

    private func picture(_ width: CGFloat = 2400, _ height: CGFloat = 1800) -> UIImage {
        let format = UIGraphicsImageRendererFormat.default()
        format.scale = 1
        return UIGraphicsImageRenderer(size: CGSize(width: width, height: height), format: format).image { c in
            UIColor.systemTeal.setFill()
            c.fill(CGRect(x: 0, y: 0, width: width, height: height))
        }
    }

    // MARK: P2 Tagebuch

    func testDiaryEntryWithPhotoCanBeSavedChangedAndDeleted() throws {
        let reading = DiaryReading(isUsable: true, keywords: ["Park", "Licht"], scene: "outdoor", moodGuess: "good", reflection: "Viel Licht.", needsSupport: false, tip: "")
        let entry = try DiaryStore.add(mood: 4, text: "  Sonne im Park \n", photo: picture(), reading: reading, birth: .demo, context: context)
        var stored = try context.fetch(FetchDescriptor<DiaryEntry>())
        XCTAssertEqual(stored.count, 1)
        XCTAssertEqual(stored[0].text, "Sonne im Park")
        XCTAssertEqual(stored[0].keywords, ["Park", "Licht"])
        XCTAssertEqual(stored[0].reflection, "Viel Licht.")
        let image = try XCTUnwrap(stored[0].photo.flatMap(UIImage.init(data:)))
        XCTAssertEqual(max(image.size.width, image.size.height), 1600)
        XCTAssertNotNil(Thumbnails.image(for: stored[0]))
        // Dieselben Transite wie auf „Heute“.
        XCTAssertEqual(stored[0].transitKeys, DailyReading(natal: NatalChart(birth: .demo).reliable, date: .now).hits.map(\.key))

        try DiaryStore.update(entry, mood: 2, text: "Doch müde", context: context)
        stored = try context.fetch(FetchDescriptor<DiaryEntry>())
        XCTAssertEqual(stored[0].mood, 2)
        XCTAssertEqual(stored[0].text, "Doch müde")
        XCTAssertNotNil(stored[0].photo, "Ändern behält das Foto")

        try DiaryStore.delete(entry, context: context)
        XCTAssertEqual(try context.fetchCount(FetchDescriptor<DiaryEntry>()), 0)
    }

    /// „Endgültig gelöscht“: Auch die KI-Stichworte im Zwischenspeicher sind weg.
    func testDeletingOneEntryClearsTheAnalysisCache() throws {
        let folder = try XCTUnwrap(AnalysisCache.directory)
        try FileManager.default.createDirectory(at: folder, withIntermediateDirectories: true)
        let file = folder.appendingPathComponent("probe")
        try Data("Park".utf8).write(to: file)
        let entry = try DiaryStore.add(mood: 4, text: "a", photo: picture(400, 300), reading: nil, birth: .demo, context: context)
        try DiaryStore.delete(entry, context: context)
        XCTAssertFalse(FileManager.default.fileExists(atPath: file.path))
    }

    /// N1: Alte Einträge (sechs Transite je Tag, vielleicht mit falscher Geburtszeit) werden nachgerechnet und bleiben ohne Geburtsdaten lesbar.
    func testStoredTransitsAreRecalculatedWithTheCurrentBirthTime() throws {
        let day = Date(timeIntervalSince1970: 1_790_000_000)
        let old = DiaryEntry(createdAt: day, mood: 3, text: "alt", transitKeys: ["moon.square.sun"])
        XCTAssertEqual(DiaryStore.transitKeys(of: old, birth: nil), ["moon.square.sun"])
        let before = DiaryStore.transitKeys(of: old, birth: .demo)
        var corrected = BirthData.demo
        corrected.instant = corrected.instant.addingTimeInterval(-9 * 3600)
        let after = DiaryStore.transitKeys(of: old, birth: corrected)
        XCTAssertNotEqual(before, after)
        XCTAssertEqual(after, DailyReading(natal: NatalChart(birth: corrected).reliable, date: day).hits.map(\.key))
        XCTAssertTrue(DiaryExport.text([old], birth: corrected).contains(after[0]))
    }

    /// Die Scheibe zeigt genau die letzten 27 Kalendertage, den heutigen eingeschlossen, die ältesten zuerst.
    func testDiscShowsOneMoonOrbitInCalendarDays() {
        let now = Date(timeIntervalSince1970: 1_798_000_000)
        let entries = [0, 26, 27, 10].map { n in
            DiaryEntry(createdAt: Calendar.current.date(byAdding: .day, value: -n, to: now)!, mood: 3, text: "\(n)", transitKeys: [])
        }
        XCTAssertEqual(MonthDisc.orbitDays, 27)
        XCTAssertEqual(MonthDisc.lastOrbit(entries, now: now).map(\.text), ["26", "10", "0"])
        // In dieser Zeit läuft der Mond fast genau einmal herum.
        let turn = MonthDisc.turn(.moon, at: now.addingTimeInterval(27.32 * 86_400), from: Ephemeris.position(of: .moon, jdUT: Ephemeris.julianDay(now)).longitude)
        XCTAssertLessThan(min(turn, 360 - turn), 8)
    }

    // MARK: P3 Vergleich

    func testCompanionUsesBirthTimeAndPlace() throws {
        var draft = BirthDraft(timeKnown: true)
        draft.name = " Lena "
        XCTAssertNil(draft.birthData(needsPlace: false), "mit Uhrzeit braucht es den Ort")
        draft.place = PlaceChoice(name: "Sydney", detail: "", latitude: -33.87, longitude: 151.21, timeZoneID: "Australia/Sydney")
        func chart(hour: Int) throws -> NatalChart {
            draft.time = BirthDraft.date(1995, 6, 15, hour)!
            let birth = try XCTUnwrap(draft.birthData(needsPlace: false))
            context.insert(Companion(name: birth.name, birth: birth))
            try context.save()
            return NatalChart(birth: birth)
        }
        let early = try chart(hour: 1), late = try chart(hour: 23)
        XCTAssertGreaterThan(Aspects.separation(early.positions[.moon]!.longitude, late.positions[.moon]!.longitude), 10)
        XCTAssertGreaterThan(Aspects.separation(early.ascendant!, late.ascendant!), 10)
        // Gespeichert und wieder gelesen: Zeit, Zone und Ort sind noch da.
        let saved = try XCTUnwrap(try context.fetch(FetchDescriptor<Companion>()).first?.birth)
        XCTAssertTrue(saved.timeKnown)
        XCTAssertEqual(saved.name, "Lena")
        XCTAssertEqual(saved.timeZoneID, "Australia/Sydney")
        XCTAssertEqual(BirthDraft(birth: saved).birthData(needsPlace: true), saved)
    }

    func testCompanionWithoutTimeLeavesOutMoon() throws {
        let birth = try XCTUnwrap(BirthDraft(timeKnown: false).birthData(needsPlace: false))
        let them = NatalChart(birth: birth)
        XCTAssertNil(them.ascendant)
        let result = Synastry(NatalChart(birth: .demo), them)
        XCTAssertFalse(result.links.isEmpty)
        XCTAssertFalse(result.links.contains { $0.b == .moon })
    }

    /// N7: Wer dieselben Planetenstände hat, ist nicht „anstrengend“. (Konjunktionen zählten früher als schwierig.)
    func testSameBirthdayMeansMuchInCommon() {
        let me = NatalChart(birth: .demo)
        for days in -3...3 {
            var other = BirthData.demo
            other.instant = other.instant.addingTimeInterval(Double(days) * 86_400)
            XCTAssertEqual(Synastry(me, NatalChart(birth: other)).key, "compare.same", "\(days) Tage")
        }
        var seen = Set<String>()
        // Geburtstage aus gut 70 Jahren: „Reibung“ kommt nur in etwa jedem zwölften Vergleich vor (gemessen an 2000 Paaren).
        for i in -250..<250 {
            var other = BirthData.demo
            other.instant = other.instant.addingTimeInterval(Double(i) * 52 * 86_400)
            seen.insert(Synastry(me, NatalChart(birth: other)).key)
        }
        XCTAssertEqual(seen, ["compare.same", "compare.easy", "compare.mixed", "compare.growth"])
    }

    /// N5: Bezahlseite und leerer Vergleich nennen dieselbe Zahl, die der Code erlaubt.
    func testFreeComparisonsAreTheTwoWeName() {
        XCTAssertEqual(CompareSection.freeCompanions, 2)
        UserDefaults.standard.set("de", forKey: AspektaLanguage.key)
        XCTAssertTrue(T("compare.empty").contains("Zwei Personen sind gratis"))
        let more = T("paywall.more", AppRecipe.config.freeScans, CompareSection.freeCompanions)
        XCTAssertTrue(more.contains("3 Fotos auswerten"), more)
        XCTAssertTrue(more.contains("2 Freunde vergleichen"), more)
    }

    // MARK: P6 Mitteilungen und Teilen

    func testReminderTextIsTheLineOfThatDay() throws {
        let now = Date(timeIntervalSince1970: 1_798_000_000)
        let notes = DailyReminder.plan(birth: .demo, hour: 8, from: now)
        XCTAssertGreaterThanOrEqual(notes.count, DailyReminder.days - 1)
        XCTAssertGreaterThan(Set(notes.map(\.body)).count, 5)
        let natal = NatalChart(birth: .demo).reliable
        for note in notes {
            XCTAssertGreaterThan(note.date, now)
            XCTAssertEqual(Calendar.current.component(.hour, from: note.date), 8)
            let reading = DailyReading(natal: natal, date: note.date)
            XCTAssertEqual(note.body, T(reading.headlineKey) + "\n" + TransitText.because(reading), "derselbe Satz und Grund wie auf „Heute“")
        }
        XCTAssertEqual(Set(notes.map(\.id)).count, notes.count)
        XCTAssertTrue(Set(notes.map(\.id)).isSubset(of: Set(DailyReminder.ids())))
    }

    func testReminderNeverClaimsToBePlannedWithoutPermission() async {
        let off = await DailyReminder.refresh(birth: .demo, defaults: defaults)
        XCTAssertEqual(off, .off)
        defaults.set(true, forKey: DailyReminder.enabledKey)
        let missing = await DailyReminder.refresh(birth: nil, defaults: defaults)
        XCTAssertEqual(missing, .off)
        // Im Test-Simulator ist die Erlaubnis nicht erteilt.
        if await !Reminders.isAuthorized() {
            let state = await DailyReminder.refresh(birth: .demo, defaults: defaults)
            XCTAssertEqual(state, .blocked)
        }
    }

    func testDayCardIsARealPicture() throws {
        let card = DayCard(headline: T("day.sun.trine.1"), reason: "Der Mond steht günstig zu deiner Geburts-Sonne.", day: "Dienstag", look: MoonLook(at: Date(timeIntervalSince1970: 1_797_963_240)))
        let image = try XCTUnwrap(UIImage(data: try card.png()))
        XCTAssertEqual(image.size.width * image.scale, 1080)
        XCTAssertEqual(image.size.height * image.scale, 1350)
    }

    // MARK: P7 Eingaben und Löschen

    func testAgeLimitUsesTheExactBirthday() {
        let now = Calendar.current.date(from: DateComponents(year: 2026, month: 12, day: 22, hour: 12))!
        let birthday = Calendar.current.date(from: DateComponents(year: 2010, month: 12, day: 22))!
        let tomorrow = Calendar.current.date(from: DateComponents(year: 2010, month: 12, day: 23, hour: 18))!
        XCTAssertTrue(AgeRule.isOldEnough(day: birthday, now: now))
        XCTAssertFalse(AgeRule.isOldEnough(day: tomorrow, now: now))
    }

    /// P7: Der Knopf „Horoskop berechnen“ bleibt gesperrt, solange Ort oder Zeitzone fehlen oder die Person unter 16 ist.
    func testSaveIsLockedWithoutPlaceOrUnderSixteen() {
        let now = Calendar.gregorianHere.date(from: DateComponents(year: 2026, month: 12, day: 22, hour: 12))!
        var draft = BirthDraft()
        XCTAssertNil(BirthSetupView.savable(draft, now: now))
        draft.place = PlaceChoice(name: "Lima", detail: "", latitude: -12, longitude: -77, timeZoneID: nil)
        XCTAssertNil(BirthSetupView.savable(draft, now: now))
        draft.place?.timeZoneID = "America/Lima"
        XCTAssertNotNil(BirthSetupView.savable(draft, now: now))
        draft.day = BirthDraft.date(2010, 12, 22)!
        XCTAssertNotNil(BirthSetupView.savable(draft, now: now), "heute 16")
        draft.day = BirthDraft.date(2010, 12, 23)!
        XCTAssertNil(BirthSetupView.savable(draft, now: now), "morgen erst 16")
    }

    /// Jede Uhrzeit lässt sich eingeben, auch eine, die es am Tag der Zeitumstellung am iPhone nicht gäbe.
    func testEveryClockTimeSurvivesDaylightSavingChanges() throws {
        XCTAssertNil(BirthDraft.wall.timeZone.nextDaylightSavingTimeTransition)
        var draft = BirthDraft()
        draft.place = PlaceChoice(name: "Lima", detail: "", latitude: -12, longitude: -77, timeZoneID: "America/Lima")
        draft.day = BirthDraft.date(1990, 3, 25)!
        draft.time = BirthDraft.date(1990, 3, 25, 2, 30)!
        let birth = try XCTUnwrap(draft.birthData(needsPlace: true))
        var lima = Calendar(identifier: .gregorian)
        lima.timeZone = TimeZone(identifier: "America/Lima")!
        let c = lima.dateComponents([.day, .hour, .minute], from: birth.instant)
        XCTAssertEqual([c.day, c.hour, c.minute], [25, 2, 30])
        XCTAssertEqual(BirthDraft(birth: birth).birthData(needsPlace: true), birth)
    }

    func testPlaceSearchReportsProblemsAndNeverGuessesTheTimeZone() async {
        let place = PlaceChoice(name: "Lima", detail: "Peru", latitude: -12, longitude: -77, timeZoneID: nil)
        let offline = PlaceFinder(lookup: { _ in throw URLError(.notConnectedToInternet) }, zone: { _ in nil })
        await offline.search("Lima")
        XCTAssertEqual(offline.status, .offline)

        let empty = PlaceFinder(lookup: { _ in [] }, zone: { _ in nil })
        await empty.search("Xyzzy")
        XCTAssertEqual(empty.status, .nothing)

        let noZone = PlaceFinder(lookup: { _ in [place] }, zone: { _ in nil })
        await noZone.search("Lima")
        XCTAssertEqual(noZone.results, [place])
        let rejected = await noZone.resolve(place)
        XCTAssertNil(rejected)
        XCTAssertEqual(noZone.status, .noZone)

        let good = PlaceFinder(lookup: { _ in [place] }, zone: { _ in "America/Lima" })
        let resolved = await good.resolve(place)
        XCTAssertEqual(resolved?.timeZoneID, "America/Lima")

        var draft = BirthDraft(timeKnown: false)
        draft.place = place
        XCTAssertNil(draft.birthData(needsPlace: true), "ohne Zeitzone wird nicht gerechnet")
    }

    /// Erst Lima angetippt (Zeitzone lädt noch), dann Wien: Limas späte Antwort darf Wien nicht ersetzen, sonst stimmen Ort und Aszendent nicht.
    func testLateTimeZoneDoesNotReplaceTheNewerPlace() async {
        let lima = PlaceChoice(name: "Lima", detail: "", latitude: -12, longitude: -77, timeZoneID: nil)
        let vienna = PlaceChoice(name: "Wien", detail: "", latitude: 48.2, longitude: 16.4, timeZoneID: "Europe/Vienna")
        let (gate, open) = AsyncStream<Void>.makeStream()
        let finder = PlaceFinder(lookup: { _ in [] }, zone: { _ in
            for await _ in gate {}
            return "America/Lima"
        })
        let first = Task { await finder.resolve(lima) }
        while finder.status != .searching { await Task.yield() }
        let second = await finder.resolve(vienna)
        XCTAssertEqual(second, vienna)
        open.finish()
        let late = await first.value
        XCTAssertNil(late)
        XCTAssertEqual(finder.status, .idle)
    }

    func testDueReminderShowsWhileAppIsOpen() {
        XCTAssertTrue(UNUserNotificationCenter.current().delegate === OpenAppReminders.shared)
        let answer = #selector(UNUserNotificationCenterDelegate.userNotificationCenter(_:willPresent:withCompletionHandler:))
        XCTAssertTrue(OpenAppReminders.shared.responds(to: answer))
    }

    func testDeleteRemovesEverythingStored() throws {
        try DiaryStore.add(mood: 3, text: "a", photo: picture(400, 300), reading: nil, birth: .demo, context: context)
        context.insert(Companion(name: "Lena", birth: .demo))
        SkyPlace.remember(latitude: 48.2082, longitude: 16.3738, defaults: defaults)
        defaults.set(Data([1]), forKey: BirthStore.key)
        defaults.set(true, forKey: DailyReminder.enabledKey)
        defaults.set(9, forKey: DailyReminder.hourKey)
        defaults.set("sky", forKey: StartPage.key)
        defaults.set("wholeSign", forKey: HouseChoice.key)
        let device = DeviceID.value
        let file = try XCTUnwrap(DiaryExport.write(try context.fetch(FetchDescriptor<DiaryEntry>()), birth: .demo))
        XCTAssertTrue(FileManager.default.fileExists(atPath: file.path))

        AppData.wipe(context: context, defaults: defaults)

        XCTAssertEqual(try context.fetchCount(FetchDescriptor<DiaryEntry>()), 0)
        XCTAssertEqual(try context.fetchCount(FetchDescriptor<Companion>()), 0)
        XCTAssertFalse(FileManager.default.fileExists(atPath: file.path))
        for key in (defaults.persistentDomain(forName: suite) ?? [:]).keys { XCTFail("übrig: \(key)") }
        XCTAssertNil(SkyPlace.current(birth: nil, defaults: defaults))
        XCTAssertNotEqual(DeviceID.value, device, "N4: neue Zufalls-Kennung nach „Alle Daten löschen“")
        XCTAssertEqual(AppData.deviceIDQuery[kSecAttrAccount as String] as? String, "device-id")
        XCTAssertEqual(AppData.deviceIDQuery[kSecAttrService as String] as? String, Bundle.main.bundleIdentifier)
        // Im CI-Simulator ohne Signatur gibt es keinen Schlüsselbund; sonst muss der Eintrag wirklich weg sein.
        if DeviceID.value == DeviceID.value { XCTAssertEqual(AppData.forgetDeviceID(), errSecSuccess) }
    }

    func testFailedWipeKeepsEverythingAndIsSaid() throws {
        struct Full: Error {}
        SaveNotice.shared.isShown = false
        defer { SaveNotice.shared.isShown = false }
        try DiaryStore.add(mood: 3, text: "a", photo: nil, reading: nil, birth: .demo, context: context)
        defaults.set(Data([1]), forKey: BirthStore.key)
        XCTAssertFalse(AppData.wipe(context: context, defaults: defaults, by: { _ in throw Full() }))
        XCTAssertTrue(SaveNotice.shared.isShown)
        XCTAssertEqual(try context.fetchCount(FetchDescriptor<DiaryEntry>()), 1)
        XCTAssertNotNil(defaults.data(forKey: BirthStore.key))
    }

    func testExportKeepsSeparatorsQuotesAndUmlauts() throws {
        let entry = DiaryEntry(mood: 4, text: "Müde; aber \"gut\"\nzweite Zeile", keywords: ["See"], transitKeys: [])
        let text = DiaryExport.text([entry], birth: nil)
        XCTAssertTrue(text.contains("\"Müde; aber \"\"gut\"\"\nzweite Zeile\""))
        XCTAssertTrue(DiaryExport.field("=1+1").hasPrefix("\"'="))
        let url = try XCTUnwrap(DiaryExport.write([entry], birth: nil))
        XCTAssertEqual(try Data(contentsOf: url).prefix(3), Data([0xEF, 0xBB, 0xBF]))
        DiaryExport.removeFile()
    }

    // MARK: P4 Ort

    func testSkyPlaceIsRoundedAndFallsBackToBirthplaceWithItsTimeZone() {
        XCTAssertNil(SkyPlace.current(birth: nil, defaults: defaults), "kein erfundener Himmel")
        let fallback = SkyPlace.current(birth: .demo, defaults: defaults)
        XCTAssertEqual(fallback?.birthPlace, "Wien")
        XCTAssertEqual(fallback?.timeZone.identifier, "Europe/Vienna")
        SkyPlace.remember(latitude: 52.5234, longitude: 13.4115, defaults: defaults)
        let here = SkyPlace.current(birth: .demo, defaults: defaults)
        XCTAssertEqual(here?.latitude, 52.5)
        XCTAssertEqual(here?.longitude, 13.4)
        XCTAssertEqual(here?.isHere, true)
    }

    /// N3: Nach einer Reise ist der gemerkte Ort nicht „dein Standort“: Er heißt „letzter Standort“ und behält seine Ortszeit.
    func testOldLocationIsNeverShownAsHere() throws {
        let vienna = try XCTUnwrap(TimeZone(identifier: "Europe/Vienna")), newYork = try XCTUnwrap(TimeZone(identifier: "America/New_York"))
        let seen = Date(timeIntervalSince1970: 1_797_600_000)
        SkyPlace.remember(latitude: 48.2082, longitude: 16.3738, defaults: defaults, now: seen, zone: vienna)
        let here = try XCTUnwrap(SkyPlace.current(birth: .demo, defaults: defaults, now: seen.addingTimeInterval(3600), zone: vienna))
        XCTAssertTrue(here.isHere)
        XCTAssertNil(here.note)
        for (now, zone) in [(seen.addingTimeInterval(3600), newYork), (seen.addingTimeInterval(13 * 3600), vienna)] {
            let old = try XCTUnwrap(SkyPlace.current(birth: .demo, defaults: defaults, now: now, zone: zone))
            XCTAssertFalse(old.isHere)
            XCTAssertEqual(old.timeZone, vienna)
            XCTAssertEqual(old.lastSeen, seen)
            XCTAssertEqual(old.note, T("sky.last", DateText.shortDay(seen)))
        }
        // Aus einer älteren Fassung (ohne Zeitzone und Zeitpunkt): Geburtsort statt geratener Ortszeit.
        SkyPlace.forget(defaults: defaults)
        defaults.set(52.5, forKey: SkyPlace.latKey)
        defaults.set(13.4, forKey: SkyPlace.lonKey)
        XCTAssertEqual(SkyPlace.current(birth: .demo, defaults: defaults)?.birthPlace, "Wien")
    }

    func testSkyListSplitsAtTheHorizon() {
        let place = SkyPlace(latitude: 48.2, longitude: 16.4, timeZone: .gmt, birthPlace: nil)
        let rows = SkyRow.all(at: Date(timeIntervalSince1970: 1_797_600_000), place: place)
        XCTAssertEqual(rows.count, 10)
        XCTAssertEqual(rows.map(\.pos.altitude), rows.map(\.pos.altitude).sorted(by: >))
        for row in rows where abs(row.pos.altitude) > 1.5 { XCTAssertEqual(row.isUp, row.pos.altitude > 0) }
    }

    // MARK: P8 Startseite und Sprache

    /// Ohne Frage im Einstieg beginnt die App auf „Heute“; die Wahl im Profil und die Antwort aus älteren Fassungen gelten weiter.
    func testStartPageIsTodayUntilChosenInTheProfile() {
        XCTAssertEqual(StartPage.current(defaults: defaults), "today")
        for page in StartPage.options {
            defaults.set(page, forKey: StartPage.key)
            XCTAssertEqual(StartPage.current(defaults: defaults), page)
        }
        defaults.set("unbekannt", forKey: StartPage.key)
        XCTAssertEqual(StartPage.current(defaults: defaults), "today")
    }

    /// Nicht nur gemerkt: Die Menüleiste steht beim Öffnen wirklich auf der gewählten Seite.
    func testTheStartPageOpensInTheRealTabBar() throws {
        defer { UserDefaults.standard.removeObject(forKey: StartPage.key) }
        let badges = BadgeStore(badges: AppRecipe.badges), core = CoreServices(config: AppRecipe.config, paywall: AppRecipe.paywall)
        for (index, page) in ["today", "chart", "diary", "sky"].enumerated() {
            UserDefaults.standard.set(page, forKey: StartPage.key)
            let root = RootContainer().environment(core).environment(badges).environment(\.theme, AppRecipe.theme).modelContainer(container)
            let window = UIWindow(frame: CGRect(x: 0, y: 0, width: 390, height: 844))
            window.rootViewController = UIHostingController(rootView: root)
            window.makeKeyAndVisible()
            window.layoutIfNeeded()
            RunLoop.main.run(until: .now.addingTimeInterval(0.3))
            var open = [try XCTUnwrap(window.rootViewController)], bar: UITabBarController?
            while bar == nil, !open.isEmpty {
                let next = open.removeFirst()
                bar = next as? UITabBarController
                open += next.children
            }
            XCTAssertEqual(try XCTUnwrap(bar, "Menüleiste gefunden").selectedIndex, index, page)
            window.isHidden = true
        }
    }

    func testDatesFollowTheAppLanguage() {
        let date = Date(timeIntervalSince1970: 1_797_600_000) // 18.12.2026
        UserDefaults.standard.set("fr", forKey: AspektaLanguage.key)
        XCTAssertTrue(DateText.day(date).contains("décembre"), DateText.day(date))
        UserDefaults.standard.set("pl", forKey: AspektaLanguage.key)
        XCTAssertTrue(DateText.day(date).contains("grudnia"), DateText.day(date))
        UserDefaults.standard.set("de", forKey: AspektaLanguage.key)
        XCTAssertEqual(DateText.nearTime(date.addingTimeInterval(86_400), reference: date, zone: .gmt).prefix(2), "Sa")
        XCTAssertFalse(DateText.nearTime(date, reference: date, zone: .gmt).contains("Fr"))
    }

    // MARK: Zeichnungen

    /// Die helle Fläche der Mondscheibe entspricht dem beleuchteten Anteil und liegt auf der richtigen Seite.
    func testMoonDiscShowsTheRealPhase() {
        for k in [0.1, 0.35, 0.5, 0.8] {
            let path = MoonDisc.litPath(center: .zero, radius: 100, illuminated: k, brightSide: 90)
            var inside = 0, total = 0
            for x in stride(from: -99.0, through: 99, by: 2) {
                for y in stride(from: -99.0, through: 99, by: 2) where x * x + y * y < 9_900 {
                    total += 1
                    if path.contains(CGPoint(x: x, y: y)) { inside += 1 }
                }
            }
            XCTAssertEqual(Double(inside) / Double(total), k, accuracy: 0.03)
        }
        let thin = MoonDisc.litPath(center: .zero, radius: 100, illuminated: 0.1, brightSide: 270).boundingRect
        XCTAssertLessThan(thin.maxX, 5)
    }

    func testWheelSpreadsCrowdedPlanetsAndKeepsOrder() {
        let crowded: [Planet: Double] = [.sun: 359, .mercury: 1, .venus: 2, .mars: 3, .moon: 180]
        let placed = WheelLayout.spread(crowded, gap: 14)
        let values = Array(placed.values)
        for i in values.indices { for j in values.indices where i < j { XCTAssertGreaterThanOrEqual(Aspects.separation(values[i], values[j]), 13.5) } }
        XCTAssertEqual(placed[.moon]!, 180, accuracy: 0.001)
        XCTAssertGreaterThan(Ephemeris.norm(placed[.mars]! - placed[.venus]!), 0)
        XCTAssertLessThan(Ephemeris.norm(placed[.mars]! - placed[.venus]!), 180)
    }

    func testEveryPlanetAndSignHasADrawnGlyph() {
        for body in Planet.allCases { XCTAssertFalse(GlyphData.paths(GlyphData.planets[body] ?? "", in: CGRect(x: 0, y: 0, width: 24, height: 24)).stroke.isEmpty) }
        for sign in Sign.allCases {
            let box = GlyphData.paths(GlyphData.signs[sign] ?? "", in: CGRect(x: 0, y: 0, width: 24, height: 24)).stroke.boundingRect
            XCTAssertTrue(CGRect(x: 0, y: 0, width: 24, height: 24).contains(box), "\(sign)")
        }
    }
}
