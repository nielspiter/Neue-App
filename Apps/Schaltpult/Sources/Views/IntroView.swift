import SwiftUI
import PhotoCore

/// Einstieg: Begrüßung und eine Frage, dann sucht Zapuno schon den Fernseher. Der Preis steht vor dem ersten Schritt da.
struct IntroView: View {
    @Environment(CoreServices.self) private var core
    @Environment(AppNav.self) private var nav
    @Environment(\.accessibilityReduceMotion) private var still
    @AppStorage(Prefs.stageKey) private var stage = 0
    @State private var step = UserDefaults.standard.integer(forKey: "shotQuestion")

    var body: some View {
        ZStack {
            if step == 0 { WelcomePage { go(1) }.transition(.opacity) } else {
                BrandPage(onBack: { go(0) }, onChoice: finish).transition(.opacity)
            }
        }
        .pageBackground()
        .task { await core.purchases.loadProducts() }
    }

    private func go(_ to: Int) { withAnimation(.easeInOut(duration: still ? 0.15 : 0.25)) { step = to } }

    /// Marke bekannt: diese zuerst suchen. „Weiß ich nicht“: gleich das Typenschild fotografieren.
    private func finish(_ brand: TVBrand?) {
        let answer = brand?.rawValue ?? "unknown"
        var answers = OnboardingStore.load()
        answers["brand"] = answer
        OnboardingStore.save(answers)
        UserDefaults.standard.set(answer, forKey: Prefs.brandKey)
        nav.expectedBrand = brand
        nav.path = brand == nil ? [.label] : []
        stage = Prefs.stageDone
    }
}

private struct Counter: View {
    let step: Int
    var body: some View { Text(T("q.counter", step, 2)).font(StyleFont.text(13)).monospacedDigit().foregroundStyle(Palette.sub) }
}

private struct WelcomePage: View {
    @Environment(CoreServices.self) private var core
    @Environment(\.dynamicTypeSize) private var size
    let onNext: () -> Void

    @ViewBuilder private var words: some View {
        Text(T("q.welcome.title")).font(StyleFont.title()).foregroundStyle(Palette.ink).accessibilityAddTraits(.isHeader)
        Text(T("q.welcome.sub")).font(StyleFont.text(17)).foregroundStyle(size.isAccessibilitySize ? Palette.ink : Palette.sub).padding(.top, 8)
        Text(T("welcome.brands")).font(StyleFont.text(15)).foregroundStyle(Palette.sub).padding(.top, 16)
    }

    /// Text, darunter der Fernseher mit mindestens 24 pt Luft auf beiden Seiten.
    private func greeting(_ tv: HelloTV) -> some View {
        VStack(alignment: .leading, spacing: 0) {
            VStack(alignment: .leading, spacing: 0) { words }.fixedSize(horizontal: false, vertical: true)
            Spacer(minLength: 24)
            tv.frame(maxWidth: .infinity)
            Spacer(minLength: 24)
        }
        .frame(maxWidth: 480)
        .padding(.horizontal, 24)
        .frame(maxWidth: .infinity)
    }

    /// Das Pult in den Farben, die gleich gelten (Sender, Ton, Steuern), darunter der Text.
    private func picture(_ scale: CGFloat?) -> some View {
        VStack(alignment: .leading, spacing: 0) {
            if let scale {
                MiniPult(scale: scale).frame(maxWidth: .infinity).padding(.top, 14).padding(.bottom, 32).accessibilityHidden(true)
            }
            words
        }
        .fixedSize(horizontal: false, vertical: true)
        .frame(maxWidth: 480)
        .padding(.horizontal, 24).padding(.bottom, 12)
        .frame(maxWidth: .infinity)
    }

    private var rolling: some View {
        ScrollView { picture(nil).padding(.bottom, SoftBottom.height - 12) }
            .scrollBounceBehavior(.basedOnSize)
            .softBottom()
    }

    /// Ehrlich und ganz zu lesen, bevor es etwas zu entscheiden gibt: Er steht fest über „Weiter“ und rollt nie weg.
    private var price: some View {
        let offers = Offers(core.purchases)
        let text = WelcomePrice.text(once: offers.lifetime?.price, year: offers.year?.price)
        return Text(text).font(.system(size: WelcomePrice.points(StyleFont.points(14)))).foregroundStyle(size.isAccessibilitySize ? Palette.ink : Palette.sub)
            .multilineTextAlignment(.center).fixedSize(horizontal: false, vertical: true)
            .frame(maxWidth: 480).padding(.horizontal, 24).padding(.top, 8).padding(.bottom, 12)
    }

    var body: some View {
        VStack(spacing: 0) {
            Counter(step: 1).frame(height: 44)
            Group {
                if size.isAccessibilitySize {
                    // Größte Schriften: Der Fernseher steht in der Mitte unter dem Text, so groß, wie Platz ist; auf kleinen iPhones geht der Text vor.
                    ViewThatFits(in: .vertical) {
                        greeting(HelloTV(width: 168))
                        greeting(HelloTV(width: 112))
                        rolling
                    }
                } else {
                    // Das Pult so groß, dass der Text darunter ganz dasteht; auf 320 pt genügt der Fernseher.
                    ViewThatFits(in: .vertical) {
                        picture(0.62)
                        picture(0.54)
                        picture(0.46)
                        picture(0.38)
                        greeting(HelloTV(width: 112))
                        rolling
                    }
                }
            }
            .frame(maxHeight: .infinity, alignment: .top)
            price
            MainButton(title: T("common.next"), action: onNext).frame(maxWidth: 480).padding(.horizontal, 24).padding(.bottom, 24)
        }
    }
}

/// Der Preis auf der Begrüßung.
enum WelcomePrice {
    /// Nur echte Preise aus dem App Store; sonst steht da, wann man ihn sieht.
    static func text(once: String?, year: String?) -> String {
        guard let once, let year else { return T("q.price.open") }
        return T("q.price", once, year)
    }
    /// Bei größter Schrift bis 20 pt: Sonst nähme er dem Text darüber den Platz.
    static func points(_ scaled: CGFloat) -> CGFloat { min(scaled, 20) }
}

/// Der Fernseher allein sagt „Hallo“, an seinen Seiten die Säulen für Sender und Ton.
struct HelloTV: View {
    let width: CGFloat

    static func pillar(_ width: CGFloat) -> CGFloat { width / 6 }
    static func points(_ word: String, _ width: CGFloat) -> CGFloat {
        Fit.size([word], in: width - 2 * pillar(width) - 16, width * 30 / 168, least: 0.4)
    }

    var body: some View {
        let high = width * 0.7, side = Self.pillar(width), word = T("welcome.hello")
        TVDrawing(size: CGSize(width: width, height: high)) {
            HStack(spacing: 0) {
                Palette.markChannel.frame(width: side)
                Text(word).font(.system(size: Self.points(word, width), weight: .semibold)).foregroundStyle(Palette.ink).lineLimit(1).frame(maxWidth: .infinity)
                Palette.markTone.frame(width: side)
            }
            .frame(width: width, height: high)
            .clipShape(RoundedRectangle(cornerRadius: high * 0.19, style: .continuous))
        }
        // Die Beinchen.
        .padding(.bottom, high * 0.1)
        .accessibilityHidden(true)
    }
}

/// Das Pult verkleinert, als Bild. Der Fernseher sagt „Hallo“.
private struct MiniPult: View {
    let scale: CGFloat

    var body: some View {
        VStack(spacing: 25 * scale / 0.62) {
            HStack(alignment: .top, spacing: 0) {
                column(.left, Palette.channel, Palette.onChannel, "chevron.up", "chevron.down")
                Spacer(minLength: 0)
                TVDrawing(size: CGSize(width: 174 * scale, height: 122 * scale)) {
                    Text(T("welcome.hello")).font(.system(size: 39 * scale, weight: .semibold)).foregroundStyle(Palette.ink)
                        .lineLimit(1).minimumScaleFactor(0.6).padding(.horizontal, 6)
                }
                .padding(.top, 26 * scale)
                Spacer(minLength: 0)
                column(.right, Palette.tone, Palette.onTone, "plus", "minus")
            }
            .frame(width: 434 * scale)
            ZStack {
                Circle().fill(Palette.pad)
                Circle().fill(Palette.blue).frame(width: 108 * scale, height: 108 * scale)
                Text(T("key.ok")).font(.system(size: 26 * scale, weight: .semibold)).foregroundStyle(Palette.onBlue)
                symbol("chevron.up").offset(y: -96 * scale)
                symbol("chevron.down").offset(y: 96 * scale)
                symbol("chevron.left").offset(x: -96 * scale)
                symbol("chevron.right").offset(x: 96 * scale)
            }
            .foregroundStyle(Palette.onPad)
            .frame(width: 272 * scale, height: 272 * scale)
        }
        .allowsHitTesting(false)
    }

    private func symbol(_ name: String) -> some View { Image(systemName: name).font(.system(size: 29 * scale, weight: .semibold)) }

    private func column(_ side: Pillar.Side, _ fill: Color, _ color: Color, _ top: String, _ bottom: String) -> some View {
        VStack {
            symbol(top).frame(height: 30 * scale)
            Spacer(minLength: 0)
            symbol(bottom).frame(height: 30 * scale)
        }
        .foregroundStyle(color)
        .padding(.vertical, 38 * scale)
        .frame(width: 108 * scale, height: 300 * scale)
        .background { Pillar(side: side).fill(fill) }
    }
}

private struct BrandPage: View {
    let onBack: () -> Void
    let onChoice: (TVBrand?) -> Void

    @Environment(\.dynamicTypeSize) private var size

    private let brands: [TVBrand] = [.samsung, .lg, .roku, .sony, .philips]
    private var low: Bool { Screen.isLow }
    /// 320 × 568: Auch hier bleibt „Weiß ich nicht“ ohne Rollen ganz zu lesen.
    private var rowHeight: CGFloat { Screen.size.height < 600 ? 46 : (low ? 54 : 60) }
    private var large: Bool { size.isAccessibilitySize }

    var body: some View {
        VStack(spacing: 0) {
            Counter(step: 2).frame(maxWidth: .infinity, minHeight: 44)
                .overlay(alignment: .leading) { CloseButton(symbol: "chevron.left", label: "common.back", action: onBack).padding(.leading, 14) }
            ScrollView {
                VStack(alignment: .leading, spacing: 0) {
                    Text(T("q.brand.title")).font(StyleFont.title()).foregroundStyle(Palette.ink)
                        .accessibilityAddTraits(.isHeader).padding(.top, low ? 6 : 14).padding(.bottom, low ? 10 : 16)
                    // Größte Schriften: Der Ausweg steht zuerst da, sonst sähe ihn niemand ohne Rollen.
                    if size.isAccessibilitySize { unknown.overlay(alignment: .bottom) { divider } }
                    ForEach(brands) { b in line(b.name) { onChoice(b) } }
                    // Fernseher vieler Marken laufen mit Google TV: Wer keine der fünf hat, findet sich hier.
                    line("Google TV", T("q.brand.google"), last: size.isAccessibilitySize) { onChoice(.androidTV) }
                    if !size.isAccessibilitySize { unknown }
                }
                .fixedSize(horizontal: false, vertical: true)
                .frame(maxWidth: 480)
                .padding(.horizontal, 24).padding(.bottom, SoftBottom.height)
                .frame(maxWidth: .infinity)
            }
            .scrollBounceBehavior(.basedOnSize)
            .softBottom()
        }
    }

    private var divider: some View { Rectangle().fill(Palette.line).frame(height: 1) }

    private func line(_ name: String, _ sub: String? = nil, last: Bool = false, action: @escaping () -> Void) -> some View {
        Button(action: action) {
            HStack {
                VStack(alignment: .leading, spacing: 2) {
                    Text(name).font(StyleFont.text(22, .semibold))
                    if let sub { Text(sub).font(StyleFont.text(15)).foregroundStyle(Palette.sub) }
                }
                .multilineTextAlignment(.leading)
                .padding(.vertical, large || sub != nil ? 10 : 0)
                Spacer(minLength: 0)
                Image(systemName: "chevron.right").font(.system(size: 14, weight: .semibold)).foregroundStyle(Palette.sub).accessibilityHidden(true)
            }
            .foregroundStyle(Palette.ink)
            .frame(minHeight: rowHeight)
            .overlay(alignment: .bottom) { if !last { divider } }
            .contentShape(Rectangle())
        }
        .buttonStyle(PressShrink())
    }

    private var unknown: some View {
        Button { onChoice(nil) } label: {
            HStack {
                VStack(alignment: .leading, spacing: 4) {
                    Text(T("q.brand.unknown")).font(StyleFont.text(22, .semibold)).foregroundStyle(Palette.ink)
                    Text(T("devices.label")).font(StyleFont.text(15)).foregroundStyle(Palette.sub)
                }
                .multilineTextAlignment(.leading)
                .padding(.vertical, large ? 10 : 0)
                Spacer(minLength: 0)
                Image(systemName: "camera").font(.system(size: 22, weight: .medium)).foregroundStyle(Palette.blue).accessibilityHidden(true)
            }
            .frame(minHeight: 76)
            .contentShape(Rectangle())
        }
        .buttonStyle(PressShrink())
    }
}
