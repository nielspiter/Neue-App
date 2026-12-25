import SwiftUI
import PhotoCore

/// Begrüßung: ein Sitz und eine große Geruchsfahne. Man sieht, was die App zeigt, bevor man etwas tut.
struct WelcomeView: View {
    let onContinue: () -> Void
    @Environment(\.dynamicTypeSize) private var typeSize

    var body: some View {
        let big = typeSize.isAccessibilitySize
        GeometryReader { g in
            if big {
                // Sehr große Schrift: alles rollt, auch der Knopf.
                ScrollView {
                    VStack(alignment: .leading, spacing: 0) {
                        WelcomePicture(large: true).frame(height: 470).padding(.top, -g.safeAreaInsets.top)
                        words(T("q.welcome.sub.short"))
                        button.padding(.top, 28).padding(.bottom, 20)
                    }
                }
            } else {
                VStack(alignment: .leading, spacing: 0) {
                    WelcomePicture(large: false).padding(.top, -g.safeAreaInsets.top)
                    words(T("q.welcome.sub"))
                    button.padding(.top, 34).padding(.bottom, 8)
                }
            }
        }
        .background(AppRecipe.page.ignoresSafeArea())
    }

    private func words(_ sub: String) -> some View {
        VStack(alignment: .leading, spacing: 8) {
            Text(T("q.welcome.title")).jk(34, .semibold).foregroundStyle(AppRecipe.ink).accessibilityAddTraits(.isHeader)
            Text(sub).jk(17).lineSpacing(2).foregroundStyle(AppRecipe.muted)
        }
        .fixedSize(horizontal: false, vertical: true)
        .padding(.horizontal, 20)
        .padding(.top, 4)
    }

    private var button: some View {
        Button(T("q.finish"), action: onContinue).buttonStyle(.jkPrimary).padding(.horizontal, 20)
    }
}

/// Gezeichneter Ausschnitt eines Reviers (Beispiel, kein Kartenbild): Waldkante, Wege, der Sitz und seine Fahne bei Wind aus Südwesten.
private struct WelcomePicture: View {
    let large: Bool
    @Environment(\.colorScheme) private var scheme

    /// Meter östlich und nördlich der Reviermitte.
    private static let forest = points([(-1500, -420), (-1150, -330), (-900, -420), (-760, -330), (-640, -470), (-470, -520), (-340, -640), (-200, -700),
                                        (-170, -880), (-330, -1040), (-260, -1250), (-600, -1500), (-1200, -1450), (-1700, -1100)])
    private static let tracks = [
        points([(-1100, -60), (-760, -60), (-480, -130), (-212, -90), (20, -60), (283, -130), (520, -150), (760, 40), (1040, 180)]),
        points([(-480, -130), (-540, 180), (-400, 420), (-200, 480), (60, 470), (300, 700), (495, 740), (780, 900)]),
        points([(-212, -90), (-190, -360), (-330, -560), (-420, -800), (-300, -1080)])
    ]
    private static let seat = CGPoint(x: -495, y: -612)

    private static func points(_ raw: [(Double, Double)]) -> [CGPoint] { raw.map { CGPoint(x: $0.0, y: $0.1) } }

    var body: some View {
        let dark = scheme == .dark
        GeometryReader { g in
            let place = placement(g.size)
            let seat = place(Self.seat)
            Canvas { ctx, size in
                ctx.fill(Path(CGRect(origin: .zero, size: size)), with: .color(Color(hex: dark ? 0x20242A : 0xF3F5F3)))
                let forest = WindArt.smooth(Self.forest.map(place), tension: 0.9, closed: true)
                ctx.fill(forest, with: .color(Color(hex: dark ? 0x1D3329 : 0xC3E2BB)))
                for track in Self.tracks {
                    ctx.stroke(WindArt.smooth(track.map(place), tension: 1, closed: false), with: .color(Color(hex: dark ? 0x424A4C : 0xC6CCC9)),
                               style: StrokeStyle(lineWidth: 2, lineCap: .round, dash: [7, 6]))
                }
                WindArt.plume(ctx, at: seat, length: large ? 232 : 270, bearing: WindDir.sw.scentDegrees, color: AppRecipe.flagGood, lineWidth: 2)
            }
            SeatPin(fit: .good, radius: large ? 32 : 27).position(seat)
            Text(T("demo.thicket")).font(.system(size: large ? 27 : 17, weight: .semibold)).foregroundStyle(AppRecipe.ink)
                .lineLimit(1).fixedSize().modifier(Halo())
                .position(x: max(seat.x, large ? 124 : 80), y: seat.y + (large ? 55 : 43))
        }
        .overlay(alignment: .top) { fade(.top, 60) }
        .overlay(alignment: .bottom) { fade(.bottom, 90) }
        .clipped()
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(T("q.hero"))
        .accessibilityAddTraits(.isImage)
    }

    private func fade(_ edge: UnitPoint, _ height: CGFloat) -> some View {
        LinearGradient(colors: [AppRecipe.page, AppRecipe.page.opacity(0)], startPoint: edge, endPoint: edge == .top ? .bottom : .top).frame(height: height)
    }

    /// Meter in Bildpunkte. Auf kleineren iPhones rückt das Bild nach oben, damit Sitz und Fahne ganz zu sehen bleiben.
    private func placement(_ size: CGSize) -> (CGPoint) -> CGPoint {
        let scale: CGFloat = large ? 0.56 : 0.62
        let middle = large ? CGPoint(x: -235, y: -390) : CGPoint(x: -300, y: -390)
        let height: CGFloat = large ? 208 : 262 + min(size.height - 560, 40) * 0.7
        return { p in CGPoint(x: size.width / 2 + (p.x - middle.x) * scale, y: height - (p.y - middle.y) * scale) }
    }
}

/// Seite nach der Begrüßung: Das Beispiel-Revier entsteht in vier Schritten vor den Augen, so wie man es gleich selbst anlegt
/// (Grenze, Sitze, Wind, Strecke). Jeder Schritt lässt sich antippen. Unten steht ehrlich, was gratis ist und was Premium kostet.
struct PlanView: View {
    let onContinue: () -> Void
    @Environment(CoreServices.self) private var core
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @Environment(\.dynamicTypeSize) private var typeSize
    @State private var step = 1

    private let steps = ["plan.s1", "plan.s2", "plan.s3", "plan.s4"]  // Unterzeile je Schritt: <Schlüssel>.d

    var body: some View {
        let big = typeSize.isAccessibilitySize
        ScrollView {
            VStack(alignment: .leading, spacing: 0) {
                Text(T("plan.title")).jk(30, .semibold).foregroundStyle(AppRecipe.ink)
                    .fixedSize(horizontal: false, vertical: true)
                    .frame(minHeight: 44)
                    .padding(.bottom, 14)
                    .accessibilityAddTraits(.isHeader)
                // Jeder Schritt ist ein eigenes Bild, das weich ins nächste übergeht.
                ZStack { picture.id(step).transition(.opacity) }
                    .frame(width: 226, height: 232)
                    .frame(maxWidth: .infinity)
                HStack {
                    MapCredit()
                    Spacer(minLength: 0)
                    Text(T("map.example")).jk(11).foregroundStyle(AppRecipe.muted)
                }
                .padding(.top, 6)
                VStack(alignment: .leading, spacing: 0) {
                    ForEach(Array(steps.enumerated()), id: \.offset) { item in
                        row(item.offset + 1, item.element)
                        if item.offset < steps.count - 1 { JKLine() }
                    }
                }
                .padding(.top, 8)
                if big { foot.padding(.top, 20) }
            }
            .padding(.top, 2)
            .padding(.horizontal, 20)
            .padding(.bottom, 24)
        }
        .scrollBounceBehavior(.basedOnSize)
        .safeAreaInset(edge: .bottom, spacing: 0) {
            if !big { foot.padding(.horizontal, 20).padding(.vertical, 8).jkFooter() }
        }
        .jkCoversStatusBar()
        .background(AppRecipe.page.ignoresSafeArea())
        .task { await core.purchases.loadProducts() }
        .task { await play() }
    }

    private var foot: some View {
        VStack(alignment: .leading, spacing: 10) {
            Text(PremiumPlan.intro(PremiumPlan.all(core.purchases).first) + " " + T("plan.privacy")).jk(13).foregroundStyle(AppRecipe.muted)
                .fixedSize(horizontal: false, vertical: true)
            Button(T("plan.go"), action: onContinue).buttonStyle(.jkPrimary)
        }
    }

    private var picture: some View {
        RevierCutout(boundary: SampleGround.boundary,
                     seats: step >= 2 ? SampleGround.seats : [],
                     wind: step >= 3 ? .sw : nil,
                     strength: 3,
                     spots: step >= 4 ? [SpotMark(coord: Coord(lat: DemoData.center.lat + 0.0009, lon: DemoData.center.lon - 0.0030), rank: 0)] : [])
    }

    private func row(_ number: Int, _ key: String) -> some View {
        let isShown = number <= step
        return Button { show(number) } label: {
            HStack(alignment: .firstTextBaseline, spacing: 16) {
                Text("\(number)").jk(22, .light).frame(minWidth: 18, alignment: .leading)
                VStack(alignment: .leading, spacing: 1) {
                    Text(T(key)).jk(16, .semibold)
                    Text(T(key + ".d")).jk(13).foregroundStyle(AppRecipe.muted)
                }
                .multilineTextAlignment(.leading)
                .fixedSize(horizontal: false, vertical: true)
                Spacer(minLength: 0)
            }
            .foregroundStyle(isShown ? AppRecipe.ink : AppRecipe.muted)
            .padding(.vertical, 9)
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .accessibilityElement(children: .combine)
    }

    private func show(_ number: Int) {
        if reduceMotion { step = number } else { withAnimation(.easeInOut(duration: 0.35)) { step = number } }
    }

    /// Spielt die Schritte einmal ab. Bei „Bewegung reduzieren“ und auf Bildschirmfotos steht gleich das fertige Bild.
    private func play() async {
        guard !reduceMotion, !ScreenshotSupport.isShot else { step = 4; return }
        for next in 2...4 {
            try? await Task.sleep(for: .seconds(1.1))
            // Wer selbst tippt oder schon weiter ist, wird nicht unterbrochen.
            guard !Task.isCancelled, step == next - 1 else { return }
            show(next)
        }
    }
}
