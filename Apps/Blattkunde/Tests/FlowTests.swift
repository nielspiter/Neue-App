import XCTest
import SwiftUI
import SwiftData
import UserNotifications
import PhotoCore
@testable import Blattkunde

/// Mitteilungszentrale für Tests: merkt sich, was geplant und was schon angezeigt ist.
@MainActor
final class FakeCenter: ReminderCenter {
    var state: Reminders.Promise
    var pending: [String: (date: Date, body: String)] = [:]
    var delivered: Set<String> = []

    init(_ state: Reminders.Promise) { self.state = state }

    func promise() async -> Reminders.Promise { state }
    func requestPermission() async -> Bool { state == .sure }
    func add(id: String, at date: Date, body: String) async { pending[id] = (date, body) }
    func remove(_ ids: [String]) {
        for id in ids { pending[id] = nil }
        delivered.subtract(ids)
    }

    var days: [String] { pending.keys.filter { Watering.reminderIDs.contains($0) } }
}

/// Speicher, wie ihn die Fassung vom 22.12.2026 angelegt hat.
enum StoreOfDecember22 {
    @Model
    final class Specimen {
        var number: Int = 0
        var createdAt: Date = Date()
        @Attribute(.externalStorage) var photo: Data?
        var analysisData: Data?
        var inGarden: Bool = false
        var waterEveryDaysOverride: Int = 0
        var lastWatered: Date?
        var nickname: String = ""
        var place: String = ""
        var careLogData: Data?
        var lastFertilized: Date?
        var fertilizeEveryDaysOverride: Int = 0
        init() {}
    }

    @Model
    final class DoctorCase {
        var number: Int = 0
        var createdAt: Date = Date()
        @Attribute(.externalStorage) var photo: Data?
        var diagnosisData: Data?
        var recheckAt: Date?
        var closedAt: Date?
        @Attribute(.externalStorage) var followUpPhoto: Data?
        var followUpAt: Date?
        var doneStepsRaw: String = ""
        init() {}
    }
}

/// Abläufe über mehrere Bausteine: Erinnerungen, Speicher, Zähler, Doktor-Fall (Nachprüfung 28.12.2026).
@MainActor
final class FlowTests: XCTestCase {
    private static var kept: [ModelContainer] = []

    private func memory() throws -> ModelContext {
        let container = try ModelContainer(for: Specimen.self, DoctorCase.self, configurations: ModelConfiguration(isStoredInMemoryOnly: true))
        Self.kept.append(container)
        return container.mainContext
    }

    private func settings(_ name: String = #function) throws -> UserDefaults {
        let suite = "FlowTests." + name
        let defaults = try XCTUnwrap(UserDefaults(suiteName: suite))
        defaults.removePersistentDomain(forName: suite)
        return defaults
    }

    private func demo<Output: Decodable>(_ type: Output.Type) throws -> Output {
        let url = try XCTUnwrap(Bundle.main.url(forResource: "DemoPlant", withExtension: "json"))
        return try JSONDecoder().decode(type, from: Data(contentsOf: url))
    }

    private func specimen(_ number: Int, garden: Bool = true, every: Int = 3) throws -> Specimen {
        let item = Specimen(number: number, analysis: try demo(PlantID.self), photo: nil, inGarden: garden)
        item.nickname = "P\(number)"
        item.waterEveryDaysOverride = every
        return item
    }

    private func day(_ offset: Int, from date: Date = .now) -> Date { Calendar.current.date(byAdding: .day, value: offset, to: date)! }

    // MARK: Fund behalten, Angebot

    func testClosingKeepsTheFindOnce() {
        XCTAssertTrue(Keep.keepsOnClose(isDemo: false, isSaved: false, hasFailed: false))
        XCTAssertFalse(Keep.keepsOnClose(isDemo: true, isSaved: false, hasFailed: false), "nie das Beispiel")
        XCTAssertFalse(Keep.keepsOnClose(isDemo: false, isSaved: true, hasFailed: false), "nicht doppelt")
        XCTAssertFalse(Keep.keepsOnClose(isDemo: false, isSaved: false, hasFailed: true), "das zweite Tippen schließt")
    }

    func testOfferComesOnceAfterTheFirstResult() throws {
        let defaults = try settings()
        XCTAssertFalse(FirstOffer.take(hasResult: false, hasAccess: false, defaults: defaults), "ohne Ergebnis nie")
        XCTAssertFalse(FirstOffer.take(hasResult: true, hasAccess: true, defaults: defaults), "nicht mit Abo")
        XCTAssertTrue(FirstOffer.take(hasResult: true, hasAccess: false, defaults: defaults))
        XCTAssertFalse(FirstOffer.take(hasResult: true, hasAccess: false, defaults: defaults), "kein zweites Angebot")
    }

    // MARK: Erinnerungen

    /// Eine Pflanze, alle drei Tage gießen: ein Gießtag, zwei Nachfragen und dazu genau eine Dünge-Erinnerung, jede an einem eigenen Tag.
    /// Nichts doppelt. Die Tage selbst prüft `testOnePlantPlan` in PlantTextTests mit fester Uhr.
    private func assertOnePlantPlan(_ center: FakeCenter, line: UInt = #line) throws {
        let plan = center.days.compactMap { center.pending[$0] }.sorted { $0.date < $1.date }
        XCTAssertEqual(plan.map { $0.body }, [T("rem.water", "P1"), T("rem.water.again", "P1"), T("rem.water.again", "P1"), T("rem.fertilize", "P1")], line: line)
        XCTAssertEqual(Set(plan.map { Calendar.current.startOfDay(for: $0.date) }).count, plan.count, line: line)
    }

    /// M2: Beim ersten Sichern abgelehnt, später in iOS erlaubt: Beim nächsten Öffnen ist alles geplant, auch die Nachkontrolle.
    func testAllowingLaterTurnsRemindersOn() async throws {
        let context = try memory(), defaults = try settings(), center = FakeCenter(.none)
        context.insert(try specimen(1))
        context.insert(DoctorCase(number: 4, diagnosis: try demo(Diagnosis.self), photo: nil))
        await Watering.offerRemindersIfNeeded(center: center, defaults: defaults)
        XCTAssertFalse(defaults.bool(forKey: Household.remindersKey))
        await Watering.refresh(context: context, center: center, defaults: defaults)
        XCTAssertTrue(center.pending.isEmpty)

        center.state = .sure
        await Watering.refresh(context: context, center: center, defaults: defaults)
        XCTAssertTrue(defaults.bool(forKey: Household.remindersKey))
        XCTAssertFalse(defaults.bool(forKey: Household.blockedKey), "Der Hinweis verschwindet")
        try assertOnePlantPlan(center)
        XCTAssertNotNil(center.pending[DoctorCase.reminderID(4)])

        // Wieder verboten: Schalter aus, Wunsch bleibt; danach erneut erlaubt.
        center.state = .none
        await Watering.refresh(context: context, center: center, defaults: defaults)
        XCTAssertFalse(defaults.bool(forKey: Household.remindersKey))
        center.state = .sure
        await Watering.refresh(context: context, center: center, defaults: defaults)
        XCTAssertTrue(defaults.bool(forKey: Household.remindersKey))
    }

    /// Kommt eine Erinnerung, während die App offen ist, zeigt iOS sie nur, wenn die App es ausdrücklich erlaubt.
    func testRemindersShowWhileTheAppIsOpen() {
        XCTAssertTrue(UNUserNotificationCenter.current().delegate is OpenAppReminders)
    }

    /// Selbst ausgeschaltet bleibt aus; ein „verboten“ aus einer älteren Fassung (nur der Hinweis war gemerkt) wird nachgeholt.
    func testOwnChoiceOffStaysOff() async throws {
        let context = try memory(), defaults = try settings(), center = FakeCenter(.sure)
        context.insert(try specimen(1))
        ReminderAccess.store(granted: false, defaults: defaults)
        ReminderAccess.switchOff(defaults: defaults)
        await Watering.refresh(context: context, center: center, defaults: defaults)
        XCTAssertFalse(defaults.bool(forKey: Household.remindersKey))
        XCTAssertTrue(center.days.isEmpty)

        defaults.set(true, forKey: Household.blockedKey)
        await Watering.refresh(context: context, center: center, defaults: defaults)
        XCTAssertTrue(defaults.bool(forKey: Household.remindersKey))
        XCTAssertFalse(center.days.isEmpty)
    }

    /// Schalter aus oder nur im Herbar: nichts geplant, und schon Geplantes verschwindet.
    func testNothingPlannedWhenOffOrOnlyInHerbarium() async throws {
        let context = try memory(), defaults = try settings(), center = FakeCenter(.sure)
        let plant = try specimen(1)
        context.insert(plant)
        await Watering.scheduleAll(context: context, center: center, defaults: defaults)
        XCTAssertTrue(center.pending.isEmpty, "Schalter aus")
        defaults.set(true, forKey: Household.remindersKey)
        await Watering.scheduleAll(context: context, center: center, defaults: defaults)
        try assertOnePlantPlan(center)
        XCTAssertEqual(center.pending.count, center.days.count)
        plant.setInGarden(false)
        await Watering.scheduleAll(context: context, center: center, defaults: defaults)
        XCTAssertTrue(center.pending.isEmpty, "Nur im Herbar")
    }

    /// Drei Pflanzen: Wer gegossen ist, fällt aus der Mitteilung; die anderen bleiben, nie mehr als eine am Tag.
    func testWateringOnePlantKeepsTheOthers() async throws {
        let context = try memory(), defaults = try settings(), center = FakeCenter(.sure)
        defaults.set(true, forKey: Household.remindersKey)
        let plants = try (1...3).map { try specimen($0) }
        for plant in plants {
            plant.gardenSince = day(-10)
            plant.lastWatered = day(-5)
            context.insert(plant)
        }
        await Watering.scheduleAll(context: context, center: center, defaults: defaults)
        let first = try XCTUnwrap(center.pending[Watering.reminderIDs[0]])
        XCTAssertTrue(["P1", "P2", "P3"].allSatisfy { first.body.contains($0) }, first.body)
        Watering.markWatered(plants[1])
        await Watering.scheduleAll(context: context, center: center, defaults: defaults)
        let next = try XCTUnwrap(center.pending[Watering.reminderIDs[0]])
        XCTAssertTrue(next.body.contains("P1") && next.body.contains("P3"), next.body)
        XCTAssertFalse(next.body.contains("P2"), next.body)
        XCTAssertEqual(Set(center.pending.values.map { Calendar.current.startOfDay(for: $0.date) }).count, center.pending.count)
    }

    /// „Alle Daten löschen“: Speicher, Einstellungen, geplante und schon angezeigte Mitteilungen.
    func testEraseAllLeavesNothing() async throws {
        let context = try memory(), defaults = try settings(), center = FakeCenter(.sure)
        defaults.set(true, forKey: Household.remindersKey)
        defaults.set(18, forKey: Household.reminderHourKey)
        defaults.set(true, forKey: Household.wantedKey)
        let item = DoctorCase(number: 2, diagnosis: try demo(Diagnosis.self), photo: nil)
        context.insert(try specimen(1))
        context.insert(item)
        await Watering.refresh(context: context, center: center, defaults: defaults)
        XCTAssertFalse(center.pending.isEmpty)
        center.delivered = [Watering.reminderIDs[0], DoctorCase.reminderID(2)]
        Household.eraseAll(context: context, cases: [item], center: center, defaults: defaults)
        XCTAssertTrue(center.pending.isEmpty)
        XCTAssertTrue(center.delivered.isEmpty)
        XCTAssertEqual(try context.fetchCount(FetchDescriptor<Specimen>()), 0)
        XCTAssertEqual(try context.fetchCount(FetchDescriptor<DoctorCase>()), 0)
        for key in [Household.remindersKey, Household.reminderHourKey, Household.wantedKey] { XCTAssertNil(defaults.object(forKey: key), key) }
    }

    /// Lässt sich das Löschen nicht sichern, bleibt alles stehen: Pflanzen, Einstellungen und Mitteilungen.
    func testEraseAllThatFailsKeepsEverything() async throws {
        struct Full: Error {}
        let context = try memory(), defaults = try settings(), center = FakeCenter(.sure)
        defaults.set(true, forKey: Household.remindersKey)
        context.insert(try specimen(1))
        try context.save()
        await Watering.refresh(context: context, center: center, defaults: defaults)
        let planned = center.pending.count
        XCTAssertGreaterThan(planned, 0)
        let isGone = Household.eraseAll(context: context, cases: [], center: center, defaults: defaults, write: { _ in throw Full() })
        XCTAssertFalse(isGone)
        XCTAssertEqual(try context.fetch(FetchDescriptor<Specimen>()).map(\.number), [1])
        XCTAssertEqual(center.pending.count, planned)
        XCTAssertTrue(defaults.bool(forKey: Household.remindersKey))
    }

    /// K4: Fall anlegen, schließen, wieder öffnen, löschen: Die Nachkontrolle geht mit, auch die schon angezeigte.
    func testCaseLifeTakesItsReminderAlong() async throws {
        let center = FakeCenter(.sure), id = DoctorCase.reminderID(9)
        let item = DoctorCase(number: 9, diagnosis: try demo(Diagnosis.self), photo: nil)
        await Watering.scheduleRecheck(item, center: center)
        let planned = try XCTUnwrap(center.pending[id])
        XCTAssertEqual(Calendar.current.component(.hour, from: planned.date), 18)
        item.closedAt = .now
        await Watering.scheduleRecheck(item, center: center)
        XCTAssertNil(center.pending[id])
        item.closedAt = nil
        await Watering.scheduleRecheck(item, center: center)
        XCTAssertNotNil(center.pending[id])
        center.delivered = [id]
        Watering.cancelRecheck(number: 9, center: center)
        XCTAssertNil(center.pending[id])
        XCTAssertTrue(center.delivered.isEmpty)
        XCTAssertNil(Watering.plannedRecheck(for: item, now: day(60)), "Vergangenes wird nicht geplant")
    }

    // MARK: Speicher

    /// K8: „Zuletzt vor einer Woche gegossen“ heißt: heute fällig, und der Tag steht im Verlauf.
    func testLastWateredAtFirstSave() throws {
        let now = Calendar.current.date(from: DateComponents(year: 2026, month: 9, day: 20, hour: 10))!
        let plant = Specimen(number: 1, analysis: try demo(PlantID.self), photo: nil, inGarden: true, createdAt: now)
        XCTAssertEqual(Watering.daysUntilDue(plant, now: now, region: "AT"), 7)
        plant.begin(lastWatered: day(-7, from: now))
        XCTAssertEqual(Watering.daysUntilDue(plant, now: now, region: "AT"), 0)
        XCTAssertEqual(plant.careLog.map(\.kind), [.water])
        plant.begin(lastWatered: day(-3, from: now))
        XCTAssertEqual(Watering.daysUntilDue(plant, now: now, region: "AT"), 4)
        // R5: später aus dem Herbar in den Garten. Ein jüngerer Eintrag im Verlauf gilt weiter, nichts wird gelöscht.
        plant.setInGarden(false)
        plant.setInGarden(true, at: now)
        plant.begin(wateredDaysAgo: 7, now: now)
        XCTAssertEqual(Watering.daysUntilDue(plant, now: now, region: "AT"), 4)
        XCTAssertEqual(plant.careLog.count, 2)
        let other = Specimen(number: 2, analysis: try demo(PlantID.self), photo: nil, inGarden: false, createdAt: day(-90, from: now))
        other.setInGarden(true, at: now)
        other.begin(wateredDaysAgo: 3, now: now)
        XCTAssertEqual(Watering.daysUntilDue(other, now: now, region: "AT"), 4)
    }

    /// K9: Scheitert das Sichern, bleibt kein halber Eintrag zurück, und die Seite erfährt es.
    func testFailedSaveLeavesNothingBehind() throws {
        struct Full: Error {}
        let context = try memory()
        XCTAssertFalse(Keep.insert(try specimen(1), context: context) { _ in throw Full() })
        XCTAssertEqual(try context.fetchCount(FetchDescriptor<Specimen>()), 0)
        XCTAssertTrue(Keep.insert(try specimen(2), context: context))
        XCTAssertEqual(try context.fetch(FetchDescriptor<Specimen>()).map(\.number), [2])
    }

    private func storeURL() throws -> URL {
        let folder = FileManager.default.temporaryDirectory.appendingPathComponent(UUID().uuidString)
        try FileManager.default.createDirectory(at: folder, withIntermediateDirectories: true)
        addTeardownBlock { try? FileManager.default.removeItem(at: folder) }
        return folder.appendingPathComponent("test.store")
    }

    /// App schließen und wieder öffnen: Pflanze, Foto, Verlauf und Fall sind aus der echten Datei wieder da.
    func testStoreSurvivesReopening() throws {
        let url = try storeURL()
        func open() throws -> ModelContainer {
            try ModelContainer(for: Specimen.self, DoctorCase.self, configurations: ModelConfiguration(url: url))
        }
        do {
            let context = ModelContext(try open())
            let plant = try specimen(7)
            plant.photo = Data(repeating: 5, count: 300_000)
            plant.begin(lastWatered: day(-2))
            context.insert(plant)
            context.insert(DoctorCase(number: 8, diagnosis: try demo(Diagnosis.self), photo: Data([1])))
            try context.save()
        }
        let context = ModelContext(try open())
        let plant = try XCTUnwrap(context.fetch(FetchDescriptor<Specimen>()).first)
        XCTAssertEqual(plant.number, 7)
        XCTAssertEqual(plant.displayName, "P7")
        XCTAssertEqual(plant.photo?.count, 300_000)
        XCTAssertEqual(plant.careLog.count, 1)
        XCTAssertEqual(plant.analysis, try demo(PlantID.self))
        XCTAssertEqual(try context.fetch(FetchDescriptor<DoctorCase>()).map(\.number), [8])
    }

    /// Daten der Fassung vom 22.12.2026 bleiben nach dem Update erhalten.
    func testStoreOfDecember22Opens() throws {
        let url = try storeURL()
        let analysis = try JSONEncoder().encode(demo(PlantID.self))
        let diagnosis = try JSONEncoder().encode(demo(Diagnosis.self))
        do {
            let context = ModelContext(try ModelContainer(for: StoreOfDecember22.Specimen.self, StoreOfDecember22.DoctorCase.self,
                                                          configurations: ModelConfiguration(url: url)))
            let plant = StoreOfDecember22.Specimen()
            plant.number = 3
            plant.analysisData = analysis
            plant.inGarden = true
            plant.nickname = "Alt"
            plant.lastWatered = day(-1)
            plant.photo = Data([7, 7])
            let item = StoreOfDecember22.DoctorCase()
            item.number = 2
            item.diagnosisData = diagnosis
            item.followUpPhoto = Data([9])
            context.insert(plant)
            context.insert(item)
            try context.save()
        }
        let context = ModelContext(try ModelContainer(for: Specimen.self, DoctorCase.self, configurations: ModelConfiguration(url: url)))
        let plant = try XCTUnwrap(context.fetch(FetchDescriptor<Specimen>()).first)
        XCTAssertEqual(plant.displayName, "Alt")
        XCTAssertTrue(plant.inGarden)
        XCTAssertEqual(plant.photo, Data([7, 7]))
        XCTAssertEqual(plant.analysis?.botanicalName, "Monstera deliciosa")
        XCTAssertNotNil(Watering.daysUntilDue(plant))
        let item = try XCTUnwrap(context.fetch(FetchDescriptor<DoctorCase>()).first)
        XCTAssertEqual(item.followUps.map(\.photo), [Data([9])])
        XCTAssertNotNil(item.diagnosis)
    }

    // MARK: Auswertung und Zähler

    /// M5: Das Beispiel gibt es nur für automatische Bildschirmfotos.
    func testNoDemoForOwnPhoto() throws {
        let defaults = try settings()
        XCTAssertNil(AppRecipe.demoResult(defaults: defaults))
        defaults.set(true, forKey: "shotScan")
        XCTAssertNotNil(AppRecipe.demoResult(defaults: defaults))
        XCTAssertFalse(Keep.canSave(isDemo: true))
        XCTAssertTrue(Keep.canSave(isDemo: false))
        XCTAssertNotEqual(T("core.error.notConfigured"), "core.error.notConfigured")
    }

    private enum End: Equatable { case result, rejected, failed(AnalysisError) }

    /// Lässt ein eigenes Foto durch den echten Ablauf des Kerns laufen; liefert das Ende und die gezählten Gratis-Auswertungen.
    private func run<Output: Decodable>(_ type: Output.Type, config: ScanFlowConfig, answer: Data?, isExtra: Bool = false,
                                        isUsable: @escaping (Output) -> Bool, rejection: @escaping (Output) -> ScanRejection?) async throws -> (End?, Int) {
        let core = CoreServices(config: AppRecipe.config, paywall: AppRecipe.paywall, demoResult: answer)
        try XCTSkipIf(core.analysis.proxy.isConfigured, "Mit echter Adresse würde das Foto verschickt")
        core.giveAIConsent()
        let before = core.gate.freeScansUsed
        try XCTSkipIf(core.gate.freeScansLeft == 0 && !isExtra, "Gratis-Auswertungen in diesem Simulator schon verbraucht")
        var config = config
        config.checksPhotoQuality = false
        config.isFreeOfCharge = isExtra
        let photo = try XCTUnwrap(DemoGarden.photo("garden-0").flatMap(UIImage.init(data:)))
        var end: End?
        func finished(_ value: End) -> Text {
            end = value
            return Text(verbatim: "")
        }
        let flow = ScanFlowView<Output, Text>(
            config: config, presetImages: [photo], countsAsScan: isUsable, rejection: rejection,
            onFailure: { failure in
                switch failure.reason {
                case .analysis(let error): end = .failed(error)
                case .rejected: end = .rejected
                }
            },
            onClose: {}, result: { _ in finished(.result) }
        )
        let scene = try XCTUnwrap(UIApplication.shared.connectedScenes.compactMap { $0 as? UIWindowScene }.first)
        let window = UIWindow(windowScene: scene)
        window.rootViewController = UIHostingController(rootView: flow.environment(core).environment(\.theme, AppRecipe.theme))
        window.makeKeyAndVisible()
        defer { window.isHidden = true; window.rootViewController = nil }
        for _ in 0..<200 where end == nil { try await Task.sleep(for: .milliseconds(100)) }
        return (end, core.gate.freeScansUsed - before)
    }

    /// M5: Ohne Adresse des Auswertungsdienstes: ehrliche Meldung, kein fremdes Ergebnis, nichts gezählt, in beiden Abläufen.
    func testOwnPhotoWithoutServiceShowsNoResult() async throws {
        let answer = AppRecipe.demoResult(defaults: try settings())
        let plant = try await run(PlantID.self, config: AppRecipe.scanConfig(answers: OnboardingAnswers()), answer: answer,
                                  isUsable: { $0.isUsable }, rejection: { $0.rejection })
        XCTAssertEqual(plant.0, .failed(.notConfigured))
        XCTAssertEqual(plant.1, 0)
        let doctor = try await run(Diagnosis.self, config: AppRecipe.doctorConfig(answers: OnboardingAnswers()), answer: answer,
                                   isUsable: { $0.isUsable }, rejection: { $0.rejection })
        XCTAssertEqual(doctor.0, .failed(.notConfigured))
        XCTAssertEqual(doctor.1, 0)
    }

    /// Gezählt wird nur eine brauchbare Bestimmung: kein Pilz, kein ergänztes Foto.
    func testOnlyUsableResultsCount() async throws {
        let config = AppRecipe.scanConfig(answers: OnboardingAnswers())
        let good = try JSONEncoder().encode(demo(PlantID.self))
        let fungus = Data(#"{"is_plant": false, "is_fungus": true, "common_name": ""}"#.utf8)
        func run(_ answer: Data, extra: Bool = false) async throws -> (End?, Int) {
            try await self.run(PlantID.self, config: config, answer: answer, isExtra: extra, isUsable: { $0.isUsable }, rejection: { $0.rejection })
        }
        let rejected = try await run(fungus)
        XCTAssertEqual(rejected.0, .rejected)
        XCTAssertEqual(rejected.1, 0)
        let extra = try await run(good, extra: true)
        XCTAssertEqual(extra.0, .result)
        XCTAssertEqual(extra.1, 0)
        let counted = try await run(good)
        XCTAssertEqual(counted.0, .result)
        XCTAssertEqual(counted.1, 1)
    }

    // MARK: Dateien und Texte

    /// M6: Datenschutz-Datei nennt den Grund für Datei-Zeitstempel (Zwischenspeicher der Ergebnisse).
    func testPrivacyFileNamesFileTimestamps() throws {
        let url = try XCTUnwrap(Bundle.main.url(forResource: "PrivacyInfo", withExtension: "xcprivacy"))
        let plist = try XCTUnwrap(PropertyListSerialization.propertyList(from: Data(contentsOf: url), format: nil) as? [String: Any])
        let entries = try XCTUnwrap(plist["NSPrivacyAccessedAPITypes"] as? [[String: Any]])
        let stamp = entries.first { $0["NSPrivacyAccessedAPIType"] as? String == "NSPrivacyAccessedAPICategoryFileTimestamp" }
        XCTAssertEqual(stamp?["NSPrivacyAccessedAPITypeReasons"] as? [String], ["C617.1"])
        // Mit jeder Auswertung geht eine zufällige Geräte-Kennung mit (Schutz vor Missbrauch): nicht verknüpft, kein Verfolgen.
        let collected = try XCTUnwrap(plist["NSPrivacyCollectedDataTypes"] as? [[String: Any]])
        let device = try XCTUnwrap(collected.first { $0["NSPrivacyCollectedDataType"] as? String == "NSPrivacyCollectedDataTypeDeviceID" })
        XCTAssertEqual(device["NSPrivacyCollectedDataTypeLinked"] as? Bool, false)
        XCTAssertEqual(device["NSPrivacyCollectedDataTypeTracking"] as? Bool, false)
    }

    /// K5: Der Lichtmesser benennt Stufe 2 und 3 wie die Skala der KI (2 ohne, 3 mit etwas direkter Sonne).
    func testLightScaleNamesMatch() throws {
        let german = try XCTUnwrap(Bundle.main.path(forResource: "de", ofType: "lproj").flatMap(Bundle.init(path:)))
        XCTAssertEqual(german.localizedString(forKey: "light.level.2", value: nil, table: nil), "Hell, ohne direkte Sonne")
        XCTAssertEqual(german.localizedString(forKey: "light.level.3", value: nil, table: nil), "Hell, etwas direkte Sonne")
        for code in PlantLanguage.options.map(\.id) {
            let bundle = try XCTUnwrap(Bundle.main.path(forResource: code, ofType: "lproj").flatMap(Bundle.init(path:)))
            let names = (0...4).map { bundle.localizedString(forKey: "light.level.\($0)", value: nil, table: nil) }
            XCTAssertEqual(Set(names).count, 5, code)
        }
    }

    /// Der Wochenstreifen sagt VoiceOver, was an welchem Tag ansteht.
    func testWeekStripSpeaksMarks() {
        var marks = Array(repeating: Watering.DayMark(), count: 7)
        marks[0].watered = true
        marks[3].waterDue = true
        let days = Watering.weekDays()
        let text = WeekStrip.spoken(name: "Farn", marks: marks, days: days)
        XCTAssertTrue(text.hasPrefix("Farn. "))
        XCTAssertTrue(text.contains(T("week.legend.watered") + ": "))
        XCTAssertTrue(text.contains(T("week.legend.due") + ": "))
        XCTAssertFalse(text.contains(T("week.legend.fertilize") + ": "))
        XCTAssertEqual(WeekStrip.spoken(name: "Farn", marks: Array(repeating: Watering.DayMark(), count: 7), days: days), "Farn")
    }
}
