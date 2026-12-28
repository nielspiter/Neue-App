import Foundation

/// Schalter für Funktionen, die nicht in jeder Version erscheinen.
///
/// Entscheidung 16.12.2026 (koordination/entscheidungen): Version 1.0 erscheint ohne KI-Foto-Prüfung. Die Video-Prüfung
/// auf dem iPhone bleibt. Die Foto-Prüfung kommt mit 1.1: dann `aiPhotoCheckRelease` auf `true` setzen und die Texte
/// zurückdrehen, die nur für 1.0 gelten (Store-Texte, Datenschutzseite, Kamera-Hinweis in `InfoPlist.strings`/`project.yml`,
/// `Resources/PrivacyInfo.xcprivacy`: 1.0 ohne erfasste Datenarten, ab 1.1 wieder „Fotos oder Videos“, „Sonstige
/// Nutzerinhalte“ und „Geräte-ID“ (die Anfrage an die KI trägt eine Geräte-Kennung), Zweck App-Funktion, nicht verknüpft, kein Tracking; Datenblatt in `APP.md`).
///
/// Ist der Schalter aus, ist jeder Weg zum Foto-Ablauf (Kamera, Selbstauslöser-Foto, Standbild an die KI) verborgen,
/// alle „Technik prüfen“-Knöpfe öffnen die Übungsauswahl im Video-Modus, und das Abo wird nicht mit KI-Checks beworben.
enum Features {
    /// Freigabe-Schalter der Foto-Prüfung mit KI. 1.0: aus.
    static let aiPhotoCheckRelease = false

    /// Startargument für Bildschirmfotos und Tests (`-featureAIPhoto YES`), damit die vorhandenen Fotos des
    /// Foto-Ablaufs (`-shotScan`, `-shotConsent`, `-shotView result` …) weiter entstehen.
    static let overrideKey = "featureAIPhoto"

    /// Gilt in der laufenden App: Freigabe-Schalter oder Startargument.
    static let aiPhotoCheck: Bool = isOn(releaseSwitch: aiPhotoCheckRelease, defaults: .standard)

    /// Reine Regel (für Tests): an, wenn der Schalter an ist oder das Startargument gesetzt ist.
    static func isOn(releaseSwitch: Bool, defaults: UserDefaults) -> Bool {
        releaseSwitch || defaults.bool(forKey: overrideKey)
    }
}
