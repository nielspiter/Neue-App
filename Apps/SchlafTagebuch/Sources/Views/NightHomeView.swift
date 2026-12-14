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

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 16) {
                header
                if let open = nights.first, open.wakeTime != nil, open.feeling == 0 {
                    openEntry(open)
                }
                alarmCard
                if let lastNight { lastNightCard(lastNight) }
                sleepButton
            }
            .padding(.horizontal, 16)
            .padding(.top, 8)
        }
        .nachtBackground()
        .sheet(isPresented: $showSettings) { AlarmSettingsSheet() }
    }

    private var header: some View {
        HStack(alignment: .firstTextBaseline) {
            VStack(alignment: .leading, spacing: 2) {
                SerifTitle(T("tab.night"))
                Text(Date.now.formatted(.dateTime.weekday(.wide).day().month(.wide)))
                    .font(.subheadline).foregroundStyle(Palette.muted)
            }
            Spacer()
            if enabled {
                Label(T("alarm.backup.badge"), systemImage: "checkmark.shield")
                    .font(.footnote.weight(.semibold))
                    .foregroundStyle(Palette.sage)
                    .padding(.horizontal, 10).padding(.vertical, 6)
                    .background(Palette.sageSoft, in: Capsule())
            }
        }
    }

    private func openEntry(_ night: Night) -> some View {
        Button { onOpenNight(night) } label: {
            HStack(spacing: 12) {
                Image(systemName: "sun.horizon").font(.title3).foregroundStyle(Palette.accent)
                VStack(alignment: .leading, spacing: 2) {
                    Text(T("home.open.title")).font(.body.weight(.semibold)).foregroundStyle(Palette.ink)
                    Text(T("home.open.sub")).font(.footnote).foregroundStyle(Palette.muted)
                }
                Spacer()
                Image(systemName: "chevron.right").foregroundStyle(Palette.muted)
            }
            .nachtCard(padding: 14)
        }
        .buttonStyle(.plain)
    }

    private var alarmCard: some View {
        Button { showSettings = true } label: {
            VStack(alignment: .leading, spacing: 10) {
                HStack {
                    Text(enabled ? T("home.alarm.for", alarm.formatted(.dateTime.weekday(.wide))) : T("home.alarm.off"))
                        .font(.subheadline.weight(.semibold)).foregroundStyle(Palette.accent)
                    Spacer()
                    Image(systemName: enabled ? "bell.fill" : "bell.slash")
                        .foregroundStyle(Palette.accent)
                        .frame(width: 36, height: 36)
                        .background(Palette.card.opacity(0.7), in: Circle())
                }
                Text(SleepMath.clockText(minutesOfDay: hour * 60 + minute))
                    .font(.system(size: 76, weight: .semibold, design: .serif))
                    .monospacedDigit()
                    .foregroundStyle(enabled ? Palette.ink : Palette.muted)
                    .minimumScaleFactor(0.6)
                    .lineLimit(1)
                Text(T("home.alarm.latest")).font(.subheadline).foregroundStyle(Palette.muted)
                if enabled {
                    WindowRamp(start: windowStart, end: alarm, minutes: window)
                }
            }
            .padding(18)
            .frame(maxWidth: .infinity, alignment: .leading)
            .background(
                LinearGradient(colors: [Palette.accentSoft, Palette.card], startPoint: .top, endPoint: .bottom),
                in: RoundedRectangle(cornerRadius: 22, style: .continuous)
            )
            .overlay(RoundedRectangle(cornerRadius: 22, style: .continuous).stroke(Palette.line, lineWidth: 1))
        }
        .buttonStyle(.plain)
        .accessibilityHint(T("home.alarm.hint"))
    }

    private func lastNightCard(_ night: Night) -> some View {
        Button { onOpenNight(night) } label: {
            HStack(spacing: 14) {
                FeelingFace(value: night.feeling, size: 44)
                VStack(alignment: .leading, spacing: 2) {
                    Text(T("home.last")).font(.footnote).foregroundStyle(Palette.muted)
                    HStack(alignment: .firstTextBaseline, spacing: 6) {
                        Text(night.duration.map(SleepMath.durationText) ?? "–")
                            .font(.system(.title2, design: .serif, weight: .semibold)).foregroundStyle(Palette.ink)
                        Text(timeRange(night)).font(.footnote).foregroundStyle(Palette.muted)
                    }
                    Text(T("home.feeling", Feeling.title(night.feeling))).font(.footnote).foregroundStyle(Palette.muted)
                }
                Spacer()
                Image(systemName: "chevron.right").foregroundStyle(Palette.muted)
            }
            .nachtCard(padding: 14)
        }
        .buttonStyle(.plain)
    }

    private var sleepButton: some View {
        Button(action: onSleep) {
            Label(T("sleep.button"), systemImage: "moon.fill")
                .font(.system(.title3, design: .serif, weight: .semibold))
                .foregroundStyle(Palette.nightInk)
                .frame(maxWidth: .infinity, minHeight: 60)
                .background(Palette.night, in: RoundedRectangle(cornerRadius: 30, style: .continuous))
        }
        .buttonStyle(.plain)
        .padding(.top, 4)
    }

    private func timeRange(_ night: Night) -> String {
        let start = night.bedtime.formatted(date: .omitted, time: .shortened)
        let end = night.wakeTime?.formatted(date: .omitted, time: .shortened) ?? "–"
        return "\(start)–\(end)"
    }
}

/// Das sanfte Fenster als Rampe: links leise, rechts voll laut.
struct WindowRamp: View {
    let start: Date
    let end: Date
    let minutes: Int

    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            HStack {
                Text(minutes == 0 ? T("window.off") : T("home.window.from", start.formatted(date: .omitted, time: .shortened)))
                    .font(.subheadline.weight(.semibold)).foregroundStyle(Palette.ink)
                Spacer()
                if minutes > 0 {
                    Text("\(start.formatted(date: .omitted, time: .shortened))–\(end.formatted(date: .omitted, time: .shortened))")
                        .font(.subheadline.weight(.semibold)).monospacedDigit().foregroundStyle(Palette.ink)
                }
            }
            if minutes > 0 {
                GeometryReader { proxy in
                    Path { path in
                        let w = proxy.size.width, h = proxy.size.height
                        path.move(to: CGPoint(x: 0, y: h))
                        path.addLine(to: CGPoint(x: w, y: 0))
                        path.addLine(to: CGPoint(x: w, y: h))
                        path.closeSubpath()
                    }
                    .fill(LinearGradient(colors: [Palette.accent.opacity(0.25), Palette.accent], startPoint: .leading, endPoint: .trailing))
                }
                .frame(height: 26)
                .accessibilityHidden(true)
                Text(T("home.window.louder")).font(.footnote).foregroundStyle(Palette.muted)
            }
        }
        .padding(14)
        .background(Palette.card.opacity(0.85), in: RoundedRectangle(cornerRadius: 14, style: .continuous))
    }
}
