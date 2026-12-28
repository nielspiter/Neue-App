import SwiftUI
import PhotoCore

/// Das "Rezept" dieser App: alles, was sie vom Kern unterscheidet.
enum AppRecipe {
    static let appID = "correction"

    /// „Textmarker statt Rotstift“: weiße Seite, eine Randlinie, Zeichen in Tinte, Textmarker-Gelb nur an der Fehlerstelle.
    /// Farben, Schrift und Randraster stehen in `Views/Margin.swift`.
    static let theme: Theme = {
        var theme = baseTheme
        theme.page = Color.ground
        return theme
    }()

    private static let baseTheme = Theme(
        accent: Color.ink,
        accentSecondary: Color.subtleText,
        onAccent: Color.onInk,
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
            onboardingAligned: true,
            entry: .straightToScan,
            // Die App zeigt ihre eigene Seite (`PremiumPage`, gesetzt als `paywallPage` in RotstiftApp).
            paywall: .calm,
            // Rotstift-D6: ruhig (großes Blatt, ein Satz, schmaler Balken) statt Liste mit Kreisformen. Hell ist keine
            // Variante des Kerns: DiscoveryView legt immer Schwarz unter das Foto.
            discovery: .calm,
            captureFrame: .portrait,
            roadmap: .cards,
            consent: .hairline,
            profile: .card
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
    static var paywall: PaywallContent {
        var content = PaywallContent(
            headline: T("paywall.headline"),
            subheadline: T("paywall.sub"),
            benefits: [
                PaywallBenefit(systemImage: "text.bubble", text: T("paywall.b.ladder")),
                PaywallBenefit(systemImage: "pencil.line", text: T("paywall.b.practice")),
                PaywallBenefit(systemImage: "doc.on.doc", text: T("paywall.b.pages"))
            ],
            symbol: "",
            // Stimmt so im Code: `hasAccess` begrenzt nur die Zahl der Korrekturen.
            freeNote: T("paywall.free")
        )
        content.monthlyPriceFormat = T("paywall.permonth")
        // Erste Abbuchung und Kündigung stehen genau einmal: im Kleingedruckten am Kaufknopf.
        content.repeatsTerms = false
        return content
    }

    /// Wörter der Kopfzeile, ab denen geschwärzt wird, in allen Sprachen der App. Ohne Doppelpunkt genügt das ganze Wort in der
    /// Zeile, mit Doppelpunkt muss er dastehen (oder Vor- und Nachname folgen). Mit und ohne Akzente, weil die Texterkennung sie
    /// manchmal weglässt.
    static let redactionKeywords: [String] = RedactionConfig.nameFields.filter { !pupils.contains($0) } + [
        "nom :", "nom:", "nom et", "prénom", "prenom", "classe",
        "nombre:", "nombre :", "nombre y", "apellido", "curso", "fecha",
        "nome:", "nome :", "nome e", "cognome", "data:", "data :",
        "apelido", "turma",
        "naam", "klas:", "klas :", "groep:", "leerlingnummer",
        "imię", "imie i", "nazwisko", "klasa",
        "kl.", "kl 1", "kl 2", "kl 3", "kl 4", "kl 5", "kl 6", "kl 7", "kl 8", "kl 9", "tel.", "telefonnummer", "handynummer", "geb.", "unterschrift", "wohnhaft", "nms", "brg", "gs", "schüler/in", "schülernummer", "schülernr", "student name", "student id", "anschrift", "wohnort", "heft gehört", "heft von"
    ] + (pupils + schoolAndAddress).flatMap { [$0 + ":", $0 + " :"] } + schools

    /// Nur als Feld („Schüler: Mia“): Sonst wäre jede Sachaufgabe wie „Ein Schüler kauft 3 Hefte“ überdeckt.
    private static let pupils = [
        "schüler", "schülerin", "schülern", "schülerinnen", "student", "students", "pupil", "élève", "eleve", "élèves", "eleves",
        "alumno", "alumna", "alumnos", "alumnas", "alunno", "alunna", "alunni", "aluno", "aluna", "alunos", "alunas",
        "leerling", "leerlingen", "uczeń", "uczen", "uczennica"
    ]
    private static let schoolAndAddress = [
        "schule", "lehrer", "lehrerin", "lehrkraft", "adresse", "straße", "strasse", "wohnhaft", "plz", "ort", "telefon", "tel", "handy", "e-mail", "email", "geburtstag", "vs", "ms",
        "school", "teacher", "grade", "address", "phone", "école", "ecole", "enseignant", "enseignante", "maître", "maîtresse", "téléphone",
        "escuela", "colegio", "maestro", "maestra", "profesor", "profesora", "dirección", "direccion", "teléfono", "scuola", "insegnante", "indirizzo",
        "escola", "professor", "professora", "morada", "endereço", "telefone", "leerkracht", "juf", "meester", "adres", "telefoon", "szkoła", "szkola", "nauczyciel", "nauczycielka"
    ]
    /// Schulname ohne Feldwort: „Volksschule Musterdorf“.
    private static let schools = [
        "grundschule", "volksschule", "mittelschule", "hauptschule", "realschule", "gesamtschule", "oberschule", "musikschule", "montessorischule", "gymnasium",
        "primary school", "elementary school", "middle school", "high school", "école primaire", "école élémentaire", "école maternelle",
        "scuola primaria", "scuola media", "escola básica", "escola primária", "basisschool", "szkoła podstawowa"
    ]

    /// Eine Seite ist der Normalfall: Nach dem ersten Foto kommt gleich die Schwärz-Vorschau (dort geht „Neues Foto“ ohne Kosten).
    /// - Parameters:
    ///   - morePages: vor dem Auslösen gewählt: bis zu vier Seiten oder das Lösungsblatt, dann „Auswerten“.
    ///   - onMorePages: schaltet um, als sichtbare Zeile unter dem Auslöser. `nil` = keine Zeile.
    static func scanConfig(answers: OnboardingAnswers, morePages: Bool = false, onMorePages: (() -> Void)? = nil) -> ScanFlowConfig {
        ScanFlowConfig(
            title: T("scan.title"),
            tips: [T("scan.tip.1"), T("scan.tip.2"), morePages ? T("scan.tip.3") : T("scan.tip.more")],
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
            autoAnalyzeAfterFirstShot: !morePages,
            alternateEntries: onMorePages.map { [AlternateEntry(title: morePages ? T("scan.single") : T("scan.more"), action: $0)] } ?? [],
            redaction: RedactionConfig(keywords: redactionKeywords, hint: T("scan.redact.hint")),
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
                // Bild: das Beispielblatt mit Denkfrage (`ExampleWithNote`, gesetzt als `onboardingHero` in RotstiftApp).
                kind: .info(systemImage: "doc.text", bullets: [])
            ),
            OnboardingQuestion(
                id: "role", title: T("q.role.title"), subtitle: T("q.role.sub"),
                kind: .choice([
                    OnboardingOption("parent", title: T("q.role.parent"), subtitle: T("q.role.parent.sub")),
                    OnboardingOption("teacher", title: T("q.role.teacher"), subtitle: T("q.role.teacher.sub")),
                    OnboardingOption("tutor", title: T("q.role.tutor"), subtitle: T("q.role.tutor.sub"))
                ])
            ),
            OnboardingQuestion(
                id: "level", title: T("q.level.title"), subtitle: T("q.level.sub"),
                kind: .choice([
                    OnboardingOption("primary", title: T("q.level.primary"), subtitle: T("q.level.primary.sub")),
                    OnboardingOption("secondary", title: T("q.level.secondary"), subtitle: T("q.level.secondary.sub")),
                    OnboardingOption("upper", title: T("q.level.upper"), subtitle: T("q.level.upper.sub"))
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
