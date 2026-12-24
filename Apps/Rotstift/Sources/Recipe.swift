import SwiftUI
import PhotoCore

/// Das "Rezept" dieser App: alles, was sie vom Kern unterscheidet.
enum AppRecipe {
    static let appID = "correction"

    /// Grundstil „Graphit + Marker“ (Entwürfe v2 nach Projektstandard Design 14.12. 23:25, entwuerfe/bewertung.md):
    /// Weiß, kühlgraue Flächen, Graphit-Schwarz als Akzent (schwarzer Pillenknopf), Textmarker-Gelb nur unter Fehlern und Wichtigem,
    /// Systemschrift, große Zahlen leicht, Radius 16. Andere Grundstile (Lila Stift, Leuchtorange) siehe entwuerfe/auswahl.html;
    /// alter Stil „Heftrand“ in entwuerfe/alt/.
    static let marker = Color(hex: 0xFFE45C)
    /// Graphit im hellen, fast Weiß im dunklen Modus (sonst verschwände der schwarze Knopf auf dunklem Grund).
    static let graphite = Color(UIColor { $0.userInterfaceStyle == .dark
        ? UIColor(red: 0.96, green: 0.96, blue: 0.97, alpha: 1)
        : UIColor(red: 0x11 / 255, green: 0x13 / 255, blue: 0x17 / 255, alpha: 1) })
    static let onGraphite = Color(UIColor { $0.userInterfaceStyle == .dark ? .black : .white })
    /// Markenzeichen „Rotstift auf dem Blatt“ (Design-Prüfung 22.12., Rotstift-D1): Koralle #FF5A4E, im Dunkelmodus heller
    /// (#FF7A6E), damit die feinen Striche auf dunklem Grund gut lesbar bleiben. Nur für Korrekturzeichen auf dem Foto,
    /// den Punkt „offen“ und kleine Zeichen – nie als Fläche, Hintergrund oder Textfarbe für Fließtext. Graphit bleibt für Hauptknöpfe.
    static let coral = Color(UIColor { $0.userInterfaceStyle == .dark
        ? UIColor(red: 0xFF / 255, green: 0x7A / 255, blue: 0x6E / 255, alpha: 1)
        : UIColor(red: 0xFF / 255, green: 0x5A / 255, blue: 0x4E / 255, alpha: 1) })

    static let theme = Theme(
        accent: graphite,
        accentSecondary: Color(hex: 0x6B7280),
        onAccent: onGraphite,
        fontDesign: .default,
        cornerRadius: 20,
        scanSymbol: "checkmark",
        surface: .filled,
        buttonShape: .capsule,
        buttonFill: .solid,
        backdrop: .plain,
        headingWeight: .semibold,
        layout: LayoutVariants(
            shell: .classic,
            onboardingProgress: .segments,
            onboardingOptions: .rows,
            onboardingCentered: false,
            entry: .straightToScan,
            paywall: .comparison,
            // Rotstift-D6: ruhig (großes Blatt, ein Satz, schmaler Balken) statt Liste mit Kreisformen. Hell ist keine
            // Variante des Kerns: DiscoveryView legt immer Schwarz unter das Foto.
            discovery: .calm,
            captureFrame: .portrait,
            roadmap: .cards
        )
    )

    static let config = AppConfig(
        id: appID,
        displayName: "Margino",
        theme: theme,
        freeScans: 3,
        subscriptions: SubscriptionConfig(
            yearlyID: "rotstift.premium.yearly",
            monthlyID: "rotstift.premium.monthly",
            // Bewusst kein Wochenabo (Messlatte A4: Wochenabos gelten in der Nische als Abzocke).
            trialDays: 7,
            // Beispielpreise für Vorschau und Bildschirmfotos wie im Preisblatt (APP.md).
            sampleMonthlyPrice: 5.99
        ),
        legal: LegalLinks(
            privacy: URL(string: "https://nielspiter.github.io/Neue-App/rotstift/privacy.html")!,
            terms: LegalLinks.appleStandardTerms,
            support: URL(string: "https://nielspiter.github.io/Neue-App/rotstift/support.html")
        ),
        minimumAge: nil,
        showsEatingDisorderHelp: false,
        showsMedicalDisclaimer: false
    )

    /// Bei jedem Aufruf neu, damit die Texte der gewählten Sprache folgen.
    static var paywall: PaywallContent { PaywallContent(
        headline: T("paywall.headline"),
        subheadline: T("paywall.sub"),
        benefits: [
            PaywallBenefit(systemImage: "checkmark.circle.fill", text: T("paywall.b.scans"), freeValue: "3×", premiumValue: "∞"),
            PaywallBenefit(systemImage: "doc.on.doc.fill", text: T("paywall.b.pages"), freeValue: "✓"),
            PaywallBenefit(systemImage: "face.smiling.fill", text: T("paywall.b.child"), freeValue: "✓"),
            PaywallBenefit(systemImage: "pencil.and.list.clipboard", text: T("paywall.b.practice"), freeValue: "✓"),
            PaywallBenefit(systemImage: "chart.line.uptrend.xyaxis", text: T("paywall.b.progress"), freeValue: "✓")
        ],
        // Markennäher als ein allgemeiner Haken (Rotstift-D25): Stift mit Handstrich, SF Symbols 5 (ab iOS 17).
        symbol: "pencil.and.scribble"
    ) }

    /// Wörter der Kopfzeile, ab denen geschwärzt wird, in allen Sprachen der App. Der Kern vergleicht mit „enthält“; kurze Wörter
    /// wie „nom“ stehen deshalb nur mit Doppelpunkt da (sonst träfe es auch „Les nombres“). Mit und ohne Akzente,
    /// weil die Texterkennung sie manchmal weglässt.
    static let redactionKeywords: [String] = RedactionConfig.nameFields + [
        "nom :", "nom:", "nom et", "prénom", "prenom", "classe", "élève", "eleve",
        "nombre:", "nombre :", "nombre y", "apellido", "curso", "fecha", "alumno", "alumna",
        "nome:", "nome :", "nome e", "cognome", "alunno", "alunna", "data:", "data :",
        "apelido", "turma", "aluno", "aluna",
        "naam", "klas:", "klas :", "leerling",
        "imię", "imie i", "nazwisko", "klasa", "uczeń", "uczen:", "uczennica"
    ]

    static func scanConfig(answers: OnboardingAnswers) -> ScanFlowConfig {
        ScanFlowConfig(
            title: T("scan.title"),
            tips: [T("scan.tip.1"), T("scan.tip.2"), T("scan.tip.3")],
            analyzingSteps: [T("scan.step.1"), T("scan.step.2"), T("scan.step.3"), T("scan.step.4")],
            descriptionPrompt: T("scan.describe"),
            extraShots: [
                ExtraShot(title: T("scan.page.2"), hint: T("scan.page.hint")),
                ExtraShot(title: T("scan.page.3"), hint: T("scan.page.hint")),
                // Rotstift-P5: Der 4. Platz ist Seite 4 oder (freiwillig) das Lösungsblatt; „bis zu 4 Seiten“ stimmt so.
                // Ein Lösungsblatt gilt als Maßstab, die KI erkennt es am Inhalt (proxy/src/recipes/correction.ts).
                ExtraShot(title: T("scan.key"), hint: T("scan.key.hint"))
            ],
            // Schärfere Fotos (sendsFineDetail) erst nach der Modellentscheidung des Inhabers (Mehrkosten).
            // Name, Klasse, Datum oben auf dem Blatt vor dem Senden schwärzen; der Nutzer prüft die Vorschau.
            consentNote: T("consent.note"),
            redaction: RedactionConfig(keywords: redactionKeywords),
            context: { context(answers: answers) }
        )
    }

    /// Hinweise an die KI aus dem Fragebogen (ohne persönliche Daten).
    static func context(answers: OnboardingAnswers) -> [String: String] {
        var context: [String: String] = [:]
        switch answers["role"] {
        case "teacher": context["role"] = "a teacher correcting a class set"
        case "tutor": context["role"] = "a tutor"
        case "parent": context["role"] = "a parent helping their child"
        default: break
        }
        switch answers["level"] {
        case "primary": context["level"] = "primary school, grades 1 to 4"
        case "secondary": context["level"] = "secondary school, grades 5 to 10"
        case "upper": context["level"] = "upper secondary school, grades 11 to 13"
        default: break
        }
        return context
    }

    static var badges: [Badge] { [
        Badge(id: "first", title: T("badge.first"), detail: T("badge.first.d"), systemImage: "checkmark.seal.fill"),
        Badge(id: "five", title: T("badge.five"), detail: T("badge.five.d"), systemImage: "books.vertical.fill"),
        Badge(id: "discussed", title: T("badge.discussed"), detail: T("badge.discussed.d"), systemImage: "bubble.left.and.bubble.right.fill"),
        Badge(id: "practice_1", title: T("badge.practice_1"), detail: T("badge.practice_1.d"), systemImage: "pencil"),
        Badge(id: "practice_10", title: T("badge.practice_10"), detail: T("badge.practice_10.d"), systemImage: "pencil.and.list.clipboard"),
        Badge(id: "followup", title: T("badge.followup"), detail: T("badge.followup.d"), systemImage: "flag.checkered"),
        Badge(id: "improved", title: T("badge.improved"), detail: T("badge.improved.d"), systemImage: "chart.line.uptrend.xyaxis"),
        Badge(id: "perfect", title: T("badge.perfect"), detail: T("badge.perfect.d"), systemImage: "star.fill")
    ] }

    /// Kurze Begrüßung: drei Seiten, dann direkt das erste Foto.
    static var questions: [OnboardingQuestion] {
        [
            OnboardingQuestion(
                id: "welcome", title: T("q.welcome.title"), subtitle: T("q.welcome.sub"),
                // Echtes Beispiel statt Symbol: Ausschnitt der englischen Beispielseite mit Ergebnissen aus dem Rezepttest.
                kind: .showcase(imageName: "welcome-beispiel.jpg", lines: [
                    ShowcaseLine(T("q.welcome.l1"), detail: T("q.welcome.l1.detail"), systemImage: "pencil.line"),
                    ShowcaseLine(T("q.welcome.l3"), detail: T("q.welcome.l3.detail"), systemImage: "lightbulb")
                ], footnote: T("q.welcome.b3"))
            ),
            OnboardingQuestion(
                id: "role", title: T("q.role.title"), subtitle: T("q.role.sub"),
                kind: .choice([
                    OnboardingOption("parent", title: T("q.role.parent"), subtitle: T("q.role.parent.sub"), systemImage: "figure.and.child.holdinghands"),
                    OnboardingOption("teacher", title: T("q.role.teacher"), subtitle: T("q.role.teacher.sub"), systemImage: "person.crop.rectangle.stack.fill"),
                    OnboardingOption("tutor", title: T("q.role.tutor"), subtitle: T("q.role.tutor.sub"), systemImage: "lightbulb.fill")
                ])
            ),
            OnboardingQuestion(
                id: "level", title: T("q.level.title"), subtitle: T("q.level.sub"),
                kind: .choice([
                    OnboardingOption("primary", title: T("q.level.primary"), subtitle: T("q.level.primary.sub"), systemImage: "pencil"),
                    OnboardingOption("secondary", title: T("q.level.secondary"), subtitle: T("q.level.secondary.sub"), systemImage: "book.fill"),
                    OnboardingOption("upper", title: T("q.level.upper"), subtitle: T("q.level.upper.sub"), systemImage: "graduationcap.fill")
                ])
            )
        ]
    }
}

/// Abzeichen.
@MainActor
enum Achievements {
    static func evaluate(corrections: [Correction], badges: BadgeStore) {
        badges.evaluate("first", when: !corrections.isEmpty)
        badges.evaluate("five", when: corrections.count >= 5)
        badges.evaluate("discussed", when: corrections.contains { $0.discussedAt != nil })
        let solved = Insights.practiceSolved(corrections)
        badges.evaluate("practice_1", when: solved >= 1)
        badges.evaluate("practice_10", when: solved >= 10)
        badges.evaluate("followup", when: corrections.contains { FollowUp.isComplete($0) })
        badges.evaluate("improved", when: Insights.hasImproved(corrections))
        badges.evaluate("perfect", when: corrections.contains { $0.countsForProgress && $0.pointsAwarded >= $0.pointsMax })
    }
}
