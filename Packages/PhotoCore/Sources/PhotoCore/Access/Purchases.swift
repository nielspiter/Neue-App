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

    public let config: SubscriptionConfig
    private var updatesTask: Task<Void, Never>?

    public init(config: SubscriptionConfig) {
        self.config = config
        self.developerUnlock = UserDefaults.standard.bool(forKey: "core.devUnlock")
        updatesTask = Task { [weak self] in
            for await update in Transaction.updates {
                if case .verified(let transaction) = update {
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
            if case .verified(let transaction) = verification {
                await transaction.finish()
            }
            await refreshEntitlements()
            return isPremium ? .active : .cancelled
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
    public func restore() async -> Bool {
        try? await AppStore.sync()
        await refreshEntitlements()
        return isPremium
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
        for await entitlement in Transaction.currentEntitlements {
            if case .verified(let transaction) = entitlement,
               config.allIDs.contains(transaction.productID),
               transaction.revocationDate == nil {
                active = true
            }
        }
        isPremium = active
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
    public var canScan: Bool { purchases.hasAccess || freeScansLeft > 0 }

    /// Nur nach einer erfolgreichen Analyse aufrufen.
    public func recordSuccessfulScan() {
        guard !purchases.hasAccess else { return }
        freeScansUsed += 1
        Keychain.set(String(freeScansUsed), for: "free-scans-used")
    }
}
