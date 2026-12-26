import SwiftUI
import SwiftData
import PhotoCore

/// Startseite „Nacht“ mit zwei Zuständen. Nicht gestellt: Uhrzeit und Tonringe grau, die Sonne ist der Knopf und stellt den Wecker.
/// Gestellt: Uhrzeit kräftig, Haken; statt des Knopfs eine kleinere, halbe Sonne mit Ringen, an denen steht, wann er leise und wann er
/// laut ist. „Bettzeit merken“ steht klein darunter: Erst dieser Tipp beginnt die Nacht, er ist freiwillig. Ausschalten liegt hinter „Ändern“.
struct NightHomeView: View {
    /// Wecker stellen oder die gestellte Zeit ändern (nach dem Speichern der Einstellungen).
    let onAlarm: () -> Void
    /// „Bettzeit merken“.
    let onNight: () -> Void
    /// Nur diese Nacht ohne Wecker.
    let onFree: () -> Void
    let onOpenNight: (Night) -> Void

    @Query(sort: \Night.bedtime, order: .reverse) private var nights: [Night]
    @AppStorage(AlarmSettings.hourKey) private var hour = 7
    @AppStorage(AlarmSettings.minuteKey) private var minute = 0
    @AppStorage(AlarmSettings.windowKey) private var window = 20
    @AppStorage(AlarmSettings.eveningKey) private var evening = ""
    @Environment(AlarmEngine.self) private var engine
    @Environment(\.dynamicTypeSize) private var typeSize
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @State private var showEvening = false
    @State private var showAlarm = false
    @State private var showFacts = false

    /// So viel der Sonne steht über dem Horizont, als Knopf und beim Klingeln.
    static let sunVisible = 0.88
    /// Gestellt: halb, wie auf der Weckzeit-Seite.
    static let setVisible = 0.5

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
                if isBig { big(size: proxy.size).steadyIndicator(height: proxy.size.height) } else { regular(size: proxy.size) }
            }
            .softBottom(onlyBig: true)
            .shotScroll()
            .scrollIndicators(isBig ? .hidden : .automatic)
            .scrollBounceBehavior(.basedOnSize)
            .coordinateSpace(name: SteadyIndicator.space)
        }
        .animation(reduceMotion ? nil : .easeInOut(duration: 0.25), value: isSet)
        .nachtBackground()
        .sheet(isPresented: $showEvening) { EveningSheet(title: T("evening.title"), detail: T("evening.sub"), selection: notes) }
        .fullScreenCover(isPresented: $showAlarm) {
            AlarmPage(running: isSet ? engine.currentAlarm : nil, canTurnOff: isSet) { _ in onAlarm() }
        }
        .fullScreenCover(isPresented: $showFacts) { AlarmFactsSheet() }
        // Nur für Bildschirmfotos: `-shotOpen settings|change|evening|facts`.
        .onAppear {
            switch UserDefaults.standard.string(forKey: "shotOpen") {
            case "settings": showAlarm = true
            case "change": Task { showAlarm = true }
            case "evening": showEvening = true
            case "facts": showFacts = true
            default: break
            }
        }
    }

    // MARK: Aufbau

    private func regular(size: CGSize) -> some View {
        let below = Metrics.belowHorizon - Metrics.tabBar
        let radius = Metrics.homeSunRadius(width: size.width, above: size.height - below)
        return VStack(alignment: .leading, spacing: 0) {
            VStack(alignment: .leading, spacing: 0) {
                alarmBlock
                state.padding(.top, 14)
            }
            .padding(.horizontal, Metrics.side)
            Spacer(minLength: 14)
            sun(radius: radius)
            VStack(spacing: 0) {
                if isSet {
                    ringTimes(radius: radius).padding(.top, 9)
                    setWays.padding(.top, 6)
                } else {
                    ways.padding(.top, 14)
                }
            }
            .padding(.horizontal, Metrics.side)
            .frame(maxWidth: .infinity, minHeight: below, alignment: .top)
        }
        .padding(.top, 4)
        .frame(minHeight: size.height, alignment: .top)
    }

    /// Sehr große Schrift: Die Seite rollt, Nebenwege stehen als Liste. Gestellt sind Zeilen und Sonne kleiner: „Bettzeit merken“ gehört ins
    /// erste Bild. Dieses füllt den Bildschirm genau, damit die Menüleiste keine Zeile durchschneidet.
    private func big(size: CGSize) -> some View {
        VStack(alignment: .leading, spacing: 0) {
            VStack(alignment: .leading, spacing: 0) {
                VStack(alignment: .leading, spacing: 0) {
                    alarmBlock
                    state.padding(.top, isSet ? 12 : 16)
                }
                .padding(.horizontal, Metrics.side)
                sun(radius: min(isSet ? 118 : 150, (size.width - 28) / 2)).padding(.top, isSet ? 16 : 24)
                if isSet {
                    VStack(alignment: .leading, spacing: 10) {
                        bedButton
                        anywayText
                    }
                    .padding(.horizontal, Metrics.side)
                    .padding(.vertical, 20)
                }
            }
            .frame(minHeight: isSet ? max(0, size.height - 8) : nil, alignment: .top)
            bigWays.padding(.top, isSet ? 0 : 16)
        }
        .padding(.top, 8)
        .padding(.bottom, Metrics.softEdge(isBig: true))
    }

    private var bigWays: some View {
        VStack(alignment: .leading, spacing: 0) {
            Button { showAlarm = true } label: { bigRow(T("home.alarm.change"), line: isSet) }
            Button(action: openEvening) { bigRow(eveningLabel) }
            if !isSet { Button(action: onFree) { bigRow(T("home.free")) } }
        }
        .buttonStyle(.plain)
        .padding(.horizontal, Metrics.side)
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
                            .font(Typo.scaled(21, weight: .semibold, limit: isSet ? 36 : 53)).foregroundStyle(Palette.ink)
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
        if isSet {
            VStack(alignment: .leading, spacing: 0) {
                HStack(spacing: 12) {
                    StateCircle(on: true, size: isBig ? 40 : 32)
                    stateText(T("night.set"), limit: 36).lineLimit(isBig ? 1 : nil)
                }
                // Er steht, darunter, worauf es ankommt: App offen lassen, nur sperren. Die Uhrzeiten stehen an den Ringen, bei sehr
                // großer Schrift ohne Ringe hier.
                if isBig { times.padding(.top, 4) }
                keepText.padding(.top, isBig ? 8 : 4)
                if !AlarmWarnings.texts(engine).isEmpty {
                    AlarmWarnings(ink: Palette.ink, mark: Palette.accent).padding(.top, 12)
                }
            }
        } else {
            VStack(alignment: .leading, spacing: 0) {
                // Ohne Kreis davor: Er sähe aus wie ein Kästchen zum Antippen. Den Haken gibt es erst, wenn er gestellt ist.
                stateText(T("home.unset"), limit: 53)
                SafetyLine().padding(.top, 4)
            }
        }
    }

    /// Davon hängt das Wecken ab: ein Satz, kräftig, aber eine Stufe unter „Wecker gestellt“.
    private var keepText: some View {
        Text(T("night.keep")).font(NightScreen.keepFont).foregroundStyle(Palette.ink)
            .fixedSize(horizontal: false, vertical: true)
    }

    /// „Leise ab 6:40, laut um 7:00“.
    @ViewBuilder private var times: some View {
        if let alarm = engine.currentAlarm {
            let line = NightScreen.times(alarm: alarm, window: engine.currentWindow)
            // Eine Zeile; passt sie nicht, leise und laut je in einer, sonst stünde die Uhrzeit allein.
            ViewThatFits(in: .horizontal) {
                Text(line).lineLimit(1).fixedSize()
                Text(line.replacingOccurrences(of: ", ", with: ",\n")).fixedSize(horizontal: false, vertical: true)
            }
            .font(Typo.scaled(17, weight: .regular, limit: 25)).monospacedDigit().foregroundStyle(Palette.muted)
        }
    }

    /// Unter dem Horizont: „6:40 leise“ am Fuß des äußersten Rings, „7:00 laut“ unter der Sonne.
    @ViewBuilder private func ringTimes(radius: CGFloat) -> some View {
        if let alarm = engine.currentAlarm {
            let window = engine.currentWindow
            let start = AlarmPlan.windowStart(alarm: alarm, windowMinutes: window)
            Group {
                if window > 0 {
                    UnderRings(foot: Self.ringFoot(radius: radius, window: window)) {
                        Text(T("window.quiet", start.local(date: .omitted, time: .shortened)))
                        Text(T("window.loud", clock)).fontWeight(.semibold)
                    }
                } else {
                    Text(T("night.loud", clock)).frame(maxWidth: .infinity)
                }
            }
            .font(Typo.scaled(17, weight: .regular, limit: 21)).monospacedDigit().foregroundStyle(Palette.ink)
            .lineLimit(1).minimumScaleFactor(0.6)
            .accessibilityElement(children: .ignore)
            .accessibilityLabel(NightScreen.times(alarm: alarm, window: window))
        }
    }

    /// Abstand des äußersten klingenden Rings von der Mitte, gemessen am Horizont; `radius` = Radius der Sonne als Knopf.
    static func ringFoot(radius: CGFloat, window: Int) -> CGFloat {
        let count = SunScene.rings(window: window)
        guard count > 0 else { return 0 }
        return Metrics.setSunRadius(radius: radius) + SunScene.ringSteps[count - 1].gap * Metrics.setRingScale(radius: radius)
    }

    /// Gestellt bleiben zwei freiwillige Wege in einer Zeile.
    private var setWays: some View {
        VStack(alignment: .leading, spacing: 2) {
            HStack(spacing: 14) {
                bedButton
                Spacer(minLength: 0)
                eveningWay
            }
            anywayText
        }
        .frame(maxWidth: .infinity, alignment: .leading)
    }

    /// „Bettzeit merken“: freiwillig und deshalb klein und ruhig. Niemand soll glauben, ohne diesen Tipp bliebe es still.
    private var bedButton: some View {
        Button(action: onNight) {
            Text(T("sleep.button")).font(Typo.scaled(17, weight: .semibold, limit: isBig ? 36 : 24)).foregroundStyle(Palette.ink)
                .multilineTextAlignment(.center)
                .lineLimit(isBig ? 2 : 1)
                .minimumScaleFactor(0.7)
                .padding(.horizontal, isBig ? 26 : 22)
                .padding(.vertical, isBig ? 14 : 0)
                .frame(maxWidth: isBig ? .infinity : nil, minHeight: 48)
                .background(Palette.card, in: Capsule())
                .contentShape(Capsule())
        }
        .buttonStyle(.plain)
        .accessibilityHint(T("home.sun.anyway"))
    }

    /// Klein unter „Bettzeit merken“. VoiceOver liest den Satz schon am Knopf.
    private var anywayText: some View {
        Text(T("home.sun.anyway")).font(Typo.scaled(15, weight: .regular, limit: isBig ? 26 : 20))
            .foregroundStyle(Palette.muted)
            .fixedSize(horizontal: false, vertical: true)
            .accessibilityHidden(true)
    }

    private func stateText(_ text: String, limit: CGFloat) -> some View {
        Text(text).font(Typo.scaled(28, weight: .semibold, limit: limit)).foregroundStyle(Palette.ink)
            .minimumScaleFactor(0.6)
            .fixedSize(horizontal: false, vertical: true)
            .accessibilityAddTraits(.isHeader)
    }

    /// Nicht gestellt ist die Sonne der Knopf, antippbar nur auf ihrer sichtbaren Fläche. Gestellt sinkt sie, wird kleiner und verliert das
    /// Wort: Sie bestätigt nur und nimmt keinen Tipp mehr an, so stellt auch ein Doppeltipp nichts weiter an.
    private func sun(radius button: CGFloat) -> some View {
        let radius = isSet && !isBig ? Metrics.setSunRadius(radius: button) : button
        let visible = isSet ? Self.setVisible : (isBig ? 0.8 : Self.sunVisible)
        let shown = 2 * radius * CGFloat(visible)
        return ZStack(alignment: .bottom) {
            if !isBig { rings(button: button, radius: radius, lift: shown - radius) }
            Button(action: onAlarm) {
                SunDisc(visible: visible, radius: radius)
                    .overlay(alignment: .bottom) { sunText(radius: radius).frame(height: shown).opacity(isSet ? 0 : 1) }
                    .contentShape(SunShape(visible: visible))
                    .frame(height: shown, alignment: .bottom)
            }
            .buttonStyle(SunButtonStyle())
            .allowsHitTesting(!isSet)
            .accessibilityElement(children: .ignore)
            .accessibilityLabel(T("alarm.set", clock))
            .accessibilityAddTraits(.isButton)
            .accessibilityAction(.default, onAlarm)
            .accessibilityHidden(isSet)
            Rectangle().fill(Palette.skyline).frame(height: 2).allowsHitTesting(false).accessibilityHidden(true)
        }
        .frame(maxWidth: .infinity)
    }

    /// Der Ton, der kommt: je vier Minuten sanfter Anstieg ein Ring, wie auf der Weckzeit-Seite. Grau, solange nichts gestellt ist.
    /// Die Höhe hängt nur am Knopf, damit der Horizont beim Stellen stehen bleibt.
    private func rings(button: CGFloat, radius: CGFloat, lift: CGFloat) -> some View {
        let count = SunScene.rings(window: isSet ? engine.currentWindow : window)
        let scale = isSet ? Metrics.setRingScale(radius: button) : Metrics.homeRingScale(radius: button)
        return ToneRings(count: count, radius: radius, lift: lift, scale: scale, color: isSet ? Palette.accent : Palette.ringIdle)
            .frame(maxWidth: .infinity)
            .frame(height: Metrics.homeSceneHeight(radius: button))
            .clipped()
            .allowsHitTesting(false)
    }

    /// Ein einzelnes langes Wort („Welterusten“) wird kleiner statt getrennt, mehrere brechen um.
    static func sunLines(_ text: String) -> Int { text.contains(" ") ? 2 : 1 }

    private func sunText(radius: CGFloat) -> some View {
        let title = T("home.sun.sub")
        // Auf kleinen iPhones ist die Sonne kleiner.
        let isSmall = radius < 100
        return Text(title).font(Typo.scaled(isSmall ? 24 : 32, weight: .semibold, limit: isBig ? 53 : (isSmall ? 26 : 38)))
            .lineLimit(Self.sunLines(title))
            .minimumScaleFactor(0.5)
            .multilineTextAlignment(.center)
            .foregroundStyle(Palette.onAccent)
            .frame(maxWidth: radius * 1.74)
    }

    private var eveningLabel: String {
        openNight == nil ? Self.eveningTitle(EveningDraft.notes(from: evening)) : T("home.last.add")
    }

    /// Zwei ruhige Nebenwege unter dem Horizont, links und rechts; passen die Wörter nicht, untereinander.
    private var ways: some View {
        ViewThatFits(in: .horizontal) {
            HStack(spacing: 0) {
                eveningWay
                Spacer(minLength: 16)
                secondaryWay
            }
            VStack(alignment: .leading, spacing: 0) {
                eveningWay
                secondaryWay
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
    }

    private var eveningWay: some View { Button(action: openEvening) { WayLabel(text: eveningLabel) }.buttonStyle(.plain) }
    private var secondaryWay: some View { Button(action: onFree) { WayLabel(text: T("home.free")) }.buttonStyle(.plain) }

    /// Fehlt noch das Gefühl der letzten Nacht, geht das vor.
    private func openEvening() {
        if let openNight { onOpenNight(openNight) } else { showEvening = true }
    }
}

/// Zwei Texte unter der halben Sonne: der erste mittig unter dem linken Fuß des äußersten Rings, der zweite mittig unter der Sonne. Der erste
/// bleibt im Rand; stoßen sie zusammen, rückt der zweite nach rechts.
struct UnderRings: Layout {
    /// Abstand des Ringfußes von der Mitte.
    let foot: CGFloat

    static func places(width: CGFloat, foot: CGFloat, first: CGFloat, last: CGFloat) -> (first: CGFloat, last: CGFloat) {
        let left = max(0, width / 2 - foot - first / 2)
        let middle = max(width / 2 - last / 2, left + first + 10)
        return (left, min(middle, max(0, width - last)))
    }

    func sizeThatFits(proposal: ProposedViewSize, subviews: Subviews, cache: inout ()) -> CGSize {
        let sizes = subviews.map { $0.sizeThatFits(.unspecified) }
        let own = sizes.map(\.width).reduce(10, +)
        let width = proposal.width.flatMap { $0.isFinite ? $0 : nil } ?? own
        return CGSize(width: width, height: sizes.map(\.height).max() ?? 0)
    }

    func placeSubviews(in bounds: CGRect, proposal: ProposedViewSize, subviews: Subviews, cache: inout ()) {
        guard subviews.count == 2 else { return }
        let first = subviews[0].sizeThatFits(.unspecified), last = subviews[1].sizeThatFits(.unspecified)
        let x = Self.places(width: bounds.width, foot: foot, first: first.width, last: last.width)
        subviews[0].place(at: CGPoint(x: bounds.minX + x.first, y: bounds.minY), anchor: .topLeading, proposal: ProposedViewSize(first))
        subviews[1].place(at: CGPoint(x: bounds.minX + x.last, y: bounds.minY), anchor: .topLeading, proposal: ProposedViewSize(last))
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

/// Nur wenn die Sicherung fehlt (sie hilft, falls iOS die App nachts beendet): was das heißt, darunter der Weg, sie zu erlauben.
/// Ist sie erlaubt, steht hier nichts. Ohne Uhrzeit, denn gestellt ist noch nichts.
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
            VStack(alignment: .leading, spacing: 2) {
                Text(level.line).font(Typo.text(17, bold: true))
                    .fixedSize(horizontal: false, vertical: true)
                HStack(spacing: 7) {
                    Text(T("facts.allow")).font(Typo.text(17))
                    RowArrow()
                }
            }
            .foregroundStyle(Palette.ink)
            .multilineTextAlignment(.leading)
            .frame(maxWidth: .infinity, minHeight: 48, alignment: .leading)
            .contentShape(Rectangle())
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
