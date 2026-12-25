import SwiftUI
import PhotoCore

/// Text des Kerns in der Sprache und im Wortlaut der App (`AppRecipe.coreTexts`).
func coreText(_ key: String) -> String { CoreText.current(key) }

func coreText(_ key: String, _ args: CVarArg...) -> String {
    String(format: CoreText.current(key), locale: PlantLanguage.locale, arguments: args)
}

/// Einstieg: erste Seite → zwei Fragen → Kamera. Wie `CoreRoot` des Kerns, aber mit eigener erster Seite und eigener Bezahlseite.
struct SepalioRoot: View {
    @Binding var tab: String
    /// Dieselbe Stufe wie im Kern: 0 Fragen, 2 App.
    @AppStorage("core.stage") private var stage = 0
    @Environment(CoreServices.self) private var core
    @Environment(BadgeStore.self) private var badges
    /// Wer bei den Fragen schon weiter war, sieht die erste Seite nicht noch einmal.
    @State private var showsWelcome = SepalioRoot.startsWithWelcome

    private static var startsWithWelcome: Bool {
        let saved = UserDefaults.standard
        return saved.integer(forKey: "core.onboarding.index") == 0 && saved.integer(forKey: "shotQuestion") == 0
            && !saved.bool(forKey: "shotHousehold")
    }

    var body: some View {
        @Bindable var core = core
        Group {
            if stage != 0 {
                RootView(tab: $tab).id(ObjectIdentifier(core))
            } else if showsWelcome {
                WelcomePage { withAnimation(.easeInOut) { showsWelcome = false } }
            } else {
                OnboardingFlow(questions: AppRecipe.questions, minimumAge: core.config.minimumAge,
                               initial: OnboardingStore.load(), finishTitle: T("q.finish")) { result in
                    OnboardingStore.save(result)
                    core.wantsImmediateScan = true
                    withAnimation(.easeInOut) { stage = 2 }
                    showsWelcome = true  // Nach „Alle Daten löschen“ beginnt es wieder vorn.
                }
            }
        }
        .transition(.opacity)
        .fullScreenCover(isPresented: $core.isPaywallPresented) {
            SepalioPaywall { core.isPaywallPresented = false }
                .environment(core)
                .environment(\.theme, AppRecipe.theme)
                .environment(\.locale, PlantLanguage.locale)
                .dynamicTypeSize(...DynamicTypeSize.accessibility3)
                .tint(Herb.jade)
        }
    }
}

extension CoreServices {
    /// Die Bezahlseite zeigen, sobald der Foto-Ablauf darüber ganz geschlossen ist.
    func offerPaywallSoon() {
        Task { @MainActor in
            try? await Task.sleep(for: .milliseconds(700))
            isPaywallPresented = true
        }
    }
}

/// Erste Seite: ein Beispielfoto mit halbem Wasserstand. Farbe, Linie, Tag und Giftangabe sehen genauso aus wie später bei den
/// eigenen Pflanzen, weil sie aus denselben Regeln kommen.
struct WelcomePage: View {
    let onContinue: () -> Void
    @Environment(\.dynamicTypeSize) private var typeSize

    private static let daysLeft = 2
    private var level: Double { Watering.waterLevel(daysLeft: Self.daysLeft, wateredToday: false) ?? 1 }
    private var isLarge: Bool { typeSize.isAccessibilitySize }

    var body: some View {
        GeometryReader { proxy in
            ScrollView {
                VStack(alignment: .leading, spacing: 0) {
                    if isLarge {
                        words.padding(.top, proxy.safeAreaInsets.top + 12)
                        button.padding(.horizontal, 20).padding(.vertical, 20)
                        picture.frame(height: 420)
                    } else {
                        picture.frame(minHeight: 340, maxHeight: .infinity)
                        words
                        button.padding(.horizontal, 20).padding(.top, 22).padding(.bottom, 12)
                    }
                }
                .frame(minHeight: proxy.size.height + proxy.safeAreaInsets.top, alignment: .top)
            }
            .scrollBounceBehavior(.basedOnSize)
            .ignoresSafeArea(edges: .top)
            .overlay(alignment: .top) { TopVeil(height: proxy.safeAreaInsets.top + 12) }
        }
        .herbSheet()
    }

    private var picture: some View {
        WaterPhoto(image: PhotoCache.demo("demo-scan"), level: level, shade: 0.5)
            .overlay {
                GeometryReader { proxy in
                    HStack(alignment: .bottom, spacing: 12) {
                        ExamplePill()
                        Spacer(minLength: 0)
                        // Weißes Schild: Auf dem grauen Teil wäre bloße Schrift je nach Foto schlecht zu lesen.
                        Label(T("q.welcome.days"), systemImage: "drop")
                            .font(HerbFont.scaled(15, weight: .semibold))
                            .foregroundStyle(Herb.shieldInk)
                            .multilineTextAlignment(.trailing)
                            .padding(.horizontal, 10)
                            .padding(.vertical, 4)
                            .background(Capsule().fill(Color.white.opacity(0.92)))
                    }
                    .dynamicTypeSize(...DynamicTypeSize.accessibility1)
                    .padding(.horizontal, 20)
                    .frame(width: proxy.size.width, height: max(0, proxy.size.height * (1 - level) - 12), alignment: .bottom)
                }
            }
            .overlay(alignment: .bottomLeading) {
                VStack(alignment: .leading, spacing: 8) {
                    Text(T("q.welcome.l1"))
                        .herbFont(44, cap: 44)
                        .tracking(-1)
                        .lineLimit(1)
                        .minimumScaleFactor(0.5)
                        .foregroundStyle(.white)
                    ForEach(Household.statements(DemoGarden.toxicity(0), members: []), id: \.text) { item in
                        ToxicShield(level: item.level, text: item.text).dynamicTypeSize(...DynamicTypeSize.accessibility1)
                    }
                }
                .padding(20)
            }
            .accessibilityElement(children: .combine)
    }

    private var words: some View {
        VStack(alignment: .leading, spacing: 8) {
            PageTitle(T("q.welcome.title"))
            Text(T("q.welcome.sub"))
                .font(HerbFont.scaled(17))
                .foregroundStyle(Herb.mute)
                .fixedSize(horizontal: false, vertical: true)
        }
        .padding(.horizontal, 20)
        .padding(.top, 20)
    }

    private var button: some View {
        Button {
            Haptics.tap()
            onContinue()
        } label: { Text(coreText("common.continue")) }
            .buttonStyle(BlockButtonStyle())
            .accessibilityIdentifier("welcome.continue")
    }
}
