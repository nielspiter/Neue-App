import Foundation

/// WW-0179 (Masterplan Stufe 1, Messlatte Nr. 33 „Übergabe mit einem Tipper“; nur mit `NewSurface.isOn`):
/// „Inserat weitergeben“ öffnet die Einstell-Hilfe einer Börse direkt, wenn klar ist, welche gemeint ist – genau eine
/// gewählt, oder die zuletzt benutzte ist noch gewählt. Sonst bleibt es bei der Karte „Bei den Börsen einstellen“.
/// Eine andere Börse bleibt mit einem Tipp erreichbar („Andere Börse wählen“ in der Hilfe).
enum BoerseDirect {
    /// Zuletzt geöffnete Einstell-Hilfe (nur auf diesem iPhone; „Alle Daten löschen“ entfernt sie über `BoerseSetup.reset`).
    static let lastKey = "wiederwert.boerse.last"

    /// Welche Börse direkt öffnet; `nil` = wie bisher zur Karte.
    static func target(chosen: [Boerse.ID], last: Boerse.ID?, surfaceOn: Bool = NewSurface.isOn) -> Boerse.ID? {
        guard surfaceOn else { return nil }
        if chosen.count == 1 { return chosen[0] }
        if let last, chosen.contains(last) { return last }
        return nil
    }

    static func last(defaults: UserDefaults = .standard) -> Boerse.ID? {
        defaults.string(forKey: lastKey).flatMap(Boerse.ID.init(rawValue:))
    }

    static func remember(_ id: Boerse.ID, defaults: UserDefaults = .standard) {
        defaults.set(id.rawValue, forKey: lastKey)
    }

    /// Was VoiceOver nach dem direkten Öffnen hört.
    static func announcement(_ name: String) -> String { T("boerse.assist.opened", name) }
}
