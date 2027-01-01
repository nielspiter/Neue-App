import XCTest
import SwiftData
import PhotoCore
@testable import Menuewahl

/// Mängel der Nachprüfung vom 27.12.2026 im Ablauf: N4, N6, N8, K2 bis K6 und die acht Sprachen.
final class AblaufTests: XCTestCase {
    private let sprachen = ["de", "en", "fr", "es", "it", "pt", "nl", "pl"]

    private func speicher(_ name: String) throws -> UserDefaults {
        let defaults = try XCTUnwrap(UserDefaults(suiteName: name))
        defaults.removePersistentDomain(forName: name)
        return defaults
    }

    private func demo(_ language: String = "de") throws -> MenuAnalysis {
        let url = try XCTUnwrap(Bundle.main.url(forResource: DemoMenu.file(for: language), withExtension: "json"), language)
        return try JSONDecoder().decode(MenuAnalysis.self, from: Data(contentsOf: url)).cleaned
    }

    private func texte(_ language: String) throws -> [String: String] {
        let url = try XCTUnwrap(AppLanguageChoice.bundle(for: language).url(forResource: "Localizable", withExtension: "strings"), language)
        return try XCTUnwrap(PropertyListSerialization.propertyList(from: Data(contentsOf: url), format: nil) as? [String: String], language)
    }

    // MARK: N4

    func testSampleOnlyForScreenshots() throws {
        let defaults = try speicher("mw.sample")
        XCTAssertFalse(ScanService.usesSample(defaults))
        XCTAssertFalse(ScanService.canScan(configured: false, defaults), "ohne Adresse keine Auswertung, auch kein Beispiel")
        XCTAssertTrue(ScanService.canScan(configured: true, defaults))
        defaults.set(true, forKey: "shotScan")
        XCTAssertTrue(ScanService.usesSample(defaults))
        XCTAssertTrue(ScanService.canScan(configured: false, defaults))
    }

    /// Wie die App gestartet wird, ohne Adresse und ohne `-shotScan`: Fehler, nichts gezählt, drei Speisekarten übrig.
    @MainActor
    func testNoAddressMeansErrorAndNothingCounted() async throws {
        let core = CoreServices(config: AppRecipe.config, paywall: AppRecipe.paywall, demoResult: ScanService.usesSample() ? DemoMenu.data : nil)
        let left = core.gate.freeScansLeft
        let client = AnalysisClient(appID: AppRecipe.appID, proxy: ProxyConfig(baseURL: nil, sharedSecret: ""),
                                    demoResult: ScanService.usesSample() ? DemoMenu.data : nil)
        do {
            _ = try await client.analyze(MenuAnalysis.self, imagesJPEG: [Data([1])], context: [:])
            XCTFail("ohne Adresse darf kein Ergebnis kommen")
        } catch {}
        XCTAssertEqual(core.gate.freeScansLeft, left)
        XCTAssertEqual(AppRecipe.config.freeScans, 3)
    }

    // MARK: N6

    func testEveryoneIsAskedOnceMore() throws {
        let defaults = try speicher("mw.consent")
        XCTAssertTrue(Einwilligung.mussNeuFragen(defaults))
        XCTAssertFalse(Einwilligung.mussNeuFragen(defaults), "nur einmal")
        // Wer der Fassung ohne PDF zugestimmt hat, wird ebenfalls noch einmal gefragt.
        defaults.set(2, forKey: Einwilligung.schluessel)
        XCTAssertTrue(Einwilligung.mussNeuFragen(defaults))
        XCTAssertFalse(Einwilligung.mussNeuFragen(defaults))
    }

    func testConsentNamesAllergiesInEveryLanguage() throws {
        let worte = ["de": "Allergien", "en": "allergies", "fr": "allergies", "es": "alergias", "it": "allergie", "pt": "alergias", "nl": "allergieën", "pl": "alergie"]
        for language in sprachen { XCTAssertTrue(try XCTUnwrap(texte(language)["scan.consent.note"]).contains(worte[language]!), language) }
        for language in sprachen { XCTAssertTrue(try XCTUnwrap(texte(language)["scan.consent.note"]).uppercased().contains("PDF"), language) }
    }

    @MainActor
    func testScanConfigCarriesConsentAndFineDetail() {
        let config = AppRecipe.scanConfig(answers: OnboardingAnswers(), hunger: .normal)
        XCTAssertEqual(config.consentNote, T("scan.consent.note"))
        XCTAssertTrue(config.sendsFineDetail)
        XCTAssertFalse(config.isFreeOfCharge)
        XCTAssertTrue(AppRecipe.scanConfig(answers: OnboardingAnswers(), hunger: .normal, isRepeat: true).isFreeOfCharge)
    }

    /// Alles, was außer Fotos mitgeht, steht im Datenblatt (APP.md).
    func testContextKeysAreInTheDataSheet() {
        let profile = DinerProfile(answers: OnboardingAnswers(values: [
            "goal": "muscle", "restrictions": "vegan,nuts", "dislikes": "Oliven", "otherAllergies": "Kiwi"
        ]))
        let datenblatt: Set<String> = ["goal", "restrictions", "allergies", "dislikes", "hunger", "liked_before", "not_liked_before", "description"]
        for hunger in Hunger.allCases {
            let keys = Set(profile.context(hunger: hunger).keys)
            XCTAssertTrue(keys.isSubset(of: datenblatt), "\(keys.subtracting(datenblatt))")
        }
        XCTAssertTrue(profile.context(hunger: .big)["allergies"]?.contains("Kiwi") == true)
    }

    // MARK: N8

    func testPrivacyFileNamesEverythingSent() throws {
        let url = try XCTUnwrap(Bundle.main.url(forResource: "PrivacyInfo", withExtension: "xcprivacy"))
        let plist = try XCTUnwrap(PropertyListSerialization.propertyList(from: Data(contentsOf: url), format: nil) as? [String: Any])
        XCTAssertEqual(plist["NSPrivacyTracking"] as? Bool, false)
        let types = try XCTUnwrap(plist["NSPrivacyCollectedDataTypes"] as? [[String: Any]])
        let names = Set(types.compactMap { $0["NSPrivacyCollectedDataType"] as? String }.map { $0.replacingOccurrences(of: "NSPrivacyCollectedDataType", with: "") })
        XCTAssertEqual(names, ["PhotosorVideos", "Health", "OtherUserContent", "DeviceID"])
        for type in types {
            XCTAssertEqual(type["NSPrivacyCollectedDataTypeLinked"] as? Bool, false)
            XCTAssertEqual(type["NSPrivacyCollectedDataTypeTracking"] as? Bool, false)
            XCTAssertEqual(type["NSPrivacyCollectedDataTypePurposes"] as? [String], ["NSPrivacyCollectedDataTypePurposeAppFunctionality"])
        }
        let reasons = try XCTUnwrap(plist["NSPrivacyAccessedAPITypes"] as? [[String: Any]]).compactMap { $0["NSPrivacyAccessedAPITypeReasons"] as? [String] }.flatMap { $0 }
        XCTAssertEqual(Set(reasons), ["CA92.1", "1C8F.1", "C617.1"])
    }

    // MARK: K2

    /// Sortiert das iPhone alles aus, zählt die Karte nicht. Vorher wurde vor dem Aussortieren gezählt.
    func testNothingFitsCostsNothing() throws {
        var zaehler = Zaehler()
        let analysis = try demo()
        XCTAssertTrue(analysis.isUsable)
        XCTAssertFalse(zaehler.zaehlt(analysis, profile: DinerProfile(goal: .balanced, restrictions: [.vegan, .egg, .gluten, .lactose])))
        XCTAssertTrue(zaehler.zaehlt(analysis, profile: DinerProfile(goal: .balanced, restrictions: [])))
    }

    func testRetakeOfTheSameMenuCountsOnce() throws {
        var zaehler = Zaehler()
        let analysis = try demo(), offen = DinerProfile(goal: .balanced, restrictions: [])
        XCTAssertTrue(zaehler.zaehlt(analysis, profile: offen))
        zaehler.neuesFoto(gezaehlt: true)
        XCTAssertTrue(zaehler.wiederholung)
        XCTAssertFalse(zaehler.zaehlt(analysis, profile: offen), "dieselbe Karte noch einmal ist frei")
        zaehler.neuesFoto(gezaehlt: true)
        XCTAssertTrue(zaehler.zaehlt(analysis, profile: offen), "nur einmal je Karte")
    }

    func testRetakeAfterUnreadableMenuStillCounts() throws {
        var zaehler = Zaehler()
        zaehler.neuesFoto(gezaehlt: false)
        XCTAssertTrue(zaehler.zaehlt(try demo(), profile: DinerProfile(goal: .balanced, restrictions: [])))
    }

    /// Dieselbe Karte neu fotografiert, nachdem man den Namen geändert oder schon gewählt hat: ein Besuch, Name und Wahl bleiben.
    @MainActor
    func testNewPhotoReplacesTheVisit() throws {
        let container = try ModelContainer(for: Visit.self, configurations: ModelConfiguration(isStoredInMemoryOnly: true))
        try pruefeErsatz { container.mainContext.insert($0) }
    }

    private func pruefeErsatz(_ insert: (Visit) -> Void) throws {
        func besuch(_ name: String, _ gerichte: Int = 3) throws -> Visit {
            var analysis = try demo()
            analysis.restaurant.name = name
            analysis.top = Array(analysis.top.prefix(gerichte))
            let visit = Visit(analysis: analysis, goal: .balanced, photo: nil)
            insert(visit)
            return visit
        }
        // Umbenannt: Der eigene Name bleibt, auch wenn die KI einen liest. Nicht umbenannt: Der neu gelesene gilt, ein leerer nie.
        let erster = try besuch("Trattoria"), zweiter = try besuch("Trattorla")
        erster.umbenennen("  Bei Lucia ")
        zweiter.ersetzt(erster)
        XCTAssertEqual(zweiter.restaurantName, "Bei Lucia")
        XCTAssertEqual(zweiter.date, erster.date)
        XCTAssertNil(zweiter.chosenRank)
        // Zweimal neu: Der eigene Name hält auch beim nächsten Foto.
        let dritter = try besuch("Trattoria X")
        dritter.ersetzt(zweiter)
        XCTAssertEqual(dritter.restaurantName, "Bei Lucia")
        let gelesen = try besuch("Osteria"), ohneName = try besuch("")
        gelesen.ersetzt(try besuch("Ostria"))
        XCTAssertEqual(gelesen.restaurantName, "Osteria")
        ohneName.ersetzt(gelesen)
        XCTAssertEqual(ohneName.restaurantName, "Osteria")
        // Schon gewählt: Die Wahl kommt mit, am neuen Platz; steht das Gericht nicht mehr da, als eigenes.
        let gewaehlt = try besuch("A")
        let gericht = try XCTUnwrap(gewaehlt.analysis?.top.last)
        gewaehlt.choose(gericht)
        gewaehlt.tasteRaw = "liked"
        let neu = try besuch("A"), kurz = try besuch("A", 1)
        neu.ersetzt(gewaehlt)
        XCTAssertEqual(neu.chosenDish, gericht.dish)
        XCTAssertEqual(neu.chosenRank, gericht.rank)
        XCTAssertEqual(neu.tasteRaw, "liked")
        kurz.ersetzt(gewaehlt)
        XCTAssertEqual(kurz.chosenDish, gericht.dish)
        XCTAssertEqual(kurz.chosenRank, 0)
        XCTAssertEqual(kurz.tasteRaw, "liked")
    }

    /// Unbrauchbares neues Foto: Es wird nichts gespeichert, der alte Besuch bleibt der, den das nächste Foto ersetzt.
    func testUnusablePhotoReplacesNothing() throws {
        var leer = try demo()
        leer.top = []
        XCTAssertFalse(leer.isUsable)
        var zaehler = Zaehler()
        let person = DinerProfile(goal: .balanced, restrictions: [])
        XCTAssertTrue(zaehler.zaehlt(try demo(), profile: person))
        zaehler.neuesFoto(gezaehlt: true)
        XCTAssertFalse(zaehler.zaehlt(leer, profile: person))
        zaehler.neuesFoto(gezaehlt: false)
        XCTAssertFalse(zaehler.zaehlt(try demo(), profile: person), "die freie Wiederholung ist noch da")
    }

    // MARK: K3, K4, K6

    @MainActor
    func testChoiceCanBeTakenBackAndReplaced() throws {
        let container = try ModelContainer(for: Visit.self, configurations: ModelConfiguration(isStoredInMemoryOnly: true))
        try pruefeWahl { container.mainContext.insert($0) }
    }

    private func pruefeWahl(_ insert: (Visit) -> Void) throws {
        let analysis = try demo()
        let visit = Visit(analysis: analysis, goal: .balanced, photo: nil)
        insert(visit)
        visit.choose(analysis.top[0])
        visit.clearChoice()
        XCTAssertNil(visit.chosenRank)
        XCTAssertTrue(MenuInsights.chosen([visit]).isEmpty)
        visit.chooseOther("Tiramisù")
        XCTAssertEqual(visit.plateName, "Tiramisù")
        XCTAssertNil(visit.chosen)
        XCTAssertEqual(MenuInsights.chosen([visit]).count, 1)
        XCTAssertNil(MenuInsights.averageFit([visit]), "ohne Schätzung keine Passung")
    }

    @MainActor
    func testLastTasteWins() throws {
        let container = try ModelContainer(for: Visit.self, configurations: ModelConfiguration(isStoredInMemoryOnly: true))
        try pruefeGeschmack { container.mainContext.insert($0) }
    }

    private func pruefeGeschmack(_ insert: (Visit) -> Void) throws {
        let analysis = try demo()
        let visits = ["liked", "disliked"].enumerated().map { index, taste in
            let visit = Visit(analysis: analysis, goal: .balanced, photo: nil)
            insert(visit)
            visit.choose(analysis.top[0])
            visit.tasteRaw = taste
            visit.date = Date(timeIntervalSince1970: Double(index) * 1000)
            return visit
        }
        let context = TasteMemory.context(visits: visits)
        XCTAssertNil(context["liked_before"])
        XCTAssertEqual(context["not_liked_before"], analysis.top[0].dish)
    }

    @MainActor
    func testAllPagesAreKept() throws {
        let container = try ModelContainer(for: Visit.self, configurations: ModelConfiguration(isStoredInMemoryOnly: true))
        try pruefeSeiten { container.mainContext.insert($0) }
    }

    private func pruefeSeiten(_ insert: (Visit) -> Void) throws {
        let visit = Visit(analysis: try demo(), goal: .balanced, photo: Data([1]), morePhotos: [Data([2]), Data([3])])
        insert(visit)
        XCTAssertEqual(visit.photos, [Data([1]), Data([2]), Data([3])])
    }

    // MARK: K5

    @MainActor
    func testTodayMovesOnAtMidnight() {
        let center = NotificationCenter()
        var jetzt = Date(timeIntervalSince1970: 0)
        let heute = Heute(center: center, jetzt: { jetzt })
        jetzt = Date(timeIntervalSince1970: 86_400)
        center.post(name: .NSCalendarDayChanged, object: nil)
        let fertig = expectation(description: "neu gezeichnet")
        DispatchQueue.main.async { fertig.fulfill() }
        wait(for: [fertig], timeout: 15)
        XCTAssertEqual(heute.stand, jetzt)
    }

    // MARK: B1

    /// Jede Sprache hat alle Texte, mit denselben Platzhaltern, und nichts ist leer.
    func testEveryLanguageIsComplete() throws {
        let deutsch = try texte("de")
        func platzhalter(_ text: String) -> [String] {
            let regex = try! NSRegularExpression(pattern: "%([0-9]\\$)?[@d]")
            return regex.matches(in: text, range: NSRange(text.startIndex..., in: text)).map { String(text[Range($0.range, in: text)!]) }.sorted()
        }
        for language in sprachen {
            let andere = try texte(language)
            XCTAssertEqual(Set(andere.keys), Set(deutsch.keys), language)
            for (key, text) in andere {
                XCTAssertFalse(text.isEmpty, "\(language) \(key)")
                XCTAssertEqual(platzhalter(text), platzhalter(deutsch[key] ?? ""), "\(language) \(key)")
            }
        }
    }

    /// Das iPhone kennt alle acht Sprachen der App.
    func testBundleListsEightLanguages() {
        XCTAssertEqual(Set(Bundle.main.infoDictionary?["CFBundleLocalizations"] as? [String] ?? []), Set(sprachen))
    }

    /// Die Beispielkarte liegt in jeder Sprache vor und bleibt für die Beispielperson vollständig.
    func testDemoMenuInEveryLanguage() throws {
        let deutsch = try demo("de")
        for language in sprachen {
            let analysis = try demo(language)
            XCTAssertEqual(analysis.dishesRead, deutsch.dishesRead, language)
            XCTAssertEqual(analysis.top.map(\.orderPhrase), deutsch.top.map(\.orderPhrase), language)
            XCTAssertTrue(analysis.top.allSatisfy { !$0.shortName.isEmpty && $0.buttonName == $0.shortName }, language)
            XCTAssertFalse(analysis.allergyQuestionTranslation.isEmpty, language)
            XCTAssertEqual(analysis.respecting(DinerProfile(goal: .lighter, restrictions: [.nuts])).top.count, 3, language)
            XCTAssertEqual(analysis.top[0].originalName, "Cavolo riccio con uova", language)
            XCTAssertEqual(analysis.top[0].beispielbild(DinerProfile(goal: .lighter, restrictions: [.nuts])), .salatMitEi, language)
        }
    }

    func testLanguageChoice() throws {
        let defaults = try speicher("mw.lang")
        XCTAssertEqual(AppLanguageChoice.allCases.count, 9)
        XCTAssertEqual(AppLanguageChoice.code(defaults, preferred: ["tr-TR", "pl-PL"]), "pl")
        XCTAssertEqual(AppLanguageChoice.code(defaults, preferred: ["tr-TR"]), "en")
        AppLanguageChoice.save(.it, defaults: defaults)
        XCTAssertEqual(AppLanguageChoice.code(defaults, preferred: ["de-DE"]), "it")
        AppLanguageChoice.save(.system, defaults: defaults)
        XCTAssertEqual(AppLanguageChoice.code(defaults, preferred: ["de-DE"]), "de")
    }

    /// Bezahlseite und Abzeichen folgen dem Sprachwechsel sofort.
    @MainActor
    func testRecipeFollowsTheChosenLanguage() {
        let vorher = UserDefaults.standard.string(forKey: AppLanguageChoice.defaultsKey)
        defer { AppLanguageChoice.save(vorher.flatMap(AppLanguageChoice.init(rawValue:)) ?? .system) }
        AppLanguageChoice.save(.de)
        let deutsch = AppRecipe.paywall.headline
        AppLanguageChoice.save(.pl)
        XCTAssertNotEqual(AppRecipe.paywall.headline, deutsch)
    }
}

/// Drei Vorschläge ohne Rollen: Der große Teller gibt auf kleinen iPhones Platz ab, die Texte bleiben.
final class TellerGroesseTests: XCTestCase {
    @MainActor
    func testPlateShrinksOnlyWhereSpaceIsShort() {
        XCTAssertEqual(MenuResultView.tellerDurchmesser(hoehe: 667, fragt: false, gross: false), 132)
        XCTAssertEqual(MenuResultView.tellerDurchmesser(hoehe: 844, fragt: false, gross: false), 200)
        XCTAssertEqual(MenuResultView.tellerDurchmesser(hoehe: 844, fragt: true, gross: false), 132)
        XCTAssertEqual(MenuResultView.tellerDurchmesser(hoehe: 932, fragt: true, gross: false), 200)
        XCTAssertEqual(MenuResultView.tellerDurchmesser(hoehe: 667, fragt: true, gross: true), 232)
    }
}
