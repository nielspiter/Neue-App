import SwiftUI
import SwiftData
import PhotoCore

/// Gemeinfreies Beispielfoto (Resources/DemoPhotos, Herkunft in LIZENZEN.md) mit Beispiel-Länge: immer als Beispiel beschriftet.
enum ExampleCatch {
    static let species = FishSpecies.pike
    static let lengthCm: Double = 78

    static var image: UIImage? {
        guard let url = Bundle.main.url(forResource: "demo-hecht", withExtension: "jpg") else { return nil }
        return UIImage(contentsOfFile: url.path)
    }
}

/// Erste Seite: ein echtes Ergebnis statt eines Versprechens. Beispielfang an der Wasserlinie, darunter in Ruhe, was mit den Daten geschieht.
struct WelcomeHero: View {
    var body: some View {
        VStack(alignment: .leading, spacing: 18) {
            CatchHero(image: ExampleCatch.image, photoHeight: 210, species: ExampleCatch.species, name: ExampleCatch.species.title,
                      length: ExampleCatch.lengthCm, minSize: 50, number: ExampleCatch.lengthCm.whole, unit: T("table.cm"),
                      label: T("hero.example"), details: [T("q.welcome.l1.detail")])
            VStack(alignment: .leading, spacing: 8) {
                Text(T("q.welcome.l2.detail"))
                Text(T("q.welcome.privacy"))
            }
            .font(FangStyle.text(.footnote))
            .foregroundStyle(FangStyle.sub)
            .fixedSize(horizontal: false, vertical: true)
            .padding(.horizontal, 24)
        }
        // Die Seite des Kerns hat 24 pt Rand, das Bild geht über die ganze Breite.
        .padding(.horizontal, -24)
        .padding(.top, -8)
    }
}

/// Bild der Bezahlseite: der eigene längste gemessene Fang, ohne einen solchen das beschriftete Beispiel.
/// Bewusst flach, damit beide Preise ohne Rollen zu sehen sind.
struct PaywallHero: View {
    @Query(sort: \Catch.date, order: .reverse) private var catches: [Catch]

    /// Längster Fang mit bestätigter Art und eigener Messung (reine Logik, getestet).
    nonisolated static func longest(_ catches: [Catch]) -> Catch? {
        catches.filter(\.countsAsRecord).max { $0.lengthCm < $1.lengthCm }
    }

    var body: some View {
        if let own = Self.longest(catches) {
            picture(image: FangPhoto.image(own.photo), species: own.fishSpecies, length: own.lengthCm,
                    title: T("hero.own", own.speciesName))
        } else {
            picture(image: ExampleCatch.image, species: ExampleCatch.species, length: ExampleCatch.lengthCm,
                    title: T("hero.example.named", ExampleCatch.species.title))
        }
    }

    private func picture(image: UIImage?, species: FishSpecies, length: Double, title: String) -> some View {
        let top = TapeMath.heroMax(length: length)
        return VStack(spacing: 0) {
            if let image {
                FangStyle.photoBackdrop
                    .frame(height: 130)
                    .overlay { Image(uiImage: image).resizable().scaledToFill() }
                    .clipped()
            } else {
                // Platz für den Schließen-Knopf, der sonst auf dem Band läge.
                FangStyle.paper.frame(height: 56)
            }
            MeasureTape(top: top, length: length, range: nil, minSize: 0)
            VStack(alignment: .leading, spacing: 8) {
                FishOnTape(species: species, length: length, top: top)
                HStack(alignment: .firstTextBaseline, spacing: 12) {
                    Text(title).lineLimit(2).minimumScaleFactor(0.8)
                    Spacer(minLength: 0)
                    Text(CatchInsights.cm(length).glued).monospacedDigit().lineLimit(1).fixedSize()
                }
                .font(FangStyle.text(.body, bold: true))
            }
            .foregroundStyle(FangStyle.onWater)
            .padding(.horizontal, FangStyle.gutter)
            .padding(.vertical, 12)
            .background(WaterFill())
        }
    }
}
