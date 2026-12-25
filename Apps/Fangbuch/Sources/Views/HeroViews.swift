import SwiftUI
import UIKit
import PhotoCore

/// Beispielfang für Begrüßung und Bezahlseite: ein gemeinfreies Foto, freigestellt (Herkunft in LIZENZEN.md). Immer als Beispiel beschriftet.
enum ExampleCatch {
    static let species = FishSpecies.perch
    static let info = LengthInfo.estimated(low: 34, mid: 36, high: 38)

    static var picture: FishPicture {
        UIImage(named: "beispiel-barsch").map { .cutout($0) } ?? .drawing(.of(species))
    }
}

/// Worte neben dem Beispiel: Art, „Beispiel“, die Spanne und woher sie kommt. Auf Begrüßung und Bezahlseite gleich.
struct ExampleWords: View {
    let name: String
    var note: String? = T("hero.example")
    let info: LengthInfo

    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            Text(name).font(FangStyle.font(22, .semibold)).foregroundStyle(FangStyle.ink).wholeWords(name)
            if let note { Text(note).font(FangStyle.font(15)).foregroundStyle(FangStyle.sub) }
            Spacer(minLength: 12)
            BigNumber(number: LengthLabel(info).number, unit: T("table.cm"), size: 44)
            Text(T("hero.length"))
                .font(FangStyle.font(15))
                .foregroundStyle(FangStyle.sub)
                .fixedSize(horizontal: false, vertical: true)
        }
        .padding(.top, 14)
    }
}

/// Erste Seite: ein Ergebnis statt eines Versprechens. Der Beispielfang hängt am Lineal, darunter steht kurz, was mit den Daten
/// geschieht; „Mehr dazu“ klappt alles auf.
struct WelcomeHero: View {
    /// Seitenrand der Seite im Kern.
    private static let margin: CGFloat = 24
    @State private var showsAll = false

    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            HangingPanel(picture: ExampleCatch.picture, info: ExampleCatch.info, height: 290) {
                ExampleWords(name: ExampleCatch.species.title, info: ExampleCatch.info)
            }
            .accessibilityElement(children: .combine)
            // Der Anschlag läuft über die volle Breite, die Seite im Kern hat einen Rand.
            .padding(.horizontal, -Self.margin)
            VStack(alignment: .leading, spacing: 0) {
                Text(showsAll ? T("q.welcome.privacy") : T("hero.privacy.short"))
                    .font(FangStyle.font(15))
                    .foregroundStyle(FangStyle.sub)
                    .fixedSize(horizontal: false, vertical: true)
                if !showsAll {
                    FangLink(title: T("hero.more")) { withAnimation { showsAll = true } }
                }
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(.top, -8)
    }
}
