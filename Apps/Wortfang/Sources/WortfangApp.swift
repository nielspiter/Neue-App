import SwiftUI
import PhotoCore

@main
struct WortfangApp: App {
    @State private var core: CoreServices
    @State private var store = WortSpeicher()
    /// Offener Reiter; liegt hier, damit er einen Wechsel der App-Sprache übersteht.
    @State private var tab = "today"
    /// Gewählte Sprache (Ich → Sprache der App); ein Wechsel zeichnet alles neu.
    @AppStorage(AppSprache.key) private var language = ""

    /// Einstieg gesehen; `core.stage` ist der Stand im Kern (0 = noch vor der ersten Frage).
    @AppStorage(EinstiegView.storageKey) private var einstiegGesehen = false
    @AppStorage("core.stage") private var stage = 0

    /// Sprachfrage dieses Durchgangs beantwortet; `core.onboarding.index` ist die offene Frage des Kerns.
    @AppStorage(SprachFrageView.storageKey) private var spracheGefragt = false
    @AppStorage("core.onboarding.index") private var frage = 0

    init() {
        // Bildschirmfotos: `-shotStage 0` zeigt den Einstieg, mit `-shotIntro YES` gleich die Sprachfrage, mit `-shotQuestion` die Fragen danach.
        if UserDefaults.standard.string(forKey: "shotStage") == "0" {
            UserDefaults.standard.set(UserDefaults.standard.bool(forKey: "shotIntro"), forKey: EinstiegView.storageKey)
            UserDefaults.standard.set(UserDefaults.standard.object(forKey: "shotQuestion") != nil, forKey: SprachFrageView.storageKey)
        }
        AppSprache.anwenden()
        // Beispiel-Ergebnis für den Demo-Modus (ohne Proxy-Adresse) und für Bildschirmfotos.
        let demo = DemoDaten.ergebnisURL.flatMap { try? Data(contentsOf: $0) }
        _core = State(initialValue: CoreServices(config: AppRecipe.config, paywall: AppRecipe.paywall, demoResult: demo))
    }

    var body: some Scene {
        WindowGroup {
            Group {
                if EinstiegView.faellig(stage: stage, gesehen: einstiegGesehen) {
                    EinstiegView { withAnimation(.easeInOut(duration: 0.25)) { einstiegGesehen = true } }
                } else if stage == 0 && !spracheGefragt {
                    SprachFrageView(bisher: OnboardingStore.load()["target"], onWahl: merkeSprache)
                } else {
                    CoreRoot(
                        questions: AppRecipe.questions,
                        finishTitle: T("q.finish"),
                        onAnswers: { AppRecipe.apply($0) },
                        plan: { answers, next in
                            PlanView(answers: answers, onContinue: next)
                        },
                        main: { RootView(tab: $tab) }
                    )
                    .overlay(alignment: .topLeading) { if stage == 0 && frage == 0 { zurueck } }
                }
            }
            .environment(core)
            .environment(store)
            .environment(\.theme, AppRecipe.theme)
            .environment(\.locale, AppSprache.locale)
            .environment(\.paywallPage, { close in AnyView(PictolexPaywall(onClose: close)) })
            .id(language)
            // „Einführung noch einmal zeigen“ beginnt wieder mit der Sprache.
            .onChange(of: stage) { _, neu in if neu != 0 { spracheGefragt = false } }
            .task(id: language) {
                // Texte der Bezahlseite in der gewählten Sprache.
                core.paywall = AppRecipe.paywall
            }
        }
    }

    /// Die Antwort liegt bei den übrigen Antworten des Fragebogens, damit Plan und App sie kennen.
    private func merkeSprache(_ code: String) {
        var antworten = OnboardingStore.load()
        antworten["target"] = code
        OnboardingStore.save(antworten)
        UserDefaults.standard.set(code, forKey: Lernsprache.key)
        withAnimation(.easeInOut(duration: 0.25)) { spracheGefragt = true }
    }

    /// Von der ersten Frage des Kerns zurück zur Sprache, an der Stelle seines eigenen Zurück-Knopfs.
    private var zurueck: some View {
        Button {
            Haptics.tap()
            withAnimation(.easeInOut(duration: 0.25)) { spracheGefragt = false }
        } label: {
            Image(systemName: "chevron.left")
                .font(.headline)
                .foregroundStyle(Stil.tinte)
                .frame(width: 44, height: 44)
                .background(Circle().fill(Stil.flaeche))
                .contentShape(Circle())
        }
        .buttonStyle(.plain)
        .accessibilityLabel(T("common.back"))
        .padding(.leading, 18)
        .padding(.top, 10)
    }
}
