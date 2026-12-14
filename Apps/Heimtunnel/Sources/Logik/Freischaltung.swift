import Foundation

/// Funktionen der App und ob sie zu Gratis oder Plus gehören (SOLL „Bezahlung“).
enum Funktion: CaseIterable {
    case verbindenVonHand, wlanPruefung, autoSchutz, mehrereZuhause, tagebuch
}

/// Gratis: 1 Zuhause, Verbinden von Hand, WLAN-Prüfung. Plus (Einmalkauf): Auto-Schutz, mehrere Zuhause, Tagebuch.
struct Freischaltung: Equatable {
    static let gratisZuhause = 1

    let plus: Bool

    func erlaubt(_ f: Funktion) -> Bool {
        switch f {
        case .verbindenVonHand, .wlanPruefung: return true
        case .autoSchutz, .mehrereZuhause, .tagebuch: return plus
        }
    }

    /// Darf ein weiteres Zuhause angelegt werden?
    func darfZuhauseAnlegen(vorhanden: Int) -> Bool {
        plus || vorhanden < Self.gratisZuhause
    }

    /// Welche Zuhause nutzbar sind: gratis nur das zuerst angelegte (nach einem Rückkauf bleiben die übrigen gespeichert).
    func nutzbar(_ zuhause: [HomeTunnel]) -> [HomeTunnel] {
        if plus { return zuhause }
        return Array(zuhause.sorted { $0.angelegt < $1.angelegt }.prefix(Self.gratisZuhause))
    }
}
