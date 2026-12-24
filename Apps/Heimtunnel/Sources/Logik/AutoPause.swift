import Foundation

/// Pause des Auto-Schutzes mit Zeitwahl (Katalog B10, Nachbesserung mit 53 Videos). Rein, testbar.
/// Ehrlich: iOS weckt die App nach Ablauf nicht von selbst. Eine Mitteilung erinnert; beim nächsten Öffnen der App
/// (oder Tipp auf die Mitteilung) schaltet die App den Auto-Schutz wieder ein.
enum AutoPause {
    /// Wahl im Startbildschirm: 15 Minuten, 1 Stunde, 24 Stunden.
    static let wahl: [TimeInterval] = [15 * 60, 60 * 60, 24 * 60 * 60]
    static let mitteilungsID = "auto-pause-ende"
    static let speicherSchluessel = "autoPauseBis"
    /// Diese Pause gibt es nur, damit die Anmeldeseite eines WLANs erreichbar ist.
    static let anmeldeSchluessel = "autoPauseAnmeldung"

    static func ende(ab jetzt: Date, dauer: TimeInterval) -> Date {
        jetzt.addingTimeInterval(max(60, dauer))
    }

    /// Ist die Pause vorbei? Ohne Ende (Pause „bis ich wieder tippe“) nie.
    static func istVorbei(bis: Date?, jetzt: Date) -> Bool {
        guard let bis else { return false }
        return jetzt >= bis
    }

    /// Nach einem Neustart: Regeln vorhanden, aber ausgeschaltet → pausiert.
    static func istPausiert(regelnVorhanden: Bool, eingeschaltet: Bool) -> Bool {
        regelnVorhanden && !eingeschaltet
    }
}
