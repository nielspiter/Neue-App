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

    /// Angaben einer Börse: eigens gespeichert, sonst der gemeinsame Startwert.
    static func load(for id: Boerse.ID, defaults: UserDefaults = .standard) -> BoerseDefaults {
        stored(defaults: defaults)[id.rawValue] ?? startValue(defaults: defaults)
    }

    /// Ob diese Börse eigene Angaben hat (sonst zieht sie mit den gemeinsamen mit).
    static func isCustom(_ id: Boerse.ID, defaults: UserDefaults = .standard) -> Bool {
        stored(defaults: defaults)[id.rawValue] != nil
    }

    static func save(_ value: BoerseDefaults, for id: Boerse.ID, defaults: UserDefaults = .standard) {
        var all = stored(defaults: defaults)
        all[id.rawValue] = cleaned(value)
        if let data = try? JSONEncoder().encode(all) { defaults.set(data, forKey: key) }
    }

    /// Eigene Angaben einer Börse verwerfen: sie folgt wieder den gemeinsamen.
    static func revert(_ id: Boerse.ID, defaults: UserDefaults = .standard) {
        var all = stored(defaults: defaults)
        all[id.rawValue] = nil
        if let data = try? JSONEncoder().encode(all) { defaults.set(data, forKey: key) }
    }

    static func reset(defaults: UserDefaults = .standard) { defaults.removeObject(forKey: key) }

    static func cleaned(_ value: BoerseDefaults) -> BoerseDefaults {
        var result = value
        result.zip = BoerseSetup.cleanZip(value.zip)
        result.carrier = String(value.carrier.trimmingCharacters(in: .whitespacesAndNewlines).prefix(BoerseDefaults.maxCarrierLength))
        result.signature = ListingSignature.clean(value.signature)
        return result
    }

    private static func stored(defaults: UserDefaults) -> [String: BoerseDefaults] {
        guard let data = defaults.data(forKey: key),
              let all = try? JSONDecoder().decode([String: BoerseDefaults].self, from: data) else { return [:] }
        return all
    }
}
