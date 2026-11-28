import SwiftUI
import PhotoCore
import StoreKit

/// Seite nach dem Fragebogen: das eigene Prüfprofil, wie es weitergeht, der ehrliche Datenschutz-Satz
/// und was es kostet. Danach geht es direkt in die App (keine Bezahlseite vor dem ersten Ergebnis).
struct PlanView: View {
    @Environment(\.theme) private var theme
    @Environment(CoreServices.self) private var core
    let profile: DietProfile
    let onContinue: () -> Void

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 20) {
                VStack(alignment: .leading, spacing: 6) {
                    Text(T("plan.title")).font(theme.heading(.largeTitle))
                    Text(T("plan.sub")).font(theme.font(.body)).foregroundStyle(.secondary)
                }
                Card {
                    VStack(alignment: .leading, spacing: 10) {
                        Text(T("plan.profile")).font(theme.font(.caption, weight: .semibold)).foregroundStyle(.secondary)
                        FlowLayout(spacing: 8) {
                            ForEach(profile.diets) { diet in Chip(diet.title, systemImage: diet.symbol) }
                            Chip(profile.strictness.title, systemImage: profile.strictness.symbol)
                        }
                        Text(T("plan.profile.local")).font(theme.font(.footnote)).foregroundStyle(.secondary)
                    }
                }
                RoadmapView(steps: [
                    RoadmapStep(id: "profile", title: T("plan.step.profile"), detail: profile.summary, state: .done),
                    RoadmapStep(id: "photo", title: T("plan.step.photo"), detail: T("plan.step.photo.d"), state: .current),
                    RoadmapStep(id: "clarify", title: T("plan.step.clarify"), detail: T("plan.step.clarify.d"), state: .upcoming),
                    RoadmapStep(id: "shelf", title: T("plan.step.shelf"), detail: T("plan.step.shelf.d"), state: .upcoming)
                ])
                if profile.diets.contains(.kosher) {
                    Label(T("plan.kosher"), systemImage: "info.circle")
                        .font(theme.font(.footnote)).foregroundStyle(.secondary)
                }
                Card {
                    VStack(alignment: .leading, spacing: 8) {
                        Label(T("privacy.title"), systemImage: "lock.shield").font(theme.font(.headline, weight: .semibold))
                        Text(T("privacy.photo")).font(theme.font(.subheadline))
                        Text(T("privacy.profile")).font(theme.font(.subheadline))
                    }
                }
                Card {
                    VStack(alignment: .leading, spacing: 6) {
                        Label(T("plan.price.title"), systemImage: "creditcard").font(theme.font(.headline, weight: .semibold))
                        Text(priceText).font(theme.font(.subheadline))
                    }
                }
                Button(T("plan.start"), action: onContinue)
                    .buttonStyle(.primary)
            }
            .padding(20)
        }
        .screenBackground()
        .task { if core.purchases.products.isEmpty, !core.purchases.isLoading { await core.purchases.loadProducts() } }
    }

    /// A2: Preis früh nennen. Ohne geladene Preise ein ehrlicher Satz ohne Zahl.
    private var priceText: String {
        if let yearly = core.purchases.yearly {
            if let monthly = core.purchases.monthly {
                return T("plan.price.both", AppRecipe.freeScans, yearly.displayPrice, monthly.displayPrice)
            }
            return T("plan.price.yearly", AppRecipe.freeScans, yearly.displayPrice)
        }
        return T("plan.price.none", AppRecipe.freeScans)
    }
}
