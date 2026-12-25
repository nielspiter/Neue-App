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

/// Begrüßung: ein Band mit einem Loch; das fehlende Stück „13 km, Zuhause → Büro“ fällt hinein und schließt es.
struct WelcomeView: View {
    @Environment(CoreServices.self) private var core
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    let onDone: () -> Void
    @State private var closed = false

    /// Eigener init, weil gespeicherte Werte privat sind.
    init(onDone: @escaping () -> Void) { self.onDone = onDone }

    var body: some View {
        WegPage("", lead: .none, onLeave: {}) {
            VStack(alignment: .leading, spacing: 14) {
                Text(core.config.displayName).weg(.section).foregroundStyle(W.acText)
                Text(T("welcome.title")).weg(.hero).foregroundStyle(W.fg)
                    .dynamicTypeSize(...DynamicTypeSize.accessibility1)
                    .fixedSize(horizontal: false, vertical: true)
                    .accessibilityAddTraits(.isHeader)
                Text(T("welcome.text")).weg(.body).foregroundStyle(W.mute)
                    .fixedSize(horizontal: false, vertical: true)
            }
            .wegMargin()
            band.padding(.top, 136)
        } foot: {
            VStack(spacing: 12) {
                Button(T("setup.create"), action: onDone)
                    .buttonStyle(WegButtonStyle())
                Text(priceLine).weg(.note).foregroundStyle(W.mute)
                    .multilineTextAlignment(.center)
                    .fixedSize(horizontal: false, vertical: true)
                    .frame(maxWidth: .infinity)
            }
        }
        .task { await core.purchases.loadProducts() }
        .task {
            if reduceMotion {
                closed = true
                return
            }
            try? await Task.sleep(nanoseconds: 700_000_000)
            withAnimation(.spring(duration: 0.55, bounce: 0.2)) { closed = true }
        }
    }

    private var band: some View {
        let width: CGFloat = 176
        return HStack(spacing: 3) {
            RoadBlock(kind: .booked(.business)).padding(.leading, -14)
            RoadBlock(kind: .hole)
                .overlay { piece.offset(y: closed ? 0 : -124) }
                .frame(width: width)
            RoadBlock(kind: .booked(.business)).padding(.trailing, -14)
        }
        .frame(height: 104)
        .accessibilityElement(children: .ignore)
        .accessibilityLabel("13\u{00A0}" + T("unit.km") + ", " + T("demo.home") + " → " + T("demo.office"))
    }

    private var piece: some View {
        RoadBlock(kind: .booked(.commute))
            .overlay(alignment: .leading) {
                VStack(alignment: .leading, spacing: 1) {
                    Text(verbatim: "13\u{00A0}" + T("unit.km"))
                        .font(.custom("SofiaSans-Regular", fixedSize: 38))
                    Text(verbatim: T("demo.home") + " →\u{00A0}" + T("demo.office"))
                        .font(.custom("SofiaSans-SemiBold", fixedSize: 15))
                }
                .foregroundStyle(W.onLight)
                .lineLimit(1)
                .minimumScaleFactor(0.6)
                .padding(.horizontal, 14)
            }
    }

    /// Ehrlich vor dem ersten Schritt: was gratis ist und was es sonst kostet. Ohne Preis von Apple nur der Gratis-Teil.
    private var priceLine: String {
        let free = T("welcome.price", Rules.freeTripsPerMonth)
        guard let yearly = PlusPlan.all(core.purchases).first(where: { $0.isYearly }) else { return free }
        return free + "\n" + T("welcome.price.year", yearly.price)
    }
}
