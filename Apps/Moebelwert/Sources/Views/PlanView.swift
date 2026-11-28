import SwiftUI
import StoreKit
import PhotoCore

/// Seite nach dem Fragebogen: so läuft ein Gutachten ab, was gratis ist, was ein Abo kostet, was mit den Fotos passiert.
struct PlanView: View {
    @Environment(\.theme) private var theme
    @Environment(CoreServices.self) private var core
    let answers: OnboardingAnswers
    let onContinue: () -> Void

    private var goal: Goal { Goal(rawValue: answers["goal"] ?? "") ?? .decide }

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 20) {
                VStack(alignment: .leading, spacing: 8) {
                    Text(T("plan.page.kicker"))
                        .font(theme.font(.subheadline, weight: .semibold))
                        .foregroundStyle(theme.accent)
                    Text(T("plan.page.title.\(goal.rawValue)"))
                        .font(theme.heading(.largeTitle))
                        .fixedSize(horizontal: false, vertical: true)
                    Text(T("plan.page.sub"))
                        .font(theme.font(.body))
                        .foregroundStyle(.secondary)
                        .fixedSize(horizontal: false, vertical: true)
                }
                .padding(.top, 24)

                RoadmapView(steps: [
                    RoadmapStep(id: "whole", title: T("plan.step.whole"), detail: T("plan.step.whole.d"), state: .current),
                    RoadmapStep(id: "label", title: T("plan.step.label"), detail: T("plan.step.label.d"), state: .upcoming),
                    RoadmapStep(id: "joints", title: T("plan.step.joints"), detail: T("plan.step.joints.d"), state: .upcoming),
                    RoadmapStep(id: "decide", title: T("plan.step.decide"), detail: T("plan.step.decide.d"), state: .upcoming)
                ])

                Card {
                    VStack(alignment: .leading, spacing: 10) {
                        Label(T("plan.price.title"), systemImage: "eurosign.circle")
                            .font(theme.font(.headline, weight: .bold))
                        Text(priceLine)
                            .font(theme.font(.subheadline))
                            .foregroundStyle(.secondary)
                            .fixedSize(horizontal: false, vertical: true)
                    }
                }

                Card {
                    VStack(alignment: .leading, spacing: 10) {
                        Label(T("plan.privacy.title"), systemImage: "lock.shield")
                            .font(theme.font(.headline, weight: .bold))
                        Text(T("privacy.sentence"))
                            .font(theme.font(.subheadline))
                            .foregroundStyle(.secondary)
                            .fixedSize(horizontal: false, vertical: true)
                    }
                }

                Button(T("plan.continue"), action: onContinue)
                    .buttonStyle(.primary)
                    .padding(.top, 4)
            }
            .padding(.horizontal, 24)
            .padding(.bottom, 32)
        }
        .screenBackground()
        .task { await core.purchases.loadProducts() }
    }

    private var priceLine: String {
        let free = T("plan.price.free", core.config.freeScans)
        if let monthly = core.purchases.monthly, let yearly = core.purchases.yearly {
            return free + " " + T("plan.price.known", monthly.displayPrice, yearly.displayPrice)
        }
        return free + " " + T("plan.price.unknown")
    }
}
