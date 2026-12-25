import SwiftUI
import UIKit
import PhotoCore

/// Beispielfang für Begrüßung und Bezahlseite: ein gemeinfreies Foto, freigestellt (Herkunft in LIZENZEN.md). Immer als Beispiel beschriftet.
enum ExampleCatch {
    static let species = FishSpecies.perch
    static let lengthCm: Double = 36
    static let range: ClosedRange<Double> = 34...38

    static var picture: FishPicture {
        UIImage(named: "beispiel-barsch").map { .cutout($0) } ?? .drawing(.of(species))
    }
}

/// Erste Seite: ein Ergebnis statt eines Versprechens. Der Beispielfang liegt am Lineal, darunter steht in Ruhe, was mit den Daten geschieht.
struct WelcomeHero: View {
    /// Seitenrand der Seite im Kern.
    private static let margin: CGFloat = 24

    var body: some View {
        VStack(alignment: .leading, spacing: 18) {
            VStack(alignment: .leading, spacing: 12) {
                FishAtTape(picture: ExampleCatch.picture, length: ExampleCatch.lengthCm, range: ExampleCatch.range)
                    // Das Lineal beginnt am Textrand des Kerns, seine Kante läuft weiter bis an den Bildschirmrand.
                    .background(alignment: .top) {
                        Rectangle().fill(FangStyle.hairline)
                            .frame(height: 1)
                            .padding(.horizontal, FangStyle.gutter - Self.margin)
                            .offset(y: MeasureTape.height - 1)
                    }
                HStack(alignment: .firstTextBaseline, spacing: 12) {
                    Text(T("hero.example.named", ExampleCatch.species.title)).lineLimit(2).minimumScaleFactor(0.8)
                    Spacer(minLength: 0)
                    Text(CatchTable.lengthText(lengthCm: ExampleCatch.lengthCm, measured: false)).lineLimit(1).fixedSize()
                }
                .font(FangStyle.font(17, .semibold))
                .foregroundStyle(FangStyle.ink)
                .padding(.horizontal, FangStyle.gutter)
            }
            .accessibilityElement(children: .combine)
            Text(T("q.welcome.privacy"))
                .font(FangStyle.font(13))
                .foregroundStyle(FangStyle.sub)
                .fixedSize(horizontal: false, vertical: true)
                .padding(.horizontal, FangStyle.gutter)
        }
        // Null des Lineals, Fisch und Worte liegen so genau auf dem Rand von Titel und Knopf.
        .padding(.horizontal, -FangStyle.gutter)
        .padding(.top, -8)
    }
}
