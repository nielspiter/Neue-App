import Foundation
import PhotoCore

/// WW-0170 (Messlatte A19, Nr. 40; Bewertung 23:38 Nr. 1): Was VoiceOver hört, wenn der Kern die Fehler- oder die
/// Ablehnungsseite zeigt. Die Fehlerseite des Kerns sagt selbst nichts an; die App spricht einmal, wie sichtbar.
/// WW-0174: Die Ablehnungsseite (`PhotoProblemView`) sagt sich seit Kern-PR 532 selbst an; die App schweigt dort,
/// sonst hörte man Titel und Tipp doppelt (Bewertung 02:15, neuer Fehler 1).
/// Seit 24.12.2026 zeigt Etikami eine eigene Seite, die sich selbst ansagt (`ScanFailedPage`); diese Regel gilt für die Seite des Kerns.
enum FailureAnnounce {
    /// `nil`: nichts sagen (z. B. fehlende Zustimmung, dort erscheint keine Fehlerseite).
    static func text(reason: PhotoCore.ScanFailure.Reason, coreText: (String) -> String = CoreText.current) -> String? {
        switch reason {
        case .analysis(let error):
            // WW-0173 (Bewertung 01:11 Nr. 4): genau die sichtbaren Zeilen der Fehlerseite des Kerns – Titel, Grund,
            // „zählt nicht“. Die Knöpfe darunter („Noch einmal versuchen“, „Neues Foto“) liest VoiceOver selbst.
            guard error != .consentMissing else { return nil }
            return Announce.sentences([coreText("failure.title"), error.errorDescription, coreText("failure.notCounted")])
        case .rejected:
            // Sagt der Kern selbst an (Titel und Tipp, `PhotoProblemView`).
            return nil
        }
    }
}
