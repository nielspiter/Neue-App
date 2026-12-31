import SwiftUI
import PhotoCore

/// Das "Rezept" dieser App: alles, was sie vom Kern unterscheidet.
enum AppRecipe {
    static let appID = "fridge"

    /// Lauf 5 „Küchentisch“: Espresso #2B2118 für Schrift und Knopf (auch in den Bildschirmen des Kerns: Fragebogen,
    /// Bezahlseite, Zustimmung), Creme-Grund und Farben je Bedeutung in Views/Kitchen.swift, Serifen nur für
    /// Hauptzeilen. Leiste flach mit vier beschrifteten Plätzen (RootView); die Kamera ist der Knopf auf dem Start.
    static let theme: Theme = {
        var theme = Theme.premium(
            // Dunkel Creme mit Espresso-Schrift (wie der Hauptknopf der App, nie blass), hell Espresso mit Creme.
            accent: Kitchen.buttonFill,
            onAccent: Kitchen.buttonText,
            scanSymbol: "camera",
            layout: LayoutVariants(
                shell: .classic,
                onboardingProgress: .segments,
                onboardingOptions: .tiles,
                entry: .planThenMain,
                paywall: .comparison,
                discovery: .checklist,
                captureFrame: .rounded,
                roadmap: .cards,
                consent: .rows,
                privacyLine: .belowTitle
            )
        )
        theme.buttonShape = .capsule
        // D10: ein Grund überall, reines Weiß wie der Kühlschrank (Kitchen.background). Das Profil bleibt eine
        // schlichte Liste; ohne diese Angabe würde `.plain` das farbige Band wählen (`Theme.resolvedProfile`).
        theme.backdrop = .plain
        theme.layout.profile = .list
        // Lauf 8 (G3): Kacheln im Fragebogen mit feinem Rand; auf reinem Weiß waren sie unsichtbar („ohne Karten“).
        theme.surface = .outlined
        return theme
    }()

    static let config = AppConfig(
        id: appID,
        displayName: "Restlos",
        theme: theme,
        freeScans: 3,
        subscriptions: SubscriptionConfig(
            yearlyID: "restlos.premium.yearly",
            monthlyID: "restlos.premium.monthly",
            trialDays: 7,
            // Beispielpreise ohne Antwort von Apple, wie in APP.md vorgeschlagen (echte Preise legt der Inhaber fest).
            sampleYearlyPrice: 14.99,
            sampleMonthlyPrice: 2.99
        ),
        legal: LegalLinks(
            privacy: URL(string: "https://nielspiter.github.io/Neue-App/restlos/privacy.html")!,
            terms: LegalLinks.appleStandardTerms,
            support: URL(string: "https://nielspiter.github.io/Neue-App/restlos/support.html")
        ),
        minimumAge: nil,
        showsEatingDisorderHelp: false,
        showsMedicalDisclaimer: false,
        texts: [
            "consent.title": T("kern.consent.title"),
            "consent.send.title": T("kern.consent.send.title"),
            "consent.send.detail": T("kern.consent.send.detail"),
            "consent.local.title": T("kern.consent.local.title"),
            "consent.local.detail": T("kern.consent.local.detail"),
            "consent.control.title": T("kern.consent.control.title"),
            "consent.control.detail": T("kern.consent.control.detail"),
            "consent.agree": T("kern.consent.agree"),
            "capture.private": T("kern.capture.private"),
            // Lauf 19 (X15): im Profil dasselbe Wort wie sonst in der App („Gratis-Fotos“ statt „Gratis-Analysen“).
            "settings.freeLeft": T("kern.settings.freeLeft"),
            // Lauf 8 (G4): „Beispielpreise, nur für Bildschirmfotos.“ erscheint nur auf der Bezahlseite der Bildschirmfotos
            // (`-showPaywall YES`, nie im App Store) und stand dort mitten im Kleingedruckten. Leer kann der Kern-Text nicht
            // gesetzt werden (leer = Standard), darum ein unsichtbarer Wortverbinder, wie in Spurenfrei.
            "paywall.fine.sample": hiddenSampleNote
        ],
        // Kern-Paket 2: Bei Allergien nie eine gemerkte Antwort wiederverwenden, immer neu fragen.
        reusesAnswers: false
    )

    /// Unsichtbarer, nicht leerer Text (U+2060 WORD JOINER) für den Beispielpreis-Hinweis.
    static let hiddenSampleNote = "\u{2060}"

    static let paywall = PaywallContent(
        headline: T("paywall.headline"),
        subheadline: T("paywall.sub"),
        benefits: [
            PaywallBenefit(systemImage: "refrigerator.fill", text: T("paywall.b.scans"), freeValue: "3×", premiumValue: "∞"),
            PaywallBenefit(systemImage: "list.bullet.clipboard.fill", text: T("paywall.b.steps"), freeValue: "✓"),
            PaywallBenefit(systemImage: "calendar.badge.clock", text: T("paywall.b.pantry"), freeValue: "✓"),
            // Lauf 17 (S8): „gerettet“ mit dem eigenen Symbol (Rettungsring), nicht dem Blatt für „vegan“.
            PaywallBenefit(systemImage: KitchenSymbols.savedFill, text: T("paywall.b.rescue"), freeValue: "✓"),
            PaywallBenefit(systemImage: "bookmark.fill", text: T("paywall.b.save"), freeValue: "✓")
        ],
        // D11: Linien-Symbol wie die übrigen Zeichnungen der App, keine gefüllte Fläche.
        symbol: "refrigerator"
    )

    static func scanConfig(answers: OnboardingAnswers, useFirst: [String] = []) -> ScanFlowConfig {
        ScanFlowConfig(
            title: T("scan.title"),
            tips: [T("scan.tip.1"), T("scan.tip.2"), T("scan.tip.3")],
            analyzingSteps: [T("scan.step.1"), T("scan.step.2"), T("scan.step.3")],
            descriptionPrompt: T("scan.describe"),
            // Wie beim Marktführer (Foodoholic: bis zu 3 Fotos): Gemüsefach und Vorratsschrank zusätzlich, freiwillig.
            extraShots: [
                ExtraShot(title: T("scan.extra.1"), hint: T("scan.extra.hint")),
                ExtraShot(title: T("scan.extra.2"), hint: T("scan.extra.hint"))
            ],
            // Der Kern zeigt „consent.send.detail“ nicht mehr an: Ohne diesen Hinweis fehlten Allergien und Ernährung auf der Zustimmungsseite.
            consentNote: T("kern.consent.send.detail"),
            // FM2: Ein Foto reicht, der Auslöser wertet gleich aus. Weitere Fotos: vorher „Weitere Fotos“ antippen.
            autoAnalyzeAfterFirstShot: true,
            context: {
                var context: [String: String] = [:]
                switch answers["diet"] {
                case "vegetarian": context["diet"] = "vegetarian"
                case "vegan": context["diet"] = "vegan"
                default: context["diet"] = "everything"
                }
                let allergies = answers.list("allergies").filter { $0 != "none" }
                if !allergies.isEmpty { context["allergies"] = allergies.joined(separator: ", ") }
                if let servings = answers["servings"] { context["servings"] = servings }
                if let minutes = answers["time"] { context["max_minutes"] = minutes }
                if let skill = answers["skill"] { context["skill"] = skill }
                if !useFirst.isEmpty { context["use_first"] = useFirst.joined(separator: ", ") }
                let staples = Staples.load()
                if !staples.isEmpty { context["always_have"] = String(staples.joined(separator: ", ").prefix(250)) }
                return context
            }
        )
    }

    static let badges: [Badge] = [
        Badge(id: "first_scan", title: T("badge.first_scan"), detail: T("badge.first_scan.d"), systemImage: "camera.fill"),
        Badge(id: "first_cook", title: T("badge.first_cook"), detail: T("badge.first_cook.d"), systemImage: "frying.pan.fill"),
        Badge(id: "cook_5", title: T("badge.cook_5"), detail: T("badge.cook_5.d"), systemImage: "star.fill"),
        Badge(id: "cook_20", title: T("badge.cook_20"), detail: T("badge.cook_20.d"), systemImage: "trophy.fill"),
        Badge(id: "rescue_25", title: T("badge.rescue_25"), detail: T("badge.rescue_25.d"), systemImage: KitchenSymbols.savedFill),
        Badge(id: "week_goal", title: T("badge.week_goal"), detail: T("badge.week_goal.d"), systemImage: "calendar.badge.checkmark"),
        Badge(id: "streak_3", title: T("badge.streak_3"), detail: T("badge.streak_3.d"), systemImage: "flame.fill")
    ]

    /// „Keine“ und je wählbare Allergie eine Kachel (Texte „q.allergies.gluten“ usw.).
    static var allergyOptions: [OnboardingOption] {
        var options: [OnboardingOption] = [OnboardingOption("none", title: T("q.allergies.none"))]
        for id: String in AllergyCheck.selectable + AllergyCheck.wordOnly {
            options.append(OnboardingOption(id, title: allergyTitle(id)))
        }
        return options
    }

    /// Feste Schlüssel, damit `scripts/check_strings.py` jede Übersetzung findet.
    static func allergyTitle(_ id: String) -> String {
        switch id {
        case "gluten": return T("q.allergies.gluten")
        case "lactose": return T("q.allergies.lactose")
        case "nuts": return T("q.allergies.nuts")
        case "eggs": return T("q.allergies.eggs")
        case "fish": return T("q.allergies.fish")
        case "peanuts": return T("q.allergies.peanuts")
        case "soy": return T("q.allergies.soy")
        case "sesame": return T("q.allergies.sesame")
        case "crustaceans": return T("q.allergies.crustaceans")
        case "molluscs": return T("q.allergies.molluscs")
        case "celery": return T("q.allergies.celery")
        case "mustard": return T("q.allergies.mustard")
        default: return id
        }
    }

    /// Lauf 4, D14: im Fragebogen nur Linien-Symbole wie die Zeichnungen der App. `OnboardingOption` des Kerns nimmt
    /// nur ein SF-Symbol (`systemImage`), kein eigenes Bild; daher keine FoodArt-Zeichnungen hier.
    static var questions: [OnboardingQuestion] {
        [
            OnboardingQuestion(
                id: "welcome", title: T("q.welcome.title"), subtitle: T("q.welcome.sub"),
                kind: .info(systemImage: "refrigerator", bullets: [T("q.welcome.b1"), T("q.welcome.b2"), T("q.welcome.b3")])
            ),
            OnboardingQuestion(
                id: "diet", title: T("q.diet.title"),
                // Lauf 8 (G3): je eine kurze Erklärung, damit die Kacheln nicht leer wirken und klar ist, was zählt.
                kind: .choice([
                    OnboardingOption("all", title: T("q.diet.all"), subtitle: T("q.diet.all.sub"), systemImage: "fork.knife"),
                    OnboardingOption("vegetarian", title: T("q.diet.vegetarian"), subtitle: T("q.diet.vegetarian.sub"), systemImage: "carrot"),
                    OnboardingOption("vegan", title: T("q.diet.vegan"), subtitle: T("q.diet.vegan.sub"), systemImage: "leaf")
                ])
            ),
            OnboardingQuestion(
                id: "allergies", title: T("q.allergies.title"), subtitle: T("q.allergies.sub"),
                // `AllergyCheck.selectable` prüft die App und erlaubt der Proxy als `allergens`; `wordOnly` prüft nur die App.
                kind: .multiChoice(allergyOptions)
            ),
            OnboardingQuestion(
                id: "servings", title: T("q.servings.title"),
                kind: .choice([
                    OnboardingOption("1", title: T("q.servings.1"), systemImage: "person"),
                    OnboardingOption("2", title: T("q.servings.2"), systemImage: "person.2"),
                    OnboardingOption("4", title: T("q.servings.4"), systemImage: "person.3"),
                    OnboardingOption("6", title: T("q.servings.6"), systemImage: "person.3.sequence")
                ])
            ),
            OnboardingQuestion(
                id: "time", title: T("q.time.title"),
                kind: .choice([
                    OnboardingOption("15", title: T("q.time.15"), systemImage: "hare"),
                    OnboardingOption("30", title: T("q.time.30"), systemImage: "clock"),
                    OnboardingOption("60", title: T("q.time.60"), systemImage: "tortoise")
                ])
            ),
            OnboardingQuestion(
                id: "skill", title: T("q.skill.title"),
                kind: .choice([
                    OnboardingOption("beginner", title: T("q.skill.beginner"), subtitle: T("q.skill.beginner.sub")),
                    OnboardingOption("intermediate", title: T("q.skill.intermediate"), subtitle: T("q.skill.intermediate.sub")),
                    OnboardingOption("advanced", title: T("q.skill.advanced"), subtitle: T("q.skill.advanced.sub"))
                ])
            )
        ]
    }
}

/// „Das habe ich immer da“ (Vorlage Foodoholic/SuperCook: Vorratsschrank-Grundlagen): Grundzutaten, die nicht im Foto
/// sein müssen und nie auf die Einkaufsliste kommen. Nur auf dem iPhone gespeichert, geht als Liste an die KI.
enum Staples {
    static let key = "restlos.staples"

    static func load(_ defaults: UserDefaults = .standard) -> [String] {
        parse(defaults.string(forKey: key) ?? "")
    }

    static func parse(_ text: String) -> [String] {
        var seen = Set<String>()
        return text.split(whereSeparator: { $0 == "," || $0 == "\n" })
            .map { $0.trimmingCharacters(in: .whitespaces) }
            .filter { !$0.isEmpty && seen.insert($0.lowercased()).inserted }
    }
}
