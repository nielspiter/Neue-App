import SwiftUI
import PhotoCore

/// Begrüßung: ein Sitz, eine große Geruchsfahne und daneben eine Rehfährte. Man sieht, was die App zeigt, bevor man etwas tut.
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

/// Gezeichneter Ausschnitt eines Reviers (Beispiel, kein Kartenbild): Waldkante, Wege, eine Rehfährte und der Sitz mit seiner Fahne
/// bei Wind aus Südwesten. Die Fährte läuft an der Fahne vorbei: Dort bekommt das Reh keinen Wind.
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
                trail(ctx, from: seat)
                arrow(ctx, to: seat)
            }
            SeatPin(fit: .good, radius: large ? 32 : 27).position(seat)
            label("welcome.seat", x: seat.x + (large ? 44 : 40), y: seat.y + (large ? 10 : 8))
            label("welcome.wind", x: 20, y: seat.y + (large ? 72 : 62))
            if large {
                // Zwischen Bildrand und linker Kante der Fahne, zwei Wörter untereinander: „Piste de chevreuil“ läge sonst auf der Fahne.
                Text(T("welcome.track")).font(.system(size: 24, weight: .semibold)).foregroundStyle(AppRecipe.ink)
                    .lineLimit(2).minimumScaleFactor(0.6).modifier(Halo())
                    .frame(width: max(seat.x + 9, 60), height: 60, alignment: .bottomLeading)
                    .offset(x: 20, y: seat.y - 134)
            } else {
                label("welcome.track", x: 20, y: seat.y - 117)
            }
            Text(T("welcome.scent")).font(.system(size: large ? 24 : 17, weight: .semibold)).foregroundStyle(AppRecipe.good)
                .lineLimit(1).fixedSize().modifier(Halo())
                .frame(width: max(g.size.width - 24, 0), alignment: .trailing)
                .offset(y: seat.y + (large ? -262 : -274))
        }
        .overlay(alignment: .top) { fade(.top, 60) }
        .overlay(alignment: .bottom) { fade(.bottom, 40) }
        .clipped()
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(T("q.hero"))
        .accessibilityAddTraits(.isImage)
    }

    /// Acht Tritte, abwechselnd links und rechts der Mitte.
    private func trail(_ ctx: GraphicsContext, from seat: CGPoint) {
        let k: CGFloat = large ? 0.86 : 1
        // In großer Schrift einer weniger: Dort steht der Name der Fährte.
        for i in (large ? 1 : 0)..<8 {
            let t = CGFloat(i) / 7
            let side: CGFloat = i % 2 == 0 ? 6 : -6
            let p = CGPoint(x: seat.x + (-50 + 158 * t + side * 0.7) * k, y: seat.y + (-140 - 160 * t - 12 * sin(t * .pi) + side * 0.7) * k)
            TrackArt.mark(ctx, .reh, at: p, size: 22, color: AppRecipe.ink, turn: 45)
        }
    }

    /// Beschriftung, oben links angesetzt.
    private func label(_ key: String, x: CGFloat, y: CGFloat) -> some View {
        Text(T(key)).font(.system(size: large ? 24 : 17, weight: .semibold)).foregroundStyle(AppRecipe.ink)
            .lineLimit(1).fixedSize().modifier(Halo())
            .offset(x: x, y: y)
    }

    /// Der Wind kommt aus Südwest auf den Sitz zu: Er ist die Ursache des Bildes.
    private func arrow(_ ctx: GraphicsContext, to seat: CGPoint) {
        let e = CGFloat(0.5).squareRoot(), near: CGFloat = large ? 42 : 36, far = near + 42
        let tip = CGPoint(x: seat.x - near * e, y: seat.y + near * e)
        var path = Path()
        path.move(to: CGPoint(x: seat.x - far * e, y: seat.y + far * e))
        path.addLine(to: tip)
        path.addLines([CGPoint(x: tip.x - 12, y: tip.y), tip, CGPoint(x: tip.x, y: tip.y + 12)])
        for (color, width) in [(AppRecipe.page, CGFloat(7)), (AppRecipe.ink, CGFloat(3))] {
            ctx.stroke(path, with: .color(color), style: StrokeStyle(lineWidth: width, lineCap: .round, lineJoin: .round))
        }
    }

    private func fade(_ edge: UnitPoint, _ height: CGFloat) -> some View {
        LinearGradient(colors: [AppRecipe.page, AppRecipe.page.opacity(0)], startPoint: edge, endPoint: edge == .top ? .bottom : .top).frame(height: height)
    }

    /// Meter in Bildpunkte. Auf kleineren iPhones rückt das Bild nach oben, damit Sitz und Fahne ganz zu sehen bleiben.
    private func placement(_ size: CGSize) -> (CGPoint) -> CGPoint {
        let scale: CGFloat = large ? 0.56 : 0.62
        // Bei großer Schrift rückt der Sitz weiter nach innen: Links unten kommt der Pfeil des Winds ganz aufs Bild.
        let middle = large ? CGPoint(x: -341, y: -390) : CGPoint(x: -300, y: -390)
        let height: CGFloat = large ? 208 : 262 + min(size.height - 560, 40) * 0.7
        return { p in CGPoint(x: size.width / 2 + (p.x - middle.x) * scale, y: height - (p.y - middle.y) * scale) }
    }
}

/// Seite nach der Begrüßung: das Beispiel-Revier in der Windrose. Ein Tipp auf den Ring dreht den Wind, Fahnen und Farben der Sitze folgen.
/// So probiert man das Prinzip aus, bevor man selbst zeichnet. Unten steht ehrlich, was gratis ist und was Premium kostet.
struct PlanView: View {
    let onContinue: () -> Void
    @Environment(CoreServices.self) private var core
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @Environment(\.dynamicTypeSize) private var typeSize
    @State private var wind = WindDir.sw
    @State private var edge = FooterEdge()

    var body: some View {
        let big = typeSize.isAccessibilitySize
        ScrollView {
            VStack(alignment: .leading, spacing: 0) {
                Text(T("plan.title")).jk(30, .semibold).foregroundStyle(AppRecipe.ink)
                    .fixedSize(horizontal: false, vertical: true)
                    .frame(minHeight: 44)
                    .accessibilityAddTraits(.isHeader)
                Text(T("plan.hint")).jk(16).foregroundStyle(AppRecipe.muted)
                    .fixedSize(horizontal: false, vertical: true)
                    .padding(.bottom, 16)
                RosePicker(selected: [wind], color: AppRecipe.ink, onColor: AppRecipe.onInk, inner: 126, outer: 154) { d in
                    if reduceMotion { wind = d } else { withAnimation(.easeOut(duration: 0.28)) { wind = d } }
                } center: {
                    // Jeder Wind ist ein eigenes Bild, das weich ins nächste übergeht.
                    ZStack {
                        RevierCutout(boundary: SampleGround.boundary, seats: SampleGround.seats, wind: wind, strength: 3, markRadius: 9)
                            .id(wind)
                            .transition(.opacity)
                    }
                    .frame(width: 180, height: 185)
                }
                .frame(maxWidth: .infinity)
                HStack {
                    MapCredit()
                    Spacer(minLength: 0)
                    Text(T("map.example")).jk(11).foregroundStyle(AppRecipe.muted)
                }
                .padding(.top, 8)
                VStack(alignment: .leading, spacing: 4) {
                    Text(result).jk(20, .semibold).foregroundStyle(AppRecipe.ink)
                    Text(T("plan.next")).jk(16).foregroundStyle(AppRecipe.muted)
                }
                .fixedSize(horizontal: false, vertical: true)
                .padding(.top, 16)
                if big { foot.padding(.top, 20) }
            }
            .jkEnds(edge)
            .padding(.top, 2)
            .padding(.horizontal, 20)
            .padding(.bottom, 24)
        }
        .scrollBounceBehavior(.basedOnSize)
        .safeAreaInset(edge: .bottom, spacing: 0) {
            if !big { foot.padding(.horizontal, 20).padding(.vertical, 8).jkFooter(edge) }
        }
        .jkCoversStatusBar()
        .background(AppRecipe.page.ignoresSafeArea())
        .task { await core.purchases.loadProducts() }
    }

    /// „Wind aus Südwest. 2 von 4 Sitzen passen.“
    private var result: String {
        let seats = SampleGround.seats
        let good = seats.filter { WindFit.rate(wind: wind, good: $0.goodWinds) == .good }.count
        return T("wind.spoken", wind.longTitle) + ". " + T("plan.fit", good, seats.count)
    }

    private var foot: some View {
        VStack(alignment: .leading, spacing: 10) {
            Text(PremiumPlan.intro(PremiumPlan.all(core.purchases).first) + " " + T("plan.privacy")).jk(13).foregroundStyle(AppRecipe.muted)
                .fixedSize(horizontal: false, vertical: true)
            Button(T("plan.go"), action: onContinue).buttonStyle(.jkPrimary)
        }
    }
}
