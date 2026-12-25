import Foundation
import PhotoCore

/// GP-0225 (MESSLATTE A13 „Quelle und Stand der Daten sichtbar; KI-Schätzung und belegte Werte getrennt“; Neubewertung
/// 8.12. 14:00, Top 1): Das Foto-Ergebnis nennt bei „geschätzt“ auch die Quelle (der KI-Dienst laut Datenblatt `APP.md`)
/// und den Stand (Zeitpunkt der Auswertung). Nur Angaben, die schon feststehen; der Kern-Baustein `SourceNote` nimmt sie
/// als Parameter, am Kern ändert sich nichts.
enum Z2ResultSource {
    /// Name des KI-Dienstes aus der Info.plist der App (wie in der Zustimmung).
    static func source(service: String = AIService.fromInfoPlist().name) -> String? {
        let name = service.trimmingCharacters(in: .whitespaces)
        return name.isEmpty ? nil : name
    }
}
