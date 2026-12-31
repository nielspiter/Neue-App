import Foundation
import StoreKit
import PhotoCore

/// Ein Tarif der Bezahlseite. Der Preis kommt immer von Apple; Beispielpreise gibt es nur im Testbau für Bildschirmfotos.
struct AspektaPlan: Identifiable {
    let id: String
    let isYearly: Bool
    let price: String
    /// Jahrespreis auf den Monat umgerechnet; nil beim Monatsabo.
    let perMonth: String?
    let trialDays: Int
    let product: Product?

    /// „Jährlich“
    var name: String { T(isYearly ? "pay.yearly" : "pay.monthly") }

    /// „34,99 € pro Jahr“; `strong` hebt den Betrag hervor.
    func priceText(strong: Bool = false) -> String {
        let amount = strong ? "**\(price.glued)**" : price.glued
        return T(isYearly ? "pay.year" : "pay.month", amount)
    }

    /// „7 Tage gratis“, sonst „jederzeit kündbar“.
    var note: String { trialDays > 0 ? T("pay.trial", trialDays) : T("pay.cancel") }

    /// „2,92 € im Monat“ unter dem Jahrespreis.
    var perMonthText: String? { perMonth.map { T("pay.permonth", $0.glued) } }

    var button: String {
        if trialDays > 0 { return T("pay.button.trial", trialDays) }
        return T(isYearly ? "pay.button.year" : "pay.button.month")
    }

    /// Zweite Zeile im Knopf: „danach 34,99 € pro Jahr“, ohne Gratis-Tage der Preis allein.
    var buttonPrice: String { trialDays > 0 ? T("pay.button.then", priceText()) : priceText() }

    /// Tag, an dem die Erinnerung vor dem Ende der Gratis-Tage kommt; nil, wenn es keine gibt.
    var reminderDay: Int? { trialDays > 1 ? Reminders.trialReminderDay(trialDays: trialDays) : nil }

    /// Kurz und fest unter dem Kaufknopf, der den Betrag schon nennt: Tag der ersten Abbuchung und Verlängerung.
    func renewalLine(now: Date = SkyClock.now) -> String {
        guard trialDays > 0 else { return T("pay.renews.now") }
        let start = Calendar.current.date(byAdding: .day, value: trialDays, to: now) ?? now
        return T("pay.renews.first", DateText.dayMonth(start))
    }

    /// Was wann abgebucht wird und bis wann man kündigen kann.
    func charge(now: Date = SkyClock.now) -> String {
        guard trialDays > 0 else { return T("pay.charge", priceText()) }
        let start = Calendar.current.date(byAdding: .day, value: trialDays, to: now) ?? now
        return T("pay.charge.trial", DateText.dayMonth(start), priceText())
    }

    /// Beispielpreise nur im Testbau und nur für Bildschirmfotos.
    static var showsSamples: Bool {
        #if DEBUG
        return UserDefaults.standard.bool(forKey: "showPaywall")
        #else
        return false
        #endif
    }

    /// Preis, der schon bei der ersten Frage steht. Bildschirmfotos zeigen den Beispielpreis: Im Simulator liefert Apple keinen.
    @MainActor static func first(_ purchases: Purchases) -> AspektaPlan? {
        if let plan = all(purchases).first { return plan }
        #if DEBUG
        if UserDefaults.standard.object(forKey: "shotStage") != nil { return samples(purchases.config).first }
        #endif
        return nil
    }

    /// Jahr zuerst; leer, solange Apple keine Preise geliefert hat.
    @MainActor static func all(_ purchases: Purchases) -> [AspektaPlan] {
        if showsSamples { return samples(purchases.config) }
        var result: [AspektaPlan] = []
        if let yearly = purchases.yearly {
            let monthly: Decimal = yearly.price / 12
            result.append(AspektaPlan(id: yearly.id, isYearly: true, price: money(yearly.price, style: yearly.priceFormatStyle, apple: yearly.displayPrice),
                                      perMonth: money(monthly, style: yearly.priceFormatStyle),
                                      trialDays: purchases.trialDays(for: yearly), product: yearly))
        }
        if let monthly = purchases.monthly {
            result.append(AspektaPlan(id: monthly.id, isYearly: false, price: money(monthly.price, style: monthly.priceFormatStyle, apple: monthly.displayPrice), perMonth: nil,
                                      trialDays: purchases.trialDays(for: monthly), product: monthly))
        }
        return result
    }

    static func samples(_ config: SubscriptionConfig) -> [AspektaPlan] {
        [
            AspektaPlan(id: "yearly", isYearly: true, price: money(config.sampleYearlyPrice), perMonth: money(config.sampleYearlyPrice / 12),
                        trialDays: config.trialDays, product: nil),
            AspektaPlan(id: "monthly", isYearly: false, price: money(config.sampleMonthlyPrice), perMonth: nil, trialDays: 0, product: nil)
        ]
    }

    static func money(_ amount: Double) -> String { amount.formatted(.currency(code: "EUR").locale(AspektaLanguage.numbers)) }

    /// Betrag und Währung sind immer die von Apple; nur die Schreibweise folgt der Sprache der Texte. Passt Apples Text (`apple`) schon dazu, bleibt er, wie er ist.
    static func money(_ amount: Decimal, style: Decimal.FormatStyle.Currency, apple: String? = nil) -> String {
        let wanted = AspektaLanguage.numbers
        if let apple, style.locale.language.languageCode == wanted.language.languageCode,
           AspektaLanguage.numbers(language: AspektaLanguage.effective, device: style.locale).region == style.locale.region { return apple }
        // Schreibt Apple den Preis ohne Nachkommastellen (etwa in Taiwan), bleibt es dabei.
        let isWhole = apple.map { $0.filter(\.isNumber) == "\(amount)" } ?? false
        return isWhole ? amount.formatted(style.locale(wanted).precision(.fractionLength(0))) : amount.formatted(style.locale(wanted))
    }
}

/// Das Beispiel auf der Bezahlseite: 56 Tage, an vier davon stand der Mond quer. Keine echten Tage, und so beschriftet.
enum ExamplePattern {
    /// Neben den gezählten Tagen bleibt Platz: Kein anderer Tag liegt auf ihrem Ring.
    static let moods = [4, 3, 4, 5, 3, 4, 4, 3, 5, 4, 3, 4, 4, 5, 3, 4, 3, 4, 5, 4, 3, 4, 4, 3, 5, 4, 4, 3]

    static let dots: [MonthDot] = {
        var heavy = 0
        return (0..<56).map { i in
            // Der Mond rückt am Tag um gut 13° weiter; quer steht er an dem Tag, der 90° oder 270° am nächsten liegt.
            let turn = Ephemeris.norm(100 + 13.176 * Double(i))
            let isCounted = min(abs(turn - 90), abs(turn - 270)) <= 6.588
            if isCounted { heavy += 1 }
            let mood = isCounted ? (heavy % 2 == 0 ? 2 : 1) : moods[(i * 5 + 3) % moods.count]
            return MonthDot(turn: turn, mood: Double(mood), isCounted: isCounted)
        }
    }()
}
