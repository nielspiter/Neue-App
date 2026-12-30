import SwiftUI
import PhotoCore

/// Das "Rezept" dieser App: alles, was sie vom Kern unterscheidet.
enum Recipe {
    static let appID = "gainplate"

    /// Strenge Gestaltung (Etappe 2, `docs/design/PREMIUM_LEITFADEN.md`): Systemschrift, eine Akzentfarbe ohne Verlauf
    /// und ohne Leuchten, Karten 16 ohne Schatten, Tasten 12, ruhige Menüleiste (aktiver Reiter dunkel, Foto-Knopf als
    /// ruhige Taste in der Mitte), ruhiger Analyse-Moment und ruhige Bezahlseite (Preis, Abbuchungstag, was gratis bleibt).
    /// Das Orange ist dunkler als früher (0xFF5A1F), damit weiße Schrift darauf 4,5:1 Kontrast hat. Weitere Regeln der
    /// App (Nährwert-Farben, vier Textrollen, Raster): `Sources/Design/GPStyle.swift`.
    /// GP-0360 (Design-Prüfung 16.12., DESIGN_STANDARD „eine Akzentfarbe“): Mit „Kreide und Kobalt“ (neue Oberfläche, Stufe 2)
    /// trägt auch der Kern (Foto-Knopf, Hauptknöpfe des Kerns) das Kobaltblau statt Orange. Gelesen einmal beim Start
    /// (`config`); ein Wechsel des Aussehens in der Vorschau wirkt auf den Kern ab dem nächsten Start.
    static var accentHex: UInt32 {
        chalkCobaltActive() ? GPColor.cobaltHex : GPColor.accentHex
    }

    static func chalkCobaltActive(defaults: UserDefaults = .standard) -> Bool {
        NewSurface.isOn(defaults: defaults) && SurfaceStyle.isStage2(defaults: defaults) && Z2Look.current(defaults: defaults) == .chalkCobalt
    }

    /// GP-0372: im Dunkeln dasselbe helle Blau mit dunkler Schrift wie die Seiten der App (`stage2Chalk`). Vorher hellte der
    /// Kern das Kobalt selbst auf; weiße Schrift darauf kam nur auf 3,4:1.
    static var accent: Color {
        chalkCobaltActive() ? SurfaceStyle.stage2Chalk.primaryButtonFill.color : Color(hex: accentHex)
    }

    static var onAccent: Color {
        chalkCobaltActive() ? SurfaceStyle.stage2Chalk.primaryButtonText.color : .white
    }

    static var theme: Theme {
        var made = premiumTheme
        // Fragebogen und Bezahlseite auf demselben Grund wie die übrigen Seiten.
        if chalkCobaltActive() { made.page = SurfaceStyle.stage2Chalk.background.color }
        // Runde Knöpfe wie auf allen anderen Seiten.
        made.buttonShape = .capsule
        return made
    }

    private static var premiumTheme: Theme { Theme.premium(
        accent: accent,
        onAccent: onAccent,
        scanSymbol: "camera.fill",
        layout: LayoutVariants(
            shell: .dock,
            onboardingProgress: .bar,
            onboardingOptions: .rows,
            entry: .planThenMain,
            paywall: .calm,
            discovery: .calm,
            captureFrame: .corners,
            roadmap: .timeline,
            consent: .cards,
            privacyLine: .belowShutter
        )
    ) }

    /// Eigene Wortlaute für Texte des Kerns, in der gerade gewählten Sprache (`CoreLanguage.apply` nach einem Wechsel).
    static var coreTexts: [String: String] {
        [
        // Zustimmung: genau sagen, was hinausgeht (Urteil Astra 2, Punkt 5). Schlüssel wie im Kern (`AIConsentView`).
        "consent.title": T("kern.consent.title"),
        // GP-0375: Der Bildschirm selbst zeigt `Z2ConsentGuide`; diese Schlüssel bleiben gleichlautend, falls der Kern seine
        // eigene Fassung zeigt.
        "consent.what.title": T("gp375.consent.send.t", Z2ConsentGuide.serviceName),
        "consent.what.lead": T("gp375.consent.send.d") + " " + T("gp375.consent.not.d"),
        "consent.who.title": T("gp375.consent.keep.t"),
        "consent.who.lead": T("kern.consent.who.detail"),
        "consent.stays.title": T("gp375.consent.back.t"),
        "consent.stays.lead": T("gp375.consent.back.d"),
        "consent.details.text": Z2ConsentGuide.plainText(),
        "consent.agree": T("kern.consent.agree"),
        // Ablehnen führt in GainPlate zu „Schnell eintragen“ (Suche, Strichcode, eigene Zahlen), siehe `RootView`.
        "consent.decline": T("kern.consent.decline"),
        "consent.fine": T("kern.consent.fine"),
        // Nach einem Fehler: Hinweis auf den Weg ohne KI (der Kern zeigt Erneut versuchen, Neues Foto, Schließen).
        "failure.notCounted": T("kern.failure.notCounted"),
        "capture.private": T("kern.capture.private"),
        // GP-0370: kurz, damit die drei Verweise unten auf der Bezahlseite in eine Zeile passen.
        "paywall.restore": T("gp370.pay.restore"),
        "paywall.terms": T("gp370.pay.terms"),
        // GP-0371 (D10): der Test in drei kurzen Zeilen (heute, Erinnerung, erste Abbuchung); die vollständigen
        // Bedingungen stehen weiter unverändert unter dem Knopf.
        "paywall.calm.charge": T("gp371.pay.charge"),
        "paywall.trialNote": T("gp371.pay.reminder"),
        "paywall.trialNote.ask": T("gp371.pay.reminder.ask"),
        "paywall.calm.cancel": T("gp371.pay.cancel")
        ]
    }

    static let config = AppConfig(
        id: appID,
        displayName: AppName.display,
        theme: theme,
        // Bezahlmodell 30.11.2026: keine Gratis-Schätzungen außerhalb des Tests (`PremiumGate.freeEstimates`). Ältere
        // Kern-Stände heben 0 auf 1; GainPlate prüft Foto und Text deshalb selbst über `PremiumGate`.
        freeScans: 0,
        subscriptions: SubscriptionConfig(
            yearlyID: "gainplate.premium.yearly",
            monthlyID: "gainplate.premium.monthly",
            // 7 Tage Test (Entscheidung des Inhabers 30.12.2026, vorher 14); in App Store Connect als Einführungsangebot „1 Woche
            // gratis“. Die Bezahlseite liest die Dauer vom Produkt; dieser Wert gilt nur für Beispielpreise.
            trialDays: 7,
            // Beispielpreise nur für Bildschirmfotos (8,99 € Monat, 29,99 € Jahr, siehe APP.md). Es gilt immer der Preis von Apple.
            sampleYearlyPrice: 29.99,
            sampleMonthlyPrice: 8.99
        ),
        legal: LegalLinks(
            privacy: URL(string: "https://nielspiter.github.io/Neue-App/gainplate/privacy.html")!,
            terms: LegalLinks.appleStandardTerms,
            support: URL(string: "https://nielspiter.github.io/Neue-App/gainplate/support.html")
        ),
        minimumAge: 18,
        showsEatingDisorderHelp: true,
        showsMedicalDisclaimer: true,
        texts: coreTexts
    )

    /// Immer dieselbe sachliche Überschrift: kein Körperziel als Verkaufsargument (Urteil Astra 2, Punkt 10).
    /// Bezahlmodell 30.11.2026: zwei Versprechen („Bequemer erfassen“, „Besser planen“), nur Gebautes, ehrlich benannt.
    /// `largeType`: Bei Bedienungshilfen-Größen stellt der Kern das Schild über den Jahrespreis. Dort steht dann nur
    /// „Günstiger pro Monat“ in Worten, damit kein Monatspreis über dem echten Preis steht (GP-0381).
    static func paywall(largeType: Bool = false) -> PaywallContent {
        var content = PaywallContent(
            headline: T("pay5.headline"),
            // GP-0376: was das Bild darüber zeigt; die Tagesgrenzen stehen klein unter dem Knopf (`freeNote`).
            subheadline: T("gp376.pay.sub"),
            // Speisekarte, Packungen und Rezept per Foto sind gebaut (`PhotoModes`, Entscheidung 30.11.2026) und gehen über
            // dieselbe Prüfung `PremiumGate.estimateStart`.
            benefits: [
                // GP-0373: die Seite zeigt die ersten drei; alles Weitere steht unter „Was Premium enthält“ (`pay5.overview`).
                PaywallBenefit(systemImage: "camera.viewfinder", text: T("pay5.b.estimates", PremiumGate.trialDailyCap, PremiumGate.dailyCap)),
                PaywallBenefit(systemImage: "menucard", text: T("pay5.b.menu")),
                PaywallBenefit(systemImage: "calendar", text: T("pay5.b.weekplan")),
                PaywallBenefit(systemImage: "slider.horizontal.3", text: T("paywall.b.range")),
                PaywallBenefit(systemImage: "arrow.triangle.2.circlepath", text: T("pay5.b.weekly")),
                PaywallBenefit(systemImage: "chart.xyaxis.line", text: T("pay5.b.insights"))
            ],
            // GP-0372 (D10): oben steht der Tellerring (`Z2PaywallHero`); das Besteck nur, wo der Kern ein Symbol verlangt.
            symbol: "fork.knife.circle.fill",
            // G-20: was ohne Abo für immer gratis bleibt; keine Gratis-Schätzungen außerhalb des Tests. GP-0376: dazu die
            // wahren Grenzen für Test und Abo (`PremiumGate`).
            freeNote: T("gp376.pay.free", PremiumGate.trialDailyCap, PremiumGate.dailyCap)
        )
        // GP-0372 (D10): der umgerechnete Monatspreis in Zahlen, aus StoreKit gerechnet.
        content.monthlyPriceFormat = largeType ? nil : T("gp372.pay.perMonth")
        // GP-0373: drei Vorteile als ruhige Zeilen vor dem Preis; Test, Abbuchung und Kündigen stehen genau einmal unten.
        content.calmBrief = true
        // GP-0375: zwei Kacheln nebeneinander, darunter der Test des gewählten Abos als Weg mit Datum und Betrag.
        content.calmTiles = true
        return content
    }

    /// Teller-Foto. `measuresDepth` folgt dem Schalter „Tiefensensor (Test)“ (`DepthSetting`, ab Werk aus); dann geht
    /// zusätzlich nur der kurze Größen-Text `scene_size` mit, die Tiefenkarte bleibt auf dem iPhone.
    static func scanConfig(measuresDepth: Bool = DepthSetting.isEnabled() || DepthTestLog.isRecording()) -> ScanFlowConfig {
        let depthContext: (DepthReading) -> [String: String] = { (reading: DepthReading) -> [String: String] in
            measuresDepth ? DepthSetting.context(for: reading) : [:]
        }
        return ScanFlowConfig(
            title: T("scan.title"),
            // GP-0376: ein Hinweis, der zum Kreis im Sucher passt. Der Rand des ganzen Tellers ist der Größenbezug (G-15-Hebel 2).
            tips: [T("gp376.scan.tip")],
            analyzingSteps: Z2AnalysisSteps.coreStepKeys(stage2: Z2AnalysisSteps.isOn()).map { T($0) },
            descriptionPrompt: T("scan.describe"),
            // Paket P1 Nr. 1: bis zu drei weitere Fotos derselben Mahlzeit (Packung, Soße, andere Seite), nur mit der
            // Einstellung unter Plan › App und Daten › Eintragen (ab Werk aus, `EntryPrefs.extraPhotos`).
            extraShots: EntryPrefs.extraPhotos()
                ? MealExtraPhotos.textKeys.map { ExtraShot(title: T($0.title), hint: T($0.hint)) }
                : [],
            // GP-0388: Den Zugang prüft die App vor der Kamera (`PremiumGate.estimateStart`). Ohne diese Angabe zeigte der Kern
            // im Ablauf seine eigene Bezahlseite.
            isFreeOfCharge: true,
            measuresDepth: measuresDepth,
            depthContext: depthContext,
            context: { analysisContext() },
            // GP-0201: eigener Datenschutz-Satz auf dem Kamera-Bildschirm, wörtlich nach dem Datenblatt.
            capturePrivacyLine: Z2CapturePrivacy.line(fineDetail: false),
            captureStyle: .framed(circle: true),
            capturePrivacyShort: Z2CapturePrivacy.short(fineDetail: false),
            consentGuide: Z2ConsentGuide.guide()
        )
    }

    /// Alles, was GainPlate selbst zur Auswertung mitschickt (Datenblatt in APP.md). Beim Text kommt `input = text` dazu,
    /// den Text selbst setzt der Kern als `description`. Gewicht, Alter, Ziel und Tagebuch gehören bewusst nicht hierher.
    /// Seit 28.12.2026 (K16) gehen auch die heute noch offenen kcal und das offene Eiweiß nicht mehr mit: Sie standen nur
    /// im Tipp-Teil der Anweisung. Was dir heute noch fehlt, rechnet das iPhone selbst und zeigt es neben dem Ergebnis.
    static func analysisContext(isText: Bool = false) -> [String: String] {
        isText ? ["input": "text"] : [:]
    }

    static let badges: [Badge] = [
        Badge(id: "first_scan", title: T("badge.first_scan"), detail: T("badge.first_scan.d"), systemImage: "camera.fill"),
        Badge(id: "meals_10", title: T("badge.meals_10"), detail: T("badge.meals_10.d"), systemImage: "fork.knife"),
        Badge(id: "meals_50", title: T("badge.meals_50"), detail: T("badge.meals_50.d"), systemImage: "trophy.fill"),
        Badge(id: "streak_3", title: T("badge.streak_3"), detail: T("badge.streak_3.d"), systemImage: "fork.knife"),
        Badge(id: "streak_7", title: T("badge.streak_7"), detail: T("badge.streak_7.d"), systemImage: "flame.circle.fill"),
        Badge(id: "streak_30", title: T("badge.streak_30"), detail: T("badge.streak_30.d"), systemImage: "crown.fill"),
        Badge(id: "kcal_goal", title: T("badge.kcal_goal"), detail: T("badge.kcal_goal.d"), systemImage: "target"),
        Badge(id: "protein_goal", title: T("badge.protein_goal"), detail: T("badge.protein_goal.d"), systemImage: "bolt.fill"),
        Badge(id: "weight_logged", title: T("badge.weight_logged"), detail: T("badge.weight_logged.d"), systemImage: "scalemass.fill"),
        Badge(id: "gained_1", title: T("badge.gained_1"), detail: T("badge.gained_1.d"), systemImage: "arrow.up.circle.fill"),
        Badge(id: "goal_reached", title: T("badge.goal_reached"), detail: T("badge.goal_reached.d"), systemImage: "star.circle.fill")
    ]

    /// Ziele im Fragebogen: Muskeln aufbauen, zunehmen, beides, Gewicht halten und (nach Zustimmung) abnehmen.
    static var goalOptions: [OnboardingOption] {
        var options: [OnboardingOption] = [
            OnboardingOption("muscle", title: T("q.goal.muscle"), subtitle: T("q.goal.muscle.sub"), systemImage: "dumbbell.fill"),
            OnboardingOption("gain", title: T("q.goal.gain"), subtitle: T("q.goal.gain.sub"), systemImage: "arrow.up.right"),
            OnboardingOption("both", title: T("q.goal.both"), subtitle: T("q.goal.both.sub"), systemImage: "equal.circle"),
            OnboardingOption("maintain", title: T("all1.q.goal.maintain"), subtitle: T("all1.q.goal.maintain.sub"),
                             systemImage: "equal"),
            // Paket Körperumbau (4.12.2026): rechnet wie Halten, immer angeboten (kein Abnehmen, `RecompGoal`).
            OnboardingOption(RecompGoal.raw, title: T("recomp.q.title"), subtitle: T("recomp.q.sub"),
                             systemImage: "figure.strengthtraining.traditional")
        ]
        if LoseRules.offered {
            options.append(OnboardingOption("lose", title: T("all1.q.goal.lose"), subtitle: T("all1.q.goal.lose.sub"),
                                            systemImage: "arrow.down.right"))
        }
        return options
    }

    static var questions: [OnboardingQuestion] {
        [
            OnboardingQuestion(
                id: "welcome", title: T("q.welcome.title"), subtitle: T("q.welcome.sub"),
                // Echtes Beispiel statt Symbol und Häkchenliste (Lehre 3): Foto, Spanne mit Grund, nächster Schritt.
                kind: .showcase(imageName: "demo-teller", lines: [
                    // Eine Zahl mit „ca.“, gerundet wie überall, ohne Sicherheitsstufe (Prüfer 2.12.2026, Punkte 1 und 7).
                    ShowcaseLine(WelcomeExample.line, detail: WelcomeExample.detail, systemImage: "fork.knife"),
                    ShowcaseLine(T("q.welcome.l2"), detail: T("q.welcome.l2.d"), systemImage: "target"),
                    ShowcaseLine(T("q.welcome.l3"), detail: T("q.welcome.l3.d"), systemImage: "barcode.viewfinder")
                ], footnote: T("q.welcome.foot"))
            ),
            OnboardingQuestion(
                id: "goal", title: T("q.goal.title"),
                // Alle drei Wege (Entscheidung 3.12.2026): aufbauen, halten, abnehmen. „Abnehmen“ erst nach Zustimmung von
                // Prüfer und Inhaber (`LoseRules.offered`).
                kind: .choice(goalOptions)
            ),
            // Auflage 5 (Prüfer 3.12.2026): einmalige Abfrage vor dem Abnehmen; „trifft zu“ heißt Halten mit Hinweis.
            // Auch vor dem Körperumbau: Eiweiß geht nur mit „Nichts davon“ auf die höhere Stufe (`RecompGoal.raisesProtein`).
            OnboardingQuestion(
                id: "loseHealth", title: T("all1.q.health.title"), subtitle: T("all1.q.health.sub"),
                kind: .choice([
                    OnboardingOption(LoseHealthCheck.none, title: T("all1.q.health.none")),
                    OnboardingOption(LoseHealthCheck.applies, title: T("all1.q.health.applies"))
                ]),
                // Nachprüfung 28.12. (K3): bei jedem Ziel; auch Aufbauen und Halten betrifft Schwangere und
                // Menschen mit Diabetes.
                isVisible: { _ in true }
            ),
            OnboardingQuestion(
                id: "sex", title: T("q.sex.title"), subtitle: T("q.sex.sub"),
                kind: .choice([
                    OnboardingOption("male", title: T("q.sex.male")),
                    OnboardingOption("female", title: T("q.sex.female")),
                    OnboardingOption("other", title: T("q.sex.other"))
                ])
            ),
            OnboardingQuestion(id: "birthYear", title: T("q.birth.title"), subtitle: T("q.birth.sub"), kind: .birthYear),
            OnboardingQuestion(
                id: "height", title: T("q.height.title"),
                kind: .number(unit: "cm", range: 140...220, step: 1, defaultValue: { answers in
                    answers["sex"] == "female" ? 167 : answers["sex"] == "male" ? 180 : 173
                })
            ),
            OnboardingQuestion(
                id: "weight", title: T("q.weight.title"), subtitle: T("q.weight.sub"),
                kind: .number(unit: "kg", range: 35...180, step: 0.5, defaultValue: { answers in
                    answers["sex"] == "female" ? 55 : 68
                })
            ),
            OnboardingQuestion(
                id: "target", title: T("q.target.title"), subtitle: T("q.target.sub"),
                kind: .number(unit: "kg", range: 36...200, step: 0.5, defaultValue: { answers in
                    let weight: Double = answers.double("weight") ?? 65
                    guard answers["goal"] == "lose" else { return weight + 5 }
                    return LoseRules.clampTarget(weight - 5, weight: weight, heightCm: answers.double("height") ?? 175)
                }),
                // Beim Halten ist das Wunschgewicht das jetzige.
                isVisible: { answers in answers["goal"] != "maintain" && answers["goal"] != RecompGoal.raw }
            ),
            // Paket P8 (Nr. 43): Schrittzahlen als grobe Hilfe in den Untertiteln; die Faktoren bleiben (`P8Questionnaire`).
            OnboardingQuestion(
                id: "activity", title: T("q.activity.title"), subtitle: T("p8.q.activity.sub"),
                kind: .choice([
                    OnboardingOption("low", title: T("q.activity.low"), subtitle: T("p8.q.activity.low.sub"), systemImage: "sofa.fill"),
                    OnboardingOption("medium", title: T("q.activity.medium"), subtitle: T("p8.q.activity.medium.sub"), systemImage: "figure.walk"),
                    OnboardingOption("high", title: T("q.activity.high"), subtitle: T("p8.q.activity.high.sub"), systemImage: "figure.run"),
                    OnboardingOption("veryHigh", title: T("q.activity.veryHigh"), subtitle: T("p8.q.activity.veryHigh.sub"), systemImage: "figure.strengthtraining.traditional")
                ])
            ),
            OnboardingQuestion(
                id: "trainingDays", title: T("q.training.title"),
                kind: .choice([
                    OnboardingOption("0", title: T("q.training.0")),
                    OnboardingOption("2", title: T("q.training.2")),
                    OnboardingOption("4", title: T("q.training.4")),
                    OnboardingOption("6", title: T("q.training.6"))
                ])
            ),
            // Paket P8 (Nr. 43): Kraft oder Ausdauer, nur wenn trainiert wird; überspringbar (`P8Questionnaire`).
            OnboardingQuestion(
                id: P8Questionnaire.trainingTypeID, title: T("p8.q.type.title"), subtitle: T("p8.q.type.sub"),
                kind: .choice([
                    OnboardingOption(P8Questionnaire.TrainingType.strength.rawValue, title: T("p8.q.type.strength"),
                                     subtitle: T("p8.q.type.strength.sub"), systemImage: "dumbbell.fill"),
                    OnboardingOption(P8Questionnaire.TrainingType.endurance.rawValue, title: T("p8.q.type.endurance"),
                                     subtitle: T("p8.q.type.endurance.sub"), systemImage: "figure.run"),
                    OnboardingOption(P8Questionnaire.TrainingType.mixed.rawValue, title: T("p8.q.type.mixed"),
                                     subtitle: T("p8.q.type.mixed.sub"), systemImage: "figure.mixed.cardio")
                ]),
                isSkippable: true,
                isVisible: { answers in (answers["trainingDays"] ?? "0") != "0" }
            ),
            // Trainingserfahrung (Nr. 7, entschieden 30.11.2026): gefragt, weil die Antwort den Plan sichtbar ändert
            // (Eiweiß je kg, beim Muskelaufbau Überschuss und Tempo; `TrainingExperience`). Der Plan nennt die Wirkung.
            OnboardingQuestion(
                id: "trainingExperience", title: T("dec5.q.exp.title"), subtitle: T("dec5.q.exp.sub"),
                kind: .choice([
                    OnboardingOption("none", title: T("dec5.q.exp.none"), subtitle: T("dec5.q.exp.none.sub")),
                    OnboardingOption("new", title: T("dec5.q.exp.new"), subtitle: T("dec5.q.exp.new.sub")),
                    OnboardingOption("some", title: T("dec5.q.exp.some"), subtitle: T("dec5.q.exp.some.sub")),
                    OnboardingOption("experienced", title: T("dec5.q.exp.experienced"),
                                     subtitle: T("dec5.q.exp.experienced.sub"))
                ])
            ),
            // Paket P8 (Nr. 43): Eiweiß-Vorliebe, ±0,2 g je kg bei gleichen Kalorien; überspringbar (`P8Questionnaire`).
            OnboardingQuestion(
                id: P8Questionnaire.proteinPreferenceID, title: T("p8.q.protein.title"), subtitle: T("p8.q.protein.sub"),
                kind: .choice([
                    OnboardingOption(P8Questionnaire.ProteinPreference.standard.rawValue, title: T("p8.q.protein.standard"),
                                     subtitle: T("p8.q.protein.standard.sub")),
                    OnboardingOption(P8Questionnaire.ProteinPreference.more.rawValue, title: T("p8.q.protein.more"),
                                     subtitle: T("p8.q.protein.more.sub")),
                    OnboardingOption(P8Questionnaire.ProteinPreference.less.rawValue, title: T("p8.q.protein.less"),
                                     subtitle: T("p8.q.protein.less.sub"))
                ]),
                isSkippable: true
            ),
            OnboardingQuestion(
                id: "appetite", title: T("q.appetite.title"),
                kind: .choice([
                    OnboardingOption("hard", title: T("q.appetite.hard"), systemImage: "tortoise.fill"),
                    OnboardingOption("sometimes", title: T("q.appetite.sometimes"), systemImage: "equal.circle.fill"),
                    OnboardingOption("easy", title: T("q.appetite.easy"), systemImage: "hare.fill")
                ])
            ),
            OnboardingQuestion(
                id: "edHistory", title: T("q.ed.title"), subtitle: T("q.ed.sub"),
                kind: .choice([
                    OnboardingOption("no", title: T("q.ed.no")),
                    OnboardingOption("yes", title: T("q.ed.yes")),
                    OnboardingOption("skip", title: T("q.ed.skip"))
                ])
            )
            // Die frühere Seite „So hilft dir GainPlate“ ist weg: kürzerer Weg zum ersten Foto (Lehre 3);
            // der Hinweis „Schätzungen, keine medizinische Beratung“ steht auf dem Plan und unter „Heute“.
        ]
    }
}
