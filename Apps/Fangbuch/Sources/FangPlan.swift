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
    var charge: String { chargeText(today: FangClock.now) }

    /// Kurz und fest am Kaufknopf: „danach 29,99 € pro Jahr, verlängert sich“; ohne Gratis-Tage nur Preis und Verlängerung.
    var renewalLine: String {
        let span: String = CoreText.current(isYearly ? "period.year" : "period.month")
        let amount: String = String(format: CoreText.current(trialDays > 0 ? "paywall.cta.then" : "paywall.cta.price"), price.glued, span)
        return T("paywall.renewsLine", amount)
    }

    /// Neue Gestaltung, alles in einem: „7 Tage gratis, danach 24,99 € pro Jahr, verlängert sich. Jederzeit kündbar. Erste Abbuchung am …“.
    /// `hasAmount` = nein, wenn Betrag und Verlängerung schon fest am Knopf stehen: Sie stehen nie zweimal da (reine Logik, getestet).
    /// `keepsDate` = der Tag bleibt in einer Zeile; bei sehr großer Schrift nein, dort wäre er breiter als die Seite.
    func condition(hasAmount: Bool, keepsDate: Bool = true, today: Date = FangClock.now, calendar: Calendar = TextLanguage.calendar) -> String {
        var start: [String] = []
        if trialDays > 0 { start.append(T("pay.trial.short", trialDays)) }
        if hasAmount { start.append(renewalLine) }
        let day: String = Self.dayText(chargeDay(today: today, calendar: calendar), calendar: calendar)
        let first: String = T("pay.charge.first", keepsDate ? day.glued : day)
        let cancel: String = T("pay.cancelAnytime")
        let lead: String = start.isEmpty ? "" : start.joined(separator: ", ") + ". "
        return lead + cancel + " " + first
    }

    /// Mit dem Tag der ersten Abbuchung: nach der Probezeit, sonst heute (reine Logik, getestet).
    func chargeText(today: Date, calendar: Calendar = TextLanguage.calendar) -> String {
        let first = T("pay.charge.first", Self.dayText(chargeDay(today: today, calendar: calendar), calendar: calendar))
        if trialDays > 0 {
            let after = isYearly ? T("pay.charge.trial.year", price.glued) : T("pay.charge.trial.month", price.glued)
            return T("pay.trial.short", trialDays) + ". " + after + " " + first
        }
        let now = isYearly ? T("pay.charge.year", price.glued) : T("pay.charge.month", price.glued)
        return now + " " + first
    }

    func chargeDay(today: Date, calendar: Calendar = TextLanguage.calendar) -> Date {
        FangLanguage.calendar(device: calendar).date(byAdding: .day, value: trialDays, to: today) ?? today
    }

    static func dayText(_ date: Date, calendar: Calendar = TextLanguage.calendar) -> String {
        date.formatted(.dateTime.day().month(.wide).year().locale(FangLanguage.locale).local(calendar))
    }

    /// Wo gekündigt wird, mit der Frist, falls es eine Probezeit gibt.
    var cancelPath: String {
        let path = T("pay.cancel.path")
        return trialDays > 0 ? path + " " + T("pay.cancel.trial") : path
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
