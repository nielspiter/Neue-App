import Foundation

// Paket WW-0084 (Erste Fassung, Fahrplan 7.12., nur mit `NewSurface.isOn`): Sicherheitsrahmen für das Verbinden mit einer
// Börse im Fenster der App (Weg wie clasify, Richtung Niels 7.12.: auf eigene Verantwortung des Nutzers).
// Je Börse: ehrlicher Hinweis und Zustimmung mit Datum (lokal), Tagesgrenze, keine doppelte Anzeige desselben Teils,
// Ausschalter je Börse und ein Notschalter für alle (Apple-Regel 5.2.2: Funktion abschaltbar).
// Alles liegt nur in der App auf dem Gerät (UserDefaults). Kein Passwort, kein Server, nichts wird übertragen.
// Diese Regeln entscheiden nur, OB das Fenster ausfüllen darf; veröffentlicht wird immer nur durch den Tipp des Nutzers bei der Börse.

enum BoerseSafety {
    /// WW-0249 (Textrunde A1/A2, Koordination 10.12. 07:54): Gibt es überhaupt ein Verbinden, das diese Regeln betreffen?
    /// Direkt verbinden (eBay): heute nein. Ob die Regeln überhaupt etwas betreffen, sagt `windowAvailable`.
    static let connectingAvailable = false

    /// Betreffen diese Regeln etwas in dieser Fassung? Ja, sobald es das Fenster der Börse gibt (WW-0083, heute nur in
    /// Test-Fassungen) oder das direkte Verbinden. Dann zeigt das Profil „Verbinden mit Börsen“ mit den Schaltern.
    static var windowAvailable: Bool { connectingAvailable || MarketWindow.available }

    /// Höchstens so viele Weitergaben je Börse und Kalendertag. Annahme zum Schutz vor Kontosperre, vor dem Start
    /// mit den Regeln der Börsen abgleichen (Recherche WW-0080).
    static let dailyLimit = 10

    static let allOffKey = "wiederwert.safety.allOff"
    static func consentKey(_ id: Boerse.ID) -> String { "wiederwert.safety.consent.\(id.rawValue)" }
    static func offKey(_ id: Boerse.ID) -> String { "wiederwert.safety.off.\(id.rawValue)" }
    static func logKey(_ id: Boerse.ID) -> String { "wiederwert.safety.log.\(id.rawValue)" }
    static func itemsKey(_ id: Boerse.ID) -> String { "wiederwert.safety.items.\(id.rawValue)" }

    /// Antwort auf „Darf Wiederwert jetzt für dieses Teil bei dieser Börse ausfüllen?“
    enum Decision: Equatable {
        case allowed
        /// Notschalter: Verbinden ist für alle Börsen aus.
        case allSwitchedOff
        /// Ausschalter dieser Börse ist aus.
        case switchedOff
        /// Noch keine Zustimmung zum Hinweis dieser Börse.
        case needsConsent
        /// Tagesgrenze erreicht.
        case dailyLimitReached(limit: Int)
        /// Dieses Teil ist bei dieser Börse schon weitergegeben oder als eingestellt abgehakt.
        case alreadyListed

        /// Kurzer Satz für die Oberfläche; `nil` bei `.allowed`.
        var message: String? {
            switch self {
            case .allowed: return nil
            case .allSwitchedOff: return T("safety.block.allOff")
            case .switchedOff: return T("safety.block.off")
            case .needsConsent: return T("safety.block.consent")
            case .dailyLimitReached(let limit): return T("safety.block.limit", limit)
            case .alreadyListed: return T("safety.block.duplicate")
            }
        }
    }

    // MARK: Prüfen

    /// Reihenfolge: Notschalter, Ausschalter, Zustimmung, doppelt, Tagesgrenze. `listed`: Häkchen „eingestellt“ am Teil (WW-0071).
    /// `again`: Der Nutzer hat die Warnung vor einer doppelten Anzeige gelesen und will das Fenster trotzdem öffnen.
    static func check(_ id: Boerse.ID, itemID: UUID, listed: Bool, now: Date, again: Bool = false,
                      calendar: Calendar = .current, defaults: UserDefaults = .standard) -> Decision {
        if isAllOff(defaults: defaults) { return .allSwitchedOff }
        if !isEnabled(id, defaults: defaults) { return .switchedOff }
        if consentDate(id, defaults: defaults) == nil { return .needsConsent }
        if !again, listed || handedOverItems(id, defaults: defaults).contains(itemID) { return .alreadyListed }
        if count(id, on: now, calendar: calendar, defaults: defaults) >= dailyLimit { return .dailyLimitReached(limit: dailyLimit) }
        return .allowed
    }

    // MARK: Zustimmung (mit Datum)

    static func consentDate(_ id: Boerse.ID, defaults: UserDefaults = .standard) -> Date? {
        let value = defaults.double(forKey: consentKey(id))
        return value > 0 ? Date(timeIntervalSince1970: value) : nil
    }

    static func giveConsent(_ id: Boerse.ID, now: Date, defaults: UserDefaults = .standard) {
        defaults.set(now.timeIntervalSince1970, forKey: consentKey(id))
    }

    static func revokeConsent(_ id: Boerse.ID, defaults: UserDefaults = .standard) {
        defaults.removeObject(forKey: consentKey(id))
    }

    // MARK: Schalter

    static func isAllOff(defaults: UserDefaults = .standard) -> Bool { defaults.bool(forKey: allOffKey) }
    static func setAllOff(_ off: Bool, defaults: UserDefaults = .standard) { defaults.set(off, forKey: allOffKey) }

    /// Ausschalter je Börse; Standard: an (die Zustimmung bleibt trotzdem nötig).
    static func isEnabled(_ id: Boerse.ID, defaults: UserDefaults = .standard) -> Bool { !defaults.bool(forKey: offKey(id)) }
    static func setEnabled(_ id: Boerse.ID, _ on: Bool, defaults: UserDefaults = .standard) { defaults.set(!on, forKey: offKey(id)) }

    // MARK: Weitergaben zählen (Tagesgrenze, keine Doppelten)

    /// Nach einer Weitergabe merken: Zeitpunkt (für die Tagesgrenze) und Teil (gegen doppelte Anzeigen).
    /// `counts: false`: Fenster geschlossen, ohne abzuschicken; es gibt also keine neue Anzeige.
    static func record(_ id: Boerse.ID, itemID: UUID, now: Date, counts: Bool = true, calendar: Calendar = .current,
                       defaults: UserDefaults = .standard) {
        // Nur Zeitpunkte von heute behalten: Die Liste bleibt klein.
        let today = log(id, defaults: defaults).filter { calendar.isDate($0, inSameDayAs: now) } + (counts ? [now] : [])
        defaults.set(today.map(\.timeIntervalSince1970), forKey: logKey(id))
        var items = handedOverItems(id, defaults: defaults)
        items.insert(itemID)
        defaults.set(items.map(\.uuidString).sorted(), forKey: itemsKey(id))
    }

    /// Wie viele Weitergaben es an diesem Kalendertag (Zeitzone des Kalenders) bei dieser Börse gab.
    static func count(_ id: Boerse.ID, on day: Date, calendar: Calendar = .current, defaults: UserDefaults = .standard) -> Int {
        log(id, defaults: defaults).filter { calendar.isDate($0, inSameDayAs: day) }.count
    }

    static func remaining(_ id: Boerse.ID, on day: Date, calendar: Calendar = .current, defaults: UserDefaults = .standard) -> Int {
        max(dailyLimit - count(id, on: day, calendar: calendar, defaults: defaults), 0)
    }

    static func handedOverItems(_ id: Boerse.ID, defaults: UserDefaults = .standard) -> Set<UUID> {
        Set((defaults.stringArray(forKey: itemsKey(id)) ?? []).compactMap(UUID.init(uuidString:)))
    }

    /// Teil gelöscht oder Anzeige bei der Börse entfernt: wieder erlaubt.
    static func forget(_ id: Boerse.ID, itemID: UUID, defaults: UserDefaults = .standard) {
        var items = handedOverItems(id, defaults: defaults)
        items.remove(itemID)
        defaults.set(items.map(\.uuidString).sorted(), forKey: itemsKey(id))
    }

    private static func log(_ id: Boerse.ID, defaults: UserDefaults) -> [Date] {
        ((defaults.array(forKey: logKey(id)) as? [Double]) ?? []).map(Date.init(timeIntervalSince1970:))
    }

    /// „Alle Daten löschen“: Zustimmungen, Schalter und Zähler vergessen.
    static func reset(defaults: UserDefaults = .standard) {
        defaults.removeObject(forKey: allOffKey)
        for id in Boerse.ID.allCases {
            for key in [consentKey(id), offKey(id), logKey(id), itemsKey(id)] { defaults.removeObject(forKey: key) }
        }
    }
}
