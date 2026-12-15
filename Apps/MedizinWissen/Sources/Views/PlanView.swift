import SwiftUI
import PhotoCore

/// „Dein Lernplan“ nach dem Fragebogen: Prüfungstag, Minuten am Tag, so funktioniert das Wiederholen.
struct PlanView: View {
    let onContinue: () -> Void

    private var exam: Date? { StudyPlan.exam() }
    private var minutes: Int { StudyPlan.dailyMinutes() }

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 20) {
                Text(T("plan.title"))
                    .font(.largeTitle.weight(.semibold))
                    .foregroundStyle(Palette.ink)
                Text(T("plan.sub")).foregroundStyle(Palette.muted)
                VStack(spacing: 0) {
                    row(T("plan.exam"), exam.map { $0.local(date: .long, time: .omitted) } ?? T("plan.exam.none"))
                    Rectangle().fill(Palette.line).frame(height: 1)
                    row(T("plan.minutes"), T("minutes.value", minutes))
                    Rectangle().fill(Palette.line).frame(height: 1)
                    row(T("plan.boxes"), Repetition.intervals.dropFirst().map { String($0) }.joined(separator: " · "))
                }
                .background(Palette.card)
                .clipShape(RoundedRectangle(cornerRadius: Palette.radius, style: .continuous)).overlay(RoundedRectangle(cornerRadius: Palette.radius, style: .continuous).stroke(Palette.line, lineWidth: 1))
                HStack(alignment: .top, spacing: 10) {
                    Kaestchen(state: .crossed, size: 20)
                    Text(T("plan.how")).font(.subheadline).foregroundStyle(Palette.ink)
                }
                Label(T("plan.private"), systemImage: "lock")
                    .font(.footnote)
                    .foregroundStyle(Palette.muted)
                Button(T("plan.start"), action: onContinue)
                    .buttonStyle(.primary)
            }
            .padding(20)
        }
        .bogenHintergrund()
    }

    private func row(_ title: String, _ value: String) -> some View {
        ViewThatFits(in: .horizontal) {
            HStack {
                Text(title).foregroundStyle(Palette.ink)
                Spacer()
                Text(value).font(.body.monospacedDigit().weight(.semibold)).foregroundStyle(Palette.blue)
            }
            VStack(alignment: .leading, spacing: 4) {
                Text(title).foregroundStyle(Palette.ink)
                Text(value).font(.body.monospacedDigit().weight(.semibold)).foregroundStyle(Palette.blue)
            }
        }
        .padding(14)
    }
}
