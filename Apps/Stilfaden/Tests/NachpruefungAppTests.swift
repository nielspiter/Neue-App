import XCTest
import SwiftData
import PhotoCore
@testable import Stilfaden

/// Mängel der Nachprüfung vom 28.12.2026, der Teil mit Speicher, Texten, Anfragen und Bau.
@MainActor
final class NachpruefungAppTests: XCTestCase {
    private let day: TimeInterval = 86_400

    private func container() throws -> ModelContainer {
        try ModelContainer(for: Garment.self, Look.self, WearEvent.self, configurations: ModelConfiguration(isStoredInMemoryOnly: true))
    }

    private func store(_ name: String) throws -> UserDefaults {
        let defaults = try XCTUnwrap(UserDefaults(suiteName: "stilfaden.tests." + name))
        defaults.removePersistentDomain(forName: "stilfaden.tests." + name)
        return defaults
    }

    private func badges() -> BadgeStore { BadgeStore(badges: [], storageKey: "stilfaden.tests.badges") }

    private func garment(_ name: String, _ category: GarmentCategory = .top, _ hex: String = "#F4F2EE") -> Garment {
        Garment(name: name, category: category, colorName: "Farbe", colorHex: hex)
    }

    private func item(_ name: String, _ hex: String, owned: String = "") throws -> DetectedItem {
        let json: [String: Any] = ["name": name, "category": "top", "color_name": "Blau", "color_hex": hex, "confidence": "sure", "owned_match": owned]
        return try JSONDecoder().decode(DetectedItem.self, from: JSONSerialization.data(withJSONObject: json))
    }

    private func date(_ daysAgo: Int) -> Date { Calendar.current.date(byAdding: .day, value: -daysAgo, to: .now) ?? .now }

    // MARK: M2 Sätze

    func testCoatSentenceIsOnlyMissingWhenThereIsNone() {
        XCTAssertNotEqual(TodayView.gapText(.noCoat), TodayView.gapText(.addCoat))
        XCTAssertEqual(TodayView.gapText(.noCoat), T("today.gap.coat"))
        XCTAssertEqual(TodayView.gapText(.addCoat), T("today.take.coat"))
        XCTAssertEqual(TodayView.gapText(.addShoes), T("today.take.shoes"))
        XCTAssertEqual(TodayView.gapText(.occasion([.top])), T("today.miss.top"))
        XCTAssertEqual(TodayView.gapText(.occasion([.top, .shoes])), T("today.miss.several"))
    }

    // MARK: M3 Nachfragen statt doppelt anlegen

    func testSimilarPieceIsAskedForAndNotPreselected() throws {
        var closet = (0..<30).map { garment("Teil \($0)", .bottom, "#5A3A25") }
        closet[24] = garment("Hellblaues Hemd", .top, "#A4B9DA")
        let found = try item("Blaues Hemd", "#9DB4D8")
        XCTAssertNil(Wardrobe.match(found, in: closet))
        XCTAssertEqual(Wardrobe.guesses(found, in: closet).first?.name, "Hellblaues Hemd")
        XCTAssertTrue(SavePlan.preselected([found], known: [false], isPiece: false, open: [0]).isEmpty, "erst fragen, dann speichern")
        XCTAssertEqual(SavePlan.preselected([found], known: [false], isPiece: false), [0])
        // Von Hand zugeordnet: Dann ist es bekannt und wird nicht mehr gefragt.
        let chosen = try item("Blaues Hemd", "#9DB4D8", owned: "Hellblaues Hemd")
        XCTAssertEqual(Wardrobe.match(chosen, in: closet)?.name, "Hellblaues Hemd")
        XCTAssertTrue(Wardrobe.guesses(chosen, in: closet).isEmpty)
    }

    func testScanSendsNamesBeyondTheFirstField() {
        let names = (1...40).map { "Hellblaues Hemd \($0)" }
        let context = AppRecipe.scanConfig(mode: .outfit, answers: OnboardingAnswers(), occasion: .work, weather: .mild, wardrobe: names).context()
        XCTAssertNotNil(context["wardrobe_b"])
        XCTAssertTrue(WardrobeContext.keys.compactMap { context[$0] }.joined(separator: ", ").contains("Hellblaues Hemd 40"))
    }

    // MARK: M6 Datenschutz-Datei

    func testPrivacyManifestIsComplete() throws {
        let url = try XCTUnwrap(Bundle.main.url(forResource: "PrivacyInfo", withExtension: "xcprivacy"))
        let plist = try XCTUnwrap(PropertyListSerialization.propertyList(from: Data(contentsOf: url), format: nil) as? [String: Any])
        XCTAssertEqual(plist["NSPrivacyTracking"] as? Bool, false)
        let reasons = try XCTUnwrap(plist["NSPrivacyAccessedAPITypes"] as? [[String: Any]])
            .flatMap { $0["NSPrivacyAccessedAPITypeReasons"] as? [String] ?? [] }
        XCTAssertEqual(Set(reasons), ["CA92.1", "1C8F.1", "C617.1"])
        let data = try XCTUnwrap(plist["NSPrivacyCollectedDataTypes"] as? [[String: Any]])
        XCTAssertEqual(Set(data.compactMap { $0["NSPrivacyCollectedDataType"] as? String }),
                       ["NSPrivacyCollectedDataTypePhotosorVideos", "NSPrivacyCollectedDataTypeDeviceID", "NSPrivacyCollectedDataTypeOtherUserContent"])
        for entry in data {
            XCTAssertEqual(entry["NSPrivacyCollectedDataTypeLinked"] as? Bool, false)
            XCTAssertEqual(entry["NSPrivacyCollectedDataTypeTracking"] as? Bool, false)
            XCTAssertEqual(entry["NSPrivacyCollectedDataTypePurposes"] as? [String], ["NSPrivacyCollectedDataTypePurposeAppFunctionality"])
        }
    }

    // MARK: Gesicht

    func testFaceIsMentionedBeforeTheFirstPhotoInEveryLanguage() throws {
        let words = ["de": "Gesicht", "en": "face", "fr": "visage", "es": "cara", "it": "viso", "pt": "rosto", "nl": "gezicht", "pl": "Twarz"]
        for (language, word) in words {
            let path = try XCTUnwrap(Bundle.main.path(forResource: language, ofType: "lproj"))
            let bundle = try XCTUnwrap(Bundle(path: path))
            for key in ["consent.face", "scan.privacy", "core.privacy.body"] {
                let text = bundle.localizedString(forKey: key, value: nil, table: nil)
                XCTAssertTrue(text.localizedCaseInsensitiveContains(word), "\(key) (\(language))")
            }
        }
        for mode in [AppRecipe.Mode.outfit, .piece, .buy] {
            let config = AppRecipe.scanConfig(mode: mode, answers: OnboardingAnswers(), occasion: .casual, weather: .mild, wardrobe: [])
            XCTAssertEqual(config.consentNote, T("consent.face"), "steht im Zustimmungs-Bildschirm")
        }
    }

    // MARK: K1 Wetter

    func testWeatherIsAskedAgainAfterADay() {
        XCTAssertTrue(DayChoice.weatherIsOld(0), "nie gewählt")
        XCTAssertFalse(DayChoice.weatherIsOld(Date.now.timeIntervalSince1970))
        XCTAssertFalse(DayChoice.weatherIsOld(date(1).timeIntervalSince1970), "gestern gilt noch")
        XCTAssertTrue(DayChoice.weatherIsOld(date(2).timeIntervalSince1970))
    }

    // MARK: K2 Bilanz

    func testBagsAndAccessoriesCountSeparately() {
        let pieces = [garment("Hemd"), garment("Jeans", .bottom), garment("Tasche", .bag), garment("Gürtel", .accessory)].map(\.piece)
        XCTAssertEqual(BalanceMath.clothes(pieces).count, 2)
        XCTAssertEqual(BalanceMath.extras(pieces).count, 2)
    }

    // MARK: K7 Erinnerung

    func testReminderOnlyPromisesOutfitsWhenThereAreSome() throws {
        XCTAssertEqual(MorningReminder.body(ready: true), T("rem.morning"))
        XCTAssertEqual(MorningReminder.body(ready: false), T("rem.morning.empty"))
        XCTAssertNotEqual(T("rem.morning"), T("rem.morning.empty"))
        let defaults = try store("reminder")
        MorningReminder.note(ready: true, defaults: defaults)
        XCTAssertTrue(defaults.bool(forKey: MorningReminder.readyKey))
        MorningReminder.note(ready: false, defaults: defaults)
        XCTAssertFalse(defaults.bool(forKey: MorningReminder.readyKey))
    }

    // MARK: K8 Vergangene Tage

    func testPastDayCanBeAddedChangedAndDeleted() throws {
        let box = try container()
        let context = box.mainContext
        let shirt = garment("Hemd"), jeans = garment("Jeans", .bottom), skirt = garment("Rock", .bottom)
        for item in [shirt, jeans, skirt] { context.insert(item) }
        Wardrobe.wear([shirt, jeans], occasion: .casual, context: context, badges: badges())
        let today = try XCTUnwrap(shirt.lastWorn)
        // Nachtragen: zählt, verschiebt „zuletzt getragen“ aber nicht zurück.
        let past = try XCTUnwrap(Wardrobe.log([shirt, skirt], on: date(3), occasion: .work, context: context, badges: badges()))
        XCTAssertEqual([shirt.wearCount, jeans.wearCount, skirt.wearCount], [2, 1, 1])
        XCTAssertEqual(shirt.lastWorn, today)
        XCTAssertTrue(Calendar.current.isDate(try XCTUnwrap(skirt.lastWorn), inSameDayAs: date(3)))
        // Ändern: Rock gegen Jeans.
        let changed = try XCTUnwrap(Wardrobe.log([shirt, jeans], on: date(3), occasion: .work, replacing: past, context: context, badges: badges()))
        XCTAssertEqual([shirt.wearCount, jeans.wearCount, skirt.wearCount], [2, 2, 0])
        XCTAssertNil(skirt.lastWorn)
        XCTAssertEqual(try context.fetch(FetchDescriptor<WearEvent>()).count, 2)
        // Löschen: Der heutige Tag bleibt unberührt.
        Wardrobe.undo(changed, context: context)
        XCTAssertEqual([shirt.wearCount, jeans.wearCount], [1, 1])
        XCTAssertEqual(shirt.lastWorn, today)
        // Und danach auch der heutige: wie am Anfang.
        let last = try XCTUnwrap(try context.fetch(FetchDescriptor<WearEvent>()).first)
        Wardrobe.undo(last, context: context)
        XCTAssertEqual([shirt.wearCount, jeans.wearCount], [0, 0])
        XCTAssertNil(shirt.lastWorn)
    }

    func testSecondOutfitOfADayCountsEachPieceOnceAndFutureIsRefused() throws {
        let box = try container()
        let context = box.mainContext
        let shirt = garment("Hemd"), jeans = garment("Jeans", .bottom), skirt = garment("Rock", .bottom)
        for item in [shirt, jeans, skirt] { context.insert(item) }
        let first = try XCTUnwrap(Wardrobe.log([shirt, jeans], on: date(5), occasion: .casual, context: context, badges: badges()))
        Wardrobe.log([shirt, skirt], on: date(5), occasion: .casual, context: context, badges: badges())
        XCTAssertEqual(shirt.wearCount, 1, "ein Tag ist ein Tragetag")
        Wardrobe.undo(first, context: context)
        XCTAssertEqual([shirt.wearCount, jeans.wearCount, skirt.wearCount], [1, 0, 1], "beide Einträge eines Tages sind einzeln löschbar")
        XCTAssertNil(Wardrobe.log([shirt], on: date(-1), occasion: .casual, context: context, badges: badges()))
    }

    func testChangingAnOldEntryWithoutMemoryKeepsTheCount() throws {
        let box = try container()
        let context = box.mainContext
        let shirt = garment("Hemd")
        context.insert(shirt)
        shirt.wearCount = 10
        shirt.lastWorn = date(4)
        let old = WearEvent(date: date(4), occasion: .casual, garmentIDs: [shirt.uid])
        context.insert(old)
        Wardrobe.log([shirt], on: date(4), occasion: .casual, replacing: old, context: context, badges: badges())
        XCTAssertEqual(shirt.wearCount, 10, "nichts geändert, nichts verloren")
    }

    // MARK: K14 Ohne KI-Adresse

    func testWithoutServiceNothingIsOffered() throws {
        let none = AnalysisClient(appID: "outfit", proxy: ProxyConfig(baseURL: nil, sharedSecret: ""))
        XCTAssertFalse(AppRecipe.canCheck(none))
        let real = AnalysisClient(appID: "outfit", proxy: ProxyConfig(baseURL: URL(string: "https://vermittler.example"), sharedSecret: "x"))
        XCTAssertTrue(AppRecipe.canCheck(real))
    }
}
