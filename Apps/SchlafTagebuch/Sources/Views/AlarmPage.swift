import SwiftUI
import PhotoCore

/// Weckzeit wählen. Der Hauptknopf stellt den Wecker wirklich; „Nur Zeit speichern“ sagt dazu, dass er aus bleibt. Bis dahin ist alles
/// ein Entwurf, Schließen verwirft ihn. In der laufenden Nacht ändert dieselbe Seite die gestellte Zeit.
struct AlarmPage: View {
    /// Gestellte Weckzeit der laufenden Nacht; `nil` = es läuft noch keine.
    var running: Date?
    /// Nach dem Speichern: Wecker stellen.
    let onSet: (AlarmDraft) -> Void

    @Environment(\.dismiss) private var dismiss
    @Environment(AlarmEngine.self) private var engine
    @Environment(\.dynamicTypeSize) private var typeSize
    @State private var draft: AlarmDraft
    @State private var original: AlarmDraft
    @State private var confirmDiscard = false
    @State private var path: [Page] = []

    private enum Page: Hashable { case sound }

    init(running: Date? = nil, onSet: @escaping (AlarmDraft) -> Void) {
        self.running = running
        self.onSet = onSet
        let draft = running.map { AlarmDraft(.standard, running: $0) } ?? AlarmDraft(.standard)
        _draft = State(initialValue: draft)
        _original = State(initialValue: draft)
    }

    private var isBig: Bool { typeSize.isAccessibilitySize }

    var body: some View {
        NavigationStack(path: $path) {
            ScrollView {
                VStack(alignment: .leading, spacing: 0) {
                    RoundHeadButton(label: T("common.cancel"), action: close).padding(.top, 4)
                    PageTitle(T("q.wake.title"), size: 27).padding(.top, 10)
                    day
                    TimeWheel(hour: $draft.hour, minute: $draft.minute).padding(.top, 4)
                    LouderEditor(alarmMinutes: draft.minutesOfDay, window: $draft.window).padding(.top, 8)
                    NavigationLink(value: Page.sound) {
                        ListRow(T("settings.sound"), (AlarmSound(rawValue: draft.sound) ?? .bells).title, height: 52)
                    }
                    .buttonStyle(.plain)
                    .padding(.top, 10)
                    InlineAction { actions.padding(.top, 16) }
                }
                .padding(.horizontal, Metrics.side)
                .padding(.bottom, 12)
            }
            .shotScroll()
            .scrollBounceBehavior(.basedOnSize)
            .safeAreaInset(edge: .bottom, spacing: 0) {
                if !isBig {
                    actions
                        .padding(.horizontal, Metrics.side)
                        .padding(.top, 8)
                        .background(Palette.ground)
                }
            }
            .coversStatusBar()
            .nachtBackground()
            .toolbar(.hidden, for: .navigationBar)
            .navigationDestination(for: Page.self) { _ in SoundPage(draft: $draft) }
        }
        .confirmationDialog(T("alarm.discard.title"), isPresented: $confirmDiscard, titleVisibility: .visible) {
            if running == nil { Button(T("alarm.save.only"), action: saveOnly) }
            Button(T("alarm.discard"), role: .destructive) { dismiss() }
            Button(T("alarm.keep"), role: .cancel) {}
        }
        .task { await leaveWhenRinging() }
    }

    /// „Morgen, Samstag“: für welchen Tag die Zeit gilt.
    private var day: some View {
        TimelineView(.everyMinute) { timeline in
            let now = ShotClock.now(timeline.date)
            Text(NightHomeView.dayTitle(alarm: draft.alarm(after: now), now: now))
                .font(Typo.text(17)).foregroundStyle(Palette.muted)
                .fixedSize(horizontal: false, vertical: true)
        }
    }

    private var actions: some View {
        VStack(spacing: 6) {
            Button(action: setAlarm) {
                if running == nil {
                    TwoLineLabel(title: T("alarm.set", draft.clock), detail: T("alarm.set.sub"))
                } else {
                    Text(T("alarm.set", draft.clock))
                }
            }
            .buttonStyle(MainButtonStyle(height: 64, size: 19))
            if running == nil {
                Button(action: saveOnly) {
                    VStack(spacing: 1) {
                        Text(T("alarm.save.only"))
                        Text(T("alarm.save.only.sub")).font(Typo.scaled(13, weight: .regular, limit: 24)).foregroundStyle(Palette.muted)
                    }
                    .fixedSize(horizontal: false, vertical: true)
                }
                .buttonStyle(TextButtonStyle())
            }
        }
    }

    /// Erst speichern und stellen, dann schließen: Der Wecker läuft schon, bevor die Seite weg ist.
    private func setAlarm() {
        draft.save()
        onSet(draft)
        dismiss()
    }

    private func saveOnly() {
        draft.save()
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

    private var snoozeText: String {
        draft.window > 0 ? T("settings.snooze.rule") + " " + T("settings.snooze.footer") : T("settings.snooze.rule")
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

/// „So klingelt der Wecker“: was in welchem Fall passiert, ohne Beschönigung, und eine Probe der Sicherung.
struct AlarmFactsSheet: View {
    @Environment(\.dismiss) private var dismiss
    @Environment(\.openURL) private var openURL
    @Environment(\.scenePhase) private var scenePhase
    @State private var level: SafetyLevel?
    @State private var testMessage: String?

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 0) {
                SheetHeader(title: T("facts.title")) { dismiss() }.padding(.bottom, 10)
                fact(T("facts.start.title"), T("facts.start.body"))
                fact(T("facts.open.title"), T("facts.open.body"))
                fact(T("facts.closed.title"), closedBody)
                fact(T("facts.silent.title"), level == .system ? T("facts.silent.body.system") : T("facts.silent.body"))
                fact(T("facts.volume.title"), T("facts.volume.body"))
                fact(T("facts.off.title"), T("facts.off.body"))
                if level?.isWarning == true {
                    Button(T(level == .open ? "facts.allow" : "facts.settings")) {
                        if level == .open {
                            Task { level = await SafetyLevel.request() }
                        } else if let url = URL(string: UIApplication.openSettingsURLString) {
                            openURL(url)
                        }
                    }
                    .buttonStyle(MainButtonStyle())
                    .padding(.top, 20)
                } else {
                    Button(T("facts.test")) {
                        Task { testMessage = await AlarmEngine.testBackup() ? T("facts.test.running") : T("facts.test.denied") }
                    }
                    .buttonStyle(QuietButtonStyle())
                    .padding(.top, 20)
                }
                if let testMessage {
                    Text(testMessage).font(Typo.text(15)).foregroundStyle(Palette.muted)
                        .fixedSize(horizontal: false, vertical: true)
                        .padding(.top, 12)
                }
            }
            .padding(.horizontal, Metrics.side)
            .padding(.vertical, 20)
        }
        .nachtBackground()
        .nachtSheet()
        .task(id: scenePhase) { level = await SafetyLevel.current() }
    }

    private var closedBody: String {
        switch level {
        case .system: return T("facts.closed.system")
        case .notification: return T("facts.closed.notification")
        case .open: return T("facts.closed.open")
        default: return T("facts.closed.none")
        }
    }

    private func fact(_ title: String, _ body: String) -> some View {
        VStack(alignment: .leading, spacing: 4) {
            Text(title).font(Typo.text(17, bold: true)).foregroundStyle(Palette.ink)
            Text(body).font(Typo.text(15)).foregroundStyle(Palette.muted)
        }
        .fixedSize(horizontal: false, vertical: true)
        .padding(.vertical, 12)
        .frame(maxWidth: .infinity, alignment: .leading)
        .overlay(alignment: .bottom) { Hairline() }
    }
}
