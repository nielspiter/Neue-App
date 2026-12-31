import SwiftUI
import PhotoCore

/// Einstieg: ein Auto, eine Delle, was sie kosten kann. Danach eine freiwillige Frage, dann geht es zum ersten Auto.
struct WelcomeView: View {
    let onDone: () -> Void
    @State private var asksSeller = UserDefaults.standard.bool(forKey: "shotSeller")
    @Environment(\.dynamicTypeSize) private var typeSize
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    private var isLarge: Bool { typeSize.isAccessibilitySize }

    var body: some View {
        Group {
            if asksSeller {
                SellerView(onBack: { show(false) }, onDone: onDone)
            } else if isLarge {
                GeometryReader { geo in
                    // Kleines iPhone: Der Text wächst etwas weniger mit, damit der erste Satz ganz über dem Knopf steht.
                    let isShort = geo.size.height < 620
                    ScrollView {
                        WholeBlocks(viewport: isShort ? geo.size.height - Lupe.margin - 12 : .infinity) {
                            words(limit: isShort ? .accessibility2 : .accessibility5)
                            WelcomeScene().frame(height: 440).padding(.horizontal, -Lupe.margin).padding(.top, 20)
                        }
                        .padding(Lupe.margin)
                    }
                }
                // Der Knopf steht in jeder Schriftgröße fest unten.
                .safeAreaInset(edge: .bottom, spacing: 0) {
                    nextButton.dynamicTypeSize(...DynamicTypeSize.accessibility2).lupeBottomBar(fade: 16)
                }
                .lupeTopBar()
            } else {
                VStack(spacing: 0) {
                    WelcomeScene().frame(minHeight: 200)
                    VStack(alignment: .leading, spacing: 0) {
                        words()
                        nextButton.padding(.top, 24)
                    }
                    .padding(.horizontal, Lupe.margin)
                    .padding(.top, 18)
                    .padding(.bottom, 12)
                    .layoutPriority(1)
                }
            }
        }
        .lupeScreen()
    }

    private func show(_ seller: Bool) {
        withAnimation(reduceMotion ? nil : .easeInOut(duration: 0.25)) { asksSeller = seller }
    }

    /// Einzelne Teile, damit auf dem kleinen iPhone keiner am Knopf angeschnitten ist.
    @ViewBuilder
    private func words(limit: DynamicTypeSize = .accessibility5) -> some View {
        TitleText(text: T("q.welcome.title"))
            .frame(maxWidth: .infinity, alignment: .leading)
        Text(T("q.welcome.sub")).font(.body).foregroundStyle(Lupe.fg)
            .dynamicTypeSize(...limit)
            .fixedSize(horizontal: false, vertical: true)
            .padding(.top, 8)
        Text(isLarge ? ShortWords.whole(T("q.welcome.free")) : T("q.welcome.free")).font(.subheadline).foregroundStyle(Lupe.mute)
            .dynamicTypeSize(...limit)
            .fixedSize(horizontal: false, vertical: true)
            .padding(.top, 14)
            .accessibilityLabel(T("q.welcome.free"))
    }

    private var nextButton: some View {
        Button {
            Haptics.tap()
            show(true)
        } label: { Text(CoreText.current("common.continue")) }
            .buttonStyle(LupeButtonStyle())
            .accessibilityIdentifier("welcome.next")
    }
}

/// Größte Schrift: iOS trennt sonst auch kurze Wörter („gra-tis“). Lange dürfen weiter getrennt werden, sie passen in keine Zeile.
enum ShortWords {
    static let longest = 8

    /// Setzt zwischen die Buchstaben kurzer Wörter ein unsichtbares Zeichen, an dem nicht umbrochen wird (U+2060).
    static func whole(_ text: String) -> String {
        text.split(separator: " ", omittingEmptySubsequences: false).map { word -> String in
            guard word.count <= longest else { return String(word) }
            return word.map { String($0) }.joined(separator: "\u{2060}")
        }
        .joined(separator: " ")
    }
}

/// Angeschnittenes Auto mit dem Riss im Stoßfänger als großem Foto und seinem Betrag. Die Maße gelten für 450 pt Höhe und schrumpfen mit.
private struct WelcomeScene: View {
    private static let car: CGFloat = 640
    private static let lens: CGFloat = 196

    var body: some View {
        GeometryReader { proxy in
            let k: CGFloat = min(1, proxy.size.height / 450)
            let height: CGFloat = Self.car * k
            let center = CGPoint(x: 95 * k, y: 16 * k + height / 2)
            let focus = CGPoint(x: min(proxy.size.width - 22 - Self.lens * k / 2, 264 * k + (1 - k) * 80), y: 264 * k)
            let sample = DemoData.Sample.golfCrack
            let finding = sample.finding
            let map = FindingPlaces.map([finding], form: .compact)[finding.id] ?? sample.station.mapPoint
            let captionTop: CGFloat = focus.y + Self.lens * k / 2 + 26
            // Das Auto läuft neben der Lupe aus: Unter ihrem Schild bleibt nichts von der Zeichnung stehen.
            let carEnd: CGFloat = focus.y + Self.lens * k * 0.2
            let fadeEnd: CGFloat = min(0.88, carEnd / max(1, proxy.size.height))
            let fadeStart: CGFloat = max(0, fadeEnd - 0.2)
            ZStack(alignment: .topLeading) {
                CarPicture(paint: .white, height: height).position(center)
                    .mask {
                        LinearGradient(stops: [.init(color: .black, location: 0), .init(color: .black, location: fadeStart), .init(color: .clear, location: fadeEnd)],
                                       startPoint: .top, endPoint: .bottom)
                    }
                Pointer(from: focus, to: CarPlace.point(map, center: center, height: height), radius: Self.lens * k / 2 + 6)
                // Weniger vergrößert als am kleinen Foto, sonst würde das große Bild weich.
                LensView(image: SamplePhoto.named(sample.photo), spot: sample.spot, size: Self.lens * k, zoom: 1.9)
                    .overlay(alignment: .bottom) { PriceTag(text: finding.kindTitle).offset(y: 11) }
                    .position(focus)
                // Der Betrag, wofür er steht, und dass es ein Beispiel ist.
                VStack(alignment: .trailing, spacing: 1) {
                    Text(finding.amountText).font(.title3.weight(.semibold).monospacedDigit()).foregroundStyle(Lupe.fg)
                    Text(T("demo.crack.w") + " · " + T("demo.picture")).font(.footnote).foregroundStyle(Lupe.mute)
                }
                .lineLimit(1)
                .minimumScaleFactor(0.75)
                .frame(width: proxy.size.width - 2 * Lupe.margin, alignment: .trailing)
                .offset(x: Lupe.margin)
                .offset(y: captionTop)
            }
            .frame(width: proxy.size.width, height: proxy.size.height, alignment: .topLeading)
        }
        .clipped()
        .dynamicTypeSize(...DynamicTypeSize.xLarge)
        .accessibilityElement(children: .ignore)
        .accessibilityLabel([T("demo.picture"), T("demo.crack.t"),
                             Fmt.euroRange(DemoData.Sample.golfCrack.item.discountLow, DemoData.Sample.golfCrack.item.discountHigh)].joined(separator: ", "))
        .accessibilityAddTraits(.isImage)
    }
}

/// Bei wem gekauft wird: Danach richten sich die Fragen an den Verkäufer. Ein Tipp genügt, Überspringen geht auch.
private struct SellerView: View {
    let onBack: () -> Void
    let onDone: () -> Void
    @Environment(CoreServices.self) private var core
    @Environment(\.dynamicTypeSize) private var typeSize
    @State private var isDone = false

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 0) {
                Button(action: onBack) {
                    Image(systemName: "chevron.left").font(.system(size: 18, weight: .semibold))
                        .foregroundStyle(Lupe.fg)
                        .frame(width: 44, height: 44)
                        .background(Lupe.soft, in: Circle())
                        .contentShape(Circle())
                }
                .buttonStyle(.plain)
                .accessibilityLabel(CoreText.current("common.back"))
                TitleText(text: T("q.seller.title")).padding(.top, 20)
                Text(T("q.seller.sub")).font(.body).foregroundStyle(Lupe.mute)
                    .fixedSize(horizontal: false, vertical: true)
                    .padding(.top, 6)
                VStack(spacing: 0) {
                    answer("private", T("q.seller.private"))
                    LupeRule()
                    answer("dealer", T("q.seller.dealer"))
                    LupeRule()
                    answer("unknown", T("q.seller.unknown"))
                }
                .padding(.top, 16)
                Text(typeSize.isAccessibilitySize ? ShortWords.whole(priceHint) : priceHint).font(.subheadline).foregroundStyle(Lupe.mute)
                    .fixedSize(horizontal: false, vertical: true)
                    .padding(.top, 20)
                    .accessibilityLabel(priceHint)
            }
            .padding(.horizontal, Lupe.margin)
            .padding(.vertical, 8)
        }
        .safeAreaInset(edge: .bottom, spacing: 0) {
            Button { finish(nil) } label: { Text(CoreText.current("onboarding.skip")) }
                .buttonStyle(QuietButtonStyle())
                .padding(.horizontal, Lupe.margin)
                .padding(.vertical, 8)
                .background(Lupe.bg)
        }
        .lupeTopBar()
        .task { await core.purchases.loadProducts() }
    }

    private func answer(_ id: String, _ title: String) -> some View {
        Button { finish(id) } label: {
            HStack(spacing: 12) {
                Text(title).lupe(.rowTitle).foregroundStyle(Lupe.fg)
                    .multilineTextAlignment(.leading)
                Spacer(minLength: 0)
                Glyph(kind: .chevron, size: 14).foregroundStyle(Lupe.mute)
            }
            .padding(.vertical, 8)
            .frame(minHeight: 64)
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .accessibilityIdentifier("seller.\(id)")
    }

    /// Was es kostet, bevor jemand anfängt: Die erste Besichtigung ist gratis, danach der Preis von Apple.
    private var priceHint: String {
        guard let yearly = core.purchases.yearly else { return T("q.price.unknown") }
        let trial = core.purchases.trialDays(for: yearly)
        let price = T("paywall.perYear", yearly.textPrice)
        return trial > 0 ? T("q.price.trial", trial, price) : T("q.price", price)
    }

    private func finish(_ seller: String?) {
        guard !isDone else { return }
        isDone = true
        Haptics.tap()
        var answers = OnboardingStore.load()
        answers["seller"] = seller ?? ""
        OnboardingStore.save(answers)
        onDone()
    }
}
