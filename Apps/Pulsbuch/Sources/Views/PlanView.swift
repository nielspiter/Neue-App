import SwiftUI
import PhotoCore

/// Seite nach dem Fragebogen: so läuft es (Fahrplan als Punkte-Leiste), Erinnerungen werden hier eingeplant.
struct PlanView: View {
    let onContinue: () -> Void
    private let plan = ReminderPlan.load()
    private let target = TargetRange.load()

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: PremiumMetrics.section) {
                Text(T("plan.title")).textRole(.title)
                RoadmapView(steps: [
                    RoadmapStep(id: "measure", title: T("plan.s1"), detail: reminderText, state: .current, systemImage: "bell"),
                    RoadmapStep(id: "enter", title: T("plan.s2"), detail: T("plan.s2.d"), state: .upcoming, systemImage: "plus"),
                    RoadmapStep(id: "week", title: T("plan.s3"), detail: target.map { T("plan.s3.d", $0.text) } ?? T("plan.s3.none"),
                                state: .upcoming, systemImage: "calendar"),
                    RoadmapStep(id: "doctor", title: T("plan.s4"), detail: T("plan.s4.d"), state: .upcoming, systemImage: "doc.text")
                ])
                NotADoctorLine()
                Button(T("plan.go")) {
                    Task { await plan.schedule() }
                    onContinue()
                }
                .buttonStyle(ApricotButtonStyle())
            }
            .padding(PremiumMetrics.outer)
        }
        .screenBackground()
    }

    private var reminderText: String {
        func time(_ h: Int, _ m: Int) -> String { String(format: "%02d:%02d", h, m) }
        switch (plan.morningOn, plan.eveningOn) {
        case (true, true): return T("plan.s1.both", time(plan.morningHour, plan.morningMinute), time(plan.eveningHour, plan.eveningMinute))
        case (true, false): return T("plan.s1.one", time(plan.morningHour, plan.morningMinute))
        case (false, true): return T("plan.s1.one", time(plan.eveningHour, plan.eveningMinute))
        default: return T("plan.s1.none")
        }
    }
}
