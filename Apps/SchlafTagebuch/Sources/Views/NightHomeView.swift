import SwiftUI
import SwiftData
import PhotoCore

/// Startseite „Nacht“ mit zwei Zuständen. Nicht gestellt: Uhrzeit und Tonringe grau, die Sonne ist der Knopf und stellt den Wecker.
/// Gestellt: Uhrzeit kräftig, Haken, darunter, wann er leise und wann er laut ist; statt des Knopfs eine kleinere, halbe Sonne mit Ringen.
/// „Bettzeit merken“ steht darunter als ruhiger Knopf mit dunklem Rand: Erst dieser Tipp beginnt die Nacht, er ist freiwillig. Daneben lässt sich der Wecker ausschalten,
/// bei sehr großer Schrift hinter „Ändern“.
struct NightHomeView: View {
    /// Wecker stellen oder die gestellte Zeit ändern (nach dem Speichern der Einstellungen).
    let onAlarm: (AlarmDraft?) -> Void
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
    @State private var confirmOff = false
    @AppStorage(LookVariant.key) private var look = ""
    /// Nur neue Gestaltung: Höhen der Schrift über der Sonne und des Inhalts unter dem Tal, Finger auf der Sonne, Seite gerollt.
    @State private var skyText: CGFloat = 0
    @State private var idleGround: CGFloat = 0
    @State private var setGround: CGFloat = 0
    @State private var isPressed = false
    @State private var isScrolled = false
    /// Nur neue Gestaltung: Gestellt, aber iOS hat keine Sicherung angenommen (`OpenOnly`). Höhe des Inhalts unter dem Bild dazu.
    @State private var isOpenOnly = false
    @State private var openOnlyGround: CGFloat = 0

    /// So viel der Sonne steht über dem Horizont, als Knopf und beim Klingeln.
    static let sunVisible = 0.88
    /// Gestellt: halb, wie auf der Weckzeit-Seite.
    static let setVisible = 0.5
    /// Höhe des Morgenlichts über dem Horizont. Solange nichts gestellt ist, bleibt es blass (`idleGlow`).
    static let glowHeight: CGFloat = 180
    static let idleGlow = 0.45

    private var isBig: Bool { typeSize.isAccessibilitySize }
    private var isSet: Bool { engine.isSet }
    /// Gestellte Weckzeit, sonst die aus den Einstellungen.
    private var clock: String {
        if isSet, let alarm = engine.currentAlarm { return alarm.local(date: .omitted, time: .shortened) }
        return SleepMath.clockLabel(minutesOfDay: hour * 60 + minute)
    }
    /// Letzte Nacht, wenn ihr Gefühl noch fehlt. Ein Schläfchen danach verdeckt sie nicht.
    private var openNight: Night? { Self.open(nights) }

    /// `nights`: neueste zuerst.
    static func open(_ nights: [Night]) -> Night? {
        let finished = nights.filter { $0.wakeTime != nil }, naps = finished.napIDs
        let latest = [finished.first { !naps.contains($0.id) }, finished.first].compactMap { $0 }
        return latest.first { $0.feeling == 0 }
    }

    /// Tagsüber geht die offene Nacht vor. Ab dem Abend stehen beide Wege da: Sonst sperrte ein „Später“ vom Morgen die Notiz für heute.
    static func showsEvening(hasOpenNight: Bool, now: Date, calendar: Calendar = TextLanguage.calendar) -> Bool {
        let hour = calendar.component(.hour, from: now)
        return !hasOpenNight || hour >= 17 || hour < 6
    }

    private var notes: Binding<Set<EveningNote>> {
        Binding(get: { Set(EveningDraft.notes(from: evening)) }, set: { evening = EveningDraft.encode($0) })
    }

    /// Nur Mitteilungen stehen als Sicherung: was sie können. Mit Ersatzwecker `nil`.
    static func limit(_ safety: AlarmEngine.Safety) -> String? { safety.system == nil ? NightScreen.backup(safety) : nil }

    /// „Klingelt sicher“ nur, wenn das Recht erteilt ist und iOS den System-Wecker wirklich angenommen hat.
    static func sure(_ safety: AlarmEngine.Safety, permission: SystemWake.Permission) -> String? {
        guard permission == .allowed, safety.checked, let system = safety.system else { return nil }
        return T("safety.sure", system.local(date: .omitted, time: .shortened))
    }

    /// Gestellt, aber iOS hat weder Ersatzwecker noch Mitteilung angenommen. Vor der Antwort von iOS noch nicht.
    static func lacksBackup(_ safety: AlarmEngine.Safety) -> Bool { safety.checked && safety.isEmpty }

    /// Unter dem gestellten Wecker: dass er sicher klingelt, sonst was fehlt.
    private var backupText: String? {
        // Bildschirmfotos zeigen wie `SafetyLevel.current` den Normalfall nach erteilter Erlaubnis.
        let isShot = UserDefaults.standard.bool(forKey: "seedDemo")
        let permission: SystemWake.Permission = isShot ? .allowed : SystemWake.permission
        return Self.sure(engine.safety, permission: permission) ?? Self.limit(engine.safety)
    }

    /// „Morgen, Samstag“; nach Mitternacht „Heute, Samstag“.
    static func dayTitle(alarm: Date, now: Date, calendar: Calendar = TextLanguage.calendar) -> String {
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
            if !isBold {
                classicPage(proxy)
            } else if isSet, isOpenOnly {
                openOnlyPage(proxy)
            } else {
                boldPage(proxy)
            }
        }
        .onChange(of: engine.safety, initial: true) { _, safety in isOpenOnly = OpenOnly.holds(safety, before: isOpenOnly) }
        .animation(reduceMotion ? nil : .easeInOut(duration: 0.25), value: isSet)
        .nachtBackground()
        .sheet(isPresented: $showEvening) { EveningSheet(title: T("evening.title"), detail: T("evening.sub"), selection: notes) }
        .fullScreenCover(isPresented: $showAlarm) {
            AlarmPage(running: isSet ? engine.currentAlarm : nil, canTurnOff: isSet) { onAlarm($0) }
        }
        .fullScreenCover(isPresented: $showFacts) { AlarmFactsSheet() }
        .confirmationDialog(T("night.wake.confirm", clock), isPresented: $confirmOff, titleVisibility: .visible) {
            Button(T("night.off"), role: .destructive) {
                // Hat es inzwischen geklingelt oder begann die Nacht, gilt die Frage nicht mehr.
                if engine.isSet { engine.stop() }
            }
            Button(T("common.cancel"), role: .cancel) {}
        }
        // Nur für Bildschirmfotos: `-shotOpen settings|change|evening|ownNotes|facts`.
        .onAppear {
            switch UserDefaults.standard.string(forKey: "shotOpen") {
            case "settings": showAlarm = true
            case "change": Task { showAlarm = true }
            case "evening", "ownNotes": showEvening = true
            case "facts": showFacts = true
            default: break
            }
        }
    }

    // MARK: Aufbau

    private func classicPage(_ proxy: GeometryProxy) -> some View {
        ScrollView {
            if isBig { big(size: proxy.size).steadyIndicator(height: proxy.size.height) } else { regular(size: proxy.size) }
        }
        .softBottom(onlyBig: true)
        .shotScroll()
        .scrollIndicators(isBig ? .hidden : .automatic)
        .scrollBounceBehavior(.basedOnSize)
        .coordinateSpace(name: SteadyIndicator.space)
    }

    private func regular(size: CGSize) -> some View {
        let ground = Metrics.belowHorizon - Metrics.tabBar
        // Die Sonne behält beim Stellen ihr Maß, nur der Horizont steigt.
        let radius = Metrics.homeSunRadius(width: size.width, above: size.height - ground)
        let below = isSet ? ground + Metrics.setLift : ground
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
                    bedButton.padding(.top, Metrics.setGaps.button)
                    anywayText.multilineTextAlignment(.center).padding(.top, Metrics.setGaps.note)
                }
                ways.padding(.top, isSet ? Metrics.setGaps.ways : 14)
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
        // Kleinstes iPhone: Uhr, Abstände und Sonne knapper, damit „Wecker stellen“ ganz im ersten Bild steht.
        let isShort = size.height < 640 && !isSet
        return VStack(alignment: .leading, spacing: 0) {
            VStack(alignment: .leading, spacing: 0) {
                VStack(alignment: .leading, spacing: 0) {
                    clockBlock(isShort ? 90 : 113)
                    state.padding(.top, isSet ? 12 : (isShort ? 8 : 16))
                }
                .padding(.horizontal, Metrics.side)
                sun(radius: min(isSet ? 118 : (isShort ? 116 : 150), (size.width - 28) / 2)).padding(.top, isSet ? 16 : (isShort ? 8 : 24))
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
            // In der neuen Gestaltung steht „Ändern“ oben neben dem Tag.
            if !isBold { Button { showAlarm = true } label: { bigRow(T("home.alarm.change"), line: isSet) } }
            if let openNight { Button { onOpenNight(openNight) } label: { bigRow(openLabel(openNight)) } }
            if showsEvening { Button { showEvening = true } label: { bigRow(eveningLabel) } }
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
    private var alarmBlock: some View { clockBlock(113) }

    private func clockBlock(_ bigClock: CGFloat) -> some View {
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
                BigClock(text: clock, size: isBig ? bigClock : 136, color: isSet ? Palette.ink : Palette.horizon).padding(.top, isBig ? (bigClock < 113 ? 6 : 16) : 6)
                    .contentTransition(.numericText())
                    .animation(reduceMotion ? nil : .easeInOut(duration: 0.25), value: clock)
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
            setState(gap: 10)
        } else {
            VStack(alignment: .leading, spacing: 0) {
                // Ohne Kreis davor: Er sähe aus wie ein Kästchen zum Antippen. Den Haken gibt es erst, wenn er gestellt ist.
                stateText(T("home.unset"), limit: 53)
                SafetyLine().padding(.top, 4)
            }
        }
    }

    /// Haken, wann er klingelt, dann kräftig, was Sie tun, und leise, was gilt, falls die App doch ausgeht.
    private func setState(gap: CGFloat) -> some View {
        VStack(alignment: .leading, spacing: 0) {
            HStack(spacing: 12) {
                StateCircle(on: true, size: isBig ? 40 : 32)
                stateText(T("night.set"), limit: 36).lineLimit(isBig ? 1 : nil)
            }
            times.padding(.top, 4)
            keepText.padding(.top, gap)
            if !AlarmWarnings.texts(engine).isEmpty {
                AlarmWarnings(ink: Palette.ink, mark: Palette.accent).padding(.top, 12)
            }
            if Self.lacksBackup(engine.safety) { allowBackup }
        }
    }

    /// Direkt unter der Warnung „Es klingelt nur, solange Tintono offen ist.“: der Weg, das zu ändern.
    private var allowBackup: some View {
        Button { showFacts = true } label: { WayLabel(text: T("facts.allow")) }.buttonStyle(.plain)
    }

    /// Die eine Bitte, kräftig und für sich in einer Zeile. Darunter leise die Sicherung: Mit System-Wecker klingelt es auch bei beendeter App,
    /// nur eine Minute später und ohne leisen Anfang.
    private var keepText: some View {
        VStack(alignment: .leading, spacing: 4) {
            if isBig {
                keepLine(20).fixedSize(horizontal: false, vertical: true)
            } else {
                ViewThatFits(in: .horizontal) {
                    keepLine(20).lineLimit(1).fixedSize()
                    keepLine(18).lineLimit(1).fixedSize()
                    keepLine(18).fixedSize(horizontal: false, vertical: true)
                }
            }
            if let backupText {
                Text(backupText.keepingEnd).font(Typo.scaled(16, weight: .regular, limit: 24)).monospacedDigit().foregroundStyle(Palette.muted)
                    .fixedSize(horizontal: false, vertical: true)
            }
        }
    }

    private func keepLine(_ size: CGFloat) -> some View {
        Text(T("night.keep")).font(Typo.scaled(size, weight: .semibold, limit: 26)).foregroundStyle(Palette.ink)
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
            .font(Typo.scaled(17, weight: .regular, limit: 25)).monospacedDigit().foregroundStyle(Palette.ink)
        }
    }

    /// „Bettzeit merken“: der eine nächste Schritt. Dass es auch ohne ihn klingelt, steht direkt darunter.
    private var bedButton: some View {
        Button(action: onNight) {
            Text(T("sleep.button")).lineLimit(isBig ? 2 : 1).minimumScaleFactor(0.7)
        }
        .buttonStyle(MainButtonStyle(height: Metrics.bedButton, fill: Palette.ground, ink: Palette.ink, border: Palette.ink))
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
            Button { onAlarm(nil) } label: {
                SunDisc(visible: visible, radius: radius)
                    .overlay(alignment: .bottom) { sunText(radius: radius).frame(height: shown).opacity(hidesSunText ? 0 : 1) }
                    .contentShape(SunShape(visible: visible))
                    .frame(height: shown, alignment: .bottom)
            }
            .buttonStyle(SunButtonStyle())
            .allowsHitTesting(!isSet)
            .accessibilityElement(children: .ignore)
            .accessibilityLabel(T("alarm.set", clock))
            .accessibilityAddTraits(.isButton)
            .accessibilityAction { onAlarm(nil) }
            .accessibilityHidden(isSet)
            Rectangle().fill(Palette.skyline).frame(height: 2).allowsHitTesting(false).accessibilityHidden(true)
        }
        .frame(maxWidth: .infinity)
        // Das Licht liegt hinter allem, auch hinter der Schrift darüber.
        .background(alignment: .bottom) { HorizonGlow().frame(height: Self.glowHeight).opacity(isSet ? 1 : Self.idleGlow) }
        .zIndex(-1)
    }

    /// Unter dem Blatt der Abend-Notizen ohne Wort: Sonst ragten halbe Buchstaben über seine Kante.
    private var hidesSunText: Bool { isSet || showEvening }

    /// Der Ton, der kommt: je vier Minuten sanfter Anstieg ein Ring, wie auf der Weckzeit-Seite. Grau, solange nichts gestellt ist.
    /// Gestellt ist das Bild niedriger; der freie Platz darüber gehört dem Text.
    private func rings(button: CGFloat, radius: CGFloat, lift: CGFloat) -> some View {
        let count = SunScene.rings(window: isSet ? engine.currentWindow : window)
        let scale = isSet ? Metrics.setRingScale(radius: button) : Metrics.homeRingScale(radius: button)
        return ToneRings(count: count, radius: radius, lift: lift, scale: scale, color: isSet ? Palette.accent : Palette.ringIdle)
            .frame(maxWidth: .infinity)
            .frame(height: isSet ? Metrics.setSceneHeight(radius: button) : Metrics.homeSceneHeight(radius: button), alignment: .bottom)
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

    /// Neue Gestaltung: eine dunkle Taste auf der Sonne, sonst sähe das Bild nur nach Bild aus. Die ganze Sonne nimmt den Tipp an.
    private func sunPill(radius: CGFloat) -> some View {
        let title = T("home.sun.sub")
        return HStack(spacing: 8) {
            if radius >= 120, !isBig { Image(systemName: "alarm").font(.system(size: 19, weight: .semibold)) }
            Text(title).font(Typo.scaled(radius < 100 ? 18 : 20, weight: .semibold, limit: isBig ? 34 : 24))
                .lineLimit(isBig ? Self.sunLines(title) : 1)
                .minimumScaleFactor(0.6)
                .multilineTextAlignment(.center)
        }
        .foregroundStyle(Color.white)
        .padding(.horizontal, radius < 100 ? 14 : 20)
        .padding(.vertical, 10)
        .frame(minHeight: 54)
        .background(Palette.onAccent, in: RoundedRectangle(cornerRadius: 27, style: .continuous))
        .frame(maxWidth: radius * 1.8)
    }

    private var eveningLabel: String { Self.eveningTitle(EveningDraft.notes(from: evening)) }
    private func openLabel(_ night: Night) -> String { T(nights.napIDs.contains(night.id) ? "kind.nap" : "home.last.add") }
    private var showsEvening: Bool { Self.showsEvening(hasOpenNight: openNight != nil, now: ShotClock.now()) }

    private var secondaryLabel: String { isSet ? T("night.off") : T("home.free") }

    /// Zwei ruhige Nebenwege unter dem Horizont, links und rechts; passen die Wörter nicht, untereinander.
    private var ways: some View {
        ViewThatFits(in: .horizontal) {
            HStack(spacing: 0) {
                eveningWays
                Spacer(minLength: 16)
                secondaryWay
            }
            VStack(alignment: .leading, spacing: 0) {
                eveningWays
                secondaryWay
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
    }

    private var eveningWays: some View {
        VStack(alignment: .leading, spacing: 0) {
            if let openNight { Button { onOpenNight(openNight) } label: { WayLabel(text: openLabel(openNight)) } }
            if showsEvening { Button { showEvening = true } label: { WayLabel(text: eveningLabel) } }
        }
        .buttonStyle(.plain)
    }

    private var secondaryWay: some View { Button(action: secondary) { WayLabel(text: secondaryLabel) }.buttonStyle(.plain) }

    /// Gestellt: ausschalten, mit Rückfrage. Sonst eine Nacht ohne Wecker.
    private func secondary() {
        if isSet { confirmOff = true } else { onFree() }
    }
}

// MARK: Neue Gestaltung

/// Ein Bild statt Ringen und Linie: Die Sonne über dem Tal ist der Knopf „Wecker stellen“, die Weckzeit so lange grau. Gestellt steht die Sonne
/// halb hinter dem Kamm und die Weckzeit kräftig da; unter dem Tal folgen Haken, Zeiten, Schutzhinweis und „Bettzeit merken“.
/// „Ändern“ und der Abend stehen immer im ersten Bild, nicht gestellt auch die Nacht ohne Wecker.
extension NightHomeView {
    private var isBold: Bool { LookVariant.make(look) == .bold }

    private func boldPage(_ proxy: GeometryProxy) -> some View {
        let size = proxy.size, top = proxy.safeAreaInsets.top
        let plan = DawnNight.make(size: size, text: skyText, ground: groundHeight, isSet: isSet, isBig: isBig)
        return ScrollView {
            VStack(spacing: 0) {
                boldText(height: size.height)
                    .readsHeight($skyText)
                    .frame(height: plan.horizon, alignment: .top)
                    .overlay(alignment: .bottom) { if !isSet { boldSun(radius: plan.radius) } }
                boldGround(plan)
                if isBig {
                    bigWays.padding(.top, 8).padding(.bottom, Metrics.softEdge(isBig: true))
                }
            }
            .skyPicture(top: top) { boldPicture(plan, width: size.width, top: top) }
            .tracksScroll($isScrolled)
        }
        .coordinateSpace(name: SkyPage.space)
        .softBottom(onlyBig: true)
        .shotScroll()
        .scrollBounceBehavior(.basedOnSize)
        .modifier(SkyPage(isScrolled: isScrolled))
    }

    /// Gemessener Inhalt unter dem Tal; vor der ersten Messung ein üblicher Wert, damit nichts springt.
    private var groundHeight: CGFloat {
        if isSet { return setGround > 0 ? setGround : 290 }
        if isBig { return 0 }
        return idleGround > 0 ? idleGround : 54
    }

    /// Die eine Bewegung der Seite: Beim Stellen sinkt die Sonne, beim Ausschalten steigt sie wieder.
    private func boldPicture(_ plan: DawnNight, width: CGFloat, top: CGFloat) -> some View {
        let horizon = top + plan.horizon
        // Das Bild endet kurz vor Text und Knöpfen.
        let start = plan.hill * (isSet ? 0.35 : 0.45), length = plan.hill - start - 6
        let radius = plan.radius * (isPressed && !reduceMotion ? 0.97 : 1)
        return DawnPicture(width: width, horizon: horizon, fadeStart: start, fadeLength: length, isDusk: isSet) {
            DawnSun(center: CGPoint(x: width / 2, y: horizon - plan.lift), radius: radius)
        }
        .animation(reduceMotion ? nil : .easeOut(duration: 0.12), value: isPressed)
        .animation(reduceMotion ? nil : .easeInOut(duration: 0.9), value: plan)
    }

    private func boldText(height: CGFloat) -> some View {
        // Sehr große Schrift: Tag in einer Zeile neben „Ändern“, Hinweis knapper; auf dem kleinsten iPhone auch Uhr und Stand. So steht „Wecker stellen“
        // ganz im ersten Bild, über dem weichen Auslauf.
        let isTight = isBig && !isSet && height < 640
        let warns = isSet && isOpenOnly
        let clockSize: CGFloat = isBig ? (isTight || warns ? 90 : 113) : (warns ? OpenOnly.clock(height: height) : min(168, height * 0.215))
        return VStack(alignment: .leading, spacing: 0) {
            Button { showAlarm = true } label: {
                VStack(alignment: .leading, spacing: 0) {
                    TimelineView(.everyMinute) { timeline in
                        HStack(alignment: .center, spacing: 12) {
                            Text(day(now: ShotClock.now(timeline.date)))
                                .font(Typo.scaled(20, weight: .semibold, limit: 36))
                                .lineLimit(isBig ? 1 : nil)
                                .multilineTextAlignment(.leading)
                                .minimumScaleFactor(isBig ? 0.45 : 0.6)
                                .fixedSize(horizontal: false, vertical: true)
                            Spacer(minLength: 0)
                            PillLabel(text: T("morning.times.hint"), fill: Palette.skyButton).fixedSize()
                        }
                        .foregroundStyle(Palette.ink)
                    }
                    .frame(minHeight: 44)
                    // Grau und dünn heißt: noch nicht gestellt. Gestellt führt sie die Seite an.
                    BigClock(text: clock, size: clockSize, color: isSet ? Palette.ink : Palette.skyIdle,
                             weight: isSet ? .regular : .light)
                        .padding(.top, isBig && !isTight ? 16 : 6)
                        .contentTransition(.numericText())
                        .animation(reduceMotion ? nil : .easeInOut(duration: 0.25), value: clock)
                }
                .frame(maxWidth: .infinity, alignment: .leading)
                .contentShape(Rectangle())
            }
            .buttonStyle(.plain)
            .accessibilityHint(T("home.alarm.hint"))
            if !isSet {
                Text(T("home.unset")).font(Typo.scaled(22, weight: .semibold, limit: isTight ? 34 : 40)).foregroundStyle(Palette.ink)
                    .lineLimit(isTight ? 1 : nil)
                    .minimumScaleFactor(0.6)
                    .fixedSize(horizontal: false, vertical: true)
                    .accessibilityAddTraits(.isHeader)
                    .padding(.top, isTight ? 8 : 14)
                SafetyLine(limit: isBig ? 26 : nil).padding(.top, 4)
            } else if warns {
                Text(T("only.title")).font(Typo.scaled(height < 640 ? 23 : 28, weight: .semibold, limit: 36)).foregroundStyle(Palette.ink)
                    .fixedSize(horizontal: false, vertical: true)
                    .accessibilityAddTraits(.isHeader)
                    .padding(.top, height < 640 ? 10 : 14)
            }
        }
        .padding(.horizontal, Metrics.side)
        .padding(.top, 4)
    }

    /// Der Hauptknopf: genau die sichtbare Sonne. Gezeichnet wird sie im Bild dahinter, damit der Kamm vor ihr steht.
    private func boldSun(radius: CGFloat) -> some View {
        let shown = 2 * radius * CGFloat(DawnNight.visible)
        // Das Wort steht etwas über der Mitte der ganzen Sonne.
        let word = shown / 2 - radius * DawnNight.up - 10
        return Button { onAlarm(nil) } label: {
            sunPill(radius: radius)
                .opacity(hidesSunText ? 0 : 1)
                .offset(y: word)
                .frame(width: 2 * radius, height: shown)
                .contentShape(SunShape(visible: DawnNight.visible))
        }
        .buttonStyle(PressReportStyle(isPressed: $isPressed))
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(T("alarm.set", clock))
        .accessibilityAddTraits(.isButton)
        .accessibilityAction { onAlarm(nil) }
    }

    /// Unter dem Tal, ganz auf dem Grund. Nicht gestellt der Abend und die Nacht ohne Wecker, am unteren Rand.
    @ViewBuilder private func boldGround(_ plan: DawnNight) -> some View {
        if isBig, !isSet {
            Color.clear.frame(height: plan.hill)
        } else {
            Group {
                if isSet { boldSet(isShort: plan.isShort) } else { ways.padding(.bottom, 6) }
            }
            .padding(.horizontal, Metrics.side)
            .readsHeight(isSet ? $setGround : $idleGround)
            .padding(.top, plan.hill)
            .frame(maxWidth: .infinity, alignment: .top)
        }
    }

    /// Gestellt führt die Weckzeit oben; hier stehen nur noch zwei Stufen. Zwei Gruppen, je eine kräftige Zeile mit einer ruhigen darunter: gestellt
    /// und wann er klingelt, der Schutzhinweis mit der Sicherung. Dann „Bettzeit merken“ (sagt selbst, dass es auch ohne klingelt) und ein Nebenweg.
    /// „Wecker ausschalten“ steht hinter „Ändern“, wie bisher schon bei sehr großer Schrift.
    private func boldSet(isShort: Bool) -> some View {
        VStack(alignment: .leading, spacing: 0) {
            if isBig {
                setState(gap: 20)
                bedButton.padding(.top, 26)
                anywayText.multilineTextAlignment(.center).frame(maxWidth: .infinity).padding(.top, 8)
            } else {
                boldState(gap: isShort ? 14 : 20)
                boldBedButton.padding(.top, isShort ? 16 : 24)
                eveningWays.frame(maxWidth: .infinity).padding(.top, isShort ? 2 : 8)
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
    }

    private func boldState(gap: CGFloat) -> some View {
        VStack(alignment: .leading, spacing: 0) {
            HStack(spacing: 8) {
                StateCircle(on: true, size: 22)
                boldLine(T("night.set")).accessibilityAddTraits(.isHeader)
            }
            if let alarm = engine.currentAlarm {
                quietLine(NightScreen.times(alarm: alarm, window: engine.currentWindow)).padding(.top, 4)
            }
            boldLine(T("night.keep")).padding(.top, gap)
            if let backupText { quietLine(backupText.keepingEnd).padding(.top, 4) }
            if !AlarmWarnings.texts(engine).isEmpty {
                AlarmWarnings(ink: Palette.ink, mark: Palette.accent).padding(.top, 12)
            }
            if Self.lacksBackup(engine.safety) { allowBackup }
        }
    }

    private func boldLine(_ text: String) -> some View {
        Text(text).font(Typo.scaled(17, weight: .semibold, limit: 26)).foregroundStyle(Palette.ink)
            .fixedSize(horizontal: false, vertical: true)
    }

    private func quietLine(_ text: String) -> some View {
        Text(text).font(Typo.scaled(15, weight: .regular, limit: 24)).monospacedDigit().foregroundStyle(Palette.muted)
            .fixedSize(horizontal: false, vertical: true)
    }

    private var boldBedButton: some View {
        Button(action: onNight) { TwoLineLabel(title: T("sleep.button"), detail: T("home.sun.anyway")) }
            .buttonStyle(MainButtonStyle(height: Metrics.button, fill: Palette.ground, ink: Palette.ink, border: Palette.ink))
    }

    // MARK: Gestellt ohne Sicherung

    /// Die Warnung führt die Seite an: ein Bild mit den zwei Fällen, darunter der Weg, das zu ändern, und was bis dahin gilt. Der Abend steht unter
    /// dem ersten Bild, „Wecker ausschalten“ wie sonst hinter „Ändern“.
    private func openOnlyPage(_ proxy: GeometryProxy) -> some View {
        let size = proxy.size, top = proxy.safeAreaInsets.top
        let ground: CGFloat = openOnlyGround > 0 ? openOnlyGround : 230
        let plan = OpenOnly.make(size: size, text: skyText, ground: ground, isBig: isBig)
        return ScrollView {
            VStack(spacing: 0) {
                boldText(height: size.height)
                    .readsHeight($skyText)
                    .frame(height: plan.horizon, alignment: .top)
                openOnlyGroundView(plan, width: size.width)
                    .readsHeight($openOnlyGround)
                    .padding(.top, plan.hill)
                    .padding(.bottom, OpenOnly.bottom)
                if isBig {
                    bigWays.padding(.top, 8).padding(.bottom, Metrics.softEdge(isBig: true))
                } else if openNight != nil || showsEvening {
                    eveningWays.frame(maxWidth: .infinity).padding(.bottom, 12)
                }
            }
            .skyPicture(top: top) { OpenOnlyPicture(plan: plan, width: size.width, top: top) }
            .tracksScroll($isScrolled)
        }
        .coordinateSpace(name: SkyPage.space)
        .softBottom(onlyBig: true)
        .shotScroll()
        // Unter dem ersten Bild geht es weiter.
        .scrollIndicatorsFlash(onAppear: true)
        .modifier(SkyPage(isScrolled: isScrolled))
    }

    private func openOnlyGroundView(_ plan: OpenOnly, width: CGFloat) -> some View {
        VStack(spacing: 0) {
            OpenOnlyCaptions(width: width)
            VStack(spacing: 0) {
                BackupWay(isShort: plan.isShort) { showFacts = true }
                if !AlarmWarnings.texts(engine, withSafety: false).isEmpty {
                    AlarmWarnings(ink: Palette.ink, mark: Palette.accent, withSafety: false)
                        .frame(maxWidth: .infinity, alignment: .leading)
                        .padding(.top, 14)
                }
                openOnlyBed(isShort: plan.isShort).padding(.top, plan.isShort ? 4 : 15)
            }
            .padding(.horizontal, Metrics.side)
            .padding(.top, plan.isShort ? 16 : 26)
        }
    }

    /// Freiwillig und deshalb leiser als der Weg darüber; auf dem kleinen iPhone nur Wort und Pfeil.
    @ViewBuilder private func openOnlyBed(isShort: Bool) -> some View {
        if isShort, !isBig {
            Button(action: onNight) { WayLabel(text: T("sleep.button")) }
                .buttonStyle(.plain)
                .accessibilityHint(T("home.sun.anyway"))
        } else {
            bedButton
        }
    }
}

/// Meldet den Finger auf dem Knopf weiter: Die Sonne liegt im Bild dahinter und wird dort kleiner.
private struct PressReportStyle: ButtonStyle {
    @Binding var isPressed: Bool

    func makeBody(configuration: Configuration) -> some View {
        configuration.label.onChange(of: configuration.isPressed) { _, now in isPressed = now }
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
    /// Größte Schrift des Hinweises; ohne Angabe die übliche.
    var limit: CGFloat?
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
                Text(level.line).font(Typo.scaled(17, weight: .semibold, limit: limit))
                    .fixedSize(horizontal: false, vertical: true)
                HStack(spacing: 7) {
                    Text(T("facts.allow")).font(Typo.scaled(17, weight: .regular, limit: limit))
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
            let shot = UserDefaults.standard.string(forKey: "shotSafety")
            #if DEBUG
            // `-shotSafety open`: noch nie gefragt.
            if shot == "open" { return .open }
            #endif
            return shot == "none" ? .missing : .system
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
