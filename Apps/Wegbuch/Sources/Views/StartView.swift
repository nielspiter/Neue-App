import SwiftUI
import PhotoCore

/// Einstieg: Begrüßung, dann das erste Fahrzeug, dann die App; darüber die Bezahlseite. Eigene Fassung statt `CoreRoot`,
/// weil Begrüßung und Bezahlseite das Zählwerk und die Farben der App tragen.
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

/// Begrüßung: Eine Fahrt läuft, das Zählwerk dreht von 84.529 auf 84.553, darunter steht sie als Eintrag im Buch.
struct WelcomeView: View {
    @Environment(CoreServices.self) private var core
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    let onDone: () -> Void
    @State private var stand: Double = 84_529
    private let tone = PanelTone.missing

    /// Eigener init, weil gespeicherte Werte privat sind.
    init(onDone: @escaping () -> Void) { self.onDone = onDone }

    var body: some View {
        VStack(spacing: 0) {
            ScrollView {
                VStack(alignment: .leading, spacing: 0) {
                    panel
                    Text(T("welcome.text")).weg(.body).foregroundStyle(W.fg)
                        .fixedSize(horizontal: false, vertical: true)
                        .wegMargin()
                        .padding(.top, 22)
                }
                .padding(.bottom, 26)
            }
            .scrollBounceBehavior(.basedOnSize)
            VStack(spacing: 10) {
                Button(action: onDone) { Text(T("setup.create")) }
                    .buttonStyle(WegButtonStyle())
                Text(priceLine).weg(.small).foregroundStyle(W.mute)
                    .dynamicTypeSize(...DynamicTypeSize.accessibility1)
                    .multilineTextAlignment(.center)
                    .fixedSize(horizontal: false, vertical: true)
            }
            .wegMargin()
            .padding(.top, 6)
            .padding(.bottom, 12)
            .background(W.bg)
            .wegTopFade()
        }
        .background {
            VStack(spacing: 0) {
                tone.fill.frame(height: 300)
                W.bg
            }
            .ignoresSafeArea()
        }
        .wegStatusBar(tone.fill)
        .task {
            await core.purchases.loadProducts()
        }
        .task {
            if !reduceMotion { try? await Task.sleep(nanoseconds: 700_000_000) }
            stand = 84_553
        }
    }

    private var panel: some View {
        VStack(alignment: .leading, spacing: 0) {
            Text(core.config.displayName).weg(.rowTitle).foregroundStyle(tone.ink)
            Text(T("welcome.title")).weg(.hero).foregroundStyle(tone.ink)
                .dynamicTypeSize(...DynamicTypeSize.accessibility2)
                .fixedSize(horizontal: false, vertical: true)
                .accessibilityAddTraits(.isHeader)
                .padding(.top, 6)
            OdoCounter(value: stand)
                .frame(maxWidth: .infinity)
                .padding(.top, 30)
            VStack(spacing: 2) {
                Text(T("welcome.example")).weg(.note).foregroundStyle(tone.note)
                Text(verbatim: T("demo.office") + " →\u{00A0}Meier\u{00A0}GmbH,\u{00A0}24\u{00A0}" + T("unit.km")).weg(.bodyStrong)
                    .foregroundStyle(tone.ink)
            }
            .multilineTextAlignment(.center)
            .fixedSize(horizontal: false, vertical: true)
            .frame(maxWidth: .infinity)
            .padding(.top, 14)
        }
        .wegMargin()
        .padding(.top, 20)
        .padding(.bottom, 30)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(tone.fill)
    }

    /// Ehrlich vor dem ersten Schritt: was gratis ist und was es sonst kostet. Ohne Preis von Apple nur der Gratis-Teil.
    private var priceLine: String {
        let free = T("welcome.price", Rules.freeTripsPerMonth)
        guard let yearly = PlusPlan.all(core.purchases).first(where: { $0.isYearly }) else { return free }
        return free + " " + T("welcome.price.year", yearly.price)
    }
}
