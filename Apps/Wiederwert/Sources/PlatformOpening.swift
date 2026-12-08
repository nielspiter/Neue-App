import Foundation
import UIKit

/// Ergebnis von „Plattform öffnen“.
enum PlatformOpening: Equatable {
    /// Die App der Plattform hat die Seite übernommen.
    case app
    /// Die App fehlt: die Webseite der Plattform wurde geöffnet.
    case web
    /// Weder App noch Webseite ließen sich öffnen.
    case failed

    /// Zuerst nur die App (universeller Link), sonst dieselbe feste Adresse als Webseite. `opener(url, nurApp)`.
    static func open(_ platform: ListingPlatform, opener: (URL, Bool) async -> Bool) async -> PlatformOpening {
        if await opener(platform.sellURL, true) { return .app }
        if await opener(platform.sellURL, false) { return .web }
        return .failed
    }

    /// Mit der neuen Oberfläche zeigt ein fehlender App-Fall den ruhigen Hinweis; WW-0165: ging gar nichts auf, auch.
    func failure(surfaceOn: Bool = NewSurface.isOn) -> ShareFailure? {
        guard surfaceOn else { return nil }
        switch self {
        case .app: return nil
        case .web: return .appMissing
        case .failed: return .openFailed
        }
    }

    /// Auf dem Gerät öffnen.
    @MainActor
    static func openOnDevice(_ platform: ListingPlatform) async -> PlatformOpening {
        await open(platform) { url, appOnly in
            // Nur die feste Adresse der Plattform (sellURL), nie Daten des Verkäufers.
            await UIApplication.shared.open(url, options: appOnly ? [.universalLinksOnly: true] : [:])
        }
    }
}
