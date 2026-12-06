import Foundation

/// Buchungsregel (G-24): Eine Absicht wird genau einmal gebucht.
/// - Ein Foto-Entwurf (erste Aufnahme, „Erneut versuchen“, spätes Ergebnis und der Ersatzweg „Ohne Foto eintragen“)
///   hat EINEN Schlüssel (`ScanDraft.bookingKey`). Wer ihn zuerst bucht, gewinnt; jede weitere Buchung desselben
///   Entwurfs wird abgelehnt.
/// - Ein schneller Doppeltipp auf dasselbe „+“ (gleicher Name, gleiche Werte) innerhalb `repeatWindow` bucht einmal.
///   Bewusst wiederholtes Eintragen derselben Sache später bleibt möglich.
/// Nur im Arbeitsspeicher; nichts wird gespeichert oder gesendet.
final class BookingGuard {
    static let shared = BookingGuard()

    /// Doppeltipp-Fenster in Sekunden.
    static let repeatWindow: TimeInterval = 1.0

    private var claimedDrafts: Set<String> = []
    private var lastTap: (key: String, at: Date)?

    /// Entwurf buchen. `false`, wenn derselbe Entwurf schon gebucht ist.
    func claimDraft(_ key: String) -> Bool {
        guard !key.isEmpty else { return true }
        return claimedDrafts.insert(key).inserted
    }

    /// Ist dieser Entwurf schon gebucht? (z. B. spätes Foto-Ergebnis nach dem Eintrag von Hand)
    func isBooked(_ key: String) -> Bool { claimedDrafts.contains(key) }

    /// Einzelne Buchung aus einer Liste („+“, Favorit, Schnellwert). `false` bei Doppeltipp.
    func claimTap(_ key: String, now: Date = .now) -> Bool {
        if let last = lastTap, last.key == key, now.timeIntervalSince(last.at) < Self.repeatWindow { return false }
        lastTap = (key, now)
        return true
    }

    /// Fingerabdruck einer Buchung aus einer Liste: Name, Tag und gerundete Werte.
    static func tapKey(name: String, kcal: Double, protein: Double, date: Date, calendar: Calendar = .current) -> String {
        let day = calendar.startOfDay(for: date).timeIntervalSince1970
        return "\(name.lowercased())|\(Int(kcal.rounded()))|\(Int(protein.rounded()))|\(Int(day))"
    }

    /// Nur für Tests.
    func reset() {
        claimedDrafts = []
        lastTap = nil
    }
}

extension Meal {
    var bookingTapKey: String { BookingGuard.tapKey(name: name, kcal: kcal, protein: protein, date: date) }
}
