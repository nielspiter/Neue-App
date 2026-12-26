import SwiftUI
import SwiftData
import PhotoCore

/// Startseite „Nacht“ mit zwei Zuständen und einer Sonne als Knopf. Nicht gestellt: Uhrzeit und Tonringe grau, die Sonne stellt den
/// Wecker. Gestellt: Uhrzeit kräftig, Haken, Ringe in Bernstein, und dieselbe Sonne heißt „Jetzt hinlegen“. Erst dieser Tipp
/// beginnt die Nacht; er ist freiwillig.
struct NightHomeView: View {
    /// Wecker stellen oder die gestellte Zeit ändern (nach dem Speichern der Einstellungen).
    let onAlarm: () -> Void
    /// „Jetzt hinlegen“.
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
    @State private var confirmOff = false

    /// So viel der Sonne steht morgens beim Klingeln über dem Horizont.
    static let sunVisible = 0.88
    /// Abends steht sie tief: auf der Startseite, bis die Nacht beginnt.
    static let eveningVisible = 0.62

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
                if isSet { anywayText.multilineTextAlignment(.center).padding(.top, 10) }
                ways.padding(.top, isSet ? 2 : 14)
            }
            .padding(.horizontal, Metrics.side)
            .frame(maxWidth: .infinity, minHeight: below, alignment: .top)
        }
        .padding(.top, 4)
        .frame(minHeight: size.height, alignment: .top)
    }

    /// Sehr große Schrift: Die Seite rollt, Nebenwege stehen als Liste. Gestellt sind die Zeilen kleiner und die Zeiten stehen unter der
    /// Sonne: „Jetzt hinlegen“ gehört ins erste Bild. Dieses füllt den Bildschirm genau, damit die Menüleiste keine Zeile durchschneidet.
    private func big(size: CGSize) -> some View {
        VStack(alignment: .leading, spacing: 0) {
            VStack(alignment: .leading, spacing: 0) {
                VStack(alignment: .leading, spacing: 0) {
                    alarmBlock
                    state.padding(.top, isSet ? 12 : 16)
                }
                .padding(.horizontal, Metrics.side)
                sun(radius: min(isSet ? 140 : 150, (size.width - 28) / 2)).padding(.top, isSet ? 16 : 24)
                if isSet {
                    VStack(alignment: .leading, spacing: 10) {
                        VStack(alignment: .leading, spacing: 0) {
                            diaryText
                            anywayText
                        }
                        times
                    }
                    .padding(.horizontal, Metrics.side)
                    .padding(.top, 12)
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
            Button(action: secondary) { bigRow(secondaryLabel) }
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
                // Reihenfolge: Er steht, App offen lassen und nur sperren, dann wann. Danach freiwillig die Sonne.
                keepText.padding(.top, 6)
                if !isBig { times.padding(.top, 6) }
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
            Group {
                if isBig {
                    // Eine Zeile; passt sie nicht, leise und laut je in einer, sonst stünde die Uhrzeit allein.
                    ViewThatFits(in: .horizontal) {
                        Text(line).lineLimit(1).fixedSize()
                        Text(line.replacingOccurrences(of: ", ", with: ",\n")).fixedSize(horizontal: false, vertical: true)
                    }
                } else {
                    Text(line).fixedSize(horizontal: false, vertical: true)
                }
            }
            .font(Typo.scaled(17, weight: .regular, limit: 25)).monospacedDigit().foregroundStyle(Palette.muted)
        }
    }

    /// Sehr große Schrift: Auf der Sonne ist kein Platz, darum steht „Merkt sich Ihre Bettzeit“ gleich darunter.
    private var diaryText: some View {
        Text(T("home.sun.night") + ".").font(Typo.scaled(17, weight: .regular, limit: 26)).foregroundStyle(Palette.ink)
            .fixedSize(horizontal: false, vertical: true)
            .accessibilityHidden(true)
    }

    /// Niemand soll glauben, ohne diesen Tipp bliebe es still. VoiceOver liest den Satz schon auf der Sonne.
    private var anywayText: some View {
        Text(T("home.sun.anyway")).font(Typo.scaled(16, weight: .regular, limit: isBig ? 26 : 22))
            .foregroundStyle(isBig ? Palette.ink : Palette.muted)
            .fixedSize(horizontal: false, vertical: true)
            .accessibilityHidden(true)
    }

    private func stateText(_ text: String, limit: CGFloat) -> some View {
        Text(text).font(Typo.scaled(28, weight: .semibold, limit: limit)).foregroundStyle(Palette.ink)
            .minimumScaleFactor(0.6)
            .fixedSize(horizontal: false, vertical: true)
            .accessibilityAddTraits(.isHeader)
    }

    private var sunTitle: String { isSet ? T("sleep.button") : T("home.sun.sub") }
    private func tapSun() { if isSet { onNight() } else { onAlarm() } }

    /// Die Sonne ist der Knopf. Nur ihre sichtbare Fläche ist antippbar. Direkt nach dem Stellen nimmt sie kurz keinen Tipp an
    /// (`NightStart.tapLock`), sonst begänne ein Doppeltipp die Nacht.
    private func sun(radius: CGFloat) -> some View {
        let visible = isBig ? 0.66 : Self.eveningVisible
        let shown = 2 * radius * CGFloat(visible)
        return ZStack(alignment: .bottom) {
            if !isBig { rings(radius: radius, lift: shown - radius) }
            Button(action: tapSun) {
                SunDisc(visible: visible, radius: radius, isEvening: true)
                    .overlay(alignment: .bottom) { sunText(radius: radius).frame(height: shown) }
                    .contentShape(SunShape(visible: visible))
                    .frame(height: shown, alignment: .bottom)
            }
            .buttonStyle(SunButtonStyle())
            .accessibilityElement(children: .ignore)
            .accessibilityLabel(isSet ? [T("sleep.button"), T("home.sun.night"), T("home.sun.anyway")].joined(separator: ". ") : T("alarm.set", clock))
            .accessibilityAddTraits(.isButton)
            .accessibilityAction(.default, tapSun)
            Rectangle().fill(Palette.skyline).frame(height: 2).allowsHitTesting(false).accessibilityHidden(true)
        }
        .frame(maxWidth: .infinity)
    }

    /// Der Ton, der kommt: je vier Minuten sanfter Anstieg ein Ring, wie auf der Weckzeit-Seite. Grau, solange nichts gestellt ist.
    private func rings(radius: CGFloat, lift: CGFloat) -> some View {
        ToneRings(count: SunScene.rings(window: isSet ? engine.currentWindow : window), radius: radius, lift: lift,
                         scale: Metrics.homeRingScale(radius: radius), color: isSet ? Palette.accent : Palette.ringIdle)
            .frame(maxWidth: .infinity)
            .frame(height: Metrics.homeSceneHeight(radius: radius))
            .clipped()
            .allowsHitTesting(false)
    }

    /// Ein einzelnes langes Wort („Welterusten“) wird kleiner statt getrennt, mehrere brechen um.
    static func sunLines(_ text: String) -> Int { text.contains(" ") ? 2 : 1 }

    private func sunText(radius: CGFloat) -> some View {
        // Auf kleinen iPhones ist die Sonne kleiner: Dort bleibt mit kleinerem Titel Platz für die Zeile darunter.
        let isSmall = radius < 100
        return VStack(spacing: 4) {
            Text(sunTitle).font(Typo.scaled(isSmall ? 26 : 32, weight: .semibold, limit: isBig ? 48 : (isSmall ? 28 : 36)))
                .lineLimit(Self.sunLines(sunTitle))
            if isSet, !isBig {
                Text(T("home.sun.night")).font(Typo.scaled(16, weight: .regular, limit: 18)).lineLimit(1)
            }
        }
        .minimumScaleFactor(0.5)
        .multilineTextAlignment(.center)
        .foregroundStyle(Palette.onAccent)
        // Oben ist die Sonne schmal: Große Wörter bleiben innerhalb ihres Randes.
        .frame(maxWidth: radius * (isBig ? 1.5 : 1.74))
    }

    private var eveningLabel: String {
        openNight == nil ? Self.eveningTitle(EveningDraft.notes(from: evening)) : T("home.last.add")
    }

    private var secondaryLabel: String { isSet ? T("night.off") : T("home.free") }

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
    private var secondaryWay: some View { Button(action: secondary) { WayLabel(text: secondaryLabel) }.buttonStyle(.plain) }

    /// Fehlt noch das Gefühl der letzten Nacht, geht das vor.
    private func openEvening() {
        if let openNight { onOpenNight(openNight) } else { showEvening = true }
    }

    /// Gestellt: ausschalten, mit Rückfrage. Sonst eine Nacht ohne Wecker.
    private func secondary() {
        if isSet { confirmOff = true } else { onFree() }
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
