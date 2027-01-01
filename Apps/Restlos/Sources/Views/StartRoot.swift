import SwiftUI
import PhotoCore

/// Einstieg: Fragebogen, eigene Seite danach, dann die App. Wie `CoreRoot`, aber mit der eigenen Bezahlseite (`AppPaywall`)
/// und, in größter Schrift, mit Antworten untereinander statt in schmalen Kacheln.
struct StartRoot: View {
    @Environment(CoreServices.self) private var core
    @Environment(\.dynamicTypeSize) private var typeSize
    /// Schlüssel und Werte wie im Kern (0 = Fragebogen, 1 = Seite danach, 2 = fertig), damit `core.resetOnboarding()` und die
    /// Bildschirmfotos (`-shotStage`) wirken und niemand nach einem Update neu beginnt.
    @AppStorage("core.stage") private var stage = 0
    @State private var answers = OnboardingStore.load()

    var body: some View {
        @Bindable var core = core
        Group {
            switch stage {
            case 1:
                KitchenProfileView(answers: answers) { withAnimation { stage = 2 } }
                    .transition(.opacity)
            case 2:
                RootView().transition(.opacity)
            default:
                questions.transition(.opacity)
            }
        }
        .tint(core.config.theme.accent)
        .environment(\.theme, core.config.theme)
        .fullScreenCover(isPresented: $core.isPaywallPresented, onDismiss: {
            if stage == 1 { withAnimation { stage = 2 } }
        }) {
            AppPaywall { core.isPaywallPresented = false }
                .environment(\.theme, core.config.theme)
                .environment(core)
        }
    }

    /// Größte Schrift: Antworten über die ganze Breite, sonst bricht „Anfänger“ auf drei Zeilen um.
    private var questionTheme: Theme {
        var theme: Theme = core.config.theme
        if typeSize.isAccessibilitySize { theme.layout.onboardingOptions = .rows }
        return theme
    }

    private var questions: some View {
        // Frisch gelesen statt `answers` (Stand beim Start der App): Nach „Alle Daten löschen“ stünden sonst die alten Angaben,
        // auch Allergien, wieder im Fragebogen.
        OnboardingFlow(questions: AppRecipe.questions, minimumAge: core.config.minimumAge, initial: OnboardingStore.load()) { result in
            answers = result
            OnboardingStore.save(result)
            withAnimation(.easeInOut) { stage = 1 }
        }
        .environment(\.theme, questionTheme)
        // Größer bräche auch auf ganzer Breite jedes längere Wort mitten im Wort um.
        .dynamicTypeSize(...DynamicTypeSize.accessibility3)
    }
}

/// „Angaben ändern“ im Profil: wieder zum Fragebogen, die bisherigen Antworten bleiben angekreuzt und gespeichert.
enum ProfileRedo {
    static func start() {
        let kept: OnboardingAnswers = OnboardingStore.load()
        OnboardingStore.reset()
        OnboardingStore.save(kept)
    }
}

/// Vor der Kamera: Sind die Gratis-Fotos verbraucht, steht hier die eigene Bezahlseite. Mit Abo geht es gleich zur Kamera weiter. Wer
/// einmal durch ist, wird nicht mehr unterbrochen, auch wenn dabei das letzte Gratis-Foto verbraucht wird.
struct ScanGate<Content: View>: View {
    @Environment(CoreServices.self) private var core
    let onClose: () -> Void
    @ViewBuilder let content: () -> Content
    @State private var isOpen = false

    var body: some View {
        Group {
            if isOpen || core.gate.canScan {
                content().onAppear { isOpen = true }
            } else {
                AppPaywall { if !core.gate.canScan { onClose() } }
            }
        }
    }
}
