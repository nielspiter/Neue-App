import SwiftUI
import PhotoCore

/// Das "Rezept" dieser App: alles, was sie vom Kern unterscheidet.
enum AppRecipe {
    static let appID = "resale"

    /// Ruhig im Apple-Stil (Messlatte 3.2 Nr. 31): grauer Grund wie in den iOS-Einstellungen, gefüllte Karten ohne Schatten,
    /// eine einzige Akzentfarbe (Violett als Wiedererkennung), kein lauter Verlauf.
    /// Strenge Gestaltung des Leitfadens (`system = .premium`, docs/design/PREMIUM_LEITFADEN.md): Haupttaste vollflächig
    /// mit Radius 12 und ohne Federn, Nebentasten neutral statt hell-violett. Damit bleiben drei Radien (16, 12, 8).
    static let theme: Theme = {
        var theme = baseTheme
        theme.system = .premium
        return theme
    }()

    /// Grundstil „Preisauszeichner“ (Design-Abstimmung 14.12.2026): in der neuen Oberfläche (TestFlight) Etiketten-Pink statt
    /// Violett, damit Kern-Bausteine (Bezahlseite, Fragebogen, Kamera) zur Oberfläche passen. App Store ab Werk unverändert.
    static var activeTheme: Theme {
        guard NewSurface.isOn else { return theme }
        var themed = theme
        themed.accent = SurfaceStyle.current.accent.color
        themed.accentSecondary = SurfaceStyle.current.accentText.color
        return themed
    }

    private static let baseTheme = Theme(
        accent: Color(hex: 0x5B3DF5),
        accentSecondary: Color(hex: 0x7B63F7),
        onAccent: Color.onAccentText,
        fontDesign: .default,
        cornerRadius: 16,
        scanSymbol: "camera.fill",
        surface: .filled,
        buttonShape: .rounded,
        buttonFill: .solid,
        backdrop: .grouped,
        headingWeight: .bold,
        layout: LayoutVariants(
            shell: .dock,
            onboardingProgress: .counter,
            onboardingOptions: .rows,
            onboardingCentered: true,
            entry: .straightToScan,
            paywall: .calm,
            discovery: .calm,
            captureFrame: .portrait,
            roadmap: .stepper
        )
    )

    static let config = AppConfig(
        id: appID,
        displayName: "Etikami",
        theme: activeTheme,
        freeScans: 3,
        subscriptions: SubscriptionConfig(
            yearlyID: "wiederwert.premium.yearly",
            monthlyID: "wiederwert.premium.monthly",
            trialDays: 7,
            // Nur Beispielpreise für Bildschirmfotos aus dem Simulator (eine Preisquelle: STORE.md „Abo-Angaben“, Annahme bis
            // App Store Connect). Käufer sehen immer Preis, Testzeit und Abbuchung aus dem geladenen Apple-Angebot.
            sampleYearlyPrice: 39.99,
            sampleMonthlyPrice: 4.99
        ),
        legal: LegalLinks(
            privacy: URL(string: "https://nielspiter.github.io/Neue-App/wiederwert/privacy.html")!,
            terms: LegalLinks.appleStandardTerms,
            support: URL(string: "https://nielspiter.github.io/Neue-App/wiederwert/support.html")
        ),
        minimumAge: nil,
        showsEatingDisorderHelp: false,
        showsMedicalDisclaimer: false,
        // Eigene Wortlaute für Kern-Texte (Astra 4, Nr. 8 und 9): Wiederwert zählt Teile, nicht „Analysen“, und trennt
        // die drei Gratis-Teile ohne Abo klar von den Testtagen mit Abo. Platzhalter wie im Kern.
        texts: [
            "settings.freeLeft": T("core.settings.freeLeft"),
            "settings.freeLeft.banner": T("core.settings.freeLeft.banner"),
            "capture.freeLeft": T("core.capture.freeLeft"),
            "paywall.calm.charge": T("core.paywall.calm.charge"),
            "paywall.calm.free": T("core.paywall.calm.free"),
            // F6 (23.12.2026): Erinnerung zwei Tage vor dem Ende, Bezahlseite und Mitteilung nennen denselben Weg zum Kündigen.
            "paywall.calm.cancel": T("core.paywall.calm.cancel"),
            "paywall.trialNote": T("core.paywall.trialNote"),
            "paywall.trialNote.ask": T("core.paywall.trialNote.ask"),
            "trial.notification": T("core.trial.notification"),
            // F8: vor dem Löschen sagen, dass auch die Anmeldungen bei den Börsen verschwinden.
            "settings.delete.message": MarketWindow.available ? T("core.settings.delete.message.window") : T("core.settings.delete.message"),
            "onboarding.price": T("core.onboarding.price"),
            "onboarding.price.trial": T("core.onboarding.price.trial"),
            "onboarding.price.free": T("core.onboarding.price.free"),
            // Datenzusage (B-3): vor der Auswertung steht, was an wen geht; der Bestand bleibt auf dem iPhone.
            // Platzhalter wie im Kern (%@ = Name des KI-Dienstes).
            "consent.title": T("core.consent.title"),
            "consent.what.title": T("core.consent.what.title"),
            "consent.what.lead": T("core.consent.what.lead"),
            "consent.who.title": T("core.consent.who.title"),
            "consent.who.lead": T("core.consent.who.lead"),
            "consent.stays.title": (NewSurface.isOn ? T("core.consent.stays.title.new") : T("core.consent.stays.title")),
            "consent.stays.lead": (NewSurface.isOn ? T("core.consent.stays.lead.new") : T("core.consent.stays.lead")),
            "consent.details.text": T("core.consent.details.text"),
            "consent.fine": T("core.consent.fine"),
            "settings.privacy.title": (NewSurface.isOn ? T("core.settings.privacy.title.new") : T("core.settings.privacy.title")),
            // Kurz (25.12.2026, mit dem Datenblatt in APP.md abgeglichen); der volle Wortlaut steht auf der Datenschutzseite darunter.
            "settings.privacy.body": (NewSurface.isOn ? T("core.settings.privacy.body.short")
                + (MarketWindow.available ? " " + T("core.settings.privacy.window") : "") : T("core.settings.privacy.body")),
            // Was ohne Abo bleibt, steht hier statt auf der Bezahlseite.
            "settings.cancel.helpFree": (NewSurface.isOn ? T("paywall.free.new", 3) + " " : "") + T("core.settings.cancel.helpFree"),
            // W-14: Scheitert die Auswertung, sagt die Fehlerseite in den Worten der App, dass nichts zählt und nichts abgelegt ist.
            "failure.notCounted": T("core.failure.notCounted"),
            "common.retry": T("core.common.retry")
        ]
    )

    static let paywall = PaywallContent(
        // WW-0053: Auf der neuen Oberfläche „Entwurf“ statt „Fertiger Inseratstext“; Zahlen nur aus `FairCap` und dem Gratis-Zähler der Konfiguration.
        headline: NewSurface.isOn ? T("paywall.headline.new") : T("paywall.headline"),
        // Ehrlich (faire Obergrenze, `FairCap`): mit Abo bis zu 25 Teile am Tag, nicht „beliebig viele“.
        subheadline: NewSurface.isOn
            ? T("paywall.sub.new", config.freeScans, FairCap.trialDaily, FairCap.subscriptionDaily, FairCap.subscriptionMonthly)
            : T("paywall.sub", FairCap.trialDaily, FairCap.subscriptionDaily, FairCap.subscriptionMonthly),
        benefits: [
            PaywallBenefit(systemImage: "tag.fill", text: T("paywall.b.scans"), freeValue: "3×",
                           premiumValue: T("paywall.b.scans.cap", FairCap.subscriptionDaily)),
            PaywallBenefit(systemImage: "chart.bar.fill", text: T("paywall.b.markets"), freeValue: "✓"),
            PaywallBenefit(systemImage: "text.badge.checkmark", text: NewSurface.isOn ? T("paywall.b.listing.new") : T("paywall.b.listing"), freeValue: "✓"),
            PaywallBenefit(systemImage: "shippingbox.fill", text: T("paywall.b.plan"), freeValue: "✓")
        ],
        symbol: "tag.fill",
        freeNote: NewSurface.isOn ? T("paywall.free.new", config.freeScans) : T("paywall.free")
    )

    static func scanConfig(answers: OnboardingAnswers, checkingOffer: Bool = false) -> ScanFlowConfig {
        ScanFlowConfig(
            // WW-0049: Kamera-Titel der neuen Oberfläche „Teil fotografieren“; Angebots-Prüfung bleibt „Angebot fotografieren“.
            title: checkingOffer ? T("bargain.scan.title") : (NewSurface.isOn ? T("scan.title.new") : T("scan.title")),
            // WW-0044 (nur neue Oberfläche): Wer gleich auslöst, wertet sofort aus. Der erste Hinweis sagt darum, wie Etikett
            // und Mängel dazukommen („Weitere Fotos“ vor dem Foto antippen). Angebots-Prüfung und alte Oberfläche wie bisher.
            tips: (NewSurface.isOn && !checkingOffer ? [T("scan.tip.more")] : []) + [T("scan.tip.1"), T("scan.tip.2"), T("scan.tip.3")],
            // WW-0049: ohne Preisversprechen auf der neuen Oberfläche („grobe Preis-Orientierung“).
            analyzingSteps: [T("scan.step.1"), T("scan.step.2"), NewSurface.isOn ? T("scan.step.3.new") : T("scan.step.3"), T("scan.step.4")],
            descriptionPrompt: T("scan.describe"),
            extraShots: [
                ExtraShot(title: T("scan.extra.label"), hint: T("scan.extra.label.hint")),
                ExtraShot(title: T("scan.extra.flaw"), hint: T("scan.extra.flaw.hint"))
            ],
            // Datenzusage (B-3): Die eBay-Suche ist ein eigener Vorgang und steht getrennt auf der Zustimmungs-Seite.
            consentNote: T("consent.note.ebay"),
            // Ein Fingertipp weniger: gleich nach dem Foto auswerten (Zusatzfotos bleiben vor dem Auslösen möglich).
            autoAnalyzeAfterFirstShot: true,
            context: {
                var context: [String: String] = [:]
                if checkingOffer { context["mode"] = "check_offer" }
                let markets = answers.list("markets").filter { $0 != "none" }
                if !markets.isEmpty { context["preferred_markets"] = markets.joined(separator: ", ") }
                switch answers["goal"] {
                case "quick": context["goal"] = "sell quickly"
                case "patient": context["goal"] = "get the highest price"
                default: context["goal"] = "a fair price"
                }
                return context
            },
            // Soll 3 (neue Oberfläche): Beim Warten baut sich das Inserat aus den fertigen Teilen auf. Nicht beim Prüfen
            // fremder Angebote (dort entsteht kein eigenes Inserat). Übertragen wird dasselbe wie ohne.
            analyzingContent: NewSurface.isOn && !checkingOffer ? { AnyView(ListingBuildUp(partial: $0)) } : nil,
            // Belegfoto 2 (Messlatte): Datenschutz-Satz an der Kamera genau nach dem Datenblatt (APP.md).
            capturePrivacyLine: T("capture.privacy.ww", AIService.fromInfoPlist().name)
        )
    }

    /// Verkaufsstrategie, die zur Antwort im Fragebogen passt.
    static func defaultStrategy(answers: OnboardingAnswers) -> PriceStrategy {
        PriceStrategy(rawValue: answers["goal"] ?? "") ?? .fair
    }

    static let badges: [Badge] = [
        Badge(id: "first_scan", title: T("badge.first_scan"), detail: T("badge.first_scan.d"), systemImage: "tag.fill"),
        Badge(id: "closet_10", title: T("badge.closet_10"), detail: T("badge.closet_10.d"), systemImage: "hanger"),
        Badge(id: "first_listed", title: T("badge.first_listed"), detail: T("badge.first_listed.d"), systemImage: "megaphone.fill"),
        Badge(id: "first_sale", title: T("badge.first_sale"), detail: T("badge.first_sale.d"), systemImage: "banknote.fill"),
        Badge(id: "sales_5", title: T("badge.sales_5"), detail: T("badge.sales_5.d"), systemImage: "star.fill"),
        Badge(id: "earned_50", title: T("badge.earned_50"), detail: T("badge.earned_50.d"), systemImage: "eurosign.circle.fill"),
        Badge(id: "earned_250", title: T("badge.earned_250"), detail: T("badge.earned_250.d"), systemImage: "trophy.fill"),
        Badge(id: "goal", title: T("badge.goal"), detail: T("badge.goal.d"), systemImage: "target")
    ]

    /// DA-Z2-0015 (nur neue Oberfläche): Erfahrung und Geld-Ziel je Monat. Alte Oberfläche: nichts.
    /// WW-0158: Die Ausfüll-Liste ist keine Frage mehr; sie steht beim ersten Ergebnis (`FillList.showsAtResult`).
    static var newStartQuestions: [OnboardingQuestion] {
        guard NewSurface.isOn else { return [] }
        var monthOptions: [OnboardingOption] = MonthGoal.amounts.map { amount in
            OnboardingOption(String(amount), title: T("q.month.amount", amount), systemImage: "eurosign.circle.fill")
        }
        monthOptions.append(OnboardingOption(MonthGoal.noneID, title: T("q.month.none"), subtitle: T("q.month.none.sub"), systemImage: "minus.circle.fill"))
        return [
            OnboardingQuestion(
                id: SellerExperience.questionID, title: T("q.exp.title"), subtitle: T("q.exp.sub"),
                kind: .choice([
                    OnboardingOption(SellerExperience.beginner.rawValue, title: T("q.exp.beginner"), subtitle: T("q.exp.beginner.sub"), systemImage: "leaf.fill"),
                    OnboardingOption(SellerExperience.sometimes.rawValue, title: T("q.exp.sometimes"), subtitle: T("q.exp.sometimes.sub"), systemImage: "calendar"),
                    OnboardingOption(SellerExperience.regular.rawValue, title: T("q.exp.regular"), subtitle: T("q.exp.regular.sub"), systemImage: "repeat"),
                    OnboardingOption(SellerExperience.pro.rawValue, title: T("q.exp.pro"), subtitle: T("q.exp.pro.sub"), systemImage: "briefcase.fill")
                ])
            ),
            OnboardingQuestion(
                id: MonthGoal.questionID, title: T("q.month.title"), subtitle: T("q.month.sub"),
                kind: .choice(monthOptions)
            )
        ]
    }

    /// Kurze Begrüßung, dann direkt das erste Foto. Alte Oberfläche: drei Seiten (Begrüßung, Marktplätze, Ziel).
    /// Neue Oberfläche (WW-0158): fünf Seiten, jede mit Wirkung: Marktplätze und Ziel gehen in Inserat und Preis-Vorwahl,
    /// Erfahrung steuert Tipps und die Ausfüll-Liste beim ersten Ergebnis, das Geld-Ziel setzt das Sparziel.
    static var questions: [OnboardingQuestion] {
        let head: [OnboardingQuestion] = [
            OnboardingQuestion(
                id: "welcome", title: (NewSurface.isOn ? T("q.welcome.title.new") : T("q.welcome.title")), subtitle: T("q.welcome.sub"),
                // Echter Mustertext statt erklärender Zeilen (Astra 4, Nr. 8): Titel und erster Satz des Inserats, das die App
                // aus dem Beispielfoto macht (Resources/DemoItem.json), darunter „Für Vinted vorbereitet“.
                kind: .showcase(imageName: "demo-photo", lines: [
                    ShowcaseLine(T("q.welcome.ex1"), detail: T("q.welcome.ex1.d"), systemImage: "text.alignleft"),
                    ShowcaseLine(T("q.welcome.ex2"), detail: T("q.welcome.ex2.d"), systemImage: "square.and.arrow.up.fill")
                ], footnote: (NewSurface.isOn ? T("q.welcome.b3.new") : T("q.welcome.b3")))
            ),
            OnboardingQuestion(
                id: "markets", title: T("q.markets.title"), subtitle: T("q.markets.sub"),
                kind: .multiChoice([
                    OnboardingOption("vinted", title: "Vinted", systemImage: "tshirt.fill"),
                    OnboardingOption("kleinanzeigen", title: "Kleinanzeigen", systemImage: "bubble.left.and.bubble.right.fill"),
                    OnboardingOption("ebay", title: "eBay", systemImage: "shippingbox.fill"),
                    OnboardingOption("none", title: T("q.markets.none"), systemImage: "sparkles", isExclusive: true)
                ]),
                isSkippable: true
            )
        ]
        let tail: [OnboardingQuestion] = [
            OnboardingQuestion(
                // WW-0044: Diese letzte Seite hat keinen Knopf, ein Tipp auf die Antwort führt weiter zum ersten Foto. Mit neuer
                // Oberfläche sagt der Untertitel das vorher.
                id: "goal", title: T("q.goal.title"), subtitle: (NewSurface.isOn ? T("q.goal.sub.new") : T("q.goal.sub")),
                kind: .choice([
                    OnboardingOption("quick", title: T("q.goal.quick"), subtitle: T("q.goal.quick.sub"), systemImage: "hare.fill"),
                    OnboardingOption("fair", title: T("q.goal.fair"), subtitle: T("q.goal.fair.sub"), systemImage: "scalemass.fill"),
                    OnboardingOption("patient", title: T("q.goal.patient"), subtitle: T("q.goal.patient.sub"), systemImage: "hourglass")
                ])
            )
        ]
        return head + newStartQuestions + tail
    }
}

/// Sparziel und Abzeichen.
@MainActor
enum Achievements {
    static let goalKey = "wiederwert.goal"

    /// Sparziel in Euro; 0 = keines gespeichert (WW-0256: kein angenommenes Ziel von 100 €).
    static var goal: Double { max(UserDefaults.standard.double(forKey: goalKey), 0) }

    static func evaluate(items: [ClosetItem], badges: BadgeStore) {
        let summary = Selling.summary(of: items)
        badges.evaluate("first_scan", when: !items.isEmpty)
        badges.evaluate("closet_10", when: items.count >= 10)
        badges.evaluate("first_listed", when: items.contains { $0.stage >= .listed })
        badges.evaluate("first_sale", when: summary.soldCount >= 1)
        badges.evaluate("sales_5", when: summary.soldCount >= 5)
        badges.evaluate("earned_50", when: summary.earned >= 50)
        badges.evaluate("earned_250", when: summary.earned >= 250)
        badges.evaluate("goal", when: goal > 0 && summary.earned >= goal)  // WW-0256: nur mit gespeichertem Ziel
    }
}
