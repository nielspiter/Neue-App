import SwiftUI
import PhotoCore

/// GP-0372/GP-0373 (D10): das Markenzeichen „Teller“ groß oben auf der Bezahlseite: derselbe Teller wie auf „Heute“, mit zwei
/// Tellerfotos und dem Sollbereich am Rand. In der Mitte steht, dass es ein Beispiel ist. Keine Daten der Person und
/// keine Zahlen (die Seite kann auch im Schutzfall offen sein).
struct Z2PaywallHero: View {
    static let side: CGFloat = 200
    static let ringWidth: CGFloat = 34
    @Environment(\.dynamicTypeSize) private var typeSize
    /// Einmal geladen und einmal gerechnet, damit ein Neuzeichnen weder Bild noch Ring neu aufbaut.
    private static let example: (plate: Z2PlateDay, photos: [UUID: Data])? = exampleDay()
    private var style: SurfaceStyle { SurfaceStyle.current }

    static func examplePhoto(main: Bundle = .main) -> UIImage? {
        main.path(forResource: "demo-scan", ofType: "jpg").flatMap { UIImage(contentsOfFile: $0) }
    }

    /// Drei Mahlzeiten, ein Stück des Tages ist noch frei.
    static func examplePlate() -> Z2PlateDay? {
        let shares: [(kcal: Double, protein: Double)] = [(620, 32), (840, 45), (300, 18)]
        let portions: [Z2PlateDay.Portion] = shares.map { share in
            Z2PlateDay.Portion(id: UUID(), name: "", kcal: share.kcal, protein: share.protein)
        }
        return Z2PlateDay.make(portions: portions, shownEaten: 1760, goal: 2600, low: 2350, high: 2700)
    }

    /// Der Beispieltag mit Fotos auf den ersten beiden Stücken; das dritte zeigt, wie eine Mahlzeit ohne Foto aussieht.
    static func exampleDay(main: Bundle = .main) -> (plate: Z2PlateDay, photos: [UUID: Data])? {
        guard let plate = examplePlate() else { return nil }
        var photos: [UUID: Data] = [:]
        for (segment, name) in zip(plate.segments, ["demo-oats", "demo-chicken"]) {
            guard let path = main.path(forResource: name, ofType: "jpg"),
                  let data = FileManager.default.contents(atPath: path) else { continue }
            photos[segment.id] = data
        }
        return (plate, photos)
    }

    var body: some View {
        // Bei sehr großer Schrift kleiner und ohne Wort in der Mitte: Preis und Knopf gehen vor.
        let large: Bool = typeSize.isAccessibilitySize
        let side: CGFloat = large ? 120 : Self.side
        let ringWidth: CGFloat = large ? 22 : Self.ringWidth
        ZStack {
            if let example = Self.example {
                Z2PlateRing(plate: example.plate, side: side, ringWidth: ringWidth, photos: example.photos, photoSize: 16)
            }
            if !large {
                Text(T("gp373.example.day"))
                    .font(.subheadline)
                    .foregroundColor(style.secondaryText.color)
                    .multilineTextAlignment(.center)
                    .lineLimit(2)
                    .minimumScaleFactor(0.7)
                    .frame(width: side - 2 * ringWidth - style.spacing.l)
            }
        }
        .frame(width: side, height: side)
        .padding(Z2PlateRing.outset(side: side))
        .accessibilityHidden(true)
    }
}
