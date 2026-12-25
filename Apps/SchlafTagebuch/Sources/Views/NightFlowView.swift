import SwiftUI
import SwiftData
import PhotoCore

/// „Gute Nacht“ stellt den Wecker sofort: Nachtbildschirm (dunkel, Uhr, Wecker) → Wecker aus → Morgen-Eintrag.
struct NightFlowView: View {
    /// Eine Nacht, die nach einem Neustart der App weiterläuft.
    var running: Night?
    let onFinish: (Night?) -> Void

    @Environment(\.modelContext) private var context
    @Environment(AlarmEngine.self) private var engine
    @AppStorage(AlarmSettings.hourKey) private var hour = 7
    @AppStorage(AlarmSettings.minuteKey) private var minute = 0
    @AppStorage(AlarmSettings.windowKey) private var window = 20
    @AppStorage(AlarmSettings.enabledKey) private var enabled = true
    @AppStorage(AlarmSettings.snoozeKey) private var snooze = 9

    @State private var night: Night?

    private var shot: String? { UserDefaults.standard.string(forKey: "shotOpen") }

    var body: some View {
        Group {
            if let night {
                NightScreen(night: night, snooze: snooze, onStop: { finish(night) }, onCancel: { cancel(night) })
            } else {
                Palette.night.ignoresSafeArea()
            }
        }
        .onAppear {
            guard night == nil else { return }
            if let running { resume(running) } else { begin() }
        }
        .onReceive(NotificationCenter.default.publisher(for: AlarmEngine.stoppedBySystem)) { note in
            if let night { finish(night, at: note.object as? Date ?? .now) }
        }
    }

    private func begin() {
        var alarm = enabled ? AlarmPlan.nextAlarm(hour: hour, minute: minute) : nil
        var length = enabled ? window : 0
        if shot == "ringing" {
            // Nur für das Bildschirmfoto: mitten im sanften Fenster.
            alarm = Date.now.addingTimeInterval(600)
            length = 5
        }
        let night = Night(bedtime: .now, alarmTime: alarm, windowMinutes: length,
                          notes: EveningDraft.take())
        context.insert(night)
        try? context.save()
        if shot == "ringing" {
            engine.resume(NightState(startedAt: .now, alarm: alarm, window: 20))
        } else {
            engine.start(alarm: alarm, windowMinutes: length)
        }
        UIApplication.shared.isIdleTimerDisabled = alarm != nil
        self.night = night
    }

    private func resume(_ night: Night) {
        engine.resume(NightState.load() ?? NightState(startedAt: night.bedtime, alarm: night.alarmTime, window: 0))
        UIApplication.shared.isIdleTimerDisabled = night.alarmTime != nil
        self.night = night
    }

    private func finish(_ night: Night, at wake: Date = .now) {
        engine.stop()
        UIApplication.shared.isIdleTimerDisabled = false
        night.wakeTime = wake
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

/// Abend-Notizen, die schon vor „Gute Nacht“ gewählt sind. Gelten nur für den laufenden Abend und wandern dann in die Nacht.
enum EveningDraft {
    static let hours = 18.0

    static func encode(_ notes: Set<EveningNote>, now: Date = .now) -> String {
        guard !notes.isEmpty else { return "" }
        let names = EveningNote.allCases.filter { notes.contains($0) }.map(\.rawValue).joined(separator: ",")
        return "\(Int(now.timeIntervalSince1970))|\(names)"
    }

    static func notes(from raw: String, now: Date = .now) -> [EveningNote] {
        let parts = raw.split(separator: "|")
        guard parts.count == 2, let saved = Double(parts[0]) else { return [] }
        let age = now.timeIntervalSince1970 - saved
        guard age > -60, age < hours * 3600 else { return [] }
        return parts[1].split(separator: ",").compactMap { EveningNote(rawValue: String($0)) }
    }

    /// Notizen für die beginnende Nacht; danach ist der Zettel leer.
    static func take(_ defaults: UserDefaults = .standard, now: Date = .now) -> [EveningNote] {
        let notes = notes(from: defaults.string(forKey: AlarmSettings.eveningKey) ?? "", now: now)
        defaults.removeObject(forKey: AlarmSettings.eveningKey)
        return notes
    }
}

/// „Wie war der Abend?“: freiwillig, von der Startseite aus. Stellt nichts und beginnt keine Nacht.
struct EveningSheet: View {
    @Environment(\.dismiss) private var dismiss
    @AppStorage(AlarmSettings.eveningKey) private var stored = ""

    private var selection: Binding<Set<EveningNote>> {
        Binding(get: { Set(EveningDraft.notes(from: stored)) }, set: { stored = EveningDraft.encode($0) })
    }

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 18) {
                    PageTitle(T("evening.title"))
                    Text(T("evening.sub")).font(Typo.text(16)).foregroundStyle(Palette.muted)
                        .fixedSize(horizontal: false, vertical: true)
                    NoteChips(selection: selection)
                }
                .padding(.horizontal, Metrics.side)
                .padding(.vertical, 12)
                .frame(maxWidth: .infinity, alignment: .leading)
            }
            .scrollBounceBehavior(.basedOnSize)
            .nachtBackground()
            .toolbar {
                ToolbarItem(placement: .confirmationAction) {
                    Button(T("common.done")) { dismiss() }.tint(Palette.link)
                }
            }
        }
        .presentationDetents([.fraction(0.55), .large])
        .presentationBackground(Palette.ground)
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
                } label: { ChipLabel(text: note.title, on: on) }
                .buttonStyle(.plain)
                .accessibilityAddTraits(on ? .isSelected : [])
            }
        }
    }
}

/// Kleine Auswahl-Pille; gewählt = Bernstein-Fläche.
struct ChipLabel: View {
    let text: String
    let on: Bool
    var wide = false

    var body: some View {
        Text(text)
            .font(Typo.text(16, bold: on))
            .lineLimit(1)
            .minimumScaleFactor(0.7)
            .padding(.horizontal, wide ? 6 : 16)
            .frame(maxWidth: wide ? .infinity : nil, minHeight: 44)
            .foregroundStyle(on ? Palette.onAccent : Palette.ink)
            .background(on ? Palette.accent : Palette.card, in: Capsule())
    }
}

/// Nachtbildschirm: dunkel, große Uhr, die Weckrampe füllt sich im Fenster in Echtzeit, dann „Aufstehen“ und „Schlummern“.
struct NightScreen: View {
    let night: Night
    let snooze: Int
    let onStop: () -> Void
    let onCancel: () -> Void

    @Environment(AlarmEngine.self) private var engine
    @State private var dimmed = false
    @State private var dimTask: Task<Void, Never>?
    @State private var confirmWake = false
    @State private var confirmCancel = false

    private func isRinging(_ now: Date) -> Bool {
        guard let alarm = engine.currentAlarm else { return false }
        if case .ringing = engine.state { return true }
        return AlarmPlan.isRinging(at: now, alarm: alarm, windowMinutes: engine.currentWindow)
    }

    var body: some View {
        TimelineView(.periodic(from: .now, by: 1)) { timeline in
            let now = timeline.date
            let ringing = isRinging(now)
            ScrollView {
                VStack(alignment: .leading, spacing: 0) {
                    Text(now.local(.dateTime.weekday(.wide).day().month(.wide)))
                        .font(Typo.text(15)).foregroundStyle(Palette.nightMuted)
                        .padding(.top, 24)
                    Text(now.local(date: .omitted, time: .shortened))
                        .font(Typo.book(96))
                        .padding(.leading, -5)
                        .monospacedDigit()
                        .foregroundStyle(Palette.nightInk)
                        .minimumScaleFactor(0.5)
                        .lineLimit(1)
                    if let alarm = engine.currentAlarm {
                        status(alarm: alarm, ringing: ringing).padding(.top, 4)
                        ramp(alarm: alarm, now: now, ringing: ringing).padding(.top, 30)
                        notices(ringing: ringing).padding(.top, 24)
                    } else {
                        Text(T("night.noalarm")).font(Typo.text(17)).foregroundStyle(Palette.nightMuted).padding(.top, 20)
                    }
                }
                .padding(.horizontal, Metrics.side)
                .frame(maxWidth: .infinity, alignment: .leading)
            }
            .scrollBounceBehavior(.basedOnSize)
            .safeAreaInset(edge: .bottom) {
                buttons(ringing: ringing)
                    .padding(.horizontal, Metrics.side)
                    .padding(.bottom, 16)
                    .background(Palette.night)
            }
            .coversStatusBar(Palette.night)
            .background(Palette.night.ignoresSafeArea())
            .opacity(dimmed && !ringing ? 0.35 : 1)
            .contentShape(Rectangle())
            .onTapGesture { brighten() }
        }
        .background(Color.black.ignoresSafeArea())
        .statusBarHidden(dimmed)
        .preferredColorScheme(.dark)
        .onAppear(perform: brighten)
        .onDisappear { dimTask?.cancel() }
        .confirmationDialog(T("night.wake.confirm", engine.currentAlarm?.local(date: .omitted, time: .shortened) ?? ""),
                            isPresented: $confirmWake, titleVisibility: .visible) {
            Button(T("night.wake.yes"), role: .destructive, action: onStop)
            Button(T("night.wake.no"), role: .cancel) {}
        }
        .confirmationDialog(T("night.cancel.confirm"), isPresented: $confirmCancel, titleVisibility: .visible) {
            Button(T("night.cancel"), role: .destructive, action: onCancel)
            Button(T("night.wake.no"), role: .cancel) {}
        }
    }

    /// Das Erste, was man nach „Gute Nacht“ wissen will: gestellt, und auf wann.
    private func status(alarm: Date, ringing: Bool) -> some View {
        HStack(alignment: .firstTextBaseline, spacing: 10) {
            if !ringing { Image(systemName: "checkmark.circle.fill").foregroundStyle(Palette.nightAccent) }
            Text(ringing ? T("alarm.backup.title") : T("night.set", alarm.local(date: .omitted, time: .shortened)))
                .foregroundStyle(Palette.nightInk)
                .fixedSize(horizontal: false, vertical: true)
        }
        .font(Typo.title(22))
        .accessibilityElement(children: .combine)
        .accessibilityAddTraits(.isHeader)
    }

    private func ramp(alarm: Date, now: Date, ringing: Bool) -> some View {
        let start = AlarmPlan.windowStart(alarm: alarm, windowMinutes: engine.currentWindow)
        let share = AlarmPlan.progress(at: now, alarm: alarm, windowMinutes: engine.currentWindow)
        // Sobald der Ton begonnen hat, ist mindestens ein Strich gefüllt.
        let filled = ringing ? max(1, Int((share * Double(RampScale.bars)).rounded(.down))) : 0
        return VStack(alignment: .leading, spacing: 10) {
            StepRamp(levels: StepRamp.full, filled: filled, color: Palette.nightAccent, idle: Palette.nightSet, barWidth: 6)
                .frame(height: 160)
                .animation(.easeOut(duration: 0.4), value: filled)
            HStack {
                if engine.currentWindow > 0 { Text(start.local(date: .omitted, time: .shortened)) }
                Spacer()
                Text(alarm.local(date: .omitted, time: .shortened))
            }
            .font(Typo.text(17, bold: true)).monospacedDigit().foregroundStyle(Palette.nightInk)
        }
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(T("night.alarm", alarm.local(date: .omitted, time: .shortened)))
    }

    /// Nur, was wirklich gestellt ist, und nur Warnungen, die gerade zutreffen.
    @ViewBuilder
    private func notices(ringing: Bool) -> some View {
        let isShot = UserDefaults.standard.bool(forKey: "seedDemo")
        VStack(alignment: .leading, spacing: 10) {
            if engine.volumeTooLow, !isShot { notice("speaker.slash", T("night.warn.volume"), warning: true) }
            if engine.playsElsewhere, !isShot { notice("headphones", T("night.warn.route"), warning: true) }
            if let system = engine.safety.system {
                notice("alarm", T("safety.system", system.local(date: .omitted, time: .shortened)))
            } else if let message = engine.safety.notification {
                notice("bell", T("night.safety.notification", message.local(date: .omitted, time: .shortened)))
            } else if engine.safety.checked {
                notice("exclamationmark.circle", T("night.safety.none"), warning: true)
            }
            if !ringing {
                notice("bolt", T("evening.tip"))
            }
        }
    }

    private func notice(_ symbol: String, _ text: String, warning: Bool = false) -> some View {
        HStack(alignment: .firstTextBaseline, spacing: 10) {
            Image(systemName: symbol).foregroundStyle(warning ? Palette.nightAccent : Palette.nightMuted).frame(width: 22)
            Text(text).foregroundStyle(warning ? Palette.nightInk : Palette.nightMuted)
                .fixedSize(horizontal: false, vertical: true)
        }
        .font(Typo.text(15))
    }

    @ViewBuilder
    private func buttons(ringing: Bool) -> some View {
        VStack(spacing: 10) {
            if ringing {
                Button(T("night.stop"), action: onStop).buttonStyle(MainButtonStyle())
                Button(T("night.snooze", snooze)) { engine.snooze(minutes: snooze) }
                    .buttonStyle(QuietButtonStyle(fill: Color(hex: 0x1C1D22), ink: Palette.nightInk))
            } else {
                // Laufende Nacht: zurückhaltend, keine helle Fläche. Mit Wecker erst nachfragen, sonst verschläft man durch einen Fehltipp.
                Button(T("night.awake")) {
                    brighten()
                    if engine.currentAlarm == nil { onStop() } else { confirmWake = true }
                }
                .buttonStyle(QuietButtonStyle(fill: Color(hex: 0x1C1D22), ink: Palette.nightInk))
                Button {
                    brighten()
                    confirmCancel = true
                } label: {
                    Text(T("night.cancel")).font(Typo.text(15)).foregroundStyle(Palette.nightMuted)
                        .frame(maxWidth: .infinity, minHeight: 44)
                        .contentShape(Rectangle())
                }
                .buttonStyle(.plain)
            }
        }
    }

    private func brighten() {
        dimmed = false
        dimTask?.cancel()
        dimTask = Task {
            try? await Task.sleep(nanoseconds: 20_000_000_000)
            if !Task.isCancelled { dimmed = true }
        }
    }
}
