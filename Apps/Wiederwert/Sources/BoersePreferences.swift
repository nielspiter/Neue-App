import Foundation

/// WW-0195 (Inhaber-Video 9.12.2026, Punkt E12): feste Angaben **je Börse** für die automatisch vorbereiteten Anzeigen
/// (z. B. „immer Versand mit DHL“). Bis jemand eine Börse eigens einstellt, gilt für sie der heutige gemeinsame Stand
/// (Versandart, PLZ, Verhandlungsbasis, fester Satz) als Startwert; ändert man die gemeinsamen Angaben, ziehen solche
/// Börsen mit. Nur auf diesem iPhone (UserDefaults), nichts wird übertragen. Die Ansicht dazu folgt nach der Wahl des
/// Inhabers unter den Entwürfen.
struct BoerseDefaults: Codable, Equatable {
    /// Versandart (`ShippingChoice.rawValue`; leer = nicht angeben).
    var shippingRaw: String
    /// Versanddienst als eigener Text, z. B. „DHL“; leer = nicht angeben.
    var carrier: String
    /// Postleitzahl, nur Ziffern; leer = nicht angegeben.
    var zip: String
    /// Verhandlungsbasis; `nil` = nicht beantwortet.
    var negotiable: Bool?
    /// Fester Satz am Ende des Inserats; leer = keiner.
    var signature: String

    var shipping: ShippingChoice { ShippingChoice(rawValue: shippingRaw) ?? .unset }

    static let maxCarrierLength = 40
}

enum BoersePreferences {
    static let key = "wiederwert.boerse.defaults"

    /// Heutiger gemeinsamer Stand als Startwert für jede Börse.
    static func startValue(defaults: UserDefaults = .standard) -> BoerseDefaults {
        let answer = defaults.string(forKey: BoerseSetup.negotiableKey)
        return BoerseDefaults(shippingRaw: defaults.string(forKey: Selling.shippingKey) ?? "", carrier: "",
                              zip: BoerseSetup.cleanZip(defaults.string(forKey: BoerseSetup.zipKey) ?? ""),
                              negotiable: answer == "yes" ? true : (answer == "no" ? false : nil),
                              signature: ListingSignature.current(defaults: defaults))
    }

    /// WW-0224: Welche Felder einer Börse eigens gesetzt sind (nur diese gelten; der Rest zieht mit den gemeinsamen Angaben
    /// mit). Vorher fror das Speichern eines Feldes alle fünf Werte dieser Börse ein. Fehlt die Liste (älterer Stand), gelten
    /// alle gespeicherten Werte wie bisher.
    static let ownKey = "wiederwert.boerse.defaults.own"

    enum Field: String, CaseIterable {
        case shipping, carrier, zip, negotiable, signature
    }

    static func differing(_ value: BoerseDefaults, from start: BoerseDefaults) -> Set<Field> {
        var result: Set<Field> = []
        if value.shippingRaw != start.shippingRaw { result.insert(.shipping) }
        if value.carrier != start.carrier { result.insert(.carrier) }
        if value.zip != start.zip { result.insert(.zip) }
        if value.negotiable != start.negotiable { result.insert(.negotiable) }
        if value.signature != start.signature { result.insert(.signature) }
        return result
    }

    static func merged(_ value: BoerseDefaults, own: Set<Field>, start: BoerseDefaults) -> BoerseDefaults {
        var result = start
        if own.contains(.shipping) { result.shippingRaw = value.shippingRaw }
        if own.contains(.carrier) { result.carrier = value.carrier }
        if own.contains(.zip) { result.zip = value.zip }
        if own.contains(.negotiable) { result.negotiable = value.negotiable }
        if own.contains(.signature) { result.signature = value.signature }
        return result
    }

    /// Eigens gesetzte Felder einer Börse (leer = keine).
    static func ownFields(_ id: Boerse.ID, defaults: UserDefaults = .standard) -> Set<Field> {
        guard stored(defaults: defaults)[id.rawValue] != nil else { return [] }
        guard let names = ownLists(defaults: defaults)[id.rawValue] else { return Set(Field.allCases) }
        return Set(names.compactMap(Field.init(rawValue:)))
    }

    /// Angaben einer Börse: eigens gesetzte Felder, sonst der gemeinsame Startwert.
    static func load(for id: Boerse.ID, defaults: UserDefaults = .standard) -> BoerseDefaults {
        let start = startValue(defaults: defaults)
        guard let value = stored(defaults: defaults)[id.rawValue] else { return start }
        return merged(value, own: ownFields(id, defaults: defaults), start: start)
    }

    /// Ob diese Börse eigene Angaben hat (sonst zieht sie mit den gemeinsamen mit).
    static func isCustom(_ id: Boerse.ID, defaults: UserDefaults = .standard) -> Bool {
        stored(defaults: defaults)[id.rawValue] != nil
    }

    static func save(_ value: BoerseDefaults, for id: Boerse.ID, defaults: UserDefaults = .standard) {
        let clean = cleaned(value)
        let own = differing(clean, from: startValue(defaults: defaults))
        // WW-0224: Nichts weicht ab: die Börse folgt ganz den gemeinsamen Angaben.
        guard !own.isEmpty else { revert(id, defaults: defaults); return }
        var all = stored(defaults: defaults)
        all[id.rawValue] = clean
        if let data = try? JSONEncoder().encode(all) { defaults.set(data, forKey: key) }
        var lists = ownLists(defaults: defaults)
        lists[id.rawValue] = Field.allCases.filter { own.contains($0) }.map(\.rawValue)
        if let data = try? JSONEncoder().encode(lists) { defaults.set(data, forKey: ownKey) }
    }

    /// Eigene Angaben einer Börse verwerfen: sie folgt wieder den gemeinsamen.
    static func revert(_ id: Boerse.ID, defaults: UserDefaults = .standard) {
        var all = stored(defaults: defaults)
        all[id.rawValue] = nil
        if let data = try? JSONEncoder().encode(all) { defaults.set(data, forKey: key) }
        var lists = ownLists(defaults: defaults)
        lists[id.rawValue] = nil
        if let data = try? JSONEncoder().encode(lists) { defaults.set(data, forKey: ownKey) }
    }

    static func reset(defaults: UserDefaults = .standard) {
        defaults.removeObject(forKey: key)
        defaults.removeObject(forKey: ownKey)
    }

    static func cleaned(_ value: BoerseDefaults) -> BoerseDefaults {
        var result = value
        result.zip = BoerseSetup.cleanZip(value.zip)
        result.carrier = String(value.carrier.trimmingCharacters(in: .whitespacesAndNewlines).prefix(BoerseDefaults.maxCarrierLength))
        result.signature = ListingSignature.clean(value.signature)
        return result
    }

    private static func ownLists(defaults: UserDefaults) -> [String: [String]] {
        guard let data = defaults.data(forKey: ownKey),
              let lists = try? JSONDecoder().decode([String: [String]].self, from: data) else { return [:] }
        return lists
    }

    private static func stored(defaults: UserDefaults) -> [String: BoerseDefaults] {
        guard let data = defaults.data(forKey: key),
              let all = try? JSONDecoder().decode([String: BoerseDefaults].self, from: data) else { return [:] }
        return all
    }
}
