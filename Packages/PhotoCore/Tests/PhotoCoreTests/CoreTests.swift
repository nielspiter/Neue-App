import XCTest
import ImageIO
import UIKit
import SwiftUI
@testable import PhotoCore
import PhotoCoreShared

final class StreakTests: XCTestCase {
    let calendar = Calendar(identifier: .gregorian)

    func day(_ offset: Int, from now: Date) -> Date {
        calendar.date(byAdding: .day, value: offset, to: now)!
    }

    func testEmpty() {
        let result = Streaks.compute(dates: [], calendar: calendar)
        XCTAssertEqual(result.current, 0)
        XCTAssertEqual(result.best, 0)
    }

    func testCurrentIncludesYesterdayWhenTodayMissing() {
        let now = Date()
        let dates = [day(-1, from: now), day(-2, from: now), day(-3, from: now), day(-6, from: now)]
        let result = Streaks.compute(dates: dates, now: now, calendar: calendar)
        XCTAssertEqual(result.current, 3)
        XCTAssertEqual(result.best, 3)
    }

    func testBrokenStreak() {
        let now = Date()
        let dates = [day(-3, from: now), day(-4, from: now), day(-5, from: now), day(-6, from: now)]
        let result = Streaks.compute(dates: dates, now: now, calendar: calendar)
        XCTAssertEqual(result.current, 0)
        XCTAssertEqual(result.best, 4)
    }

    func testMultipleEntriesSameDay() {
        let now = Date()
        let result = Streaks.compute(dates: [now, now, day(-1, from: now)], now: now, calendar: calendar)
        XCTAssertEqual(result.current, 2)
    }
}

final class AgeGateTests: XCTestCase {
    func testAdult() {
        let year = Calendar.current.component(.year, from: .now)
        XCTAssertTrue(AgeGate.isOldEnough(birthYear: year - 30, minimumAge: 18))
        XCTAssertTrue(AgeGate.isOldEnough(birthYear: year - 18, minimumAge: 18))
        XCTAssertFalse(AgeGate.isOldEnough(birthYear: year - 17, minimumAge: 18))
    }
}

final class AnswersTests: XCTestCase {
    func testTypedAccess() {
        var answers = OnboardingAnswers()
        answers["weight"] = "72.5"
        answers["year"] = "1995"
        answers["allergies"] = "nuts,milk"
        XCTAssertEqual(answers.double("weight"), 72.5)
        XCTAssertEqual(answers.int("year"), 1995)
        XCTAssertEqual(answers.int("weight"), 72)
        XCTAssertEqual(answers.list("allergies"), ["nuts", "milk"])
        XCTAssertEqual(answers.list("missing"), [])
    }
}

final class AnalysisClientTests: XCTestCase {
    struct Sample: Decodable { let name: String }

    func testDemoModeReturnsSample() async throws {
        let client = AnalysisClient(appID: "x", proxy: ProxyConfig(baseURL: nil, sharedSecret: ""), demoResult: Data(#"{"name":"Demo"}"#.utf8))
        XCTAssertTrue(client.isDemo)
        let result = try await client.analyze(Sample.self, imageJPEG: Data())
        XCTAssertEqual(result.name, "Demo")
    }

    func testNotConfiguredWithoutDemo() async {
        let client = AnalysisClient(appID: "x", proxy: ProxyConfig(baseURL: nil, sharedSecret: ""))
        do {
            _ = try await client.analyze(Sample.self, imageJPEG: Data())
            XCTFail("expected error")
        } catch {
            XCTAssertEqual(error as? AnalysisError, .notConfigured)
        }
    }
}

final class PriceTests: XCTestCase {
    func testNormalizedOrdersAndClamps() {
        let estimate = PriceEstimate(low: 30, typical: -5, high: 12, currency: "eur").normalized
        XCTAssertEqual(estimate.low, 0)
        XCTAssertEqual(estimate.typical, 12)
        XCTAssertEqual(estimate.high, 30)
        XCTAssertEqual(estimate.currency, "EUR")
        XCTAssertTrue(PriceEstimate(low: 0, typical: 0, high: 0).isZero)
    }

    func testStrategyAndListingPrice() {
        let estimate = PriceEstimate(low: 18, typical: 25, high: 34)
        XCTAssertEqual(estimate.price(for: .quick), 18)
        XCTAssertEqual(estimate.price(for: .patient), 34)
        // 25 € + 10 % Verhandlungsspielraum = 27,5 → auf 5er gerundet
        XCTAssertEqual(estimate.listingPrice(for: .fair), 30)
    }

    func testFriendlyRounding() {
        XCTAssertEqual(Money.roundedToFriendly(7.4), 7)
        XCTAssertEqual(Money.roundedToFriendly(43), 45)
        XCTAssertEqual(Money.roundedToFriendly(234), 230)
        XCTAssertEqual(Money.roundedToFriendly(1234), 1250)
        XCTAssertEqual(Money.roundedToFriendly(-3), 0)
    }

    func testQuoteDecodesFromProxyFormat() throws {
        let json = #"{"marketplace":"vinted","low":10,"typical":14,"high":20,"sell_days":6,"note":"x"}"#
        let quote = try JSONDecoder().decode(MarketQuote.self, from: Data(json.utf8))
        XCTAssertEqual(quote.sellDays, 6)
        XCTAssertEqual(quote.estimate(currency: "EUR").typical, 14)
    }

    func testMoneyFormatting() {
        let german = Locale(identifier: "de_DE")
        XCTAssertEqual(Money.format(24, currency: "EUR", locale: german).replacingOccurrences(of: "\u{00A0}", with: " "), "24 €")
        XCTAssertEqual(Money.range(PriceEstimate(low: 18, typical: 25, high: 30), locale: german).replacingOccurrences(of: "\u{00A0}", with: " "), "18–30 €")
    }
}

final class MarketplaceTests: XCTestCase {
    func testSearchLinks() {
        XCTAssertEqual(Marketplaces.vinted.searchURL(for: "Levi's 501 Jeans")?.absoluteString,
                       "https://www.vinted.de/catalog?search_text=Levi%27s%20501%20Jeans")
        XCTAssertEqual(Marketplaces.kleinanzeigen.searchURL(for: "Levi's 501 Jeans")?.absoluteString,
                       "https://www.kleinanzeigen.de/s-levi-s-501-jeans/k0")
        XCTAssertNil(Marketplaces.ebay.searchURL(for: "   "))
        XCTAssertNotNil(Marketplaces.ebay.searchURL(for: "Größe M & mehr"))
    }

    func testPayout() {
        XCTAssertEqual(Marketplaces.vinted.payout(price: 20), 20)
        XCTAssertEqual(Marketplaces.cardmarket.payout(price: 100), 95, accuracy: 0.001)
        XCTAssertEqual(Marketplaces.cardmarket.payout(price: 1, shippingPaidBySeller: 5), 0)
        XCTAssertNil(Marketplaces.find("gibtsnicht"))
        XCTAssertEqual(Marketplaces.find("Vinted")?.id, "vinted")
    }
}

final class AnalysisErrorTests: XCTestCase {
    func testEveryErrorHasText() {
        for error in [AnalysisError.notConfigured, .offline, .rateLimited, .server(retryable: true), .unreadable] {
            XCTAssertFalse((error.errorDescription ?? "").isEmpty)
        }
    }
}

final class PhotoQualityTests: XCTestCase {
    func testDarkBlurryAndSharp() {
        let side = 64
        let black = [UInt8](repeating: 4, count: side * side)
        XCTAssertEqual(PhotoQuality.issue(gray: black, width: side, height: side), .tooDark)

        let flat = [UInt8](repeating: 128, count: side * side)
        XCTAssertEqual(PhotoQuality.issue(gray: flat, width: side, height: side), .tooBlurry)

        var checker = [UInt8](repeating: 0, count: side * side)
        for y in 0..<side {
            for x in 0..<side where ((x / 4) + (y / 4)) % 2 == 0 {
                checker[y * side + x] = 230
            }
        }
        XCTAssertNil(PhotoQuality.issue(gray: checker, width: side, height: side))
        XCTAssertNil(PhotoQuality.issue(gray: [], width: 0, height: 0))
    }
}

final class ResultCacheTests: XCTestCase {
    func testKeyDependsOnPhotoAndContext() {
        let photo = Data([1, 2, 3])
        let base = ResultCache.key(appID: "a", locale: "de", region: "DE", context: ["x": "1", "y": "2"], images: [photo])
        XCTAssertEqual(base, ResultCache.key(appID: "a", locale: "de", region: "DE", context: ["y": "2", "x": "1"], images: [photo]))
        XCTAssertNotEqual(base, ResultCache.key(appID: "a", locale: "de", region: "DE", context: ["x": "1"], images: [photo]))
        XCTAssertNotEqual(base, ResultCache.key(appID: "a", locale: "de", region: "DE", context: ["x": "1", "y": "2"], images: [Data([1, 2, 4])]))
        XCTAssertNotEqual(base, ResultCache.key(appID: "b", locale: "de", region: "DE", context: ["x": "1", "y": "2"], images: [photo]))
        XCTAssertEqual(base.count, 64)
    }

    func testStoreLoadExpireAndClear() {
        let folder = FileManager.default.temporaryDirectory.appendingPathComponent("cache-test-\(UUID().uuidString)", isDirectory: true)
        let data = Data(#"{"result":{"name":"x"}}"#.utf8)
        XCTAssertNil(ResultCache.load("k", in: folder))
        ResultCache.store(data, for: "k", in: folder)
        XCTAssertEqual(ResultCache.load("k", in: folder), data)
        XCTAssertNil(ResultCache.load("k", now: Date().addingTimeInterval(ResultCache.maxAge + 60), in: folder))
        ResultCache.clear(in: folder)
        XCTAssertNil(ResultCache.load("k", in: folder))
    }
}

final class TrustTests: XCTestCase {
    func testConfidenceReadsLoosely() throws {
        XCTAssertEqual(Confidence("HIGH"), .high)
        XCTAssertEqual(Confidence("mittel"), .medium)
        XCTAssertEqual(Confidence("whatever"), .low)
        XCTAssertEqual(Confidence(nil), .low)
        struct Box: Decodable { let c: Confidence }
        XCTAssertEqual(try JSONDecoder().decode(Box.self, from: Data(#"{"c":"medium"}"#.utf8)).c, .medium)
        XCTAssertEqual(try JSONDecoder().decode(Box.self, from: Data(#"{"c":"???"}"#.utf8)).c, .low)
    }

    func testRangeText() {
        XCTAssertEqual(EstimateRange.text(low: 420, high: 560) { "\(Int($0)) kcal" }, "420–560 kcal")
        XCTAssertEqual(EstimateRange.text(low: 5, high: 5) { "\(Int($0)) g" }, "5 g")
        XCTAssertEqual(EstimateRange.text(low: 2, high: 3) { "\(Int($0))" }, "2–3")
    }

    func testCorrections() {
        XCTAssertNil(Corrections.text([:]))
        XCTAssertNil(Corrections.text(["Marke": "  "]))
        XCTAssertEqual(Corrections.text(["Marke": "Levi's", "": "hat ein Loch", "Material": "Wolle"]),
                       "hat ein Loch; Marke: Levi's; Material: Wolle")
        let fields = [CorrectionField(label: "Marke", value: "Zara"), CorrectionField(label: "Größe", value: "M")]
        let changes = CorrectionSheet.changes(fields: fields, values: ["Marke": "Mango", "Größe": "M "], freeText: " ")
        XCTAssertEqual(changes, ["Marke": "Mango"])
    }
}

final class ConsentAndConfigTests: XCTestCase {
    func testConsentIsBoundToService() {
        let defaults = UserDefaults(suiteName: "consent-test-\(UUID().uuidString)")!
        XCTAssertFalse(AIConsent.isGiven(for: .openAI, defaults: defaults))
        AIConsent.give(for: .openAI, defaults: defaults)
        XCTAssertTrue(AIConsent.isGiven(for: .openAI, defaults: defaults))
        XCTAssertFalse(AIConsent.isGiven(for: .anthropic, defaults: defaults))
        AIConsent.withdraw(defaults: defaults)
        XCTAssertFalse(AIConsent.isGiven(for: .openAI, defaults: defaults))
    }

    /// 0 Gratis-Auswertungen sind erlaubt (Auswertung nur im Test oder mit Premium), negative Werte nicht.
    func testFreeScansMayBeZero() {
        let config = AppConfig(
            id: "x", displayName: "X", theme: .default, freeScans: 0,
            subscriptions: SubscriptionConfig(yearlyID: "y"),
            legal: LegalLinks(privacy: URL(string: "https://example.com")!, terms: LegalLinks.appleStandardTerms),
            proxy: ProxyConfig(baseURL: nil, sharedSecret: "")
        )
        XCTAssertEqual(config.freeScans, 0)
        XCTAssertEqual(config.aiService, .openAI)
        // Kennungen, an denen der Proxy die zugestimmten Dienste erkennt.
        XCTAssertEqual(AIService.openAI.id, "openai")
        XCTAssertEqual(AIService.anthropic.id, "anthropic")
        XCTAssertEqual(AIService.google.id, "google")
        let negative = AppConfig(
            id: "x", displayName: "X", theme: .default, freeScans: -2,
            subscriptions: SubscriptionConfig(yearlyID: "y"),
            legal: LegalLinks(privacy: URL(string: "https://example.com")!, terms: LegalLinks.appleStandardTerms),
            proxy: ProxyConfig(baseURL: nil, sharedSecret: "")
        )
        XCTAssertEqual(negative.freeScans, 0)
    }
}

final class CoreTextTests: XCTestCase {
    func testAppCanSetOwnWording() {
        let standard = CoreText.current("consent.agree")
        XCTAssertFalse(standard.isEmpty)
        CoreText.overrides = ["consent.agree": "Passt, los geht's", "consent.send.title": "Auswertung durch %@"]
        XCTAssertEqual(CoreText.current("consent.agree"), "Passt, los geht's")
        XCTAssertEqual(L("consent.send.title", "OpenAI"), "Auswertung durch OpenAI")
        CoreText.overrides = [:]
        XCTAssertEqual(CoreText.current("consent.agree"), standard)
        XCTAssertEqual(LayoutVariants(paywall: .comparison).resolvedConsent, .cards)
        XCTAssertEqual(LayoutVariants(paywall: .comparison, consent: .panel).resolvedConsent, .panel)
    }
}

final class PlanOfferTests: XCTestCase {
    func testSamplesFollowTheAppsPlansAndNeverStartWithWeekly() {
        let all = PlanOffer.samples(for: SubscriptionConfig(yearlyID: "y", monthlyID: "m", weeklyID: "w"))
        XCTAssertEqual(all.map(\.id), ["y", "m"])
        XCTAssertTrue(all[0].isYearly)
        XCTAssertNotNil(all[0].weeklyEquivalent)
        XCTAssertNil(all[0].product)
        let yearlyOnly = PlanOffer.samples(for: SubscriptionConfig(yearlyID: "y"))
        XCTAssertEqual(yearlyOnly.count, 1)
    }

    func testClockIsNotShiftedWithoutTestArgument() {
        XCTAssertEqual(CoreClock.now.timeIntervalSinceNow, 0, accuracy: 5)
    }
}

/// Datenweg (Messlatte 3.0): Vor der Zustimmung und nach dem Widerruf geht kein Aufruf ab,
/// und verschickte Fotos tragen keine Ortsangaben.
final class DataPathTests: XCTestCase {
    final class Recorder: URLProtocol {
        static var requests = 0
        override class func canInit(with request: URLRequest) -> Bool { true }
        override class func canonicalRequest(for request: URLRequest) -> URLRequest { request }
        override func startLoading() {
            Self.requests += 1
            let response = HTTPURLResponse(url: request.url!, statusCode: 200, httpVersion: nil, headerFields: nil)!
            client?.urlProtocol(self, didReceive: response, cacheStoragePolicy: .notAllowed)
            client?.urlProtocol(self, didLoad: Data(#"{"result":{"ok":true}}"#.utf8))
            client?.urlProtocolDidFinishLoading(self)
        }
        override func stopLoading() {}
    }

    struct Answer: Decodable { let ok: Bool }

    func testNoRequestWithoutConsentAndAfterWithdrawal() async throws {
        let configuration = URLSessionConfiguration.ephemeral
        configuration.protocolClasses = [Recorder.self]
        let service = AIService(name: "Test-KI-\(UUID().uuidString)", privacy: URL(string: "https://example.com")!)
        let client = AnalysisClient(
            appID: "datapath-\(UUID().uuidString)",
            proxy: ProxyConfig(baseURL: URL(string: "https://proxy.invalid"), sharedSecret: "x"),
            consentService: service, session: URLSession(configuration: configuration)
        )
        Recorder.requests = 0
        AIConsent.withdraw()
        do {
            _ = try await client.analyze(Answer.self, imageJPEG: Data([1, 2, 3]))
            XCTFail("Ohne Zustimmung darf nichts verschickt werden")
        } catch let error as AnalysisError {
            XCTAssertEqual(error, .consentMissing)
        }
        XCTAssertEqual(Recorder.requests, 0)

        AIConsent.give(for: service)
        let answer = try await client.analyze(Answer.self, imageJPEG: Data([4, 5, 6]))
        XCTAssertTrue(answer.ok)
        XCTAssertEqual(Recorder.requests, 1)

        AIConsent.withdraw()
        do {
            _ = try await client.analyze(Answer.self, imageJPEG: Data([7, 8, 9]))
            XCTFail("Nach dem Widerruf darf nichts verschickt werden")
        } catch let error as AnalysisError {
            XCTAssertEqual(error, .consentMissing)
        }
        XCTAssertEqual(Recorder.requests, 1)
    }

    func testUploadedPhotoCarriesNoLocationOrCameraData() throws {
        let image = ImagePrep.placeholder(color: .red, size: CGSize(width: 200, height: 200))
        let jpeg = try XCTUnwrap(ImagePrep.uploadJPEG(image))
        let source = try XCTUnwrap(CGImageSourceCreateWithData(jpeg as CFData, nil))
        let properties = CGImageSourceCopyPropertiesAtIndex(source, 0, nil) as? [CFString: Any] ?? [:]
        XCTAssertNil(properties[kCGImagePropertyGPSDictionary])
        XCTAssertNil(properties[kCGImagePropertyTIFFDictionary].flatMap { ($0 as? [CFString: Any])?[kCGImagePropertyTIFFModel] })
    }
}

final class OneTimeOfferTests: XCTestCase {
    func testOneTimeOffersComeFirstAndAreLabelledAsOneTime() {
        let config = SubscriptionConfig(yearlyID: "y", oneTime: OneTimeOffers(passID: "p", passDays: 30, packID: "k", packScans: 20))
        let offers = PlanOffer.samples(for: config)
        XCTAssertEqual(offers.map(\.id), ["p", "k", "y"])
        XCTAssertTrue(offers[0].isOneTime)
        XCTAssertEqual(offers[1].oneTime, .pack(scans: 20))
        XCTAssertFalse(offers[2].isOneTime)
        XCTAssertEqual(config.allIDs.sorted(), ["k", "p", "y"])
    }

    func testAppWithoutSubscription() {
        let config = SubscriptionConfig(oneTime: OneTimeOffers(lifetimeID: "l"))
        XCTAssertEqual(config.subscriptionIDs, [])
        XCTAssertEqual(PlanOffer.samples(for: config).map(\.id), ["l"])
    }
}

final class DarkModeAccentTests: XCTestCase {
    func testVeryDarkAccentIsLiftedAndBrightOneIsKept() {
        let navy = Theme.lifted(red: 0.10, green: 0.14, blue: 0.30)
        XCTAssertGreaterThanOrEqual(Theme.luminance(red: navy.red, green: navy.green, blue: navy.blue), 0.2)
        let orange = Theme.lifted(red: 1.0, green: 0.55, blue: 0.1)
        XCTAssertEqual(orange.red, 1.0, accuracy: 0.001)
        XCTAssertEqual(orange.blue, 0.1, accuracy: 0.001)
    }
}

final class PhotoStudioTests: XCTestCase {
    func testComposePutsSubjectOnSquareOpaqueCanvasWithMargin() throws {
        let format = UIGraphicsImageRendererFormat()
        format.scale = 1
        let subject = UIGraphicsImageRenderer(size: CGSize(width: 100, height: 50), format: format).image { context in
            UIColor.red.setFill()
            context.fill(CGRect(x: 0, y: 0, width: 100, height: 50))
        }
        let cut = try XCTUnwrap(subject.cgImage)
        let studio = PhotoStudio.compose(cut, backdrop: .white, margin: 0.1, shadow: false)
        XCTAssertEqual(studio.size.width, 120, accuracy: 0.5)
        XCTAssertEqual(studio.size.height, 120, accuracy: 0.5)
    }

    func testUprightShrinksLargePhotos() {
        let format = UIGraphicsImageRendererFormat()
        format.scale = 1
        let big = UIGraphicsImageRenderer(size: CGSize(width: 4000, height: 2000), format: format).image { _ in }
        let small = PhotoStudio.upright(big, maxSide: 2048)
        XCTAssertEqual(small.size.width, 2048, accuracy: 1)
        XCTAssertEqual(small.size.height, 1024, accuracy: 1)
    }
}

final class PlanBadgeTests: XCTestCase {
    func testCheaperPerMonthOnlyWhenTrue() {
        XCTAssertTrue(PlanOffer.yearlyIsCheaperPerMonth(yearly: 29.99, monthly: 4.99))
        XCTAssertFalse(PlanOffer.yearlyIsCheaperPerMonth(yearly: 60, monthly: 4.99))
        let both = PlanOffer.samples(for: SubscriptionConfig(yearlyID: "y", monthlyID: "m"))
        XCTAssertNotNil(both.first { $0.isYearly }?.badge)
        let yearlyOnly = PlanOffer.samples(for: SubscriptionConfig(yearlyID: "y"))
        XCTAssertNil(yearlyOnly.first?.badge)
    }

    /// Monatspreis in Zahlen nur, wenn die App einen Satz dafür mitgibt; sonst bleibt der bisherige Text.
    func testYearlyBadgeCanNameTheMonthlyPrice() {
        XCTAssertEqual(PlanOffer.yearlyBadge(perMonth: "2,58 €", format: "%@ im Monat"), "2,58 € im Monat")
        XCTAssertEqual(PlanOffer.yearlyBadge(perMonth: "2,58 €", format: nil), L("plan.cheaperPerMonth"))
        XCTAssertEqual(PlanOffer.yearlyBadge(perMonth: "2,58 €", format: "ohne Platz"), L("plan.cheaperPerMonth"))
        let config = SubscriptionConfig(yearlyID: "y", monthlyID: "m")
        let named = PlanOffer.samples(for: config, monthlyPriceFormat: "%@ im Monat").first { $0.isYearly }?.badge ?? ""
        XCTAssertTrue(named.hasSuffix(" im Monat"), named)
        XCTAssertNil(PaywallContent(headline: "H", benefits: []).monthlyPriceFormat)
    }
}

final class ProceedsTests: XCTestCase {
    func testProceedsWithFeeAndOpenShipping() {
        let market = Marketplace(id: "x", name: "X", systemImage: "tag", tint: .blue, fee: SellerFee(percent: 0.1, fixed: 0.5),
                                 buyerPaysShipping: false, searchURLTemplate: "https://example.com/?q={q}")
        let open = market.proceeds(price: 30)
        XCTAssertTrue(open.isShippingOpen)
        XCTAssertEqual(open.net, 26.5, accuracy: 0.001)
        let known = market.proceeds(price: 30, sellerShipping: 4.5)
        XCTAssertFalse(known.isShippingOpen)
        XCTAssertEqual(known.net, 22, accuracy: 0.001)
        XCTAssertFalse(Marketplaces.vinted.proceeds(price: 30).isShippingOpen)
    }
}

final class RedactionTests: XCTestCase {
    func testNameLineInHeaderIsCoveredToTheRightEdgeAndBodyIsLeftAlone() {
        let lines: [(String, CGRect)] = [
            ("Name: ________", CGRect(x: 0.1, y: 0.05, width: 0.3, height: 0.03)),
            ("Aufgabe 1: Nenne den Namen des Flusses", CGRect(x: 0.1, y: 0.6, width: 0.6, height: 0.03))
        ]
        let rects = Redaction.rects(from: lines, config: RedactionConfig())
        XCTAssertEqual(rects.count, 1)
        XCTAssertEqual(rects[0].maxX, 1, accuracy: 0.001)
        XCTAssertLessThan(rects[0].minY, 0.05)
    }

    /// Wie viele der Zeilen geschwärzt würden, wenn jede für sich oben auf der Seite steht.
    private func covered(_ lines: [String], _ keywords: [String]) -> [String] {
        let config = RedactionConfig(keywords: keywords, searchedTopShare: 1)
        return lines.filter { !Redaction.rects(from: [($0, CGRect(x: 0.1, y: 0.1, width: 0.5, height: 0.03))], config: config).isEmpty }
    }

    /// Eigene Stichwörter der Brief-App, damit eine Änderung hier auch dort auffällt.
    private let briefFields = ["geburtsdatum", "geb.", "versichertennummer", "sozialversicherungsnummer", "rentenversicherungsnummer", "date of birth", "social security"]

    func testRemovingARecognisedBarAsksOnlyWhenWanted() {
        let found = CGRect(x: 0.1, y: 0.1, width: 0.9, height: 0.05)
        let drawn = CGRect(x: 0.3, y: 0.5, width: 0.2, height: 0.05)
        let asking = RedactionConfig(confirmRemoval: .init(question: "Entfernen?", button: "Ja"))
        XCTAssertTrue(Redaction.asksBeforeRemoving(found, recognised: [found], config: asking))
        XCTAssertFalse(Redaction.asksBeforeRemoving(drawn, recognised: [found], config: asking))
        XCTAssertNil(RedactionConfig().confirmRemoval)
        XCTAssertFalse(Redaction.asksBeforeRemoving(found, recognised: [found], config: RedactionConfig()))
    }

    func testKeywordsMatchWholeWordsOnly() {
        XCTAssertEqual(covered(["Ergeb. der Blutgasanalyse", "Ergeb.: 12 Punkte", "DNA zu mRNA im Zellkern", "Patientenaufklärung vor dem Eingriff"], ["geb.", "mrn", "patient"]), [])
        XCTAssertEqual(covered(["Klassenarbeit Nr. 3", "Namen und Begriffe", "Classroom rules", "Der Datumsstempel"], RedactionConfig.nameFields), [])
        XCTAssertEqual(covered(["Accounting für Anfänger"], RedactionConfig.letterFields), [])
    }

    func testRealFieldsAreStillFound() {
        let names = ["Name:", "Name: ________", "Name Erika Beispiel", "Vor- und Nachname:", "Name, Vorname", "Klasse: 7b", "Klasse 7b", "Datum: 01.02.2026",
                     "Schüler/in: Erika", "Schülerin: Erika", "Student: Erika", "Class 7b", "Date: 02/01/2026",
                     "Familienname: Beispiel", "Schülername ______", "Geburtsdatum: 01.02.1950", "Geburtsdatum 01.02.1950", "Surname: Beispiel"]
        XCTAssertEqual(covered(names, RedactionConfig.nameFields), names)
        let letters = ["Kunden-Nr. 4711", "Kunden-Nr.: 4711", "Kundennummer 4711", "Ihre Kundennummer: 4711", "Aktenzeichen: AZ 12/34", "IBAN DE00 0000", "IBAN: DE00",
                       "Steuernummer 12/345", "Geburtsdatum: 01.02.1950", "Versichertennummer: A123", "Krankenversichertennummer A123", "Customer number: 4711", "Account: 4711"]
        XCTAssertEqual(covered(letters, RedactionConfig.letterFields), letters)
        let brief = ["Geb.-Datum: 01.02.1950", "geb. 01.02.1950", "geb.: 01.02.1950", "(geb. am 01.02.1950)", "Geburtsdatum 01.02.1950", "Krankenversichertennummer: A123",
                     "Sozialversicherungsnummer: 12", "Rentenversicherungsnummer 12", "Date of birth: 02/01/1950", "Social security number"]
        XCTAssertEqual(covered(brief, briefFields), brief)
    }

    /// Eigene Stichwörter der Korrektur-App.
    private let schoolFields = RedactionConfig.nameFields + [
        "nom :", "nom:", "nom et", "prénom", "prenom", "classe", "élève", "eleve", "nombre:", "nombre :", "nombre y", "apellido", "curso", "fecha", "alumno", "alumna",
        "nome:", "nome :", "nome e", "cognome", "alunno", "alunna", "data:", "data :", "apelido", "turma", "aluno", "aluna", "naam", "klas:", "klas :", "leerling",
        "imię", "imie i", "nazwisko", "klasa", "uczeń", "uczen:", "uczennica"
    ]

    /// Kopfzeilen, die schon die alte Suche nach Wortteilen geschwärzt hat. Jede steht hier fest und muss schwarz bleiben.
    func testEveryHeaderCoveredBeforeStaysCovered() {
        let school = [
            "Name: Mia", "Name Mia Beispiel", "Klasse 4b", "Student: Tom", "Nom : Léa", "Prénom", "Nombre: Ana", "Apellidos", "Cognome", "Nome: Rita", "Turma 5", "Naam: Daan", "Klas: 6",
            "Imię i nazwisko", "Klasa 3", "Namen: Lena, Max", "Namen Lena, Max", "Vornamen: Lena, Max", "Nachnamen: Beispiel", "Vor- und Nachnamen: Lena Beispiel", "Names: Tom, Ann", "Students: Tom, Ann",
            "Classes: 7a, 7b", "Dates: 01.02.", "Apellidos: García", "Apellido: García", "Alumnos: Ana, Luis", "Alumnas: Ana, Eva", "Alunos: Rita, Rui", "Élèves : Léa, Paul", "Prénoms : Léa, Paul",
            "Leerlingen: Daan, Sem", "Schülerinnen: Lena, Mia", "Schülern: Lena", "Familienname Beispiel", "Familienname: Beispiel", "Schülername Lena", "Schülername", "Schülernamen: Lena, Max",
            "Surname Smith", "Surname", "Voornaam Daan", "Voornaam: Daan", "Achternaam Jansen", "Achternaam", "Nombre y apellidos: Ana García", "Nom et prénom : Léa Martin", "Nome e cognome: Rita Rossi",
            "Dein Vorname Lena", "Vor- und Familienname Beispiel", "Geburtsdatum 01.02.2015", "Abgabedatum: 3. Mai", "Schulklasse 7b", "Klassenarbeit Lena Beispiel 7b", "Klassenlehrer: Frau Muster",
            "Zuname: Muster", "Zuname Muster", "Zuname", "Vor- und Zuname: Mia Muster", "Vor-/Zuname: Mia Muster", "Vor- u. Zuname Mia Muster", "Zu- und Vorname: Muster Mia",
            "Namen der Gruppe: Mia, Ben", "Namen aller Gruppenmitglieder: Lena, Max", "Names of group members: Tom, Ann", "Prénoms des élèves : Léa, Tom",
            "Namen lena, max", "Leerlingen daan en eva", "Alumnos ana y luis",
            "Klassenarbeit Nr. 1 Mia Muster 7b", "Klassenarbeit von Mia Muster", "Klassenbuch-Nr. 12 Mia Muster",
            "Schülernummer 4711", "Schülernr. 12", "Leerlingnummer 12345"
        ]
        XCTAssertEqual(school.filter { !covered([$0], schoolFields).contains($0) }, [])
        let letters = [
            "Kundennummer: 4711", "Kundennummern 4711, 4712", "Kunden-Nr. 4711", "Aktenzeichen: AZ 12/34", "IBAN DE00 0000", "Steuernummer 12/345", "Umsatzsteuernummer DE000000000", "Geburtsdatum 01.02.1950",
            "Versichertennummer: A123", "Krankenversichertennummer A123", "Customer number: 4711", "Account: 4711", "Accountinhaber Erika Beispiel"
        ]
        XCTAssertEqual(letters.filter { !covered([$0], RedactionConfig.letterFields).contains($0) }, [])
        let brief = [
            "Geb.-Datum: 01.02.1950", "Erika Beispiel, geb. 01.02.1950", "Geburtsdatum: 01.02.1950", "Krankenversichertennummer (KVNR) A123456789", "Ihre Krankenversichertennummer lautet A123456789",
            "Krankenversichertennummer – A123456789", "Versichertennummern: A123, A456", "Rentenversicherungsnummern 12", "Rentenversicherungsnummer: 12", "Sozialversicherungsnummer 12", "Date of birth 02/01/1950",
            "Social security number: 000"
        ]
        XCTAssertEqual(brief.filter { !covered([$0], briefFields).contains($0) }, [])
    }

    func testLearningTextStaysFree() {
        let lines = ["Update der Leitlinie", "Update: neue Regeln", "Les nombres décimaux", "Names of the rivers", "Namen der Flüsse", "Klassenarbeit Nr. 3", "Klassenstufe 7", "Classroom rules",
                     "Der Datumsstempel", "Ergeb. der Blutgasanalyse", "Aufgabe 1: Rechne aus"]
        XCTAssertEqual(covered(lines, schoolFields + ["geb."]), [])
        XCTAssertEqual(covered(["DNA zu mRNA im Zellkern", "mRNA: Aufbau", "Ergeb.: 12 Punkte", "Der Patient zeigt eine Dyspnoe", "Patient mit Fieber"], ["mrn", "geb.", "patient:"]), [])
        XCTAssertEqual(covered(["Patient Müller, Hans", "Patient Hans Müller, 58 J."], ["patient:"]).count, 2)
    }

    /// Das Feldwort steht allein; der Name daneben oder darunter ist eine eigene Zeile und wird mit geschwärzt.
    func testNameOnItsOwnLineIsCovered() {
        func box(_ x: CGFloat, _ y: CGFloat, _ width: CGFloat) -> CGRect { CGRect(x: x, y: y, width: width, height: 0.03) }
        func isCovered(_ entry: CGRect, _ lines: [(String, CGRect)]) -> Bool {
            Redaction.rects(from: lines, config: RedactionConfig(keywords: schoolFields)).contains { Redaction.covers($0, entry) }
        }
        for label in ["Name", "Name:", "Achternaam", "Apellidos", "Schülername", "Namen:", "Vor- und Nachname"] {
            // Daneben, ein Stück höher geschrieben, und darunter.
            XCTAssertTrue(isCovered(box(0.5, 0.085, 0.2), [(label, box(0.1, 0.1, 0.2)), ("Lena", box(0.5, 0.085, 0.2))]), label)
            XCTAssertTrue(isCovered(box(0.12, 0.14, 0.2), [(label, box(0.1, 0.1, 0.2)), ("Lena Beispiel", box(0.12, 0.14, 0.2))]), label)
        }
        // Kopf einer Tabelle: Jeder Eintrag steht unter seinem Feldwort.
        let table = [("Name", box(0.1, 0.1, 0.1)), ("Klasse", box(0.5, 0.1, 0.1)), ("Lena Beispiel", box(0.1, 0.14, 0.2)), ("7b", box(0.5, 0.14, 0.05))]
        XCTAssertTrue(isCovered(box(0.1, 0.14, 0.2), table))
        XCTAssertTrue(isCovered(box(0.5, 0.14, 0.05), table))
        // Aufgaben und Sätze unter dem Kopf bleiben frei, ebenso alles unter einem ausgefüllten Feld.
        for text in ["Aufgabe 1", "1. Rechne aus", "Wie heißt der Fluss?", "Lies den Text und beantworte die Fragen"] {
            XCTAssertFalse(isCovered(box(0.1, 0.14, 0.2), [("Datum", box(0.1, 0.1, 0.1)), (text, box(0.1, 0.14, 0.2))]), text)
        }
        XCTAssertFalse(isCovered(box(0.1, 0.14, 0.2), [("Name: Lena", box(0.1, 0.1, 0.2)), ("Brüche kürzen", box(0.1, 0.14, 0.2))]))
    }

    /// Unter einem leeren Feld wird nur schwarz, was ein Eintrag sein kann, und nur so breit wie die Zeile.
    func testOnlyAnEntryBelowAnEmptyFieldIsCovered() {
        func box(_ x: CGFloat, _ y: CGFloat, _ width: CGFloat) -> CGRect { CGRect(x: x, y: y, width: width, height: 0.03) }
        func bars(_ label: String, _ below: [(String, CGRect)]) -> [CGRect] {
            Redaction.rects(from: [(label, box(0.1, 0.1, 0.1))] + below, config: RedactionConfig(keywords: schoolFields + ["zuname"]))
        }
        for text in ["3+4=7", "3 + 4 =", "12 · 3", "Bruchrechnen", "Die Eiszeit", "120,00 Euro", "45 €"] {
            for label in ["Name:", "Datum:"] {
                XCTAssertEqual(bars(label, [(text, box(0.1, 0.14, 0.2))]).count, 1, text)
            }
        }
        for text in ["Mia", "mia muster", "Muster, Mia", "Das Gupta", "La Rosa", "De Vries", "7b", "3.5.2026", "3/5", "12-03-2026", "+43 660 000", "*04.05.1961"] {
            let entry = box(0.1, 0.14, 0.2)
            let found = bars("Name:", [(text, entry)])
            XCTAssertTrue(found.contains { Redaction.covers($0, entry) }, text)
            // Rechts daneben bleibt das Blatt lesbar.
            XCTAssertFalse(found.contains { $0.minY > 0.12 && $0.maxX > 0.35 }, text)
        }
        // Vor- und Nachname als zwei erkannte Zeilen, die linke etwas tiefer; der Betrag daneben bleibt frei.
        let first = box(0.1, 0.145, 0.1), last = box(0.22, 0.14, 0.15), amount = box(0.6, 0.14, 0.2)
        let found = bars("Name:", [("Mia", first), ("Muster", last), ("120,00 Euro", amount)])
        XCTAssertTrue(found.contains { Redaction.covers($0, first) })
        XCTAssertTrue(found.contains { Redaction.covers($0, last) })
        XCTAssertFalse(found.contains { $0.minY > 0.12 && $0.intersects(amount) })
    }

    func testApplyDrawsBlackAndKeepsSize() throws {
        let format = UIGraphicsImageRendererFormat()
        format.scale = 1
        let white = UIGraphicsImageRenderer(size: CGSize(width: 100, height: 100), format: format).image { context in
            UIColor.white.setFill()
            context.fill(CGRect(x: 0, y: 0, width: 100, height: 100))
        }
        let redacted = Redaction.apply([CGRect(x: 0, y: 0, width: 1, height: 0.5)], to: white)
        XCTAssertEqual(redacted.size.width, 100, accuracy: 0.5)
        let cgImage = try XCTUnwrap(redacted.cgImage)
        let pixels = try XCTUnwrap(cgImage.dataProvider?.data as Data?)
        // Erster Bildpunkt (oben links) liegt im Balken, der erste der letzten Zeile darunter.
        XCTAssertLessThan(pixels[0], 10)
        XCTAssertLessThan(pixels[1], 10)
        let lastRow = cgImage.bytesPerRow * (cgImage.height - 1)
        XCTAssertGreaterThan(pixels[lastRow + 1], 245)
    }

    func testDragIsNormalizedAndClamped() {
        let rect = RedactionView.normalized(from: CGPoint(x: 150, y: 20), to: CGPoint(x: 50, y: 60), in: CGSize(width: 100, height: 200))
        XCTAssertEqual(rect.minX, 0.5, accuracy: 0.001)
        XCTAssertEqual(rect.maxX, 1, accuracy: 0.001)
        XCTAssertEqual(rect.height, 0.2, accuracy: 0.001)
    }
}

final class LevelReadingTests: XCTestCase {
    func testUprightAndTilted() {
        let straight = LevelReading(gravityX: 0, y: -1, z: 0)
        XCTAssertFalse(straight.isFlat)
        XCTAssertTrue(straight.isLevel)
        XCTAssertEqual(straight.deviation, 0, accuracy: 0.01)

        // Zehn Grad nach rechts gekippt.
        let tilted = LevelReading(gravityX: sin(10 * Double.pi / 180), y: -cos(10 * Double.pi / 180), z: 0)
        XCTAssertFalse(tilted.isLevel)
        XCTAssertEqual(tilted.roll, 10, accuracy: 0.01)
        XCTAssertEqual(LevelReading(gravityX: -sin(10 * Double.pi / 180), y: -cos(10 * Double.pi / 180), z: 0).roll, -10, accuracy: 0.01)
    }

    func testFlat() {
        let flat = LevelReading(gravityX: 0, y: 0, z: -1)
        XCTAssertTrue(flat.isFlat)
        XCTAssertTrue(flat.isLevel)
        // Zwölf Grad aus der Waagerechten: liegt noch „flach", ist aber nicht gerade.
        let off = LevelReading(gravityX: 0, y: -sin(12 * Double.pi / 180), z: -cos(12 * Double.pi / 180))
        XCTAssertTrue(off.isFlat)
        XCTAssertFalse(off.isLevel)
        XCTAssertEqual(off.deviation, 12, accuracy: 0.01)
        // Ohne Messwert (alles null) stürzt nichts ab.
        _ = LevelReading(gravityX: 0, y: 0, z: 0)
    }

    /// Für das Belegfoto (`-shotLevel YES`) liefert der Start sofort einen Messwert, ohne Sensor.
    @MainActor
    func testShotLevelGivesReadingOnStart() {
        UserDefaults.standard.set(true, forKey: "shotLevel")
        defer { UserDefaults.standard.removeObject(forKey: "shotLevel") }
        let model = LevelModel()
        XCTAssertNil(model.reading)
        model.start()
        XCTAssertNotNil(model.reading)
        XCTAssertFalse(model.reading?.isLevel ?? true)
        model.stop()
    }
}

final class PremiumDesignTests: XCTestCase {
    func testPremiumThemeFollowsTheGuide() {
        let theme = Theme.premium(accent: .black)
        XCTAssertEqual(theme.system, .premium)
        XCTAssertEqual(theme.cornerRadius, 16)
        XCTAssertEqual(theme.layout.shell, .quiet)
        XCTAssertEqual(theme.layout.discovery, .calm)
        XCTAssertEqual(theme.layout.paywall, .calm)
        // Bestehende Apps bleiben beim bisherigen System.
        XCTAssertEqual(Theme.default.system, .classic)
    }

    func testContrast() {
        XCTAssertEqual(Theme.contrast(.black, .white), 21, accuracy: 0.1)
        XCTAssertEqual(Theme.contrast(.white, .white), 1, accuracy: 0.01)
        XCTAssertLessThan(Theme.contrast(Color(red: 1, green: 0.8, blue: 0), .white), 4.5)
    }

    func testTrendKeepsGapsAndSinglePoints() {
        let day: TimeInterval = 86_400
        let start = Date(timeIntervalSince1970: 1_800_000_000)
        func point(_ offset: Double, _ value: Double?) -> TrendPoint { TrendPoint(date: start.addingTimeInterval(offset * day), value: value) }
        // Zwei Messungen, Lücke, eine Messung: zwei Stücke, das zweite ist ein einzelner Punkt.
        let points = [point(0, 70), point(1, 70.4), point(2, nil), point(3, 71)]
        XCTAssertEqual(TrendMath.segments(points), [[0, 1], [3]])
        XCTAssertEqual(TrendMath.segments([point(0, nil)]), [])
        XCTAssertNil(TrendMath.range([point(0, nil)]))
        // Eine einzelne Messung bekommt einen kleinen Bereich um sich herum und liegt in der Mitte.
        let single = try? XCTUnwrap(TrendMath.range([point(0, 72)]))
        XCTAssertEqual(TrendMath.position(72, in: single ?? 0...1), 0.5, accuracy: 0.01)
        let range = TrendMath.range(points) ?? 0...1
        XCTAssertLessThan(TrendMath.position(70, in: range), TrendMath.position(71, in: range))
    }
}

final class ScanFailureTests: XCTestCase {
    func testRetryOnlyMakesSenseForTechnicalFailures() {
        let photo = ImagePrep.placeholder(color: .gray)
        let id = UUID()
        let offline = ScanFailure(captureID: id, images: [photo], reason: .analysis(.offline), userDescription: "")
        XCTAssertTrue(offline.canRetrySamePhotos)
        XCTAssertEqual(offline.captureID, id)
        let rejected = ScanFailure(captureID: id, images: [photo], reason: .rejected(ScanRejection(tip: "Näher ran")), userDescription: "")
        XCTAssertFalse(rejected.canRetrySamePhotos)
        let unconfigured = ScanFailure(captureID: id, images: [photo], reason: .analysis(.notConfigured), userDescription: "")
        XCTAssertFalse(unconfigured.canRetrySamePhotos)
    }
}

final class ResultStateTests: XCTestCase {
    func testOnlyCertainAnalysisCountsWithoutConfirmation() {
        XCTAssertEqual(ResultState.afterAnalysis(.high), .confirmed)
        XCTAssertEqual(ResultState.afterAnalysis(.medium), .open)
        XCTAssertEqual(ResultState.afterAnalysis(.low), .open)
        XCTAssertEqual(ResultState.afterAnalysis(nil), .open)
        XCTAssertTrue(ResultState.confirmed.countsAsCertain)
        XCTAssertFalse(ResultState.open.countsAsCertain)
        XCTAssertFalse(ResultState.unclear.countsAsCertain)
    }

    func testTallyUsesOneBase() {
        let tally = ResultTally([.confirmed, .open, .unclear, .confirmed, .open])
        XCTAssertEqual(tally.total, 5)
        XCTAssertEqual(tally.confirmed, 2)
        XCTAssertEqual(tally.open + tally.unclear, 3)
        XCTAssertEqual(tally.confirmed + tally.open + tally.unclear, tally.total)
        XCTAssertFalse(tally.isSettled)
        XCTAssertFalse(tally.sumNote.isEmpty)
        let settled = ResultTally([.confirmed, .confirmed])
        XCTAssertTrue(settled.isSettled)
        XCTAssertTrue(settled.sumNote.isEmpty)
    }
}

final class SaleFlowTests: XCTestCase {
    struct Piece: SellableItem {
        var createdAt = Date(timeIntervalSince1970: 0)
        var stage: SaleStep = .valued
        var askingPrice: Double = 0
        var priceOrigin = ""
        var listedAt: Date?
        var soldAt: Date?
        var soldPrice: Double = 0
        var listingReadyAt: Date?
    }

    func testStackStatusFollowsStageAndCheck() {
        XCTAssertEqual(Piece().stackStatus, .toCheck)
        XCTAssertEqual(Piece(listingReadyAt: Date()).stackStatus, .ready)
        XCTAssertEqual(Piece(stage: .listed).stackStatus, .online)
        XCTAssertEqual(Piece(stage: .sold).stackStatus, .sold)
        XCTAssertEqual(Piece(stage: .done).stackStatus, .sold)
    }

    func testGroupsAreOrderedAndNewestFirst() {
        let old = Piece(createdAt: Date(timeIntervalSince1970: 10))
        let new = Piece(createdAt: Date(timeIntervalSince1970: 20))
        let online = Piece(stage: .listed)
        let groups = SaleStack.groups([old, online, new])
        XCTAssertEqual(groups.map(\.status), [.toCheck, .online])
        XCTAssertEqual(groups[0].items.map(\.createdAt), [new.createdAt, old.createdAt])
    }

    func testOrientationPriceStaysApproximate() {
        XCTAssertFalse(Piece(askingPrice: 20, priceOrigin: "orientation").hasConfirmedPrice)
        XCTAssertTrue(Piece(askingPrice: 20, priceOrigin: "").hasConfirmedPrice)
        XCTAssertTrue(Piece(askingPrice: 20, priceOrigin: "lastSale").hasConfirmedPrice)
        XCTAssertFalse(Piece(askingPrice: 0, priceOrigin: "own").hasConfirmedPrice)
        XCTAssertEqual(AskingPriceOrigin.orientation.resultState, .open)
        XCTAssertNil(SalePrice.text(0, confirmed: true))
        let sure = SalePrice.text(20, confirmed: true)
        let rough = SalePrice.text(20, confirmed: false)
        XCTAssertNotNil(sure)
        XCTAssertNotEqual(sure, rough)
        // Eine Summe ist ungefähr, sobald ein Teil nur geschätzt ist; Teile ohne Preis zählen nicht.
        XCTAssertEqual(SalePrice.sumText([(10, true), (10, false), (0, false)]), SalePrice.text(20, confirmed: false))
        XCTAssertEqual(SalePrice.sumText([(10, true), (10, true)]), SalePrice.text(20, confirmed: true))
        XCTAssertNil(SalePrice.sumText([(0, true)]))
    }

    func testStaleSuggestionNeverBelowFloor() {
        let now = Date(timeIntervalSince1970: 100 * 86_400)
        let listed = now.addingTimeInterval(-20 * 86_400)
        let lower = SaleStack.staleSuggestion(stage: .listed, listedAt: listed, askingPrice: 40, floorPrice: 10, now: now)
        XCTAssertNotNil(lower)
        XCTAssertLessThan(lower ?? 99, 40)
        XCTAssertNil(SaleStack.staleSuggestion(stage: .listed, listedAt: listed, askingPrice: 40, floorPrice: 40, now: now))
        XCTAssertNil(SaleStack.staleSuggestion(stage: .listed, listedAt: now.addingTimeInterval(-3 * 86_400), askingPrice: 40, floorPrice: 10, now: now))
        XCTAssertNil(SaleStack.staleSuggestion(stage: .priced, listedAt: listed, askingPrice: 40, floorPrice: 10, now: now))
    }

    func testListingTextRules() {
        XCTAssertTrue(ListingRules.isBacked("Levi's", evidence: "Etikett innen"))
        XCTAssertTrue(ListingRules.isBacked("Levi's", evidence: nil))
        XCTAssertFalse(ListingRules.isBacked("Levi's", evidence: "  "))
        XCTAssertFalse(ListingRules.isBacked(" ", evidence: "Etikett"))
        XCTAssertEqual(ListingRules.shorten("Blaue Jeans von Levis in sehr gutem Zustand", to: 20), "Blaue Jeans von")
        XCTAssertEqual(ListingRules.shorten("kurz", to: 20), "kurz")
        XCTAssertEqual(ListingRules.hashtags(["levis", "blue jeans"]), "#levis #bluejeans")
        XCTAssertEqual(SalePlatform.preselected(lastUsed: "", recommended: "ebay"), .ebay)
        XCTAssertEqual(SalePlatform.preselected(lastUsed: "kleinanzeigen", recommended: "ebay"), .kleinanzeigen)
        XCTAssertEqual(SalePlatform.preselected(lastUsed: "", recommended: "?"), .vinted)
        let edited = ListingRules.applying(["ebay.title": "Neu"], to: (title: "Alt", text: "Text"), platform: .ebay)
        XCTAssertEqual(edited.title, "Neu")
        XCTAssertEqual(edited.text, "Text")
    }

    func testReviewAndCSV() {
        let now = Date(timeIntervalSince1970: 400 * 86_400)
        let sold = Piece(createdAt: now.addingTimeInterval(-86_400), stage: .sold, soldAt: now.addingTimeInterval(-3600), soldPrice: 25)
        let old = Piece(createdAt: now.addingTimeInterval(-30 * 86_400))
        let week = SalesReview.week([sold, old], now: now)
        XCTAssertEqual(week.added, 1)
        XCTAssertEqual(week.sold, 1)
        XCTAssertEqual(week.earned, 25)
        let months = SalesReview.monthly([sold, old], months: 3, now: now)
        XCTAssertEqual(months.count, 3)
        XCTAssertEqual(months.last?.earned, 25)
        XCTAssertEqual(SalesReview.csv(header: ["A", "B"], rows: [["x;y", "z"]]), "A;B\n\"x;y\";z")
    }
}

final class SharedSnapshotTests: XCTestCase {
    func testWritesAndReadsWithinOneSuite() {
        // Im Test gibt es keine App-Gruppe; die Ablage arbeitet dann wie eine eigene Einstellungs-Datei.
        let name = "core.test.snapshot.\(UUID().uuidString)"
        let snapshot = SharedSnapshot(appGroup: name)
        defer { UserDefaults().removePersistentDomain(forName: name) }
        XCTAssertNil(snapshot.updatedAt)
        XCTAssertFalse(snapshot.isFromToday())
        snapshot.set(420.0, for: "kcalLeft")
        snapshot.set("Abendessen", for: "next")
        snapshot.set(3, for: "meals")
        XCTAssertEqual(snapshot.double("kcalLeft"), 420)
        XCTAssertEqual(snapshot.string("next"), "Abendessen")
        XCTAssertEqual(snapshot.int("meals"), 3)
        XCTAssertTrue(snapshot.isFromToday())
        let tomorrow = Date().addingTimeInterval(36 * 3600)
        XCTAssertFalse(snapshot.isFromToday(now: tomorrow))
        snapshot.set(nil as String?, for: "next")
        XCTAssertNil(snapshot.string("next"))
    }
}


final class DepthReadingTests: XCTestCase {
    private func flat(_ meters: Float, width: Int = 8, height: Int = 6, fieldOfView: Double = 60) -> DepthReading {
        DepthReading(source: .lidar, width: width, height: height,
                     meters: [Float](repeating: meters, count: width * height), fieldOfView: fieldOfView)
    }

    func testCenterDistanceAndSceneSize() throws {
        let reading = flat(0.5)
        XCTAssertEqual(try XCTUnwrap(reading.centerDistance), 0.5, accuracy: 0.001)
        // 60 Grad Bildwinkel in 50 cm Entfernung: lange Seite 2 · 0,5 · tan(30°) ≈ 0,577 m, kurze Seite im Verhältnis 6:8.
        let size = try XCTUnwrap(reading.sceneSize)
        XCTAssertEqual(size.long, 0.577, accuracy: 0.002)
        XCTAssertEqual(size.short, 0.433, accuracy: 0.002)
        XCTAssertTrue(reading.isReliable)
    }

    func testOutliersDoNotMoveTheMedian() throws {
        var meters = [Float](repeating: 0.4, count: 100)
        meters[44] = 3   // ein Loch im Teller-Bild (z. B. Blick am Rand vorbei auf den Boden)
        meters[55] = 0   // kein Messwert
        let reading = DepthReading(source: .lidar, width: 10, height: 10, meters: meters, fieldOfView: 60)
        XCTAssertEqual(try XCTUnwrap(reading.distance(centerShare: 0.4)), 0.4, accuracy: 0.001)
    }

    func testNoValuesGiveNoAnswer() {
        let empty = flat(0)
        XCTAssertNil(empty.centerDistance)
        XCTAssertNil(empty.sceneSize)
        XCTAssertFalse(empty.isReliable)
        XCTAssertEqual(empty.coverage, 0)
        // Falsche Länge der Werte: lieber leer als falsch gelesen.
        let broken = DepthReading(source: .trueDepth, width: 4, height: 4, meters: [1, 2, 3], fieldOfView: 60)
        XCTAssertNil(broken.centerDistance)
        // Zu weit weg für eine Größen-Angabe.
        XCTAssertFalse(flat(3).isReliable)
    }

    func testZoomNarrowsTheFieldOfView() {
        XCTAssertEqual(DepthReading.fieldOfView(base: 60, zoom: 1), 60, accuracy: 0.001)
        XCTAssertEqual(DepthReading.fieldOfView(base: 60, zoom: 2), 32.2, accuracy: 0.1)
        XCTAssertEqual(DepthReading.fieldOfView(base: 60, zoom: 0), 60)
    }
}

final class BackgroundResumeTests: XCTestCase {
    func testRetriesOnlyConnectionLossAfterBackground() {
        XCTAssertTrue(BackgroundResume.retries(.offline, wasInBackground: true, alreadyRetried: false))
        XCTAssertTrue(BackgroundResume.retries(.server(retryable: true), wasInBackground: true, alreadyRetried: false))
        XCTAssertFalse(BackgroundResume.retries(.offline, wasInBackground: false, alreadyRetried: false))
        XCTAssertFalse(BackgroundResume.retries(.offline, wasInBackground: true, alreadyRetried: true))
    }

    func testOtherErrorsShowTheErrorPage() {
        for error in [AnalysisError.rateLimited, .server(retryable: false), .unreadable, .paused, .consentMissing, .notConfigured] {
            XCTAssertFalse(BackgroundResume.retries(error, wasInBackground: true, alreadyRetried: false))
        }
    }
}

final class SealedChainTests: XCTestCase {
    private func data(_ text: String) -> Data { Data(text.utf8) }

    func testAppendAndVerify() throws {
        var chain = SealedChain()
        XCTAssertEqual(chain.headHash, SealedChain.genesis)
        try chain.append(data("a"), at: Date(timeIntervalSince1970: 1))
        try chain.append(data("b"), at: Date(timeIntervalSince1970: 2))
        XCTAssertNil(chain.verify())
        XCTAssertEqual(chain.entries[1].previousHash, chain.entries[0].hash)
        XCTAssertEqual(chain.headHash, chain.entries[1].hash)
    }

    func testTamperingIsFound() throws {
        var chain = SealedChain()
        try chain.append(data("a"))
        try chain.append(data("b"))
        try chain.append(data("c"))
        var entries = chain.entries
        let old = entries[1]
        entries[1] = SealedEntry(index: old.index, date: old.date, kind: old.kind, payload: data("B"), corrects: nil,
                                 reason: nil, previousHash: old.previousHash, hash: old.hash)
        XCTAssertEqual(SealedChain(entries: entries).verify(), .broken(at: 1))
        // Gelöschte Zeile fällt ebenfalls auf.
        entries = chain.entries
        entries.remove(at: 1)
        XCTAssertEqual(SealedChain(entries: entries).verify(), .broken(at: 1))
    }

    func testRefusesAppendOnBrokenChain() throws {
        var chain = SealedChain()
        try chain.append(data("a"))
        var entries = chain.entries
        let old = entries[0]
        entries[0] = SealedEntry(index: 0, date: old.date, kind: .entry, payload: data("x"), corrects: nil, reason: nil,
                                 previousHash: old.previousHash, hash: old.hash)
        var broken = SealedChain(entries: entries)
        XCTAssertThrowsError(try broken.append(data("b")))
    }

    func testCorrectionsKeepHistory() throws {
        var chain = SealedChain()
        try chain.append(data("Fahrt 1"))
        try chain.append(data("Fahrt 2"))
        XCTAssertThrowsError(try chain.correct(0, with: data("x"), reason: "  ")) { error in
            XCTAssertEqual(error as? SealedChain.Problem, .reasonMissing)
        }
        XCTAssertThrowsError(try chain.correct(9, with: data("x"), reason: "Tippfehler"))
        try chain.correct(0, with: data("Fahrt 1 neu"), reason: "Ziel falsch")
        try chain.correct(2, with: data("Fahrt 1 neuer"), reason: "Kilometer")
        XCTAssertNil(chain.verify())
        XCTAssertEqual(chain.entries.count, 4)
        XCTAssertEqual(chain.entries[0].payload, data("Fahrt 1"))
        XCTAssertEqual(chain.current()[0], data("Fahrt 1 neuer"))
        XCTAssertEqual(chain.current()[1], data("Fahrt 2"))
        XCTAssertEqual(chain.current().count, 2)
        XCTAssertEqual(chain.corrections(of: 0).map(\.reason), ["Ziel falsch", "Kilometer"])
    }

    func testRoundTripThroughJSON() throws {
        var chain = SealedChain()
        try chain.append(data("a"), at: Date(timeIntervalSince1970: 1_700_000_000.1234))
        let decoded = try JSONDecoder().decode(SealedChain.self, from: JSONEncoder().encode(chain))
        XCTAssertNil(decoded.verify())
        XCTAssertEqual(decoded.headHash, chain.headHash)
    }

    @MainActor
    func testBookStoresLocally() throws {
        struct Trip: Codable, Equatable { let km: Int }
        let folder = FileManager.default.temporaryDirectory.appendingPathComponent(UUID().uuidString)
        defer { try? FileManager.default.removeItem(at: folder) }
        let book = SealedBook(name: "test", directory: folder)
        try book.append(Trip(km: 12))
        try book.correct(0, with: Trip(km: 21), reason: "Zahlendreher")
        let reopened = SealedBook(name: "test", directory: folder)
        XCTAssertNil(reopened.verify())
        XCTAssertEqual(reopened.headHash, book.headHash)
        XCTAssertEqual(reopened.current(Trip.self), [0: Trip(km: 21)])
    }

    /// Eine beschädigte Datei wird aufgehoben, nicht überschrieben.
    @MainActor
    func testDamagedBookIsSetAside() throws {
        let folder = FileManager.default.temporaryDirectory.appendingPathComponent(UUID().uuidString)
        defer { try? FileManager.default.removeItem(at: folder) }
        try FileManager.default.createDirectory(at: folder, withIntermediateDirectories: true)
        try Data("kaputt".utf8).write(to: folder.appendingPathComponent("test.json"))
        let book = SealedBook(name: "test", directory: folder)
        XCTAssertEqual(book.fileState, .damaged)
        try book.append("neu")
        let files = try FileManager.default.contentsOfDirectory(atPath: folder.path)
        XCTAssertEqual(files.count, 2)
        XCTAssertTrue(files.contains { $0.contains("beschaedigt") })
    }

    /// Nicht lesbar (hier: ein Ordner an der Stelle der Datei) heißt: nichts schreiben, später neu lesen.
    @MainActor
    func testUnreadableBookRefusesToWrite() throws {
        let folder = FileManager.default.temporaryDirectory.appendingPathComponent(UUID().uuidString)
        defer { try? FileManager.default.removeItem(at: folder) }
        let file = folder.appendingPathComponent("test.json")
        try FileManager.default.createDirectory(at: file, withIntermediateDirectories: true)
        let book = SealedBook(name: "test", directory: folder)
        XCTAssertEqual(book.fileState, .locked)
        XCTAssertThrowsError(try book.append("x")) { XCTAssertEqual($0 as? SealedBookError, .locked) }
        try FileManager.default.removeItem(at: file)
        XCTAssertNoThrow(try book.append("x"))
        XCTAssertEqual(book.chain.entries.count, 1)
    }

    @MainActor
    func testRestoreTakesOnlyIntactChains() throws {
        let folder = FileManager.default.temporaryDirectory.appendingPathComponent(UUID().uuidString)
        defer { try? FileManager.default.removeItem(at: folder) }
        let source = SealedBook(name: "a", directory: folder)
        try source.append("eins")
        let target = SealedBook(name: "b", directory: folder)
        try target.restore(source.chain)
        XCTAssertEqual(target.headHash, source.headHash)
        let old = source.chain.entries[0]
        let forged = SealedEntry(index: 0, date: old.date, kind: .entry, payload: Data("x".utf8), corrects: nil, reason: nil,
                                 previousHash: old.previousHash, hash: old.hash)
        XCTAssertThrowsError(try target.restore(SealedChain(entries: [forged])))
        XCTAssertEqual(target.headHash, source.headHash)
    }
}

final class ReportPDFTests: XCTestCase {
    func testLongTableSpansPages() {
        let rows = (1...120).map { ["\($0)", "Fahrt \($0)", "12,4 km"] }
        let report = ReportPDF(title: "Bericht", blocks: [
            .paragraph("Einleitung"),
            .table(ReportTable(columns: [.init("Nr.", share: 0.5), .init("Zweck", share: 3), .init("Strecke", alignment: .right)], rows: rows)),
        ], footerNote: "Test 1.0")
        XCTAssertGreaterThan(report.pageCount, 1)
        let data = report.data()
        XCTAssertEqual(String(decoding: data.prefix(4), as: UTF8.self), "%PDF")
    }

    func testShortReportIsOnePage() {
        XCTAssertEqual(ReportPDF(title: "Kurz", blocks: [.keyValues([("Name", "Wert")])]).pageCount, 1)
    }

    func testChangeLogListsCorrections() throws {
        var chain = SealedChain()
        try chain.append(Data("a".utf8))
        try chain.correct(0, with: Data("b".utf8), reason: "Tippfehler")
        let blocks = ReportPDF.changeLog(for: chain)
        XCTAssertEqual(blocks.count, 3)
        guard case .table(let table) = blocks[2] else { return XCTFail("Tabelle fehlt") }
        XCTAssertEqual(table.rows.first?[2], "1")
        XCTAssertEqual(table.rows.first?[3], "Tippfehler")
        XCTAssertEqual(ReportPDF.changeLog(for: SealedChain()).count, 3)
    }
}

final class CoreLanguageAndReminderTests: XCTestCase {
    func testOnceReminderKeepsSeconds() throws {
        let soon = Date().addingTimeInterval(2)
        let planned = try XCTUnwrap(Calendar.current.date(from: Reminders.onceComponents(soon)))
        XCTAssertEqual(planned.timeIntervalSince(soon), 0, accuracy: 1)
    }

    /// Die Erinnerung muss kommen, solange man noch kündigen kann (Apple: spätestens 24 Stunden vor dem Ende).
    func testTrialReminderLeavesTimeToCancel() {
        for days in [3, 7, 14, 30] {
            let day = Reminders.trialReminderDay(trialDays: days)
            XCTAssertGreaterThanOrEqual(day, 1)
            XCTAssertGreaterThan(days - day, 1, "\(days) Tage Test")
        }
        XCTAssertEqual(Reminders.trialReminderDay(trialDays: 7), 5)
        XCTAssertEqual(Reminders.trialReminderDay(trialDays: 2), 1)
    }

    func testCoreTextsExistInAllEightLanguages() throws {
        func keys(_ language: String) throws -> Set<String> {
            let url = try XCTUnwrap(CoreText.bundle.url(forResource: "Localizable", withExtension: "strings", subdirectory: nil, localization: language), language)
            return Set(try XCTUnwrap(NSDictionary(contentsOf: url) as? [String: String], language).keys)
        }
        let german = try keys("de")
        XCTAssertGreaterThan(german.count, 100)
        for language in ["en", "fr", "es", "it", "pt", "nl", "pl"] { XCTAssertEqual(try keys(language), german, language) }
    }
}

final class DueRemindersTests: XCTestCase {
    private var calendar: Calendar {
        var calendar = Calendar(identifier: .gregorian)
        calendar.timeZone = TimeZone(identifier: "Europe/Vienna")!
        return calendar
    }

    private func date(_ day: Int, _ hour: Int = 12) -> Date {
        calendar.date(from: DateComponents(year: 2026, month: 12, day: day, hour: hour))!
    }

    func testSameDayIsOneNotification() {
        let items = [
            DueItem(id: "a", date: date(10), text: "A"),
            DueItem(id: "b", date: date(10, 18), text: "B"),
            DueItem(id: "c", date: date(12), text: "C"),
        ]
        let batches = DueReminders.plan(items, group: "t", leadDays: 1, hour: 9, now: date(1), calendar: calendar)
        XCTAssertEqual(batches.count, 2)
        XCTAssertEqual(batches[0].items.map(\.id), ["a", "b"])
        XCTAssertEqual(batches[0].date, date(9, 9))
        XCTAssertTrue(DueReminders.body(for: batches[0]).hasSuffix("A · B"))
        XCTAssertEqual(DueReminders.body(for: batches[1]), "C")
        XCTAssertTrue(batches.allSatisfy { $0.id.hasPrefix("t.due.") })
    }

    func testPastAndLateDeadlines() {
        let items = [
            DueItem(id: "past", date: date(3), text: "vorbei"),
            DueItem(id: "soon", date: date(5, 20), text: "bald"),
        ]
        // Erinnerungstag (4.12. 9 Uhr) ist vorbei, die Frist noch nicht: heute zur nächsten vollen Stunde.
        let batches = DueReminders.plan(items, group: "t", leadDays: 1, hour: 9, now: date(5, 10).addingTimeInterval(600), calendar: calendar)
        XCTAssertEqual(batches.map { $0.items.map(\.id) }, [["soon"]])
        XCTAssertEqual(batches.first?.date, date(5, 11))
    }

    func testLimit() {
        let items = (1...100).map { DueItem(id: "\($0)", date: date(1).addingTimeInterval(Double($0) * 86_400), text: "\($0)") }
        XCTAssertEqual(DueReminders.plan(items, group: "t", now: date(1), calendar: calendar).count, DueReminders.maxBatches)
    }
}

@MainActor
final class PendingScanTests: XCTestCase {
    func testRunsToResultAndRetriesAfterFailure() async {
        var calls = 0
        let scan = PendingScan<Int>(id: UUID(), images: []) {
            calls += 1
            return calls == 1 ? .failed(.offline) : .done(42)
        }
        XCTAssertTrue(scan.isRunning)
        scan.start()
        await scan.finished()
        guard case .failed(.offline) = scan.state else { return XCTFail("erst Fehler erwartet") }
        scan.retry()
        XCTAssertTrue(scan.isRunning)
        await scan.finished()
        guard case .done(42) = scan.state else { return XCTFail("dann Ergebnis erwartet") }
        scan.retry()
        XCTAssertEqual(calls, 2, "nach Erfolg kein neuer Versuch")
    }

    func testCancelKeepsState() async {
        let scan = PendingScan<Int>(id: UUID(), images: []) {
            try? await Task.sleep(nanoseconds: 2_000_000_000)
            return .done(1)
        }
        scan.start()
        scan.cancel()
        XCTAssertTrue(scan.isRunning)
    }
}

@MainActor
final class PendingScanRestoreTests: XCTestCase {
    func testRestoredIsDoneWithoutWork() async {
        let id = UUID()
        let started = Date(timeIntervalSince1970: 1_000)
        let scan = PendingScan<Int>.restored(id: id, images: [], started: started, output: 7)
        XCTAssertFalse(scan.isRunning)
        XCTAssertEqual(scan.id, id)
        XCTAssertEqual(scan.started, started)
        XCTAssertNil(scan.depth)
        guard case .done(7) = scan.state else { return XCTFail("fertig erwartet") }
        scan.retry()
        await scan.finished()
        guard case .done(7) = scan.state else { return XCTFail("bleibt fertig") }
    }
}
