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

    /// WW-0237: Warum die Folge endete – als ein Satz in der Liste und angesagt (sonst kam die Liste ohne Erklärung zurück).
    enum End: Equatable {
        /// Alle Sachen der Folge ausgewertet.
        case finished(total: Int)
        /// Die letzte Sache wurde nicht ausgewertet (kein Netz, Abbruch, Bezahlseite …); `remaining` bleiben in der Liste.
        case stopped(remaining: Int)
        /// Grenze für heute erreicht; `remaining` bleiben in der Liste.
        case capReached(remaining: Int)
        /// WW-0254: Die freien Auswertungen sind aufgebraucht (Bezahlseite geschlossen); `remaining` bleiben in der Liste.
        case freeUsed(remaining: Int)

        var text: String {
            switch self {
            case .finished(let total): return T("photoStack.seq.finished", total)
            case .stopped(let remaining): return T("photoStack.seq.stopped", remaining)
            case .capReached(let remaining): return T("photoStack.seq.cap", remaining)
            case .freeUsed(let remaining): return T("photoStack.seq.free", remaining)
            }
        }
    }

    /// Ende nach dem Schließen des Ablaufs (vorher lief eine Folge, jetzt nicht mehr).
    static func end(before: PhotoSequence?, after: PhotoSequence?, finished: Bool, remaining: Int) -> End? {
        guard let before, after == nil else { return nil }
        if finished, before.done + 1 >= before.total || remaining == 0 { return .finished(total: before.done + 1) }
        return .stopped(remaining: remaining)
    }

    /// Satz im Startdialog: wie viele heute noch gehen, wenn das weniger sind als die Liste (`nil` = nichts sagen).
    static func leftNote(left: Int?, count: Int) -> String? {
        guard let left, left > 0, left < count else { return nil }  // WW-0254: nie „Noch möglich: 0“
        return T("photoStack.all.left", left)
    }
}
