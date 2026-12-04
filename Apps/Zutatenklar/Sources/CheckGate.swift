import Foundation
import PhotoCore

// Bezahlmodell (Regel des Inhabers vom 30.11.2026 für alle Apps, für Zutatenklar bestätigt am 3.12.2026):
// - Gratis bleibt nur, was nichts kostet: Lexikon, Regal, Einkaufsliste, Herstellerfrage, Export, Text berichtigen
//   (Abgleich auf dem Gerät). Foto-Prüfungen nur im 7-Tage-Test und mit Abo; keine Gratis-Fotos außerhalb des Tests
//   (`AppConfig(freeScans: 0)`, der Kern sperrt die Kamera dann selbst und zeigt die Bezahlseite).
// - Faire Tagesgrenze: höchstens 5 Foto-Prüfungen am Tag, nur auf diesem iPhone gezählt. Hinweis erst ab der 4.
//   Rechnung in SOLL.md M3; die Zahl wird nach der Kostenmessung noch einmal geprüft.

enum CheckStart: Equatable {
    case allowed
    /// Grenze für heute erreicht: neutraler Satz mit den freien Wegen, kein Kaufhinweis.
    case dailyCapReached
}

enum CheckGate {
    static let dailyCap = 5
    static let capHintFrom = 4

    static func start(usedToday: Int) -> CheckStart {
        usedToday >= dailyCap ? .dailyCapReached : .allowed
    }

    static func showsCapHint(usedToday: Int) -> Bool {
        usedToday >= capHintFrom && usedToday < dailyCap
    }

    /// `-shotDailyCap YES`: Satz zur Tagesgrenze für ein Bildschirmfoto zeigen.
    static var shotDailyCap: Bool { UserDefaults.standard.bool(forKey: "shotDailyCap") }
}

/// Zählt Foto-Prüfungen je Kalendertag, nur auf diesem iPhone. Kein Server, keine Kennung.
struct CheckQuota {
    static let dayKey = "zutatenklar.quota.day"
    static let countKey = "zutatenklar.quota.count"
    static let standard = CheckQuota(defaults: .standard)

    let defaults: UserDefaults
    var calendar: Calendar = .current

    func usedToday(now: Date = .now) -> Int {
        let today = calendar.startOfDay(for: now).timeIntervalSince1970
        guard defaults.double(forKey: Self.dayKey) == today else { return 0 }
        return defaults.integer(forKey: Self.countKey)
    }

    /// Nach einer gelungenen Foto-Prüfung aufrufen (nicht im Beispiel). Ein neuer Tag beginnt bei null.
    func record(now: Date = .now) {
        let today = calendar.startOfDay(for: now).timeIntervalSince1970
        let used = usedToday(now: now)
        defaults.set(today, forKey: Self.dayKey)
        defaults.set(used + 1, forKey: Self.countKey)
    }
}
