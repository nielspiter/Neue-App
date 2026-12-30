import SwiftUI
import PhotoCore

/// Text des Kerns in der Sprache und im Wortlaut der App (`CoreTexts`).
func coreText(_ key: String) -> String { CoreText.current(key) }

func coreText(_ key: String, _ args: CVarArg...) -> String {
    String(format: CoreText.current(key), locale: LanguageSettings.shared.locale, arguments: args)
}

/// Einstieg: erste Seite → Fragebogen → App. Wie `CoreRoot` des Kerns, aber mit der eigenen Bezahlseite.
struct MetrivaRoot: View {
    /// Dieselbe Stufe wie im Kern: 0 Fragebogen, 2 App. Stufe 1 war eine Zwischenseite ohne Eingabe; wer dort stand, ist fertig.
    @AppStorage("core.stage") private var stage = 0
    @Environment(CoreServices.self) private var core
    @Environment(BillingStore.self) private var store
    /// Wer im Fragebogen schon weiter war, sieht die erste Seite nicht noch einmal.
    @State private var showsWelcome = MetrivaRoot.startsWithWelcome

    private static var startsWithWelcome: Bool {
        let saved = UserDefaults.standard
        return saved.integer(forKey: AppRecipe.questionIndexKey) == 0 && saved.integer(forKey: "shotQuestion") == 0
    }

    var body: some View {
        @Bindable var core = core
        Group {
            switch stage {
            case 1, 2:
                RootView()
            case 0 where showsWelcome:
                WelcomePage { withAnimation(.easeInOut) { showsWelcome = false } }
            default:
                OnboardingFlow(questions: AppRecipe.questions, minimumAge: core.config.minimumAge,
                               initial: OnboardingStore.load(), finishTitle: T("q.finish")) { result in
                    var result = result
                    result["trade"] = nil  // „Fragen neu beantworten“: Das Gewerk fragt das nächste „Aus Foto“ wieder.
                    OnboardingStore.save(result)
                    AppRecipe.apply(result, to: store)
                    withAnimation(.easeInOut) { stage = 2 }
                    showsWelcome = true  // „Fragen neu beantworten“ beginnt wieder vorn
                }
            }
        }
        .transition(.opacity)
        .tint(core.config.theme.accent)
        .environment(\.theme, core.config.theme)
        .fullScreenCover(isPresented: $core.isPaywallPresented) {
            MetrivaPaywall { core.isPaywallPresented = false }
                .environment(\.theme, core.config.theme)
                .environment(core)
                .environment(store)
                .environment(\.locale, LanguageSettings.shared.locale)
                .environment(\.calendar, .inApp)
        }
    }
}

extension CoreServices {
    /// Die Bezahlseite zeigen, sobald der Foto-Ablauf darüber ganz geschlossen ist.
    func offerPaywallSoon() {
        Task { @MainActor in
            try? await Task.sleep(nanoseconds: 700_000_000)
            isPaywallPresented = true
        }
    }
}
