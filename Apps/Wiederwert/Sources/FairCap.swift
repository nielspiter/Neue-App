import Foundation
import StoreKit
import PhotoCore

// Faire Obergrenze für KI-Auswertungen (nach dem Vorbild von GainPlate, `PremiumGate`).
// - Ohne Abo bleibt alles wie bisher: 3 Gratis-Teile, gezählt vom Kern (`AccessGate`). Diese Grenze greift nur mit Abo
//   oder Testwoche (`purchases.hasAccess`).
// - Gezählt wird jede gelungene KI-Auswertung (neues Foto, Angebots-Prüfung, Neubewertung mit Ergänzungen), nur auf
//   diesem iPhone (UserDefaults), nach Kalendertag und Kalendermonat. Fehlschläge, abgelehnte Fotos und Beispiel-Ergebnisse
//   zählen nie (W-14, `Selling.countsAsFreeItem`). Der Vermittler kennt keine Nutzer und speichert nichts.
// - Hinweis erst kurz vor der Grenze, ruhig, ohne Kaufhinweis. Ist die Grenze erreicht, öffnet sich keine Kamera, sondern ein
//   Satz mit Ergebnis und nächstem Schritt; Stapel, Fahrplan, Teilen und Export bleiben nutzbar.

/// Die Grenzwerte an einer Stelle.
/// Vorläufig, Fragebogen 7.12.: Empfehlung, bis der Inhaber im Fragebogen entscheidet. Nur hier ändern; Texte und
/// Bezahlseite lesen die Zahlen von hier.
enum FairCap {
    /// Abo: höchstens so viele Auswertungen je Kalendertag (vorläufig, Fragebogen 7.12.).
    static let subscriptionDaily = 25
    /// Abo: höchstens so viele Auswertungen je Kalendermonat (vorläufig, Fragebogen 7.12.).
    static let subscriptionMonthly = 150
    /// Testwoche: höchstens so viele Auswertungen je Kalendertag (vorläufig, Fragebogen 7.12.).
    static let trialDaily = 10
    /// Testwoche: höchstens so viele Auswertungen in der ganzen Testzeit (vorläufig, Fragebogen 7.12.).
    static let trialTotal = 30
    /// Abo: Hinweis „Heute noch …“ erst ab so vielen Auswertungen am Tag (vorläufig, Fragebogen 7.12.).
    static let subscriptionHintFrom = 20
    /// Testwoche: Hinweis erst ab so vielen Auswertungen am Tag (vorläufig, Fragebogen 7.12.).
    static let trialHintFrom = 8

    static func dailyCap(inTrial: Bool) -> Int { inTrial ? trialDaily : subscriptionDaily }

    /// Darf eine neue Auswertung starten? Ohne Abo entscheidet allein der Kern (Gratis-Teile, Bezahlseite).
    static func start(hasAccess: Bool, inTrial: Bool, usage: AnalysisUsage) -> AnalysisStart {
        guard hasAccess else { return .allowed }
        // Zuerst die längere Grenze: Dann stimmt der Satz „morgen geht es weiter“ nie, wenn morgen gar nicht hilft.
        if inTrial {
            if usage.trialTotal >= trialTotal { return .trialCapReached }
            if usage.today >= trialDaily { return .dayCapReached }
        } else {
            if usage.thisMonth >= subscriptionMonthly { return .monthCapReached }
            if usage.today >= subscriptionDaily { return .dayCapReached }
        }
        return .allowed
    }

    /// So viele Auswertungen gehen heute noch (die engere der beiden Grenzen).
    static func left(inTrial: Bool, usage: AnalysisUsage) -> Int {
        let day: Int = dailyCap(inTrial: inTrial) - usage.today
        let longer: Int = inTrial ? trialTotal - usage.trialTotal : subscriptionMonthly - usage.thisMonth
        return max(0, min(day, longer))
    }

    /// Kleiner Hinweis „Heute noch …“: nur mit Abo oder Test, nur kurz vor der Grenze, nie, wenn sie schon erreicht ist.
    /// Kurz vor der Grenze heißt: ab der Hinweis-Schwelle am Tag, oder wenn insgesamt nur noch so wenige übrig sind.
    static func showsHint(hasAccess: Bool, inTrial: Bool, usage: AnalysisUsage) -> Bool {
        guard hasAccess, start(hasAccess: true, inTrial: inTrial, usage: usage) == .allowed else { return false }
        let hintFrom: Int = inTrial ? trialHintFrom : subscriptionHintFrom
        let nearDay: Bool = usage.today >= hintFrom
        let nearLonger: Bool = left(inTrial: inTrial, usage: usage) <= dailyCap(inTrial: inTrial) - hintFrom
        return nearDay || nearLonger
    }

    /// Satz zum Hinweis kurz vor der Grenze.
    static func hintText(left: Int) -> String {
        left == 1 ? T("cap.hint.one") : T("cap.hint", left)
    }

    /// Ruhiger Satz, wenn die Grenze erreicht ist: Ergebnis und nächster Schritt.
    static func reachedText(_ start: AnalysisStart) -> String {
        switch start {
        case .allowed: return ""
        case .dayCapReached:
            return T("cap.reached.day", dailyCap(inTrial: WiederwertTrial.isInTrial))
        case .monthCapReached: return T("cap.reached.month", subscriptionMonthly)
        case .trialCapReached: return T("cap.reached.trial", trialTotal)
        }
    }

    /// Ab wann es wieder geht: Tagesgrenze = Beginn des nächsten Kalendertags, Monatsgrenze = Beginn des nächsten
    /// Kalendermonats (derselbe Kalender wie der Zähler `AnalysisQuota`). Bei der Testzeit gibt es keinen Zeitpunkt
    /// (es hängt am Abo, nicht an der Uhr), ebenso wenn nichts gesperrt ist: dann `nil`, der Satz kommt ohne Uhrzeit.
    static func resumeDate(_ start: AnalysisStart, now: Date = .now, calendar: Calendar = .app) -> Date? {
        switch start {
        case .dayCapReached:
            return calendar.date(byAdding: .day, value: 1, to: calendar.startOfDay(for: now))
        case .monthCapReached:
            return calendar.dateInterval(of: .month, for: now)?.end
        case .allowed, .trialCapReached:
            return nil
        }
    }

    /// Der Zeitpunkt als Text („Morgen, 00:00“, „1. Januar 2027 um 00:00“), in der Sprache des Geräts.
    static func resumeText(_ date: Date, calendar: Calendar = .app, locale: Locale = AppLanguage.locale) -> String {
        let formatter = DateFormatter()
        formatter.calendar = calendar
        formatter.timeZone = calendar.timeZone
        formatter.locale = locale
        formatter.dateStyle = .medium
        formatter.timeStyle = .short
        formatter.doesRelativeDateFormatting = true
        return formatter.string(from: date)
    }

    /// Satz für den ruhigen Hinweis der neuen Oberfläche: Zahl aus den Grenzwerten, Zeitpunkt aus `resumeDate`.
    /// Ohne Zeitpunkt (Testzeit) bleibt es beim bisherigen Satz ohne Uhrzeit.
    static func noticeText(_ start: AnalysisStart, inTrial: Bool, now: Date = .now,
                           calendar: Calendar = .app, locale: Locale = AppLanguage.locale) -> String {
        guard let resume = resumeDate(start, now: now, calendar: calendar) else {
            return start == .trialCapReached ? T("cap.notice.trial", trialTotal) : ""
        }
        let when: String = resumeText(resume, calendar: calendar, locale: locale)
        switch start {
        case .dayCapReached: return T("cap.notice.day", dailyCap(inTrial: inTrial), when)
        default: return T("cap.notice.month", subscriptionMonthly, when)
        }
    }

    // MARK: Mit dem Zähler dieses iPhones

    /// Prüfung vor dem Öffnen der Kamera (neues Teil oder Angebot prüfen).
    @MainActor
    static func start(_ core: CoreServices, quota: AnalysisQuota = .standard, now: Date = .now) -> AnalysisStart {
        start(hasAccess: core.purchases.hasAccess, inTrial: WiederwertTrial.isInTrial, usage: quota.usage(now: now))
    }

    /// Nach einer Antwort der KI: zählt sie (W-14: nur ein brauchbares, echtes Ergebnis) und gibt zurück, ob sie als
    /// Gratis-Teil zählt. Gezählt wird auch ohne Abo, damit der Stand beim Abschluss eines Abos stimmt.
    static func noteResult(_ analysis: ResaleAnalysis, isDemo: Bool, inTrial: Bool,
                           quota: AnalysisQuota = .standard, now: Date = .now) -> Bool {
        let counts: Bool = Selling.countsAsFreeItem(analysis, isDemo: isDemo)
        if counts { quota.record(inTrial: inTrial, now: now) }
        return counts
    }

    // MARK: Nur für Bildschirmfotos

    /// `-shotCapReached YES`: den Satz zur erreichten Tagesgrenze zeigen.
    static var shotReached: Bool { UserDefaults.standard.bool(forKey: "shotCapReached") }
    /// `-shotCapHint YES`: den Hinweis „Heute noch 5 Auswertungen“ im Stapel zeigen.
    static var shotHint: Bool { UserDefaults.standard.bool(forKey: "shotCapHint") }
}

/// Ergebnis der Prüfung vor einer Auswertung.
enum AnalysisStart: Equatable {
    case allowed
    /// Grenze des Tages erreicht: morgen geht es weiter.
    case dayCapReached
    /// Grenze des Monats im Abo erreicht: am 1. des nächsten Monats geht es weiter.
    case monthCapReached
    /// Grenze der Testzeit erreicht: mit dem Abo geht es weiter.
    case trialCapReached
}

/// Wie viele Auswertungen schon gemacht sind.
struct AnalysisUsage: Equatable {
    var today: Int = 0
    var thisMonth: Int = 0
    /// Alle Auswertungen, die während der Testzeit gemacht wurden.
    var trialTotal: Int = 0
}

/// Zählt gelungene Auswertungen je Kalendertag und Kalendermonat, nur auf diesem iPhone. Kein Server, keine Kennung.
struct AnalysisQuota {
    static let dayKey = "wiederwert.cap.day"
    static let dayCountKey = "wiederwert.cap.dayCount"
    static let monthKey = "wiederwert.cap.month"
    static let monthCountKey = "wiederwert.cap.monthCount"
    static let trialCountKey = "wiederwert.cap.trialCount"
    static let standard = AnalysisQuota(defaults: .standard)

    let defaults: UserDefaults
    var calendar: Calendar = .app

    private func dayStart(_ now: Date) -> Double {
        calendar.startOfDay(for: now).timeIntervalSince1970
    }

    private func monthStart(_ now: Date) -> Double {
        (calendar.dateInterval(of: .month, for: now)?.start ?? calendar.startOfDay(for: now)).timeIntervalSince1970
    }

    func usage(now: Date = .now) -> AnalysisUsage {
        let today: Int = defaults.double(forKey: Self.dayKey) == dayStart(now) ? defaults.integer(forKey: Self.dayCountKey) : 0
        let month: Int = defaults.double(forKey: Self.monthKey) == monthStart(now) ? defaults.integer(forKey: Self.monthCountKey) : 0
        return AnalysisUsage(today: today, thisMonth: month, trialTotal: defaults.integer(forKey: Self.trialCountKey))
    }

    /// Nach einer gelungenen Auswertung aufrufen. Ein neuer Tag und ein neuer Monat beginnen bei null.
    func record(inTrial: Bool, now: Date = .now) {
        let used: AnalysisUsage = usage(now: now)
        defaults.set(dayStart(now), forKey: Self.dayKey)
        defaults.set(used.today + 1, forKey: Self.dayCountKey)
        defaults.set(monthStart(now), forKey: Self.monthKey)
        defaults.set(used.thisMonth + 1, forKey: Self.monthCountKey)
        if inTrial { defaults.set(used.trialTotal + 1, forKey: Self.trialCountKey) }
    }
}

/// Ob das laufende Abo gerade in der Testwoche ist (Einführungsangebot von Apple). Liest nur StoreKit auf diesem iPhone
/// und merkt sich das Ergebnis; ohne Antwort gilt „keine Testwoche“ (die höhere Grenze, nie strenger als nötig).
/// Wie `TrialStatus` in GainPlate; der Kern meldet die Testzeit nicht selbst.
enum WiederwertTrial {
    static let key = "wiederwert.cap.inTrial"

    static var isInTrial: Bool { UserDefaults.standard.bool(forKey: key) }

    @MainActor
    static func refresh() async {
        var trial = false
        for await result in StoreKit.Transaction.currentEntitlements {
            guard case .verified(let transaction) = result else { continue }
            guard transaction.productID.hasPrefix("wiederwert.premium") else { continue }
            if isIntroductory(transaction) { trial = true }
        }
        UserDefaults.standard.set(trial, forKey: key)
    }

    private static func isIntroductory(_ transaction: StoreKit.Transaction) -> Bool {
        if #available(iOS 17.2, *) {
            return transaction.offer?.type == .introductory
        }
        return transaction.offerType == .introductory
    }
}
