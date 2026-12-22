import SwiftUI
import PhotoCore

/// „Dein 12-Wochen-Plan“: Ziel, Termine als Zeitstrahl, Training, Schwerpunkt. Kein künstliches Warten.
struct PlanRevealView: View {
    @Environment(PlanStore.self) private var planStore
    @Environment(BadgeStore.self) private var badges
    @Environment(\.modelContext) private var context
    @Environment(CoreServices.self) private var core
    let onContinue: () -> Void

    var body: some View {
        Group {
            if let plan = planStore.plan {
                reveal(plan)
            } else {
                // Ohne Plan (z. B. alte Fassung) nicht hängen bleiben.
                Button(T("plan.cta"), action: onContinue).buttonStyle(.formMain).padding(24)
            }
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .background(Ink.ground.ignoresSafeArea())
        .onAppear { ScreenshotSupport.seedIfRequested(context: context, planStore: planStore, badges: badges) }
    }

    private func reveal(_ plan: BodyPlan) -> some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 20) {
                Text(T("plan.title")).font(.wide(.title)).foregroundStyle(Ink.text).accessibilityAddTraits(.isHeader)
                Text(T("plan.subtitle", plan.goal.title, plan.blockEnd.longDay)).font(.body).foregroundStyle(Ink.sub)
                FormSurface {
                    VStack(alignment: .leading, spacing: 18) {
                        Text(T("plan.dates")).font(.wide(.title3)).foregroundStyle(Ink.text)
                        PlanTimeline(dates: plan.checkInDates, done: plan.checkInDates.map { _ in false })
                        Text(rhythm(plan)).font(.subheadline).foregroundStyle(Ink.sub)
                    }
                }
                fact(T("plan.training"), T("plan.training.value", plan.trainingDays))
                Hairline()
                fact(T("plan.focus"), focus(plan))
                Hairline()
                fact(T("plan.each"), T("plan.each.value"))
                if plan.lowBMI || plan.wellbeingCaution {
                    CareNote(text: plan.lowBMI ? T("care.lowbmi") : T("care.onboarding"))
                } else if plan.goal == .defined {
                    Text(T("plan.defined.note")).font(.footnote).foregroundStyle(Ink.sub)
                }
                Text(T("plan.protein", Int(plan.proteinLow), Int(plan.proteinHigh))).font(.footnote).foregroundStyle(Ink.sub)
            }
            .fixedSize(horizontal: false, vertical: true)
            .frame(maxWidth: 640, alignment: .leading)
            .padding(.horizontal, 20)
            .padding(.top, 28)
            .padding(.bottom, 24)
            .frame(maxWidth: .infinity)
        }
        .safeAreaInset(edge: .bottom) { footer }
    }

    private func rhythm(_ plan: BodyPlan) -> String {
        switch plan.rhythmWeeks {
        case 1: return T("plan.rhythm.1")
        case 4: return T("plan.rhythm.4")
        default: return T("plan.rhythm.2")
        }
    }

    private func focus(_ plan: BodyPlan) -> String {
        let names = plan.focusWish.map { BodyRegion.title(for: $0) }
        return names.isEmpty ? T("plan.focus.open") : names.joined(separator: ", ")
    }

    private func fact(_ title: String, _ value: String) -> some View {
        VStack(alignment: .leading, spacing: 2) {
            Text(title).font(.subheadline).foregroundStyle(Ink.sub)
            Text(value).font(.body.weight(.medium)).foregroundStyle(Ink.text)
        }
        .accessibilityElement(children: .combine)
    }

    private var footer: some View {
        VStack(spacing: 8) {
            Hairline()
            VStack(spacing: 8) {
                Button(T("plan.cta"), action: onContinue).buttonStyle(.formMain)
                // Preis vor dem ersten Foto nennen (Soll V1, Messlatte A2).
                if !core.purchases.hasAccess {
                    Text(priceLine)
                        .font(.caption)
                        .foregroundStyle(Ink.sub)
                        .multilineTextAlignment(.center)
                        .fixedSize(horizontal: false, vertical: true)
                }
            }
            .padding(.horizontal, 20)
            .padding(.bottom, 8)
        }
        .background(Ink.ground)
        .dynamicTypeSize(...DynamicTypeSize.accessibility1)
    }

    /// Einen Betrag nennt die App nur, wenn er vom App Store kommt.
    private var priceLine: String {
        if let yearly = core.purchases.yearly {
            return T("plan.price", core.gate.freeScans, yearly.displayPrice)
        }
        return T("plan.price.unknown", core.gate.freeScans)
    }
}
