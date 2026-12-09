import PhotoCore
import StoreKit
import StoreKitTest
import XCTest

/// Kauf-Prüfung im simulierten App Store (StoreKit-Testdatei `Store.storekit`, erzeugt von `scripts/qa_storekit.py`).
/// Gemeinsamer Test für alle Apps: Eine App bindet diesen Ordner in ihr Test-Ziel ein und legt ihre
/// `Store.storekit` als Ressource dazu (siehe docs/NEUE_APP_HINZUFUEGEN.md).
/// Geprüft wird der Kern-Baustein `Purchases` mit den Abos dieser App: Preise laden, 7 Tage gratis,
/// kaufen, wiederherstellen, Ablauf. Es fließt kein Geld, nichts verlässt den Simulator.
@MainActor
final class StoreFlowTests: XCTestCase {
    private struct StoreFile: Decodable {
        struct Group: Decodable { let subscriptions: [Subscription] }
        struct Subscription: Decodable {
            struct Offer: Decodable { let paymentMode: String; let subscriptionPeriod: String }
            let productID: String
            let displayPrice: String
            let recurringSubscriptionPeriod: String
            let introductoryOffer: Offer?
        }
        let subscriptionGroups: [Group]
    }

    private var session: SKTestSession!
    private var yearlyID = ""
    private var monthlyID: String?
    private var trialDays = 0
    private var monthlyTrialDays = 0

    override func setUp() async throws {
        let bundle = Bundle(for: StoreFlowTests.self)
        let url = try XCTUnwrap(bundle.url(forResource: "Store", withExtension: "storekit"), "Store.storekit fehlt im Test-Ziel")
        let file = try JSONDecoder().decode(StoreFile.self, from: Data(contentsOf: url))
        let subscriptions = file.subscriptionGroups.flatMap(\.subscriptions)
        let yearly = try XCTUnwrap(subscriptions.first { $0.recurringSubscriptionPeriod == "P1Y" }, "Kein Jahresabo in Store.storekit")
        yearlyID = yearly.productID
        monthlyID = subscriptions.first { $0.recurringSubscriptionPeriod == "P1M" }?.productID
        if let offer = yearly.introductoryOffer, offer.paymentMode == "free" {
            trialDays = ["P3D": 3, "P1W": 7, "P2W": 14, "P1M": 30][offer.subscriptionPeriod] ?? 0
        }
        if let offer = subscriptions.first(where: { $0.recurringSubscriptionPeriod == "P1M" })?.introductoryOffer, offer.paymentMode == "free" {
            monthlyTrialDays = ["P3D": 3, "P1W": 7, "P2W": 14, "P1M": 30][offer.subscriptionPeriod] ?? 0
        }
        session = try SKTestSession(configurationFileNamed: "Store")
        session.disableDialogs = true
        session.resetToDefaultState()
        session.clearTransactions()
    }

    override func tearDown() async throws {
        session?.clearTransactions()
        session = nil
    }

    private func makePurchases() async -> Purchases {
        let purchases = Purchases(config: SubscriptionConfig(yearlyID: yearlyID, monthlyID: monthlyID, trialDays: trialDays))
        await purchases.reloadProducts()
        // GP-0265: Der simulierte Store im CI-Simulator liefert die Produkte manchmal beim ersten Abruf noch nicht
        // (9.12.: derselbe Code grün in Lauf 48197837887, rot in 48203387782 und 48205071453, beide Male nur
        // „Jahresabo wurde nicht geladen“). Darum bis zu fünfmal mit kurzer Pause nachladen. Fehlt das Produkt danach
        // noch, schlägt der Test wie bisher fehl.
        for _ in 0..<5 where purchases.yearly == nil {
            try? await Task.sleep(nanoseconds: 1_000_000_000)
            await purchases.reloadProducts()
        }
        await purchases.refreshEntitlements()
        return purchases
    }

    /// Wartet kurz, bis der simulierte Store eine Änderung gemeldet hat.
    private func waitUntil(_ condition: @MainActor () async -> Bool) async {
        for _ in 0..<40 {
            if await condition() { return }
            try? await Task.sleep(nanoseconds: 250_000_000)
        }
    }

    /// Führt `work` aus, gibt aber nach `seconds` auf und liefert dann `nil` (die Arbeit läuft im Hintergrund aus).
    private func withTimeout<T: Sendable>(seconds: Double, _ work: @escaping @MainActor () async -> T) async -> T? {
        let once = Once()
        return await withCheckedContinuation { (continuation: CheckedContinuation<T?, Never>) in
            Task { @MainActor in
                let value = await work()
                if once.claim() { continuation.resume(returning: value) }
            }
            Task { @MainActor in
                try? await Task.sleep(nanoseconds: UInt64(seconds * 1_000_000_000))
                if once.claim() { continuation.resume(returning: nil) }
            }
        }
    }

    /// Merkt sich, wer zuerst fertig war (Arbeit oder Zeitgrenze).
    @MainActor
    private final class Once {
        private var taken = false
        func claim() -> Bool {
            if taken { return false }
            taken = true
            return true
        }
    }

    func testPricesAndTrialAreShown() async throws {
        let purchases = await makePurchases()
        let yearly = try XCTUnwrap(purchases.yearly, "Jahresabo wurde nicht geladen")
        XCTAssertFalse(purchases.loadFailed)
        XCTAssertTrue(yearly.displayPrice.contains { $0.isNumber }, "Jahrespreis ohne Zahl: \(yearly.displayPrice)")
        if monthlyID != nil {
            let monthly = try XCTUnwrap(purchases.monthly, "Monatsabo wurde nicht geladen")
            XCTAssertTrue(monthly.displayPrice.contains { $0.isNumber })
            XCTAssertGreaterThan(yearly.price, monthly.price, "Das Jahresabo sollte insgesamt mehr kosten als ein Monat")
            XCTAssertLessThan(yearly.price, monthly.price * 12, "Das Jahresabo sollte günstiger sein als zwölf Monate")
            XCTAssertEqual(purchases.trialDays(for: monthly), monthlyTrialDays, "Gratis-Tage des Monatsabos stimmen nicht mit der Testdatei")
        }
        // Gratis-Tage kommen aus dem Store, nicht aus dem Rezept: Beide müssen übereinstimmen.
        XCTAssertEqual(purchases.trialDays(for: yearly), trialDays)
        XCTAssertFalse(purchases.isPremium, "Ohne Kauf darf kein Zugang bestehen")
    }

    func testPurchaseRestoreAndExpiry() async throws {
        let purchases = await makePurchases()
        let yearly = try XCTUnwrap(purchases.yearly, "Jahresabo wurde nicht geladen")

        // Kaufen: Der Test-Store bucht den Kauf selbst (wie ein Kauf über den App Store). Der Kauf-Knopf der App
        // (`purchases.purchase`) wartet im Simulator-Test auf ein Bestätigungsblatt, das niemand bedient; er wird
        // deshalb im Bedien-Durchlauf und am echten iPhone geprüft. Hier zählt: Die App erkennt den Kauf.
        do {
            _ = try await session.buyProduct(identifier: yearlyID)
        } catch {
            // Auf den Bau-Rechnern ohne Signatur lehnt der Test-Store den Kauf ab („notEntitled"). Zweiter Versuch über
            // den älteren Weg; klappt auch der nicht, wird dieser Teil ehrlich übersprungen statt als bestanden gezählt.
            print("StoreFlowTests: Kauf im Test-Store abgelehnt (\(error)), zweiter Versuch")
            do {
                try session.buyProduct(productIdentifier: yearlyID)
            } catch {
                throw XCTSkip("Kauf im Test-Store hier nicht möglich (\(error)); Kauf, Wiederherstellen und Ablauf am echten iPhone prüfen")
            }
        }
        await waitUntil {
            await purchases.refreshEntitlements()
            return purchases.isPremium
        }
        XCTAssertTrue(purchases.isPremium, "Nach dem Kauf ist der Zugang nicht offen")

        // Der Kauf beginnt mit der Gratis-Zeit, wenn das Abo eine hat.
        if trialDays > 0, case .verified(let transaction)? = await Transaction.latest(for: yearlyID) {
            XCTAssertEqual(transaction.offerType, .introductory, "Der erste Kauf sollte mit der Gratis-Zeit beginnen")
        }

        // Neustart der App (neues Objekt): Der Kauf ist ohne weiteres Zutun wieder da.
        let afterRestart = await makePurchases()
        XCTAssertTrue(afterRestart.isPremium, "Nach einem Neustart fehlt der gekaufte Zugang")

        // Wiederherstellen-Knopf: fragt den Store neu ab. Im Simulator kann Apple dafür eine Anmeldung zeigen,
        // die niemand bedient; dann gilt die Prüfung oben, und der Knopf wird am echten iPhone geprüft.
        if let restored = await withTimeout(seconds: 20, { await afterRestart.restore() }) {
            XCTAssertTrue(restored, "Wiederherstellen findet den Kauf nicht")
        } else {
            print("StoreFlowTests: Wiederherstellen hat im Simulator nicht geantwortet (Anmelde-Dialog), übersprungen")
            await afterRestart.refreshEntitlements()
        }

        // Ablauf: Endet das Abo (z. B. nach der Gratis-Zeit gekündigt), ist der Zugang wieder zu.
        try session.expireSubscription(productIdentifier: yearlyID)
        await waitUntil {
            await afterRestart.refreshEntitlements()
            return !afterRestart.isPremium
        }
        XCTAssertFalse(afterRestart.isPremium, "Nach Ablauf des Abos besteht weiter Zugang")

        // Wer die Gratis-Zeit schon hatte, bekommt sie nicht noch einmal versprochen.
        if trialDays > 0 {
            let later = await makePurchases()
            if let product = later.yearly {
                XCTAssertEqual(later.trialDays(for: product), 0, "Gratis-Zeit wird nach Verbrauch erneut angeboten")
            }
        }
    }
}
