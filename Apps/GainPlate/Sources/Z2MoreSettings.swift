import Foundation

/// GP-0194 (Regel „keine Funktion fällt weg“, D29; Selbstbewertung Messlatte 8.12., Top 4): Viele Einstellungen der
/// alten Oberfläche (Plan › Mein Ziel, Mein Essen, Feineinstellungen, App und Daten › Verbindungen, Eintragen …) hatten
/// in der neuen Oberfläche keinen Weg; Texte verwiesen trotzdem auf „Plan › …“. Stufe 2 zeigt sie unter
/// Profil › Einstellungen › „Weitere Einstellungen“, gruppiert wie bisher und mit denselben Schutzregeln
/// (`SettingsIndex.pages(in:for:)`). Geöffnet wird die vorhandene Seite (`SettingsDestination`); nichts Neues gebaut.
enum Z2MoreSettings {
    /// Nur neue Oberfläche und Stufe 2; Stufe 2 nur über `SurfaceStyle.isStage2(defaults:)`, nie den Schlüssel roh.
    static func isOn(defaults: UserDefaults = .standard) -> Bool {
        NewSurface.isOn(defaults: defaults) && SurfaceStyle.isStage2(defaults: defaults)
    }

    /// Seiten, die das Profil der Stufe 2 schon direkt öffnet (Zeilen und Unterseiten in `NewProfileRows`, GP-0174).
    static let directPages: Set<SettingsPage> = [
        .goalEditor, .dailyTargets, .reminders, .health, .units, .widgets, .todayLayout, .export, .backup, .helpCenter,
        .fewNumbers, .profileName, .sources
    ]

    /// Bereiche aus „Plan“ (alte Oberfläche), die hier erscheinen. Hilfe, Abo und Daten haben eigene Profilzeilen;
    /// Tagebuch ist in der neuen Oberfläche aus; Körper und Gewicht liegen auf Fortschritt.
    static let areas: [SettingsIndex.Area] = [.myGoal, .goalFine, .myFood, .foodFine, .connections, .display, .logging]

    struct Group: Equatable {
        let area: SettingsIndex.Area
        let pages: [SettingsPage]
    }

    /// Gruppen mit mindestens einer Seite, die diese Person sehen darf und die nicht schon direkt im Profil steht.
    static func groups(for audience: SettingsAudience) -> [Group] {
        var seen: Set<SettingsPage> = directPages.union([.appData, .restore])
        return areas.compactMap { area in
            let pages = SettingsIndex.pages(in: area, for: audience).filter { !seen.contains($0) }
            seen.formUnion(pages)
            return pages.isEmpty ? nil : Group(area: area, pages: pages)
        }
    }

    static let keys: [String] = ["gp194.title", "gp194.d"]
}
