import Foundation
import PhotoCore

/// Paket WW-0079 (Niels' Test-Video 7.12., nur mit `NewSurface.isOn`): Nach dem Foto steht mehr schon fest, und der feste
/// Knopf führt sichtbar weiter. Reine Regeln ohne Oberfläche, damit Tests sie ohne Bildschirm prüfen.
enum ResultPreselect {
    /// Paketgröße vorauswählen (Video 04:42): nur, solange keine gewählt ist und es einen Vorschlag aus Art und Größe gibt.
    static func parcel(current: ShippingSelection, suggestion: ParcelSize, surfaceOn: Bool) -> ShippingSelection {
        guard surfaceOn, current.size == .unset, suggestion != .unset else { return current }
        var selection = current
        selection.size = suggestion
        return selection
    }

    /// Preis vorauswählen (Video 03:34 und Nachtrag 17:05): die Mitte der groben Orientierung, solange noch nichts gewählt
    /// ist, der Preis-Schritt sichtbar ist und die Auswertung brauchbar ist. Bleibt mit „Ändern“ jederzeit änderbar; die
    /// Seite sagt dazu, dass der Preis vorgewählt ist (`result.price.preselected`).
    /// WW-0097: mit Preis-Vorliebe aus der Einrichtung (etwas günstiger / Mitte der Orientierung / etwas teurer).
    static func price(decision: PriceDecision?, analysis: ResaleAnalysis, showPrice: Bool, surfaceOn: Bool,
                      preference: PricePreference = .same) -> PriceDecision? {
        guard surfaceOn, showPrice, decision == nil, analysis.isUsable else { return decision }
        guard var picked = PriceStep.chooseOrientation(analysis) else { return decision }
        picked.askingPrice = preference.applied(to: picked.askingPrice)
        return picked
    }

    /// WW-0102 (Messlatte Nr. 37, A12): Ein vorgewählter Preis ist ein Vorschlag, keine Bestätigung. Solange der Verkäufer
    /// nichts getan hat (weder gewählt noch geändert noch weitergegeben), wird er am Teil als ungeprüft gemerkt: Das Teil
    /// bleibt „Preis offen“ und zählt in keiner Summe. Erst ein eigener Schritt macht daraus die bewusste Wahl.
    static func stored(_ decision: PriceDecision, preselected: Bool) -> PriceDecision {
        guard preselected, decision.origin == .chosen else { return decision }
        var open = decision
        open.origin = .orientation
        return open
    }

    /// WW-0118 (Neubewertung Lücke 2, Nr. 37): Solange der Preis nur vorgewählt ist, sagt die Zeile über dem festen Knopf,
    /// dass der Tipp ihn bestätigt, mit Betrag. `nil` = keine Zeile.
    static func confirmLine(preselected: Bool, surfaceOn: Bool, decision: PriceDecision?, currency: String) -> String? {
        guard surfaceOn, preselected, let decision, decision.hasPrice else { return nil }
        return T("result.price.confirmOnHandover", Money.format(decision.askingPrice, currency: currency))
    }

    /// WW-0134: Nach der ersten Börsen-Einrichtung: Ist der Preis noch nur vorgewählt, neu vorwählen mit der Vorliebe
    /// von gerade eben. Eine eigene Wahl bleibt unangetastet.
    static func reapplied(_ decision: PriceDecision?, preselected: Bool, analysis: ResaleAnalysis, showPrice: Bool,
                          surfaceOn: Bool, preference: PricePreference) -> PriceDecision? {
        guard preselected else { return decision }
        return price(decision: nil, analysis: analysis, showPrice: showPrice, surfaceOn: surfaceOn, preference: preference) ?? decision
    }

    /// WW-0119 (Neubewertung Lücke 3, Nr. 38): Der Satz zum vorgewählten Preis nennt die Vorliebe, die ihn verschoben hat.
    static func labelKey(_ preference: PricePreference) -> String {
        switch preference {
        case .same: return "result.price.preselected"
        case .lower: return "result.price.preselected.lower"
        case .higher: return "result.price.preselected.higher"
        }
    }

    /// Wohin der feste Knopf „Inserat weitergeben“ führt.
    enum Target: Equatable {
        /// Zur Karte „Bei den Börsen einstellen“ auf derselben Seite (Assistent je gewählter Börse).
        case boersen
        /// Wie bisher: Vorschau mit Teilen.
        case preview
    }

    /// Nachtrag 17:05: Sind Börsen gewählt, führt der Tipp zum Assistenten mit diesen Börsen statt nur zum Teilen-Blatt.
    static func target(surfaceOn: Bool, chosen: [Boerse.ID], usable: Bool) -> Target {
        surfaceOn && usable && !chosen.isEmpty ? .boersen : .preview
    }
}
