import Foundation

/// Reine Regeln für die Karte nach dem Teilen im Ergebnis (Lücken-Bericht 3.12.2026, Pflicht Nr. 8). Ohne Oberfläche,
/// damit sie testbar sind: Ein Text verspricht nichts, was der Tipp nicht tut.
enum AfterShare {
    /// Was nach dem Versuch folgt, das Foto in Fotos zu sichern.
    enum PhotoStep: Equatable {
        /// Foto gesichert: Die Plattform wird geöffnet.
        case openPlatform
        /// Foto nicht gesichert: Die Plattform bleibt zu, die Karte sagt, dass das Foto fehlt.
        case reportMissing
    }

    /// Liegt der Text für genau dieses Teil und diese Plattform noch in der Zwischenablage? `copiedFor` ist die Kennung
    /// vom letzten Teilen oder Kopieren (`Selling.clipboardOwner`). Nach einem Plattformwechsel passt sie nicht mehr,
    /// die Zwischenablage ist dann geleert (W-12): Der Hinweis darf nicht mehr vom „kopierten Text“ sprechen.
    static func textStillCopied(copiedFor: String?, current: String) -> Bool {
        guard let copiedFor else { return false }
        return copiedFor == current
    }

    /// „Foto sichern und … öffnen“: Geöffnet wird nur nach gelungenem Sichern.
    static func afterSave(saved: Bool) -> PhotoStep {
        saved ? .openPlatform : .reportMissing
    }

    /// Schlüssel des grauen Hinweises unter dem Knopf. Ohne kopierten Text nennt er nur noch das Foto.
    static func hintKey(textCopied: Bool) -> String {
        textCopied ? "result.open.hint" : "result.open.hint.photoOnly"
    }

    // MARK: Eigene Seite „Übergeben, noch nicht online“ (Paket WW-0007, Bauplan WW-6; nur hinter `NewSurface.isOn`)

    /// Die drei Knöpfe der Seite, in dieser Reihenfolge.
    enum PageAction: CaseIterable, Equatable {
        /// „Ja, ist online“: der einzige Knopf, der „online“ setzt, und nur auf Tipp des Nutzers.
        case isOnline
        /// „Nächstes offenes Teil“.
        case nextOpen
        /// „Weiter fotografieren“.
        case keepScanning

        /// Schlüssel des Knopftexts (alle drei Texte gibt es schon in beiden Sprachen).
        var titleKey: String {
            switch self {
            case .isOnline: return "online.yes"
            case .nextOpen: return "stack.nextOpen"
            case .keepScanning: return "stack.keepScanning"
            }
        }

        var systemImage: String {
            switch self {
            case .isOnline: return "checkmark.circle"
            case .nextOpen: return "arrow.right.circle"
            case .keepScanning: return "camera"
            }
        }

        /// Setzt dieser Knopf den Stand „online“? Nur „Ja, ist online“, und nur durch den Nutzer.
        var setsOnline: Bool { self == .isOnline }
    }

    /// Zeigt das Ergebnis die eigene Seite? Nur mit eingeschaltetem Schalter, nach der Übergabe, bei brauchbarer
    /// Auswertung und solange der Nutzer nicht „Zurück zum Inserat“ gewählt hat. Schalter aus: nie (alte Fassung).
    static func showsOwnPage(surfaceOn: Bool, handedOver: Bool, usable: Bool, backToListing: Bool) -> Bool {
        surfaceOn && handedOver && usable && !backToListing
    }

    /// „Ja, ist online“ ist nur sinnvoll, solange das Teil noch nicht online (oder weiter) ist.
    static func canMarkOnline(stage: SaleStage?) -> Bool {
        guard let stage else { return false }
        return stage < .listed
    }

    /// Schlüssel der Überschrift: ohne Bestätigung des Nutzers steht dort „noch nicht online“.
    static func titleKey(stage: SaleStage?) -> String {
        canMarkOnline(stage: stage) ? "afterShare.title" : "afterShare.title.online"
    }

    /// Schlüssel des Erklärtexts unter der Überschrift.
    static func bodyKey(stage: SaleStage?) -> String {
        canMarkOnline(stage: stage) ? "afterShare.body" : "afterShare.body.online"
    }

    // MARK: Paket WW-0048: Seite vervollständigen (nur hinter `NewSurface.isOn`)

    /// „Nächstes offenes Teil“ steht nur da, wenn es eins gibt; sonst entfällt der Knopf (kein Ausgrauen).
    static func showsNextOpen(hasNextOpen: Bool) -> Bool { hasNextOpen }

    /// Hinweis „bei der Plattform fehlt noch …“ (W-13): Schlüssel nur, wenn wirklich etwas fehlt.
    static func gapHintKey(gaps: [PlatformGap]) -> String? {
        gaps.isEmpty ? nil : "stackitem.atPlatform.body"
    }

    /// „Foto vom Mangel hochladen“: nur mit benanntem Mangel und einem weiteren Foto neben dem Hauptfoto.
    static func showsFlawPhotoHint(flawsText: String, hasExtraPhoto: Bool) -> Bool {
        !flawsText.isEmpty && hasExtraPhoto
    }
}
