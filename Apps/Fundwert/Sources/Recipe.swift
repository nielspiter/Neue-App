import SwiftUI
import PhotoCore

/// Das "Rezept" dieser App: alles, was sie vom Kern unterscheidet.
enum AppRecipe {
    static let appID = "antique"

    /// Grundstil „Estimaro Wertklammer“ in Orange (Projektstandard Design, Entwürfe v3 Runde 2): Weiß, feine Karten, Pillen-Knöpfe, Akzent Orange.
    /// Werte zentral in `Inv` (Views/Inventar.swift).
    static let theme = Theme(
        accent: Inv.stamp,
        accentSecondary: Inv.blue,
        // Orange in beiden Modi: weiße Schrift darauf (#CC3F0B: 4,9:1).
        onAccent: .white,
        fontDesign: .default,
        cornerRadius: 20,
        scanSymbol: "camera.fill",
        surface: .elevated,
        buttonShape: .capsule,
        buttonFill: .solid,
        backdrop: .grouped,
        headingWeight: .semibold,
        layout: LayoutVariants(
            shell: .dock,
            onboardingProgress: .bar,
            onboardingOptions: .tiles,
            onboardingCentered: false,
            entry: .straightToScan,
            paywall: .spotlight,
            discovery: .beam,
            captureFrame: .corners,
            roadmap: .stepper,
            // Entwurf „Wertklammer“ (v3, Profil): Karte mit Zahl der freien Schätzungen, Balken und Abo-Knopf ganz oben.
            profile: .card
        )
    )

    /// Zweite Akzentfarbe (früher Messing, jetzt Tintenblau). Name bleibt, weil viele Stellen ihn nutzen.
    static let brass = Inv.blue

    /// Hauptakzent (früher Ochsenblut, jetzt Stempelrot). Name bleibt, weil viele Stellen ihn nutzen.
    static let oxblood = Inv.stamp

    static let config = AppConfig(
        id: appID,
        displayName: "Estimaro",
        theme: theme,
        freeScans: 3,
        subscriptions: SubscriptionConfig(
            yearlyID: "fundwert.premium.yearly",
            monthlyID: "fundwert.premium.monthly",
            trialDays: 7,
            // Nur Beispielpreise für Bildschirmfotos (Vorschlag in APP.md bis zur Entscheidung des Inhabers). Käufer sehen
            // immer Preis, Testzeit und Abbuchung aus dem geladenen Apple-Angebot.
            sampleYearlyPrice: 34.99,
            sampleMonthlyPrice: 7.99
        ),
        legal: LegalLinks(
            privacy: URL(string: "https://nielspiter.github.io/Neue-App/fundwert/privacy.html")!,
            terms: LegalLinks.appleStandardTerms,
            support: URL(string: "https://nielspiter.github.io/Neue-App/fundwert/support.html")
        ),
        minimumAge: nil,
        showsEatingDisorderHelp: false,
        showsMedicalDisclaimer: false,
        texts: [
            "consent.title": T("core.consent.title"),
            "consent.send.title": T("core.consent.send.title"),
            "consent.send.detail": T("core.consent.send.detail"),
            "consent.local.title": T("core.consent.local.title"),
            "consent.local.detail": T("core.consent.local.detail"),
            "consent.control.title": T("core.consent.control.title"),
            "consent.agree": T("core.consent.agree"),
            "capture.private": T("core.capture.private"),
            "onboarding.price": T("core.onboarding.price"),
            "onboarding.price.free": T("core.onboarding.price.free")
        ]
    )

    static let paywall = PaywallContent(
        headline: T("paywall.headline"),
        subheadline: T("paywall.sub"),
        benefits: [
            // Ehrlich: begrenzt ist nur die Zahl der Einschätzungen, mit Abo die faire Grenze (`FairUse`).
            // Sammlung, Checkliste, Leitfäden, Sicherung bleiben gratis.
            PaywallBenefit(systemImage: "magnifyingglass", text: T("paywall.b.scans"), freeValue: "3×",
                           premiumValue: T("paywall.premium.fair", FairUse.dailyCap)),
            PaywallBenefit(systemImage: "bubble.left.and.text.bubble.right.fill", text: T("paywall.b.ask"),
                           freeValue: T("paywall.free.whileScans"), premiumValue: T("paywall.premium.fair", FairUse.dailyCap))
        ],
        symbol: "building.columns.fill"
    )

    /// Normale Einschätzung mit Zusatzfotos; am Flohmarkt (`askingPrice` > 0) nur ein schnelles Foto.
    static func scanConfig(answers: OnboardingAnswers, askingPrice: Double = 0, markLookup: Bool = false) -> ScanFlowConfig {
        let flea = askingPrice > 0
        return ScanFlowConfig(
            title: markLookup ? T("mark.scan.title") : flea ? T("flea.scan.title") : T("scan.title"),
            tips: markLookup ? [T("mark.scan.tip.1"), T("mark.scan.tip.2")]
                : flea ? [T("flea.scan.tip.1"), T("flea.scan.tip.2")] : [T("scan.tip.1"), T("scan.tip.2"), T("scan.tip.3")],
            analyzingSteps: [T("scan.step.1"), T("scan.step.2"), T("scan.step.3"), T("scan.step.4")],
            descriptionPrompt: flea || markLookup ? nil : T("scan.describe"),
            extraShots: markLookup ? [
                ExtraShot(title: T("mark.scan.extra"), hint: T("mark.scan.extra.hint"))
            ] : flea ? [
                ExtraShot(title: T("scan.extra.marks"), hint: T("flea.scan.extra.hint"))
            ] : [
                // Astra Runde 1: weitere Fotos klar als freiwillig, Hinweis je Objektart.
                ExtraShot(title: T("inv.shot.2"), hint: T("inv.shot.2.hint")),
                ExtraShot(title: T("inv.shot.3"), hint: T("inv.shot.3.hint")),
                ExtraShot(title: T("inv.shot.4"), hint: T("scan.extra.detail.hint"))
            ],
            context: {
                var context: [String: String] = [:]
                switch answers["situation"] {
                case "inherited": context["situation"] = "clearing an inherited household, wants to know what is worth keeping or selling"
                case "flea": context["situation"] = "regular flea market buyer looking for undervalued finds"
                case "collector": context["situation"] = "collector who wants to document and insure the collection"
                case "attic": context["situation"] = "found the object at home and is curious"
                default: break
                }
                // Der Stand-Preis bleibt auf dem Gerät (Urteil wird hier gerechnet), damit er die Schätzung nicht färbt.
                if flea { context["flea_market"] = "yes" }
                if markLookup { context["mark_lookup"] = "yes" }
                return context
            }
        )
    }

    static let badges: [Badge] = [
        Badge(id: "first_find", title: T("badge.first_find"), detail: T("badge.first_find.d"), systemImage: "magnifyingglass"),
        Badge(id: "first_mark", title: T("badge.first_mark"), detail: T("badge.first_mark.d"), systemImage: "seal.fill"),
        Badge(id: "checked", title: T("badge.checked"), detail: T("badge.checked.d"), systemImage: "checklist.checked"),
        Badge(id: "dossier", title: T("badge.dossier"), detail: T("badge.dossier.d"), systemImage: "folder.fill"),
        Badge(id: "bargain", title: T("badge.bargain"), detail: T("badge.bargain.d"), systemImage: "cart.fill"),
        Badge(id: "collection_10", title: T("badge.collection_10"), detail: T("badge.collection_10.d"), systemImage: "building.columns.fill"),
        Badge(id: "centuries_3", title: T("badge.centuries_3"), detail: T("badge.centuries_3.d"), systemImage: "hourglass"),
        Badge(id: "treasure", title: T("badge.treasure"), detail: T("badge.treasure.d"), systemImage: "crown.fill")
    ]

    /// Kurze Begrüßung: drei Seiten, dann direkt das erste Foto.
    static var questions: [OnboardingQuestion] {
        [
            OnboardingQuestion(
                id: "welcome", title: T("q.welcome.title"), subtitle: T("q.welcome.sub"),
                kind: .info(systemImage: "building.columns.fill", bullets: [T("q.welcome.b1"), T("q.welcome.b2"), T("q.welcome.b3")])
            ),
            OnboardingQuestion(
                id: "situation", title: T("q.situation.title"), subtitle: T("q.situation.sub"),
                kind: .choice([
                    OnboardingOption("inherited", title: T("q.situation.inherited"), systemImage: "house.fill"),
                    OnboardingOption("flea", title: T("q.situation.flea"), systemImage: "cart.fill"),
                    OnboardingOption("collector", title: T("q.situation.collector"), systemImage: "building.columns.fill"),
                    OnboardingOption("attic", title: T("q.situation.attic"), systemImage: "shippingbox.fill")
                ])
            ),
            OnboardingQuestion(
                id: "interests", title: T("q.interests.title"), subtitle: T("q.interests.sub"),
                kind: .multiChoice([
                    OnboardingOption("porcelain_ceramics", title: T("cat.porcelain_ceramics"), systemImage: "cup.and.saucer.fill"),
                    OnboardingOption("furniture", title: T("cat.furniture"), systemImage: "chair.lounge.fill"),
                    OnboardingOption("painting", title: T("cat.painting"), systemImage: "photo.artframe"),
                    OnboardingOption("silver_metal", title: T("cat.silver_metal"), systemImage: "fork.knife"),
                    OnboardingOption("clock_watch", title: T("cat.clock_watch"), systemImage: "clock.fill"),
                    OnboardingOption("toy", title: T("cat.toy"), systemImage: "teddybear.fill"),
                    OnboardingOption("jewelry", title: T("cat.jewelry"), systemImage: "sparkle"),
                    OnboardingOption("other", title: T("cat.other"), systemImage: "shippingbox.fill")
                ])
            )
        ]
    }
}

/// Abzeichen nach jeder Änderung prüfen.
@MainActor
enum Achievements {
    static func evaluate(finds: [Find], badges: BadgeStore) {
        let collection = finds.filter(\.inCollection)
        badges.evaluate("first_find", when: !finds.isEmpty)
        badges.evaluate("first_mark", when: finds.contains { !($0.analysis?.marks.isEmpty ?? true) })
        badges.evaluate("checked", when: finds.contains { Valuation.checkProgress($0) >= 1 && !($0.analysis?.checklist.isEmpty ?? true) })
        badges.evaluate("dossier", when: finds.contains { Valuation.stage(of: $0) >= .documented })
        badges.evaluate("bargain", when: finds.contains { find in
            // Nur bei belegter Echtheit und unter dem unteren Wert (oder dem selbst nachgesehenen).
            guard find.paidPrice > 0, Valuation.priceCall(for: find) == .worth else { return false }
            return Valuation.boughtBelowEstimate(find)
        })
        badges.evaluate("collection_10", when: collection.count >= 10)
        badges.evaluate("centuries_3", when: Valuation.eras(of: collection).filter { $0.century > 0 }.count >= 3)
        badges.evaluate("treasure", when: collection.contains { find in
            Valuation.ownValue(find) >= 500
                || (find.analysis.map { !Valuation.isValueUnclear($0) && $0.value.normalized.typical >= 500 } ?? false)
        })
    }
}
