import SwiftUI
import SwiftData
import PhotoCore

/// Seite nach dem Fragebogen: schlägt einen Einsteiger-Plan passend zu Ort, Erfahrung und Tagen vor
/// und legt ihn auf Wunsch als Routinen an. Kein Versprechen über Ergebnisse (Vermeiden X4).
struct DiaryPlanView: View {
    @Environment(\.theme) private var theme
    @Environment(PlanStore.self) private var planStore
    @Environment(BadgeStore.self) private var badges
    @Environment(\.modelContext) private var context
    @Query private var routines: [Routine]
    let onContinue: () -> Void

    @State private var saveRoutines = true

    /// Vorschlag: zu Hause ohne Geräte → „home“; Einsteiger im Studio → Geräte-Zirkel; sonst Ganzkörper A/B im Wechsel.
    static func suggestion(for plan: TechniquePlan?) -> [StarterPlan] {
        let byID = Dictionary(uniqueKeysWithValues: StarterPlan.all.map { ($0.id, $0) })
        guard let plan else { return [byID["full_a"], byID["full_b"]].compactMap { $0 } }
        if plan.equipment == "home" { return [byID["home"]].compactMap { $0 } }
        if plan.experience == "beginner" { return [byID["machines"], byID["full_a"]].compactMap { $0 } }
        return [byID["full_a"], byID["full_b"]].compactMap { $0 }
    }

    var body: some View {
        let plan = planStore.plan
        let plans = Self.suggestion(for: plan)
        ScrollView {
            VStack(alignment: .leading, spacing: 18) {
                VStack(alignment: .leading, spacing: 8) {
                    Text(T("dplan.title")).font(theme.heading(.largeTitle))
                    Text(T("dplan.sub", plan?.sessionsPerWeek ?? 3)).font(theme.font(.title3)).foregroundStyle(.secondary)
                }
                .padding(.top, 28)

                ForEach(plans) { starter in
                    Card {
                        VStack(alignment: .leading, spacing: 8) {
                            Text(starter.title).font(theme.heading(.headline))
                            Text(starter.detail).font(theme.font(.subheadline)).foregroundStyle(.secondary)
                            FlowLayout(spacing: 8) {
                                ForEach(starter.items) { Chip(LiftLibrary.lift($0.liftID).name) }
                            }
                        }
                    }
                }
                if plans.count > 1 {
                    Text(T("dplan.alternate")).font(theme.font(.footnote)).foregroundStyle(.secondary)
                }
                Toggle(T("dplan.save"), isOn: $saveRoutines).tint(theme.accent)

                SectionHeader(T("dplan.how"))
                VStack(alignment: .leading, spacing: 10) {
                    Label(T("dplan.how.1"), systemImage: "1.circle.fill")
                    Label(T("dplan.how.2"), systemImage: "2.circle.fill")
                    Label(T("dplan.how.3"), systemImage: "3.circle.fill")
                }
                .font(theme.font(.subheadline))

                if plan?.painCaution == true {
                    PainCard(text: T("pain.onboarding"))
                }
                MedicalDisclaimer(text: T("disclaimer"))
            }
            .padding(.horizontal, 22)
            .padding(.bottom, 24)
        }
        .screenBackground()
        .safeAreaInset(edge: .bottom) {
            Button(T("plan.cta")) {
                if saveRoutines, routines.isEmpty {
                    for starter in plans.prefix(FreeLimits.routines) {
                        context.insert(Routine(name: starter.title, items: starter.items))
                    }
                    try? context.save()
                }
                onContinue()
            }
            .buttonStyle(.primary)
            .padding(.horizontal, 22)
            .padding(.vertical, 10)
            .background(.bar)
        }
        .task {
            ScreenshotSupport.seedIfRequested(context: context, planStore: planStore, badges: badges, freshPlan: true)
        }
    }
}
