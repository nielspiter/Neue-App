import Foundation

/// WW-0226 (Ablauf-Prüfung 10.12., Punkt 10; Wiederwert-Strang 02:33): „Alle der Reihe nach auswerten“ ohne neuen Weg am
/// Kern vorbei. Jede Auswertung läuft wie bisher einzeln durch den Ablauf des Kerns (Zustimmung, Grenze, Kaufhinweis); nur
/// der Schritt zurück zur Liste startet in der Folge die nächste Sache. Vor dem Start nennt das Blatt die Zahl der
/// Auswertungen. Abbruch, Fehler, Tagesgrenze oder „Später weitermachen“ beenden die Folge; der Rest bleibt in der Liste.
struct PhotoSequence: Equatable {
    /// Schon ausgewertete Sachen dieser Folge.
    var done: Int
    /// Sachen in der Liste beim Start.
    var total: Int

    /// Nächste Sache (1-basiert) für „Sache 3 von 12“.
    var next: Int { min(done + 1, total) }

    /// Nach dem Schließen des Ablaufs: erledigt (Sache hat die Liste verlassen) → weiter, sonst Ende.
    static func after(_ sequence: PhotoSequence?, finished: Bool, remaining: Int) -> PhotoSequence? {
        guard var sequence, finished else { return nil }
        sequence.done += 1
        return sequence.done < sequence.total && remaining > 0 ? sequence : nil
    }

    /// Ohne VoiceOver geht es nach kurzer Pause von selbst weiter; mit VoiceOver erst auf Tipp (sonst verpasst man die Ansage).
    static func autoContinues(voiceOver: Bool) -> Bool { !voiceOver }

    static let pause: TimeInterval = 2.0
}
