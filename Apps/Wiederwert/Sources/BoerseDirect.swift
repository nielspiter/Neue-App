import Foundation

/// WW-0179 (Masterplan Stufe 1, Messlatte Nr. 33 „Übergabe mit einem Tipper“; nur mit `NewSurface.isOn`):
/// „Inserat weitergeben“ öffnet die Einstell-Hilfe einer Börse direkt, wenn klar ist, welche gemeint ist – genau eine
/// gewählt, oder die zuletzt benutzte ist noch gewählt. Sonst bleibt es bei der Karte „Bei den Börsen einstellen“.
/// Eine andere Börse bleibt mit einem Tipp erreichbar („Andere Börse wählen“ in der Hilfe).
enum BoerseDirect {
    /// Zuletzt selbst gewählte Einstell-Hilfe (nur auf diesem iPhone; „Alle Daten löschen“ entfernt sie über
    /// `BoerseSetup.reset`). WW-0182: Die Häkchen-Tafel, die Börsen der Reihe nach öffnet, setzt sie nicht.
    static let lastKey = "wiederwert.boerse.last"

    /// Welche Börse direkt öffnet; `nil` = wie bisher zur Karte. WW-0182: Börsen, bei denen dieses Teil schon da ist
    /// (`alreadyOn`), zählen nicht – sonst öffnete der eine Tipp eine Börse, bei der das Teil schon eingestellt ist.
    static func target(chosen: [Boerse.ID], last: Boerse.ID?, alreadyOn: (Boerse.ID) -> Bool = { _ in false },
                       surfaceOn: Bool = NewSurface.isOn) -> Boerse.ID? {
        guard surfaceOn else { return nil }
        let open = chosen.filter { !alreadyOn($0) }
        // WW-0185: Ist nur noch eine gewählte Börse offen, ist sie die klare Wahl (Bewertung 09:18 Nr. 2).
        if open.count == 1 { return open[0] }
        if let last, open.contains(last) { return last }
        return nil
    }

    static func last(defaults: UserDefaults = .standard) -> Boerse.ID? {
        defaults.string(forKey: lastKey).flatMap(Boerse.ID.init(rawValue:))
    }

    static func remember(_ id: Boerse.ID, defaults: UserDefaults = .standard) {
        defaults.set(id.rawValue, forKey: lastKey)
    }

    /// WW-0191: Beim Öffnen einer Einstell-Hilfe. Nur eine selbst gewählte Börse wird „zuletzt benutzt“; die Häkchen-Tafel
    /// (`remembersChoice == false`), die Börsen der Reihe nach öffnet, lässt die Wahl des Nutzers unverändert.
    static func helperShown(_ id: Boerse.ID, remembersChoice: Bool, defaults: UserDefaults = .standard) {
        if remembersChoice { remember(id, defaults: defaults) }
    }

    /// Was VoiceOver nach dem direkten Öffnen hört.
    static func announcement(_ name: String) -> String { T("boerse.assist.opened", name) }
}

/// WW-0182 (Bewertung 06:21 Nr. 2): „Ist online? Ja“ für eine Plattform vermerkt das Häkchen „eingestellt“ und die
/// Anzeige bei der passenden Börse, damit Tafel („schon eingestellt“), Börsen-Karte und Einstell-Hilfe dasselbe sagen.
enum BoerseOnline {
    static func mark(_ item: ClosetItem, on platform: ListingPlatform, now: Date) {
        item.marketplace = platform.rawValue
        guard let id = Boerse.ID(rawValue: platform.rawValue) else { return }
        item.listedBoersenRaw = BoerseListed.setting(item.listedBoersenRaw, id, listed: true)
        item.recordListed(id, listed: true, now: now)
    }
}
