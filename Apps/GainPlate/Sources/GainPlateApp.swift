import SwiftUI
import SwiftData
import PhotoCore
import UserNotifications

/// Bildet die Bezahlseite neu, wenn die Schrift in die Bedienungshilfen-Größen wechselt oder daraus zurück.
private struct PaywallTypeSize: ViewModifier {
    let core: CoreServices
    @Environment(\.dynamicTypeSize) private var typeSize

    func body(content: Content) -> some View {
        content.onChange(of: typeSize.isAccessibilitySize, initial: true) { _, isLarge in
            core.paywall = Recipe.paywall(largeType: isLarge)
        }
    }
}

@main
struct GainPlateApp: App {
    @State private var core: CoreServices
    @State private var planStore: PlanStore
    @State private var badges = BadgeStore(badges: Recipe.badges)
    /// Schnellaktionen auf dem App-Symbol (QuickActions.swift).
    @UIApplicationDelegateAdaptor(GainPlateAppDelegate.self) private var appDelegate

    init() {
        UNUserNotificationCenter.current().delegate = OpenAppReminders.shared
        // Nachprüfung 28.12. (N1): das Beispiel-Ergebnis nur für automatische Bildschirmfotos und Bedien-Tests.
        let demo: Data? = DemoAnswer.isAllowed()
            ? Bundle.main.url(forResource: "DemoMeal", withExtension: "json").flatMap { try? Data(contentsOf: $0) } : nil
        // GP-0374: Beispiel-Ergebnis in der gewählten Sprache (die Datei ist deutsch).
        let store = PlanStore()
        _planStore = State(initialValue: store)
        // GP-0370: Kern-Texte (Bezahlseite, Kamera …) in der in der App gewählten Sprache.
        let services = CoreServices(config: Recipe.config, paywall: Recipe.paywall(), demoResult: demo.map(MealAnalysis.localizedDemo))
        // GP-0387: eigene Bezahlseite statt der des Kerns.
        Z2PaywallDoor.shared.takeOver(services)
        _core = State(initialValue: services)
        CoreLanguage.apply()
        // GP-0358: Sollbereich ab Werk an (Annahme 14.12.), eigene Wahl bleibt.
        Z2TargetRange.seedFactoryOn()
        ScreenshotSupport.seedOnboardingGoalIfRequested()
        ScreenshotSupport.seedPendingIfRequested()
        // N7: Stände aus früheren Fassungen, in denen sich beide Orte der Gesundheits-Angabe widersprechen.
        HealthAnswer.reconcile(planStore: store)
    }

    var body: some Scene {
        WindowGroup {
            // F9: „Willkommen“ (`S-START`) mit „Vorhandene Sicherung einlesen“ vor dem Fragebogen des Kerns.
            FirstStartGate {
            CoreRoot(
                questions: Recipe.activeQuestions,
                onAnswers: { result in
                    // N7: Angabe an beiden Orten; ohne Antwort bleibt die bisherige.
                    let answers: OnboardingAnswers = HealthAnswer.adopt(result)
                    // Neuer Plan: Eine offene Frage zum alten Eiweißziel gilt nicht mehr.
                    UserDefaults.standard.removeObject(forKey: HealthProtein.pendingKey)
                    // GP-0114: Antwort „Apple Health verbinden“ aus dem Fragebogen steuert das vorhandene Angebot danach.
                    NewQuestionnaire.applyHealthChoice(answers)
                    // GP-0116: „Ja“ bei „Verbrannte Kalorien zum Tagesziel?“ schaltet das Lesen der aktiven Energie ein.
                    Z2Activity.applyAnswer(answers)
                    // GP-0345: Wer den ersten Plan bekommt, kannte die alte Regel nie: Karte „Neu: dein Sollbereich“ gilt als gesehen.
                    Z2StartDone.applyRangeIntro(hadPlan: planStore.plan != nil)
                    // Paket P8 (Nr. 43): Trainingsart und Eiweiß-Vorliebe verfeinern den Plan.
                    let made: GainPlan = P8Questionnaire.adjust(GainPlan.make(from: NewQuestionnaire.planAnswers(answers)), answers: answers)
                    // N8: selbst gesetzte Tagesziele bleiben auch hier; der Plan fragt danach mit beiden Zahlen.
                    planStore.plan = OwnTargets.afterQuestionnaire(made, old: planStore.plan)
                    // N10: Der Schutz geht vor, mit Meldung.
                    TargetPriority.protect(planStore: planStore, currentKg: made.startWeight)
                },
                plan: { _, next in
                    // Paket P8: vor dem Plan die Grundlagen (überspringbar) und einmal das Angebot „Apple Health verbinden“.
                    P8StartSteps {
                        // GP-0133: in Stufe 2 vor dem Plan das Tempo als Schieber (Nr. 16) und die Mitteilungs-Vorschau (Nr. 25).
                        Z2StartSteps {
                        // Nach dem Plan sofort das erste Foto. Ohne Test und Premium zeigt `RootView.openScan` statt der Kamera
                        // einmal die Erklärung mit Beispiel und „Von Hand eintragen“ (Bezahlmodell 30.11.2026, `PremiumGate`).
                        PlanRevealView(onContinue: {
                            if !core.purchases.hasAccess { core.wantsImmediateScan = true }
                            next()
                        })
                        }
                    }
                },
                main: {
                    RootView()
                }
            )
            }
            .z2PaywallCover(core)
            .environment(core)
            .environment(planStore)
            .environment(badges)
            .environment(\.theme, Recipe.theme)
            // GP-0357: Sprache in der App wählen; Wechsel wirkt sofort (zeichnet alles neu).
            // GP-0372: Bezahlseite und Kamera wechseln mit (vorher erst beim nächsten Öffnen).
            .environment(\.paywallHero, AnyView(Z2PaywallHero(showsNumbers: !GateState.current(plan: planStore.plan).numberFree)))
            .appLanguageRoot {
                core.paywall = Recipe.paywall(largeType: UIApplication.shared.preferredContentSizeCategory.isAccessibilityCategory)
            }
            // GP-0381: in größter Schrift ohne Monatspreis über dem Jahrespreis.
            .modifier(PaywallTypeSize(core: core))
            // GP-0120: „Sprache ändern“ im Fragebogen öffnet die iPhone-Einstellungen der App.
            .z2LanguageStepOpener()
            // GP-0063 (D233): eigene Hell/Dunkel-Wahl, nur Stufe 2; sonst System.
            .z2AppearanceRoot()
            // Design Etappe 2 „Orange nur für das Wichtigste“: Schalter in der ruhigen Systemfarbe statt im Orange.
            .toggleStyle(SwitchToggleStyle(tint: Color(.systemGreen)))
        }
        // Eine Liste für Speicher und Sicherung (`GainPlateStore.modelTypes` in Backup.swift, G-28).
        .modelContainer(for: GainPlateStore.modelTypes)
    }
}

/// Ist die App gerade offen, zeigt iOS eine fällige Mitteilung nur, wenn die App es ausdrücklich will. Sonst gingen Essens- und
/// Wiege-Erinnerung, der Wochenbericht und die Erinnerung vor dem Ende des Tests verloren.
final class OpenAppReminders: NSObject, UNUserNotificationCenterDelegate {
    /// Die Mitteilungszentrale hält ihren Delegaten nicht fest.
    static let shared = OpenAppReminders()

    func userNotificationCenter(_ center: UNUserNotificationCenter, willPresent notification: UNNotification,
                                withCompletionHandler completionHandler: @escaping (UNNotificationPresentationOptions) -> Void) {
        completionHandler([.banner, .list, .sound])
    }
}
