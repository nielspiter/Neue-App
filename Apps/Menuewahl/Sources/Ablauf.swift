import Foundation

/// Ob eine Auswertung möglich ist. Das Beispiel gibt es nur für Bildschirmfotos (`-shotScan YES`), nie als Ergebnis eines eigenen Fotos.
enum ScanService {
    static func usesSample(_ defaults: UserDefaults = .standard) -> Bool { defaults.bool(forKey: "shotScan") }
    static func canScan(configured: Bool, _ defaults: UserDefaults = .standard) -> Bool { configured || usesSample(defaults) }
}

/// Zustimmung zur Auswertung: Seit Fassung 2 nennt sie Allergien und die übrigen Angaben ausdrücklich, seit Fassung 3 auch Seiten aus einem PDF. Wer früher zugestimmt hat, wird einmal neu gefragt.
enum Einwilligung {
    static let fassung = 3
    static let schluessel = "menuewahl.consentVersion"

    /// `true` genau einmal je Fassung.
    static func mussNeuFragen(_ defaults: UserDefaults = .standard) -> Bool {
        guard defaults.integer(forKey: schluessel) < fassung else { return false }
        defaults.set(fassung, forKey: schluessel)
        return true
    }
}

/// Was als Gratis-Auswertung zählt: nur ein Ergebnis, aus dem man wählen kann, und dieselbe Karte nicht zweimal.
struct Zaehler: Equatable {
    /// Das nächste Ergebnis ist die Wiederholung einer schon gezählten Karte.
    private(set) var wiederholung = false
    private var schonWiederholt = false

    /// „Stimmt nicht? Karte neu fotografieren“: einmal je Karte ohne weitere Kosten.
    mutating func neuesFoto(gezaehlt: Bool) {
        guard gezaehlt, !schonWiederholt else { return }
        wiederholung = true
    }

    /// Nach einem Ergebnis aufrufen. Zählt erst nach der Prüfung am Gerät: Passt gar nichts, kostet es nichts.
    mutating func zaehlt(_ analysis: MenuAnalysis, profile: DinerProfile) -> Bool {
        guard analysis.cleaned.respecting(profile).isUsable else { return false }
        guard wiederholung else { return true }
        wiederholung = false
        schonWiederholt = true
        return false
    }
}
