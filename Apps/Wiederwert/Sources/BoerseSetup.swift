import Foundation
import PhotoCore

/// Paket WW-0070 (Einstell-Assistent Etappe 1a): einmalige Einrichtung beim Weitergeben (nicht beim App-Start);
/// seit WW-0163 erst beim dritten Mal, vorher gilt die Vorauswahl des Landes.
/// Ein Bildschirm: Börsen wählen (nach Land vorausgewählt), dann einmal PLZ, Versand ja/nein, VB ja/nein.
/// Alles bleibt in der App auf dem Gerät (UserDefaults), wird nie übertragen und ist im Profil änderbar.
/// Kein Server, keine Anmeldung bei Börsen, keine Passwörter. Nur mit `NewSurface.isOn`.
struct BoerseSetup: Equatable {
    /// Gewählte Börsen, in der Reihenfolge von `Boerse.all`.
    var chosen: [Boerse.ID]
    /// Postleitzahl, nur Ziffern (DE 5, AT und CH 4 Stellen); leer = nicht angegeben.
    var zip: String
    /// Versand ja/nein; `nil` = nicht beantwortet. Gespeichert in der vorhandenen Versandart (`Selling.shippingKey`).
    var ships: Bool?
    /// Verhandlungsbasis ja/nein; `nil` = nicht beantwortet.
    var negotiable: Bool?

    static let doneKey = "wiederwert.boerse.done"
    static let chosenKey = "wiederwert.boerse.chosen"
    static let zipKey = "wiederwert.boerse.zip"
    static let negotiableKey = "wiederwert.boerse.negotiable"

    /// Die Tipper der Einrichtung, wenn die Vorauswahl passt: PLZ-Feld, Versand, VB, „Fertig“. Börsen sind schon
    /// vorausgewählt (0 Tipper, jede Änderung 1 Tipper). Abnahme WW-0070: höchstens ca. 5.
    enum Step: CaseIterable { case zip, shipping, negotiable, finish }

    /// Neue Einrichtung für ein Land: Börsen vorausgewählt, sonst nichts beantwortet.
    /// WW-0252: `answered` = Antwort „Wo verkaufst du schon?“ aus dem Fragebogen (nur im neuen Ablauf übergeben). Es zählen
    /// nur Börsen dieses Landes; bleibt keine (übersprungen, „keine“, andere Länder), gilt die Vorauswahl des Landes.
    static func fresh(country: BoerseCountry, shipping: ShippingChoice = .unset, answered: [String] = []) -> BoerseSetup {
        let local = Boerse.preselected(for: country)
        let fromAnswers = answered.compactMap { Boerse.ID(rawValue: $0) }.filter { local.contains($0) }
        return BoerseSetup(chosen: ordered(fromAnswers.isEmpty ? local : fromAnswers), zip: "", ships: ships(from: shipping),
                           negotiable: nil)
    }

    /// WW-0252: Börsen aus dem Fragebogen nur im neuen Ablauf (sonst bleibt der Weg ab Werk unverändert).
    static func answeredMarkets(defaults: UserDefaults, newFlow: Bool? = nil) -> [String] {
        guard newFlow ?? NewFlow.enabled(defaults: defaults, surfaceOn: NewSurface.isOn) else { return [] }
        return OnboardingStore.load().list("markets")
    }

    // MARK: Speichern und Laden (nur lokal)

    /// Ist die Einrichtung schon einmal abgeschlossen?
    static func isDone(defaults: UserDefaults = .standard) -> Bool { defaults.bool(forKey: doneKey) }

    /// WW-0163 (Masterplan Nr. 1, Kaskade: „Voreinstellungen ab dem 3. Inserat“; Einrichtungsfragen raus aus dem
    /// Hauptweg): Die ersten zwei Male geht Weitergeben ohne Fragen mit der Vorauswahl des Landes; gefragt wird beim dritten.
    static let handoversKey = "wiederwert.boerse.handovers"
    static let asksAtHandover = 3

    static func handovers(defaults: UserDefaults = .standard) -> Int { defaults.integer(forKey: handoversKey) }

    /// WW-0166: zuletzt gezählte Teile, damit zweimal Weitergeben am selben Teil nur einmal zählt.
    static let handedItemsKey = "wiederwert.boerse.handedItems"

    /// Ein Weitergeben ohne Einrichtung zählen (bis zur Einrichtung), je Teil nur einmal (`item` = Kennung des Teils).
    static func noteHandover(item: UUID? = nil, defaults: UserDefaults = .standard) {
        guard !isDone(defaults: defaults) else { return }
        if let item {
            var seen = Set((defaults.string(forKey: handedItemsKey) ?? "").split(separator: ",").map(String.init))
            guard seen.insert(item.uuidString).inserted else { return }
            defaults.set(seen.sorted().joined(separator: ","), forKey: handedItemsKey)
        }
        defaults.set(handovers(defaults: defaults) + 1, forKey: handoversKey)
    }

    /// Jetzt fragen? Nur mit neuer Oberfläche, solange die Einrichtung nicht abgeschlossen ist, und erst beim dritten
    /// Teil (vorher zählt `noteHandover` mit). WW-0173: Ein Teil, das schon gezählt ist (z. B. der zweite Tipp am selben
    /// Teil), ist nicht das dritte; sonst käme die Einrichtung schon beim zweiten Teil (Bewertung 01:11 Nr. 1).
    static func needsSetup(item: UUID? = nil, surfaceOn: Bool = NewSurface.isOn, defaults: UserDefaults = .standard) -> Bool {
        guard surfaceOn, !isDone(defaults: defaults) else { return false }
        if let item, counted(item, defaults: defaults) { return false }
        return handovers(defaults: defaults) >= asksAtHandover - 1
    }

    /// Ob dieses Teil schon als Weitergeben gezählt ist.
    static func counted(_ item: UUID, defaults: UserDefaults = .standard) -> Bool {
        (defaults.string(forKey: handedItemsKey) ?? "").split(separator: ",").contains { $0 == item.uuidString }
    }

    /// Gespeicherte Einrichtung; vor dem ersten Speichern die Vorauswahl für das Land.
    static func load(defaults: UserDefaults = .standard, country: BoerseCountry = .current) -> BoerseSetup {
        let shipping = ShippingChoice(rawValue: defaults.string(forKey: Selling.shippingKey) ?? "") ?? .unset
        guard isDone(defaults: defaults) else {
            return fresh(country: country, shipping: shipping, answered: answeredMarkets(defaults: defaults))
        }
        let stored = (defaults.string(forKey: chosenKey) ?? "").split(separator: ",").compactMap { Boerse.ID(rawValue: String($0)) }
        let answer = defaults.string(forKey: negotiableKey)
        let negotiable: Bool? = answer == "yes" ? true : (answer == "no" ? false : nil)
        return BoerseSetup(chosen: ordered(stored), zip: cleanZip(defaults.string(forKey: zipKey) ?? ""),
                           ships: ships(from: shipping), negotiable: negotiable)
    }

    /// Speichert die Einrichtung und vermerkt sie als abgeschlossen. Versand geht in die vorhandene Versandart des Profils.
    func save(defaults: UserDefaults = .standard) {
        defaults.set(Self.ordered(chosen).map(\.rawValue).joined(separator: ","), forKey: Self.chosenKey)
        defaults.set(Self.cleanZip(zip), forKey: Self.zipKey)
        switch negotiable {
        case true?: defaults.set("yes", forKey: Self.negotiableKey)
        case false?: defaults.set("no", forKey: Self.negotiableKey)
        case nil: defaults.removeObject(forKey: Self.negotiableKey)
        }
        let current = ShippingChoice(rawValue: defaults.string(forKey: Selling.shippingKey) ?? "") ?? .unset
        defaults.set(Self.shippingChoice(ships: ships, current: current).rawValue, forKey: Selling.shippingKey)
        defaults.set(true, forKey: Self.doneKey)
    }

    /// „Alle Daten löschen“: Einrichtung vergessen (Börsen, PLZ, VB); beim nächsten Weitergeben wird wieder gefragt.
    /// Die Versandart gehört zum Profil und bleibt wie bisher.
    static func reset(defaults: UserDefaults = .standard) {
        for key in [doneKey, chosenKey, zipKey, negotiableKey, PricePreference.key, handoversKey, handedItemsKey, BoerseDirect.lastKey,
                    BoersePreferences.key, BoersePreferences.ownKey] { defaults.removeObject(forKey: key) }
    }

    /// Ändert sich, sobald sich eine Antwort der Einrichtung ändert (für gemerkte Rechnungen); sagt nichts über den Inhalt.
    static func fingerprint(defaults: UserDefaults = .standard) -> Int {
        var hasher = Hasher()
        for key in [chosenKey, zipKey, negotiableKey, Selling.shippingKey] { hasher.combine(defaults.string(forKey: key)) }
        hasher.combine(isDone(defaults: defaults))
        return hasher.finalize()
    }

    // MARK: Regeln

    /// Kann „Fertig“ getippt werden? Mindestens eine Börse muss gewählt sein; PLZ, Versand und VB dürfen offen bleiben.
    var canFinish: Bool { !chosen.isEmpty }

    /// Börse an- oder abwählen; die Reihenfolge bleibt die von `Boerse.all`.
    mutating func toggle(_ id: Boerse.ID) {
        chosen = chosen.contains(id) ? chosen.filter { $0 != id } : Self.ordered(chosen + [id])
    }

    /// Gewählte Börsen als Modell (für WW-0071).
    var boersen: [Boerse] { chosen.map(Boerse.find) }

    static func ordered(_ ids: [Boerse.ID]) -> [Boerse.ID] {
        Boerse.ID.allCases.filter { ids.contains($0) }
    }

    /// Nur Ziffern, höchstens 5 Stellen (DE 5, AT und CH 4).
    /// WW-0079 (Video 15:58): Die Postleitzahl fragt die Einrichtung nur, wenn eine gewählte Börse einen Ort im Formular hat
    /// (`BoerseField.location`, z. B. Kleinanzeigen); sonst entfällt die Frage. Reihenfolge wie `Boerse.all`.
    static func zipNeededBy(_ chosen: [Boerse.ID]) -> [Boerse] {
        ordered(chosen).map(Boerse.find).filter { $0.fields.contains(.location) }
    }

    static func cleanZip(_ text: String) -> String {
        String(text.filter(\.isASCII).filter(\.isNumber).prefix(5))
    }

    /// Versandart des Profils → Versand ja/nein. „Nicht angeben“ = noch nicht beantwortet.
    static func ships(from choice: ShippingChoice) -> Bool? {
        switch choice {
        case .ship, .both: return true
        case .pickup: return false
        case .unset: return nil
        }
    }

    /// Versand ja/nein → Versandart des Profils. „Ja“ lässt „Nur Versand“ oder „Versand oder Abholung“ stehen, sonst
    /// „Versand oder Abholung“; „Nein“ heißt „Nur Abholung“; offen lässt die bisherige Wahl unverändert.
    static func shippingChoice(ships: Bool?, current: ShippingChoice) -> ShippingChoice {
        switch ships {
        case true?: return current == .ship || current == .both ? current : .both
        case false?: return .pickup
        case nil: return current
        }
    }
}
