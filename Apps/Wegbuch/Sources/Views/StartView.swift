import SwiftUI
import PhotoCore

/// Einstieg: Begrüßung, dann das erste Fahrzeug, dann die App; darüber die Bezahlseite. Eigene Fassung statt `CoreRoot`,
/// weil Begrüßung und Bezahlseite das Band und die Farben der App tragen.
struct StartView: View {
    @Environment(CoreServices.self) private var core
    @Environment(LogbookStore.self) private var store
    /// Schlüssel und Werte wie im Kern (0 = Begrüßung, 1 = Einrichtung, 2 = fertig), damit „Begrüßung noch einmal“,
    /// `core.resetOnboarding()` und die Bildschirmfotos (`-shotStage`) wirken.
    @AppStorage("core.stage") private var stage = 0

    var body: some View {
        @Bindable var core = core
        Group {
            switch stage {
            case 0:
                WelcomeView { withAnimation(.easeInOut) { stage = 1 } }
                    .transition(.opacity)
            case 1:
                FirstSetupView { withAnimation(.easeInOut) { stage = 2 } }
                    .transition(.opacity)
            default:
                RootView()
                    .transition(.opacity)
            }
        }
        .tint(core.config.theme.accent)
        .environment(\.theme, core.config.theme)
        .fullScreenCover(isPresented: $core.isPaywallPresented) {
            PlusPage { core.isPaywallPresented = false }
                .environment(core)
                .environment(store)
                .environment(\.locale, WegLanguage.locale)
        }
    }
}

/// Begrüßung: oben das Band mit der Lücke „13 km fehlen“, darunter dasselbe Band, in dem sich die Lücke mit der Fahrt füllt.
/// Beides bleibt stehen, damit auch das ruhende Bild zeigt, was der Text verspricht.
struct WelcomeView: View {
    @Environment(CoreServices.self) private var core
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    let onDone: () -> Void
    @Environment(\.dynamicTypeSize) private var typeSize
    @State private var closed = false

    /// Eigener init, weil gespeicherte Werte privat sind.
    init(onDone: @escaping () -> Void) { self.onDone = onDone }

    var body: some View {
        Group {
            if large { largePage } else { page }
        }
        .task { await core.purchases.loadProducts() }
        .task {
            if reduceMotion {
                closed = true
                return
            }
            try? await Task.sleep(nanoseconds: 700_000_000)
            withAnimation(.easeInOut(duration: 0.6)) { closed = true }
        }
    }

    private var large: Bool { typeSize.isAccessibilitySize }

    private var page: some View {
        WegPage("", lead: .none, onLeave: {}) {
            VStack(alignment: .leading, spacing: 14) {
                name
                headline
                message
            }
            .wegMargin()
            bands.padding(.top, 48)
        } foot: {
            VStack(spacing: 12) {
                createButton
                Text(priceLine).weg(.note).foregroundStyle(W.mute)
                    .multilineTextAlignment(.center)
                    .fixedSize(horizontal: false, vertical: true)
                    .frame(maxWidth: .infinity)
            }
        }
    }

    /// Größte Schrift: Der Knopf steht fest unten, darüber rollt der Rest; im ersten Bild stehen nur ganze Absätze.
    private var largePage: some View {
        VStack(spacing: 0) {
            WholeBlocksScroll {
                name.wegMargin().padding(.top, 16)
                headline.wegMargin().padding(.top, 10)
                message.wegMargin().padding(.top, 14)
                Text(priceLine).wegNote().wegMargin().padding(.top, 20)
                bands.padding(.top, 24).padding(.bottom, 24)
            }
            createButton.wegMargin().padding(.vertical, 12)
        }
        .wegScreen()
        .wegStatusBar()
    }

    private var name: some View {
        Text(core.config.displayName).weg(.section).foregroundStyle(W.acText)
    }

    private var headline: some View {
        Text(T("welcome.title")).weg(.hero).foregroundStyle(W.fg)
            .dynamicTypeSize(...DynamicTypeSize.accessibility1)
            .fixedSize(horizontal: false, vertical: true)
            .accessibilityAddTraits(.isHeader)
    }

    private var message: some View {
        Text(T("welcome.text")).weg(.body).foregroundStyle(W.mute)
            .fixedSize(horizontal: false, vertical: true)
    }

    private var createButton: some View {
        Button(T("setup.create"), action: onDone)
            .buttonStyle(WegButtonStyle())
    }

    private var bands: some View {
        VStack(spacing: large ? 10 : 18) {
            band(height: large ? 56 : 92) {
                Text(T("gap.missing", "13")).weg(.section).foregroundStyle(W.fg)
                    .dynamicTypeSize(...DynamicTypeSize.xxLarge)
                    .lineLimit(1)
                    .minimumScaleFactor(0.6)
                    .padding(.horizontal, 18)
            }
            band(height: large ? 104 : 132) {
                piece.mask(alignment: .leading) {
                    Rectangle().scaleEffect(x: closed || reduceMotion ? 1 : 0, y: 1, anchor: .leading)
                }
            }
        }
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(T("gap.missing", "13") + "; 13\u{00A0}" + T("unit.km") + ", " + T("demo.home") + " → " + T("demo.office"))
    }

    /// Zwei eingetragene Fahrten und dazwischen die Stelle, um die es geht.
    private func band<Middle: View>(height: CGFloat, @ViewBuilder middle: () -> Middle) -> some View {
        HStack(spacing: 3) {
            RoadBlock(kind: .booked(.business)).padding(.leading, -14)
            RoadBlock(kind: .hole)
                .overlay(alignment: .leading) { middle() }
                .frame(width: 244)
            RoadBlock(kind: .booked(.business)).padding(.trailing, -14)
        }
        .frame(height: height)
    }

    private var piece: some View {
        RoadBlock(kind: .booked(.commute))
            .overlay(alignment: .leading) {
                VStack(alignment: .leading, spacing: 1) {
                    Text(verbatim: "13\u{00A0}" + T("unit.km"))
                        .font(.custom("SofiaSans-Regular", fixedSize: 60))
                    Text(verbatim: T("demo.home") + " →\u{00A0}" + T("demo.office"))
                        .font(.custom("SofiaSans-SemiBold", fixedSize: 18))
                }
                .foregroundStyle(W.onLight)
                .lineLimit(1)
                .minimumScaleFactor(0.6)
                .padding(.horizontal, 18)
            }
    }

    /// Ehrlich vor dem ersten Schritt: was gratis ist und was es sonst kostet. Ohne Preis von Apple nur der Gratis-Teil.
    private var priceLine: String {
        let free = T("welcome.price", Rules.freeTripsPerMonth)
        guard let yearly = PlusPlan.all(core.purchases).first(where: { $0.isYearly }) else { return free }
        return free + "\n" + T("welcome.price.year", yearly.price)
    }
}
