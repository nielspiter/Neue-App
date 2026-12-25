import PhotosUI
import SwiftUI

/// Was eine eigene Kamera-Seite der App (`\.capturePage`) vom Kern bekommt. Kamera, Auslöser, Mediathek und die Prüfung
/// der Fotos bleiben im Kern; die App ordnet nur an.
public struct CapturePageContext {
    /// Laufendes Kamerabild (mit Wasserwaage, falls gewählt), füllt den Platz, den die App ihm gibt.
    public let preview: AnyView
    public let title: String
    /// `false`, solange die Kamera startet oder gerade ein Foto entsteht.
    public let isReady: Bool
    /// Das gewählte Foto aus der Mediathek ließ sich nicht laden.
    public let loadFailed: Bool
    /// Noch freie Auswertungen; `nil` = nichts anzeigen.
    public let freeScansLeft: Int?
    /// Datenschutz-Satz, gehört sichtbar auf die Seite.
    public let privacyText: String
    /// Auswahl für den `PhotosPicker` der App.
    public let libraryItem: Binding<PhotosPickerItem?>
    /// Freiwillige Zusatzfotos dazu nehmen; `nil` = keine vorgesehen oder sie kommen ohnehin.
    public let wantsMoreShots: Binding<Bool>?
    public let shoot: () -> Void
    public let switchCamera: () -> Void
    public let close: () -> Void
}

/// Baut die eigene Kamera-Seite einer App.
public typealias CapturePageBuilder = (CapturePageContext) -> AnyView

private struct CapturePageKey: EnvironmentKey {
    nonisolated(unsafe) static let defaultValue: CapturePageBuilder? = nil
}

public extension EnvironmentValues {
    /// Eigene Anordnung der Kamera-Seite für das Hauptfoto. `nil` (Standard) = Seite des Kerns.
    var capturePage: CapturePageBuilder? {
        get { self[CapturePageKey.self] }
        set { self[CapturePageKey.self] = newValue }
    }
}
