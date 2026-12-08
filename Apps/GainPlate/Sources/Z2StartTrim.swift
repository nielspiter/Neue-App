import Foundation

/// GP-0196 (GainPlate · Masterplan Nr. 1, E4 „Einstieg etwas kürzer“; Messlatte A18): In Stufe 2 entfallen drei
/// Fragebogen-Seiten, deren Antworten nichts bewirken: „Wie bist du auf GainPlate gekommen?“ (GP-0120), „Andere Apps“
/// und „Hindernisse“ (GP-0114). Sie ändern weder Plan noch Anzeige und werden nirgends gelesen. Die Seiten bleiben im
/// Code (Regel abschaltbar über `enabled`), alte Oberfläche und Stufe 1 unverändert. GP-0202: auch „Wünsche“ entfällt;
/// die Antwort wird nur unter „Meine Angaben“ zurückgezeigt und lässt sich dort freiwillig ausfüllen. Ernährungsform
/// bleibt, weil die Suche sie nutzt.
enum Z2StartTrim {
    static let enabled = true

    /// Seite ausblenden? Nur in Stufe 2 und nur, solange die Regel an ist.
    static func hides(stage2: Bool, enabled: Bool = Z2StartTrim.enabled) -> Bool { enabled && stage2 }

    /// Für die Fragebogen-Liste: Stufe 2 nur über `SurfaceStyle.isStage2(defaults:)`, nie den Schlüssel roh.
    static func hidesNow(defaults: UserDefaults = .standard) -> Bool { hides(stage2: SurfaceStyle.isStage2(defaults: defaults)) }

    /// Seiten, die in Stufe 2 entfallen.
    static let pageIDs: [String] = [Z2StartExtras.sourceID, NewQuestionnaire.otherAppsID, NewQuestionnaire.hurdlesID,
                                    NewQuestionnaire.wishesID]
}
