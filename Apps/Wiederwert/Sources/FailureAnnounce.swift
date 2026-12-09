import Foundation
import PhotoCore

/// WW-0170 (Messlatte A19, Nr. 40; Bewertung 23:38 Nr. 1): Was VoiceOver hört, wenn der Kern die Fehler- oder die
/// Ablehnungsseite zeigt. Die Kern-Seiten sagen selbst nichts an; die App spricht einmal, mit dem sichtbaren Titel.
enum FailureAnnounce {
    /// `nil`: nichts sagen (z. B. fehlende Zustimmung, dort erscheint keine Fehlerseite).
    static func text(reason: PhotoCore.ScanFailure.Reason, coreText: (String) -> String = CoreText.current) -> String? {
        switch reason {
        case .analysis(let error):
            // Sichtbar ist der Kern-Titel („Das hat nicht geklappt“); der Satz der App sagt, was jetzt zu tun ist.
            guard let notice = QuietNotice.failure(error) else { return nil }
            return Announce.sentences([coreText("failure.title"), notice.body])
        case .rejected(let rejection):
            // Sichtbar: Titel der Ablehnung (sonst „Dieses Foto passt nicht“) und der Tipp fürs nächste Foto.
            return Announce.sentences([rejection.title ?? coreText("rejection.title"), rejection.tip])
        }
    }
}
