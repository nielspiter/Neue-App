import SwiftUI
import PhotoCore

/// „Dein Schlafplan“ nach dem Fragebogen: Weckzeit, Zubettgehzeit, sanftes Fenster, Erinnerung.
struct PlanView: View {
    let answers: OnboardingAnswers
    let onContinue: () -> Void

    private var wake: Int { answers.int("wake") ?? 420 }
    private var need: Int { answers.int("need") ?? 450 }
    private var window: Int { answers.int("window") ?? 20 }
    private var bedtime: Int { SleepPlan.bedtime(wakeMinutes: wake, needMinutes: need) }

    var body: some View {
        VStack(alignment: .leading, spacing: 20) {
            SerifTitle(T("plan.title"))
            Text(T("plan.sub")).foregroundStyle(Palette.muted)
            VStack(spacing: 0) {
                row("alarm", T("plan.wake"), SleepMath.clockText(minutesOfDay: wake))
                Divider().overlay(Palette.line)
                row("bed.double", T("plan.bed"), SleepMath.clockText(minutesOfDay: bedtime))
                Divider().overlay(Palette.line)
                row("sunrise", T("plan.window"), window == 0 ? T("window.off") : T("window.minutes", window))
                Divider().overlay(Palette.line)
                row("bell", T("plan.reminder"), SleepMath.clockText(minutesOfDay: SleepPlan.reminder(bedtimeMinutes: bedtime)))
            }
            .nachtCard(padding: 4)
            Label(T("plan.private"), systemImage: "lock")
                .font(.footnote)
                .foregroundStyle(Palette.muted)
            Spacer()
            Button(T("plan.start"), action: onContinue)
                .buttonStyle(.primary)
        }
        .padding(20)
        .nachtBackground()
    }

    private func row(_ symbol: String, _ title: String, _ value: String) -> some View {
        HStack(spacing: 12) {
            Image(systemName: symbol).foregroundStyle(Palette.accentInk).frame(width: 28)
            Text(title).foregroundStyle(Palette.ink)
            Spacer()
            Text(value).font(.body.weight(.semibold)).monospacedDigit().foregroundStyle(Palette.ink)
        }
        .padding(.horizontal, 12)
        .frame(minHeight: 52)
    }
}
