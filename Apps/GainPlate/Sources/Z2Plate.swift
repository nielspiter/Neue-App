import SwiftUI

/// GP-0051 (D221, Stufe-2-Nr. 5): „Teller“ statt Ring auf der ersten Heute-Karte (Vorschlag, erst Bildpaar).
/// Eigenes Test-Startargument `-z2Plate YES` (Schlüssel `z2Plate`), ab Werk AUS, auch in TestFlight, und nicht an den
/// Stufe-2-Ab-Werk-Wert gekoppelt: nur das Startargument schaltet. Kein Umschalten für Nutzer. Ohne Argument bleibt der
/// Ring, Stufe 1 unverändert. Im Schutzfall gibt es die Karte mit Zahlen nicht (ruhige Karte), also auch keinen Teller.
enum Z2Plate {
    static let defaultsKey = "z2Plate"

    /// Ein/Aus: nur wenn Stufe 2 aktiv ist UND das Startargument gesetzt ist.
    static func isOn(defaults: UserDefaults = .standard, fallback: Bool = SurfaceStyle.stage2Default) -> Bool {
        SurfaceStyle.current(defaults: defaults, fallback: fallback) == SurfaceStyle.stage2
            && defaults.bool(forKey: defaultsKey)
    }

    /// Anteile der drei Nährwerte am Teller in Prozent (Reihenfolge Eiweiß, Kohlenhydrate, Fett), gewichtet nach Energie
    /// (4, 4, 9 kcal je Gramm). Summe 100, außer es ist nichts gegessen oder unbekannt: dann alle 0 (leerer Teller).
    /// Negative, unendliche und ungültige Werte zählen als 0.
    static func shares(protein: Double, carbs: Double, fat: Double) -> [Double] {
        func clean(_ v: Double) -> Double { v.isFinite ? max(v, 0) : 0 }
        let energy: [Double] = [clean(protein) * 4, clean(carbs) * 4, clean(fat) * 9]
        let total: Double = energy.reduce(0, +)
        guard total.isFinite, total > 0 else { return [0, 0, 0] }
        return energy.map { $0 / total * 100 }
    }
}

/// Teller: Scheibe in drei Anteilen (Farben der Nährwerte) mit hellem Rand. Reine Zeichnung, für Vorlesen versteckt
/// (wie der Ring; der Knopf darum trägt die Beschriftung).
struct Z2PlateView: View {
    let shares: [Double]
    var size: CGFloat = 84
    private var style: SurfaceStyle { SurfaceStyle.current }

    var body: some View {
        let macros: [SurfaceMacro] = [.protein, .carbs, .fat]
        let total: Double = shares.reduce(0, +)
        ZStack {
            Circle().fill(style.cardBorder.color.opacity(0.35))
            if total > 0 {
                ForEach(0..<min(macros.count, shares.count), id: \.self) { i in
                    let start: Double = shares[0..<i].reduce(0, +) / total
                    let end: Double = start + shares[i] / total
                    Circle()
                        .inset(by: 7)
                        .trim(from: CGFloat(start), to: CGFloat(end))
                        .stroke(style.accent(for: macros[i]).color, style: StrokeStyle(lineWidth: 14, lineCap: .butt))
                        .rotationEffect(.degrees(-90))
                }
            }
            Circle().stroke(style.cardBorder.color, lineWidth: 3)
        }
        .frame(width: size, height: size)
        .accessibilityHidden(true)
    }
}
