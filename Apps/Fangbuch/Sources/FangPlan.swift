import Foundation
import StoreKit
import PhotoCore

/// Ein Tarif der Bezahlseite. Der Preis kommt immer von Apple; Beispielpreise gibt es nur im Testbau für Bildschirmfotos.
struct FangPlan: Identifiable {
    let id: String
    let isYearly: Bool
    let price: String
    /// Jahrespreis auf den Monat umgerechnet; `nil` beim Monatsabo.
    let perMonth: String?
    let trialDays: Int
    let product: Product?

    /// „Jährlich“
    var name: String { T(isYearly ? "pay.yearly" : "pay.monthly") }

    /// „24,99 € im Jahr“, für das Vorlesen
    var title: String { isYearly ? T("pay.year", price.glued) : T("pay.month", price.glued) }

    /// Leise Zeile unter dem Namen: der Monatspreis des Jahresabos, sonst wann es losgeht.
    var detail: String {
        if let perMonth { return T("pay.perMonth", perMonth.glued) }
        return trialDays > 0 ? T("pay.trial.short", trialDays) : T("pay.now")
    }

    /// „Startet sofort“ steht nicht in der Zeile, es sagt nichts Neues.
    var showsDetail: Bool { perMonth != nil || trialDays > 0 }

    /// „7 Tage gratis testen“, ohne Probezeit „Jahresabo starten“; bei großer Schrift kürzer.
    func button(short: Bool = false) -> String {
        if trialDays > 0 { return short ? T("pay.trial.short", trialDays) : T("pay.trial", trialDays) }
        return isYearly ? T("pay.start.year") : T("pay.start.month")
    }

    /// Der Satz am Knopf: was wann abgebucht wird und dass man kündigen kann.
    var charge: String {
        if trialDays > 0 {
            return T("pay.trial.short", trialDays) + ". "
                + (isYearly ? T("pay.charge.trial.year", price.glued) : T("pay.charge.trial.month", price.glued))
        }
        return isYearly ? T("pay.charge.year", price.glued) : T("pay.charge.month", price.glued)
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
    static func all(_ purchases: Purchases) -> [FangPlan] {
        if showsSamples { return samples(purchases.config) }
        var result: [FangPlan] = []
        if let yearly = purchases.yearly {
            let monthly: Decimal = yearly.price / 12
            result.append(FangPlan(id: yearly.id, isYearly: true, price: yearly.textPrice,
                                   perMonth: Money.store(monthly, style: yearly.priceFormatStyle),
                                   trialDays: purchases.trialDays(for: yearly), product: yearly))
        }
        if let monthly = purchases.monthly {
            result.append(FangPlan(id: monthly.id, isYearly: false, price: monthly.textPrice, perMonth: nil,
                                   trialDays: purchases.trialDays(for: monthly), product: monthly))
        }
        return result
    }

    static func samples(_ config: SubscriptionConfig) -> [FangPlan] {
        [
            FangPlan(id: "yearly", isYearly: true, price: money(config.sampleYearlyPrice),
                     perMonth: money(config.sampleYearlyPrice / 12), trialDays: config.trialDays, product: nil),
            FangPlan(id: "monthly", isYearly: false, price: money(config.sampleMonthlyPrice), perMonth: nil,
                     trialDays: 0, product: nil)
        ]
    }

    static func money(_ amount: Double) -> String {
        amount.formatted(.currency(code: "EUR").locale(FangLanguage.locale))
    }
}
