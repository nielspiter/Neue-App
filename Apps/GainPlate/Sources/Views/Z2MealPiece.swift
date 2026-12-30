import SwiftUI
import UIKit

/// GP-0383: Ein Gericht als Stück des Tagestellers (Reiter „Mahlzeiten“): sein Foto auf dem Winkel, den es heute auf dem Teller
/// einnähme. Ein breiteres Stück hat mehr Kalorien. Alle Stücke haben denselben Radius; nur sehr große (über etwa ein Viertel
/// Teller) werden kürzer, damit sie nicht in den Namen ragen. Nur, wo Zahlen gezeigt werden.
struct Z2MealPiece: View {
    var data: Data? = nil
    let name: String
    /// Anteil am ganzen Teller (`turn(kcal:goal:)`).
    let turn: Double
    /// Bedienungshilfen-Größen: kleiner, damit der Name seinen Platz behält.
    var isCompact: Bool = false
    private var radius: CGFloat { Self.radius(turn: turn, isCompact: isCompact) }
    /// Gleich breite Spalte für alle Stücke, damit die Namen untereinander stehen. Große ragen ein wenig hinaus.
    private var column: CGFloat { Self.column(isCompact: isCompact) }
    static func column(isCompact: Bool) -> CGFloat { isCompact ? 64 : 80 }
    /// Abstand der Spalte zum Namen und Luft über und unter dem Stück.
    static let textGap: CGFloat = 16
    static let lineGap: CGFloat = 4

    /// So lang ist das Stück: höchstens so, dass es nicht breiter als die Spalte und ein kleiner Überstand wird.
    static func radius(turn: Double, isCompact: Bool) -> CGFloat {
        let full: CGFloat = isCompact ? 42 : 68
        let widest: CGFloat = isCompact ? 72 : 96
        let half: Double = min(max(turn, 0), 0.5) * .pi
        return min(full, widest / (2 * CGFloat(max(sin(half), 0.02))))
    }

    /// Sehr kleine Gerichte bleiben sichtbar, mehr als ein halber Teller passt nicht in die Zeile.
    static let limits: ClosedRange<Double> = 0.04...0.5

    /// `nil`: ohne Kalorien oder Ziel gibt es kein Stück.
    static func turn(kcal: Double, goal: Double) -> Double? {
        guard kcal > 0, kcal.isFinite, goal > 0, goal.isFinite else { return nil }
        return min(max(kcal / goal, limits.lowerBound), limits.upperBound)
    }

    var body: some View {
        let form = Z2PlatePiece(start: -turn / 2, end: turn / 2)
        return ZStack {
            form.fill(Z2PlateTone.edge.color)
                .overlay(form.stroke(Z2PlateTone.edge.color, style: StrokeStyle(lineWidth: 3, lineJoin: .round)))
                .shadow(color: Z2PlateTone.shade.color.opacity(0.18), radius: 3, x: 0, y: 2)
            form.fill(Z2PlateTone.piece.color)
            content.clipShape(form)
        }
        .frame(width: radius * 2, height: radius * 2)
        // Das Stück liegt in der oberen Hälfte des Kreises, die Spitze in seiner Mitte.
        .frame(width: column, height: radius, alignment: .top)
        .allowsHitTesting(false)
        .accessibilityHidden(true)
    }

    @ViewBuilder private var content: some View {
        if let data, let image = UIImage(data: data) {
            let fit = Z2PlateDay.fit(degrees: turn * 360)
            let edge: CGFloat = radius * CGFloat(fit.half) * 2 * 1.03
            let zoomed: CGFloat = edge * Z2PlateImages.zoom(image.size)
            Image(uiImage: image)
                .resizable()
                .scaledToFill()
                .frame(width: zoomed, height: zoomed)
                .frame(width: edge, height: edge)
                .clipped()
                .position(x: radius, y: radius - radius * CGFloat(fit.distance))
                .frame(width: radius * 2, height: radius * 2)
        } else {
            Text(verbatim: turn < 0.08 ? "" : Z2FoodImage.initial(name))
                .font(.system(size: radius * 0.36, weight: .medium))
                .foregroundColor(SurfaceStyle.current.primaryText.color)
                .position(x: radius, y: radius * 0.34)
                .frame(width: radius * 2, height: radius * 2)
        }
    }
}

/// GP-0383: der Teller von heute aus den eingetragenen Mahlzeiten, für „Mahlzeiten“ und „Profil“. Nur, wo Zahlen gezeigt werden.
enum Z2TodayPlate {
    static func make(_ meals: [Meal], goal: Double, range: Z2TargetRange.Range?) -> Z2PlateDay? {
        let portions: [Z2PlateDay.Portion] = meals.sorted { $0.date < $1.date }.map { meal in
            Z2PlateDay.Portion(id: meal.id, name: meal.name, kcal: meal.kcal, protein: meal.protein)
        }
        return Z2PlateDay.make(portions: portions, shownEaten: meals.totals.kcal, goal: goal, low: range?.low, high: range?.high)
    }

    static func photos(_ meals: [Meal]) -> [UUID: UIImage] {
        var out: [UUID: UIImage] = [:]
        for meal in meals {
            if let image = Z2PlateImages.mini(id: meal.id, load: { meal.photo }) { out[meal.id] = image }
        }
        return out
    }
}
