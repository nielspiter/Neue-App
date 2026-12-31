import XCTest
import SwiftData
import PhotoCore
@testable import Kartenwert

/// Nur behaupten, was belegt ist: keine erfundenen Karten, Nachfrage bei Unsicherheit, kein Preis bei offener Echtheit.
@MainActor
final class HonestyTests: XCTestCase {
    private var container: ModelContainer!

    override func setUp() async throws {
        try await super.setUp()
        container = try ModelContainer(for: CollectedCard.self, CollectedCoin.self, configurations: ModelConfiguration(isStoredInMemoryOnly: true))
    }

    private func make(_ name: String = "Funkendrache", market: Double? = nil, at date: Date = .now, doubt: Bool = false,
                      change: (inout CardAnalysis) -> Void = { _ in }) throws -> CollectedCard {
        var analysis = try XCTUnwrap(ScreenshotSupport.demoAnalysis)
        analysis.card.name = name
        analysis.card.game = "magic"
        analysis.authenticity = Authenticity(concerns: doubt, note: "")
        change(&analysis)
        let card = CollectedCard(analysis: analysis, photo: nil)
        container.mainContext.insert(card)
        if let market { card.apply(LiveQuote(trend: market, currency: "EUR", source: "Quelle A", fetchedAt: date)) }
        return card
    }

    private func inEveryLanguage(_ body: (String) throws -> Void) rethrows {
        let old = UserDefaults.standard.string(forKey: AppLang.key)
        defer { UserDefaults.standard.set(old, forKey: AppLang.key) }
        for code in AppLang.codes {
            UserDefaults.standard.set(code, forKey: AppLang.key)
            try body(code)
        }
    }

    // MARK: N1, Beispiele

    /// Ohne eingerichtete Auswertung kommt eine Meldung, nie eine Beispielkarte; verbraucht wird nichts.
    func testWithoutServiceThereIsNoInventedCard() async throws {
        XCTAssertNil(ScreenshotSupport.demoResult(isShot: false, kind: nil))
        XCTAssertNil(ScreenshotSupport.demoResult(isShot: false, kind: ItemKind.coin.rawValue))
        let core = CoreServices(config: AppRecipe.config, paywall: AppRecipe.paywall, demoResult: ScreenshotSupport.demoResult(isShot: false, kind: nil))
        let client = AnalysisClient(appID: "cards", proxy: ProxyConfig(baseURL: nil, sharedSecret: ""),
                                    demoResult: ScreenshotSupport.demoResult(isShot: false, kind: nil))
        XCTAssertFalse(client.isDemo)
        let used = core.gate.freeScansUsed
        do {
            _ = try await client.analyze(CardAnalysis.self, imageJPEG: Data([1, 2, 3]))
            XCTFail("Es darf kein Ergebnis geben")
        } catch {
            XCTAssertEqual(error as? AnalysisError, .notConfigured)
        }
        XCTAssertEqual(core.gate.freeScansUsed, used)
    }

    func testMessageSaysThatNothingWasSent() {
        inEveryLanguage { code in
            XCTAssertEqual(AppRecipe.coreTexts["error.notConfigured"], T("core.error.notConfigured"))
            XCTAssertNotEqual(T("core.error.notConfigured"), "core.error.notConfigured", code)
        }
    }

    // MARK: N2, unsichere Erkennung

    func testOnlyHighConfidenceSkipsTheQuestion() throws {
        var card = try XCTUnwrap(ScreenshotSupport.demoAnalysis), coin = try XCTUnwrap(ScreenshotSupport.demoCoin)
        for (raw, sure) in [("high", true), ("medium", false), ("low", false), ("", false)] {
            card.identificationConfidence = raw
            coin.identificationConfidence = raw
            XCTAssertEqual(card.isSure, sure, raw)
            XCTAssertEqual(coin.isSure, sure, raw)
        }
        XCTAssertTrue(card.confirmed().isSure)
        XCTAssertTrue(coin.confirmed().isSure)
    }

    /// Bis zur Bestätigung zählt kein Preis, danach steht „Von dir bestätigt“ dabei. Alte Karten bleiben lesbar.
    func testConfirmingIsRemembered() throws {
        let card = try make(market: 40) { $0.identificationConfidence = "medium" }
        card.identityConfirmed = try XCTUnwrap(card.analysis).isSure
        XCTAssertEqual(Valuation.summary(of: [card]).value, 0)
        card.confirmIdentity()
        XCTAssertEqual(Valuation.summary(of: [card]).value, 40)
        XCTAssertEqual(card.analysis?.confirmedByUser, true)
        var json = try XCTUnwrap(JSONSerialization.jsonObject(with: try XCTUnwrap(card.analysisData)) as? [String: Any])
        json.removeValue(forKey: "confirmed_by_user")
        XCTAssertNil(try JSONDecoder().decode(CardAnalysis.self, from: JSONSerialization.data(withJSONObject: json)).confirmedByUser)
    }

    func testConfidenceIsAlwaysWritten() {
        inEveryLanguage { code in
            let texts = [SureLine.text(.high, isOwn: false), SureLine.text(.medium, isOwn: false), SureLine.text(.low, isOwn: false), SureLine.text(.low, isOwn: true)]
            XCTAssertEqual(Set(texts).count, 4, code)
            XCTAssertFalse(texts.contains { $0.hasPrefix("sure.") }, code)
            XCTAssertTrue(EditionPage.sureText(.medium, options: 1, isCoin: false).contains(T("choose.compare.card")), "Ohne Alternativen sagt die Seite, was zu vergleichen ist")
            XCTAssertTrue(EditionPage.sureText(.medium, options: 1, isCoin: true).contains(T("choose.compare.coin")))
            XCTAssertEqual(EditionPage.sureText(.medium, options: 3, isCoin: false), T("sure.medium"))
        }
    }

    /// Unsicheres steht oben am Namen, alles andere unter „Mehr“.
    func testOnlyAnUncertainEditionIsUrgent() {
        XCTAssertTrue(SureLine.isUrgent((confidence: .low, isOwn: false)) && SureLine.isUrgent((confidence: .medium, isOwn: false)))
        XCTAssertFalse(SureLine.isUrgent((confidence: .high, isOwn: false)) || SureLine.isUrgent((confidence: .low, isOwn: true)))
    }

    // MARK: N3, Echtheit

    func testDoubtStopsThePriceSuggestion() throws {
        let sure = try make(market: 40), doubtful = try make("Fragliche", market: 40, doubt: true)
        XCTAssertEqual(Valuation.suggestedAskingPrice(sure), 40)
        XCTAssertNil(Valuation.suggestedAskingPrice(doubtful))
        XCTAssertEqual(Valuation.askingPriceNote(doubtful), T("listing.price.doubt"))
        XCTAssertNotNil(Valuation.tip(for: sure))
        XCTAssertNil(Valuation.tip(for: doubtful))
        XCTAssertTrue(Valuation.singleListing(doubtful).text.contains(T("listing.doubt")))
        XCTAssertFalse(Valuation.singleListing(sure).text.contains(T("listing.doubt")))
        XCTAssertTrue(Valuation.bundleListing([sure, doubtful]).contains(T("bundle.doubt", "Fragliche")))
        XCTAssertFalse(Valuation.bundleListing([sure]).contains(T("bundle.doubt", "")))
        let summary = Valuation.summary(of: [sure, doubtful])
        XCTAssertEqual(summary.doubtCount, 1)
        XCTAssertTrue(Valuation.sumNotes(summary).contains(TN("value.doubt", 1)))
    }

    func testDoubtfulCardsNeverEnterTheBundleByThemselves() throws {
        let cheap = try make("Billige", market: 0.5), doubtful = try make("Fragliche", market: 0.5, doubt: true)
        XCTAssertEqual(Valuation.bundleCards([cheap, doubtful]).map(\.name), ["Billige"])
    }

    /// Weder bestätigen noch ausschließen, sondern sagen, wer es prüfen kann; Beträge fallen weg.
    func testAuthenticityNoteNamesWhoCanCheck() {
        inEveryLanguage { code in
            let card = AuthenticityNote.lines(Authenticity(concerns: true, note: ""), isCoin: false)
            XCTAssertEqual(card, [T("result.authenticity.body"), T("result.authenticity.who")])
            let coin = AuthenticityNote.lines(Authenticity(concerns: true, note: "Echt wäre sie 500 € wert"), isCoin: true)
            XCTAssertEqual(coin, [T("coin.authenticity.body"), T("coin.authenticity.who")], code)
            XCTAssertNotEqual(card[1], coin[1], code)
        }
    }

    // MARK: K12, vom Besitzer geprüft

    /// Nach der Angabe des Besitzers gibt es wieder einen Vorschlag; das Inserat nennt seine Angabe mit Datum und sagt nie „echt“.
    func testCheckedByTheOwnerEndsTheDoubt() throws {
        let card = try make("Fragliche", market: 40, doubt: true), day = Date(timeIntervalSince1970: 1_790_000_000)
        card.storage = "graded"
        XCTAssertTrue(card.hasDoubt, "Die Aufbewahrung allein sagt nichts über die Echtheit")
        card.checkedAt = day
        XCTAssertFalse(card.hasDoubt)
        XCTAssertEqual(Valuation.suggestedAskingPrice(card), 40)
        XCTAssertEqual(Valuation.summary(of: [card]).doubtCount, 0)
        inEveryLanguage { code in
            let text = Valuation.singleListing(card).text
            XCTAssertFalse(text.contains(T("listing.doubt")), code)
            XCTAssertTrue(text.contains(T("checked.line", dateText(day))), code)
        }
        let old = UserDefaults.standard.string(forKey: AppLang.key)
        defer { UserDefaults.standard.set(old, forKey: AppLang.key) }
        UserDefaults.standard.set("de", forKey: AppLang.key)
        XCTAssertTrue(T("checked.line", dateText(day)).hasPrefix("Laut Besitzer geprüft am"))
        XCTAssertFalse(Valuation.singleListing(card).text.lowercased().contains("echt"))
        card.checkedAt = nil
        XCTAssertNil(Valuation.suggestedAskingPrice(card), "Eintrag entfernt: Der Hinweis ist wieder da")
        let sure = try make(market: 40)
        sure.checkedAt = day
        XCTAssertFalse(Valuation.singleListing(sure).text.contains(T("checked.line", dateText(day))), "Nur bei auffälligen Karten")
    }

    func testCheckedCoinHasNoDoubt() throws {
        var analysis = try XCTUnwrap(ScreenshotSupport.demoCoin)
        analysis.authenticity = Authenticity(concerns: true, note: "")
        let coin = CollectedCoin(analysis: analysis, photo: nil)
        container.mainContext.insert(coin)
        XCTAssertTrue(coin.hasDoubt)
        coin.checkedAt = .now
        XCTAssertFalse(coin.hasDoubt)
    }

    // MARK: K14, alte Bestätigungen

    /// Früher fragte die App nur bei „low“ nach: Ohne offene Frage hat der Nutzer das Stück bestätigt.
    func testOldConfirmationsStayConfirmed() throws {
        let cases: [(raw: String, isOpen: Bool, expected: Bool?)] = [("low", false, true), ("low", true, nil), ("medium", false, nil), ("high", false, nil)]
        for (raw, isOpen, expected) in cases {
            let card = try make { $0.identificationConfidence = raw }
            card.printedSetCode = nil
            card.identityConfirmed = !isOpen
            card.fillBinderKeys()
            XCTAssertEqual(card.analysis?.confirmedByUser, expected, raw)
            var analysis = try XCTUnwrap(ScreenshotSupport.demoCoin)
            analysis.identificationConfidence = raw
            analysis.confirmedByUser = nil
            let coin = CollectedCoin(analysis: analysis, photo: nil)
            container.mainContext.insert(coin)
            coin.identityConfirmed = !isOpen
            coin.adoptOldConfirmation()
            XCTAssertEqual(coin.analysis?.confirmedByUser, expected, raw)
        }
    }

    // MARK: N4, Datenschutz-Datei

    func testPrivacyFileNamesTheFileDates() throws {
        let url = try XCTUnwrap(Bundle.main.url(forResource: "PrivacyInfo", withExtension: "xcprivacy"))
        let root = try XCTUnwrap(PropertyListSerialization.propertyList(from: Data(contentsOf: url), format: nil) as? [String: Any])
        let types = try XCTUnwrap(root["NSPrivacyAccessedAPITypes"] as? [[String: Any]])
        let dates = try XCTUnwrap(types.first { $0["NSPrivacyAccessedAPIType"] as? String == "NSPrivacyAccessedAPICategoryFileTimestamp" })
        XCTAssertEqual(dates["NSPrivacyAccessedAPITypeReasons"] as? [String], ["C617.1"])
    }

    /// Mit jedem Foto geht eine zufällige Geräte-Kennung an den Vermittler: Auch das steht in der Datei.
    func testPrivacyFileNamesTheDeviceID() throws {
        let url = try XCTUnwrap(Bundle.main.url(forResource: "PrivacyInfo", withExtension: "xcprivacy"))
        let root = try XCTUnwrap(PropertyListSerialization.propertyList(from: Data(contentsOf: url), format: nil) as? [String: Any])
        let types = try XCTUnwrap(root["NSPrivacyCollectedDataTypes"] as? [[String: Any]])
        let device = try XCTUnwrap(types.first { $0["NSPrivacyCollectedDataType"] as? String == "NSPrivacyCollectedDataTypeDeviceID" })
        XCTAssertEqual(device["NSPrivacyCollectedDataTypeLinked"] as? Bool, false)
        XCTAssertEqual(device["NSPrivacyCollectedDataTypeTracking"] as? Bool, false)
        XCTAssertEqual(device["NSPrivacyCollectedDataTypePurposes"] as? [String], ["NSPrivacyCollectedDataTypePurposeAppFunctionality"])
    }

    // MARK: K4, Beträge in freien Texten

    func testAmountsInWordsAreHiddenToo() {
        for text in ["Sie bringt hundert Euro.", "Worth a few dollars.", "Vaut vingt euros.", "Vale unos cincuenta euros.", "Vale venti euro.", "Vale cem euros.",
                     "Ongeveer vijftig euro waard.", "Warta kilkaset złotych.", "Etwa zweihundertfünfzig Euro", "um 40 Franken"] {
            XCTAssertEqual(Valuation.remark(text), "", text)
        }
        for text in ["Drei Ecken sind weiß.", "One corner is worn.", "Zwei Kratzer auf der Rückseite", "Nummer 125/197", "Card from 1999", "Aus dem Set mit hundert Karten"] {
            XCTAssertEqual(Valuation.remark(text), text)
        }
    }

    /// Der Nennwert der erkannten Münze ist kein Preis; jeder andere Betrag bleibt verborgen.
    func testFaceValueOfTheCoinIsNoPrice() throws {
        func coin(_ denomination: String, name: String = "Kursmünze") throws -> CoinFacts {
            var facts = try XCTUnwrap(ScreenshotSupport.demoCoin).coin
            facts.denomination = denomination
            facts.name = name
            return facts
        }
        let euro = try coin("2 Euro"), franc = try coin("5 Franken"), dollar = try coin("1 Dollar"), named = try coin("", name: "2 Euro Gedenkmünze Hamburg")
        for (text, facts) in [("Die 2 Euro Münze ist am Rand abgenutzt", euro), ("Bei 5 Franken Stücken ist der Rand oft stumpf.", franc),
                              ("This 1 dollar coin is worn at the rim.", dollar), ("Die 2 € Münze hat Kratzer.", named)] {
            XCTAssertEqual(Valuation.remark(text, of: facts), text)
            XCTAssertEqual(Valuation.remark(text), "", "Ohne Münze bleibt es ein Betrag")
        }
        for text in ["Die 2 Euro Münze bringt 25 Euro.", "Sie ist 12 Euro wert.", "Worth 2 dollars.", "Etwa 2,50 Euro", "Die 2 Euro Münze bringt zwanzig Euro."] {
            XCTAssertEqual(Valuation.remark(text, of: euro), "", text)
        }
    }

    func testFlawsAndCareTipsCarryNoAmounts() throws {
        let card = try make {
            $0.condition.flaws = ["Ecke weiß", "kostet 20 € weniger"]
            $0.careTips = ["In eine Hülle stecken", "Für 5 Euro prüfen lassen", " ", "Vor Sonne schützen", "Trocken lagern", "Nicht biegen"]
        }
        let analysis = try XCTUnwrap(card.analysis)
        XCTAssertEqual(analysis.condition.shownFlaws, ["Ecke weiß"])
        XCTAssertFalse(Valuation.singleListing(card).text.contains("20 €"))
        XCTAssertEqual(Valuation.careTips(analysis), ["In eine Hülle stecken", "Vor Sonne schützen", "Trocken lagern"])
    }

    // MARK: K5 und K6, alte Preise und Summe

    /// „Älter als zwei Wochen“ gilt nur für Karten, die einen Preis haben.
    func testOnlyExistingPricesCanBeOld() throws {
        let now = Date(), old = now.addingTimeInterval(-20 * 86_400)
        let stale = try make("Alt", market: 10, at: old), fresh = try make("Neu", market: 10, at: now), none = try make("Ohne Preis")
        none.marketTriedAt = old
        XCTAssertEqual(Valuation.stalePrices([stale, fresh, none], now: now).map(\.name), ["Alt"])
        let summary = Valuation.summary(of: [stale, fresh, none], now: now)
        XCTAssertEqual(summary.oldCount, 1)
        XCTAssertEqual(Valuation.sumNotes(summary), [T("value.caveat"), TN("value.old", 1)])
        XCTAssertTrue(Valuation.sumNotes(Valuation.summary(of: [none], now: now)).isEmpty)
    }

    // MARK: K7 und K8, Verkauf und Grading

    func testSuggestionSaysWhatItDoesNotKnow() throws {
        let worn = try make(market: 40) { $0.condition.grade = "played" }, fresh = try make(market: 40) { $0.condition.grade = "mint" }
        XCTAssertTrue(Valuation.askingPriceNote(worn).contains(T("live.caveat.condition")))
        XCTAssertTrue(Valuation.askingPriceNote(fresh).contains(T("value.caveat")))
        XCTAssertTrue(Valuation.singleListing(fresh, askingPrice: 40).text.contains(T("listing.price", valueText(40))))
        fresh.quantity = 3
        XCTAssertTrue(Valuation.singleListing(fresh, askingPrice: 40).text.contains(T("listing.price.each", valueText(40))))
    }

    func testAdviceNamesFeesAndTheOpenGrade() {
        let old = UserDefaults.standard.string(forKey: AppLang.key)
        defer { UserDefaults.standard.set(old, forKey: AppLang.key) }
        UserDefaults.standard.set("de", forKey: AppLang.key)
        XCTAssertTrue(Valuation.Tier.valuable.tip.contains("Gebühren"))
        XCTAssertTrue(T("grading.limits").contains("Verkaufsgebühren") && T("grading.limits").contains("Note"))
    }

    // MARK: K9, Marktplätze je Land

    func testShopsFollowTheCountry() {
        XCTAssertEqual(Shops.ebayHost(region: "FR", language: "de"), "ebay.fr")
        XCTAssertEqual(Shops.ebayHost(region: "AT", language: "de"), "ebay.at")
        XCTAssertEqual(Shops.ebayHost(region: "PT", language: "pt"), "ebay.com")
        XCTAssertEqual(Shops.ebayHost(region: nil, language: "pl"), "ebay.pl")
        let url = Shops.ebay(region: "IT", language: "it").searchURL(for: "Funkendrache 12")?.absoluteString ?? ""
        XCTAssertTrue(url.hasPrefix("https://www.ebay.it/sch/") && url.contains("LH_Sold=1"), url)
        XCTAssertEqual(Shops.forCards(region: "DE", language: "de").map(\.id), ["cardmarket", "ebay", "kleinanzeigen"])
        XCTAssertEqual(Shops.forCards(region: "FR", language: "fr").map(\.id), ["cardmarket", "ebay"])
        XCTAssertTrue(Shops.cardmarket(language: "nl").searchURL(for: "x")?.absoluteString.contains("/en/") == true)
    }

    // MARK: Karte ohne Foto

    /// „In die Sammlung“ aus „Marktpreis nachsehen“: Karte, Preis, Quelle und Datum liegen im Ordner. Über den Zustand sagt die App nichts.
    func testLookedUpCardLandsInTheCollection() throws {
        let defaults = UserDefaults.standard
        defer { defaults.removeObject(forKey: "LookupTests") }
        let badges = BadgeStore(badges: AppRecipe.badges, storageKey: "LookupTests")
        let asked = Date(timeIntervalSince1970: 1_780_000_000)
        let facts = CardFacts(name: "Glurak", nameEn: "", game: "pokemon", setName: "Grundset", setCode: "", number: "4/102", rarity: "",
                              variant: "", language: "Deutsch", year: "")
        let quote = LiveQuote(trend: 210.5, currency: "EUR", source: "TCGdex", fetchedAt: asked, link: LivePrices.tcgdexLink(id: "base1-4"))
        PriceLookupView.collect(LookupHit(id: "base1-4", facts: facts, quote: quote), in: container.mainContext, badges: badges)

        let card = try XCTUnwrap(container.mainContext.fetch(FetchDescriptor<CollectedCard>()).first)
        XCTAssertEqual(card.binderEntry.set, "Grundset")
        XCTAssertEqual(card.number, "4/102")
        XCTAssertNil(card.photo)
        XCTAssertTrue(card.identityConfirmed)
        XCTAssertEqual(card.priceBasis, .market(unit: 210.5, quote: quote))
        XCTAssertEqual(card.marketCheckedAt, asked)
        XCTAssertNotNil(badges.unlocked["first_card"])

        var analysis = try XCTUnwrap(card.analysis)
        XCTAssertTrue(analysis.condition.isUnknown)
        XCTAssertEqual(ConditionRow.origin(analysis.condition), T("cond.noPhoto"))
        XCTAssertFalse(CardDetailView.scoresOnTop(analysis.condition, hasDoubt: false))
        XCTAssertFalse(Valuation.singleListing(card).text.contains(T("grade.near_mint")), "kein erfundener Zustand im Inserat")
        XCTAssertFalse(CollectionExport.csv(cards: [card]).contains(";\(T("grade.near_mint.short"));"))

        // Den Zustand trägt der Nutzer selbst ein, auch „fast neu“; Noten vom Foto entstehen dadurch nicht.
        analysis = analysis.with(facts: analysis.card, grade: "near_mint")
        XCTAssertFalse(analysis.condition.isUnknown)
        XCTAssertEqual(ConditionRow.detail(analysis.condition, showsScores: true, isLarge: true), T("cond.byYou"))
        card.update(to: analysis)
        XCTAssertEqual(card.priceBasis.unit, 210.5)
        XCTAssertTrue(Valuation.singleListing(card).text.contains(T("result.conditionLine", T("grade.near_mint"))))

        // Karte ohne passenden Preis: abgelegt, aber ohne Betrag.
        let plain = try XCTUnwrap(PriceLookupView.collect(LookupHit(id: "x", facts: facts, quote: nil), in: container.mainContext, badges: badges))
        XCTAssertEqual(plain.priceBasis, .unknown)
        XCTAssertNotNil(plain.marketTriedAt)
    }

    // MARK: Fragen neu beantworten

    func testQuestionsCanBeAnsweredAgain() throws {
        let defaults = try XCTUnwrap(UserDefaults(suiteName: "IntroTests"))
        defer { defaults.removePersistentDomain(forName: "IntroTests") }
        defaults.set(2, forKey: "core.stage")
        defaults.set(true, forKey: WelcomePage.seenKey)
        Intro.redoQuestions(defaults)
        XCTAssertEqual(defaults.integer(forKey: "core.stage"), 0)
        XCTAssertTrue(defaults.bool(forKey: WelcomePage.seenKey), "Ohne Begrüßung direkt zu den Fragen")
        Intro.restart(defaults)
        XCTAssertFalse(defaults.bool(forKey: WelcomePage.seenKey))
    }
}
