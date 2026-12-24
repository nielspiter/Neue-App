import SwiftUI
import PhotoCore

/// Das "Rezept" dieser App: alles, was sie vom Kern unterscheidet.
enum AppRecipe {
    static let appID = "exercise"

    /// Weiß, ein Orange als einziger Akzent, Haarlinien statt Schatten, keine Verläufe (Design-Vorgabe Stand 12/2026);
    /// Schriften Plus Jakarta Sans/Outfit (Brand.swift). Menü-Aufbau weiter nach Zeile „Haltungscheck“ (docs/VARIANTEN.md).
    static let theme: Theme = {
        var theme = baseTheme
        theme.typeface = Brand.typeface
        theme.page = Brand.page
        return theme
    }()

    private static let baseTheme = Theme(
        accent: Brand.accent,
        accentSecondary: Brand.accent,
        onAccent: Brand.onAccent,
        fontDesign: .default,
        cornerRadius: Brand.corner,
        scanSymbol: "figure.strengthtraining.functional",
        surface: .outlined,
        buttonShape: .capsule,
        buttonFill: .solid,
        backdrop: .plain,
        headingWeight: .semibold,
        layout: LayoutVariants(
            shell: .classic,
            onboardingProgress: .segments,
            onboardingOptions: .rows,
            onboardingCentered: false,
            entry: .planThenMain,
            paywall: .calm,
            discovery: .rings,
            captureFrame: .corners,
            roadmap: .timeline,
            profile: .list
        )
    )

    static let config = AppConfig(
        id: appID,
        displayName: "Setfolio",
        theme: theme,
        // Gratis-KI-Checks gibt es nur mit Foto-Prüfung. Version 1.0 (`Features`): 0, damit der Kern keinen
        // Zähler „Gratis-Auswertungen“ zeigt. Abo-Inhalt dann: mehr Routinen und eigene Übungen.
        freeScans: Features.aiPhotoCheck ? 3 : 0,
        subscriptions: SubscriptionConfig(
            yearlyID: "haltungscheck.premium.yearly",
            monthlyID: "haltungscheck.premium.monthly",
            trialDays: 7,
            sampleYearlyPrice: 21.99,
            sampleMonthlyPrice: 2.99
        ),
        legal: LegalLinks(
            privacy: URL(string: "https://nielspiter.github.io/Neue-App/haltungscheck/privacy.html")!,
            terms: LegalLinks.appleStandardTerms,
            support: URL(string: "https://nielspiter.github.io/Neue-App/haltungscheck/support.html")
        ),
        minimumAge: 16,
        showsEatingDisorderHelp: false,
        showsMedicalDisclaimer: true,
        proxy: proxyConfig(aiPhotoCheck: Features.aiPhotoCheck),
        // Ohne Foto-Prüfung gibt es keinen KI-Dienst; der Kern würde sonst seinen Standard nennen.
        aiService: Features.aiPhotoCheck ? .fromInfoPlist() : AIService(
            name: "Setfolio",
            privacy: URL(string: "https://nielspiter.github.io/Neue-App/haltungscheck/privacy.html")!
        ),
        texts: kernTexts,
        // Version 1.0 schickt nichts an einen KI-Dienst: keine Zeilen zu Zustimmung und Dienst in den Einstellungen.
        usesAI: Features.aiPhotoCheck
    )

    /// Adresse des Vermittlungs-Dienstes für die KI-Foto-Prüfung. Ist sie aus (Version 1.0, `Features`), bekommt der
    /// Kern keine Adresse und kein Beispiel-Ergebnis: Dann bricht jede Auswertung vor dem Versand ab
    /// (`AnalysisError.notConfigured`), und die App schickt keine einzige Anfrage ins Netz (Messlatte A17,
    /// Test `testNoRequestWhenPhotoCheckIsOff`). Nur über diese Adresse schickt der Kern Fotos oder Angaben zur Auswertung.
    static func proxyConfig(aiPhotoCheck: Bool, configured: ProxyConfig = .fromInfoPlist()) -> ProxyConfig {
        aiPhotoCheck ? configured : ProxyConfig(baseURL: nil, sharedSecret: "")
    }

    /// Beispiel-Ergebnis für den Kern, solange kein Vermittlungs-Dienst eingerichtet ist; ohne Foto-Prüfung keines.
    static func demoResult(aiPhotoCheck: Bool, bundle: Bundle = .main) -> Data? {
        guard aiPhotoCheck else { return nil }
        return bundle.url(forResource: "DemoTechnique", withExtension: "json").flatMap { try? Data(contentsOf: $0) }
    }

    /// Preis-Hinweis des Kerns im Fragebogen: Ohne Gratis-Auswertungen (`freeScans` 0) sagt der Kern sonst
    /// „Auswertungen gehören zu Premium“. In Version 1.0 verkauft das Abo aber keine Auswertungen, sondern mehr
    /// Routinen und eigene Übungen. Schlüssel und Platzhalter wie im Kern (`OnboardingFlow.priceHint`).
    static var kernTexts: [String: String] {
        guard !Features.aiPhotoCheck else { return [:] }
        return [
            "onboarding.price.nofree": T("kern.price.nofree"),
            "onboarding.price.nofree.trial": T("kern.price.nofree.trial"),
            "onboarding.price.nofree.unknown": T("kern.price.nofree.unknown"),
            // Der Kern spricht von einem KI-Dienst, der Fotos bekommt. Setfolio sendet nichts, also steht das auch so da.
            "settings.privacy.title": T("kern.privacy.title"),
            "settings.privacy.body": T("kern.privacy.body"),
            "settings.consent.none": T("kern.consent.none"),
            "consent.privacyOf": T("kern.consent.privacy"),
            "settings.delete.message": T("kern.delete.message"),
            "settings.noFree": T("kern.nofree"),
            // Kurz genug, dass die drei Links der Bezahlseite in eine Zeile passen.
            "paywall.restore": T("kern.link.restore"),
            "paywall.terms": T("kern.link.terms"),
            "paywall.privacy": T("kern.link.privacy")
        ]
    }

    /// Bezahlseite des Tagebuchs. Die Überschrift nennt genau, was das Abo freischaltet (keine Übungszahl aus dem
    /// alten Technikplan, kein „unbegrenzt“).
    /// Version 1.0 ohne KI-Foto-Prüfung (`Features`): kein KI-Check in Überschrift und Liste; das Abo schaltet nur
    /// mehr Routinen und eigene Übungen frei.
    static func paywall() -> PaywallContent {
        PaywallContent(
            headline: Features.aiPhotoCheck ? T("paywall.headline") : T("paywall.headline.diary"),
            subheadline: Features.aiPhotoCheck ? T("paywall.sub") : T("paywall.sub.diary"),
            benefits: paywallBenefits(aiPhotoCheck: Features.aiPhotoCheck),
            symbol: "dumbbell",
            freeNote: Features.aiPhotoCheck ? nil : T("paywall.free.diary")
        )
    }

    static func paywallBenefits(aiPhotoCheck: Bool) -> [PaywallBenefit] {
        var list = [
            PaywallBenefit(systemImage: "clock.arrow.circlepath", text: T("paywall.b.history"), freeValue: "✓"),
            PaywallBenefit(systemImage: "list.bullet.rectangle.fill", text: T("paywall.b.faults"), freeValue: "\(FreeLimits.routines)"),
            PaywallBenefit(systemImage: "dumbbell.fill", text: T("paywall.b.progress"), freeValue: "\(FreeLimits.customLifts)")
        ]
        if aiPhotoCheck {
            list.append(PaywallBenefit(systemImage: "angle", text: T("paywall.b.angles"), freeValue: "3×"))
        }
        list.append(PaywallBenefit(systemImage: "video.fill", text: T("paywall.b.video"), freeValue: "✓"))
        list.append(PaywallBenefit(systemImage: "lock.shield.fill",
                                   text: aiPhotoCheck ? T("paywall.b.private") : T("paywall.b.private.diary")))
        return list
    }

    /// Analyse-Ablauf für eine Übung: Foto von der Seite, optional von vorn.
    static func scanConfig(exercise: Exercise, plan: TechniquePlan?, previous: TechniqueCheck?) -> ScanFlowConfig {
        ScanFlowConfig(
            title: exercise.title,
            tips: [T("scan.tip.side"), exercise.checkpoint, T("scan.tip.timer")],
            analyzingSteps: [T("scan.step.1"), T("scan.step.2"), T("scan.step.3"), T("scan.step.4")],
            descriptionPrompt: T("scan.describe"),
            extraShots: [
                ExtraShot(title: T("scan.extra.start"), hint: T("scan.extra.start.hint")),
                ExtraShot(title: T("scan.extra.front"), hint: T("scan.extra.front.hint"))
            ],
            // Letztes Foto derselben Übung durchscheinend in der Kamera: gleiche Position, vergleichbarer Verlauf.
            // Beim ersten Mal ein Umriss, wie man stehen soll (seitlich, ganzer Körper im Bild).
            referenceImages: [previous.flatMap { $0.photo }.flatMap(UIImage.init(data:)) ?? OutlineArt.image(for: exercise)],
            context: { analysisContext(exercise: exercise, plan: plan, previous: previous) }
        )
    }

    /// Angaben für die KI (Datenblatt in APP.md). Keine Namen. Frühere Fehler werden bewusst nicht mitgeschickt,
    /// damit sie das neue Urteil nicht färben; der Vergleich mit früher passiert auf dem iPhone.
    static func analysisContext(exercise: Exercise, plan: TechniquePlan?, previous: TechniqueCheck?, now: Date = .now) -> [String: String] {
        var context: [String: String] = [
            "exercise": exercise.rawValue,
            "checkpoint": exercise.checkpointPrompt,
            "photos": "side view of the key position, then optional side view of the start position, then optional front view"
        ]
        if let plan {
            context["experience"] = plan.experience
        }
        return context
    }

    /// Bei jedem Aufruf neu, damit die Texte der gewählten Sprache folgen.
    static var badges: [Badge] { badges(aiPhotoCheck: Features.aiPhotoCheck) }

    /// Ohne Foto-Prüfung (1.0) nur Abzeichen, die sich mit Videos erreichen lassen, und kein „behoben“ aus einer Schätzung.
    static func badges(aiPhotoCheck: Bool) -> [Badge] {
        guard !aiPhotoCheck else { return photoBadges }
        return photoBadges.filter { !["one_fault", "no_fault", "two_fewer"].contains($0.id) }.map { badge in
            guard badge.id == "fault_fixed" else { return badge }
            return Badge(id: badge.id, title: T("badge.fault_fixed.video"), detail: T("badge.fault_fixed.video.d"),
                         systemImage: "video.fill")
        }
    }

    private static var photoBadges: [Badge] { [
        Badge(id: "first_check", title: T("badge.first_check"), detail: T("badge.first_check.d"), systemImage: "camera.viewfinder"),
        Badge(id: "three_exercises", title: T("badge.three_exercises"), detail: T("badge.three_exercises.d"), systemImage: "square.grid.3x1.below.line.grid.1x2"),
        Badge(id: "one_fault", title: T("badge.one_fault"), detail: T("badge.one_fault.d"), systemImage: "star.circle.fill"),
        Badge(id: "no_fault", title: T("badge.no_fault"), detail: T("badge.no_fault.d"), systemImage: "eye.circle.fill"),
        Badge(id: "fault_fixed", title: T("badge.fault_fixed"), detail: T("badge.fault_fixed.d"), systemImage: "wrench.and.screwdriver.fill"),
        Badge(id: "drills_10", title: T("badge.drills_10"), detail: T("badge.drills_10.d"), systemImage: "repeat.circle.fill"),
        Badge(id: "two_fewer", title: T("badge.two_fewer"), detail: T("badge.two_fewer.d"), systemImage: "arrow.down.right.circle.fill"),
        Badge(id: "all_green", title: T("badge.all_green"), detail: T("badge.all_green.d"), systemImage: "checkmark.seal.fill")
    ] }

    static var questions: [OnboardingQuestion] {
        [
            OnboardingQuestion(
                id: "welcome", title: T("q.welcome.title"), subtitle: T("q.welcome.sub"),
                kind: .info(systemImage: "dumbbell.fill", bullets: [
                    T("q.welcome.b1"), T("q.welcome.b2"),
                    // Version 1.0 ohne KI-Foto-Prüfung (`Features`): nur die Video-Prüfung auf dem iPhone.
                    Features.aiPhotoCheck ? T("q.welcome.b3") : T("q.welcome.b3.video")
                ])
            ),
            OnboardingQuestion(id: "birthYear", title: T("q.birth.title"), subtitle: T("q.birth.sub"), kind: .birthYear),
            OnboardingQuestion(
                id: "equipment", title: T("q.equipment.title"), subtitle: T("q.equipment.sub"),
                kind: .choice([
                    OnboardingOption("gym", title: T("q.equipment.gym"), subtitle: T("q.equipment.gym.sub")),
                    OnboardingOption("home", title: T("q.equipment.home"), subtitle: T("q.equipment.home.sub")),
                    OnboardingOption("both", title: T("q.equipment.both"), subtitle: T("q.equipment.both.sub"))
                ])
            ),
            OnboardingQuestion(
                id: "sessions", title: T("q.sessions.title"), subtitle: T("q.sessions.sub"),
                kind: .choice([
                    OnboardingOption("2", title: T("q.sessions.2")),
                    OnboardingOption("3", title: T("q.sessions.3")),
                    OnboardingOption("4", title: T("q.sessions.4")),
                    OnboardingOption("5", title: T("q.sessions.5"))
                ])
            ),
            OnboardingQuestion(
                id: "experience", title: T("q.exp.title"),
                kind: .choice([
                    OnboardingOption("beginner", title: T("q.exp.beginner"), subtitle: T("q.exp.beginner.sub")),
                    OnboardingOption("intermediate", title: T("q.exp.intermediate"), subtitle: T("q.exp.intermediate.sub")),
                    OnboardingOption("advanced", title: T("q.exp.advanced"), subtitle: T("q.exp.advanced.sub"))
                ])
            ),
            OnboardingQuestion(
                id: "pain", title: T("q.pain.title"), subtitle: T("q.pain.sub"),
                kind: .choice([
                    OnboardingOption("no", title: T("q.pain.no")),
                    OnboardingOption("sometimes", title: T("q.pain.sometimes")),
                    OnboardingOption("yes", title: T("q.pain.yes"))
                ])
            )
        ]
    }
}
