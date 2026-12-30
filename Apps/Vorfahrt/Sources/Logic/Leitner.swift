import Foundation
import PhotoCore

/// Lernkasten als „Strecke“: vier Abschnitte. Falsch → zurück an den Start („unsicher“), richtig → ein Abschnitt weiter.
/// Abstände bis zur nächsten Wiederholung: unsicher sofort (0 Tage), fast 1 → 3 Tage, sicher 7 Tage.
enum Stage: Int, Codable, CaseIterable, Comparable, Sendable {
    case new = 0, shaky = 1, almost = 2, solid = 3
    static func < (a: Stage, b: Stage) -> Bool { a.rawValue < b.rawValue }
    var titleKey: String { ["stage.new", "stage.shaky", "stage.almost", "stage.solid"][rawValue] }
}

struct CardState: Codable, Hashable, Sendable {
    var stage: Stage = .new
    /// Richtige Antworten in Folge innerhalb von „fast“ (zweimal richtig → sicher).
    var streak: Int = 0
    var due: Date = .distantPast
    var right: Int = 0
    var wrong: Int = 0
    var flagged = false
    /// Tag, an dem diese Frage zuletzt in die Trefferquote einging (je Tag nur die erste Antwort).
    var tallied: Date?
}

enum Leitner {
    /// Neuer Zustand nach einer Antwort.
    static func answer(_ s: CardState, correct: Bool, now: Date, calendar: Calendar = TextLanguage.calendar) -> CardState {
        var n = s
        let day = calendar.startOfDay(for: now)
        if correct {
            n.right += 1
            // Vor der Fälligkeit richtig (z. B. dreimal am selben Tag): zählt als Treffer, beweist aber kein Behalten.
            if s.stage >= .almost, !isDue(s, now: now) { return n }
            switch s.stage {
            case .new:
                // Beim ersten Mal gleich richtig: direkt nach „fast“ (nicht jede bekannte Frage soll lange kreisen).
                n.stage = .almost; n.streak = 0
                n.due = calendar.date(byAdding: .day, value: 1, to: day)!
            case .shaky:
                n.stage = .almost; n.streak = 0
                n.due = calendar.date(byAdding: .day, value: 1, to: day)!
            case .almost:
                if s.streak >= 1 {
                    n.stage = .solid; n.streak = 0
                    n.due = calendar.date(byAdding: .day, value: 7, to: day)!
                } else {
                    n.streak = 1
                    n.due = calendar.date(byAdding: .day, value: 3, to: day)!
                }
            case .solid:
                n.due = calendar.date(byAdding: .day, value: 7, to: day)!
            }
        } else {
            n.wrong += 1
            n.stage = .shaky; n.streak = 0
            n.due = day
        }
        return n
    }

    static func isDue(_ s: CardState, now: Date) -> Bool {
        s.stage != .new && s.due <= now
    }

    /// Anzahl je Abschnitt (für die Strecke).
    static func counts(_ states: [String: CardState], ids: [String]) -> [Stage: Int] {
        var c: [Stage: Int] = [.new: 0, .shaky: 0, .almost: 0, .solid: 0]
        for id in ids { c[states[id]?.stage ?? .new, default: 0] += 1 }
        return c
    }
}
