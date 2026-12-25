import SwiftUI
import SwiftData
import PhotoCore

/// Startseite „Nacht“: Die Uhrzeit steht grau, solange der Wecker nicht gestellt ist, und darunter steht es auch. Die große Sonne ist der
/// Knopf, der ihn stellt: Sie sinkt, dann ist er gestellt.
struct NightHomeView: View {
    /// Nacht beginnen, der Wecker läuft sofort. `true` = mit Wecker, `false` = nur diese Nacht ohne.
    let onBegin: (Bool) -> Void
    /// Danach den Nachtbildschirm zeigen.
    let onShow: () -> Void
    let onOpenNight: (Night) -> Void

    @Query(sort: \Night.bedtime, order: .reverse) private var nights: [Night]
    @AppStorage(AlarmSettings.hourKey) private var hour = 7
    @AppStorage(AlarmSettings.minuteKey) private var minute = 0
    @AppStorage(AlarmSettings.eveningKey) private var evening = ""
    @Environment(\.dynamicTypeSize) private var typeSize
    @State private var sheet: HomeSheet?
    @State private var showAlarm = false

    enum HomeSheet: String, Identifiable {
        case evening, facts
        var id: String { rawValue }
    }

    /// So viel der Sonne steht über dem Horizont.
    static let sunVisible = 0.88

    private var isBig: Bool { typeSize.isAccessibilitySize }
    private var clock: String { SleepMath.clockLabel(minutesOfDay: hour * 60 + minute) }
    /// Letzte Nacht, wenn ihr Gefühl noch fehlt.
    private var openNight: Night? { nights.first(where: { $0.wakeTime != nil }).flatMap { $0.feeling == 0 ? $0 : nil } }

    private var notes: Binding<Set<EveningNote>> {
        Binding(get: { Set(EveningDraft.notes(from: evening)) }, set: { evening = EveningDraft.encode($0) })
    }

    /// „Morgen, Samstag“; nach Mitternacht „Heute, Samstag“.
    static func dayTitle(alarm: Date, now: Date, calendar: Calendar = .current) -> String {
        let weekday = alarm.local(.dateTime.weekday(.wide))
        return calendar.isDate(alarm, inSameDayAs: now) ? T("home.day.today", weekday) : T("home.day.tomorrow", weekday)
    }

    /// „Abend notieren“, danach „Abend: Sport“ oder „Abend: 2 notiert“.
    static func eveningTitle(_ notes: [EveningNote]) -> String {
        switch notes.count {
        case 0: return T("evening.note")
        case 1: return T("evening.one", notes[0].title)
        default: return T("evening.count", notes.count)
        }
    }

    var body: some View {
        GeometryReader { proxy in
            ScrollView {
                if isBig { big(width: proxy.size.width) } else { regular(size: proxy.size) }
            }
            .shotScroll()
            .scrollIndicatorsFlash(onAppear: isBig)
            .scrollBounceBehavior(.basedOnSize)
        }
        .nachtBackground()
        .sheet(item: $sheet) { item in
            switch item {
            case .evening: EveningSheet(title: T("evening.title"), detail: T("evening.sub"), selection: notes)
            case .facts: AlarmFactsSheet()
            }
        }
        .fullScreenCover(isPresented: $showAlarm, onDismiss: onShow) {
            AlarmPage { _ in onBegin(true) }
        }
        // Nur für Bildschirmfotos: `-shotOpen settings|evening|facts`.
        .onAppear {
            let shot = UserDefaults.standard.string(forKey: "shotOpen")
            sheet = shot.flatMap { HomeSheet(rawValue: $0) }
            if shot == "settings" { showAlarm = true }
        }
    }

    // MARK: Aufbau

    private func regular(size: CGSize) -> some View {
        let below = Metrics.belowHorizon - Metrics.tabBar
        let radius = Metrics.sunRadius(width: size.width, above: size.height - below)
        return VStack(alignment: .leading, spacing: 0) {
            VStack(alignment: .leading, spacing: 0) {
                alarmBlock
                state.padding(.top, 14)
                SafetyLine().padding(.top, 8)
            }
            .padding(.horizontal, Metrics.side)
            Spacer(minLength: 14)
            sun(radius: radius)
            pills
                .padding(.horizontal, Metrics.side)
                .padding(.top, 24)
                .frame(minHeight: below, alignment: .top)
        }
        .padding(.top, 4)
        .frame(minHeight: size.height, alignment: .top)
    }

    /// Sehr große Schrift: dieselbe Reihenfolge, die Seite rollt, Nebenwege stehen als Liste.
    private func big(width: CGFloat) -> some View {
        VStack(alignment: .leading, spacing: 0) {
            VStack(alignment: .leading, spacing: 0) {
                alarmBlock
                state.padding(.top, 16)
                SafetyLine().padding(.top, 8)
            }
            .padding(.horizontal, Metrics.side)
            sun(radius: min(165, (width - 28) / 2)).padding(.top, 24)
            VStack(spacing: 0) {
                Button { showAlarm = true } label: { ListRow(T("home.alarm.change"), line: false) }
                Button(action: openEvening) { ListRow(eveningLabel) }
                Button(action: sleepWithout) { ListRow(T("home.free")) }
            }
            .buttonStyle(.plain)
            .padding(.horizontal, Metrics.side)
        }
        .padding(.top, 8)
        .padding(.bottom, 16)
    }

    // MARK: Teile

    /// Tag, Uhrzeit und „Ändern“ öffnen zusammen die Weckzeit.
    private var alarmBlock: some View {
        Button { showAlarm = true } label: {
            VStack(alignment: .leading, spacing: 0) {
                // Jede Minute neu: Nach dem Klingeln und über Mitternacht steht sofort der richtige Tag da.
                TimelineView(.everyMinute) { timeline in
                    let now = ShotClock.now(timeline.date)
                    let alarm = AlarmPlan.nextAlarm(hour: hour, minute: minute, after: now)
                    HStack(alignment: .center, spacing: 12) {
                        Text(Self.dayTitle(alarm: alarm, now: now))
                            .font(Typo.scaled(21, weight: .semibold, limit: 46)).foregroundStyle(Palette.ink)
                            .multilineTextAlignment(.leading)
                            .fixedSize(horizontal: false, vertical: true)
                        Spacer(minLength: 0)
                        if !isBig { PillLabel(text: T("morning.times.hint")).fixedSize() }
                    }
                }
                .frame(minHeight: 44)
                BigClock(text: clock, color: Palette.horizon).padding(.top, isBig ? 16 : 6)
            }
            .frame(maxWidth: .infinity, alignment: .leading)
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .accessibilityHint(T("home.alarm.hint"))
    }

    private var state: some View {
        // Ohne Kreis davor: Er sähe aus wie ein Kästchen zum Antippen. Den Haken gibt es erst nach „Gute Nacht“.
        Text(T("home.unset")).font(Typo.scaled(28, weight: .semibold, limit: 46)).foregroundStyle(Palette.ink)
            .fixedSize(horizontal: false, vertical: true)
    }

    /// Die Sonne ist der Knopf. Nur ihre sichtbare Fläche ist antippbar.
    private func sun(radius: CGFloat) -> some View {
        let shown = 2 * radius * CGFloat(Self.sunVisible)
        return ZStack(alignment: .bottom) {
            Button {
                onBegin(true)
                onShow()
            } label: {
                SunDisc(visible: Self.sunVisible, radius: radius)
                    .overlay(alignment: .bottom) { sunText(radius: radius).frame(height: shown) }
                    .contentShape(SunShape(visible: Self.sunVisible))
                    .frame(height: shown, alignment: .bottom)
            }
            .buttonStyle(SunButtonStyle())
            .accessibilityElement(children: .ignore)
            .accessibilityLabel(T("sleep.button") + ", " + T("alarm.set", clock))
            .accessibilityAddTraits(.isButton)
            .accessibilityAction {
                onBegin(true)
                onShow()
            }
            Rectangle().fill(Palette.skyline).frame(height: 2).allowsHitTesting(false).accessibilityHidden(true)
        }
        .frame(maxWidth: .infinity)
    }

    private func sunText(radius: CGFloat) -> some View {
        VStack(spacing: 4) {
            Text(T("sleep.button")).font(Typo.scaled(32, weight: .semibold, limit: 53)).lineLimit(1)
            Text(T("home.sun.sub")).font(Typo.scaled(18, weight: .regular, limit: 46)).lineLimit(2)
        }
        .minimumScaleFactor(0.5)
        .multilineTextAlignment(.center)
        .foregroundStyle(Palette.onAccent)
        .frame(maxWidth: radius * 1.6)
    }

    private var eveningLabel: String {
        openNight == nil ? Self.eveningTitle(EveningDraft.notes(from: evening)) : T("home.last.add")
    }

    /// Zwei ruhige Nebenwege nebeneinander; passen die Wörter nicht, untereinander.
    private var pills: some View {
        ViewThatFits(in: .horizontal) {
            HStack(spacing: 8) { pillButtons }
            VStack(spacing: 6) { pillButtons }
        }
    }

    @ViewBuilder private var pillButtons: some View {
        Button(action: openEvening) { PillLabel(text: eveningLabel, wide: true) }.buttonStyle(.plain)
        Button(action: sleepWithout) { PillLabel(text: T("home.free"), wide: true) }.buttonStyle(.plain)
    }

    /// Fehlt noch das Gefühl der letzten Nacht, geht das vor.
    private func openEvening() {
        if let openNight { onOpenNight(openNight) } else { sheet = .evening }
    }

    private func sleepWithout() {
        onBegin(false)
        onShow()
    }
}

/// Beim Drücken wird die Sonne ein wenig kleiner.
struct SunButtonStyle: ButtonStyle {
    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .scaleEffect(configuration.isPressed ? 0.96 : 1, anchor: .bottom)
            .animation(.easeOut(duration: 0.12), value: configuration.isPressed)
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
