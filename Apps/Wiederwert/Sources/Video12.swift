import Foundation
import PhotoCore

/// WW-0277 (Inhaber-Video 10.12.2026, „Mein Film 12“, Punkt A1): Der Name der App im Kopf kommt aus genau EINER Stelle.
/// Bis zur Entscheidung des Inhabers (Name, Markenprüfung) bleibt „Wiederwert“ (Text `brand.name`, DE und EN gleich).
/// Zum Tauschen: nur `brand.name` in beiden Sprachen und hier das Zeichen ändern (Name im Store: `project.yml`, Sache des
/// Inhabers). Das Zeichen rechts im Kopf ist ein Platzhalter aus den Systemsymbolen, bis es ein eigenes Logo gibt.
enum AppName {
    /// Name im Kopf der Übersicht.
    static var display: String { T("brand.name") }
    /// Platz für das Logo rechts im Kopf (Systemsymbol als Platzhalter; kein Bild mit fremdem Logo).
    static let logoSymbol = "arrow.triangle.2.circlepath.circle.fill"
}

/// WW-0277 (Video 10.12.): „Archiv“ heißt aus der Werks-Ansicht der Testversion (neue Oberfläche, Vorschau-Schalter ab
/// Werk) heraus, der Code bleibt (wie GainPlate `Z2Archive`). Jedes archivierte Teil hat genau einen Schalter
/// `wiederwert.archive.<name>` (ab Werk AUS = Teil nicht sichtbar) und eine Zeile auf der Seite „Archiv“ im Profil (nur
/// Test-Fassungen, `PreviewPage.isAvailable`). Die Liste steht auch in `APP.md`, Abschnitt „Archiv (Video 10.12.)“.
/// App Store (neue Oberfläche aus) ist unverändert: Dort ist nichts archiviert.
enum Video12Archive {
    enum Item: String, CaseIterable, Identifiable {
        /// B5: Karte „Ein fester Satz am Ende jedes Inserats?“ auf der Übersicht (im Profil bleibt der feste Satz).
        case signatureCard
        /// B6: Abschnitte „Angaben prüfen“ und „In Wiederwert fertig, bei der Plattform ergänzen“ in der Liste, die Zeile
        /// dazu im Kopf und die bisherige Zählung der Kacheln (diese Teile standen unter „Übergeben“).
        case checkSections
        /// D15: Reiter „Einnahmen“ in der Menüleiste.
        case earningsTab
        /// E19: „Einmal fragen statt jedes Mal“ mit der Postleitzahl in „Börsen und Angaben“.
        case setupOnce
        /// E18: „Versandart im Inserat“ als eigene Zeile im Profil (jetzt Unterpunkt von „Versand“ in „Börsen und Angaben“).
        case profileShipping

        var id: String { rawValue }
        /// Schlüssel in den Einstellungen.
        var key: String { Video12Archive.prefix + rawValue }
        /// Name der Zeile im Archiv (DE + EN).
        var titleKey: String { "ww277.archive." + rawValue }
        /// Ein Satz: was zurückkommt.
        var noteKey: String { "ww277.archive." + rawValue + ".note" }
    }

    static let prefix = "wiederwert.archive."

    /// Teil wieder eingeschaltet? Ab Werk aus.
    static func isOn(_ item: Item, defaults: UserDefaults = .standard) -> Bool {
        defaults.bool(forKey: item.key)
    }

    /// Fehlt dieses Teil in der jetzigen Ansicht? Nur mit neuer Oberfläche und nur, solange es nicht zurückgeholt ist.
    static func hides(_ item: Item, surfaceOn: Bool = NewSurface.isOn, defaults: UserDefaults = .standard) -> Bool {
        surfaceOn && !isOn(item, defaults: defaults)
    }

    /// Texte der Seite „Archiv“ (für Tests: alle in DE und EN vorhanden).
    static let keys: [String] = ["ww277.archive.title", "ww277.archive.lead"]
        + Item.allCases.flatMap { [$0.titleKey, $0.noteKey] }
}

/// WW-0277 (Video 10.12., B4/B6): vier Kacheln der Übersicht „Angebot prüfen und einstellen“, „Übergeben“, „Online“,
/// „Verkauft“. Teile, die in Wiederwert fertig sind und bei der Plattform noch eine Angabe brauchen, stehen jetzt unter
/// der ersten Kachel (dort macht man alle Angaben), nicht mehr unter „Übergeben“. Reine Logik, Ansicht `StackView`.
enum Video12Overview {
    /// Gilt die neue Einteilung? Nur mit neuer Oberfläche und solange das Archiv die alten Abschnitte nicht zurückholt.
    static func merges(surfaceOn: Bool = NewSurface.isOn, defaults: UserDefaults = .standard) -> Bool {
        Video12Archive.hides(.checkSections, surfaceOn: surfaceOn, defaults: defaults)
    }

    static let prepareKey = "ww277.tile.prepare"

    /// Ein Abschnitt „Angebot prüfen und einstellen“ aus „Angaben prüfen“ und „bei der Plattform ergänzen“ (in dieser
    /// Reihenfolge), davor; die übrigen Abschnitte bleiben, wie sie sind.
    static func merged(_ sections: [StackSection]) -> [StackSection] {
        let isPrepare: (StackSection) -> Bool = { $0.status == .toCheck || $0.atPlatform }
        let prepare = sections.filter(isPrepare).flatMap(\.items)
        let rest = sections.filter { !isPrepare($0) }
        guard !prepare.isEmpty else { return rest }
        return [StackSection(status: .toCheck, atPlatform: false, items: prepare, titleKey: prepareKey)] + rest
    }
}

/// WW-0277 (Video 10.12., E16): Zustand je Börse ganz oben im Profil, ehrlich. „Verbunden“ gibt es nur bei eBay mit echter
/// Verbindung (Anmeldung bei eBay selbst, `EbayConnectCard`); alle anderen gewählten Börsen heißen „Übergabe an die App“:
/// Wiederwert füllt die Anzeige aus und öffnet die App der Börse, abgeschickt wird dort. Keine Anmeldung mit Benutzername
/// und Passwort, keine fremden Passwörter, kein automatisches Einstellen (Grenze der Koordination). Der Schalter heißt
/// „Hier verkaufe ich“ und schreibt die gewählten Börsen der Einrichtung (`BoerseSetup.chosen`).
struct MarketStateRow: Identifiable, Equatable {
    enum State: Equatable {
        case connected
        case connectable
        case handOver
        case notChosen
    }

    let boerse: Boerse.ID
    let name: String
    let chosen: Bool
    let state: State

    var id: String { boerse.rawValue }

    var stateText: String {
        switch state {
        case .connected: return T("profile.boerse.connected")
        case .connectable: return T("profile.boerse.connectable")
        case .handOver: return T("ww277.market.handOver")
        case .notChosen: return T("ww277.market.notChosen")
        }
    }
}

enum MarketStates {
    /// Alle angebotenen Börsen in der Reihenfolge der Auswahl (zuerst die des Landes).
    static func rows(offered: [Boerse.ID], chosen: [Boerse.ID], ebay: EbayConnect.State) -> [MarketStateRow] {
        offered.map { id -> MarketStateRow in
            let isChosen = chosen.contains(id)
            let state: MarketStateRow.State
            if !isChosen {
                state = .notChosen
            } else if id == .ebay {
                switch ebay {
                case .connected: state = .connected
                case .disconnected: state = .connectable
                case .notAvailable: state = .handOver
                }
            } else {
                state = .handOver
            }
            return MarketStateRow(boerse: id, name: Boerse.find(id).name, chosen: isChosen, state: state)
        }
    }

    /// Schalter „Hier verkaufe ich“: Börse an- oder abwählen und die Einrichtung speichern. Die letzte gewählte Börse
    /// bleibt (wie „Fertig“ in der Einrichtung mindestens eine verlangt); dann ändert sich nichts.
    @discardableResult
    static func setChosen(_ id: Boerse.ID, _ on: Bool, defaults: UserDefaults = .standard,
                          country: BoerseCountry = .current) -> Bool {
        var setup = BoerseSetup.load(defaults: defaults, country: country)
        guard setup.chosen.contains(id) != on else { return false }
        setup.toggle(id)
        guard setup.canFinish else { return false }
        setup.save(defaults: defaults)
        return true
    }
}

/// WW-0277 (Video 10.12., E18): „Versandart“ als Unterpunkt von „Versand“ in „Börsen und Angaben“. Mit Versand gibt es
/// zwei Arten: „Nur Versand“ oder „Versand oder Abholung“ (die Versandart des Profils, `Selling.shippingKey`).
enum Video12Shipping {
    static let modes: [ShippingChoice] = [.ship, .both]

    /// Vorauswahl des Unterpunkts aus der gespeicherten Versandart; ohne „Nur Versand“ gilt „Versand oder Abholung“.
    static func mode(from stored: ShippingChoice) -> ShippingChoice { stored == .ship ? .ship : .both }
}
