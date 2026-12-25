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
                    }
                }
                RoadmapView(steps: [
                    RoadmapStep(id: "profile", title: T("plan.step.profile"), detail: profile.summary, state: .done),
                    RoadmapStep(id: "photo", title: T("plan.step.photo"), detail: T("plan.step.photo.d"), state: .current),
                    RoadmapStep(id: "clarify", title: T("plan.step.clarify"), detail: T("plan.step.clarify.d"), state: .upcoming)
                ])
                if profile.diets.contains(.kosher) {
                    Label(T("plan.kosher"), systemImage: "info.circle")
                        .font(theme.font(.footnote)).foregroundStyle(.secondary)
                }
                // Kurz: Daten und Kosten je eine Zeile, Einzelheiten unter „Genauer“.
                VStack(alignment: .leading, spacing: 12) {
                    ShortFact(systemImage: "lock.shield", line: T("plan.data.line")) {
                        Text(T("privacy.photo"))
                        Text(T("privacy.profile"))
                    }
                    Divider()
                    ShortFact(systemImage: "creditcard", line: T("plan.price.line", AppRecipe.freeScans)) {
                        Text(priceText)
                    }
                }
                .padding(16)
                .cardSurface()
            }
            .padding(20)
        }
        .safeAreaInset(edge: .bottom) {
            Button(T("plan.start"), action: onContinue)
                .buttonStyle(.primary)
                .padding(.horizontal, 20)
                .padding(.vertical, 10)
                .background(.bar)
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

/// Eine Zeile mit „Genauer“ zum Aufklappen.
private struct ShortFact<Detail: View>: View {
    @Environment(\.theme) private var theme
    let systemImage: String
    let line: String
    @ViewBuilder let detail: () -> Detail
    @State private var open = false

    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            HStack(alignment: .firstTextBaseline, spacing: 10) {
                Image(systemName: systemImage).foregroundStyle(theme.accent)
                Text(line).font(theme.font(.subheadline)).frame(maxWidth: .infinity, alignment: .leading)
                Button(open ? T("plan.less") : T("plan.more")) { withAnimation { open.toggle() } }
                    .font(theme.font(.subheadline, weight: .semibold))
            }
            if open {
                VStack(alignment: .leading, spacing: 6) { detail() }
                    .font(theme.font(.footnote))
                    .foregroundStyle(.secondary)
                    .padding(.leading, 30)
            }
        }
    }
}
