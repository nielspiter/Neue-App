import SwiftUI
import SwiftData
import PhotoCore

/// „Gute Nacht“ stellt den Wecker sofort: Nachtbildschirm (dunkel, Uhr, Wecker) → Wecker aus → Morgen-Eintrag.
struct NightFlowView: View {
    /// Eine Nacht, die nach einem Neustart der App weiterläuft.
    var running: Night?
    /// `false` = „Heute ohne Wecker“, gilt nur für diese Nacht.
    var withAlarm = true
    let onFinish: (Night?) -> Void

    @Environment(\.modelContext) private var context
    @Environment(AlarmEngine.self) private var engine
    @AppStorage(AlarmSettings.hourKey) private var hour = 7
    @AppStorage(AlarmSettings.minuteKey) private var minute = 0
    @AppStorage(AlarmSettings.windowKey) private var window = 20
    @AppStorage(AlarmSettings.snoozeKey) private var snooze = 9

    @State private var night: Night?

    private var shot: String? { UserDefaults.standard.string(forKey: "shotOpen") }

    var body: some View {
        Group {
            if let night {
                NightScreen(snooze: snooze, isNew: running == nil, onStop: { finish(night) }, onCancel: { cancel(night) })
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
        let isRingingShot = shot == "ringing"
        var alarm = withAlarm ? AlarmPlan.nextAlarm(hour: hour, minute: minute, after: ShotClock.now()) : nil
        // Nur für das Bildschirmfoto: fünf Minuten vor der Weckzeit, der Ton ist zu drei Vierteln laut.
        if isRingingShot { alarm = ShotClock.now().addingTimeInterval(300) }
        let night = Night(bedtime: .now, alarmTime: alarm, windowMinutes: withAlarm ? window : 0, notes: EveningDraft.take())
        context.insert(night)
        try? context.save()
        if isRingingShot {
            engine.resume(NightState(startedAt: .now, alarm: alarm, window: 20))
        } else {
            engine.start(alarm: alarm, windowMinutes: withAlarm ? window : 0)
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

/// Abend-Notizen: freiwillig, von der Startseite (für heute) oder aus dem Morgen-Eintrag (für gestern).
struct EveningSheet: View {
    let title: String
    var detail: String?
    @Binding var selection: Set<EveningNote>
    @Environment(\.dismiss) private var dismiss

    var body: some View {
        FittedSheet {
            VStack(alignment: .leading, spacing: 18) {
                SheetHeader(title: title) { dismiss() }
                if let detail {
                    Text(detail).font(Typo.text(16)).foregroundStyle(Palette.muted)
                        .fixedSize(horizontal: false, vertical: true)
                }
                NoteChips(selection: $selection)
            }
            .padding(.horizontal, Metrics.side)
            .padding(.vertical, 20)
            .frame(maxWidth: .infinity, alignment: .leading)
        }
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

/// Nachtbildschirm: „Wecker 7:00“ mit Haken und gefüllter Rampe. Klingelt es, steigt die Sonne mit der Lautstärke.
struct NightScreen: View {
    let snooze: Int
    /// Gerade mit „Gute Nacht“ begonnen: Die Umrisse füllen sich, dann kommt der Haken.
    let isNew: Bool
    let onStop: () -> Void
    let onCancel: () -> Void

    @Environment(AlarmEngine.self) private var engine
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @State private var dimmed = false
    @State private var dimTask: Task<Void, Never>?
    @State private var confirmEnd = false
    @State private var filled = 0

    private var isShot: Bool { UserDefaults.standard.bool(forKey: "seedDemo") }

    private func isRinging(_ now: Date) -> Bool {
        guard let alarm = engine.currentAlarm else { return false }
        if case .ringing = engine.state { return true }
        return AlarmPlan.isRinging(at: now, alarm: alarm, windowMinutes: engine.currentWindow)
    }

    private func clock(_ date: Date) -> String { date.local(date: .omitted, time: .shortened) }

    var body: some View {
        TimelineView(.periodic(from: .now, by: 1)) { timeline in
            let now = ShotClock.now(timeline.date)
            let ringing = isRinging(now)
            ScrollView {
                VStack(alignment: .leading, spacing: 0) {
                    Text(now.local(.dateTime.weekday(.wide).day().month(.wide)))
                        .font(Typo.text(17)).foregroundStyle(Palette.nightMuted)
                        .frame(minHeight: 44)
                    if let alarm = engine.currentAlarm {
                        if ringing {
                            ringingPage(alarm: alarm, now: now)
                        } else {
                            setPage(alarm: alarm, now: now)
                        }
                    } else {
                        freePage(now: now)
                    }
                }
                .padding(.horizontal, Metrics.side)
                .padding(.top, 8)
                .padding(.bottom, 20)
                .frame(maxWidth: .infinity, alignment: .leading)
            }
            .scrollBounceBehavior(.basedOnSize)
            // Diese Knöpfe bleiben bei jeder Schriftgröße fest: Morgens im Halbschlaf darf niemand danach suchen müssen.
            .safeAreaInset(edge: .bottom) {
                buttons(ringing: ringing, now: now)
                    .padding(.horizontal, Metrics.side)
                    .padding(.top, 10)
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
        .task { await fillRamp() }
        .confirmationDialog(endTitle, isPresented: $confirmEnd, titleVisibility: .visible) {
            Button(T("night.end.up"), action: onStop)
            Button(T("night.end.discard"), role: .destructive, action: onCancel)
            Button(T("night.wake.no"), role: .cancel) {}
        }
    }

    private var endTitle: String {
        engine.currentAlarm.map { T("night.wake.confirm", clock($0)) } ?? T("night.end.title")
    }

    /// Umrisse füllen sich von links nach rechts (0,6 s), danach wird der Kreis zum Haken.
    private func fillRamp() async {
        guard isNew, !reduceMotion, engine.currentAlarm != nil else {
            filled = RampScale.bars
            return
        }
        while filled < RampScale.bars, !Task.isCancelled {
            withAnimation(.easeOut(duration: 0.12)) { filled += 1 }
            try? await Task.sleep(nanoseconds: 30_000_000)
        }
        Haptics.success()
    }

    // MARK: Gestellt

    /// Das Erste, was man nach „Gute Nacht“ wissen will: gestellt, und auf wann.
    private func setPage(alarm: Date, now: Date) -> some View {
        VStack(alignment: .leading, spacing: 0) {
            BigClock(text: clock(now), size: 64, color: Palette.nightInk)
            HStack(alignment: .top, spacing: 12) {
                StateCircle(on: filled >= RampScale.bars, size: 34, fill: Palette.nightAccent, ring: Palette.nightInk)
                    .padding(.top, 5)
                VStack(alignment: .leading, spacing: 4) {
                    Text(T("night.alarm", clock(alarm)))
                        .font(Typo.scaled(38, weight: .semibold, limit: 42)).monospacedDigit().foregroundStyle(Palette.nightInk)
                        .minimumScaleFactor(0.6)
                    Text(T("night.for", alarm.local(.dateTime.weekday(.wide)))).foregroundStyle(Palette.nightMuted)
                }
                .fixedSize(horizontal: false, vertical: true)
            }
            .padding(.top, 36)
            .accessibilityElement(children: .combine)
            .accessibilityAddTraits(.isHeader)
            StepRamp(levels: StepRamp.levels(window: engine.currentWindow), filled: filled,
                     color: Palette.nightAccent, dot: Palette.nightDot)
                .frame(height: 130)
                .padding(.top, 36)
            RampLabels(window: engine.currentWindow,
                       start: clock(AlarmPlan.windowStart(alarm: alarm, windowMinutes: engine.currentWindow)),
                       ink: Palette.nightInk, muted: Palette.nightMuted)
                .padding(.top, 20)
            notices.padding(.top, 28)
        }
    }

    /// Nur, was wirklich gestellt ist. Warnungen, die gerade zutreffen, stehen vor dem Hinweis.
    private var notices: some View {
        VStack(alignment: .leading, spacing: 12) {
            if engine.volumeTooLow, !isShot { warning(T("night.warn.volume")) }
            if engine.playsElsewhere, !isShot { warning(T("night.warn.route")) }
            if engine.safety.checked, engine.safety.isEmpty { warning(T("night.safety.none")) }
            Text(T("evening.tip")).font(Typo.text(17)).foregroundStyle(Palette.nightInk)
                .fixedSize(horizontal: false, vertical: true)
            if let system = engine.safety.system {
                detail(T("safety.system", clock(system)))
            } else if let message = engine.safety.notification {
                detail(T("night.safety.notification", clock(message)))
            }
        }
    }

    private func detail(_ text: String) -> some View {
        Text(text).font(Typo.text(15)).foregroundStyle(Palette.nightMuted).fixedSize(horizontal: false, vertical: true)
    }

    private func warning(_ text: String) -> some View {
        HStack(alignment: .firstTextBaseline, spacing: 10) {
            Image(systemName: "exclamationmark.triangle.fill").foregroundStyle(Palette.nightAccent)
            Text(text).foregroundStyle(Palette.nightInk).fixedSize(horizontal: false, vertical: true)
        }
        .font(Typo.text(17))
    }

    // MARK: Ohne Wecker

    private func freePage(now: Date) -> some View {
        VStack(alignment: .leading, spacing: 0) {
            BigClock(text: clock(now), size: 64, color: Palette.nightInk)
            Text(T("home.without"))
                .font(Typo.title(30)).foregroundStyle(Palette.nightInk)
                .fixedSize(horizontal: false, vertical: true)
                .padding(.top, 36)
                .accessibilityAddTraits(.isHeader)
            Text(T("night.free.detail")).font(Typo.text(17)).foregroundStyle(Palette.nightMuted)
                .fixedSize(horizontal: false, vertical: true)
                .padding(.top, 8)
        }
    }

    // MARK: Es klingelt

    private func ringingPage(alarm: Date, now: Date) -> some View {
        let share = AlarmPlan.progress(at: now, alarm: alarm, windowMinutes: engine.currentWindow)
        let rising = AlarmPlan.isRising(at: now, alarm: alarm, windowMinutes: engine.currentWindow)
        return VStack(alignment: .leading, spacing: 0) {
            BigClock(text: clock(now), color: Palette.nightInk)
            // Auf kleinen iPhones eine kleinere Sonne, damit der Gruß ohne Rollen über den Knöpfen steht.
            ToneSun(share: rising ? share : 1, radius: UIScreen.main.bounds.height < 700 ? 84 : 112)
                .animation(reduceMotion ? nil : .easeOut(duration: 0.4), value: share)
                .padding(.top, 26)
            PageTitleNight(text: T("alarm.backup.title")).padding(.top, 24)
            if rising {
                Text(T("night.rising", clock(alarm))).font(Typo.text(17)).monospacedDigit().foregroundStyle(Palette.nightMuted)
                    .fixedSize(horizontal: false, vertical: true)
                    .padding(.top, 6)
            }
        }
    }

    // MARK: Knöpfe

    @ViewBuilder
    private func buttons(ringing: Bool, now: Date) -> some View {
        if ringing {
            // Viel Abstand, damit man schlaftrunken das Richtige trifft.
            VStack(spacing: 24) {
                Button(T("night.up.off"), action: onStop).buttonStyle(MainButtonStyle(height: 72, size: 21))
                Button(T("night.snooze.until", clock(now.addingTimeInterval(Double(snooze) * 60)))) { engine.snooze(minutes: snooze) }
                    .buttonStyle(QuietButtonStyle(fill: Palette.nightCard, ink: Palette.nightInk))
            }
        } else {
            // Laufende Nacht: zurückhaltend und mit Rückfrage, sonst verschläft man durch einen Fehltipp.
            Button(T(isAwakeLabel(now) ? "night.awake" : "night.off")) {
                brighten()
                confirmEnd = true
            }
            .buttonStyle(QuietButtonStyle(fill: Palette.nightCard, ink: Palette.nightInk))
        }
    }

    private func isAwakeLabel(_ now: Date) -> Bool {
        guard let alarm = engine.currentAlarm else { return true }
        return AlarmPlan.isNearlyMorning(at: now, alarm: alarm, windowMinutes: engine.currentWindow)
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

/// Überschrift auf dem Nachtbildschirm.
struct PageTitleNight: View {
    let text: String

    var body: some View {
        Text(text).font(Typo.scaled(34, weight: .semibold, limit: 40)).foregroundStyle(Palette.nightInk)
            .fixedSize(horizontal: false, vertical: true)
            .accessibilityAddTraits(.isHeader)
    }
}
