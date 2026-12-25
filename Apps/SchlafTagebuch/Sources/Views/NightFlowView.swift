import SwiftUI
import SwiftData
import PhotoCore

/// Eine laufende Nacht: Nachtbildschirm (dunkel, Weckzeit, Wecker) → Wecker aus → Morgen-Eintrag. Der Wecker läuft schon, wenn diese
/// Ansicht erscheint (`NightStart`).
struct NightFlowView: View {
    let night: Night
    /// Gerade mit „Gute Nacht“ begonnen; sonst läuft die Nacht nach einem Neustart der App weiter.
    let isNew: Bool
    let onFinish: (Night?) -> Void

    @Environment(\.modelContext) private var context
    @Environment(AlarmEngine.self) private var engine
    @Environment(\.colorScheme) private var colorScheme
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @AppStorage(AlarmSettings.snoozeKey) private var snooze = 9
    @State private var isChanging = false
    /// Gestellte Weckzeit als Kopie: Die Nacht selbst kann beim Verwerfen schon gelöscht sein, während die Ansicht noch schließt.
    @State private var alarmTime: Date?

    init(night: Night, isNew: Bool, onFinish: @escaping (Night?) -> Void) {
        self.night = night
        self.isNew = isNew
        self.onFinish = onFinish
        _alarmTime = State(initialValue: night.alarmTime)
    }

    var body: some View {
        NightScreen(alarmTime: alarmTime, snooze: snooze, isNew: isNew,
                    startsLight: isNew && colorScheme == .light && !reduceMotion,
                    onChange: { isChanging = true }, onStop: { finish() }, onCancel: cancel)
            .fullScreenCover(isPresented: $isChanging) {
                AlarmPage(running: engine.currentAlarm) { draft in
                    NightStart.change(night, to: draft, in: context, engine: engine)
                    alarmTime = night.alarmTime
                }
                .preferredColorScheme(.dark)
            }
            .onAppear {
                if !engine.isRunning {
                    engine.resume(NightState.load() ?? NightState(startedAt: night.bedtime, alarm: night.alarmTime, window: 0))
                }
                UIApplication.shared.isIdleTimerDisabled = engine.currentAlarm != nil
            }
            .onReceive(NotificationCenter.default.publisher(for: AlarmEngine.stoppedBySystem)) { note in
                finish(at: note.object as? Date ?? .now)
            }
    }

    private func finish(at wake: Date = .now) {
        engine.stop()
        UIApplication.shared.isIdleTimerDisabled = false
        night.wakeTime = wake
        try? context.save()
        onFinish(night)
    }

    private func cancel() {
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

/// Nachtbildschirm, aufgebaut wie die Startseite: gleiche Plätze für Tag, Weckzeit und Horizont. Die Sonne sinkt, dann steht der Haken da.
/// Nach 20 Sekunden bleibt nur das Nötigste, matt. Klingelt es, steigt die Sonne mit dem Ton.
struct NightScreen: View {
    /// Die gestellte Weckzeit, ohne Schlummern.
    let alarmTime: Date?
    let snooze: Int
    let isNew: Bool
    let onChange: () -> Void
    let onStop: () -> Void
    let onCancel: () -> Void

    init(alarmTime: Date?, snooze: Int, isNew: Bool, startsLight: Bool,
         onChange: @escaping () -> Void, onStop: @escaping () -> Void, onCancel: @escaping () -> Void) {
        self.alarmTime = alarmTime
        self.snooze = snooze
        self.isNew = isNew
        self.onChange = onChange
        self.onStop = onStop
        self.onCancel = onCancel
        _isDark = State(initialValue: !startsLight)
        _isSunk = State(initialValue: !isNew)
        _isSet = State(initialValue: !isNew)
        _dimmed = State(initialValue: UserDefaults.standard.string(forKey: "shotOpen") == "nightDim")
    }

    @Environment(AlarmEngine.self) private var engine
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @Environment(\.accessibilityVoiceOverEnabled) private var voiceOver
    @Environment(\.dynamicTypeSize) private var typeSize
    @State private var dimmed: Bool
    @State private var dimTask: Task<Void, Never>?
    @State private var confirmEnd = false
    @State private var isDark: Bool
    /// Die Sonne ist untergegangen.
    @State private var isSunk: Bool
    /// Haken und „Wecker gestellt“ stehen da, erst wenn die Nacht wirklich läuft.
    @State private var isSet: Bool

    // Vor dem Dunkelwerden die Farben der hellen Startseite; feste Werte, damit sie weich ineinander übergehen.
    private var ground: Color { isDark ? Palette.night : Palette.dayGround }
    private var ink: Color { isDark ? Palette.nightInk : Palette.dayInk }
    private var muted: Color { isDark ? Palette.nightMuted : Palette.dayMuted }
    private var clockInk: Color { isDark ? Palette.nightInk : Palette.dayHorizon }
    private var card: Color { isDark ? Palette.nightCard : Palette.dayCard }

    private var isBig: Bool { typeSize.isAccessibilitySize }
    private var isShot: Bool { UserDefaults.standard.bool(forKey: "seedDemo") }

    private func isRinging(_ now: Date) -> Bool {
        guard let alarm = engine.currentAlarm else { return false }
        if case .ringing = engine.state { return true }
        return AlarmPlan.isRinging(at: now, alarm: alarm, windowMinutes: engine.currentWindow)
    }

    private func clock(_ date: Date) -> String { date.local(date: .omitted, time: .shortened) }

    /// Nach der gestellten Weckzeit gibt es nichts mehr zu ändern: Eine frühere Uhrzeit hieße sonst „morgen“.
    static func canChange(alarmTime: Date?, now: Date) -> Bool { alarmTime.map { now < $0 } ?? false }

    var body: some View {
        TimelineView(.periodic(from: .now, by: 1)) { timeline in
            let now = ShotClock.now(timeline.date)
            let ringing = isRinging(now)
            Group {
                if ringing, let alarm = engine.currentAlarm {
                    ringingPage(alarm: alarm, now: now)
                } else if dimmed {
                    dimmedPage(now: now)
                } else if let alarm = engine.currentAlarm {
                    setPage(alarm: alarm, now: now)
                } else {
                    freePage(now: now)
                }
            }
            .coversStatusBar(ground)
            .background(ground.ignoresSafeArea())
            .contentShape(Rectangle())
            .onTapGesture { brighten() }
        }
        .background(ground.ignoresSafeArea())
        .statusBarHidden(dimmed)
        .preferredColorScheme(isDark ? .dark : nil)
        .onAppear { if !dimmed { brighten() } }
        .onDisappear { dimTask?.cancel() }
        .task { await nightfall() }
        .confirmationDialog(endTitle, isPresented: $confirmEnd, titleVisibility: .visible) {
            Button(T("night.end.up"), action: onStop)
            Button(T("night.end.discard"), role: .destructive, action: onCancel)
            Button(T("night.wake.no"), role: .cancel) {}
        }
    }

    private var endTitle: String {
        engine.currentAlarm.map { T("night.wake.confirm", clock($0)) } ?? T("night.end.title")
    }

    /// Die Startseite wird zur Nacht: Die Sonne sinkt, die Fläche wird dunkel, dann kommt der Haken.
    private func nightfall() async {
        guard isNew, !isSet else { return }
        guard !reduceMotion else {
            isDark = true
            isSunk = true
            isSet = true
            Haptics.success()
            return
        }
        // Ein Bild lang die Farben der Startseite, damit der Übergang sichtbar beginnt.
        try? await Task.sleep(nanoseconds: 60_000_000)
        withAnimation(.easeInOut(duration: 0.8)) {
            isDark = true
            isSunk = true
        }
        try? await Task.sleep(nanoseconds: 700_000_000)
        guard engine.isRunning else { return }
        withAnimation(.easeOut(duration: 0.25)) { isSet = true }
        if engine.currentAlarm != nil { Haptics.success() }
    }

    // MARK: Gerüst

    /// Inhalt oben, Horizont immer an derselben Stelle, darunter die Knöpfe. Sie bleiben bei jeder Schriftgröße fest: Morgens im Halbschlaf
    /// darf niemand danach suchen müssen.
    private func page<Content: View, Picture: View, Actions: View>(
        @ViewBuilder content: () -> Content,
        @ViewBuilder scene: @escaping (_ size: CGSize) -> Picture,
        @ViewBuilder actions: () -> Actions
    ) -> some View {
        let main = content()
        return VStack(spacing: 0) {
            GeometryReader { proxy in
                ScrollView {
                    ZStack(alignment: .bottom) {
                        if !isBig { scene(proxy.size) }
                        main
                            .padding(.horizontal, Metrics.side)
                            .padding(.top, 4)
                            .padding(.bottom, 16)
                            .frame(maxWidth: .infinity, minHeight: proxy.size.height, alignment: .topLeading)
                    }
                }
                .scrollBounceBehavior(.basedOnSize)
            }
            actions()
                .padding(.horizontal, Metrics.side)
                .padding(.bottom, isBig ? 12 : 0)
                .frame(maxWidth: .infinity, minHeight: isBig ? 0 : Metrics.belowHorizon, alignment: .top)
        }
    }

    // MARK: Gestellt

    /// Gleiche Plätze wie auf der Startseite: Tag, Weckzeit, Zustand; darunter, worauf es ankommt.
    private func setPage(alarm: Date, now: Date) -> some View {
        let day = NightHomeView.dayTitle(alarm: alarm, now: now)
        return page {
            VStack(alignment: .leading, spacing: 0) {
                HStack(alignment: .center, spacing: 12) {
                    Text(day).font(Typo.scaled(21, weight: .semibold, limit: 34)).foregroundStyle(ink)
                        .fixedSize(horizontal: false, vertical: true)
                        .accessibilityHidden(true)
                    Spacer(minLength: 0)
                    if Self.canChange(alarmTime: alarmTime, now: now) {
                        Button(action: onChange) { PillLabel(text: T("morning.times.hint"), fill: card, ink: ink).fixedSize() }
                            .buttonStyle(.plain)
                            .accessibilityLabel(T("home.alarm.change"))
                    }
                }
                .frame(minHeight: 44)
                BigClock(text: clock(alarm), color: clockInk).padding(.top, 6).accessibilityHidden(true)
                ZStack(alignment: .leading) {
                    Text(T("home.unset")).font(Typo.scaled(28, weight: .semibold, limit: 36)).foregroundStyle(ink)
                        .opacity(isSet ? 0 : 1)
                        .accessibilityHidden(true)
                    HStack(spacing: 12) {
                        StateCircle(on: true, size: 32, fill: Palette.nightAccent)
                        Text(T("night.set")).font(Typo.scaled(28, weight: .semibold, limit: 36)).foregroundStyle(ink)
                    }
                    .opacity(isSet ? 1 : 0)
                    .accessibilityElement(children: .ignore)
                    .accessibilityLabel([T("night.set"), day, clock(alarm)].joined(separator: ", "))
                    .accessibilityAddTraits(.isHeader)
                }
                .fixedSize(horizontal: false, vertical: true)
                .padding(.top, 14)
                details(alarm: alarm).opacity(isSet ? 1 : 0)
            }
        } scene: { size in
            let radius = Metrics.sunRadius(width: size.width, above: size.height)
            SunScene(visible: isSunk ? 0.055 : NightHomeView.sunVisible, radius: radius, glow: isSunk ? 0.5 : 0,
                     top: isSunk ? Color(hex: 0xFFC766) : Palette.sunTop, line: ink, height: radius * 1.9)
        } actions: {
            offButton(now).padding(.top, 32)
        }
    }

    private func details(alarm: Date) -> some View {
        let window = engine.currentWindow
        let times = window > 0
            ? T("night.quiet.loud", clock(AlarmPlan.windowStart(alarm: alarm, windowMinutes: window)), clock(alarm))
            : T("night.loud", clock(alarm))
        return VStack(alignment: .leading, spacing: 0) {
            Text(times).font(Typo.scaled(20, weight: .regular, limit: 34)).monospacedDigit().foregroundStyle(ink).padding(.top, 10)
            warnings.padding(.top, 20)
            // Davon hängt das Wecken ab: eine eigene, deutliche Zeile.
            Text(T("night.keep")).font(Typo.text(17, bold: true)).foregroundStyle(ink).padding(.top, 20)
            Text(Self.backup(engine.safety) ?? T("night.charge")).font(Typo.text(16)).monospacedDigit().foregroundStyle(muted).padding(.top, 8)
        }
        .fixedSize(horizontal: false, vertical: true)
    }

    /// Laden und wer sonst weckt. Den Ersatz nennt der Satz nur, wenn iOS ihn wirklich angenommen hat, sonst `nil`.
    static func backup(_ safety: AlarmEngine.Safety) -> String? {
        func clock(_ date: Date) -> String { date.local(date: .omitted, time: .shortened) }
        if let system = safety.system { return T("night.backup.system", clock(system)) }
        return safety.notification.map { T("night.backup.notification", clock($0)) }
    }

    /// Nur was gerade zutrifft.
    private var warnings: some View {
        VStack(alignment: .leading, spacing: 10) {
            if engine.volumeTooLow, !isShot { warning(T("night.warn.volume")) }
            if engine.playsElsewhere, !isShot { warning(T("night.warn.route")) }
            if engine.safety.checked, engine.safety.isEmpty { warning(T("night.safety.none")) }
        }
    }

    private func warning(_ text: String) -> some View {
        HStack(alignment: .firstTextBaseline, spacing: 10) {
            Image(systemName: "exclamationmark.triangle.fill").foregroundStyle(dimmed ? Palette.nightDimAccent : Palette.nightAccent)
            Text(text).foregroundStyle(dimmed ? Palette.nightDim : ink).fixedSize(horizontal: false, vertical: true)
        }
        .font(Typo.text(17))
    }

    // MARK: Mitten in der Nacht

    /// Nach 20 Sekunden ohne Berührung: die jetzige Uhrzeit und ob der Wecker steht. Feste matte Farben, damit es lesbar bleibt.
    private func dimmedPage(now: Date) -> some View {
        page {
            VStack(alignment: .leading, spacing: 0) {
                Text(T("night.now")).font(Typo.scaled(21, weight: .semibold, limit: 34)).frame(minHeight: 44)
                BigClock(text: clock(now), size: 96, color: Palette.nightDim).padding(.top, 6)
                HStack(spacing: 12) {
                    if engine.currentAlarm != nil { StateCircle(on: true, size: 32, fill: Palette.nightDimAccent, mark: Palette.night) }
                    Text(engine.currentAlarm.map { T("night.alarm.at", clock($0)) } ?? T("home.without"))
                        .font(Typo.scaled(28, weight: .semibold, limit: 36)).monospacedDigit()
                        .fixedSize(horizontal: false, vertical: true)
                }
                .padding(.top, 14)
                warnings.padding(.top, 20)
            }
            .foregroundStyle(Palette.nightDim)
        } scene: { size in
            Rectangle().fill(Palette.nightDimLine).frame(width: size.width, height: 2)
        } actions: {
            if isAwakeLabel(now) {
                offButton(now).padding(.top, 32)
            } else {
                Text(T("night.tap")).font(Typo.text(17)).foregroundStyle(Palette.nightDim)
                    .multilineTextAlignment(.center)
                    .frame(maxWidth: .infinity, minHeight: 56)
                    .padding(.top, 32)
            }
        }
    }

    // MARK: Ohne Wecker

    private func freePage(now: Date) -> some View {
        page {
            VStack(alignment: .leading, spacing: 0) {
                Text(now.local(.dateTime.weekday(.wide).day().month(.wide)))
                    .font(Typo.text(17)).foregroundStyle(muted)
                    .frame(minHeight: 44)
                BigClock(text: clock(now), size: 96, color: ink).padding(.top, 6)
                Text(T("home.without"))
                    .font(Typo.scaled(28, weight: .semibold, limit: 36)).foregroundStyle(ink)
                    .padding(.top, 24)
                    .accessibilityAddTraits(.isHeader)
                Text(T("night.free.detail")).font(Typo.text(17)).foregroundStyle(muted)
                    .padding(.top, 8)
            }
            .fixedSize(horizontal: false, vertical: true)
        } scene: { size in
            let radius = Metrics.sunRadius(width: size.width, above: size.height)
            SunScene(visible: isSunk ? 0 : NightHomeView.sunVisible, radius: radius, line: ink, height: radius * 1.9)
        } actions: {
            offButton(now).padding(.top, 32)
        }
    }

    // MARK: Es klingelt

    private func ringingPage(alarm: Date, now: Date) -> some View {
        let window = engine.currentWindow
        let rising = AlarmPlan.isRising(at: now, alarm: alarm, windowMinutes: window)
        let share = rising ? AlarmPlan.progress(at: now, alarm: alarm, windowMinutes: window) : 1
        return page {
            VStack(alignment: .leading, spacing: 0) {
                BigClock(text: clock(now), color: Palette.nightInk).padding(.top, 14)
                Text(T("alarm.backup.title")).font(Typo.scaled(28, weight: .semibold, limit: 40)).foregroundStyle(Palette.nightInk)
                    .padding(.top, 14)
                    .accessibilityAddTraits(.isHeader)
                if rising {
                    Text(T("night.rising", clock(alarm))).font(Typo.text(18)).monospacedDigit().foregroundStyle(Palette.nightMuted)
                        .padding(.top, 4)
                }
            }
            .fixedSize(horizontal: false, vertical: true)
        } scene: { size in
            let radius = min(84, max(48, (size.height - 230) / 3.4))
            SunScene(visible: SunScene.risen(share: share), radius: radius, rings: SunScene.rings(share: share), glow: 0.3,
                     top: Color(hex: 0xFFC04F), line: Palette.nightInk, height: radius * 3.4)
                .animation(reduceMotion ? nil : .easeOut(duration: 0.6), value: share)
        } actions: {
            ringingButtons(alarm: alarm, now: now)
        }
    }

    /// Viel Abstand, damit man schlaftrunken das Richtige trifft.
    private func ringingButtons(alarm: Date, now: Date) -> some View {
        let next = AlarmPlan.snoozeEnd(now: now, minutes: snooze, alarm: alarm)
        let title = T("night.snooze.until", clock(next))
        return VStack(spacing: 24) {
            Button(T("night.up.off"), action: onStop)
                .buttonStyle(MainButtonStyle(height: 70, size: 21, fill: Palette.nightInk, ink: Color(hex: 0x111418)))
            Button { engine.snooze(minutes: snooze) } label: {
                // Der Ersatzwecker zieht mit um; genannt wird er nur, wenn es ihn gibt.
                if engine.safety.system != nil, let backup = SystemWake.time(for: next) {
                    TwoLineLabel(title: title, detail: T("night.snooze.backup", clock(backup)))
                } else {
                    Text(title)
                }
            }
            .buttonStyle(QuietButtonStyle(fill: Palette.nightCard, ink: Palette.nightInk))
        }
        .padding(.top, 8)
    }

    // MARK: Knöpfe

    /// Laufende Nacht: zurückhaltend und mit Rückfrage, sonst verschläft man durch einen Fehltipp.
    private func offButton(_ now: Date) -> some View {
        Button(T(isAwakeLabel(now) ? "night.awake" : "night.off")) {
            brighten()
            confirmEnd = true
        }
        .buttonStyle(QuietButtonStyle(fill: card, ink: dimmed ? Palette.nightMuted : ink))
    }

    private func isAwakeLabel(_ now: Date) -> Bool {
        guard let alarm = engine.currentAlarm else { return true }
        return AlarmPlan.isNearlyMorning(at: now, alarm: alarm, windowMinutes: engine.currentWindow)
    }

    private func brighten() {
        withAnimation(.easeInOut(duration: 0.3)) { dimmed = false }
        dimTask?.cancel()
        // Mit VoiceOver bleibt alles stehen, sonst verschwänden Knöpfe unter dem Finger.
        guard !voiceOver else { return }
        dimTask = Task {
            try? await Task.sleep(nanoseconds: 20_000_000_000)
            if !Task.isCancelled { withAnimation(.easeInOut(duration: 0.8)) { dimmed = true } }
        }
    }
}
