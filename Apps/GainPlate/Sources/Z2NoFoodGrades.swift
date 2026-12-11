import Foundation

/// GP-0211 (Masterplan Nr. 1, E10 „keine Noten fürs Essen“; Auslegungsfrage an den Inhaber, Sammelfrage des
/// Koordinators): Schalter für den Nutri-Score (A bis E, von Open Food Facts) im Mengen-Blatt und als Abzeichen in
/// Trefferzeilen. **Ab Werk aus** (`enabled = false`): der Nutri-Score bleibt wie bisher sichtbar. Sagt der Inhaber
/// „unter E10“, wird `enabled` auf `true` gesetzt; dann entfällt er nur in Stufe 2, Stufe 1 bleibt unverändert. Der
/// Knopf „Bei Open Food Facts ergänzen“ bleibt immer.
enum Z2NoFoodGrades {
    static let enabled = false

    /// Nutri-Score ausblenden? Nur in Stufe 2 und nur, wenn die Regel an ist.
    static func hides(stage2: Bool, enabled: Bool = Z2NoFoodGrades.enabled) -> Bool { enabled && stage2 }

    /// Stufe 2 nur über `SurfaceStyle.isStage2(defaults:)`, nie den Schlüssel roh.
    static func hidesNow(defaults: UserDefaults = .standard) -> Bool {
        hides(stage2: SurfaceStyle.isStage2(defaults: defaults))
    }

    /// Der Buchstabe, wie er gezeigt wird: nil, wenn ausgeblendet oder nicht vorhanden.
    static func shown(_ grade: String?, hidden: Bool = Z2NoFoodGrades.hidesNow()) -> String? { hidden ? nil : grade }
}
