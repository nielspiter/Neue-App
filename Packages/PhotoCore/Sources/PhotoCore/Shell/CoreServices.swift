import SwiftUI
import Observation

/// Alle gemeinsamen Dienste einer App an einer Stelle. Die App erzeugt sie einmal
/// und gibt sie mit `.environment(core)` an alle Ansichten weiter.
@MainActor
@Observable
public final class CoreServices {
    public let config: AppConfig
    public let purchases: Purchases
    public let gate: AccessGate
    public let analysis: AnalysisClient
    /// Inhalt der Bezahlseite; die App passt ihn z. B. nach dem Fragebogen an.
    public var paywall: PaywallContent
    /// Bezahlseite von überall öffnen.
    public var isPaywallPresented = false

    public init(config: AppConfig, paywall: PaywallContent, demoResult: Data? = nil) {
        // Nur für automatische Bildschirmfotos in der CI: Startargument `-shotStage 0|1|2`.
        if let stage = UserDefaults.standard.string(forKey: "shotStage").flatMap(Int.init) {
            UserDefaults.standard.set(stage, forKey: CoreRootStage.storageKey)
        }
        self.config = config
        self.paywall = paywall
        let purchases = Purchases(config: config.subscriptions)
        self.purchases = purchases
        self.gate = AccessGate(purchases: purchases, freeScans: config.freeScans)
        self.analysis = AnalysisClient(appID: config.id, proxy: config.proxy, demoResult: demoResult)
        // Ebenfalls nur für Bildschirmfotos: `-showPaywall YES` öffnet die Bezahlseite sofort.
        if UserDefaults.standard.bool(forKey: "showPaywall") { isPaywallPresented = true }
    }
}

/// Einstieg jeder App: Fragebogen → persönlicher Plan → Bezahlseite → Hauptbereich.
public struct CoreRoot<Plan: View, Main: View>: View {
    @Environment(CoreServices.self) private var core
    @AppStorage(CoreRootStage.storageKey) private var stageRaw = CoreRootStage.questions.rawValue
    @State private var answers = OnboardingStore.load()

    let questions: [OnboardingQuestion]
    let onAnswers: (OnboardingAnswers) -> Void
    let plan: (OnboardingAnswers, @escaping () -> Void) -> Plan
    let main: () -> Main

    /// - Parameters:
    ///   - questions: Fragebogen der App.
    ///   - onAnswers: wird nach dem Fragebogen aufgerufen (z. B. um das Ziel zu berechnen und zu speichern).
    ///   - plan: Seite "Dein persönlicher Plan"; ruft `continue` auf, wenn es weitergehen soll.
    ///   - main: Hauptbereich der App.
    public init(
        questions: [OnboardingQuestion],
        onAnswers: @escaping (OnboardingAnswers) -> Void,
        @ViewBuilder plan: @escaping (OnboardingAnswers, @escaping () -> Void) -> Plan,
        @ViewBuilder main: @escaping () -> Main
    ) {
        self.questions = questions
        self.onAnswers = onAnswers
        self.plan = plan
        self.main = main
    }

    private var stage: CoreRootStage { CoreRootStage(rawValue: stageRaw) ?? .questions }

    public var body: some View {
        @Bindable var core = core
        Group {
            switch stage {
            case .questions:
                OnboardingFlow(questions: questions, minimumAge: core.config.minimumAge, initial: answers) { result in
                    answers = result
                    OnboardingStore.save(result)
                    onAnswers(result)
                    withAnimation(.easeInOut) { stageRaw = CoreRootStage.plan.rawValue }
                }
                .transition(.opacity)
            case .plan:
                plan(answers) {
                    if core.purchases.hasAccess {
                        withAnimation { stageRaw = CoreRootStage.done.rawValue }
                    } else {
                        core.isPaywallPresented = true
                    }
                }
                .transition(.opacity)
            case .done:
                main().transition(.opacity)
            }
        }
        .tint(core.config.theme.accent)
        .environment(\.theme, core.config.theme)
        .fullScreenCover(isPresented: $core.isPaywallPresented, onDismiss: {
            if stage == .plan { withAnimation { stageRaw = CoreRootStage.done.rawValue } }
        }) {
            PaywallView(content: core.paywall) { core.isPaywallPresented = false }
                .environment(\.theme, core.config.theme)
                .environment(core)
        }
    }
}

public extension CoreServices {
    /// Alles zurücksetzen: Fragebogen beginnt neu. Daten der App löscht die App selbst.
    func resetOnboarding() {
        OnboardingStore.reset()
    }
}
