import SwiftUI
import PhotoCore

/// Seite nach dem Fragebogen: So läuft der Tag, als vier Zeilen. Links die Striche, die dabei entstehen: zwei morgens, zwei abends,
/// sieben Tage, ein Bericht. Die Erinnerungen werden beim Tipp auf den
/// Knopf eingeplant (erst dann fragt iOS nach der Erlaubnis).
struct PlanView: View {
    let onContinue: () -> Void
    @Environment(People.self) private var people
    private let plan = ReminderPlan.load()

    var body: some View {
        VStack(spacing: 0) {
            FittingPage(sizes: [72, 40, 16]) { top in
                VStack(alignment: .leading, spacing: 24) {
                    PraxisTitle(text: T("plan.title"), sub: plan.isOn ? nil : T("plan.none"))
                    VStack(spacing: 0) {
                        Rectangle().fill(Praxis.line).frame(height: 1)
                        row(StrokeGlyph(kind: .pair, color: Praxis.data), plan.timeText(.morning) ?? Daypart.morning.title, T("plan.morning"))
                        row(StrokeGlyph(kind: .pair, color: Praxis.dusk), plan.timeText(.evening) ?? Daypart.evening.title, T("plan.evening"))
                        row(StrokeGlyph(kind: .week, color: Praxis.data), T("plan.week.when"), T("plan.week"))
                        row(StrokeGlyph(kind: .report, color: Praxis.data), T("plan.visit.when"), T("plan.visit"))
                    }
                    if let target = people.active.target {
                        Text(T("today.goal", target.text)).font(Praxis.text(17)).foregroundStyle(Praxis.ink)
                            .fixedSize(horizontal: false, vertical: true)
                        if target.isAboveHomeLimit { PracticeGoalNote(target: target) }
                    }
                    NotADoctorLine()
                }
                .padding(.horizontal, 24)
                .padding(.top, top)
                .padding(.bottom, 20)
                .readableWidth()
            } foot: {
                Button(T("plan.go")) {
                    ReminderScheduler.apply(ask: true)
                    onContinue()
                }
                .buttonStyle(ActionButtonStyle())
                .accessibilityIdentifier("plan.go")
                .padding(.horizontal, 24)
                .padding(.top, 8)
                .padding(.bottom, 16)
                .readableWidth()
            }
        }
        .background(Praxis.paper)
        // Beim Rollen läuft kein Text unter die Uhr.
        .overlay(alignment: .top) { Color.clear.frame(height: 1).background(Praxis.paper, ignoresSafeAreaEdges: .top) }
    }

    private func row(_ glyph: StrokeGlyph, _ when: String, _ text: String) -> some View {
        HStack(alignment: .top, spacing: 16) {
            glyph.frame(width: 42, alignment: .leading)
            VStack(alignment: .leading, spacing: 2) {
                Text(when).font(Praxis.text(22, relativeTo: .title3, max: 40)).foregroundStyle(Praxis.ink)
                Text(text).font(Praxis.text(17)).foregroundStyle(Praxis.mute)
            }
            .fixedSize(horizontal: false, vertical: true)
        }
        .padding(.vertical, 16)
        .frame(maxWidth: .infinity, alignment: .leading)
        .overlay(alignment: .bottom) { Rectangle().fill(Praxis.line).frame(height: 1) }
        .accessibilityElement(children: .combine)
    }
}
