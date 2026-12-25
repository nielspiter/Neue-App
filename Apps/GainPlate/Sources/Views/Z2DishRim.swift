import SwiftUI

/// GP-0382: zurzeit nirgends eingebaut. Die Ringe brauchten einen Erklärsatz, „Mahlzeiten“ zeigt wieder nur das große Foto.
/// GP-0381: Der heutige Teller am einzelnen Gericht (Reiter „Mahlzeiten“). Um das Foto läuft der Rand des Tages:
/// grau, was schon gegessen ist, blau, was dieses Gericht dazubringt, orange, was davon hinter dem Zielbereich läge.
/// Dieselbe Rechnung wie der große Teller (`Z2PlateDay.make`); nur dort, wo Zahlen gezeigt werden.
struct Z2DishRim: View {
    /// Bögen als Anteile des Umfangs (0 = oben, im Uhrzeigersinn).
    struct Arcs: Equatable {
        var eaten: ClosedRange<Double>?
        var dish: ClosedRange<Double>?
        var over: ClosedRange<Double>?
    }

    let name: String
    var data: Data? = nil
    let arcs: Arcs
    /// Außenmaß wie `Z2FoodImage`, damit die Zeilen gleich hoch bleiben.
    var side: CGFloat = 56
    private var style: SurfaceStyle { SurfaceStyle.current }

    /// `nil`: nichts zu zeigen (kein Ziel oder ein Gericht ohne Kalorien).
    static func arcs(eaten: Double, dish: Double, goal: Double, low: Double?, high: Double?) -> Arcs? {
        guard dish > 0, dish.isFinite, eaten.isFinite else { return nil }
        let before: Double = max(eaten, 0)
        let new = Z2PlateDay.Portion(id: UUID(), name: "", kcal: dish, protein: 0)
        let old = Z2PlateDay.Portion(id: UUID(), name: "", kcal: before, protein: 0)
        guard let plate = Z2PlateDay.make(portions: [old, new], shownEaten: before + dish, goal: goal, low: low, high: high),
              let piece = plate.segments.last else { return nil }
        let border: Double = plate.bandEnd ?? 1
        var out = Arcs()
        if piece.start > 0 { out.eaten = 0...piece.start }
        if piece.start < border { out.dish = piece.start...min(piece.end, border) }
        if piece.end > border { out.over = max(piece.start, border)...piece.end }
        return out
    }

    var body: some View {
        let width: CGFloat = side * 0.075
        return ZStack {
            Circle().inset(by: width / 2).stroke(Z2PlateTone.track.color, lineWidth: width)
            arc(arcs.eaten, Z2PlateTone.open.color, width)
            arc(arcs.dish, style.accentTint.color, width)
            arc(arcs.over, Z2PlateTone.over.color, width)
            Z2FoodImage(data: data, name: name, side: side - width * 4)
        }
        .frame(width: side, height: side)
        .accessibilityHidden(true)
    }

    @ViewBuilder private func arc(_ part: ClosedRange<Double>?, _ color: Color, _ width: CGFloat) -> some View {
        if let part {
            // Eine schmale Fuge, damit zwei Bögen nicht ineinanderlaufen; ein kleines Stück bleibt trotzdem sichtbar.
            let gap: Double = min(0.008, (part.upperBound - part.lowerBound) / 4)
            Circle()
                .inset(by: width / 2)
                .trim(from: CGFloat(part.lowerBound + gap), to: CGFloat(part.upperBound - gap))
                .stroke(color, lineWidth: width)
                // Ein Kreis beginnt rechts, der Teller oben.
                .rotationEffect(.degrees(-90))
        }
    }
}
