import Foundation
import StoreKit
import PhotoCore

/// Ein Tarif der Bezahlseite. Der Preis kommt immer von Apple; Beispielpreise gibt es nur im Testbau für Bildschirmfotos.
struct PremiumPlan: Identifiable {
    let id: String
    let isYearly: Bool
    let price: String
    /// Jahrespreis auf den Monat umgerechnet; nil beim Monatsabo.
    let perMonth: String?
    let trialDays: Int
    let product: Product?

    var title: String { isYearly ? T("pay.year") : T("pay.month") }

    /// „7 Tage kostenlos testen“, ohne Probezeit „Jahresabo starten“.
    var button: String {
        if trialDays > 0 { return trialDays == 1 ? T("pay.trial.one") : T("pay.trial", trialDays) }
        return isYearly ? T("pay.start.year") : T("pay.start.month")
    }

    /// Steht direkt über dem Kaufknopf: wann abgebucht wird und wie viel.
    func charge(now: Date = .now, calendar: Calendar = TextLanguage.calendar) -> String {
        guard trialDays > 0 else { return T("pay.charge.today", price) }
        let day = (calendar.date(byAdding: .day, value: trialDays, to: now) ?? now).longDay
        return T("pay.charge.first", day, price)
    }

    /// Steht direkt unter dem Kaufknopf: wie oft danach und wie man kündigt.
    var renewal: String { isYearly ? T("pay.then.year") : T("pay.then.month") }

    /// „7 Tage gratis“ oder „ohne Gratistage“ unter dem Namen des Tarifs.
    var trialNote: String {
        if trialDays == 0 { return T("pay.days.none") }
        return trialDays == 1 ? T("pay.days.one") : T("pay.days", trialDays)
    }

    /// Beispielpreise nur im Testbau und nur für Bildschirmfotos.
    static var showsSamples: Bool {
        #if DEBUG
        return UserDefaults.standard.bool(forKey: "showPaywall")
        #else
        return false
        #endif
    }

    /// Jahr zuerst; leer, solange Apple keine Preise geliefert hat.
    @MainActor
    static func all(_ purchases: Purchases) -> [PremiumPlan] {
        if showsSamples { return samples(purchases.config) }
        var result: [PremiumPlan] = []
        if let yearly = purchases.yearly {
            let monthly: Decimal = yearly.price / 12
            result.append(PremiumPlan(id: yearly.id, isYearly: true, price: yearly.textPrice,
                                      perMonth: Money.store(monthly, style: yearly.priceFormatStyle),
                                      trialDays: purchases.trialDays(for: yearly), product: yearly))
        }
        if let monthly = purchases.monthly {
            result.append(PremiumPlan(id: monthly.id, isYearly: false, price: monthly.textPrice, perMonth: nil,
                                      trialDays: purchases.trialDays(for: monthly), product: monthly))
        }
        return result
    }

    static func samples(_ config: SubscriptionConfig) -> [PremiumPlan] {
        [
            PremiumPlan(id: "yearly", isYearly: true, price: money(config.sampleYearlyPrice),
                        perMonth: money(config.sampleYearlyPrice / 12), trialDays: config.trialDays, product: nil),
            PremiumPlan(id: "monthly", isYearly: false, price: money(config.sampleMonthlyPrice), perMonth: nil,
                        trialDays: 0, product: nil)
        ]
    }

    static func money(_ amount: Double) -> String {
        amount.formatted(.currency(code: "EUR").locale(AppSprache.locale))
    }
}

/// Was im Profil unter „Premium“ steht, aus den Angaben von Apple.
enum PremiumStatus: Equatable {
    /// Kein Abo.
    case none
    /// Aktiv, aber ohne nähere Angaben (z. B. offline).
    case active
    /// Gratis-Tage laufen, danach verlängert es sich.
    case trial(until: Date, price: String?, yearly: Bool)
    case renews(on: Date, price: String?, yearly: Bool)
    /// Gekündigt, läuft noch bis zum Datum.
    case ends(on: Date)

    var line: String? {
        switch self {
        case .none: return nil
        case .active: return CoreText.current("settings.premiumActive")
        case .trial(let until, let price, let yearly):
            guard let price else { return T("premium.trial.short", until.longDay) }
            return yearly ? T("premium.trial.year", until.longDay, price) : T("premium.trial.month", until.longDay, price)
        case .renews(let on, let price, let yearly):
            guard let price else { return T("premium.renews.short", on.longDay) }
            return yearly ? T("premium.renews.year", on.longDay, price) : T("premium.renews.month", on.longDay, price)
        case .ends(let on): return T("premium.ends", on.longDay)
        }
    }

    /// Liest nur, was Apple auf dem Gerät bestätigt hat; ändert nichts.
    @MainActor
    static func load(_ purchases: Purchases) async -> PremiumStatus {
        #if DEBUG
        // Nur für Bildschirmfotos (`-shotPremium YES`): Zeile während der Gratis-Tage.
        if UserDefaults.standard.bool(forKey: "shotPremium") {
            let until = Calendar.current.date(byAdding: .day, value: 4, to: .now) ?? .now
            return .trial(until: until, price: PremiumPlan.money(purchases.config.sampleYearlyPrice), yearly: true)
        }
        #endif
        let ids = [purchases.config.yearlyID, purchases.config.monthlyID]
        for await result in StoreKit.Transaction.currentEntitlements {
            guard case .verified(let transaction) = result, ids.contains(transaction.productID),
                  let end = transaction.expirationDate else { continue }
            await purchases.loadProducts()
            let current = [purchases.yearly, purchases.monthly].compactMap { $0 }.first { $0.id == transaction.productID }
            let renewal = await renewalInfo(current, originalID: transaction.originalID)
            if let renewal, !renewal.willAutoRenew { return .ends(on: end) }
            // Wer den Tarif gewechselt hat, zahlt ab der nächsten Abbuchung den neuen.
            let nextID = renewal?.autoRenewPreference ?? transaction.productID
            let price = [purchases.yearly, purchases.monthly].compactMap { $0 }.first { $0.id == nextID }?.displayPrice
            let yearly = nextID == purchases.config.yearlyID
            return transaction.offerType == .introductory
                ? .trial(until: end, price: price, yearly: yearly) : .renews(on: end, price: price, yearly: yearly)
        }
        return purchases.isPremium ? .active : .none
    }

    private static func renewalInfo(_ product: Product?, originalID: UInt64) async -> Product.SubscriptionInfo.RenewalInfo? {
        guard let statuses = try? await product?.subscription?.status else { return nil }
        for status in statuses {
            guard case .verified(let transaction) = status.transaction, transaction.originalID == originalID,
                  case .verified(let info) = status.renewalInfo else { continue }
            return info
        }
        return nil
    }
}
