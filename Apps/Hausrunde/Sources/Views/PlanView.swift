import SwiftUI
import PhotoCore

/// Seite nach dem Fragebogen: so entstehen Hausrunden. Fragt hier nach dem Standort (nur während der Aufzeichnung).
struct PlanView: View {
    let onContinue: () -> Void
    @Environment(Recorder.self) private var recorder

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 20) {
                Text(T("plan.title")).font(S.head(30)).foregroundStyle(S.ink)
                RoadmapView(steps: [
                    RoadmapStep(id: "gps", title: T("plan.s1"), detail: T("plan.s1.d"), state: .current, systemImage: "location"),
                    RoadmapStep(id: "run", title: T("plan.s2"), detail: T("plan.s2.d"), state: .upcoming, systemImage: "figure.run"),
                    RoadmapStep(id: "again", title: T("plan.s3"), detail: T("plan.s3.d"), state: .upcoming,
                                systemImage: "point.topleft.down.to.point.bottomright.curvepath"),
                    RoadmapStep(id: "best", title: T("plan.s4"), detail: T("plan.s4.d"), state: .upcoming, systemImage: "stopwatch")
                ])
                Text(T("plan.private")).font(S.text(14)).foregroundStyle(S.sub)
                Button {
                    recorder.requestPermission()
                    onContinue()
                } label: { Text(T("plan.go")) }
                .buttonStyle(StartButtonStyle())
            }
            .padding(16)
        }
        .hrScreen()
    }
}
