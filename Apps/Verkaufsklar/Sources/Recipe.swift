import SwiftUI
import PhotoCore
import UserNotifications

/// Das "Rezept" dieser App: alles, was sie vom Kern unterscheidet.
enum AppRecipe {
    static let appID = "listing"

    /// Aufbau laut docs/VARIANTEN.md, Zeile "Inserat-Generator".
    static let theme = Theme(
        accent: Color(hex: 0x2348D6),
        accentSecondary: Color(hex: 0x00A6C8),
        onAccent: .white,
        fontDesign: .serif,
        cornerRadius: 18,
        scanSymbol: "text.below.photo.fill",
        surface: .outlined,
        buttonShape: .capsule,
        buttonFill: .gradient,
        backdrop: .plain,
        headingWeight: .bold,
        layout: LayoutVariants(
            shell: .floating,
            onboardingProgress: .segments,
            onboardingOptions: .rows,
            onboardingCentered: true,
            entry: .straightToScan,
            paywall: .comparison,
            discovery: .beam,
            captureFrame: .rounded,
            roadmap: .stepper
        )
    )

    static let config = AppConfig(
        id: appID,
        displayName: "Verkaufsklar",
        theme: theme,
        freeScans: 3,
        subscriptions: SubscriptionConfig(
            yearlyID: "verkaufsklar.premium.yearly",
            monthlyID: "verkaufsklar.premium.monthly",
            weeklyID: "verkaufsklar.premium.weekly",
            trialDays: 3
        ),
        legal: LegalLinks(
            privacy: URL(string: "https://nielspiter.github.io/Neue-App/verkaufsklar/privacy.html")!,
            terms: LegalLinks.appleStandardTerms,
            support: URL(string: "https://nielspiter.github.io/Neue-App/verkaufsklar/support.html")
        ),
        minimumAge: nil,
        showsEatingDisorderHelp: false,
        showsMedicalDisclaimer: false
    )

    /// Ehrlich: ohne Abo gehen drei Inserate, alles andere ist auch ohne Abo dabei.
    static let paywall = PaywallContent(
        headline: T("paywall.headline"),
        subheadline: T("paywall.sub"),
        benefits: [
            PaywallBenefit(systemImage: "text.below.photo.fill", text: T("paywall.b.listings"), freeValue: "3", premiumValue: "∞"),
            PaywallBenefit(systemImage: "square.stack.3d.up.fill", text: T("paywall.b.platforms"), freeValue: "✓"),
            PaywallBenefit(systemImage: "bubble.left.and.bubble.right.fill", text: T("paywall.b.replies"), freeValue: "✓"),
            PaywallBenefit(systemImage: "shippingbox.fill", text: T("paywall.b.tracking"), freeValue: "✓")
        ],
        symbol: "text.below.photo.fill"
    )

    static func scanConfig(answers: OnboardingAnswers) -> ScanFlowConfig {
        ScanFlowConfig(
            title: T("scan.title"),
            tips: [T("scan.tip.1"), T("scan.tip.2"), T("scan.tip.3")],
            analyzingSteps: [T("scan.step.1"), T("scan.step.2"), T("scan.step.3"), T("scan.step.4")],
            descriptionPrompt: T("scan.describe"),
            extraShots: [
                ExtraShot(title: T("scan.extra.back"), hint: T("scan.extra.back.hint")),
                ExtraShot(title: T("scan.extra.label"), hint: T("scan.extra.label.hint")),
                ExtraShot(title: T("scan.extra.flaw"), hint: T("scan.extra.flaw.hint"))
            ],
            context: {
                var context: [String: String] = [:]
                let markets = answers.list("markets").filter { $0 != "none" }
                if !markets.isEmpty { context["preferred_markets"] = markets.joined(separator: ", ") }
                context["handover"] = Preferences.handover(answers: answers)
                context["tone"] = Preferences.tone
                return context
            }
        )
    }

    static let badges: [Badge] = [
        Badge(id: "first_listing", title: T("badge.first_listing"), detail: T("badge.first_listing.d"), systemImage: "text.below.photo.fill"),
        Badge(id: "online", title: T("badge.online"), detail: T("badge.online.d"), systemImage: "antenna.radiowaves.left.and.right"),
        Badge(id: "crosspost", title: T("badge.crosspost"), detail: T("badge.crosspost.d"), systemImage: "square.stack.3d.up.fill"),
        Badge(id: "photo_pro", title: T("badge.photo_pro"), detail: T("badge.photo_pro.d"), systemImage: "camera.aperture"),
        Badge(id: "first_sale", title: T("badge.first_sale"), detail: T("badge.first_sale.d"), systemImage: "checkmark.seal.fill"),
        Badge(id: "quick_sale", title: T("badge.quick_sale"), detail: T("badge.quick_sale.d"), systemImage: "bolt.fill"),
        Badge(id: "tidy", title: T("badge.tidy"), detail: T("badge.tidy.d"), systemImage: "sparkles"),
        Badge(id: "sales_10", title: T("badge.sales_10"), detail: T("badge.sales_10.d"), systemImage: "trophy.fill")
    ]

    /// Kurze Begrüßung: drei Seiten, dann direkt das erste Foto.
    static var questions: [OnboardingQuestion] {
        [
            OnboardingQuestion(
                id: "welcome", title: T("q.welcome.title"), subtitle: T("q.welcome.sub"),
                kind: .info(systemImage: "text.below.photo.fill", bullets: [T("q.welcome.b1"), T("q.welcome.b2"), T("q.welcome.b3")])
            ),
            OnboardingQuestion(
                id: "markets", title: T("q.markets.title"), subtitle: T("q.markets.sub"),
                kind: .multiChoice([
                    OnboardingOption("kleinanzeigen", title: "Kleinanzeigen", subtitle: T("q.markets.kleinanzeigen"), systemImage: "mappin.and.ellipse"),
                    OnboardingOption("vinted", title: "Vinted", subtitle: T("q.markets.vinted"), systemImage: "tshirt.fill"),
                    OnboardingOption("ebay", title: "eBay", subtitle: T("q.markets.ebay"), systemImage: "hammer.fill"),
                    OnboardingOption("none", title: T("q.markets.none"), systemImage: "sparkles")
                ])
            ),
            OnboardingQuestion(
                id: "handover", title: T("q.handover.title"), subtitle: T("q.handover.sub"),
                kind: .choice([
                    OnboardingOption("both", title: T("q.handover.both"), subtitle: T("q.handover.both.sub"), systemImage: "arrow.left.arrow.right"),
                    OnboardingOption("shipping", title: T("q.handover.shipping"), subtitle: T("q.handover.shipping.sub"), systemImage: "shippingbox.fill"),
                    OnboardingOption("pickup", title: T("q.handover.pickup"), subtitle: T("q.handover.pickup.sub"), systemImage: "figure.walk")
                ])
            )
        ]
    }
}

/// Einstellungen im Profil (nur auf dem Gerät).
enum Preferences {
    static let handoverKey = "verkaufsklar.handover"
    static let toneKey = "verkaufsklar.tone"
    static let remindersKey = "verkaufsklar.reminders"

    /// Übergabe aus dem Profil, sonst aus dem Fragebogen.
    static func handover(answers: OnboardingAnswers) -> String {
        UserDefaults.standard.string(forKey: handoverKey) ?? answers["handover"] ?? "both"
    }

    static var tone: String { UserDefaults.standard.string(forKey: toneKey) ?? "normal" }

    static var remindersOn: Bool { UserDefaults.standard.object(forKey: remindersKey) as? Bool ?? true }
}

/// Abzeichen auswerten.
@MainActor
enum Achievements {
    static func evaluate(items: [SaleItem], badges: BadgeStore) {
        let sold = items.filter { $0.stage.isSold }
        badges.evaluate("first_listing", when: !items.isEmpty)
        badges.evaluate("online", when: items.contains { $0.stage >= .listed })
        badges.evaluate("crosspost", when: items.contains { $0.posted.count >= 2 })
        badges.evaluate("photo_pro", when: items.contains { ($0.analysis?.photoCheck.clampedScore ?? 0) >= 85 })
        badges.evaluate("first_sale", when: !sold.isEmpty)
        badges.evaluate("quick_sale", when: sold.contains { (Planner.daysToSell($0) ?? 99) <= 3 })
        badges.evaluate("tidy", when: items.contains { $0.stage == .done && $0.posted.count >= 2 && $0.leftToRemove.isEmpty })
        badges.evaluate("sales_10", when: sold.count >= 10)
    }
}

/// Erinnerung, wenn ein Inserat länger als erwartet online ist (läuft nur auf dem iPhone).
enum SaleReminders {
    static func id(_ item: SaleItem) -> String { "sale.\(item.id.uuidString)" }

    @MainActor
    static func schedule(for item: SaleItem) {
        guard Preferences.remindersOn else { return }
        let days = Planner.expectedDays(item)
        let identifier = id(item)
        let title = item.title
        Task {
            guard await Reminders.requestPermission() else { return }
            let content = UNMutableNotificationContent()
            content.title = T("reminder.title")
            content.body = T("reminder.body", title)
            content.sound = .default
            let trigger = UNTimeIntervalNotificationTrigger(timeInterval: TimeInterval(days + 1) * 86_400, repeats: false)
            try? await UNUserNotificationCenter.current().add(UNNotificationRequest(identifier: identifier, content: content, trigger: trigger))
        }
    }

    static func cancel(for item: SaleItem) {
        Reminders.cancel([id(item)])
    }
}
