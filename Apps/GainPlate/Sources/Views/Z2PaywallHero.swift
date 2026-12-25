import SwiftUI
import PhotoCore

/// GP-0374: der Teller von „Heute“ als Bild der Bezahlseite: ein Beispieltag mit vier Fotos und einem Stück ohne Foto, der Rand
/// ist grün. Keine Daten der Person und keine Zahlen (die Seite kann auch im Schutzfall offen sein). Bei Bedienungshilfen-
/// Schriftgrößen entfällt er: Preis, Bedingungen und Knopf gehen vor.
struct Z2PaywallHero: View {
    static let side: CGFloat = 171
    @Environment(\.dynamicTypeSize) private var typeSize
    /// Einmal geladen und einmal gerechnet, damit ein Neuzeichnen weder Bild noch Teller neu aufbaut.
    static let example: (plate: Z2PlateDay, photos: [UUID: UIImage])? = exampleDay()

    /// Das Foto, mit dem die App das Schätzen zeigt (Willkommen, Fotolauf).
    static func examplePhoto(main: Bundle = .main) -> UIImage? {
        main.path(forResource: "demo-scan", ofType: "jpg").flatMap { UIImage(contentsOfFile: $0) }
    }

    /// Mahlzeiten des Beispieltags: kcal und Foto (`nil` = ohne Foto, so sieht auch das aus).
    static let meals: [(kcal: Double, photo: String?)] = [(640, "demo-oats"), (390, "demo-toast"), (620, "demo-tofu"),
                                                          (200, nil), (940, "demo-pasta")]

    /// Ein ganzer Tag, der im Zielbereich endet.
    static func examplePlate() -> Z2PlateDay? {
        let portions: [Z2PlateDay.Portion] = meals.map { meal in
            Z2PlateDay.Portion(id: UUID(), name: "", kcal: meal.kcal, protein: 0)
        }
        let eaten: Double = meals.reduce(0) { $0 + $1.kcal }
        return Z2PlateDay.make(portions: portions, shownEaten: eaten, goal: 3_000, low: 2_740, high: 3_000)
    }

    static func exampleDay(main: Bundle = .main) -> (plate: Z2PlateDay, photos: [UUID: UIImage])? {
        guard let plate = examplePlate() else { return nil }
        var photos: [UUID: UIImage] = [:]
        for (segment, meal) in zip(plate.segments, meals) {
            guard let name = meal.photo, let path = main.path(forResource: name, ofType: "jpg"),
                  let image = UIImage(contentsOfFile: path) else { continue }
            photos[segment.id] = image
        }
        return (plate, photos)
    }

    var body: some View {
        if !typeSize.isAccessibilitySize, let example = Self.example {
            // So groß, wie der Kern Platz gibt (`PaywallView.briefFit`), höchstens 171.
            GeometryReader { area in
                Z2PlateRing(plate: example.plate, side: min(Self.side, area.size.width, area.size.height), photos: example.photos)
                    .frame(width: area.size.width, height: area.size.height)
            }
            .frame(idealHeight: Self.side, maxHeight: Self.side)
            .accessibilityHidden(true)
        }
    }
}
