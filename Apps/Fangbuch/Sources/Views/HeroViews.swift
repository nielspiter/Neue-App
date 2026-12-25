import SwiftUI
import PhotoCore

/// Beispielfang für Begrüßung und Bezahlseite: die Zeichnung der Art mit einer Spanne, immer als Beispiel beschriftet.
enum ExampleCatch {
    static let species = FishSpecies.perch
    static let info = LengthInfo.estimated(low: 34, mid: 36, high: 38)

    static var picture: FishPicture { .drawing(.of(species)) }
}

/// Erste Seite: So liegt der Fisch im Foto, daneben das Maßband, darunter das Ergebnis. Dann steht kurz, was mit den Daten geschieht;
/// „Mehr dazu“ klappt alles auf.
struct WelcomeHero: View {
    @Environment(\.dynamicTypeSize) private var typeSize
    @State private var showsAll = false

    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            VStack(alignment: .leading, spacing: 12) {
                ExampleShot()
                words
            }
            .accessibilityElement(children: .combine)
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
                BigNumber(number: LengthLabel(ExampleCatch.info).number, unit: T("table.cm"), size: 44)
                Text(T("hero.length"))
                    .font(FangStyle.font(15))
                    .foregroundStyle(FangStyle.sub)
                    .multilineTextAlignment(large ? .leading : .trailing)
                    .fixedSize(horizontal: false, vertical: true)
            }
        }
    }
}

/// Der Fisch im Sucher, an einem Maßband von 0 bis 40 cm. Die geschätzte Spanne ist auf dem Band getönt.
private struct ExampleShot: View {
    /// Ende des Maßbands in cm.
    private static let end: CGFloat = 40
    /// Rand links und rechts vom Nullstrich und vom letzten Strich.
    private static let side: CGFloat = 18
    private static let band: CGFloat = 30

    var body: some View {
        let picture = ExampleCatch.picture
        GeometryReader { geo in
            let scale = (geo.size.width - Self.side * 2) / Self.end
            let length = CGFloat(ExampleCatch.info.best ?? 0) * scale
            VStack(alignment: .leading, spacing: 4) {
                FishImage(picture: picture)
                    .frame(width: length, height: length * picture.ratio)
                    .padding(.leading, Self.side)
                Tape(scale: scale, side: Self.side, span: ExampleCatch.info.span)
                    .frame(height: Self.band)
                    .padding(.horizontal, 8)
            }
            .frame(width: geo.size.width, height: geo.size.height)
        }
        // Breite zu Höhe wie der Ausschnitt eines Fotos.
        .aspectRatio(345.0 / 268.0, contentMode: .fit)
        .background(FangStyle.shade, in: RoundedRectangle(cornerRadius: 20, style: .continuous))
        .overlay { Corners().stroke(FangStyle.ink, style: StrokeStyle(lineWidth: 2.5, lineCap: .round)).padding(12) }
        .accessibilityHidden(true)
    }

    /// Weißes Maßband, im Hellen wie im Dunkeln gleich.
    private struct Tape: View {
        let scale: CGFloat
        let side: CGFloat
        let span: ClosedRange<Double>?

        var body: some View {
            let copy = self
            return Canvas { context, size in copy.draw(&context, size) }
                .background(Color.white, in: RoundedRectangle(cornerRadius: 2, style: .continuous))
                .shadow(color: .black.opacity(0.18), radius: 1.5, y: 1)
        }

        /// Das Band beginnt 8 Punkte neben dem Bildrand.
        private func x(_ cm: CGFloat) -> CGFloat { side - 8 + cm * scale }

        private func draw(_ context: inout GraphicsContext, _ size: CGSize) {
            let tick = Color(red: 0.43, green: 0.47, blue: 0.51)
            if let span {
                let low = x(CGFloat(span.lowerBound))
                let tinted = CGRect(x: low, y: 0, width: x(CGFloat(span.upperBound)) - low, height: size.height)
                context.fill(Path(tinted), with: .color(Color(red: 0.81, green: 0.90, blue: 0.91)))
            }
            for cm in 0...Int(ExampleShot.end) {
                let tall: CGFloat = cm % 10 == 0 ? 11 : (cm % 5 == 0 ? 8 : 5)
                let left = x(CGFloat(cm))
                context.fill(Path(CGRect(x: left - 0.5, y: 0, width: 1, height: tall)), with: .color(tick))
                if cm % 10 == 0, cm > 0 {
                    let label = Text(Double(cm).whole).font(.system(size: 12, weight: .semibold).monospacedDigit())
                        .foregroundColor(Color(red: 0.24, green: 0.28, blue: 0.32))
                    // Die letzte Zahl bleibt auf dem Band.
                    context.draw(label, at: CGPoint(x: min(left, size.width - 9), y: 20), anchor: .center)
                }
            }
        }
    }

    /// Vier Sucherecken.
    private struct Corners: Shape {
        func path(in rect: CGRect) -> Path {
            let arm: CGFloat = 24
            let round: CGFloat = 8
            var path = Path()
            let ends: [(x: CGFloat, y: CGFloat, h: CGFloat, v: CGFloat)] = [
                (rect.minX, rect.minY, 1, 1), (rect.maxX, rect.minY, -1, 1), (rect.maxX, rect.maxY, -1, -1), (rect.minX, rect.maxY, 1, -1)
            ]
            for (x, y, h, v) in ends {
                path.move(to: CGPoint(x: x, y: y + v * arm))
                path.addLine(to: CGPoint(x: x, y: y + v * round))
                path.addQuadCurve(to: CGPoint(x: x + h * round, y: y), control: CGPoint(x: x, y: y))
                path.addLine(to: CGPoint(x: x + h * arm, y: y))
            }
            return path
        }
    }
}
