import SwiftUI
import SwiftData
import PhotoCore

/// Seite nach dem Fragebogen: schlägt einen Einsteiger-Plan passend zu Ort, Erfahrung und Tagen vor
/// und legt ihn auf Wunsch als Routinen an. Kein Versprechen über Ergebnisse (Vermeiden X4).
struct DiaryPlanView: View {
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
                // Vor dem ersten Training ist die Stange leer.
                LoadBar(plates: [], bend: 0, style: .large, colors: .app)
                    .frame(height: 110)
                    .padding(.top, 20)
                VStack(alignment: .leading, spacing: 8) {
                    Text(T("dplan.title")).font(Brand.headingBig(34)).foregroundStyle(Brand.ink)
                    Text(T("dplan.sub", plan?.sessionsPerWeek ?? 3)).font(Brand.font(.title3)).foregroundStyle(.secondary)
                }

                ForEach(plans) { starter in
                    VStack(alignment: .leading, spacing: 6) {
                        Text(starter.title).font(Brand.heading(.title3)).foregroundStyle(Brand.ink)
                        Text(starter.items.map { LiftLibrary.lift($0.liftID).name }.joined(separator: " · "))
                            .font(Brand.font(.body))
                            .foregroundStyle(.secondary)
                            .fixedSize(horizontal: false, vertical: true)
                    }
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .padding(.vertical, 6)
                    Divider().overlay(Brand.line)
                }
                if plans.count > 1 {
                    Text(T("dplan.alternate")).font(Brand.font(.footnote)).foregroundStyle(.secondary)
                }
                Toggle(T("dplan.save"), isOn: $saveRoutines).tint(Brand.accent)

                if plan?.painCaution == true {
                    PainCard(text: T("pain.onboarding"))
                }
                MedicalDisclaimer(text: T("disclaimer"))
            }
            .padding(.horizontal, 22)
            .padding(.bottom, 24)
        }
        .screenBackground()
        .statusBarGuard()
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
            .buttonStyle(AccentButtonStyle(fullWidth: true))
            .dynamicTypeSize(...DynamicTypeSize.xxxLarge)
            .thumbPanel()
        }
        .task {
            ScreenshotSupport.seedIfRequested(context: context, planStore: planStore, badges: badges, freshPlan: true)
        }
    }
}
