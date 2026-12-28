import SwiftUI
import PhotoCore

/// Einstieg: nur die Begrüßung, dann sucht Zapuno schon den Fernseher, ohne vorher nach der Marke zu fragen: Die Suche findet jede.
/// Der Preis steht vor dem ersten Schritt da.
struct IntroView: View {
    @Environment(CoreServices.self) private var core
    @Environment(AppNav.self) private var nav
    @AppStorage(Prefs.stageKey) private var stage = 0

    var body: some View {
        WelcomePage {
            Self.leadToSearch(nav)
            stage = Prefs.stageDone
        }
        .pageBackground()
        .task { await core.purchases.loadProducts() }
    }

    /// Hinter der Begrüßung liegt die Suche nach allen Marken. Foto vom Typenschild und Adresse stehen dort.
    static func leadToSearch(_ nav: AppNav) {
        nav.expectedBrand = nil
        nav.path = []
    }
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
            Color.clear.frame(height: 44)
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
