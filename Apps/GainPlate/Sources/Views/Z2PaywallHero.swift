import SwiftUI
import PhotoCore

/// GP-0372 (D10): das Markenzeichen „Teller“ oben auf der Bezahlseite: ein Tellerfoto im Tellerrand mit drei Mahlzeiten und
/// Sollbereich, derselbe Ring wie auf „Heute“. Beispielbild und Beispielwerte, keine Daten der Person und keine Zahlen.
struct Z2PaywallHero: View {
    static let side: CGFloat = 104
    static let ringWidth: CGFloat = 14
    /// Einmal geladen und einmal gerechnet, damit ein Neuzeichnen weder Bild noch Ring neu aufbaut.
    private static let photo: UIImage? = examplePhoto()
    private static let plate: Z2PlateDay? = examplePlate()

    static func examplePhoto(main: Bundle = .main) -> UIImage? {
        main.path(forResource: "demo-scan", ofType: "jpg").flatMap { UIImage(contentsOfFile: $0) }
    }

    /// Drei Mahlzeiten, ein Stück des Tages ist noch frei.
    static func examplePlate() -> Z2PlateDay? {
        let shares: [(kcal: Double, protein: Double)] = [(620, 32), (840, 45), (540, 28)]
        let portions: [Z2PlateDay.Portion] = shares.map { share in
            Z2PlateDay.Portion(id: UUID(), name: "", kcal: share.kcal, protein: share.protein)
        }
        return Z2PlateDay.make(portions: portions, shownEaten: 2000, goal: 2600, low: 2350, high: 2700)
    }

    var body: some View {
        ZStack {
            if let photo = Self.photo {
                Image(uiImage: photo)
                    .resizable()
                    .scaledToFill()
                    .frame(width: Self.side - 2 * Self.ringWidth - 6, height: Self.side - 2 * Self.ringWidth - 6)
                    .clipShape(Circle())
            }
            if let plate = Self.plate {
                Z2PlateRing(plate: plate, side: Self.side, ringWidth: Self.ringWidth)
            }
        }
        .padding(Z2PlateRing.outset(side: Self.side))
        .accessibilityHidden(true)
    }
}
