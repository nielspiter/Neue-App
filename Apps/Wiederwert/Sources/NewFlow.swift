import Foundation
import PhotoCore

/// WW-0210 (Inhaber-Video 9.12.2026; Wiederwert-Strang 23:05): Schalter für die neuen Ansichten des Ablaufs (Startseite mit
/// Zahlen und Schrittliste, Börsen im Profil, Zuordnung). Ab Werk überall AUS (auch in TestFlight), bis der Inhaber unter
/// den Entwürfen gewählt hat; für Nutzer ändert sich bis dahin nichts. Nur zusammen mit der neuen Oberfläche.
/// Einschalten in Entwicklungs- und Nachweis-Läufen: Startargument `-newFlow YES`.
enum NewFlow {
    static let defaultsKey = "newFlow"

    static var isOn: Bool { enabled(defaults: .standard, surfaceOn: NewSurface.isOn) }

    /// Eigener Name statt der isOn-Form mit Speicher-Angabe: Die Freigabe-Probe WW-0057 erlaubt diese nur für NewSurface.
    static func enabled(defaults: UserDefaults, surfaceOn: Bool) -> Bool {
        surfaceOn && defaults.bool(forKey: defaultsKey)
    }
}

/// Texte und Zahlen der Startseite (dünne Ansicht `StartOverviewCard`, Logik hier und testbar).
enum StartNumbers {
    struct Tile: Identifiable, Equatable {
        let id: String
        let count: String
        let label: String
        /// Wert aus eigenen Preisen bzw. Erlösen; `nil` = keiner (oder Preise ausgeblendet).
        let value: String?
    }

    /// WW-0261 (Q3, nur mit `PreviewFlag.earnings`): `soldValueAlways` zeigt den Wert der Kachel „Verkauft“ auch bei
    /// ausgeschalteter Preis-Orientierung; der Erlös ist deine eigene Angabe, keine Orientierung (wie auf der Einnahmen-Seite).
    static func tiles(_ overview: StandOverview, currency: String, showValues: Bool, soldValueAlways: Bool = false) -> [Tile] {
        let rows: [(String, StandOverview.Bucket)] = [("prepared", overview.prepared), ("handedOver", overview.handedOver),
                                                      ("online", overview.online), ("sold", overview.sold)]
        return rows.map { key, bucket in
            let soldAlways = soldValueAlways && key == "sold"
            let shows = showValues || soldAlways
            // Mit dem Schalter dieselbe Rundung wie die Einnahmen-Seite (mit Cent, `EarningsOne.money`).
            let text = soldAlways ? EarningsOne.money(bucket.value, code: currency) : Money.format(bucket.value, currency: currency)
            return Tile(id: key, count: String(bucket.count), label: T("flow.stand.\(key)"),
                        value: shows && bucket.value > 0 ? text : nil)
        }
    }

    /// WW-0267 (Soll-Video A3: Übersicht mit Zahlen und Werten): Im neuen Ablauf zeigen die Kacheln ihre Werte auch ohne
    /// Preis-Orientierung. Die Werte sind eigene Angaben (bestätigter Preis × Stück, Erlös), keine Schätzung.
    static func valuesOn(showPrice: Bool, newFlow: Bool = NewFlow.isOn) -> Bool { showPrice || newFlow }

    static func key(_ step: FlowStep) -> String {
        switch step {
        case .photos: return "photos"
        case .collect: return "collect"
        case .assign: return "assign"
        case .check: return "check"
        case .handOver: return "handOver"
        }
    }

    static func title(_ step: FlowStep) -> String { T("flow.step.\(key(step)).title") }
    static func action(_ step: FlowStep) -> String { T("flow.step.\(key(step)).action") }

    /// WW-0250: Ein Satz je Schritt, was dort geschieht (Einstieg); steht beim Schritt, der dran ist, über der Zahl.
    static func explanation(_ step: FlowStep) -> String { T("flow.step.\(key(step)).explain") }

    /// Zeile unter dem Titel: offene Zahl, wenn es eine gibt, sonst die Erklärung. Keine Zahl, die die App nicht kennt.
    static func detail(_ step: FlowStep, counts: FlowCounts) -> String {
        switch step {
        case .photos: return T("flow.step.photos.detail")
        case .collect:
            return counts.pendingPhotos > 0 ? T("flow.step.collect.pending", counts.pendingPhotos) : T("flow.step.collect.count", counts.items)
        case .assign: return counts.unassigned > 0 ? T("flow.step.assign.open", counts.unassigned) : T("flow.step.assign.detail")
        case .check: return counts.toCheck > 0 ? T("flow.step.check.open", counts.toCheck) : T("flow.step.check.detail")
        case .handOver: return counts.toHandOver > 0 ? T("flow.step.handOver.open", counts.toHandOver) : T("flow.step.handOver.detail")
        }
    }
}
