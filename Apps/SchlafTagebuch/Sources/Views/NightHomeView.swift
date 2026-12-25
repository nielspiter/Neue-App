import SwiftUI
import SwiftData
import PhotoCore

/// Startseite „Nacht“: Weckzeit groß, darunter der leere Kreis „Noch nicht gestellt“ und die Regel, dass der Wecker jeden
/// Abend mit „Gute Nacht“ gestellt wird. Die Rampe ist nur umrandet, also geplant; gefüllt ist sie erst auf dem Nachtbildschirm.
struct NightHomeView: View {
    /// `true` = mit Wecker, `false` = nur diese Nacht ohne.
    let onSleep: (Bool) -> Void
    let onOpenNight: (Night) -> Void

    @Query(sort: \Night.bedtime, order: .reverse) private var nights: [Night]
    @AppStorage(AlarmSettings.hourKey) private var hour = 7
    @AppStorage(AlarmSettings.minuteKey) private var minute = 0
    @AppStorage(AlarmSettings.windowKey) private var window = 20
    @AppStorage(AlarmSettings.eveningKey) private var evening = ""
    @Environment(\.dynamicTypeSize) private var typeSize
    @State private var sheet: HomeSheet?

    enum HomeSheet: String, Identifiable {
        case settings, evening, facts
        var id: String { rawValue }
    }

    private var isBig: Bool { typeSize.isAccessibilitySize }
    private var lastNight: Night? { nights.first(where: { $0.wakeTime != nil }) }
    private var clock: String { SleepMath.clockLabel(minutesOfDay: hour * 60 + minute) }

    private var notes: Binding<Set<EveningNote>> {
        Binding(get: { Set(EveningDraft.notes(from: evening)) }, set: { evening = EveningDraft.encode($0) })
    }

    /// „Morgen, Samstag“; nach Mitternacht „Heute, Samstag“.
    static func dayTitle(alarm: Date, now: Date, calendar: Calendar = .current) -> String {
        let weekday = alarm.local(.dateTime.weekday(.wide))
        return calendar.isDate(alarm, inSameDayAs: now) ? T("home.day.today", weekday) : T("home.day.tomorrow", weekday)
    }

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 0) {
                alarmBlock
                state.padding(.top, 8)
                InlineAction { goodNight.padding(.top, 20) }
                RampEditor(alarmMinutes: hour * 60 + minute, window: $window).padding(.top, 20)
                VStack(alignment: .leading, spacing: 0) {
                    SafetyLine()
                    if isBig { changeRow }
                    eveningRow
                    lastNightRow
                }
                .padding(.top, 18)
                ReminderOffer().padding(.top, 8)
                InlineAction { withoutAlarm.padding(.top, 16) }
            }
            .padding(.horizontal, Metrics.side)
            .padding(.top, 8)
            .padding(.bottom, 12)
        }
        .shotScroll()
        .scrollBounceBehavior(.basedOnSize)
        .bottomAction {
            VStack(spacing: 6) {
                goodNight
                withoutAlarm
            }
        }
        .nachtBackground()
        .sheet(item: $sheet) { item in
            switch item {
            case .settings: AlarmSettingsSheet()
            case .evening: EveningSheet(title: T("evening.title"), detail: T("evening.sub"), selection: notes)
            case .facts: AlarmFactsSheet()
            }
        }
        // Nur für Bildschirmfotos: `-shotOpen settings|evening|facts`.
        .onAppear { sheet = UserDefaults.standard.string(forKey: "shotOpen").flatMap { HomeSheet(rawValue: $0) } }
    }

    private var goodNight: some View {
        Button { onSleep(true) } label: {
            TwoLineLabel(title: T("sleep.button"), detail: T("home.button.sub", clock))
        }
        .buttonStyle(MainButtonStyle(height: 64))
    }

    private var withoutAlarm: some View {
        Button(T("home.without")) { onSleep(false) }.buttonStyle(TextButtonStyle())
    }

    /// Tag, Uhrzeit und „Ändern“ öffnen zusammen das Weckerblatt.
    private var alarmBlock: some View {
        Button { sheet = .settings } label: {
            VStack(alignment: .leading, spacing: 0) {
                // Jede Minute neu: Nach dem Klingeln und über Mitternacht steht sofort der richtige Tag da.
                TimelineView(.everyMinute) { timeline in
                    let alarm = AlarmPlan.nextAlarm(hour: hour, minute: minute, after: timeline.date)
                    HStack(alignment: .firstTextBaseline, spacing: 12) {
                        Text(Self.dayTitle(alarm: alarm, now: timeline.date))
                            .font(Typo.title(21)).foregroundStyle(Palette.ink)
                            .multilineTextAlignment(.leading)
                            .fixedSize(horizontal: false, vertical: true)
                        Spacer(minLength: 0)
                        if !isBig {
                            Text(T("morning.times.hint")).font(Typo.text(16, bold: true)).foregroundStyle(Palette.ink).fixedSize()
                        }
                    }
                }
                .frame(minHeight: 44)
                BigClock(text: clock)
            }
            .frame(maxWidth: .infinity, alignment: .leading)
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .accessibilityHint(T("home.alarm.hint"))
    }

    private var state: some View {
        VStack(alignment: .leading, spacing: 4) {
            HStack(spacing: 10) {
                StateCircle(on: false, size: isBig ? 32 : 24)
                Text(T("home.unset")).font(Typo.title(20)).foregroundStyle(Palette.ink)
                    .fixedSize(horizontal: false, vertical: true)
            }
            Text(T("home.rule")).font(Typo.text(15)).foregroundStyle(Palette.muted)
                .fixedSize(horizontal: false, vertical: true)
                .padding(.leading, isBig ? 0 : 34)
        }
        .accessibilityElement(children: .combine)
    }

    private var changeRow: some View {
        Button { sheet = .settings } label: { ListRow(T("home.alarm.change")) }.buttonStyle(.plain)
    }

    /// Abend-Notizen sind freiwillig und halten das Stellen nicht auf.
    private var eveningRow: some View {
        let titles = EveningDraft.notes(from: evening).map(\.title).joined(separator: ", ")
        return Button { sheet = .evening } label: {
            ListRow(T("evening.row"), titles.isEmpty ? T("evening.add") : titles)
        }
        .buttonStyle(.plain)
    }

    /// Letzte Nacht; ist das Gefühl noch offen, bittet dieselbe Zeile darum.
    @ViewBuilder private var lastNightRow: some View {
        if let night = lastNight {
            let inBed = night.inBed.map(SleepMath.durationText) ?? "–"
            Button { onOpenNight(night) } label: {
                if night.feeling == 0 {
                    ListRow(T("home.last"), T("home.open.sub"))
                } else if isBig {
                    ListRow(T("home.last"), inBed + ", " + Feeling.title(night.feeling))
                } else {
                    ListRow(title: T("home.last")) {
                        HStack(alignment: .firstTextBaseline, spacing: 10) {
                            RowText(text: inBed)
                            SunMark(night.feeling)
                        }
                    }
                }
            }
            .buttonStyle(.plain)
        }
    }
}

/// Eine Zeile, nur wenn die Sicherung fehlt (sie hilft, falls iOS die App nachts beendet). Ist sie erlaubt, steht hier nichts.
/// Ohne Uhrzeit, denn gestellt wird erst mit „Gute Nacht“. Tippen fragt nach der Erlaubnis oder erklärt.
struct SafetyLine: View {
    @Environment(\.scenePhase) private var scenePhase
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
            HStack(alignment: .firstTextBaseline, spacing: 8) {
                Image(systemName: level.symbol).foregroundStyle(Palette.ink)
                Text(level.line)
                    .foregroundStyle(Palette.ink)
                    .multilineTextAlignment(.leading)
                    .fixedSize(horizontal: false, vertical: true)
                Spacer(minLength: 4)
                RowArrow()
            }
            .font(Typo.text(17))
            .padding(.vertical, 12)
            .frame(minHeight: 54)
            .contentShape(Rectangle())
            .overlay(alignment: .top) { Hairline() }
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
        case .open, .missing: return "exclamationmark.triangle"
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
