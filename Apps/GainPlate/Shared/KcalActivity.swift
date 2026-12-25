import Foundation
#if canImport(ActivityKit)
import ActivityKit

/// GP-0132 (Inventar Nr. 94): Live-Aktivität „Noch offen heute“ für Sperrbildschirm und Dynamic Island.
/// Gehört zu App und Widget. Nur gerundete Tageswerte, keine Namen, keine Fotos; kein Netz (keine Push-Aktualisierung):
/// die App setzt die Werte selbst, wenn sich die Einträge ändern. Im Schutzfall startet sie nie.
struct KcalActivityAttributes: ActivityAttributes {
    struct ContentState: Codable, Hashable {
        /// Noch offen bis zum Tagesziel (nie unter 0).
        var remaining: Int
        var eaten: Int
        var target: Int
        /// Eiweiß heute gegessen, g.
        var protein: Int
    }
}
#endif

/// Rechnung ohne ActivityKit (für Tests und für beide Ziele).
enum KcalActivityValues {
    /// Gerundete Werte: noch offen, gegessen, Ziel, Eiweiß. Ziel 0 oder ungültig: `nil` (dann keine Live-Aktivität).
    static func make(eaten: Double, target: Double, protein: Double) -> (remaining: Int, eaten: Int, target: Int, protein: Int)? {
        guard target.isFinite, target > 0, eaten.isFinite, protein.isFinite else { return nil }
        let e = Int(max(eaten, 0).rounded())
        let t = Int(target.rounded())
        return (remaining: max(t - e, 0), eaten: e, target: t, protein: Int(max(protein, 0).rounded()))
    }
}
