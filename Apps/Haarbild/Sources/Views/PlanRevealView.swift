import SwiftUI
import SwiftData
import PhotoCore

/// Nach dem Fragebogen: das Halbjahr in einem Satz, je Termin ein leerer Platz, ein Knopf. Passt auf eine Seite.
struct PlanRevealView: View {
    @Environment(PlanStore.self) private var planStore
    @Environment(BadgeStore.self) private var badges
    @Environment(\.modelContext) private var context
    let onContinue: () -> Void

    @Environment(\.dynamicTypeSize) private var typeSize

    private var isLarge: Bool { typeSize.isAccessibilitySize }

    var body: some View {
        VStack(spacing: 0) {
            ScrollView {
                VStack(spacing: 0) {
                    if let plan = planStore.plan { reveal(plan) }
                    if isLarge { button }
                }
            }
            .scrollBounceBehavior(.basedOnSize)
            if !isLarge { button }
        }
        .inkPage()
        .onAppear { ScreenshotSupport.seedIfRequested(context: context, planStore: planStore, badges: badges) }
    }

    private var button: some View {
        Button(T("reveal.cta"), action: onContinue)
            .buttonStyle(InkButton())
            .padding(.horizontal, Ink.margin)
            .padding(.vertical, 12)
            .accessibilityIdentifier("plan.start")
    }

    private func reveal(_ plan: HairPlan) -> some View {
        let dates = plan.currentDates()
        return VStack(alignment: .leading, spacing: 0) {
            Text(T("reveal.title", dates.count)).headline().padding(.horizontal, Ink.margin)
            StripBand(images: Array(repeating: nil, count: dates.count), zone: plan.focusZone, height: 212).padding(.top, 26)
            StripDates(dates: dates).padding(.top, 7)
            VStack(alignment: .leading, spacing: 0) {
                Text(T("reveal.sub", plan.rhythmWeeks)).font(.body).foregroundStyle(Ink.text)
                if let text = plan.onsetNote() { DoctorNote(text: text).padding(.top, 24) }
                Text(HairWords.startOffer(free: AppRecipe.freeChecks)).font(.subheadline).foregroundStyle(Ink.muted)
                    .padding(.top, 14)
            }
            .fixedSize(horizontal: false, vertical: true)
            .padding(.horizontal, Ink.margin)
            .padding(.top, 24)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(.top, 36)
        .padding(.bottom, 20)
    }
}
