import Foundation

/// F13-ganz-weg (Masterplan Nr. 1, E10 „keine Vitaminlisten“): Niels hat „ganz weg“ gewählt. In Stufe 2 zeigt auch das
/// Detail eines Lebensmittels keine Vitamine und Mineralstoffe mehr (nur Kalorien, Makros und die übrigen Nährwerte).
/// Die alte Oberfläche bleibt unverändert. Werte bleiben in den Daten (Export, Sicherung), nichts wird gelöscht.
enum Z2Vitamins {
    static let showsInFoodDetail = false
}
