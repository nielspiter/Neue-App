import SwiftUI
import PhotoCore

/// Zusammenfassung nach dem Einstieg. Die Erinnerung ist ein echter Schalter: an ist sie nur, wenn iOS sie angenommen hat.
struct PlanView: View {
    let onContinue: () -> Void

    @AppStorage(AlarmSettings.hourKey) private var hour = 7
    @AppStorage(AlarmSettings.minuteKey) private var minute = 0
    @AppStorage(AlarmSettings.windowKey) private var window = 20
    @AppStorage(SleepPlan.needKey) private var need = 450

    private var bedtime: Int { SleepPlan.bedtime(wakeMinutes: hour * 60 + minute, needMinutes: need) }

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 0) {
                PageTitle(T("plan.title")).padding(.top, 24)
                Text(T("plan.sub")).font(Typo.text(16)).foregroundStyle(Palette.muted)
                    .fixedSize(horizontal: false, vertical: true)
                    .padding(.top, 6)
                HStack(alignment: .top) {
                    big(T("plan.bed"), bedtime)
                    Spacer(minLength: 12)
                    big(T("plan.wake"), hour * 60 + minute)
                }
                .padding(.top, 36)
                StepRamp(levels: StepRamp.levels(window: window), barWidth: 6, hollow: true)
                    .frame(height: 120)
                    .padding(.top, 24)
                Text(window > 0 ? T("home.ramp.caption", window) : T("window.off"))
                    .font(Typo.text(15)).foregroundStyle(Palette.muted)
                    .padding(.top, 10)
                Text(T("home.rule")).font(Typo.text(15)).foregroundStyle(Palette.muted)
                    .fixedSize(horizontal: false, vertical: true)
                    .padding(.top, 4)
                Rectangle().fill(Palette.line).frame(height: 1).padding(.top, 28)
                ReminderToggle()
                Rectangle().fill(Palette.line).frame(height: 1)
                Text(T("plan.private")).font(Typo.text(15)).foregroundStyle(Palette.muted)
                    .fixedSize(horizontal: false, vertical: true)
                    .padding(.top, 16)
            }
            .padding(.horizontal, Metrics.side)
            .padding(.bottom, 16)
        }
        .scrollBounceBehavior(.basedOnSize)
        .bottomAction { Button(T("plan.start"), action: onContinue).buttonStyle(MainButtonStyle()) }
        .coversStatusBar()
        .nachtBackground()
    }

    private func big(_ title: String, _ minutes: Int) -> some View {
        VStack(alignment: .leading, spacing: 0) {
            Text(title).font(Typo.text(15)).foregroundStyle(Palette.muted)
            Text(SleepMath.clockLabel(minutesOfDay: minutes))
                .font(Typo.book(48)).monospacedDigit().foregroundStyle(Palette.ink)
                .lineLimit(1).minimumScaleFactor(0.5)
        }
    }
}

/// Schalter „Erinnerung an die Schlafenszeit“ mit Uhrzeit. Bei verweigerter Erlaubnis bleibt er aus und sagt, wo man sie ändert.
struct ReminderToggle: View {
    @AppStorage(AlarmSettings.reminderKey) private var on = false
    @AppStorage(AlarmSettings.reminderHourKey) private var hour = 23
    @AppStorage(AlarmSettings.reminderMinuteKey) private var minute = 0
    @AppStorage(AlarmSettings.reminderBasisKey) private var basis = -1
    @AppStorage(AlarmSettings.hourKey) private var alarmHour = 7
    @AppStorage(AlarmSettings.minuteKey) private var alarmMinute = 0
    @AppStorage(SleepPlan.needKey) private var need = 450
    @Environment(\.openURL) private var openURL
    @Environment(\.scenePhase) private var scenePhase
    @State private var denied = false

    /// Zeit, die beim Einschalten gilt: Solange die Erinnerung aus ist, folgt sie Weckzeit und Schlafbedarf.
    private var startTime: Int {
        let stored = hour * 60 + minute
        return SleepPlan.reminderOffer(alarm: alarmHour * 60 + alarmMinute, need: need, reminder: stored, basis: basis) ?? stored
    }

    private var time: Binding<Date> {
        Binding(
            get: { Calendar.current.date(bySettingHour: hour, minute: minute, second: 0, of: .now) ?? .now },
            set: { date in
                let parts = Calendar.current.dateComponents([.hour, .minute], from: date)
                enable(at: (parts.hour ?? 23) * 60 + (parts.minute ?? 0))
            }
        )
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            Toggle(isOn: Binding(get: { on }, set: { $0 ? enable(at: startTime) : disable() })) {
                VStack(alignment: .leading, spacing: 2) {
                    Text(T("profile.reminder")).font(Typo.text(17)).foregroundStyle(Palette.ink)
                    if !on {
                        Text(T("reminder.at", SleepMath.clockLabel(minutesOfDay: startTime)))
                            .font(Typo.text(14)).foregroundStyle(Palette.muted)
                    }
                }
                .fixedSize(horizontal: false, vertical: true)
            }
            .tint(Palette.accent)
            .frame(minHeight: 60)
            if on {
                DatePicker(T("profile.reminder.time"), selection: time, displayedComponents: .hourAndMinute)
                    .font(Typo.text(17))
                    .tint(Palette.link)
                    .frame(minHeight: 52)
                ReminderOffer().padding(.bottom, 12)
            }
            if denied {
                Button {
                    if let url = URL(string: UIApplication.openSettingsURLString) { openURL(url) }
                } label: {
                    Text(T("reminder.denied")).font(Typo.text(15)).foregroundStyle(Palette.link)
                        .multilineTextAlignment(.leading)
                        .fixedSize(horizontal: false, vertical: true)
                        .frame(minHeight: 44)
                }
                .buttonStyle(.plain)
            }
        }
        // Zurück aus den iPhone-Einstellungen: Der Schalter zeigt, was wirklich geplant ist.
        .task(id: scenePhase) {
            guard scenePhase == .active else { return }
            await BedtimeReminder.refresh()
            on = UserDefaults.standard.bool(forKey: AlarmSettings.reminderKey)
        }
    }

    private func enable(at minutes: Int) {
        hour = minutes / 60
        minute = minutes % 60
        basis = SleepPlan.reminder(bedtimeMinutes: SleepPlan.bedtime(wakeMinutes: alarmHour * 60 + alarmMinute, needMinutes: need))
        Task {
            let accepted = await BedtimeReminder.enable(hour: minutes / 60, minute: minutes % 60)
            on = accepted
            denied = !accepted
        }
    }

    private func disable() {
        BedtimeReminder.disable()
        on = false
    }
}

/// Weckzeit oder Schlafbedarf geändert, Erinnerung noch auf der alten Zeit: die passende neue anbieten, nie still verschieben.
struct ReminderOffer: View {
    @AppStorage(AlarmSettings.reminderKey) private var on = false
    @AppStorage(AlarmSettings.reminderHourKey) private var hour = 23
    @AppStorage(AlarmSettings.reminderMinuteKey) private var minute = 0
    @AppStorage(AlarmSettings.reminderBasisKey) private var basis = -1
    @AppStorage(AlarmSettings.hourKey) private var alarmHour = 7
    @AppStorage(AlarmSettings.minuteKey) private var alarmMinute = 0
    @AppStorage(SleepPlan.needKey) private var need = 450

    private var offer: Int? {
        guard on else { return nil }
        return SleepPlan.reminderOffer(alarm: alarmHour * 60 + alarmMinute, need: need, reminder: hour * 60 + minute, basis: basis)
    }

    var body: some View {
        if let offer {
            VStack(alignment: .leading, spacing: 4) {
                Text(T("reminder.offer", SleepMath.clockLabel(minutesOfDay: offer)))
                    .font(Typo.text(15)).foregroundStyle(Palette.ink)
                    .fixedSize(horizontal: false, vertical: true)
                ViewThatFits(in: .horizontal) {
                    HStack(spacing: 24) { choices(offer) }
                    VStack(alignment: .leading, spacing: 0) { choices(offer) }
                }
            }
            .nachtCard(padding: 14)
        }
    }

    @ViewBuilder private func choices(_ offer: Int) -> some View {
        Button { take(offer) } label: { choice(T("reminder.offer.take")) }.buttonStyle(.plain)
        Button { basis = offer } label: { choice(T("reminder.offer.keep")) }.buttonStyle(.plain)
    }

    private func choice(_ text: String) -> some View {
        Text(text).font(Typo.text(15, bold: true)).foregroundStyle(Palette.link)
            .frame(minHeight: 44)
            .contentShape(Rectangle())
    }

    private func take(_ minutes: Int) {
        hour = minutes / 60
        minute = minutes % 60
        basis = minutes
        Task { on = await BedtimeReminder.enable(hour: minutes / 60, minute: minutes % 60) }
    }
}
