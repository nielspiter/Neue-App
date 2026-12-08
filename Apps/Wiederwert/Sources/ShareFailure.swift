import Foundation
import Photos
import UIKit

/// Paket WW-0059: ehrliche, ruhige Hinweise, wenn beim Teilen etwas nicht klappt (nur hinter `NewSurface.isOn`).
/// Drei Fälle: Teilen-Menü abgebrochen, App der Plattform fehlt (dann öffnet die Webseite), Fotozugriff fürs Sichern verweigert.
/// Rein rechnend, damit ein Test es ohne Oberfläche prüft. Die alte Oberfläche zeigt nichts davon.
enum ShareFailure: Equatable {
    /// Das Teilen-Menü wurde geschlossen, ohne dass etwas übergeben wurde.
    case cancelled
    /// Die App der Plattform ist nicht installiert; die Webseite wurde geöffnet.
    case appMissing
    /// „Fotos hinzufügen“ ist für Wiederwert ausgeschaltet; das Foto wurde nicht gesichert.
    case photoDenied
    /// WW-0165: Weder App noch Webseite der Plattform ließen sich öffnen.
    case openFailed

    /// Der Hinweis zum Fall. `nil`, wenn die neue Oberfläche aus ist (alte Fassung bleibt wie sie war).
    func notice(platformName: String, surfaceOn: Bool = NewSurface.isOn) -> QuietNotice? {
        guard surfaceOn else { return nil }
        switch self {
        case .cancelled:
            return QuietNotice(title: T("share.cancelled.title"), body: T("share.cancelled.body"),
                               actionTitle: T("quiet.ok"), action: .dismiss)
        case .appMissing:
            return QuietNotice(title: T("share.appMissing.title", platformName), body: T("share.appMissing.body", platformName),
                               actionTitle: T("quiet.ok"), action: .dismiss, speaksOnReturn: true)
        case .photoDenied:
            return QuietNotice(title: T("share.photoDenied.title"), body: T("share.photoDenied.body", platformName),
                               actionTitle: T("share.photoDenied.action"), action: .openSettings)
        case .openFailed:
            return QuietNotice(title: T("share.openFailed.title", platformName), body: T("share.openFailed.body", platformName),
                               actionTitle: T("quiet.ok"), action: .dismiss)
        }
    }

    /// Zustand nach dem Schließen des Teilen-Menüs.
    struct Outcome: Equatable {
        /// Gilt das Teil nun als übergeben? Nach Abbruch bleibt es beim Stand von vorher.
        let handedOver: Bool
        let failure: ShareFailure?
    }

    /// `completed`: Das Teilen-Menü meldet, dass eine Aktion durchgeführt wurde. Abgebrochen heißt: nichts gilt als übergeben.
    /// `wasHandedOver`: Stand vor diesem Teilen. Mit ausgeschalteter neuer Oberfläche bleibt alles wie bisher.
    static func afterShare(completed: Bool, surfaceOn: Bool = NewSurface.isOn, wasHandedOver: Bool) -> Outcome {
        guard surfaceOn, !completed else { return Outcome(handedOver: true, failure: nil) }
        return Outcome(handedOver: wasHandedOver, failure: .cancelled)
    }

    /// Zeitpunkt „Inserat fertig“ nach dem Teilen: Nach Abbruch gilt der Stand von vorher, sonst der jetzige.
    static func readyAt(previous: Date?, current: Date?, completed: Bool, surfaceOn: Bool = NewSurface.isOn) -> Date? {
        surfaceOn && !completed ? previous : current
    }

    /// Fotosichern schlug fehl: War der Zugriff verweigert, sagt der Hinweis das mit dem Weg in die Einstellungen.
    /// `nil` bei anderen Gründen (dann bleibt der bisherige Hinweis) und mit ausgeschalteter neuer Oberfläche.
    static func afterSaveFailed(status: PHAuthorizationStatus, surfaceOn: Bool = NewSurface.isOn) -> ShareFailure? {
        surfaceOn && PhotoAccess.isBlocked(status) ? .photoDenied : nil
    }

    /// Wie `afterSaveFailed(status:)`, mit dem jetzigen Stand der Freigabe „Fotos hinzufügen“.
    static func afterSaveFailed() -> ShareFailure? {
        afterSaveFailed(status: PhotoAccess.current)
    }

    /// Weg in die iPhone-Einstellungen von Wiederwert (dort steht „Fotos“).
    @MainActor
    static func openSettings() {
        guard let url = URL(string: UIApplication.openSettingsURLString) else { return }
        // Feste Adresse der iPhone-Einstellungen (openSettingsURLString), keine Daten.
        UIApplication.shared.open(url)
    }
}

enum PhotoAccess {
    /// Nur „Fotos hinzufügen“ (nie Lesezugriff), wie `Handover.saveToPhotos`.
    static var current: PHAuthorizationStatus { PHPhotoLibrary.authorizationStatus(for: .addOnly) }

    /// Verweigert oder gesperrt (etwa durch Bildschirmzeit): nur dann hilft der Weg in die Einstellungen.
    static func isBlocked(_ status: PHAuthorizationStatus) -> Bool {
        status == .denied || status == .restricted
    }
}
