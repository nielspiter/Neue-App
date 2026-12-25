import SwiftUI
import SwiftData
import PhotoCore

/// Startseite „Nacht“ mit zwei Zuständen und einer Sonne als Knopf. Nicht gestellt: Uhrzeit grau, die Sonne stellt den Wecker.
/// Gestellt: Uhrzeit kräftig, Haken, der eine wichtige Satz, und dieselbe Sonne steht nur noch halb über dem Horizont und heißt
/// „Gute Nacht“. Erst dieser Tipp beginnt die Nacht.
struct NightHomeView: View {
    /// Wecker stellen oder die gestellte Zeit ändern (nach dem Speichern der Einstellungen).
    let onAlarm: () -> Void
    /// „Gute Nacht“.
    let onNight: () -> Void
    /// Nur diese Nacht ohne Wecker.
    let onFree: () -> Void
    let onOpenNight: (Night) -> Void

    @Query(sort: \Night.bedtime, order: .reverse) private var nights: [Night]
    @AppStorage(AlarmSettings.hourKey) private var hour = 7
    @AppStorage(AlarmSettings.minuteKey) private var minute = 0
    @AppStorage(AlarmSettings.eveningKey) private var evening = ""
    @Environment(AlarmEngine.self) private var engine
    @Environment(\.dynamicTypeSize) private var typeSize
    @Environment(\.colorScheme) private var colorScheme
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @State private var showEvening = false
    @State private var showAlarm = false
    @State private var showFacts = false
    @State private var confirmOff = false

    /// So viel der Sonne steht über dem Horizont, solange nichts gestellt ist.
    static let sunVisible = 0.88
    /// Gestellt: Sie ist schon halb untergegangen. So sind beide Zustände auf einen Blick verschieden.
    static let sunSet = 0.55

    private var isBig: Bool { typeSize.isAccessibilitySize }
    private var isSet: Bool { engine.isSet }
    /// Gestellte Weckzeit, sonst die aus den Einstellungen.
    private var clock: String {
        if isSet, let alarm = engine.currentAlarm { return alarm.local(date: .omitted, time: .shortened) }
        return SleepMath.clockLabel(minutesOfDay: hour * 60 + minute)
    }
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
                if isBig { big(width: proxy.size.width).steadyIndicator(height: proxy.size.height) } else { regular(size: proxy.size) }
            }
            .shotScroll()
            .scrollIndicators(isBig ? .hidden : .automatic)
            .scrollBounceBehavior(.basedOnSize)
            .coordinateSpace(name: SteadyIndicator.space)
        }
        .animation(reduceMotion ? nil : .easeInOut(duration: 0.25), value: isSet)
        .nachtBackground()
        .sheet(isPresented: $showEvening) { EveningSheet(title: T("evening.title"), detail: T("evening.sub"), selection: notes) }
        .fullScreenCover(isPresented: $showAlarm) {
            AlarmPage(running: isSet ? engine.currentAlarm : nil) { _ in onAlarm() }
        }
        .fullScreenCover(isPresented: $showFacts) { AlarmFactsSheet() }
        .confirmationDialog(T("night.wake.confirm", clock), isPresented: $confirmOff, titleVisibility: .visible) {
            Button(T("night.off"), role: .destructive) {
                // Hat es inzwischen geklingelt oder begann die Nacht, gilt die Frage nicht mehr.
                if engine.isSet { engine.stop() }
            }
            Button(T("common.cancel"), role: .cancel) {}
        }
        // Nur für Bildschirmfotos: `-shotOpen settings|evening|facts`.
        .onAppear {
            switch UserDefaults.standard.string(forKey: "shotOpen") {
            case "settings": showAlarm = true
            case "evening": showEvening = true
            case "facts": showFacts = true
            default: break
            }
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
            }
            .padding(.horizontal, Metrics.side)
            sun(radius: min(150, (width - 28) / 2)).padding(.top, 24)
            VStack(spacing: 0) {
                Button { showAlarm = true } label: { bigRow(T("home.alarm.change"), line: false) }
                Button(action: openEvening) { bigRow(eveningLabel) }
                Button(action: secondary) { bigRow(secondaryLabel) }
            }
            .buttonStyle(.plain)
            .padding(.horizontal, Metrics.side)
            .padding(.top, 16)
        }
        .padding(.top, 8)
        .padding(.bottom, 16)
    }

    private func bigRow(_ title: String, line: Bool = true) -> some View {
        HStack(spacing: 12) {
            Text(title).font(Typo.scaled(17, weight: .regular, limit: 53)).foregroundStyle(Palette.ink)
                .multilineTextAlignment(.leading)
                .minimumScaleFactor(0.6)
                .fixedSize(horizontal: false, vertical: true)
            Spacer(minLength: 0)
            RowArrow()
        }
        .padding(.vertical, 16)
        .contentShape(Rectangle())
        .overlay(alignment: .top) { if line { Hairline() } }
    }

    // MARK: Teile

    /// Tag, Uhrzeit und „Ändern“ öffnen zusammen die Weckzeit.
    private var alarmBlock: some View {
        Button { showAlarm = true } label: {
            VStack(alignment: .leading, spacing: 0) {
                // Jede Minute neu: Nach dem Klingeln und über Mitternacht steht sofort der richtige Tag da.
                TimelineView(.everyMinute) { timeline in
                    HStack(alignment: .center, spacing: 12) {
                        Text(day(now: ShotClock.now(timeline.date)))
                            .font(Typo.scaled(21, weight: .semibold, limit: 53)).foregroundStyle(Palette.ink)
                            .multilineTextAlignment(.leading)
                            .minimumScaleFactor(0.6)
                            .fixedSize(horizontal: false, vertical: true)
                        Spacer(minLength: 0)
                        if !isBig { PillLabel(text: T("morning.times.hint")).fixedSize() }
                    }
                }
                .frame(minHeight: 44)
                BigClock(text: clock, size: isBig ? 113 : 136, color: isSet ? Palette.ink : Palette.horizon).padding(.top, isBig ? 16 : 6)
            }
            .frame(maxWidth: .infinity, alignment: .leading)
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .accessibilityHint(T("home.alarm.hint"))
    }

    private func day(now: Date) -> String {
        let alarm = isSet ? engine.currentAlarm : nil
        return Self.dayTitle(alarm: alarm ?? AlarmPlan.nextAlarm(hour: hour, minute: minute, after: now), now: now)
    }

    @ViewBuilder private var state: some View {
        if isSet, let alarm = engine.currentAlarm {
            VStack(alignment: .leading, spacing: 0) {
                SetStatus(times: NightScreen.times(alarm: alarm, window: engine.currentWindow), circle: isBig ? 44 : 32, limit: 53)
                if !AlarmWarnings.texts(engine).isEmpty {
                    AlarmWarnings(ink: Palette.ink, mark: Palette.accent).padding(.top, 12)
                }
            }
            .fixedSize(horizontal: false, vertical: true)
        } else {
            VStack(alignment: .leading, spacing: 0) {
                // Ohne Kreis davor: Er sähe aus wie ein Kästchen zum Antippen. Den Haken gibt es erst, wenn er gestellt ist.
                stateText(T("home.unset"))
                SafetyLine().padding(.top, 8)
            }
        }
    }

    private func stateText(_ text: String) -> some View {
        Text(text).font(Typo.scaled(28, weight: .semibold, limit: 53)).foregroundStyle(Palette.ink)
            .minimumScaleFactor(0.6)
            .fixedSize(horizontal: false, vertical: true)
            .accessibilityAddTraits(.isHeader)
    }

    private var sunTitle: String { isSet ? T("sleep.button") : T("home.sun.sub") }
    private func tapSun() { if isSet { onNight() } else { onAlarm() } }

    /// Die Sonne ist der Knopf. Nur ihre sichtbare Fläche ist antippbar. Direkt nach dem Stellen nimmt sie kurz keinen Tipp an
    /// (`NightStart.tapLock`), sonst begänne ein Doppeltipp die Nacht.
    private func sun(radius: CGFloat) -> some View {
        let visible = isBig ? (isSet ? 0.6 : 0.8) : (isSet ? Self.sunSet : Self.sunVisible)
        let shown = 2 * radius * CGFloat(visible)
        return ZStack(alignment: .bottom) {
            Button(action: tapSun) {
                SunDisc(visible: visible, radius: radius, isSoft: colorScheme == .dark)
                    .overlay(alignment: .bottom) { sunText(radius: radius).frame(height: shown) }
                    .contentShape(SunShape(visible: visible))
                    .frame(height: shown, alignment: .bottom)
            }
            .buttonStyle(SunButtonStyle())
            .accessibilityElement(children: .ignore)
            .accessibilityLabel(isSet ? T("sleep.button") + ", " + T("home.sun.night") : T("alarm.set", clock))
            .accessibilityAddTraits(.isButton)
            .accessibilityAction(.default, tapSun)
            Rectangle().fill(Palette.skyline).frame(height: 2).allowsHitTesting(false).accessibilityHidden(true)
        }
        .frame(maxWidth: .infinity)
    }

    private func sunText(radius: CGFloat) -> some View {
        VStack(spacing: 4) {
            Text(sunTitle).font(Typo.scaled(32, weight: .semibold, limit: 53)).lineLimit(isBig ? 2 : 1)
            if isSet, !isBig { Text(T("home.sun.night")).font(Typo.scaled(18, weight: .regular, limit: 30)).lineLimit(2) }
        }
        .minimumScaleFactor(0.5)
        .multilineTextAlignment(.center)
        .foregroundStyle(Palette.onAccent)
        // Die halbe Sonne ist unten am breitesten.
        .padding(.top, isSet ? 14 : 0)
        .frame(maxWidth: radius * 1.6)
    }

    private var eveningLabel: String {
        openNight == nil ? Self.eveningTitle(EveningDraft.notes(from: evening)) : T("home.last.add")
    }

    private var secondaryLabel: String { isSet ? T("night.off") : T("home.free") }

    /// Zwei ruhige Nebenwege nebeneinander, so breit wie ihr Text plus gleichem Rest; passen die Wörter nicht, untereinander.
    private var pills: some View {
        ViewThatFits(in: .horizontal) {
            SharedWidth(spacing: 8) { pillButtons }
            VStack(spacing: 6) { pillButtons }
        }
    }

    @ViewBuilder private var pillButtons: some View {
        Button(action: openEvening) { PillLabel(text: eveningLabel, wide: true) }.buttonStyle(.plain)
        Button(action: secondary) { PillLabel(text: secondaryLabel, wide: true) }.buttonStyle(.plain)
    }

    /// Fehlt noch das Gefühl der letzten Nacht, geht das vor.
    private func openEvening() {
        if let openNight { onOpenNight(openNight) } else { showEvening = true }
    }

    /// Gestellt: ausschalten, mit Rückfrage. Sonst eine Nacht ohne Wecker.
    private func secondary() {
        if isSet { confirmOff = true } else { onFree() }
    }
}

/// Gestellt: Haken, dann groß, was man tun muss, damit es klingelt, darunter wann. Auf Startseite und Nachtbildschirm gleich.
/// Der Satz verspricht nur, was stimmt: Die geöffnete App weckt auch bei gesperrtem iPhone, die geschlossene nicht.
struct SetStatus: View {
    let times: String
    var circle: CGFloat = 32
    /// Größte Schrift der beiden großen Zeilen.
    let limit: CGFloat
    var ink: Color = Palette.ink
    var fill: Color = Palette.accent
    /// Für VoiceOver statt „Wecker gestellt“ allein.
    var spoken: String?

    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            // Bei sehr großer Schrift bricht die Zeile um: Der Haken gehört dann zur ersten Zeile.
            HStack(alignment: circle > 40 ? .top : .center, spacing: 12) {
                StateCircle(on: true, size: circle, fill: fill).padding(.top, circle > 40 ? 9 : 0)
                large(T("night.set"))
            }
            .accessibilityElement(children: .ignore)
            .accessibilityLabel(spoken ?? T("night.set"))
            .accessibilityAddTraits(.isHeader)
            large(T("night.keep")).padding(.top, 4)
            Text(times).font(Typo.scaled(18, weight: .regular, limit: limit)).monospacedDigit()
                .minimumScaleFactor(0.6)
                .fixedSize(horizontal: false, vertical: true)
                .padding(.top, 10)
        }
        .foregroundStyle(ink)
    }

    private func large(_ text: String) -> some View {
        Text(text).font(Typo.scaled(28, weight: .semibold, limit: limit))
            .minimumScaleFactor(0.6)
            .fixedSize(horizontal: false, vertical: true)
    }
}

/// Nebeneinander, jedes Teil so breit wie sein Inhalt, der Rest gleichmäßig verteilt.
struct SharedWidth: Layout {
    var spacing: CGFloat = 8

    private func measured(_ subviews: Subviews) -> [CGSize] { subviews.map { $0.sizeThatFits(.unspecified) } }

    private func natural(_ sizes: [CGSize]) -> CGFloat {
        sizes.map(\.width).reduce(0, +) + spacing * CGFloat(max(0, sizes.count - 1))
    }

    func sizeThatFits(proposal: ProposedViewSize, subviews: Subviews, cache: inout ()) -> CGSize {
        let sizes = measured(subviews)
        let needed = natural(sizes)
        var width = needed
        if let offered = proposal.width, offered.isFinite { width = max(needed, offered) }
        return CGSize(width: width, height: sizes.map(\.height).max() ?? 0)
    }

    func placeSubviews(in bounds: CGRect, proposal: ProposedViewSize, subviews: Subviews, cache: inout ()) {
        let sizes = measured(subviews)
        guard !sizes.isEmpty else { return }
        let extra = max(0, bounds.width - natural(sizes)) / CGFloat(sizes.count)
        var x = bounds.minX
        for index in sizes.indices {
            let width = sizes[index].width + extra
            subviews[index].place(at: CGPoint(x: x, y: bounds.minY), anchor: .topLeading, proposal: ProposedViewSize(width: width, height: bounds.height))
            x += width + spacing
        }
    }
}

/// Rollbalken, der stehen bleibt: Bei sehr großer Schrift ist sonst nicht zu sehen, dass es weitergeht.
struct SteadyIndicator: ViewModifier {
    static let space = "nacht.rollen"
    let height: CGFloat

    func body(content: Content) -> some View {
        content.overlay(alignment: .topTrailing) {
            GeometryReader { proxy in
                let total = proxy.size.height
                let offset = min(max(0, -proxy.frame(in: .named(Self.space)).minY), max(0, total - height))
                if total > height + 1 {
                    let room = height - 16
                    let bar = room * height / total
                    let way = (room - bar) * offset / (total - height)
                    Capsule().fill(Palette.horizon)
                        .frame(width: 3, height: bar)
                        .position(x: proxy.size.width - 4.5, y: offset + 8 + way + bar / 2)
                }
            }
            .allowsHitTesting(false)
            .accessibilityHidden(true)
        }
    }
}

extension View {
    /// `height` = sichtbare Höhe der Rollfläche.
    func steadyIndicator(height: CGFloat) -> some View { modifier(SteadyIndicator(height: height)) }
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
/// Ohne Uhrzeit, denn gestellt ist noch nichts. Tippen fragt nach der Erlaubnis oder erklärt.
struct SafetyLine: View {
    @Environment(\.scenePhase) private var scenePhase
    @State private var level: SafetyLevel?
    @State private var showFacts = false

    var body: some View {
        VStack(spacing: 0) {
            if let level, level.isWarning { warning(level) }
        }
        .task(id: scenePhase) { level = await SafetyLevel.current() }
        .fullScreenCover(isPresented: $showFacts, onDismiss: refresh) { AlarmFactsSheet() }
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

    /// Solange nichts gestellt ist: nur die Erlaubnis, nie eine Uhrzeit.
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
        // Ist der Wecker schon gestellt, bekommt er jetzt seine Sicherung.
        await AlarmEngine.shared.secureAgain()
        return await current()
    }
}
