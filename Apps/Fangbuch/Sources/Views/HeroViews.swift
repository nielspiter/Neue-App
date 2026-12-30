import SwiftUI
import PhotoCore

/// Beispielfang für Begrüßung und Bezahlseite: die Zeichnung der Art mit einer Spanne, immer als Beispiel beschriftet.
enum ExampleCatch {
    static let species = FishSpecies.perch
    static let info = LengthInfo.estimated(low: 34, mid: 36, high: 38)

    static var picture: FishPicture { .drawing(.of(species)) }
}

/// Erste Seite: Der Beispielfisch liegt über die ganze Breite am Lineal, die geschätzte Spanne geht als Band durch Schwanz und Skala,
/// darunter steht sie groß. Dann steht kurz, was mit den Daten geschieht; „Mehr dazu“ klappt alles auf.
struct WelcomeHero: View {
    @Environment(\.dynamicTypeSize) private var typeSize
    @State private var showsAll = false
    /// Seitenrand der Begrüßung im Kern.
    private static let side: CGFloat = 24

    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            VStack(alignment: .leading, spacing: 12) {
                // Das Lineal läuft wie überall in der App bis an beide Bildschirmränder; der Kern lässt hier 24 Punkte Rand.
                ExampleRuler().padding(.horizontal, -Self.side)
                words
            }
            .accessibilityElement(children: .combine)
            VStack(alignment: .leading, spacing: 0) {
                Text(showsAll ? T("q.welcome.privacy") : T("hero.privacy.short"))
                    .font(FangStyle.font(15))
                    .foregroundStyle(FangStyle.sub)
                    .fixedSize(horizontal: false, vertical: true)
                if !showsAll {
                    FangLink(title: T("hero.more")) { withAnimation(FangMotion.quick) { showsAll = true } }
                }
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
    }

    /// Links Art und „Beispiel“, rechts die Spanne und woher sie kommt; bei großer Schrift untereinander.
    private var words: some View {
        let large = typeSize.isAccessibilitySize
        return FangStack(alignment: .top, spacing: 12) {
            VStack(alignment: .leading, spacing: 0) {
                Text(ExampleCatch.species.title)
                    .font(FangStyle.font(22, .semibold))
                    .foregroundStyle(FangStyle.ink)
                    .wholeWords(ExampleCatch.species.title)
                Text(T("hero.example")).font(FangStyle.font(15)).foregroundStyle(FangStyle.sub)
            }
            if !large { Spacer(minLength: 0) }
            VStack(alignment: large ? .leading : .trailing, spacing: 0) {
                BigNumber(number: LengthLabel(ExampleCatch.info).number, unit: T("table.cm"), size: 56)
                Text(T("hero.length"))
                    .font(FangStyle.font(15))
                    .foregroundStyle(FangStyle.sub)
                    .multilineTextAlignment(large ? .leading : .trailing)
                    .fixedSize(horizontal: false, vertical: true)
            }
        }
    }
}

/// Der Beispielfisch am liegenden Lineal, die geschätzte Spanne als helles Band.
private struct ExampleRuler: View {
    @State private var width: CGFloat = 393

    /// Luft zwischen Fisch und Lineal, wie beim Eintragen von Hand.
    private static let air: CGFloat = 10

    var body: some View {
        let picture = ExampleCatch.picture
        let info = ExampleCatch.info
        let top = TapeMath.top(length: info.best ?? 0, range: info.span)
        let scale = LyingMath.scale(width: width, top: top, ratio: picture.ratio, tallest: 190)
        let length = CGFloat(info.best ?? 0) * scale
        VStack(spacing: 0) {
            ZStack(alignment: .bottomLeading) {
                if let span = info.span {
                    Rectangle().fill(FangStyle.band)
                        .frame(width: CGFloat(span.upperBound - span.lowerBound) * scale)
                        .padding(.leading, FangStyle.gutter + CGFloat(span.lowerBound) * scale)
                }
                FishImage(picture: picture)
                    .frame(width: length, height: length * picture.ratio)
                    .padding(.leading, FangStyle.gutter)
                    .padding(.bottom, Self.air)
            }
            .frame(maxWidth: .infinity, alignment: .bottomLeading)
            .frame(height: length * picture.ratio + Self.air * 2, alignment: .bottomLeading)
            LyingScale(top: top, scale: scale)
        }
        .readsWidth($width)
        .accessibilityHidden(true)
    }
}
