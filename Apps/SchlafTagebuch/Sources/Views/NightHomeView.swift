import SwiftUI
import SwiftData
import PhotoCore

/// Startseite „Nacht“: Zuerst steht da, dass der Wecker noch nicht gestellt ist. Weckzeit und Rampe sind nur umrandet, also
/// geplant. Ein Tipp auf „Gute Nacht“ stellt ihn, und erst der Nachtbildschirm zeigt gefüllte Striche.
struct NightHomeView: View {
    let onSleep: () -> Void
    let onOpenNight: (Night) -> Void

    @Query(sort: \Night.bedtime, order: .reverse) private var nights: [Night]
    @AppStorage(AlarmSettings.hourKey) private var hour = 7
    @AppStorage(AlarmSettings.minuteKey) private var minute = 0
    @AppStorage(AlarmSettings.windowKey) private var window = 20
    @AppStorage(AlarmSettings.enabledKey) private var enabled = true
    @AppStorage(AlarmSettings.eveningKey) private var evening = ""
    @State private var sheet: HomeSheet?

    enum HomeSheet: String, Identifiable {
        case settings, evening, facts
        var id: String { rawValue }
    }

    private var lastNight: Night? { nights.first(where: { $0.wakeTime != nil }) }
    private var clock: String { SleepMath.clockLabel(minutesOfDay: hour * 60 + minute) }

    private var alarmMinutes: Binding<Int> {
        Binding(get: { hour * 60 + minute }, set: { hour = $0 / 60; minute = $0 % 60 })
    }

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 0) {
                PageTitle(enabled ? T("home.unset") : T("home.alarm.off"))
                alarmBlock.padding(.top, 10)
                if enabled {
                    RampEditor(alarmMinutes: alarmMinutes, window: $window)
                        .padding(.top, 18)
                    Text(window > 0 ? T("home.ramp.caption", window) : T("window.off"))
                        .font(Typo.text(15)).foregroundStyle(Palette.muted)
                        .fixedSize(horizontal: false, vertical: true)
                        .padding(.top, 8)
                }
                VStack(alignment: .leading, spacing: 0) {
                    if enabled { SafetyLine() }
                    eveningRow
                    lastNightRow
                }
                .padding(.top, 22)
                if enabled { ReminderOffer().padding(.top, 8) }
            }
            .padding(.horizontal, Metrics.side)
            .padding(.top, 12)
            .padding(.bottom, 12)
        }
        .scrollBounceBehavior(.basedOnSize)
        .bottomAction {
            Button(action: onSleep) {
                TwoLineLabel(title: T("sleep.button"), detail: enabled ? T("home.button.sub", clock) : T("night.noalarm"))
            }
            .buttonStyle(MainButtonStyle())
        }
        .nachtBackground()
        .sheet(item: $sheet) { item in
            switch item {
            case .settings: AlarmSettingsSheet()
            case .evening: EveningSheet()
            case .facts: AlarmFactsSheet()
            }
        }
        // Nur für Bildschirmfotos: `-shotOpen settings|evening|facts`.
        .onAppear { sheet = UserDefaults.standard.string(forKey: "shotOpen").flatMap { HomeSheet(rawValue: $0) } }
    }

    private var alarmBlock: some View {
        Button { sheet = .settings } label: {
            VStack(alignment: .leading, spacing: 0) {
                if enabled {
                    // Jede Minute neu: Nach dem Klingeln und über Mitternacht steht sofort der richtige Tag da.
                    TimelineView(.everyMinute) { timeline in
                        Text(T("home.planned", AlarmPlan.nextAlarm(hour: hour, minute: minute, after: timeline.date)
                            .local(.dateTime.weekday(.wide).day().month(.wide))))
                            .font(Typo.text(15)).foregroundStyle(Palette.muted)
                            .multilineTextAlignment(.leading)
                            .fixedSize(horizontal: false, vertical: true)
                    }
                    ViewThatFits(in: .horizontal) {
                        HStack(alignment: .lastTextBaseline, spacing: 12) {
                            plannedTime
                            Spacer(minLength: 0)
                            link(T("morning.times.hint")).fixedSize()
                        }
                        VStack(alignment: .leading, spacing: 0) {
                            plannedTime
                            link(T("morning.times.hint"))
                        }
                    }
                } else {
                    link(T("home.alarm.turnOn"))
                }
            }
            .frame(maxWidth: .infinity, minHeight: 44, alignment: .leading)
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .accessibilityHint(T("home.alarm.hint"))
    }

    /// Bewusst kleiner und gedämpft: Es ist ein Plan, kein gestellter Wecker.
    private var plannedTime: some View {
        Text(clock)
            .font(Typo.book(56)).monospacedDigit().foregroundStyle(Palette.muted)
            .lineLimit(1).fixedSize()
            .padding(.leading, -3)
    }

    private func link(_ text: String) -> some View {
        Text(text).font(Typo.text(15, bold: true)).foregroundStyle(Palette.link)
    }

    /// Abend-Notizen sind freiwillig und halten das Stellen nicht auf.
    private var eveningRow: some View {
        let notes = EveningDraft.notes(from: evening).map(\.title).joined(separator: ", ")
        return Button { sheet = .evening } label: {
            line {
                Text(T("evening.row")).font(Typo.text(17)).foregroundStyle(Palette.ink).fixedSize()
                Spacer(minLength: 12)
                link(notes.isEmpty ? T("evening.add") : notes).multilineTextAlignment(.trailing)
            }
        }
        .buttonStyle(.plain)
    }

    /// Letzte Nacht; ist das Gefühl noch offen, bittet dieselbe Zeile darum.
    @ViewBuilder private var lastNightRow: some View {
        if let night = lastNight {
            let open = night.feeling == 0
            Button { onOpenNight(night) } label: {
                line {
                    Text(T("home.last")).font(Typo.text(17)).foregroundStyle(Palette.ink).fixedSize()
                    Spacer(minLength: 12)
                    if open {
                        link(T("home.open.sub")).multilineTextAlignment(.trailing)
                    } else {
                        Text(night.inBed.map(SleepMath.durationText) ?? "–")
                            .font(Typo.text(17, bold: true)).monospacedDigit().foregroundStyle(Palette.ink)
                        FeelingMark(value: night.feeling)
                    }
                }
            }
            .buttonStyle(.plain)
        } else {
            Text(T("home.empty")).font(Typo.text(15)).foregroundStyle(Palette.muted)
                .fixedSize(horizontal: false, vertical: true)
                .padding(.top, 14)
                .frame(maxWidth: .infinity, alignment: .leading)
                .overlay(alignment: .top) { Rectangle().fill(Palette.line).frame(height: 1) }
        }
    }

    /// Zeile mit Trennlinie; bei sehr großer Schrift untereinander.
    private func line<Content: View>(@ViewBuilder _ content: () -> Content) -> some View {
        AdaptiveLine(content: content())
            .frame(maxWidth: .infinity, minHeight: 54, alignment: .leading)
            .contentShape(Rectangle())
            .overlay(alignment: .top) { Rectangle().fill(Palette.line).frame(height: 1) }
    }
}

/// Eine Zeile nebeneinander, bei Bedienungshilfen-Größen untereinander.
struct AdaptiveLine<Content: View>: View {
    let content: Content
    @Environment(\.dynamicTypeSize) private var typeSize

    var body: some View {
        if typeSize.isAccessibilitySize {
            VStack(alignment: .leading, spacing: 6) { content }.padding(.vertical, 10)
        } else {
            HStack(spacing: 14) { content }
        }
    }
}

/// Eine Zeile, nur wenn die Sicherung fehlt (sie hilft, falls iOS die App nachts beendet). Ist sie erlaubt, steht hier nichts.
/// Ohne Uhrzeit, denn gestellt wird erst mit „Gute Nacht“. Tippen fragt nach der Erlaubnis oder erklärt.
struct SafetyLine: View {
    @Environment(\.scenePhase) private var scenePhase
    @Environment(\.dynamicTypeSize) private var typeSize
    @State private var level: SafetyLevel?
    @State private var showFacts = false

    var body: some View {
        VStack(spacing: 0) {
            if let level, level.isWarning { warning(level) }
        }
        .task(id: scenePhase) { level = await SafetyLevel.current() }
        .sheet(isPresented: $showFacts, onDismiss: refresh) { AlarmFactsSheet() }
    }

    private func warning(_ level: SafetyLevel) -> some View {
        Button(action: tap) {
            HStack(spacing: 8) {
                Image(systemName: level.symbol).foregroundStyle(Palette.accent)
                Text(level.line)
                    .foregroundStyle(Palette.ink)
                    .multilineTextAlignment(.leading)
                    .lineLimit(typeSize.isAccessibilitySize ? nil : 1)
                    .minimumScaleFactor(0.75)
                Spacer(minLength: 4)
                Image(systemName: "chevron.right").foregroundStyle(Palette.muted)
            }
            .font(Typo.text(17))
            .frame(minHeight: 54)
            .contentShape(Rectangle())
            .overlay(alignment: .top) { Rectangle().fill(Palette.line).frame(height: 1) }
        }
        .buttonStyle(.plain)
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
