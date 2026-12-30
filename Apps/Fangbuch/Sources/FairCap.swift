import Foundation
import StoreKit
import PhotoCore

// Faire Obergrenze für KI-Bestimmungen von Fängen (nach dem Vorbild von Wiederwert, `FairCap`).
// - Ohne Abo bleibt alles wie bisher: 3 Gratis-Fänge, gezählt vom Kern (`AccessGate`). Diese Grenze greift nur mit Abo
//   oder Testwoche (`purchases.hasAccess`).
// - Gezählt wird jede gelungene KI-Bestimmung (neues Foto, auch eine Neubewertung oder Rückfrage des Kerns), nur auf
//   diesem iPhone (UserDefaults), nach Kalendertag und Kalendermonat. Fehlschläge, Fotos ohne Fisch und
//   Beispiel-Ergebnisse zählen nie. Der Vermittler kennt keine Nutzer und speichert nichts.
// - „Ohne Foto eintragen“ (`ManualEntryView`) und die Regel-Tabelle (Urteil, Schonzeit) laufen auf dem iPhone ohne KI
//   und zählen nie: Sie bleiben ohne Grenze, auch offline.
// - Hinweis erst kurz vor der Grenze, ruhig, ohne Kaufhinweis. Ist die Grenze erreicht, öffnet sich keine Kamera, sondern
//   ein Satz mit Ergebnis und nächstem Schritt (Fang ohne Foto eintragen); Fangbuch, Rekorde und Fangliste bleiben nutzbar.

/// Die Grenzwerte an einer Stelle.
/// Vorläufig wie bei Wiederwert, bis der Inhaber entscheidet. Nur hier ändern; Texte und Bezahlseite lesen die Zahlen von hier.
enum FairCap {
    /// Abo: höchstens so viele Bestimmungen je Kalendertag (vorläufig).
    static let subscriptionDaily = 25
    /// Abo: höchstens so viele Bestimmungen je Kalendermonat (vorläufig).
    static let subscriptionMonthly = 150
    /// Testwoche: höchstens so viele Bestimmungen je Kalendertag (vorläufig).
    static let trialDaily = 10
    /// Testwoche: höchstens so viele Bestimmungen in der ganzen Testzeit (vorläufig).
    static let trialTotal = 30
    /// Abo: Hinweis „Heute noch …“ erst ab so vielen Bestimmungen am Tag (vorläufig).
    static let subscriptionHintFrom = 20
    /// Testwoche: Hinweis erst ab so vielen Bestimmungen am Tag (vorläufig).
    static let trialHintFrom = 8

    static func dailyCap(inTrial: Bool) -> Int { inTrial ? trialDaily : subscriptionDaily }

    /// Darf eine neue Bestimmung starten? Ohne Abo entscheidet allein der Kern (Gratis-Fänge, Bezahlseite).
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

    /// So viele Bestimmungen gehen heute noch (die engere der beiden Grenzen).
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
            return T("cap.reached.day", dailyCap(inTrial: FangbuchTrial.isInTrial))
        case .monthCapReached: return T("cap.reached.month", subscriptionMonthly)
        case .trialCapReached: return T("cap.reached.trial", trialTotal)
        }
    }

    // MARK: Mit dem Zähler dieses iPhones

    /// Prüfung vor dem Öffnen der Kamera.
    @MainActor
    static func start(_ core: CoreServices, quota: AnalysisQuota = .standard, now: Date = .now) -> AnalysisStart {
        start(hasAccess: core.purchases.hasAccess, inTrial: FangbuchTrial.isInTrial, usage: quota.usage(now: now))
    }

    /// Nach einer Antwort der KI: zählt sie (nur ein brauchbares, echtes Ergebnis: ein Fisch mit Namen) und gibt zurück,
    /// ob sie als Gratis-Fang zählt. Gezählt wird auch ohne Abo, damit der Stand beim Abschluss eines Abos stimmt.
    static func noteResult(_ analysis: CatchAnalysis, isDemo: Bool, inTrial: Bool,
                           quota: AnalysisQuota = .standard, now: Date = .now) -> Bool {
        let counts: Bool = analysis.isUsable && !isDemo
        if counts { quota.record(inTrial: inTrial, now: now) }
        return counts
    }

    // MARK: Nur für Bildschirmfotos

    /// `-shotCapReached YES`: den Satz zur erreichten Tagesgrenze zeigen.
    static var shotReached: Bool { UserDefaults.standard.bool(forKey: "shotCapReached") }
    /// `-shotCapHint YES`: den Hinweis „Heute noch 5 Bestimmungen“ unter dem Fang-Knopf zeigen.
    static var shotHint: Bool { UserDefaults.standard.bool(forKey: "shotCapHint") }
}

/// Ergebnis der Prüfung vor einer Bestimmung.
enum AnalysisStart: Equatable {
    case allowed
    /// Grenze des Tages erreicht: morgen geht es weiter.
    case dayCapReached
    /// Grenze des Monats im Abo erreicht: am 1. des nächsten Monats geht es weiter.
    case monthCapReached
    /// Grenze der Testzeit erreicht: mit dem Abo geht es weiter.
    case trialCapReached
}

/// Wie viele Bestimmungen schon gemacht sind.
struct AnalysisUsage: Equatable {
    var today: Int = 0
    var thisMonth: Int = 0
    /// Alle Bestimmungen, die während der Testzeit gemacht wurden.
    var trialTotal: Int = 0
}

/// Zählt gelungene Bestimmungen je Kalendertag und Kalendermonat, nur auf diesem iPhone. Kein Server, keine Kennung.
struct AnalysisQuota {
    static let dayKey = "fangbuch.cap.day"
    static let dayCountKey = "fangbuch.cap.dayCount"
    static let monthKey = "fangbuch.cap.month"
    static let monthCountKey = "fangbuch.cap.monthCount"
    static let trialCountKey = "fangbuch.cap.trialCount"
    static let standard = AnalysisQuota(defaults: .standard)

    let defaults: UserDefaults
    /// Der Monat beginnt am 1. im gregorianischen Kalender, wie es der Satz zur Grenze sagt.
    var calendar: Calendar = FangLanguage.calendar()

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

    /// Nach einer gelungenen Bestimmung aufrufen. Ein neuer Tag und ein neuer Monat beginnen bei null.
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
/// Wie `WiederwertTrial`; der Kern meldet die Testzeit nicht selbst.
enum FangbuchTrial {
    static let key = "fangbuch.cap.inTrial"

    static var isInTrial: Bool { UserDefaults.standard.bool(forKey: key) }

    @MainActor
    static func refresh() async {
        var trial = false
        for await result in StoreKit.Transaction.currentEntitlements {
            guard case .verified(let transaction) = result else { continue }
            guard transaction.productID.hasPrefix("fangbuch.premium") else { continue }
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
