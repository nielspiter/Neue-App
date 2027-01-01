import PhotoCore
import SwiftData
import SwiftUI
import UIKit
import XCTest
@testable import Farbsaison

/// Nachprüfung, Lauf 1: Typ und Begründung gehören zusammen, Widerspruch zählt, nichts Fremdes und kein Beispiel im Verlauf.
@MainActor
final class FarbsaisonLauf1Tests: XCTestCase {
    private var container: ModelContainer!
    private var context: ModelContext { container.mainContext }

    override func setUp() async throws {
        container = try ModelContainer(for: TypeReading.self, CheckedItem.self, configurations: ModelConfiguration(isStoredInMemoryOnly: true))
    }

    private func analysis(_ type: SeasonType, neighbour: SeasonType? = nil, why: String = "", difference: String = "", ai: String = "low") -> ColorAnalysis {
        var value = ColorAnalysis.example
        value.subtype = type.rawValue
        value.runnerUp = neighbour?.rawValue ?? "none"
        value.runnerUpDifference = difference
        value.why = why
        value.confidence = ai
        return value
    }

    private func all() throws -> [TypeReading] {
        try context.fetch(FetchDescriptor<TypeReading>(sortBy: [SortDescriptor(\.date, order: .reverse)]))
    }

    /// Ein Selfie, wie es die App aufnimmt, `back` Tage zurück.
    @discardableResult
    private func shoot(_ value: ColorAnalysis, back: Int, picture: String? = nil) throws -> SelfieLog.Entry {
        let name = picture ?? UUID().uuidString
        let entry = try XCTUnwrap(SelfieLog.record(value, photoHash: name + "+", imageHash: name, readings: try all(), context: context))
        if entry.isNew { entry.reading.date = try XCTUnwrap(Calendar.current.date(byAdding: .day, value: -back, to: .now)) }
        try context.save()
        return entry
    }

    /// Verlauf aus lauter Tagen; der letzte Eintrag ist heute.
    private func history(_ types: [SeasonType], ai: String = "low") throws -> [TypeReading] {
        for (index, type) in types.enumerated() { try shoot(analysis(type, ai: ai), back: types.count - 1 - index) }
        return try all()
    }

    private func inEveryLanguage(_ check: (String) throws -> Void) rethrows {
        let before = UserDefaults.standard.string(forKey: SeasonLanguage.key)
        defer {
            if let before { UserDefaults.standard.set(before, forKey: SeasonLanguage.key) } else { UserDefaults.standard.removeObject(forKey: SeasonLanguage.key) }
            SeasonLanguage.applyToCore()
        }
        for option in SeasonLanguage.options {
            UserDefaults.standard.set(option.id, forKey: SeasonLanguage.key)
            SeasonLanguage.applyToCore()
            try check(option.id)
        }
    }

    // MARK: M1 – Typ, Begründung, Nachbar und Anprobe gehören zusammen

    func testDeviatingSelfieKeepsTypeAndOffersTheOther() throws {
        try shoot(analysis(.softAutumn, neighbour: .warmAutumn, difference: "Herbst gegen Warm"), back: 3)
        let new = try shoot(analysis(.softSummer, neighbour: .softAutumn, difference: "Sommer gegen Herbst"), back: 0)
        let readings = try all()
        XCTAssertEqual(readings.first?.type, .softAutumn, "Der Typ wechselt nie still.")
        XCTAssertEqual(new.reading.detected, .softSummer)
        XCTAssertTrue(ColorInsights.validEntry(new.reading, in: readings) === new.reading)
        let other = try XCTUnwrap(ColorInsights.companion(readings))
        XCTAssertEqual(other.type, .softSummer)
        XCTAssertTrue(other.isRecent)
        XCTAssertEqual(other.difference, "Sommer gegen Herbst")
    }

    /// Ist der Nachbar des abweichenden Selfies ein dritter Typ, gehört sein Satz nicht zum gültigen Typ.
    func testDifferenceOfAThirdTypeIsNotShown() throws {
        try shoot(analysis(.softAutumn, neighbour: .warmAutumn, difference: "Herbst gegen Warm"), back: 3)
        try shoot(analysis(.softSummer, neighbour: .coolSummer, difference: "Sommer gegen Kühl"), back: 0)
        XCTAssertEqual(ColorInsights.companion(try all())?.type, .softSummer)
        XCTAssertEqual(ColorInsights.companion(try all())?.difference, "")
        // Bestätigt ein neues Selfie wieder den gültigen Typ, gilt dessen eigener Nachbar.
        try shoot(analysis(.softAutumn, neighbour: .deepAutumn, difference: "Herbst gegen Dunkel"), back: 0)
        let last = try XCTUnwrap(ColorInsights.companion(try all()))
        XCTAssertEqual(last, ColorInsights.Companion(type: .deepAutumn, difference: "Herbst gegen Dunkel", isRecent: false))
    }

    func testCompanionIsNeverTheValidType() throws {
        for valid in SeasonType.allCases {
            for shown in SeasonType.allCases {
                try all().forEach { context.delete($0) }
                try shoot(analysis(valid, neighbour: shown), back: 1)
                try shoot(analysis(shown, neighbour: valid), back: 0)
                XCTAssertNotEqual(ColorInsights.companion(try all())?.type, valid)
            }
        }
    }

    func testOldKnownPhotoDoesNotDecideTheValidType() throws {
        let old = try shoot(analysis(.softAutumn), back: 5, picture: "alt")
        let manual = TypeReading(manual: .deepWinter)
        context.insert(manual)
        try context.save()
        let again = try shoot(analysis(.softAutumn), back: 0, picture: "alt")
        XCTAssertFalse(again.isNew)
        XCTAssertNotNil(again.stored)
        XCTAssertTrue(again.reading === old.reading)
        XCTAssertTrue(ColorInsights.validEntry(again.reading, in: try all()) === manual)
        XCTAssertEqual(try all().count, 2)
    }

    func testDeviationIsSaidWithBothNamesInEveryLanguage() {
        inEveryLanguage { language in
            let kept = SeasonType.softAutumn.title
            XCTAssertTrue(T("differs.lead", kept).contains(kept), language)
            XCTAssertTrue(T("reading.stays", kept).contains(kept), language)
            XCTAssertTrue(T("neighbour.recent", kept).contains(kept), language)
            let text = ColorInsights.Majority(type: .softSummer, days: 4, total: 5).text
            XCTAssertTrue(text.contains(SeasonType.softSummer.title) && text.contains("4") && text.contains("5"), "\(language): \(text)")
            for key in ["next.settle", "next.settle.d", "majority.title", "other.title", "other.sub", "other.start", "other.seen", "other.seen.sub",
                        "other.remove", "other.remove.sub", "other.removed.sub", "service.title", "service.text", "dark.title", "dark.tip"] {
                XCTAssertNotEqual(SeasonLanguage.bundle.localizedString(forKey: key, value: nil, table: nil), key, "\(language): \(key)")
            }
        }
    }

    // MARK: M2 – Sicherheit aus Zustimmung und Widerspruch

    func testContradictionLowersCertainty() throws {
        let a = SeasonType.softAutumn, s = SeasonType.softSummer
        var readings = try history([a, s, a, s, a, s])
        XCTAssertEqual(ColorInsights.currentCertainty(readings), .low)
        XCTAssertTrue(ColorInsights.isContested(readings))
        XCTAssertEqual(ColorInsights.status(readings), T("status.mixed", 3, 6, Certainty.low.title))
        XCTAssertFalse(ColorInsights.needsOneMoreDay(readings), "Die Bezahlseite verspricht hier nichts.")
        XCTAssertNil(ColorInsights.majority(readings))

        try readings.forEach { context.delete($0) }
        readings = try history([a, a, a, s, s, s, s, s])
        XCTAssertEqual(readings.first?.type, a)
        XCTAssertEqual(ColorInsights.currentCertainty(readings), .low)
        XCTAssertEqual(ColorInsights.majority(readings), ColorInsights.Majority(type: s, days: 5, total: 8))
    }

    func testClearMajorityIsOfferedButNeverTaken() throws {
        let readings = try history([.softAutumn, .softSummer, .softSummer, .softSummer, .softSummer])
        XCTAssertEqual(readings.first?.type, .softAutumn)
        XCTAssertEqual(ColorInsights.majority(readings), ColorInsights.Majority(type: .softSummer, days: 4, total: 5))
        // Erst der eigene Entschluss wechselt; danach passt auch die Sicherheit.
        try XCTUnwrap(readings.first).choose(.softSummer)
        XCTAssertEqual(ColorInsights.currentCertainty(readings), .high)
        XCTAssertNil(ColorInsights.majority(readings))
    }

    func testContestedTypeAsksToSettle() {
        XCTAssertEqual(ColorInsights.nextStep(confirmations: 3, hasPhoto: true, isContested: true), .settle)
        XCTAssertEqual(ColorInsights.nextStep(confirmations: 3, hasPhoto: true, isContested: false), .colors)
    }

    /// Jede Folge aus drei Typen bis acht Tage (9.840 Folgen), dazu jede KI-Sicherheit.
    func testEverySequenceUpToEightSelfies() {
        let types: [SeasonType] = [.softAutumn, .softSummer, .deepWinter]
        let days = (0..<8).map { Date(timeIntervalSince1970: Double($0) * 86_400) }
        var checked = 0
        for length in 1...8 {
            var total = 1
            for _ in 0..<length { total *= 3 }
            for code in 0..<total {
                var rest = code
                var sequence: [SeasonType] = []
                for _ in 0..<length { sequence.append(types[rest % 3]); rest /= 3 }
                let tally = SelfieTally(sequence.enumerated().map { SelfieTally.Shot(day: days[$0.offset], picture: "\($0.offset)", type: $0.element) })
                let type = sequence[0]
                let own = sequence.filter { $0 == type }.count
                let against = length - own
                checked += 1
                for ai in ["low", "medium", "high"] {
                    let certainty = tally.certainty(type, ai: ai)
                    if certainty == .high {
                        XCTAssertGreaterThanOrEqual(own, 2)
                        XCTAssertLessThanOrEqual(against * 4, length, "hoch höchstens bei einem Viertel dagegen")
                    }
                    if against >= own { XCTAssertEqual(certainty, .low) }
                    if own >= 3, against * 3 <= own { XCTAssertEqual(certainty, .high) }
                    if tally.needsOneMoreDay(type, ai: ai) {
                        // Das Versprechen „noch ein Tag“ stimmt immer.
                        XCTAssertGreaterThanOrEqual(own + 1, 3)
                        XCTAssertLessThanOrEqual(against * 3, own + 1)
                    }
                }
                if let other = tally.majority(over: type) {
                    let theirs = sequence.filter { $0 == other }.count
                    XCTAssertGreaterThan(theirs, own)
                    XCTAssertGreaterThanOrEqual(theirs, 2)
                    XCTAssertGreaterThanOrEqual(theirs * 5, length * 3)
                    XCTAssertEqual(tally.certainty(type, ai: "high"), .low)
                }
            }
        }
        XCTAssertEqual(checked, 9_840)
    }

    func testBothTypesOnOneDayCountForAndAgainst() {
        let day = Date(timeIntervalSince1970: 0)
        let shots = [SelfieTally.Shot(day: day, picture: "1", type: .softAutumn), SelfieTally.Shot(day: day, picture: "2", type: .softSummer),
                     SelfieTally.Shot(day: day.addingTimeInterval(86_400), picture: "3", type: .softAutumn)]
        let tally = SelfieTally(shots)
        XCTAssertEqual(tally.total, 2)
        XCTAssertEqual(tally.count(.softAutumn), 2)
        XCTAssertEqual(tally.mixed(.softAutumn), 1)
        XCTAssertEqual(tally.certainty(.softAutumn, ai: "high"), .medium)
    }

    // MARK: M3 – ohne Dienst kein Beispiel als eigener Typ

    private func withoutShot(_ body: () async throws -> Void) async rethrows {
        let defaults = UserDefaults.standard
        let keys = ["shotScan", "shotStage", "shotNoService", "shotDiffers"]
        let before = keys.map { defaults.object(forKey: $0) }
        keys.forEach { defaults.removeObject(forKey: $0) }
        defer { for (key, value) in zip(keys, before) { defaults.set(value, forKey: key) } }
        try await body()
    }

    func testExampleOnlyForScreenshots() async throws {
        try await withoutShot {
            XCTAssertNil(ScreenshotSupport.scanResult)
            UserDefaults.standard.set(true, forKey: "shotScan")
            XCTAssertNil(ScreenshotSupport.scanResult)
            UserDefaults.standard.set("2", forKey: "shotStage")
            let data = try XCTUnwrap(ScreenshotSupport.scanResult)
            XCTAssertEqual(try JSONDecoder().decode(ColorAnalysis.self, from: data).type, .softAutumn)
            UserDefaults.standard.set(true, forKey: "shotDiffers")
            let other = try JSONDecoder().decode(ColorAnalysis.self, from: XCTUnwrap(ScreenshotSupport.scanResult))
            XCTAssertEqual(other.type, .softSummer)
            XCTAssertEqual(other.why, T("demo.cool.why"))
            UserDefaults.standard.set(true, forKey: "shotNoService")
            XCTAssertNil(ScreenshotSupport.scanResult)
        }
    }

    func testMissingServiceIsSaidPlainlyInEveryLanguage() {
        inEveryLanguage { language in
            XCTAssertNotEqual(T("service.missing"), "service.missing", language)
            XCTAssertEqual(AnalysisError.notConfigured.errorDescription, T("service.missing"), language)
        }
    }

    /// Der ganze Ablauf mit einem Foto: Meldung statt Ergebnis, kein Gratis-Selfie verbraucht, nichts gespeichert.
    func testScanWithoutServiceCountsAndSavesNothing() async throws {
        guard let scene = UIApplication.shared.connectedScenes.compactMap({ $0 as? UIWindowScene }).first else {
            throw XCTSkip("Kein Fenster in diesem Testlauf")
        }
        let photo = try XCTUnwrap(UIImage(named: "person-1"))
        try await withoutShot {
            let base = AppRecipe.config
            let config = AppConfig(id: base.id, displayName: base.displayName, theme: base.theme, freeScans: 50, subscriptions: base.subscriptions,
                                   legal: base.legal, proxy: ProxyConfig(baseURL: nil, sharedSecret: ""), texts: base.texts)
            let core = CoreServices(config: config, paywall: AppRecipe.paywall, demoResult: ScreenshotSupport.scanResult)
            let hadConsent = core.hasAIConsent
            core.giveAIConsent()
            defer { if !hadConsent { core.withdrawAIConsent() } }
            let used = core.gate.freeScansUsed
            let failed = expectation(description: "Fehler gemeldet")
            failed.assertForOverFulfill = false
            var reason: ScanFailure.Reason?
            var asked = false
            var flowConfig = AppRecipe.faceScan()
            // Hier geht es um den Dienst, nicht um die Güte des Fotos.
            flowConfig.checksPhotoQuality = false
            let flow = ScanFlowView<ColorAnalysis, Text>(
                config: flowConfig, presetImages: [photo],
                countsAsScan: { _ in asked = true; return true },
                onFailure: { failure in
                    reason = failure.reason
                    failed.fulfill()
                },
                onClose: {}
            ) { _ in Text("Ergebnis") }
            let window = UIWindow(windowScene: scene)
            window.rootViewController = UIHostingController(rootView: flow.environment(core).environment(\.theme, base.theme))
            window.isHidden = false
            defer { window.isHidden = true }
            await fulfillment(of: [failed], timeout: 20)
            XCTAssertEqual(reason, .analysis(.notConfigured))
            XCTAssertFalse(asked)
            XCTAssertEqual(core.gate.freeScansUsed, used)
            XCTAssertTrue(try all().isEmpty)
        }
    }

    // MARK: M4 – Datenschutz-Datei

    func testPrivacyFileNamesWhatIsSentAndRead() throws {
        let url = try XCTUnwrap(Bundle.main.url(forResource: "PrivacyInfo", withExtension: "xcprivacy"))
        let file = try XCTUnwrap(PropertyListSerialization.propertyList(from: Data(contentsOf: url), format: nil) as? [String: Any])
        let collected = try XCTUnwrap(file["NSPrivacyCollectedDataTypes"] as? [[String: Any]])
        XCTAssertEqual(Set(collected.compactMap { $0["NSPrivacyCollectedDataType"] as? String }),
                       ["NSPrivacyCollectedDataTypePhotosorVideos", "NSPrivacyCollectedDataTypeOtherUserContent", "NSPrivacyCollectedDataTypeDeviceID"])
        for item in collected {
            XCTAssertEqual(item["NSPrivacyCollectedDataTypeTracking"] as? Bool, false)
            XCTAssertEqual(item["NSPrivacyCollectedDataTypeLinked"] as? Bool, false)
            XCTAssertEqual(item["NSPrivacyCollectedDataTypePurposes"] as? [String], ["NSPrivacyCollectedDataTypePurposeAppFunctionality"])
        }
        let apis = try XCTUnwrap(file["NSPrivacyAccessedAPITypes"] as? [[String: Any]])
        XCTAssertEqual(Set(apis.flatMap { $0["NSPrivacyAccessedAPITypeReasons"] as? [String] ?? [] }), ["CA92.1", "1C8F.1", "C617.1"])
    }

    // MARK: K1 – zweite Person

    func testRemovingASelfieRestoresEverything() throws {
        for shown in [SeasonType.softAutumn, .deepWinter] {
            try all().forEach { context.delete($0) }
            let mine = try shoot(analysis(.softAutumn, ai: "high"), back: 4)
            mine.reading.photo = Data([7])
            let before = ColorInsights.status(try all())
            let friend = try shoot(analysis(shown, ai: "high"), back: 0)
            SelfieLog.remove(friend, selfie: Data([9]), readings: try all(), context: context)
            let left = try all()
            XCTAssertEqual(left.count, 1)
            XCTAssertEqual(left.first?.type, .softAutumn)
            XCTAssertEqual(ColorInsights.confirmations(left, for: .softAutumn), 1)
            XCTAssertEqual(ColorInsights.status(left), before)
            XCTAssertEqual(left.first?.photo, Data([7]))
        }
    }

    /// Auch wenn vor dem Herausnehmen schon gewechselt wurde, gilt danach wieder der eigene Typ.
    func testRemovingAfterSwitchingRestoresTheOwnType() throws {
        try shoot(analysis(.softAutumn), back: 4)
        let friend = try shoot(analysis(.deepWinter), back: 0)
        friend.reading.choose(.deepWinter)
        SelfieLog.remove(friend, selfie: nil, readings: try all(), context: context)
        XCTAssertEqual(try all().first?.type, .softAutumn)
        XCTAssertEqual(try all().first?.detected, .softAutumn)
    }

    func testRemovedSelfieTakesItsOwnPhotoAlong() throws {
        try shoot(analysis(.softAutumn), back: 4)
        let friend = try shoot(analysis(.softAutumn), back: 0)
        friend.reading.photo = Data([9])
        SelfieLog.remove(friend, selfie: Data([9]), readings: try all(), context: context)
        XCTAssertNil(try all().first?.photo)
    }

    func testOwnAnswersStayOutOfAnotherPersonsSelfie() {
        let before = OnboardingStore.load()
        defer { SelfHints(answers: before).store() }
        SelfHints(hair: .red, dyed: .natural).store()
        XCTAssertNotNil(AppRecipe.scanContext(forOther: false)["hints"])
        XCTAssertNil(AppRecipe.scanContext(forOther: true)["hints"])
        XCTAssertNotNil(AppRecipe.scanContext(forOther: true)["answer_language"])
    }

    // MARK: K2 bis K8

    func testNoUnprovenPromiseAboutSkinTones() {
        let promises = ["hautton", "skin tone", "carnation", "tono de piel", "tonalità", "tom de pele", "huidtint", "karnacj", "odcienia skóry"]
        inEveryLanguage { language in
            let text = T("intro.examples").lowercased()
            for promise in promises { XCTAssertFalse(text.contains(promise), "\(language): \(text)") }
        }
    }

    func testSpanishQuestionDoesNotAskForLighterSkin() {
        inEveryLanguage { language in
            guard language == "es" else { return }
            XCTAssertFalse(T("test.question").contains("más clara"))
            XCTAssertTrue(T("test.question").contains("fresca"))
        }
    }

    func testCountryAndIdentifierAreNamed() {
        let country = ["de": "Land", "en": "country", "fr": "pays", "es": "país", "it": "Paese", "pt": "país", "nl": "land", "pl": "kraj"]
        let random = ["de": "zufällige", "en": "random", "fr": "aléatoire", "es": "aleatorio", "it": "casuale", "pt": "aleatório", "nl": "willekeurig", "pl": "losowy"]
        inEveryLanguage { language in
            for key in ["privacy.long", "consent.what.lead"] {
                XCTAssertTrue(T(key).contains(country[language] ?? "?"), "\(language): \(key)")
                XCTAssertTrue(T(key).contains(random[language] ?? "?"), "\(language): \(key)")
            }
            XCTAssertTrue(T("delete.message").contains(random[language] ?? "?"), language)
        }
    }

    func testMetalFollowsTheSeason() {
        for type in SeasonType.allCases {
            XCTAssertEqual(type.metal, T("season.\(type.season.rawValue).metal"))
            XCTAssertNotEqual(type.metal, "season.\(type.season.rawValue).metal")
        }
    }

    func testCorrectingHairKeepsTheChosenType() throws {
        try shoot(analysis(.softAutumn), back: 4)
        let new = try shoot(analysis(.softSummer), back: 0, picture: "bild")
        new.reading.choose(.softSummer)
        // Dasselbe Foto mit berichtigter Haarfarbe zeigt wieder Sanfter Sommer: Die Wahl bleibt.
        let again = try XCTUnwrap(SelfieLog.record(analysis(.softSummer), photoHash: "bild+rot", imageHash: "bild", readings: try all(), context: context))
        XCTAssertFalse(again.isNew)
        XCTAssertEqual(try all().count, 2)
        XCTAssertEqual(try all().first?.type, .softSummer)
        // Und auch ein drittes Ergebnis wechselt nicht still.
        _ = SelfieLog.record(analysis(.coolSummer), photoHash: "bild+blond", imageHash: "bild", readings: try all(), context: context)
        XCTAssertEqual(try all().first?.type, .softSummer)
        XCTAssertEqual(try all().first?.detected, .coolSummer)
    }

    /// Haarfarbe berichtigt, Auswertung abgebrochen: Das alte Ergebnis bleibt unter den alten Angaben, die spätere Berichtigung zählt.
    func testCancelledCorrectionDoesNotBlockTheNextOne() throws {
        let first = try shoot(analysis(.softSummer), back: 0, picture: "bild")
        let back = try XCTUnwrap(SelfieLog.record(analysis(.softSummer), photoHash: "bild+rot", imageHash: "bild", readings: try all(), context: context))
        XCTAssertTrue(back.reading === first.reading)
        XCTAssertNil(back.stored)
        XCTAssertEqual(first.reading.photoHash, "bild+")
        let again = try XCTUnwrap(SelfieLog.record(analysis(.softAutumn), photoHash: "bild+rot", imageHash: "bild", readings: try all(), context: context))
        XCTAssertNil(again.stored)
        XCTAssertEqual(try all().count, 1)
        XCTAssertEqual(try all().first?.detected, .softAutumn)
        XCTAssertEqual(try all().first?.photoHash, "bild+rot")
    }

    func testFirstSelfieFollowsItsCorrection() throws {
        try shoot(analysis(.softSummer), back: 0, picture: "bild")
        _ = SelfieLog.record(analysis(.softAutumn), photoHash: "bild+rot", imageHash: "bild", readings: try all(), context: context)
        XCTAssertEqual(try all().first?.type, .softAutumn)
    }

    func testSwitchingKeepOnAndOffLosesNoPhoto() throws {
        let old = try shoot(analysis(.softAutumn), back: 4).reading
        old.photo = Data([7])
        let new = try shoot(analysis(.softAutumn), back: 0).reading
        SelfieLog.keep(false, wasKept: false, photo: Data([9]), on: new, readings: try all(), context: context)
        XCTAssertEqual(old.photo, Data([7]))
        XCTAssertNil(new.photo)
        // Ohne lesbares neues Foto bleibt das alte ebenfalls.
        SelfieLog.keep(true, wasKept: false, photo: nil, on: new, readings: try all(), context: context)
        XCTAssertEqual(old.photo, Data([7]))
        SelfieLog.keep(true, wasKept: false, photo: Data([9]), on: new, readings: try all(), context: context)
        XCTAssertNil(old.photo)
        XCTAssertEqual(new.photo, Data([9]))
    }

    // MARK: Funktion FM1 bis FM3 (28.12.)

    /// Ein Selfie startet die Auswertung; das Handgelenk bleibt möglich, und ein Tipp nennt den Knopf der Kamera dafür.
    func testOneSelfieStartsTheAnalysisAndTheWristStaysPossible() {
        let config = AppRecipe.faceScan()
        XCTAssertTrue(config.autoAnalyzeAfterFirstShot)
        XCTAssertEqual(config.extraShots.count, 1)
        XCTAssertTrue(config.checksPhotoQuality)
        XCTAssertFalse(config.isFreeOfCharge)
        // So heißt der Knopf im Kern (`capture.moreShots`).
        let button = ["de": "Weitere Fotos", "en": "More photos", "fr": "Autres photos", "es": "Más fotos", "it": "Altre foto",
                      "pt": "Mais fotografias", "nl": "Meer foto's", "pl": "Więcej zdjęć"]
        inEveryLanguage { language in
            XCTAssertTrue(AppRecipe.faceScan().tips.contains(T("scan.face.tip.4")), language)
            XCTAssertTrue(T("scan.face.tip.4").contains(button[language] ?? "fehlt"), language)
        }
    }

    /// Der Licht-Check kommt vor dem ersten Selfie und wieder nach einem abgelehnten Foto, sonst nicht.
    func testLightCheckOnlyFirstAndAfterARejectedPhoto() throws {
        let name = "farbsaison.test.light"
        let defaults = try XCTUnwrap(UserDefaults(suiteName: name))
        defaults.removePersistentDomain(forName: name)
        defer { defaults.removePersistentDomain(forName: name) }
        XCTAssertTrue(LightHint.isDue(defaults), "erstes Selfie")
        LightHint.markSeen(defaults)
        XCTAssertFalse(LightHint.isDue(defaults), "zweites Selfie: direkt in die Kamera")
        XCTAssertTrue(LightHint.counts(analysis(.softAutumn), defaults))
        XCTAssertFalse(LightHint.isDue(defaults), "brauchbares Selfie ändert nichts")
        var dark = analysis(.softAutumn)
        dark.lighting = "poor"
        XCTAssertFalse(LightHint.counts(dark, defaults), "zählt weiter nicht")
        XCTAssertTrue(LightHint.isDue(defaults), "nach Ablehnung wieder")
        LightHint.markSeen(defaults)
        var nobody = analysis(.softAutumn)
        nobody.faceFound = false
        XCTAssertFalse(LightHint.counts(nobody, defaults))
        XCTAssertTrue(LightHint.isDue(defaults))
        XCTAssertTrue(LocalData.keys.contains(LightHint.key), "Alle Daten löschen vergisst es auch")
        XCTAssertNotNil(AppRecipe.faceScan().onPhotoIssue, "zu dunkel oder unscharf auf dem iPhone")
    }

    /// „Für jemand anderen“ ist auch ohne Licht-Blatt ein Antippen entfernt, und das Einverständnis steht dann in der Kamera.
    func testSomeoneElseCanBeChosenInTheCamera() {
        var toggled = 0
        let own = AppRecipe.faceScan(forOther: false) { toggled += 1 }
        XCTAssertEqual(own.alternateEntries.map(\.title), [T("scan.other")])
        own.alternateEntries.first?.action()
        XCTAssertEqual(toggled, 1)
        let other = AppRecipe.faceScan(forOther: true) { toggled += 1 }
        XCTAssertEqual(other.alternateEntries.map(\.title), [T("scan.other.on")])
        XCTAssertEqual(Set(other.tips), [T("scan.other.tip")])
        XCTAssertEqual(other.tips.count, own.tips.count, "sonst greift die laufende Kamera ins Leere")
        XCTAssertNil(other.context()["hints"], "eigene Angaben gehen nicht mit")
        inEveryLanguage { language in XCTAssertTrue(T("scan.other.tip").contains("16"), language) }
    }

    /// „Zum ersten Selfie“ auf der Plan-Seite geht denselben Weg wie jeder Selfie-Knopf: erst Dienst, dann Zähler, dann Licht.
    func testPlanLeadsToTheFirstSelfieThroughAllChecks() throws {
        let file = URL(fileURLWithPath: #filePath).deletingLastPathComponent().deletingLastPathComponent().appendingPathComponent("Sources/Views/RootView.swift")
        let text = try String(contentsOf: file, encoding: .utf8)
        func part(from start: String, to end: String) throws -> Substring {
            let found = try XCTUnwrap(text.range(of: start), start)
            let rest = text[found.upperBound...]
            return rest[..<(rest.range(of: end)?.lowerBound ?? rest.endIndex)]
        }
        XCTAssertTrue(try part(from: "PlanView(answers: answers) {", to: "default:").contains("core.wantsImmediateScan = true"))
        XCTAssertTrue(try part(from: "onChange(of: core.wantsImmediateScan", to: "private var scanFlow").contains("startScan()"))
        let start = try part(from: "private func startScan() {", to: "extension SeasonType")
        let service = try XCTUnwrap(start.range(of: "isConfigured")).lowerBound
        let gate = try XCTUnwrap(start.range(of: "canScan")).lowerBound
        let light = try XCTUnwrap(start.range(of: "LightHint.isDue()")).lowerBound
        let camera = try XCTUnwrap(start.range(of: "showScan = true")).lowerBound
        XCTAssertTrue(service < gate && gate < light && light < camera)
        inEveryLanguage { language in XCTAssertTrue(T("plan.continue").lowercased().contains("selfie"), language) }
    }

    func testDarkPhotoHintFitsASelfie() {
        inEveryLanguage { language in
            XCTAssertEqual(AppRecipe.coreTexts["quality.dark.title"], T("dark.title"), language)
            XCTAssertEqual(AppRecipe.coreTexts["quality.dark.tip"], T("dark.tip"), language)
        }
    }
}
