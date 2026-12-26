import SwiftUI
import PhotoCore

/// Die eine Frage nach der Begrüßung: Womit startet die App? Jede Antwort zeigt eine kleine Zeichnung aus dem Bereich, den sie öffnet.
/// Fragen, Kennungen und Texte kommen aus `AppRecipe.questions`; der Preis steht wie im Kern schon hier.
struct StartQuestionView: View {
    let onAnswer: (String) -> Void
    @Environment(CoreServices.self) private var core
    @Environment(\.dynamicTypeSize) private var typeSize

    private var big: Bool { typeSize.isAccessibilitySize }

    private var options: [OnboardingOption] {
        guard let question = AppRecipe.questions.first, case .choice(let list) = question.kind else { return [] }
        return list
    }

    var body: some View {
        VStack(spacing: 0) {
            ScrollView {
                VStack(alignment: .leading, spacing: 0) {
                    Headline(text: T("q.use.title"))
                    Text(T("q.use.sub")).font(InkFont.text(17)).foregroundStyle(Ink.mute)
                        .fixedSize(horizontal: false, vertical: true)
                        .padding(.top, 10)
                    VStack(spacing: 0) {
                        ForEach(options) { option in
                            row(option)
                            if option.id != options.last?.id { Hairline() }
                        }
                    }
                    .padding(.top, 18)
                    // Bei großer Schrift rollt der Preis mit.
                    if big { price.padding(.top, 20) }
                }
                .padding(.horizontal, Ink.gutter)
                .padding(.top, 40)
                .padding(.bottom, 20)
            }
            .scrollBounceBehavior(.basedOnSize)
            if !big { price.padding(.horizontal, Ink.gutter).padding(.vertical, 12) }
        }
        .background(Ink.sheet.ignoresSafeArea())
        .coversStatusBar()
        .dynamicTypeSize(...InkFont.largest)
    }

    private func row(_ option: OnboardingOption) -> some View {
        Button {
            Haptics.tap()
            onAnswer(option.id)
        } label: {
            HStack(spacing: 14) {
                StartPicture(id: option.id).frame(width: 52, height: 52)
                Text(option.title).font(InkFont.text(17, weight: .semibold)).foregroundStyle(Ink.ink)
                    .multilineTextAlignment(.leading)
                    .fixedSize(horizontal: false, vertical: true)
                    .frame(maxWidth: .infinity, alignment: .leading)
                RowArrow()
            }
            .padding(.vertical, 4)
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
    }

    @ViewBuilder private var price: some View {
        if !core.purchases.hasAccess {
            Text(priceText).font(InkFont.small()).foregroundStyle(Ink.mute)
                .multilineTextAlignment(.leading)
                .fixedSize(horizontal: false, vertical: true)
                .frame(maxWidth: .infinity, alignment: .leading)
        }
    }

    private var priceText: String {
        let free = core.gate.freeScans
        guard let plan = AspektaPlan.first(core.purchases) else { return T("core.onboarding.price.free", free) }
        let period = CoreText.current(plan.isYearly ? "period.year" : "period.month")
        if plan.trialDays > 0 { return T("core.onboarding.price.trial", free, plan.price.glued, period, plan.trialDays) }
        return T("core.onboarding.price", free, plan.price.glued, period)
    }
}

/// Kleiner Ausschnitt je Bereich, gezeichnet mit denselben Bausteinen wie dort. Die Daten sind die des Beispiels.
struct StartPicture: View {
    let id: String
    private static let example = NatalChart(birth: .demo)

    var body: some View {
        Group {
            switch id {
            case "today": Canvas { context, size in Self.angle(context, size) }
            case "chart": MiniWheel(chart: Self.example)
            case "diary": Canvas { context, size in Self.month(context, size) }
            default: Canvas { context, size in Self.sky(context, size) }
            }
        }
        .accessibilityHidden(true)
    }

    private static func circle(_ c: CGPoint, _ r: CGFloat) -> Path {
        Path(ellipseIn: CGRect(x: c.x - r, y: c.y - r, width: 2 * r, height: 2 * r))
    }

    /// Der Winkel: Kuppel, Mond von heute, Geburt in Orange (wie `WelcomeDome`).
    private static func angle(_ context: GraphicsContext, _ size: CGSize) {
        let r = size.width / 2
        let c = CGPoint(x: r, y: size.height / 2 + r * 0.52)
        context.fill(HalfDisc.path(center: c, radius: r), with: .color(Ink.sky))
        let moon = DomeLayout.point(c, r * 0.64, 122), birth = DomeLayout.point(c, r * 0.74, 32)
        for end in [moon, birth] {
            var line = Path()
            line.move(to: c)
            line.addLine(to: end)
            context.stroke(line, with: .color(Ink.onSky), style: StrokeStyle(lineWidth: 1.5, lineCap: .round))
        }
        MoonDisc.draw(in: context, center: moon, radius: r * 0.27, look: MoonLook(at: SkyClock.now))
        context.fill(circle(birth, r * 0.13), with: .color(Ink.birth))
        CenterMark.draw(context, at: CGPoint(x: c.x, y: c.y - 1.5), radius: 2.5)
    }

    /// Der Mondmonat: ein Umlauf aus dem Beispiel der Bezahlseite, die gezählten Tage kräftig (wie `MonthDisc`).
    private static func month(_ context: GraphicsContext, _ size: CGSize) {
        let c = CGPoint(x: size.width / 2, y: size.height / 2)
        let r = size.width / 2 - 1
        let dots = Array(ExamplePattern.dots.prefix(MonthDisc.orbitDays))
        let layout = MonthLayout(dots: dots, center: c, radius: r, countedRadius: 2.8)
        context.fill(circle(c, r), with: .color(Ink.sky))
        for mood in [1.0, 5.0] {
            context.stroke(circle(c, r * MonthLayout.ring(mood)), with: .color(Ink.skyMute.opacity(0.45)), lineWidth: 0.8)
        }
        for i in dots.indices {
            let isCounted = dots[i].isCounted
            context.fill(circle(layout.points[i], isCounted ? 2.8 : 1.3), with: .color(isCounted ? Ink.onSky : Ink.skyMute.opacity(0.8)))
        }
        context.fill(circle(CGPoint(x: c.x, y: c.y - r + 2.5), 3), with: .color(Ink.birth))
    }

    /// Der Himmel über dem Horizont: Dämmerung, Mond, Saturn und ein paar Sterne (wie `SkyPanorama`).
    private static func sky(_ context: GraphicsContext, _ size: CGSize) {
        let w = size.width, h = size.height
        let tone = SkyTone(sunAltitude: -11)
        var disc = context
        disc.clip(to: circle(CGPoint(x: w / 2, y: h / 2), w / 2))
        disc.fill(Path(CGRect(origin: .zero, size: size)), with: .color(tone.shades[0].color))
        let colors = Gradient(colors: tone.shades.prefix(3).map(\.color))
        let air = CGRect(x: 0, y: 0, width: w, height: h * 0.8)
        disc.fill(Path(air), with: .linearGradient(colors, startPoint: .zero, endPoint: CGPoint(x: 0, y: air.height)))
        disc.fill(Path(CGRect(x: 0, y: air.height, width: w, height: h - air.height)), with: .color(tone.ground))
        for star in [CGPoint(x: 0.52, y: 0.14), CGPoint(x: 0.2, y: 0.52), CGPoint(x: 0.6, y: 0.62), CGPoint(x: 0.86, y: 0.3)] {
            disc.fill(circle(CGPoint(x: star.x * w, y: star.y * h), 0.9), with: .color(.white.opacity(0.85)))
        }
        MoonDisc.draw(in: disc, center: CGPoint(x: w * 0.34, y: h * 0.32), radius: w * 0.15, look: MoonLook(at: SkyClock.now))
        var small = disc
        small.translateBy(x: w * 0.7, y: h * 0.46)
        small.scaleBy(x: 0.62, y: 0.62)
        PlanetBall.draw(.saturn, in: small, at: .zero, isNaked: true)
    }
}
