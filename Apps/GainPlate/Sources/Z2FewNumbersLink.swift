import Foundation

/// GP-0174: Die zahlenarme Ansicht (Funktion E-31, `FewNumbersView`, Schutz-Baustein) hatte in der neuen Oberfläche
/// keinen Weg: Sie stand weder als Profil-Zeile noch in `NewProfileRows.hiddenOldPages` (also nicht bewusst
/// ausgeblendet). Stufe 2 zeigt sie im Profil unter „Einstellungen“ als eigene Zeile. Im Schutzfall zeigt die Seite
/// selbst, dass die Ansicht fest an ist (`FewNumbersView`); hier wird nichts umgeschaltet.
enum Z2FewNumbersLink {
    /// Nur neue Oberfläche und Stufe 2; Stufe 2 nur über `SurfaceStyle.isStage2(defaults:)`, nie den Schlüssel roh.
    static func isOn(defaults: UserDefaults = .standard) -> Bool {
        NewSurface.isOn(defaults: defaults) && SurfaceStyle.isStage2(defaults: defaults)
    }

    /// Die Seite, die die Zeile öffnet.
    static let page: SettingsPage = .fewNumbers
}
