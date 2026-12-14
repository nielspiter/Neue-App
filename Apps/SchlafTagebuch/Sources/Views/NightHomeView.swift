import SwiftUI
import SwiftData
import PhotoCore

/// Startseite „Nacht“ (Entwurf Start-B1): Weckzeit groß, sanftes Fenster als ansteigende Rampe, letzte Nacht, „Gute Nacht“.
struct NightHomeView: View {
    let onSleep: () -> Void
    let onOpenNight: (Night) -> Void

    @Query(sort: \Night.bedtime, order: .reverse) private var nights: [Night]
    @AppStorage(AlarmSettings.hourKey) private var hour = 7
    @AppStorage(AlarmSettings.minuteKey) private var minute = 0
    @AppStorage(AlarmSettings.windowKey) private var window = 20
    @AppStorage(AlarmSettings.enabledKey) private var enabled = true
    @State private var showSettings = false

    private var alarm: Date { AlarmPlan.nextAlarm(hour: hour, minute: minute) }
    private var windowStart: Date { AlarmPlan.windowStart(alarm: alarm, windowMinutes: window) }
    private var lastNight: Night? { nights.first(where: { $0.wakeTime != nil }) }

    @State private var notificationsAllowed: Bool?

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 22) {
                header
                if let open = nights.first, open.wakeTime != nil, open.feeling == 0 {
                    openEntry(open)
                }
                alarmBlock
                if enabled, window > 0 {
                    WindowRamp(start: windowStart, end: alarm, minutes: window)
                }
                if enabled { backupNote }
                if let lastNight { lastNightCard(lastNight) }
            }
            .padding(.horizontal, 22)
            .padding(.top, 12)
            .padding(.bottom, 16)
        }
        .safeAreaInset(edge: .bottom) { sleepButton.padding(.horizontal, 18).padding(.bottom, 10) }
        .nachtBackground()
        .sheet(isPresented: $showSettings) { AlarmSettingsSheet() }
        .task { notificationsAllowed = await Reminders.isAuthorized() }
    }

    private var header: some View {
        HStack(alignment: .firstTextBaseline) {
            SerifTitle(T("tab.night"), style: .title)
            Spacer()
            Text(Date.now.local(.dateTime.weekday(.abbreviated).day().month(.wide)))
                .font(Typo.text(15, relativeTo: .subheadline)).foregroundStyle(Palette.muted)
        }
    }

    /// Weckzeit groß mit orangem Strich links (Astra-1-1), Wecktag ausgeschrieben (Schichtarbeit).
    private var alarmBlock: some View {
        Button { showSettings = true } label: {
            VStack(alignment: .leading, spacing: 6) {
                Text(enabled ? T("home.alarm.full", alarm.local(.dateTime.weekday(.abbreviated).day().month(.abbreviated))) : T("home.alarm.off"))
                    .font(Typo.label).textCase(.uppercase).tracking(0.8)
                    .foregroundStyle(enabled ? Palette.accent : Palette.muted)
                Text(SleepMath.clockText(minutesOfDay: hour * 60 + minute))
                    .font(Typo.book(84, relativeTo: .largeTitle))
                    .monospacedDigit()
                    .foregroundStyle(enabled ? Palette.ink : Palette.muted)
                    .minimumScaleFactor(0.6)
                    .lineLimit(1)
                Text(T("home.alarm.change"))
                    .font(Typo.text(16)).foregroundStyle(Palette.mint)
                    .underline(true, color: Palette.mint)
            }
            .padding(.leading, 16)
            .overlay(alignment: .leading) { Rectangle().fill(enabled ? Palette.accent : Palette.line).frame(width: 2) }
            .frame(maxWidth: .infinity, alignment: .leading)
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .accessibilityHint(T("home.alarm.hint"))
    }

    /// Ehrlicher Stand der Sicherung: Erlaubnis und Planung getrennt (Astra Runde 2, Start ③).
    private var backupNote: some View {
        let allowed = notificationsAllowed ?? true
        return VStack(alignment: .leading, spacing: 3) {
            Text(allowed ? T("home.notify.on.title") : T("home.notify.off.title"))
                .font(Typo.text(15, relativeTo: .subheadline, bold: true))
                .foregroundStyle(allowed ? Palette.mint : Palette.accent)
            Text(allowed ? T("home.notify.on.sub", alarm.local(date: .omitted, time: .shortened)) : T("home.notify.off.sub"))
                .font(Typo.text(15, relativeTo: .subheadline)).foregroundStyle(Palette.ink)
                .fixedSize(horizontal: false, vertical: true)
        }
        .padding(.vertical, 10).padding(.horizontal, 14)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(Palette.card)
        .overlay(alignment: .leading) { Rectangle().fill(allowed ? Palette.mint : Palette.accent).frame(width: 2) }
    }

    private func openEntry(_ night: Night) -> some View {
        Button { onOpenNight(night) } label: {
            HStack(spacing: 12) {
                VStack(alignment: .leading, spacing: 2) {
                    Text(T("home.open.title")).font(Typo.text(17, bold: true)).foregroundStyle(Palette.accent)
                    Text(T("home.open.sub")).font(Typo.text(15, relativeTo: .subheadline)).foregroundStyle(Palette.muted)
                }
                Spacer()
                Image(systemName: "chevron.right").foregroundStyle(Palette.muted)
            }
            .nachtCard(padding: 14)
        }
        .buttonStyle(.plain)
    }

    private func lastNightCard(_ night: Night) -> some View {
        Button { onOpenNight(night) } label: {
            HStack(spacing: 14) {
                FeelingFace(value: night.feeling, size: 44)
                VStack(alignment: .leading, spacing: 2) {
                    SectionLabel(T("home.last"))
                    HStack(alignment: .firstTextBaseline, spacing: 6) {
                        Text(night.duration.map(SleepMath.durationText) ?? "–")
                            .font(Typo.book(24, relativeTo: .title2)).foregroundStyle(Palette.ink)
                        Text(timeRange(night)).font(Typo.text(15, relativeTo: .subheadline)).foregroundStyle(Palette.muted)
                    }
                    Text(T("home.feeling", Feeling.title(night.feeling))).font(Typo.text(15, relativeTo: .subheadline)).foregroundStyle(Palette.muted)
                }
                Spacer()
                Image(systemName: "chevron.right").foregroundStyle(Palette.muted)
            }
            .nachtCard(padding: 14)
        }
        .buttonStyle(.plain)
    }

    /// „Gute Nacht“ als getrennte Hauptaktion (orange Fläche, Weckzeit rechts), kein Mittelknopf im Menü.
    private var sleepButton: some View {
        Button(action: onSleep) {
            HStack(alignment: .firstTextBaseline) {
                Text(T("sleep.button")).font(Typo.book(26, relativeTo: .title2))
                Spacer(minLength: 8)
                Text(enabled ? "\(SleepMath.clockText(minutesOfDay: hour * 60 + minute)) →" : "→")
                    .font(Typo.text(17, bold: true)).monospacedDigit()
            }
            .foregroundStyle(Palette.onAccent)
            .padding(.horizontal, 20)
            .frame(maxWidth: .infinity, minHeight: 64)
            .background(Palette.accent, in: RoundedRectangle(cornerRadius: 4, style: .continuous))
        }
        .buttonStyle(.plain)
        .accessibilityLabel(T("sleep.button"))
    }

    private func timeRange(_ night: Night) -> String {
        let start = night.bedtime.local(date: .omitted, time: .shortened)
        let end = night.wakeTime?.local(date: .omitted, time: .shortened) ?? "–"
        return "\(start)–\(end)"
    }
}

/// Das sanfte Fenster als Lautstärke-Treppe (Markenzeichen): links leise, rechts voll laut.
struct WindowRamp: View {
    let start: Date
    let end: Date
    let minutes: Int

    private var startText: String { start.local(date: .omitted, time: .shortened) }
    private var endText: String { end.local(date: .omitted, time: .shortened) }

    var body: some View {
        VStack(alignment: .leading, spacing: 10) {
            ViewThatFits(in: .horizontal) {
                HStack(alignment: .top) { startLabel; Spacer(minLength: 12); endLabel.multilineTextAlignment(.trailing) }
                VStack(alignment: .leading, spacing: 8) { startLabel; endLabel }
            }
            StepRamp(steps: 22).frame(height: 72).accessibilityHidden(true)
            Text(T("home.ramp.caption", minutes)).font(Typo.text(15, relativeTo: .subheadline)).foregroundStyle(Palette.muted)
        }
        .accessibilityElement(children: .combine)
    }

    private var startLabel: some View {
        VStack(alignment: .leading, spacing: 2) {
            Text(T("home.ramp.start")).font(Typo.text(15, relativeTo: .subheadline)).foregroundStyle(Palette.muted)
            Text(startText).font(Typo.text(22, relativeTo: .title3, bold: true)).monospacedDigit()
        }
    }

    private var endLabel: some View {
        VStack(alignment: .trailing, spacing: 2) {
            Text(T("home.ramp.full")).font(Typo.text(15, relativeTo: .subheadline)).foregroundStyle(Palette.muted)
            Text(endText).font(Typo.text(22, relativeTo: .title3, bold: true)).monospacedDigit()
        }
    }
}

/// Senkrechte Striche, die nach rechts höher werden (keine Verläufe).
struct StepRamp: View {
    let steps: Int
    var color: Color = Palette.accent

    var body: some View {
        GeometryReader { proxy in
            let w = proxy.size.width, h = proxy.size.height
            let gap = w / CGFloat(steps)
            Path { path in
                for i in 0..<steps {
                    let x = gap * (CGFloat(i) + 0.5)
                    let height = max(3, h * CGFloat(i + 1) / CGFloat(steps))
                    path.addRect(CGRect(x: x - 1.5, y: h - height, width: 3, height: height))
                }
            }
            .fill(color)
            Rectangle().fill(Palette.line).frame(height: 1).offset(y: h)
        }
    }
}
