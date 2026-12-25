import SwiftUI
import SwiftData
import PhotoCore

/// Nach dem Fragebogen: das Halbjahr in einem Satz, die Termine als Punkte, ein Knopf. Passt auf eine Seite.
struct PlanRevealView: View {
    @Environment(PlanStore.self) private var planStore
    @Environment(BadgeStore.self) private var badges
    @Environment(\.modelContext) private var context
    let onContinue: () -> Void

    var body: some View {
        VStack(spacing: 0) {
            ScrollView {
                if let plan = planStore.plan { reveal(plan) }
            }
            .scrollBounceBehavior(.basedOnSize)
            Button(T("reveal.cta"), action: onContinue)
                .buttonStyle(InkButton())
                .padding(.horizontal, 24)
                .padding(.vertical, 12)
                .accessibilityIdentifier("plan.start")
        }
        .inkPage()
        .onAppear { ScreenshotSupport.seedIfRequested(context: context, planStore: planStore, badges: badges) }
    }

    private func reveal(_ plan: HairPlan) -> some View {
        let dates = plan.currentDates()
        return VStack(alignment: .leading, spacing: 0) {
            Text(T("reveal.title", dates.count)).headline()
            Haarfeld(levels: AppRecipe.heroLevels, height: 180).padding(.top, 32)
                .accessibilityHidden(true)
            PlanDots(dates: dates, current: 0).padding(.top, 40)
            Text(T("reveal.sub", plan.rhythmWeeks)).font(.body).foregroundStyle(Ink.text)
                .fixedSize(horizontal: false, vertical: true)
                .padding(.top, 28)
            if plan.suggestsDoctor { DoctorNote(text: T("doctor.sudden")).padding(.top, 24) }
            Text(T("reveal.price", AppRecipe.freeChecks)).font(.subheadline).foregroundStyle(Ink.muted)
                .fixedSize(horizontal: false, vertical: true)
                .padding(.top, 14)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(.horizontal, 24)
        .padding(.top, 36)
        .padding(.bottom, 20)
    }
}
