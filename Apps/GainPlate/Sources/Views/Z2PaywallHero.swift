import SwiftUI
import PhotoCore

/// GP-0375: das Bild der Bezahlseite: links ein Essensfoto mit seiner Schätzung, rechts der Tagesteller, auf dem genau diese
/// Mahlzeit als herausgezogenes Stück liegt. Ein Beispieltag, keine Daten der Person. Im Schutzfall ohne die Zahl. Bei
/// Bedienungshilfen-Schriftgrößen entfällt das Bild: Preis, Bedingungen und Knopf gehen vor.
struct Z2PaywallHero: View {
    /// Maße des Bildes; der Kern gibt Höhe vor, das Bild wird als Ganzes kleiner.
    static let size = CGSize(width: 353, height: 250)
    static let plateSide: CGFloat = 224
    var showsNumbers: Bool = true
    @Environment(\.dynamicTypeSize) private var typeSize
    private var style: SurfaceStyle { SurfaceStyle.current }
    /// Einmal geladen und einmal gerechnet, damit ein Neuzeichnen weder Bild noch Teller neu aufbaut.
    static let example: (plate: Z2PlateDay, photos: [UUID: UIImage])? = exampleDay()
    static let photo: UIImage? = examplePhoto()
    /// Der volle Teller auf „Willkommen“.
    static let welcome: (plate: Z2PlateDay, photos: [UUID: UIImage])? = welcomeDay()

    /// Das Foto, mit dem die App das Schätzen zeigt (Bezahlseite, Fotolauf).
    static func examplePhoto(main: Bundle = .main) -> UIImage? {
        main.path(forResource: "demo-teller", ofType: "jpg").flatMap { UIImage(contentsOfFile: $0) }
    }

    /// Mahlzeiten des Beispieltags: kcal und Beispielbild von oben (GP-0385). Die letzte ist die fotografierte
    /// (`examplePhoto` zeigt dasselbe Gericht ganz, mit Teller).
    /// GP-0387: derselbe Tag wie auf „Heute“ mit denselben Werten, damit ein Gericht überall gleich breit ist.
    static let meals: [(kcal: Double, photo: String)] = [(530, "essen-oats"), (370, "essen-eggs"), (350, "essen-curry"),
                                                         (940, "essen-salmon"), (600, "essen-tofu")]

    /// Neue Gestaltung (`LookVariant.bold`): dieselben fünf Gerichte mit denselben Kalorien, so gereiht, dass das fotografierte
    /// (Lachs) unten in der Mitte des großen Tellers liegt.
    static let boldMeals: [(kcal: Double, photo: String)] = [(530, "essen-oats"), (600, "essen-tofu"), (940, "essen-salmon"),
                                                             (350, "essen-curry"), (370, "essen-eggs")]
    static let bold: (plate: Z2PlateDay, photos: [UUID: UIImage])? = boldDay()

    static func boldPlate() -> Z2PlateDay? { plate(boldMeals, low: 2_740, high: 3_000) }

    static func boldDay(main: Bundle = .main) -> (plate: Z2PlateDay, photos: [UUID: UIImage])? {
        boldPlate().map { (plate: $0, photos: pictures(of: $0, meals: boldMeals, main: main)) }
    }

    /// „Willkommen“: vier Gerichte mit denselben Kalorien wie überall. Sie füllen den Teller ganz, ohne Lücke bis zum Rand des Bereichs.
    static let welcomeMeals: [(kcal: Double, photo: String)] = [(530, "essen-oats"), (940, "essen-salmon"), (350, "essen-curry"),
                                                                (600, "essen-tofu")]

    /// Der Zielbereich endet genau dort, wo dieser Beispieltag endet: Der Teller ist voll, der Rand grün.
    static func welcomePlate() -> Z2PlateDay? {
        let eaten: Double = total(welcomeMeals)
        return plate(welcomeMeals, low: eaten - 260, high: eaten)
    }

    static func welcomeDay(main: Bundle = .main) -> (plate: Z2PlateDay, photos: [UUID: UIImage])? {
        welcomePlate().map { (plate: $0, photos: pictures(of: $0, meals: welcomeMeals, main: main)) }
    }

    /// Ein ganzer Tag im Zielbereich (2.790 von 2.740 bis 3.000 kcal): Der Rand ist grün.
    static func examplePlate() -> Z2PlateDay? { plate(meals, low: 2_740, high: 3_000) }

    private static func total(_ meals: [(kcal: Double, photo: String)]) -> Double { meals.reduce(0) { $0 + $1.kcal } }

    private static func plate(_ meals: [(kcal: Double, photo: String)], low: Double, high: Double) -> Z2PlateDay? {
        let portions: [Z2PlateDay.Portion] = meals.map { meal in
            Z2PlateDay.Portion(id: UUID(), name: "", kcal: meal.kcal, protein: 0)
        }
        return Z2PlateDay.make(portions: portions, shownEaten: total(meals), goal: high, low: low, high: high)
    }

    static func exampleDay(main: Bundle = .main) -> (plate: Z2PlateDay, photos: [UUID: UIImage])? {
        examplePlate().map { (plate: $0, photos: pictures(of: $0, meals: meals, main: main)) }
    }

    private static func pictures(of plate: Z2PlateDay, meals: [(kcal: Double, photo: String)], main: Bundle) -> [UUID: UIImage] {
        var photos: [UUID: UIImage] = [:]
        for (segment, meal) in zip(plate.segments, meals) {
            guard let path = main.path(forResource: meal.photo, ofType: "jpg"), let image = UIImage(contentsOfFile: path) else { continue }
            photos[segment.id] = image
        }
        return photos
    }

    var body: some View {
        if !typeSize.isAccessibilitySize, let example = Self.example {
            GeometryReader { area in
                let scale: CGFloat = min(area.size.width / Self.size.width, area.size.height / Self.size.height, 1)
                picture(example)
                    .frame(width: Self.size.width, height: Self.size.height)
                    .scaleEffect(max(scale, 0.1))
                    .frame(width: area.size.width, height: area.size.height)
            }
            .frame(idealHeight: Self.size.height, maxHeight: Self.size.height)
            .accessibilityHidden(true)
        }
    }

    private func picture(_ example: (plate: Z2PlateDay, photos: [UUID: UIImage])) -> some View {
        ZStack(alignment: .topLeading) {
            if let photo = Self.photo {
                Image(uiImage: photo)
                    .resizable()
                    .scaledToFill()
                    .frame(width: 164, height: 182)
                    .clipShape(RoundedRectangle(cornerRadius: style.cardRadius, style: .continuous))
                    .shadow(color: Z2PlateTone.shade.color.opacity(0.16), radius: 12, x: 0, y: 10)
                    .offset(y: 66)
            }
            Z2PlateRing(plate: example.plate, side: Self.plateSide, photos: example.photos,
                        pulled: example.plate.segments.last?.id, pullDistance: 27)
                .offset(x: Self.size.width - Self.plateSide, y: 24)
            if showsNumbers {
                Text(ApproxDisplay.kcalText(Self.meals.last?.kcal ?? 0))
                    .font(.callout.weight(.semibold))
                    .dynamicTypeSize(.large) // Teil des Bildes, wächst mit ihm
                    .foregroundColor(style.primaryText.color)
                    .padding(.horizontal, style.spacing.m)
                    .frame(height: 32)
                    .background(style.card.color, in: Capsule())
                    .offset(x: 10, y: 206)
            }
        }
        .frame(width: Self.size.width, height: Self.size.height, alignment: .topLeading)
    }
}
