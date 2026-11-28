import SwiftUI
import StoreKit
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
    /// `true` direkt nach dem Einstieg, wenn die App sofort die Kamera öffnen soll
    /// (Einstieg `.straightToScan`). Die App setzt den Wert nach dem Öffnen wieder auf `false`.
    public var wantsImmediateScan = false
    /// Zählt gelungene Analysen und besondere Erfolge; steuert die Frage nach einer Bewertung.
    public private(set) var positiveMoments = UserDefaults.standard.integer(forKey: "core.positiveMoments")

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
        // `-shotScan YES` öffnet sofort den Analyse-Ablauf und zeigt ein Beispiel-Ergebnis.
        if UserDefaults.standard.bool(forKey: "shotScan") { wantsImmediateScan = true }
    }

    /// Von der App aufrufen, wenn dem Nutzer etwas gelungen ist (Ziel erreicht, Artikel verkauft ...).
    /// Nach einigen solchen Momenten fragt die App einmal pro Version nach einer Bewertung.
    public func notePositiveMoment() {
        positiveMoments += 1
        UserDefaults.standard.set(positiveMoments, forKey: "core.positiveMoments")
    }

    func noteSuccessfulScan() {
        notePositiveMoment()
    }
}

/// Fragt im passenden Moment nach einer App-Store-Bewertung (Apple zeigt die Frage höchstens dreimal im Jahr).
private struct ReviewPrompt: ViewModifier {
    @Environment(\.requestReview) private var requestReview
    let moments: Int
    let isBusy: Bool

    func body(content: Content) -> some View {
        content.onChange(of: isBusy) { _, busy in
            // Erst fragen, wenn der Nutzer wieder im Hauptbereich ist (nicht mitten im Ergebnis).
            guard !busy, moments >= 4 else { return }
            let version = Bundle.main.object(forInfoDictionaryKey: "CFBundleShortVersionString") as? String ?? "1"
            guard UserDefaults.standard.string(forKey: "core.reviewAskedVersion") != version else { return }
            UserDefaults.standard.set(version, forKey: "core.reviewAskedVersion")
            Task {
                try? await Task.sleep(nanoseconds: 1_200_000_000)
                requestReview()
            }
        }
    }
}

public extension View {
    /// Am Hauptbereich der App anbringen: `isBusy` ist `true`, solange Kamera oder Ergebnis offen sind.
    func reviewPrompt(core: CoreServices, isBusy: Bool) -> some View {
        modifier(ReviewPrompt(moments: core.positiveMoments, isBusy: isBusy))
    }
}

/// Einstieg jeder App: Fragebogen → persönlicher Plan → Bezahlseite → Hauptbereich.
public struct CoreRoot<Plan: View, Main: View>: View {
    @Environment(CoreServices.self) private var core
    @AppStorage(CoreRootStage.storageKey) private var stageRaw = CoreRootStage.questions.rawValue
    @State private var answers = OnboardingStore.load()

    let questions: [OnboardingQuestion]
    let finishTitle: String?
    let onAnswers: (OnboardingAnswers) -> Void
    let plan: (OnboardingAnswers, @escaping () -> Void) -> Plan
    let main: () -> Main

    /// - Parameters:
    ///   - questions: Fragebogen der App (beim Einstieg `.straightToScan` nur wenige Seiten).
    ///   - finishTitle: Beschriftung des letzten Knopfs im Fragebogen; `nil` = "Meinen Plan erstellen".
    ///   - onAnswers: wird nach dem Fragebogen aufgerufen (z. B. um das Ziel zu berechnen und zu speichern).
    ///   - plan: Seite "Dein persönlicher Plan"; ruft `continue` auf, wenn es weitergehen soll.
    ///     Wird beim Einstieg `.straightToScan` nicht gezeigt.
    ///   - main: Hauptbereich der App.
    public init(
        questions: [OnboardingQuestion],
        finishTitle: String? = nil,
        onAnswers: @escaping (OnboardingAnswers) -> Void,
        @ViewBuilder plan: @escaping (OnboardingAnswers, @escaping () -> Void) -> Plan,
        @ViewBuilder main: @escaping () -> Main
    ) {
        self.questions = questions
        self.finishTitle = finishTitle
        self.onAnswers = onAnswers
        self.plan = plan
        self.main = main
    }

    private var stage: CoreRootStage { CoreRootStage(rawValue: stageRaw) ?? .questions }
    private var entry: LayoutVariants.Entry { core.config.theme.layout.entry }

    public var body: some View {
        @Bindable var core = core
        Group {
            switch stage {
            case .questions:
                OnboardingFlow(questions: questions, minimumAge: core.config.minimumAge, initial: answers, finishTitle: finishTitle) { result in
                    answers = result
                    OnboardingStore.save(result)
                    onAnswers(result)
                    if entry == .straightToScan {
                        core.wantsImmediateScan = true
                        withAnimation(.easeInOut) { stageRaw = CoreRootStage.done.rawValue }
                    } else {
                        withAnimation(.easeInOut) { stageRaw = CoreRootStage.plan.rawValue }
                    }
                }
                .transition(.opacity)
            case .plan:
                plan(answers) {
                    if core.purchases.hasAccess || entry != .planThenPaywall {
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
