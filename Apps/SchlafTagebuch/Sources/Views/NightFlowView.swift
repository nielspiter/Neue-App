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
                Text(T("evening.sub")).font(Typo.text(16)).foregroundStyle(Palette.muted)
                NoteChips(selection: $notes)
                Spacer()
                VStack(alignment: .leading, spacing: 6) {
                    Label(enabled ? T("evening.alarm", SleepMath.clockText(minutesOfDay: hour * 60 + minute)) : T("home.alarm.off"),
                          systemImage: enabled ? "bell" : "bell.slash")
                    Label(T("evening.tip"), systemImage: "bolt.batteryblock")
                }
                .font(Typo.text(15, relativeTo: .subheadline))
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
        // Bei automatischen Bildschirmfotos (CI, `-seedDemo YES`) keine Rückfrage: die Systemmeldung bliebe sonst auf allen Fotos stehen.
        if !UserDefaults.standard.bool(forKey: "seedDemo") {
            Task { _ = await Reminders.requestPermission() }
        }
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
                    Text(note.title)
                        .font(Typo.text(16, bold: on))
                        .padding(.horizontal, 14)
                        .frame(minHeight: 44)
                        .foregroundStyle(on ? Palette.accentInk : Palette.ink)
                        .background(on ? Palette.accentSoft : Palette.card, in: Capsule())
                        .overlay(Capsule().stroke(on ? Palette.accent : Palette.line, lineWidth: 1))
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
            let isRinging = ringing
            VStack(alignment: .leading, spacing: 12) {
                Text(context.date.local(.dateTime.weekday(.wide).day().month(.wide)) + " · " + T("night.since", night.bedtime.local(date: .omitted, time: .shortened)))
                    .font(Typo.text(15, relativeTo: .subheadline)).foregroundStyle(Palette.muted)
                    .padding(.top, 24)
                Text(context.date.local(date: .omitted, time: .shortened))
                    .font(Typo.book(96, relativeTo: .largeTitle))
                    .monospacedDigit()
                    .foregroundStyle(Palette.nightInk)
                    .minimumScaleFactor(0.5)
                    .lineLimit(1)
                if let alarm = night.alarmTime {
                    let start = AlarmPlan.windowStart(alarm: alarm, windowMinutes: night.windowMinutes)
                    StepRamp(steps: 20, color: isRinging ? Palette.nightAccent : Palette.line)
                        .frame(height: 48).padding(.top, 18).accessibilityHidden(true)
                    HStack {
                        Text(night.windowMinutes > 0 ? T("night.ramp.start", start.local(date: .omitted, time: .shortened)) : T("window.off"))
                            .foregroundStyle(Palette.muted)
                        Spacer()
                        Text(T("night.ramp.full", alarm.local(date: .omitted, time: .shortened)))
                            .font(Typo.text(15, relativeTo: .subheadline, bold: true)).foregroundStyle(Palette.nightAccent)
                    }
                    .font(Typo.text(15, relativeTo: .subheadline))
                    Text(T("night.backup.at", alarm.local(date: .omitted, time: .shortened)) + " · " + T("night.tip"))
                        .font(Typo.text(15, relativeTo: .subheadline)).foregroundStyle(Palette.muted)
                        .padding(.top, 12)
                        .overlay(alignment: .top) { Rectangle().fill(Palette.line).frame(height: 1) }
                } else {
                    Text(T("night.noalarm")).font(Typo.text(17)).foregroundStyle(Palette.muted)
                }
                Spacer()
                if isRinging {
                    Button(action: onStop) {
                        Text(T("night.stop")).font(Typo.text(21, relativeTo: .title3, bold: true))
                            .foregroundStyle(Palette.onAccent)
                            .frame(maxWidth: .infinity, minHeight: 64)
                            .background(Palette.nightAccent, in: Rectangle())
                    }
                    .buttonStyle(.plain)
                    Button { engine.snooze(minutes: snooze) } label: {
                        Text(T("night.snooze", snooze)).font(Typo.text(18, bold: true))
                            .foregroundStyle(Palette.nightInk)
                            .frame(maxWidth: .infinity, minHeight: 56)
                            .overlay(Rectangle().stroke(Palette.line, lineWidth: 1))
                    }
                    .buttonStyle(.plain)
                } else {
                    // Laufende Nacht: zurückhaltend, keine helle Fläche (Astra Runde 2, Nacht ③).
                    Button(action: onStop) {
                        Text(T("night.awake")).font(Typo.text(18, bold: true))
                            .foregroundStyle(Palette.nightInk)
                            .frame(maxWidth: .infinity, minHeight: 56)
                            .overlay(Rectangle().stroke(Palette.line, lineWidth: 1))
                    }
                    .buttonStyle(.plain)
                    Button(action: onCancel) {
                        VStack(spacing: 2) {
                            Text(T("night.cancel")).font(Typo.text(16))
                            Text(T("night.cancel.sub")).font(Typo.text(13, relativeTo: .caption))
                        }
                        .foregroundStyle(Palette.muted)
                        .frame(maxWidth: .infinity, minHeight: 44)
                    }
                    .buttonStyle(.plain)
                }
            }
            .padding(.horizontal, 24)
            .padding(.bottom, 16)
            .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .leading)
            .background(Palette.night.ignoresSafeArea())
            .opacity(dimmed && !isRinging ? 0.35 : 1)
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
