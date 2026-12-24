import SwiftUI
import SwiftData
import PhotoCore

/// Startseite „Nacht“: Weckzeit groß, darunter die bedienbare Weckrampe, eine Zeile zur Sicherung, letzte Nacht, „Gute Nacht“.
struct NightHomeView: View {
    let onSleep: () -> Void
    let onOpenNight: (Night) -> Void

    @Query(sort: \Night.bedtime, order: .reverse) private var nights: [Night]
    @AppStorage(AlarmSettings.hourKey) private var hour = 7
    @AppStorage(AlarmSettings.minuteKey) private var minute = 0
    @AppStorage(AlarmSettings.windowKey) private var window = 20
    @AppStorage(AlarmSettings.enabledKey) private var enabled = true
    @State private var showSettings = false

    private var lastNight: Night? { nights.first(where: { $0.wakeTime != nil }) }

    private var alarmMinutes: Binding<Int> {
        Binding(get: { hour * 60 + minute }, set: { hour = $0 / 60; minute = $0 % 60 })
    }

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 0) {
                header
                alarmBlock.padding(.top, 14)
                if enabled {
                    RampEditor(alarmMinutes: alarmMinutes, window: $window)
                        .padding(.top, 14)
                    Text(window > 0 ? T("home.ramp.caption", window) : T("window.off"))
                        .font(Typo.text(15)).foregroundStyle(Palette.muted)
                        .fixedSize(horizontal: false, vertical: true)
                        .padding(.top, 10)
                    SafetyLine().padding(.top, 14)
                    ReminderOffer().padding(.top, 14)
                }
                if let lastNight {
                    lastNightRow(lastNight).padding(.top, 18)
                } else {
                    Text(T("home.empty")).font(Typo.text(15)).foregroundStyle(Palette.muted)
                        .fixedSize(horizontal: false, vertical: true)
                        .padding(.top, 18)
                }
            }
            .padding(.horizontal, Metrics.side)
            .padding(.top, 12)
            .padding(.bottom, 12)
        }
        .scrollBounceBehavior(.basedOnSize)
        .bottomAction {
            Button(T("sleep.button"), action: onSleep).buttonStyle(MainButtonStyle())
        }
        .nachtBackground()
        .sheet(isPresented: $showSettings) { AlarmSettingsSheet() }
        // Nur für Bildschirmfotos: `-shotOpen settings`.
        .onAppear { if UserDefaults.standard.string(forKey: "shotOpen") == "settings" { showSettings = true } }
    }

    private var header: some View {
        PageTitle(T("tab.night"))
    }

    private var alarmBlock: some View {
        Button { showSettings = true } label: {
            VStack(alignment: .leading, spacing: 0) {
                // Jede Minute neu: Nach dem Klingeln und über Mitternacht steht sofort der richtige Tag da.
                TimelineView(.everyMinute) { timeline in
                    Text(enabled ? AlarmPlan.nextAlarm(hour: hour, minute: minute, after: timeline.date).local(.dateTime.weekday(.wide).day().month(.wide))
                         : T("home.alarm.off"))
                        .font(Typo.text(15)).foregroundStyle(Palette.muted)
                }
                Text(SleepMath.clockLabel(minutesOfDay: hour * 60 + minute))
                    .font(Typo.book(88))
                    .monospacedDigit()
                    .foregroundStyle(enabled ? Palette.ink : Palette.quiet)
                    .minimumScaleFactor(0.5)
                    .lineLimit(1)
                if enabled {
                    Text(T("home.rule")).font(Typo.text(15)).foregroundStyle(Palette.ink)
                        .multilineTextAlignment(.leading)
                        .fixedSize(horizontal: false, vertical: true)
                        .padding(.bottom, 4)
                }
                Text(enabled ? T("home.alarm.change") : T("home.alarm.turnOn"))
                    .font(Typo.text(15, bold: true)).foregroundStyle(Palette.link)
            }
            .frame(maxWidth: .infinity, alignment: .leading)
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .accessibilityHint(T("home.alarm.hint"))
    }

    /// Letzte Nacht; ist das Gefühl noch offen, bittet dieselbe Zeile darum.
    private func lastNightRow(_ night: Night) -> some View {
        let open = night.feeling == 0
        return Button { onOpenNight(night) } label: {
            HStack(spacing: 14) {
                if !open { FeelingMark(value: night.feeling, size: 34) }
                VStack(alignment: .leading, spacing: 2) {
                    Text(open ? T("home.open.title") : T("home.last")).font(Typo.text(13)).foregroundStyle(Palette.muted)
                    Text(open ? T("home.open.sub") : T("morning.inbed", night.inBed.map(SleepMath.durationText) ?? "–"))
                        .font(Typo.text(17, bold: true)).foregroundStyle(Palette.ink)
                        .multilineTextAlignment(.leading)
                        .fixedSize(horizontal: false, vertical: true)
                }
                Spacer(minLength: 0)
                Image(systemName: "chevron.right").font(.footnote.weight(.semibold)).foregroundStyle(Palette.muted)
            }
            .nachtCard(padding: 14)
        }
        .buttonStyle(.plain)
    }
}

/// Eine Zeile zur Sicherung: sagt, was erlaubt ist, falls iOS die App nachts beendet. Ohne Uhrzeit, denn gestellt wird erst
/// mit „Gute Nacht“. Tippen fragt nach der Erlaubnis oder erklärt.
struct SafetyLine: View {
    @Environment(\.scenePhase) private var scenePhase
    @Environment(\.dynamicTypeSize) private var typeSize
    @State private var level: SafetyLevel?
    @State private var showFacts = false

    var body: some View {
        Button(action: tap) {
            HStack(spacing: 8) {
                Image(systemName: (level ?? .missing).symbol).foregroundStyle(level?.isWarning == true ? Palette.accent : Palette.muted)
                Text(level?.line ?? " ")
                    .foregroundStyle(Palette.ink)
                    .multilineTextAlignment(.leading)
                    .lineLimit(typeSize.isAccessibilitySize ? nil : 1)
                    .minimumScaleFactor(0.75)
                Spacer(minLength: 4)
                Image(systemName: "chevron.right").foregroundStyle(Palette.muted)
            }
            .font(Typo.text(14))
            .frame(minHeight: 44)
            .contentShape(Rectangle())
            .overlay(alignment: .top) { Rectangle().fill(Palette.line).frame(height: 1) }
            .overlay(alignment: .bottom) { Rectangle().fill(Palette.line).frame(height: 1) }
        }
        .buttonStyle(.plain)
        .task(id: scenePhase) { level = await SafetyLevel.current() }
        .sheet(isPresented: $showFacts, onDismiss: refresh) { AlarmFactsSheet() }
        // Nur für Bildschirmfotos: `-shotOpen facts`.
        .onAppear { if UserDefaults.standard.string(forKey: "shotOpen") == "facts" { showFacts = true } }
    }

    private func refresh() { Task { level = await SafetyLevel.current() } }

    private func tap() {
        guard level == .open else {
            showFacts = true
            return
        }
        Task {
            level = await SafetyLevel.request()
        }
    }
}

/// Stand der Erlaubnisse für die Sicherung.
enum SafetyLevel: Equatable {
    /// System-Wecker erlaubt: klingelt auch stumm und bei beendeter App.
    case system
    /// Nur Mitteilungen erlaubt.
    case notification
    /// Noch nicht gefragt.
    case open
    /// Abgelehnt: nur der Ton der offenen App weckt.
    case missing

    var isWarning: Bool { self == .open || self == .missing }

    var symbol: String {
        switch self {
        case .system: return "alarm"
        case .notification: return "bell"
        case .open, .missing: return "exclamationmark.circle"
        }
    }

    /// Für Seiten vor „Gute Nacht“: nur die Erlaubnis, nie eine Uhrzeit. Was gestellt ist, sagt der Nachtbildschirm.
    var line: String {
        switch self {
        case .system: return T("safety.allowed.system")
        case .notification: return T("safety.allowed.notification")
        case .open: return T("safety.open")
        case .missing: return T("safety.none")
        }
    }

    static func from(system: SystemWake.Permission, notification: Reminders.Promise) -> SafetyLevel {
        if system == .allowed { return .system }
        if system == .open { return .open }
        switch notification {
        case .sure: return .notification
        case .ifAllowed: return .open
        case .none: return .missing
        }
    }

    static func current() async -> SafetyLevel {
        // Bildschirmfotos zeigen den Normalfall nach erteilter Erlaubnis; `-shotSafety none` den abgelehnten.
        if UserDefaults.standard.bool(forKey: "seedDemo") {
            return UserDefaults.standard.string(forKey: "shotSafety") == "none" ? .missing : .system
        }
        return from(system: SystemWake.permission, notification: await Reminders.promise())
    }

    static func request() async -> SafetyLevel {
        if SystemWake.permission == .open { _ = await SystemWake.requestPermission() }
        if await Reminders.promise() == .ifAllowed { await Reminders.requestPermission() }
        return await current()
    }
}
