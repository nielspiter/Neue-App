import Foundation
import PhotoCore

/// WW-0170 (Messlatte A19, Nr. 40; Bewertung 23:38 Nr. 1): Was VoiceOver hört, wenn der Kern die Fehler- oder die
/// Ablehnungsseite zeigt. Die Kern-Seiten sagen selbst nichts an; die App spricht einmal, mit dem sichtbaren Titel.
enum FailureAnnounce {
    /// `nil`: nichts sagen (z. B. fehlende Zustimmung, dort erscheint keine Fehlerseite).
    static func text(reason: PhotoCore.ScanFailure.Reason, coreText: (String) -> String = CoreText.current) -> String? {
        switch reason {
        case .analysis(let error):
            // WW-0173 (Bewertung 01:11 Nr. 4): genau die sichtbaren Zeilen der Fehlerseite des Kerns – Titel, Grund,
            // „zählt nicht“. Die Knöpfe darunter („Noch einmal versuchen“, „Neues Foto“) liest VoiceOver selbst.
            guard error != .consentMissing else { return nil }
            return Announce.sentences([coreText("failure.title"), error.errorDescription, coreText("failure.notCounted")])
        case .rejected(let rejection):
            // Sichtbar: Titel der Ablehnung (sonst „Dieses Foto passt nicht“) und der Tipp fürs nächste Foto.
            return Announce.sentences([rejection.title ?? coreText("rejection.title"), rejection.tip])
        }
    }
}
