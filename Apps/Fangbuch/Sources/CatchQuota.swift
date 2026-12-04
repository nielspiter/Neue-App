import Foundation

/// Faire Obergrenze für Foto-Auswertungen im Abo (Lehre 3: auch ein Vielnutzer im Jahresabo bringt kein Minus).
/// Gezählt wird nur auf diesem iPhone, je Kalendertag und Kalendermonat. Eintragen von Hand bleibt immer frei.
/// Ohne Abo greifen die 3 Gratis-Fänge des Kerns; diese Grenze gilt nur mit Zugang (Abo oder Testwoche).
struct CatchQuota {
    static let dailyCap = 20
    static let monthlyCap = 150
    static let dayKey = "fangbuch.quota.day"
    static let dayCountKey = "fangbuch.quota.dayCount"
    static let monthKey = "fangbuch.quota.month"
    static let monthCountKey = "fangbuch.quota.monthCount"
    static let standard = CatchQuota(defaults: .standard)

    enum Start: Equatable { case allowed, dailyCapReached, monthlyCapReached }

    let defaults: UserDefaults
    var calendar: Calendar = .current

    private func dayStamp(_ now: Date) -> Double { calendar.startOfDay(for: now).timeIntervalSince1970 }
    private func monthStamp(_ now: Date) -> Int {
        calendar.component(.year, from: now) * 100 + calendar.component(.month, from: now)
    }

    func usedToday(now: Date = .now) -> Int {
        defaults.double(forKey: Self.dayKey) == dayStamp(now) ? defaults.integer(forKey: Self.dayCountKey) : 0
    }

    func usedThisMonth(now: Date = .now) -> Int {
        defaults.integer(forKey: Self.monthKey) == monthStamp(now) ? defaults.integer(forKey: Self.monthCountKey) : 0
    }

    func start(hasAccess: Bool, now: Date = .now) -> Start {
        guard hasAccess else { return .allowed }   // ohne Abo entscheidet der Kern (Gratis-Fänge, Bezahlseite)
        if usedThisMonth(now: now) >= Self.monthlyCap { return .monthlyCapReached }
        if usedToday(now: now) >= Self.dailyCap { return .dailyCapReached }
        return .allowed
    }

    /// Nach einer gelungenen Auswertung aufrufen.
    func record(now: Date = .now) {
        let today = usedToday(now: now), month = usedThisMonth(now: now)
        defaults.set(dayStamp(now), forKey: Self.dayKey)
        defaults.set(today + 1, forKey: Self.dayCountKey)
        defaults.set(monthStamp(now), forKey: Self.monthKey)
        defaults.set(month + 1, forKey: Self.monthCountKey)
    }
}
