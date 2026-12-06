import Foundation

/// GP-0023 (D198, Stufe 2, Nr. 12): Herkunfts-Etikett je Suchtreffer. Rein rechnend, ohne Oberfläche.
/// Das Etikett sagt nur, woher die Werte eines Treffers kommen; es sagt nichts über Güte oder Gesundheit.
enum Z2SearchOrigin: String, CaseIterable, Equatable {
    /// Eintrag aus der Liste der Grundlebensmittel (Kennung beginnt mit `BasicFoods.idPrefix`).
    case basicFood
    /// Packungsprodukt aus der Datenbank (Strichcode als Kennung).
    case package
    /// Vom Nutzer selbst angelegte Werte (eigenes Lebensmittel oder Gericht).
    case ownValues
    /// Werte aus einer Schätzung (Foto oder Text, noch nicht bestätigt).
    case estimated

    /// Zuordnung für einen Produkt-Treffer anhand seiner Kennung.
    static func forProduct(id: String, isEstimate: Bool = false) -> Z2SearchOrigin {
        if isEstimate { return .estimated }
        return id.hasPrefix(BasicFoods.idPrefix) ? .basicFood : .package
    }

    /// Zuordnung für einen Treffer aus der eigenen Bibliothek.
    static func forOwn(isEstimate: Bool = false) -> Z2SearchOrigin {
        isEstimate ? .estimated : .ownValues
    }

    /// Textschlüssel des Etiketts.
    var textKey: String {
        switch self {
        case .basicFood: return "z2.origin.basic"
        case .package: return "z2.origin.package"
        case .ownValues: return "z2.origin.own"
        case .estimated: return "z2.origin.estimated"
        }
    }

    /// Das Etikett erscheint nur mit dem Schalter Stufe 2 (ab Werk aus).
    static func isShown(defaults: UserDefaults = .standard) -> Bool {
        defaults.bool(forKey: SurfaceStyle.stage2DefaultsKey)
    }
}
