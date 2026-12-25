import SwiftUI
import PhotoCore

/// Text des Kerns in der Sprache und im Wortlaut der App (`CoreTexts`).
func coreText(_ key: String) -> String { CoreText.current(key) }

func coreText(_ key: String, _ args: CVarArg...) -> String {
    String(format: CoreText.current(key), locale: LanguageSettings.shared.locale, arguments: args)
}

/// Einstieg: erste Seite → Fragebogen → Ihr Betrieb → App. Wie `CoreRoot` des Kerns, aber mit der eigenen Bezahlseite.
struct MetrivaRoot: View {
    /// Dieselbe Stufe wie im Kern: 0 Fragebogen, 1 Betrieb, 2 App.
    @AppStorage("core.stage") private var stage = 0
    @Environment(CoreServices.self) private var core
    @Environment(BillingStore.self) private var store
    @State private var answers = OnboardingStore.load()
    /// Wer im Fragebogen schon weiter war, sieht die erste Seite nicht noch einmal.
    @State private var showsWelcome = MetrivaRoot.startsWithWelcome

    private static var startsWithWelcome: Bool {
        let saved = UserDefaults.standard
        return saved.integer(forKey: "core.onboarding.index") == 0 && saved.integer(forKey: "shotQuestion") == 0
    }

    var body: some View {
        @Bindable var core = core
        Group {
            switch stage {
            case 2:
                RootView()
            case 1:
                BusinessPlanView(answers: answers) { withAnimation { stage = 2 } }
            case 0 where showsWelcome:
                WelcomePage { withAnimation(.easeInOut) { showsWelcome = false } }
            default:
                OnboardingFlow(questions: AppRecipe.questions, minimumAge: core.config.minimumAge,
                               initial: OnboardingStore.load(), finishTitle: T("q.finish")) { result in
                    answers = result
                    OnboardingStore.save(result)
                    AppRecipe.apply(result, to: store)
                    withAnimation(.easeInOut) { stage = 1 }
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
