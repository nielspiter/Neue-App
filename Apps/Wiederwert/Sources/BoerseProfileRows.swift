import Foundation

/// WW-0209 (Liste fehlender Logik Nr. 4; Entwurf Profil „Liste, eBay zuerst“): Zustand je Börse für das Profil, ehrlich:
/// „Verbunden“ gibt es nur bei eBay mit echter Verbindung; alle anderen gewählten Börsen sind „Übergabe von Hand“;
/// ausgeschaltete (Notschalter oder Ausschalter je Börse) heißen „aus“. Zusammengesetzt aus `BoerseSetup` (gewählt),
/// `BoerseSafety` (aus) und `EbayConnect.State`. Reine Logik; die Ansicht folgt nach der Wahl des Inhabers.
struct BoerseProfileRow: Equatable, Identifiable {
    enum Connection: Equatable {
        /// eBay verbunden (bis zum Datum, an dem die Verbindung erneuert werden muss).
        case connected(until: Date)
        /// eBay: Verbinden möglich, aber nicht verbunden.
        case connectable
        /// Keine Schnittstelle (oder bei eBay noch nicht eingerichtet): Wiederwert bereitet vor, eingestellt wird von Hand.
        case manual
        /// Ausgeschaltet (Notschalter oder Ausschalter dieser Börse).
        case off
    }

    let boerse: Boerse.ID
    let name: String
    let chosen: Bool
    let connection: Connection
    /// Eigene feste Angaben (sonst die gemeinsamen).
    let customDefaults: Bool

    var id: String { boerse.rawValue }

    var stateText: String {
        switch connection {
        case .connected: return T("profile.boerse.connected")
        case .connectable: return T("profile.boerse.connectable")
        case .manual: return T("profile.boerse.manual")
        case .off: return T("profile.boerse.off")
        }
    }
}

enum BoerseProfileRows {
    /// Gewählte Börsen; eBay zuerst, wenn Verbinden möglich ist (Entwurf Platz 1), sonst feste Reihenfolge.
    static func rows(chosen: [Boerse.ID], ebay: EbayConnect.State, allOff: Bool, isEnabled: (Boerse.ID) -> Bool,
                     isCustom: (Boerse.ID) -> Bool) -> [BoerseProfileRow] {
        let ordered = Boerse.ID.allCases.filter { chosen.contains($0) }
        let rows = ordered.map { id -> BoerseProfileRow in
            let connection: BoerseProfileRow.Connection
            if allOff || !isEnabled(id) {
                connection = .off
            } else if id == .ebay {
                switch ebay {
                case .connected(let until): connection = .connected(until: until)
                case .disconnected: connection = .connectable
                case .notAvailable: connection = .manual
                }
            } else {
                connection = .manual
            }
            return BoerseProfileRow(boerse: id, name: Boerse.find(id).name, chosen: true, connection: connection,
                                    customDefaults: isCustom(id))
        }
        let ebayFirst = rows.contains { $0.boerse == .ebay && $0.connection != .manual && $0.connection != .off }
        return ebayFirst ? rows.filter { $0.boerse == .ebay } + rows.filter { $0.boerse != .ebay } : rows
    }

    static func rows(defaults: UserDefaults = .standard, ebay: EbayConnect.State,
                     switches: Bool = BoerseSafety.windowAvailable) -> [BoerseProfileRow] {
        // WW-0249 (A2): Ohne Fenster der Börse (`BoerseSafety.windowAvailable`) wirken die Schalter nicht, darum kein „Aus“.
        return rows(chosen: BoerseSetup.load(defaults: defaults).chosen, ebay: ebay,
                    allOff: switches && BoerseSafety.isAllOff(defaults: defaults),
                    isEnabled: { !switches || BoerseSafety.isEnabled($0, defaults: defaults) },
                    isCustom: { BoersePreferences.isCustom($0, defaults: defaults) })
    }
}
