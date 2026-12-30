import Foundation
import StoreKit
import Observation

/// Abos über StoreKit 2 (Apple). Kein eigener Server, kein Konto.
@MainActor
@Observable
public final class Purchases {
    public private(set) var products: [Product] = []
    public private(set) var isPremium = false
    public private(set) var isLoading = false
    public private(set) var loadFailed = false
    /// Testzugang für TestFlight und Entwicklung (nie im App Store aktiv).
    public private(set) var developerUnlock = false
    public private(set) var canUseDeveloperUnlock = false
    public private(set) var eligibleForTrial = true
    /// Gekaufte, noch nicht verbrauchte Auswertungen aus Paketen (nur auf diesem iPhone).
    public private(set) var packCredits = 0
    /// Ende des gekauften Zugangs auf Zeit, falls einer läuft. Er endet von selbst.
    public private(set) var passExpires: Date?
    /// Einmalkauf „für immer" ist vorhanden.
    public private(set) var hasLifetime = false

    public let config: SubscriptionConfig
    private var updatesTask: Task<Void, Never>?

    public init(config: SubscriptionConfig) {
        self.config = config
        self.developerUnlock = UserDefaults.standard.bool(forKey: "core.devUnlock")
        self.packCredits = Int(Keychain.string(for: Self.creditsKey) ?? "") ?? 0
        updatesTask = Task { [weak self] in
            for await update in Transaction.updates {
                if case .verified(let transaction) = update {
                    self?.creditPack(transaction)
                    await transaction.finish()
                }
                await self?.refreshEntitlements()
            }
        }
        Task {
            await detectEnvironment()
            await refreshEntitlements()
            await loadProducts()
        }
    }

    public var hasAccess: Bool { isPremium || developerUnlock }

    public var yearly: Product? { products.first { $0.id == config.yearlyID } }
    public var monthly: Product? { products.first { $0.id == config.monthlyID } }
    public var weekly: Product? { products.first { $0.id == config.weeklyID } }
    public var lifetime: Product? { products.first { $0.id == config.oneTime.lifetimeID } }
    public var pass: Product? { products.first { $0.id == config.oneTime.passID } }
    public var pack: Product? { products.first { $0.id == config.oneTime.packID } }

    private static let creditsKey = "pack-credits"
    private static let creditedKey = "pack-credited-ids"

    /// Schreibt ein gekauftes Paket gut. Jeder Kauf zählt genau einmal, auch wenn Apple ihn mehrfach meldet.
    private func creditPack(_ transaction: Transaction) {
        guard let packID = config.oneTime.packID, transaction.productID == packID, transaction.revocationDate == nil else { return }
        let id = String(transaction.id)
        var credited = (Keychain.string(for: Self.creditedKey) ?? "").split(separator: ",").map(String.init)
        guard !credited.contains(id) else { return }
        credited.append(id)
        Keychain.set(credited.suffix(60).joined(separator: ","), for: Self.creditedKey)
        packCredits += config.oneTime.packScans
        Keychain.set(String(packCredits), for: Self.creditsKey)
    }

    /// Verbraucht eine gekaufte Auswertung. Nur nach einer gelungenen Auswertung aufrufen.
    func consumePackCredit() {
        guard packCredits > 0 else { return }
        packCredits -= 1
        Keychain.set(String(packCredits), for: Self.creditsKey)
    }

    public func loadProducts() async {
        guard products.isEmpty else { return }
        isLoading = true
        defer { isLoading = false }
        do {
            let loaded = try await Product.products(for: config.allIDs)
            products = loaded.sorted { $0.price > $1.price }
            loadFailed = loaded.isEmpty
            if let subscription = loaded.compactMap(\.subscription).first {
                eligibleForTrial = await subscription.isEligibleForIntroOffer
            }
        } catch {
            loadFailed = true
        }
    }

    public func reloadProducts() async {
        products = []
        await loadProducts()
    }

    public enum PurchaseOutcome: Sendable {
        /// Abo ist jetzt aktiv.
        case active
        /// Kauf wartet auf Freigabe (z. B. "Kaufanfrage" in der Familienfreigabe).
        case pending
        case cancelled
    }

    /// Kauft ein Abo.
    @discardableResult
    public func purchase(_ product: Product) async throws -> PurchaseOutcome {
        let result = try await product.purchase()
        switch result {
        case .success(let verification):
            var boughtPack = false
            if case .verified(let transaction) = verification {
                let before = packCredits
                creditPack(transaction)
                boughtPack = packCredits > before
                await transaction.finish()
            }
            await refreshEntitlements()
            return isPremium || boughtPack ? .active : .cancelled
        case .pending:
            return .pending
        case .userCancelled:
            return .cancelled
        @unknown default:
            return .cancelled
        }
    }

    /// Stellt Käufe wieder her. Gibt `true` zurück, wenn danach ein Abo aktiv ist.
    @discardableResult
    public func restore() async -> Bool { await restorePurchases() == .restored }

    /// Ausgang der Wiederherstellung. `unreachable` und `cancelled` heißen: Es ist offen, ob es einen Kauf gibt.
    public enum RestoreOutcome: Sendable, Equatable { case restored, notFound, cancelled, unreachable }

    public func restorePurchases() async -> RestoreOutcome {
        var failure: Error?
        do { try await AppStore.sync() } catch { failure = error }
        await refreshEntitlements()
        return Self.restoreOutcome(isPremium: isPremium, failure: failure)
    }

    nonisolated static func restoreOutcome(isPremium: Bool, failure: Error?) -> RestoreOutcome {
        if isPremium { return .restored }
        guard let failure else { return .notFound }
        if case StoreKitError.userCancelled = failure { return .cancelled }
        return .unreachable
    }

    /// Länge des Gratis-Tests dieses Abos in Tagen, so wie er in App Store Connect eingestellt ist.
    /// 0, wenn es keinen Test gibt oder der Nutzer ihn schon verbraucht hat.
    public func trialDays(for product: Product) -> Int {
        guard eligibleForTrial,
              let offer = product.subscription?.introductoryOffer,
              offer.paymentMode == .freeTrial else { return 0 }
        let value = offer.period.value
        switch offer.period.unit {
        case .day: return value
        case .week: return value * 7
        case .month: return value * 30
        case .year: return value * 365
        @unknown default: return 0
        }
    }

    public func refreshEntitlements() async {
        var active = false
        var lifetime = false
        var passEnd: Date?
        let now = Date()
        for await entitlement in Transaction.currentEntitlements {
            guard case .verified(let transaction) = entitlement, transaction.revocationDate == nil else { continue }
            let id = transaction.productID
            if config.subscriptionIDs.contains(id) {
                active = true
            } else if id == config.oneTime.lifetimeID {
                lifetime = true
            } else if id == config.oneTime.passID {
                // Zugang auf Zeit: Apple kennt kein Ablaufdatum, also rechnen wir es aus dem Kauftag.
                let end = Calendar.current.date(byAdding: .day, value: config.oneTime.passDays, to: transaction.purchaseDate)
                    ?? transaction.purchaseDate
                if end > now, end > (passEnd ?? .distantPast) { passEnd = end }
            }
        }
        hasLifetime = lifetime
        passExpires = passEnd
        isPremium = active || lifetime || passEnd != nil
    }

    public func setDeveloperUnlock(_ on: Bool) {
        guard canUseDeveloperUnlock else { return }
        developerUnlock = on
        UserDefaults.standard.set(on, forKey: "core.devUnlock")
    }

    private func detectEnvironment() async {
        #if DEBUG
        canUseDeveloperUnlock = true
        #else
        if let verification = try? await AppTransaction.shared,
           case .verified(let appTransaction) = verification {
            canUseDeveloperUnlock = appTransaction.environment != .production
        }
        #endif
        if !canUseDeveloperUnlock { developerUnlock = false }
    }
}

/// Wer darf gerade analysieren? Abo oder noch Gratis-Analysen übrig.
@MainActor
@Observable
public final class AccessGate {
    public let purchases: Purchases
    public let freeScans: Int
    public private(set) var freeScansUsed: Int

    public init(purchases: Purchases, freeScans: Int) {
        self.purchases = purchases
        self.freeScans = freeScans
        self.freeScansUsed = Int(Keychain.string(for: "free-scans-used") ?? "") ?? 0
    }

    public var freeScansLeft: Int { max(0, freeScans - freeScansUsed) }
    /// Gekaufte Auswertungen aus Paketen, die noch übrig sind.
    public var paidScansLeft: Int { purchases.packCredits }
    public var canScan: Bool { purchases.hasAccess || freeScansLeft > 0 || paidScansLeft > 0 }

    /// Nur nach einer erfolgreichen Analyse aufrufen. Erst werden die Gratis-Auswertungen
    /// verbraucht, danach gekaufte aus einem Paket.
    public func recordSuccessfulScan() {
        guard !purchases.hasAccess else { return }
        if freeScansLeft > 0 {
            freeScansUsed += 1
            Keychain.set(String(freeScansUsed), for: "free-scans-used")
        } else {
            purchases.consumePackCredit()
        }
    }
}

public extension Product {
    /// Preis von Apple in der Schreibweise der Texte. Immer statt `displayPrice` zeigen.
    var textPrice: String { Money.store(price, style: priceFormatStyle, apple: displayPrice) }
}
