import SwiftUI
import SwiftData
import PhotoCore

/// „Gute Nacht“: Abend-Notizen wählen → Nachtbildschirm (dunkel, Uhr, Wecker) → Wecker aus → Morgen-Eintrag.
struct NightFlowView: View {
    let onFinish: (Night?) -> Void

    @Environment(\.modelContext) private var context
    @Environment(AlarmEngine.self) private var engine
    @AppStorage(AlarmSettings.hourKey) private var hour = 7
    @AppStorage(AlarmSettings.minuteKey) private var minute = 0
    @AppStorage(AlarmSettings.windowKey) private var window = 20
    @AppStorage(AlarmSettings.enabledKey) private var enabled = true
    @AppStorage(AlarmSettings.snoozeKey) private var snooze = 9

    @State private var notes: Set<EveningNote> = []
    @State private var night: Night?

    var body: some View {
        Group {
            if let night {
                NightScreen(night: night, snooze: snooze, onStop: { finish(night) }, onCancel: { cancel(night) })
            } else {
                eveningNotes
            }
        }
        .onAppear {
            if UserDefaults.standard.string(forKey: "shotOpen") == "night" { begin() }
        }
    }

    private var eveningNotes: some View {
        NavigationStack {
            VStack(alignment: .leading, spacing: 18) {
                SerifTitle(T("evening.title"), style: .title)
                Text(T("evening.sub")).foregroundStyle(Palette.muted)
                NoteChips(selection: $notes)
                Spacer()
                VStack(alignment: .leading, spacing: 6) {
                    Label(enabled ? T("evening.alarm", SleepMath.clockText(minutesOfDay: hour * 60 + minute)) : T("home.alarm.off"),
                          systemImage: enabled ? "bell" : "bell.slash")
                    Label(T("evening.tip"), systemImage: "bolt.batteryblock")
                }
                .font(.footnote)
                .foregroundStyle(Palette.muted)
                Button(T("evening.start"), action: begin)
                    .buttonStyle(.primary)
            }
            .padding(20)
            .nachtBackground()
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button(T("common.cancel")) { onFinish(nil) }
                }
            }
        }
    }

    private func begin() {
        Task { _ = await Reminders.requestPermission() }
        let alarm = enabled ? AlarmPlan.nextAlarm(hour: hour, minute: minute) : nil
        let night = Night(bedtime: .now, alarmTime: alarm, windowMinutes: enabled ? window : 0,
                          notes: EveningNote.allCases.filter { notes.contains($0) })
        context.insert(night)
        try? context.save()
        engine.start(alarm: alarm, windowMinutes: enabled ? window : 0)
        UIApplication.shared.isIdleTimerDisabled = true
        self.night = night
    }

    private func finish(_ night: Night) {
        engine.stop()
        UIApplication.shared.isIdleTimerDisabled = false
        night.wakeTime = .now
        try? context.save()
        onFinish(night)
    }

    private func cancel(_ night: Night) {
        engine.stop()
        UIApplication.shared.isIdleTimerDisabled = false
        context.delete(night)
        try? context.save()
        onFinish(nil)
    }
}

/// Auswahl der Abend-Notizen als Chips.
struct NoteChips: View {
    @Binding var selection: Set<EveningNote>

    var body: some View {
        FlowLayout(spacing: 8) {
            ForEach(EveningNote.allCases) { note in
                let on = selection.contains(note)
                Button {
                    if on { selection.remove(note) } else { selection.insert(note) }
                } label: {
                    Label(note.title, systemImage: note.symbol)
                        .font(.subheadline.weight(.medium))
                        .padding(.horizontal, 14)
                        .frame(minHeight: 44)
                        .foregroundStyle(on ? Palette.accent : Palette.ink)
                        .background(on ? Palette.accentSoft : Palette.card, in: Capsule())
                        .overlay(Capsule().stroke(on ? Palette.accent : Palette.line, lineWidth: on ? 1.5 : 1))
                }
                .buttonStyle(.plain)
                .accessibilityAddTraits(on ? .isSelected : [])
            }
        }
    }
}

/// Nachtbildschirm: dunkel, große Uhr, Weckzeit, im Fenster „Schlummern“ und „Aufstehen“.
struct NightScreen: View {
    let night: Night
    let snooze: Int
    let onStop: () -> Void
    let onCancel: () -> Void

    @Environment(AlarmEngine.self) private var engine
    @State private var dimmed = false

    private var ringing: Bool {
        switch engine.state {
        case .ringing: return true
        case let .sleeping(alarm, window):
            guard let alarm else { return false }
            return AlarmPlan.isRinging(at: .now, alarm: alarm, windowMinutes: window)
        case .idle: return false
        }
    }

    var body: some View {
        TimelineView(.periodic(from: .now, by: 1)) { context in
            VStack(spacing: 10) {
                Spacer()
                Text(context.date.formatted(.dateTime.weekday(.wide).day().month(.wide)))
                    .font(.subheadline).foregroundStyle(Palette.nightInk.opacity(0.7))
                Text(context.date.formatted(date: .omitted, time: .shortened))
                    .font(.system(size: 84, weight: .semibold, design: .serif))
                    .monospacedDigit()
                    .foregroundStyle(Palette.nightInk)
                    .minimumScaleFactor(0.5)
                    .lineLimit(1)
                if let alarm = night.alarmTime {
                    Label(T("night.alarm", alarm.formatted(date: .omitted, time: .shortened)), systemImage: "bell")
                        .font(.headline).foregroundStyle(Color(hex: 0xF0B08F))
                    if night.windowMinutes > 0 {
                        Text(T("home.window.from", AlarmPlan.windowStart(alarm: alarm, windowMinutes: night.windowMinutes)
                            .formatted(date: .omitted, time: .shortened)))
                            .font(.subheadline).foregroundStyle(Palette.nightInk.opacity(0.7))
                    }
                    Text(T("night.backup")).font(.footnote).foregroundStyle(Palette.nightInk.opacity(0.6))
                } else {
                    Text(T("night.noalarm")).font(.headline).foregroundStyle(Palette.nightInk.opacity(0.8))
                }
                Spacer()
                if ringing {
                    Button(T("night.snooze", snooze)) { engine.snooze(minutes: snooze) }
                        .font(.headline)
                        .foregroundStyle(Palette.nightInk)
                        .frame(maxWidth: .infinity, minHeight: 56)
                        .background(Color.white.opacity(0.12), in: RoundedRectangle(cornerRadius: 28, style: .continuous))
                }
                Button(action: onStop) {
                    Label(ringing ? T("night.stop") : T("night.awake"), systemImage: "sun.max")
                        .font(.system(.title3, design: .serif, weight: .semibold))
                        .foregroundStyle(.white)
                        .frame(maxWidth: .infinity, minHeight: 60)
                        .background(Palette.accent, in: RoundedRectangle(cornerRadius: 30, style: .continuous))
                }
                .buttonStyle(.plain)
                if !ringing {
                    HStack(spacing: 8) {
                        Image(systemName: "powerplug")
                        Text(T("night.tip"))
                    }
                    .font(.footnote)
                    .foregroundStyle(Palette.nightInk.opacity(0.6))
                    Button(T("night.cancel"), action: onCancel)
                        .font(.footnote.weight(.semibold))
                        .foregroundStyle(Palette.nightInk.opacity(0.8))
                        .frame(minHeight: 44)
                }
            }
            .padding(24)
            .frame(maxWidth: .infinity, maxHeight: .infinity)
            .background(Color(hex: 0x1A1216).ignoresSafeArea())
            .opacity(dimmed && !ringing ? 0.35 : 1)
            .contentShape(Rectangle())
            .onTapGesture { dimmed = false; scheduleDim() }
        }
        .preferredColorScheme(.dark)
        .onAppear(perform: scheduleDim)
    }

    private func scheduleDim() {
        Task {
            try? await Task.sleep(nanoseconds: 20_000_000_000)
            dimmed = true
        }
    }
}
