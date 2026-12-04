import XCTest
import PhotoCore
@testable import GainPlate

/// Bezahlmodell 30.11.2026: Foto und Text nur im Test und mit Premium, faire Tagesgrenze nur auf dem iPhone gezählt,
/// keine Kaufhinweise im Schutzfall und nie nach verfehltem Ziel.
final class PremiumGateTests: XCTestCase {
    private var defaults: UserDefaults!
    private let suite = "PremiumGateTests"

    override func setUp() {
        super.setUp()
        defaults = UserDefaults(suiteName: suite)
        defaults.removePersistentDomain(forName: suite)
    }

    override func tearDown() {
        defaults.removePersistentDomain(forName: suite)
        super.tearDown()
    }

    func testWithoutTrialOrPremiumEveryEstimateShowsTheExplanation() {
        XCTAssertEqual(PremiumGate.estimateStart(hasAccess: false, usedToday: 0), .premiumNeeded)
        XCTAssertEqual(PremiumGate.estimateStart(hasAccess: false, usedToday: 40), .premiumNeeded)
        XCTAssertEqual(PremiumGate.freeEstimates, 0)
        for feature in PremiumFeature.allCases {
            XCTAssertFalse(PremiumGate.isUnlocked(feature, hasAccess: false), feature.rawValue)
            XCTAssertTrue(PremiumGate.isUnlocked(feature, hasAccess: true), feature.rawValue)
        }
    }

    func testPremiumHasAFairDailyCapOfEight() {
        XCTAssertEqual(PremiumGate.dailyCap, 8)
        XCTAssertEqual(PremiumGate.estimateStart(hasAccess: true, usedToday: 0), .allowed)
        XCTAssertEqual(PremiumGate.estimateStart(hasAccess: true, usedToday: 7), .allowed)
        XCTAssertEqual(PremiumGate.estimateStart(hasAccess: true, usedToday: 8), .dailyCapReached)
    }

    func testQuotaCountsPerDayAndStartsAgainTomorrow() {
        var utc = Calendar(identifier: .gregorian)
        utc.timeZone = TimeZone(identifier: "UTC") ?? .current
        let quota = EstimateQuota(defaults: defaults, calendar: utc)
        let morning = Date(timeIntervalSince1970: 1_800_000_000)
        XCTAssertEqual(quota.usedToday(now: morning), 0)
        for _ in 0..<15 { quota.record(now: morning) }
        XCTAssertEqual(quota.usedToday(now: morning.addingTimeInterval(3_600)), 15)
        XCTAssertEqual(PremiumGate.estimateStart(hasAccess: true, usedToday: quota.usedToday(now: morning)), .dailyCapReached)
        let tomorrow = morning.addingTimeInterval(86_400)
        XCTAssertEqual(quota.usedToday(now: tomorrow), 0)
        quota.record(now: tomorrow)
        XCTAssertEqual(quota.usedToday(now: tomorrow), 1)
    }

    func testCapsTrialFiveSubscriptionEightHintShortlyBefore() {
        XCTAssertEqual(PremiumGate.cap(inTrial: true), 5)
        XCTAssertEqual(PremiumGate.cap(inTrial: false), 8)
        XCTAssertEqual(PremiumGate.estimateStart(hasAccess: true, usedToday: 4, inTrial: true), .allowed)
        XCTAssertEqual(PremiumGate.estimateStart(hasAccess: true, usedToday: 5, inTrial: true), .dailyCapReached)
        XCTAssertEqual(PremiumGate.estimateStart(hasAccess: true, usedToday: 7, inTrial: false), .allowed)
        XCTAssertEqual(PremiumGate.estimateStart(hasAccess: true, usedToday: 8, inTrial: false), .dailyCapReached)
        XCTAssertFalse(PremiumGate.showsCapHint(usedToday: 3, inTrial: true))
        XCTAssertTrue(PremiumGate.showsCapHint(usedToday: 4, inTrial: true))
        XCTAssertFalse(PremiumGate.showsCapHint(usedToday: 5, inTrial: false))
        XCTAssertTrue(PremiumGate.showsCapHint(usedToday: 6, inTrial: false))
    }

    func testCapTextIsNeutralWithoutPurchaseHint() {
        let text = T("pay5.cap")
        XCTAssertFalse(text.isEmpty)
        for word in ["Premium", "Abo", "kaufen", "subscription", "buy"] {
            XCTAssertFalse(text.localizedCaseInsensitiveContains(word), word)
        }
    }

    func testNoPurchaseHintsInProtectionCase() {
        XCTAssertTrue(PremiumGate.showsMark(hasAccess: false, gate: .normal))
        XCTAssertFalse(PremiumGate.showsMark(hasAccess: true, gate: .normal))
        XCTAssertFalse(PremiumGate.showsMark(hasAccess: false, gate: .protectionCase))
        XCTAssertFalse(PremiumGate.showsPurchaseHints(.protectionCase))
        for state in GateState.allCombinations where state.protection {
            XCTAssertFalse(PremiumGate.showsMark(hasAccess: false, gate: state))
        }
    }

    func testNoHintAfterWeightLossOrMissedGoal() {
        // Gewichtsverlust.
        XCTAssertFalse(PremiumGate.allowsHintInWeeklyCheck(actualPerWeek: -0.2, plannedPerWeek: 0.25, gate: .normal))
        // Ziel verfehlt (weniger zugenommen als geplant).
        XCTAssertFalse(PremiumGate.allowsHintInWeeklyCheck(actualPerWeek: 0.1, plannedPerWeek: 0.25, gate: .normal))
        // Nach Plan oder darüber: ein ruhiger Hinweis ist erlaubt, im Schutzfall nie.
        XCTAssertTrue(PremiumGate.allowsHintInWeeklyCheck(actualPerWeek: 0.3, plannedPerWeek: 0.25, gate: .normal))
        XCTAssertFalse(PremiumGate.allowsHintInWeeklyCheck(actualPerWeek: 0.3, plannedPerWeek: 0.25, gate: .protectionCase))
    }

    func testEveryFeatureHasTitlePurposeAndExampleAndAPromise() {
        for feature in PremiumFeature.allCases {
            XCTAssertFalse(feature.title.hasPrefix("pay5."), feature.rawValue)
            XCTAssertFalse(feature.purpose.hasPrefix("pay5."), feature.rawValue)
            XCTAssertFalse(feature.example.hasPrefix("pay5."), feature.rawValue)
            XCTAssertEqual(feature.callsAI, feature.promise == .capture)
        }
        XCTAssertTrue(PremiumFeature.photoEstimate.callsAI)
        XCTAssertTrue(PremiumFeature.textEstimate.callsAI)
        XCTAssertFalse(PremiumFeature.weekPlan.callsAI)
    }

    func testPricesAndTrialMatchTheDecision() {
        let subs = Recipe.config.subscriptions
        XCTAssertEqual(subs.trialDays, 14)
        XCTAssertEqual(subs.sampleMonthlyPrice, 5.99, accuracy: 0.001)
        XCTAssertEqual(subs.sampleYearlyPrice, 30.99, accuracy: 0.001)
        // Die Bezahlseite nennt kein Gratis-Kontingent mehr.
        let note = Recipe.paywall().freeNote ?? ""
        XCTAssertFalse(note.contains("3 Fotos"))
        XCTAssertFalse(note.contains("3 photos"))
    }
}
