import SwiftUI
import PhotoCore
import UserNotifications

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
    @AppStorage(GrundFrageView.storageKey) private var grundGefragt = false

    init() {
        // Bildschirmfotos: `-shotStage 0` zeigt den Einstieg, mit `-shotIntro YES` gleich die Sprachfrage, mit `-shotQuestion 0` die Frage
        // nach dem Grund, mit höherer Zahl die Fragen des Kerns.
        if UserDefaults.standard.string(forKey: "shotStage") == "0" {
            UserDefaults.standard.set(UserDefaults.standard.bool(forKey: "shotIntro"), forKey: EinstiegView.storageKey)
            UserDefaults.standard.set(UserDefaults.standard.object(forKey: "shotQuestion") != nil, forKey: SprachFrageView.storageKey)
            UserDefaults.standard.set(UserDefaults.standard.integer(forKey: "shotQuestion") > 0, forKey: GrundFrageView.storageKey)
        }
        AppSprache.anwenden()
        UNUserNotificationCenter.current().delegate = OpenAppReminders.shared
        // Ohne Adresse des Netzdienstes meldet der Kern ehrlich, dass keine Auswertung möglich ist. Ein Beispiel gibt es nur für Bildschirmfotos.
        _core = State(initialValue: CoreServices(config: AppRecipe.config, paywall: AppRecipe.paywall, demoResult: DemoDaten.beispiel()))
    }

    var body: some Scene {
        WindowGroup {
            Group {
                if EinstiegView.faellig(stage: stage, gesehen: einstiegGesehen) {
                    EinstiegView { withAnimation(.easeInOut(duration: 0.25)) { einstiegGesehen = true } }
                } else if stage == 0 && !spracheGefragt {
                    SprachFrageView(bisher: OnboardingStore.load()["target"], onWahl: merkeSprache)
                } else if stage == 0 && !grundGefragt {
                    GrundFrageView(bisher: OnboardingStore.load()["reason"], sprache: OnboardingStore.load()["target"] ?? Lernsprache.standard,
                                   onWahl: merkeGrund)
                        .overlay(alignment: .topLeading) { zurueck { spracheGefragt = false } }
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
                    .overlay(alignment: .topLeading) { if stage == 0 && frage == 0 { zurueck { grundGefragt = false } } }
                }
            }
            .environment(core)
            .environment(store)
            .environment(\.theme, AppRecipe.theme)
            .environment(\.locale, AppSprache.locale)
            .environment(\.paywallPage, { close in AnyView(PictolexPaywall(onClose: close)) })
            .id(language)
            // „Einführung noch einmal zeigen“ beginnt wieder mit der Sprache.
            .onChange(of: stage) { _, neu in
                guard neu != 0 else { return }
                spracheGefragt = false
                grundGefragt = false
            }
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

    private func merkeGrund(_ grund: String) {
        var antworten = OnboardingStore.load()
        antworten["reason"] = grund
        OnboardingStore.save(antworten)
        withAnimation(.easeInOut(duration: 0.25)) { grundGefragt = true }
    }

    /// Eine Frage zurück, an der Stelle, an der auch der Kern seinen Zurück-Knopf hat.
    private func zurueck(_ schritt: @escaping () -> Void) -> some View {
        Button {
            Haptics.tap()
            withAnimation(.easeInOut(duration: 0.25)) { schritt() }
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

/// Fällige Erinnerungen auch zeigen, wenn die App gerade offen ist: iOS verschluckt sie sonst. Ohne Ton: Nachsprechen und Vorlesen laufen weiter.
final class OpenAppReminders: NSObject, UNUserNotificationCenterDelegate {
    static let shared = OpenAppReminders()

    func userNotificationCenter(_ center: UNUserNotificationCenter, willPresent notification: UNNotification,
                                withCompletionHandler completionHandler: @escaping (UNNotificationPresentationOptions) -> Void) {
        completionHandler([.banner, .list])
    }
}
