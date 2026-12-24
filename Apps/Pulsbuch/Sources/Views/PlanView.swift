import SwiftUI
import PhotoCore

/// Seite nach dem Fragebogen: So läuft der Tag, als vier Zeilen mit der Uhrzeit links. Die Erinnerungen werden beim Tipp auf den
/// Knopf eingeplant (erst dann fragt iOS nach der Erlaubnis).
struct PlanView: View {
    let onContinue: () -> Void
    @Environment(People.self) private var people
    @Environment(\.dynamicTypeSize) private var dynamicTypeSize
    private let plan = ReminderPlan.load()

    var body: some View {
        VStack(spacing: 0) {
            ScrollView {
                VStack(alignment: .leading, spacing: 24) {
                    PraxisTitle(text: T("plan.title"), sub: plan.isOn ? nil : T("plan.none"))
                    VStack(spacing: 0) {
                        Rectangle().fill(Praxis.line).frame(height: 1)
                        row(plan.timeText(.morning) ?? Daypart.morning.title, T("plan.morning"))
                        row(plan.timeText(.evening) ?? Daypart.evening.title, T("plan.evening"))
                        row(T("plan.week.when"), T("plan.week"))
                        row(T("plan.visit.when"), T("plan.visit"))
                    }
                    if let target = people.active.target {
                        Text(T("today.goal", target.text)).font(Praxis.text(16)).foregroundStyle(Praxis.ink)
                            .fixedSize(horizontal: false, vertical: true)
                    }
                    NotADoctorLine()
                }
                .padding(.horizontal, 24)
                .padding(.top, 72)
                .padding(.bottom, 16)
                .readableWidth()
            }
            Button(T("plan.go")) {
                ReminderScheduler.apply(ask: true)
                onContinue()
            }
            .buttonStyle(ActionButtonStyle())
            .accessibilityIdentifier("plan.go")
            .padding(.horizontal, 24)
            .padding(.bottom, 16)
            .readableWidth()
        }
        .background(Praxis.paper)
        // Beim Rollen läuft kein Text unter die Uhr.
        .overlay(alignment: .top) { Color.clear.frame(height: 1).background(Praxis.paper, ignoresSafeAreaEdges: .top) }
    }

    @ViewBuilder
    private func row(_ when: String, _ text: String) -> some View {
        Group {
            if dynamicTypeSize.isAccessibilitySize {
                VStack(alignment: .leading, spacing: 4) { time(when); what(text) }
            } else {
                HStack(alignment: .firstTextBaseline, spacing: 16) {
                    time(when).frame(width: 96, alignment: .leading)
                    what(text)
                }
            }
        }
        .padding(.vertical, 16)
        .frame(maxWidth: .infinity, minHeight: 56, alignment: .leading)
        .overlay(alignment: .bottom) { Rectangle().fill(Praxis.line).frame(height: 1) }
        .accessibilityElement(children: .combine)
    }

    private func time(_ text: String) -> some View {
        Text(text).font(Praxis.number(17)).foregroundStyle(Praxis.ink).fixedSize(horizontal: false, vertical: true)
    }

    private func what(_ text: String) -> some View {
        Text(text).font(Praxis.text(17)).foregroundStyle(Praxis.ink).fixedSize(horizontal: false, vertical: true)
    }
}
