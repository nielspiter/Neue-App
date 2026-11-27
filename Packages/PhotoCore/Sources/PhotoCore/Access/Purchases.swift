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
            if let yearly {
                eligibleForTrial = await yearly.subscription?.isEligibleForIntroOffer ?? false
            }
        } catch {
            loadFailed = true
        }
    }

    public func reloadProducts() async {
        products = []
        await loadProducts()
    }

    /// Kauft ein Abo. Gibt `true` zurück, wenn es danach aktiv ist.
    @discardableResult
    public func purchase(_ product: Product) async throws -> Bool {
        let result = try await product.purchase()
        switch result {
        case .success(let verification):
            if case .verified(let transaction) = verification {
                await transaction.finish()
            }
            await refreshEntitlements()
            return isPremium
        case .pending, .userCancelled:
            return false
        @unknown default:
            return false
        }
    }

    public func restore() async {
        try? await AppStore.sync()
        await refreshEntitlements()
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
