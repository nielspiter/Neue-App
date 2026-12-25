import SwiftUI
import PhotoCore

/// D234 (Inventar Nr. 1 Willkommen): ruhige Vorführung „Teller-Foto → Zahl“ aus eigenen Formen und SF Symbols.
/// GP-0133: als kleines Telefon wie beim Branchenführer (eigene Grafik, keine fremden Bilder): Kamera über dem Teller,
/// dann „Wird ausgewertet“, dann der fertige Beispiel-Eintrag. Farben und Maße aus `SurfaceStyle`, Bewegung über `Z2Motion`.
/// Nur neue Oberfläche und Stufe 2; die Stufe-1-Seite bleibt unverändert. Läuft einmal ab (keine Schleife, kein Blinken).
/// Mit „Bewegung reduzieren“ steht gleich das fertige Bild da, ohne Bewegung.
enum WelcomeDemo {
    /// Schritte der Vorführung, in dieser Reihenfolge.
    /// `photo`: Kamera über dem Teller, `arrow`: wird ausgewertet, `number`: fertiger Beispiel-Eintrag.
    enum Step: Int, CaseIterable {
        case photo = 0, arrow, number
    }

    /// Die Beispielzahl: nur zum Zeigen, kein Wert für den Nutzer.
    static let exampleKcal = 650

    /// Nur neue Oberfläche und Stufe 2 (nie den Schlüssel roh lesen).
    static func isOn(defaults: UserDefaults) -> Bool {
        NewSurface.isOn(defaults: defaults) && SurfaceStyle.isStage2(defaults: defaults)
    }

    /// Mit „Bewegung reduzieren“ keine Bewegung: gleich das fertige Bild.
    static func animates(reduceMotion: Bool) -> Bool { !reduceMotion }

    /// Der Schritt, mit dem die Ansicht beginnt.
    static func initialStep(reduceMotion: Bool) -> Step { animates(reduceMotion: reduceMotion) ? .photo : .number }

    /// Wartezeit (Sekunden) vor jedem folgenden Schritt. Leer ohne Bewegung. Insgesamt unter drei Sekunden.
    static func delays(reduceMotion: Bool) -> [(step: Step, after: Double)] {
        animates(reduceMotion: reduceMotion) ? [(.arrow, 0.9), (.number, 1.4)] : []
    }

    static func isVisible(_ part: Step, at current: Step) -> Bool { part.rawValue <= current.rawValue }
}

/// GP-0373: die Vorführung ist der Teller selbst. Erst liegt nur das Foto auf dem Teller, dann „Wird ausgewertet“, dann steht
/// das Ergebnis da: die Mahlzeit als Stück des Tages mit ihrer Zahl. Genau so sieht es später auf „Heute“ aus.
struct WelcomeDemoView: View {
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @Environment(\.dynamicTypeSize) private var typeSize
    @State private var step: WelcomeDemo.Step?
    @ScaledMetric(relativeTo: .largeTitle) private var bigNumber: CGFloat = 44
    private static let photo: UIImage? = Z2PaywallHero.examplePhoto()
    private static let mealID = UUID()

    private var style: SurfaceStyle { SurfaceStyle.current }
    private var current: WelcomeDemo.Step { step ?? WelcomeDemo.initialStep(reduceMotion: reduceMotion) }
    private var side: CGFloat { typeSize.isAccessibilitySize ? 200 : 244 }

    var body: some View {
        VStack(spacing: style.spacing.m) {
            demoPlate
                .frame(maxWidth: .infinity)
            Text(T("gp64.demo.caption"))
                .font(.footnote)
                .foregroundColor(style.secondaryText.color)
                .multilineTextAlignment(.center)
                .frame(maxWidth: .infinity)
                .fixedSize(horizontal: false, vertical: true)
        }
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(T("gp64.demo.a11y", WelcomeDemo.exampleKcal))
        .task { await run() }
    }

    /// Der Tag am Ende der Vorführung: eine Mahlzeit, der Rest noch frei, der Sollbereich als grüner Bogen.
    private static func day(eaten: Bool) -> Z2PlateDay {
        let portion = Z2PlateDay.Portion(id: mealID, name: "", kcal: Double(WelcomeDemo.exampleKcal), protein: 0)
        return Z2PlateDay.make(portions: eaten ? [portion] : [], shownEaten: eaten ? Double(WelcomeDemo.exampleKcal) : 0,
                               goal: 2_400, low: 2_200, high: 2_500)
            ?? Z2PlateDay(segments: [], bandStart: nil, bandEnd: nil)
    }

    private var demoPlate: some View {
        let ringWidth: CGFloat = 28
        let inner: CGFloat = side - 2 * ringWidth - 14
        let done: Bool = current == .number
        return ZStack {
            Z2PlateRing(plate: Self.day(eaten: done), side: side, ringWidth: ringWidth)
            if let photo = Self.photo {
                Image(uiImage: photo)
                    .resizable()
                    .scaledToFill()
                    .frame(width: inner, height: inner)
                    .clipShape(Circle())
                    .opacity(done ? 0 : 1)
            }
            if current == .arrow {
                Text(T("z2s.demo.analyzing"))
                    .font(.footnote.weight(.semibold))
                    .foregroundColor(style.primaryText.color)
                    .lineLimit(2)
                    .minimumScaleFactor(0.7)
                    .multilineTextAlignment(.center)
                    .padding(.horizontal, 12)
                    .padding(.vertical, 6)
                    .background(style.card.color, in: Capsule())
                    .frame(width: inner)
            }
            if done { result.frame(width: inner - 16) }
        }
        .frame(width: side, height: side)
        .padding(Z2PlateRing.outset(side: side))
        .accessibilityHidden(true)
    }

    /// Schritt 3: die Zahl des Beispiels in der Mulde des Tellers.
    private var result: some View {
        VStack(spacing: 0) {
            Text(T("gp291.approx", String(WelcomeDemo.exampleKcal)))
                .font(.system(size: bigNumber, weight: .regular, design: style.numberDesign))
                .monospacedDigit()
                .foregroundColor(style.primaryText.color)
                .lineLimit(1)
                .minimumScaleFactor(0.5)
            Text(T("gp64.demo.unit"))
                .font(.subheadline)
                .foregroundColor(style.secondaryText.color)
        }
    }

    private func run() async {
        guard step == nil else { return }
        step = WelcomeDemo.initialStep(reduceMotion: reduceMotion)
        for item in WelcomeDemo.delays(reduceMotion: reduceMotion) {
            try? await Task.sleep(nanoseconds: UInt64(item.after * 1_000_000_000))
            if Task.isCancelled { return }
            // Bewegung nur über Z2Motion (D283): ohne „Bewegung reduzieren“ kurz weich, sonst ohne Bewegung.
            Z2Motion.change(reduceMotion: reduceMotion) { step = item.step }
        }
    }
}
