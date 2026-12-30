import SwiftUI
import PhotoCore

/// Weckzeit wählen. Der eine Knopf stellt den Wecker wirklich, die Nacht beginnt damit noch nicht. Bis dahin ist alles ein Entwurf,
/// Schließen verwirft ihn. Ist schon gestellt, ändert dieselbe Seite die Zeit oder schaltet ihn aus.
struct AlarmPage: View {
    /// Gestellte Weckzeit; `nil` = noch nicht gestellt.
    var running: Date?
    /// Unter dem Weckton steht „Wecker ausschalten“. In einer laufenden Nacht nicht: Dort beendet „Ich bin wach“ beides.
    let canTurnOff: Bool
    /// Nach dem Speichern: Wecker stellen oder umstellen.
    let onSet: (AlarmDraft) -> Void

    @Environment(\.dismiss) private var dismiss
    @Environment(AlarmEngine.self) private var engine
    @Environment(\.dynamicTypeSize) private var typeSize
    @State private var draft: AlarmDraft
    @State private var original: AlarmDraft
    @State private var confirmDiscard = false
    @State private var confirmOff = false
    @State private var path: [Page] = []

    private enum Page: Hashable { case sound }

    init(running: Date? = nil, canTurnOff: Bool = false, onSet: @escaping (AlarmDraft) -> Void) {
        self.running = running
        self.canTurnOff = canTurnOff && running != nil
        self.onSet = onSet
        let draft = running.map { AlarmDraft(.standard, running: $0) } ?? AlarmDraft(.standard)
        _draft = State(initialValue: draft)
        _original = State(initialValue: draft)
    }

    private var isBig: Bool { typeSize.isAccessibilitySize }

    var body: some View {
        NavigationStack(path: $path) {
            // Freier Platz verteilt sich zwischen den Teilen, statt sich über dem Knopf zu sammeln.
            GeometryReader { page in
            ScrollView {
                VStack(alignment: .leading, spacing: 0) {
                    HStack(spacing: 12) {
                        RoundHeadButton(label: T("common.cancel"), action: close)
                        Spacer(minLength: 0)
                        day
                    }
                    .padding(.top, 4)
                    title.padding(.top, isBig ? 10 : 18)
                    Spacer(minLength: isBig ? 4 : 20)
                    TimeWheel(hour: $draft.hour, minute: $draft.minute)
                    Spacer(minLength: isBig ? 4 : 20)
                    LouderEditor(alarmMinutes: draft.minutesOfDay, window: $draft.window)
                    Spacer(minLength: 10)
                    NavigationLink(value: Page.sound) {
                        ListRow(T("settings.sound"), (AlarmSound(rawValue: draft.sound) ?? .bells).title, height: 56)
                    }
                    .buttonStyle(.plain)
                    if canTurnOff { offRow }
                }
                .padding(.horizontal, Metrics.side)
                .padding(.bottom, isBig ? Metrics.softEdge(isBig: true) : 12)
                .frame(minHeight: isBig ? nil : page.size.height, alignment: .top)
            }
            .softBottom(onlyBig: true)
            .shotScroll()
            .scrollBounceBehavior(.basedOnSize)
            }
            // Bei jeder Schriftgröße fest: Es ist der einzige Weg, den Wecker hier zu stellen.
            .safeAreaInset(edge: .bottom, spacing: 0) {
                actions
                    .padding(.horizontal, Metrics.side)
                    .padding(.top, 8)
                    .background(Palette.ground)
            }
            .coversStatusBar()
            .nachtBackground()
            .toolbar(.hidden, for: .navigationBar)
            .navigationDestination(for: Page.self) { _ in SoundPage(draft: $draft) }
        }
        .confirmationDialog(T("alarm.discard.title"), isPresented: $confirmDiscard, titleVisibility: .visible) {
            Button(T("alarm.discard"), role: .destructive) { dismiss() }
            Button(T("alarm.keep"), role: .cancel) {}
        }
        .task { await leaveWhenRinging() }
    }

    /// Bei sehr großer Schrift gedeckelt: Rad, Anstieg und beide Uhrzeiten gehören ganz ins Bild über dem Knopf.
    private var title: some View {
        Text(T("q.wake.title")).font(Typo.scaled(26, weight: .semibold, limit: isBig ? 28 : 34)).foregroundStyle(Palette.ink)
            .fixedSize(horizontal: false, vertical: true)
            .accessibilityAddTraits(.isHeader)
    }

    /// „Morgen, Samstag“: für welchen Tag die Zeit gilt.
    private var day: some View {
        TimelineView(.everyMinute) { timeline in
            let now = ShotClock.now(timeline.date)
            Text(NightHomeView.dayTitle(alarm: draft.alarm(after: now), now: now))
                .font(Typo.text(17)).foregroundStyle(Palette.muted)
                .multilineTextAlignment(.trailing)
                .fixedSize(horizontal: false, vertical: true)
        }
    }

    private var actions: some View {
        Button(T("alarm.set", draft.clock), action: setAlarm).buttonStyle(MainButtonStyle())
    }

    private var offRow: some View {
        Button { confirmOff = true } label: { ListRow(T("night.off"), height: 56, arrow: false) }
            .buttonStyle(.plain)
            .confirmationDialog(offQuestion, isPresented: $confirmOff, titleVisibility: .visible) {
                Button(T("night.off"), role: .destructive, action: turnOff)
                Button(T("common.cancel"), role: .cancel) {}
            }
    }

    private var offQuestion: String {
        let clock = running?.local(date: .omitted, time: .shortened) ?? draft.clock
        return T("night.wake.confirm", clock)
    }

    /// Hat es inzwischen geklingelt oder begann die Nacht, gilt die Frage nicht mehr.
    private func turnOff() {
        if engine.isSet { engine.stop() }
        dismiss()
    }

    /// Erst speichern und stellen, dann schließen: Der Wecker läuft schon, bevor die Seite weg ist.
    private func setAlarm() {
        // Ein Wecker für ein Schläfchen soll morgen nicht als gewohnte Weckzeit dastehen.
        draft.save(keepsTime: draft.becomesHabit(now: ShotClock.now()))
        onSet(draft)
        dismiss()
    }

    private func close() {
        if draft == original { dismiss() } else { confirmDiscard = true }
    }

    /// Beginnt der Ton, während jemand die Zeit ändert, gibt die Seite die Knöpfe zum Ausschalten frei.
    private func leaveWhenRinging() async {
        guard running != nil else { return }
        while !Task.isCancelled {
            if let alarm = engine.currentAlarm,
               AlarmPlan.isRinging(at: ShotClock.now(), alarm: alarm, windowMinutes: engine.currentWindow) {
                dismiss()
                return
            }
            try? await Task.sleep(nanoseconds: 2_000_000_000)
        }
    }
}

/// Unterseite mit Titel und Zurück-Pfeil.
struct SubPage<Content: View>: View {
    let title: String
    @ViewBuilder let content: () -> Content
    @Environment(\.pageGround) private var pageGround

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 0) {
                PageTitle(title).padding(.bottom, 14)
                content()
            }
            .frame(maxWidth: .infinity, alignment: .leading)
            .padding(.horizontal, Metrics.side)
            .padding(.bottom, 28)
        }
        .nachtBackground()
        .navigationBarTitleDisplayMode(.inline)
        .toolbar(.visible, for: .navigationBar)
        .toolbarBackground(pageGround, for: .navigationBar)
    }
}

/// Weckton, Schlummern und Vibrieren. Gehört zum Entwurf der Weckzeit-Seite.
struct SoundPage: View {
    @Binding var draft: AlarmDraft
    @Environment(AlarmEngine.self) private var engine

    /// Schlummern und wie lange es höchstens klingelt.
    private var snoozeText: String {
        let early = draft.window > 0 ? [T("settings.snooze.footer")] : []
        return ([T("settings.snooze.rule")] + early + [T("settings.ring.length", AlarmPlan.ringMinutes)]).joined(separator: " ")
    }

    var body: some View {
        SubPage(title: T("settings.sound")) {
            ForEach(AlarmSound.allCases) { option in
                Button {
                    draft.sound = option.rawValue
                    engine.preview(option)
                } label: { OptionRow(title: option.title, on: draft.sound == option.rawValue) }
                .buttonStyle(.plain)
                .accessibilityHint(T("settings.sound.hint"))
            }
            Toggle(isOn: $draft.vibrate) { Text(T("settings.vibrate")).fixedSize(horizontal: false, vertical: true) }
                .tint(Palette.toggle)
                .toggleFlush()
                .frame(minHeight: 56)
                .overlay(alignment: .top) { Hairline() }
                .padding(.top, 12)
            Stepper(value: $draft.snooze, in: 5...15) {
                VStack(alignment: .leading, spacing: 2) {
                    Text(T("profile.snooze"))
                    Text(T("window.minutes", draft.snooze)).font(Typo.text(16)).monospacedDigit().foregroundStyle(Palette.muted)
                }
            }
            .frame(minHeight: 64)
            .overlay(alignment: .top) { Hairline() }
            Text(snoozeText)
                .font(Typo.text(15)).foregroundStyle(Palette.muted)
                .fixedSize(horizontal: false, vertical: true)
                .padding(.top, 8)
        }
    }
}

/// „So klingelt der Wecker“: der Ton Schritt für Schritt als Sonnen mit immer mehr Ringen, darunter, wann er klingelt und wann nicht. Was die Sicherung kann, hängt an der Erlaubnis;
/// versprochen wird nur, was sie hergibt.
struct AlarmFactsSheet: View {
    @Environment(\.dismiss) private var dismiss
    @Environment(\.openURL) private var openURL
    @Environment(\.scenePhase) private var scenePhase
    @Environment(AlarmEngine.self) private var engine
    @Environment(\.dynamicTypeSize) private var typeSize
    @AppStorage(AlarmSettings.hourKey) private var hour = 7
    @AppStorage(AlarmSettings.minuteKey) private var minute = 0
    @AppStorage(AlarmSettings.windowKey) private var window = 20
    @State private var level: SafetyLevel?
    @State private var testMessage: String?

    /// Gestellte Weckzeit, sonst die aus den Einstellungen (Minuten ab Mitternacht).
    private var alarm: Int { engine.goal.map { SleepMath.minutesOfDay($0) } ?? hour * 60 + minute }

    struct Fact: Identifiable, Equatable {
        let title: String
        var detail: String?
        var id: String { title }
    }

    /// Was ihn nicht stört, was ihn leise macht und was ihn verhindert.
    enum Effect: CaseIterable { case rings, faint, never }

    /// Jeder Fall in genau einer Gruppe. Beendet: nur mit dem System-Wecker klingelt es wirklich. Vor der Antwort von iOS (`nil`) steht dazu
    /// nichts da.
    static func facts(_ effect: Effect, level: SafetyLevel?, backup: String) -> [Fact] {
        let closed = Fact(title: T("facts.closed"), detail: closedDetail(level, backup: backup))
        switch effect {
        case .rings:
            let always = [Fact(title: T("facts.silent")), Fact(title: T("facts.forgot"))]
            return level == .system ? always + [closed] : always
        case .faint:
            return [Fact(title: T("facts.volume")), Fact(title: T("facts.headphones"))]
        case .never:
            let never = [Fact(title: T("facts.unset")), Fact(title: T("facts.off")), Fact(title: T("facts.restart"), detail: T("facts.restart.sub"))]
            return level == nil || level == .system ? never : [closed] + never
        }
    }

    /// Ein Satz unter der Gruppe: was die App nicht sieht und was Mitteilungen nicht können.
    static func note(_ effect: Effect, level: SafetyLevel?) -> String? {
        switch effect {
        case .rings: return nil
        case .faint: return T("facts.volume.sub")
        case .never: return level == .notification ? T("facts.notification.sub") : nil
        }
    }

    static func title(_ effect: Effect) -> String {
        switch effect {
        case .rings: return T("facts.also")
        case .faint: return T("facts.faint")
        case .never: return T("facts.not")
        }
    }

    /// Zeichen vor der Überschrift: Die drei Gruppen unterscheiden sich in Bild und Form, nicht nur in Worten.
    static func symbol(_ effect: Effect) -> String {
        switch effect {
        case .rings: return "bell.fill"
        case .faint: return "speaker.wave.1.fill"
        case .never: return "bell.slash.fill"
        }
    }

    /// Mitteilungen sind erlaubt, der Ersatzwecker aber abgelehnt: Der Weg in die Einstellungen steht dann zusätzlich da.
    static func offersSettings(level: SafetyLevel?, system: SystemWake.Permission) -> Bool { level == .notification && system == .denied }

    private static func closedDetail(_ level: SafetyLevel?, backup: String) -> String {
        switch level {
        case .system: return T("facts.closed.system", backup)
        case .notification: return T("facts.closed.notification")
        default: return T("facts.closed.missing")
        }
    }

    var body: some View {
        let backup = SleepMath.clockLabel(minutesOfDay: alarm + Int(SystemWake.delay / 60))
        ScrollView {
            VStack(alignment: .leading, spacing: 0) {
                RoundHeadButton(label: T("common.done")) { dismiss() }.padding(.top, 4)
                PageTitle(T("facts.title"), size: 28).padding(.top, 14)
                picture.padding(.top, 28)
                ForEach(Effect.allCases, id: \.self) { effect in
                    list(effect, Self.facts(effect, level: level, backup: backup), note: Self.note(effect, level: level)).padding(.top, 30)
                }
                Text(T("facts.once")).font(Typo.text(17)).foregroundStyle(Palette.ink)
                    .fixedSize(horizontal: false, vertical: true)
                    .padding(.top, 20)
                InlineAction { action.padding(.top, 24) }
            }
            .padding(.horizontal, Metrics.side)
            .padding(.bottom, Metrics.softEdge(isBig: typeSize.isAccessibilitySize))
        }
        // Über der Knopfleiste läuft die Liste weich aus, statt mitten in einer Zeile zu enden.
        .softBottom()
        .shotScroll()
        .bottomAction { action }
        .coversStatusBar()
        .nachtBackground()
        .task(id: scenePhase) { level = await SafetyLevel.current() }
    }

    // MARK: Bild

    /// Der Horizont reicht von Rand zu Rand.
    private var picture: some View {
        LoudSteps(alarm: alarm, window: window)
            .background(alignment: .top) { HorizonGlow().frame(height: LoudSteps.height).padding(.horizontal, -Metrics.side) }
            .overlay(alignment: .top) {
                Rectangle().fill(Palette.skyline).frame(height: 2)
                    .padding(.horizontal, -Metrics.side)
                    .padding(.top, LoudSteps.height - 2)
                    .accessibilityHidden(true)
            }
    }

    // MARK: Listen

    /// Je Fall eine Zeile, rechts das Nötigste dazu.
    private func list(_ effect: Effect, _ facts: [Fact], note: String?) -> some View {
        VStack(alignment: .leading, spacing: 0) {
            HStack(spacing: 12) {
                EffectSign(effect: effect)
                PageTitle(Self.title(effect), size: 21)
            }
            .padding(.bottom, 6)
            ForEach(facts) { fact in
                ListRow(title: fact.title, height: 44, arrow: false, line: fact.id != facts.first?.id) {
                    if let detail = fact.detail { Text(detail).font(Typo.text(15)).monospacedDigit() }
                }
                .accessibilityElement(children: .combine)
            }
            if let note {
                Text(note).font(Typo.text(15)).foregroundStyle(Palette.muted)
                    .fixedSize(horizontal: false, vertical: true)
                    .padding(.top, 2)
            }
        }
    }

    /// Fehlt die Erlaubnis, führt der Knopf dorthin; sonst probiert er aus, was wirklich käme.
    private var action: some View {
        VStack(alignment: .leading, spacing: 10) {
            if let testMessage {
                Text(testMessage).font(Typo.text(15)).foregroundStyle(Palette.muted)
                    .fixedSize(horizontal: false, vertical: true)
            }
            if level?.isWarning == true {
                Button(T(level == .open ? "facts.allow" : "facts.settings")) {
                    if level == .open {
                        Task { level = await SafetyLevel.request() }
                    } else {
                        openSettings()
                    }
                }
                .buttonStyle(MainButtonStyle())
            } else {
                Button(T(level == .notification ? "facts.test.note" : "facts.test")) {
                    Task { testMessage = await AlarmEngine.testBackup() ? T("facts.test.running") : T("facts.test.denied") }
                }
                .buttonStyle(QuietButtonStyle())
                if Self.offersSettings(level: level, system: SystemWake.permission) {
                    Button(T("facts.settings"), action: openSettings).buttonStyle(TextButtonStyle())
                }
            }
        }
    }

    private func openSettings() {
        if let url = URL(string: UIApplication.openSettingsURLString) { openURL(url) }
    }
}

/// Zeichen einer Gruppe auf „So klingelt der Wecker“: voll gefüllt klingelt, blasse Fläche kaum zu hören, nur ein Ring klingelt nicht.
struct EffectSign: View {
    let effect: AlarmFactsSheet.Effect
    @Environment(\.dynamicTypeSize) private var typeSize

    var body: some View {
        let size: CGFloat = typeSize.isAccessibilitySize ? 44 : 34
        ZStack {
            switch effect {
            case .rings: Circle().fill(Palette.pick)
            case .faint: Circle().fill(Palette.card)
            case .never: Circle().strokeBorder(Palette.horizon, lineWidth: 1.7)
            }
            Image(systemName: AlarmFactsSheet.symbol(effect)).font(.system(size: size * 0.44, weight: .semibold))
                .foregroundStyle(effect == .rings ? Palette.onPick : Palette.ink)
        }
        .frame(width: size, height: size)
        .accessibilityHidden(true)
    }
}
