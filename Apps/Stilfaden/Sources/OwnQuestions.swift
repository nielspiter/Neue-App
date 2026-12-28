import Foundation

/// Antwort auf „Ist das dein …?“.
enum OwnAnswer: Equatable { case existing(UUID), new }

/// Ablauf der Nachfrage „Ist das dein …?“. In das Fenster führen zwei Wege: die Zeile eines Teils und der Speichern-Knopf.
/// Gespeichert (und damit als getragen gezählt) wird nur auf ausdrückliches Speichern, nie durch eine Antwort allein.
struct OwnQuestions: Equatable {
    /// Antworten je Stelle im Ergebnis.
    private(set) var answers: [Int: OwnAnswer] = [:]
    /// Stelle, nach der das Fenster gerade fragt.
    private(set) var asking: Int?
    /// Kam das Fenster vom Speichern-Knopf? Nur dann geht es nach der Antwort mit dem Speichern weiter.
    private var wantsSave = false

    /// Zeile mit offener Frage angetippt: nur fragen.
    mutating func openFromRow(_ index: Int) {
        asking = index
        wantsSave = false
    }

    /// „Speichern“ getippt. Gibt zurück, ob jetzt gespeichert werden darf; ist noch etwas offen, wird zuerst gefragt.
    mutating func pressSave(firstOpen: Int?) -> Bool {
        guard let firstOpen else { return true }
        asking = firstOpen
        wantsSave = true
        return false
    }

    /// Antwort auf den Knöpfen unter der Zeile: nie der Auftrag zu speichern.
    mutating func answerInRow(_ index: Int, _ choice: OwnAnswer) {
        answers[index] = choice
        asking = nil
        wantsSave = false
    }

    /// Antwort im Fenster. Gibt zurück, ob es mit dem Speichern weitergeht.
    mutating func answerInWindow(_ index: Int, _ choice: OwnAnswer) -> Bool {
        answers[index] = choice
        asking = nil
        defer { wantsSave = false }
        return wantsSave
    }

    /// Das Fenster ist zu. iOS meldet das auch bei einer Antwort, teils vor ihr: Der Speicher-Wunsch bleibt darum noch stehen.
    /// Jeder neue Weg ins Fenster setzt ihn selbst.
    mutating func windowClosed() { asking = nil }

    mutating func cancel() {
        asking = nil
        wantsSave = false
    }

    mutating func reset() { self = OwnQuestions() }
}
