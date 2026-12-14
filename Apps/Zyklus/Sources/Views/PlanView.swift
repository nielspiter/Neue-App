import SwiftUI
import PhotoCore

/// Seite nach dem Fragebogen (Variante Fahrplan `cards`): so geht es los, ohne Kaufaufforderung vor dem ersten Eintrag.
struct PlanView: View {
    let onContinue: () -> Void

    var body: some View {
        let s = CycleSettings.load()
        ScrollView {
            VStack(alignment: .leading, spacing: PremiumMetrics.section) {
                Text(T("plan.title")).font(Typo.title).foregroundStyle(Palette.ink).minimumScaleFactor(0.5)
                Text(T("plan.sub", s.usualCycle, s.usualPeriod)).font(Typo.lead).foregroundStyle(Palette.ink)
                RoadmapView(steps: [
                    RoadmapStep(id: "first", title: T("plan.s1"), detail: T("plan.s1.d"), state: .current, systemImage: "drop"),
                    RoadmapStep(id: "log", title: T("plan.s2"), detail: T("plan.s2.d"), state: .upcoming, systemImage: "plus"),
                    RoadmapStep(id: "forecast", title: T("plan.s3"), detail: T("plan.s3.d"), state: .upcoming, systemImage: "calendar"),
                    RoadmapStep(id: "report", title: T("plan.s4"), detail: T("plan.s4.d"), state: .upcoming, systemImage: "doc.text")
                ])
                EstimateNote()
                Button(action: onContinue) { Text(T("plan.go")) }.buttonStyle(BarButtonStyle(filled: true))
            }
            .padding(PremiumMetrics.outer)
        }
        .paperBackground()
    }
}
