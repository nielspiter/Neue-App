import SwiftUI
import SwiftData
import PhotoCore

/// Eine laufende Nacht: Nachtbildschirm (dunkel, Weckzeit, Wecker) → Wecker aus → Morgen-Eintrag. Der Wecker läuft schon, wenn diese
/// Ansicht erscheint (`NightStart`). Klingelt es, ohne dass „Bettzeit merken“ getippt war, dient sie ab dem ersten Ton (`night == nil`).
struct NightFlowView: View {
    let night: Night?
    /// Gerade mit „Bettzeit merken“ begonnen; sonst läuft die Nacht nach einem Neustart der App weiter.
    let isNew: Bool
    let onFinish: (Night?) -> Void

    @Environment(\.modelContext) private var context
    @Environment(AlarmEngine.self) private var engine
    @Environment(\.colorScheme) private var colorScheme
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @AppStorage(AlarmSettings.snoozeKey) private var snooze = 9
    @State private var isChanging = false
    /// Gestellte Weckzeit als Kopie: Die Nacht selbst kann beim Verwerfen schon gelöscht sein, während die Ansicht noch schließt.
    @State private var alarmTime: Date?

    init(night: Night?, alarmTime: Date?, isNew: Bool, onFinish: @escaping (Night?) -> Void) {
        self.night = night
        self.isNew = isNew
        self.onFinish = onFinish
        _alarmTime = State(initialValue: alarmTime)
    }

    var body: some View {
        NightScreen(alarmTime: alarmTime, snooze: snooze, isNew: isNew,
                    startsLight: isNew && colorScheme == .light && !reduceMotion && LookVariant.current == .classic,
                    onChange: { isChanging = true }, onBack: night == nil ? nil : { back() }, onStop: { finish() }, onCancel: cancel)
            .fullScreenCover(isPresented: $isChanging) {
                AlarmPage(running: engine.currentAlarm) { draft in
                    NightStart.change(night, to: draft, in: context, engine: engine)
                    alarmTime = engine.goal
                }
                .preferredColorScheme(.dark)
            }
            .onAppear {
                if let night, !engine.isRunning {
                    engine.resume(NightState.load() ?? NightState(startedAt: night.bedtime, alarm: night.alarmTime, window: 0))
                }
                UIApplication.shared.isIdleTimerDisabled = engine.currentAlarm != nil
            }
            .onReceive(NotificationCenter.default.publisher(for: AlarmEngine.stoppedBySystem, object: engine)) { note in
                // Ohne begonnene Nacht übernimmt `RootView`.
                guard night != nil else { return }
                finish(at: note.userInfo?[AlarmEngine.stoppedAtKey] as? Date ?? .now)
            }
    }

    private func finish(at wake: Date = .now) {
        UIApplication.shared.isIdleTimerDisabled = false
        guard let night else {
            onFinish(NightStart.wake(in: context, engine: engine, now: wake))
            return
        }
        // Vor dem Beenden: danach kennt der Wecker seine Weckzeit nicht mehr. Nach „Aufstehen“ am Ersatzwecker ist sie schon weg, der Tipp zählt.
        let up = NightRecovery.gotUp(bedtime: night.bedtime, alarm: engine.currentAlarm, tapped: wake)
        engine.stop()
        NightStart.getUp(night, at: up.wake, isGuess: up.isGuess, in: context)
        onFinish(night)
    }

    /// „Noch nicht im Bett“: zurück zur Startseite, der Wecker bleibt gestellt.
    private func back() {
        guard let night else { return }
        UIApplication.shared.isIdleTimerDisabled = false
        NightStart.backToSet(night, in: context, engine: engine)
        onFinish(nil)
    }

    private func cancel() {
        engine.stop()
        UIApplication.shared.isIdleTimerDisabled = false
        if let night { NightStart.discard(night, in: context) }
        onFinish(nil)
    }
}

/// Abend-Notizen, die schon vor „Bettzeit merken“ gewählt sind. Gelten nur für den laufenden Abend und wandern dann in die Nacht.
enum EveningDraft {
    static let hours = 18.0

    static func encode(_ notes: Set<EveningNote>, now: Date = .now) -> String {
        guard !notes.isEmpty else { return "" }
        let names = EveningNote.encode(EveningNote.ordered(notes))
        return "\(Int(now.timeIntervalSince1970))|\(names)"
    }

    static func notes(from raw: String, now: Date = .now) -> [EveningNote] {
        let parts = raw.split(separator: "|")
        guard parts.count == 2, let saved = Double(parts[0]) else { return [] }
        let age = now.timeIntervalSince1970 - saved
        guard age > -60, age < hours * 3600 else { return [] }
        return EveningNote.decode(parts[1])
    }

    /// Notizen für die beginnende Nacht; danach ist der Zettel leer.
    static func take(_ defaults: UserDefaults = .standard, now: Date = .now) -> [EveningNote] {
        let notes = notes(from: defaults.string(forKey: AlarmSettings.eveningKey) ?? "", now: now)
        defaults.removeObject(forKey: AlarmSettings.eveningKey)
        return notes
    }
}

/// Abend-Notizen: freiwillig, von der Startseite (für heute) oder aus dem Morgen-Eintrag (für gestern).
struct EveningSheet: View {
    let title: String
    var detail: String?
    @Binding var selection: Set<EveningNote>
    @Environment(\.dismiss) private var dismiss
    @AppStorage(AlarmSettings.ownNotesKey) private var own = ""
    /// Ein Tipp auf eine eigene Notiz nimmt sie jetzt aus der Auswahl.
    @State private var isRemoving = UserDefaults.standard.string(forKey: "shotOpen") == "ownNotes"

    var body: some View {
        FittedSheet {
            VStack(alignment: .leading, spacing: 18) {
                // Ein „Fertig“ genügt: Beim Entfernen beendet es erst das Entfernen, sonst schließt es das Blatt.
                SheetHeader(title: title) {
                    if isRemoving, !EveningNote.decode(own).isEmpty { isRemoving = false } else { dismiss() }
                }
                if let detail {
                    Text(detail).font(Typo.text(16)).foregroundStyle(Palette.muted)
                        .fixedSize(horizontal: false, vertical: true)
                }
                NoteChips(selection: $selection, isRemoving: $isRemoving)
            }
            .padding(.horizontal, Metrics.side)
            .padding(.vertical, 20)
            .frame(maxWidth: .infinity, alignment: .leading)
        }
    }
}

/// Auswahl der Abend-Notizen als Chips, zuletzt „+ Eigene Notiz“. „Eigene Notizen entfernen“ steht als Wort darunter; gedrückt halten geht auch.
struct NoteChips: View {
    @Binding var selection: Set<EveningNote>
    @AppStorage(AlarmSettings.ownNotesKey) private var own = ""
    @State private var isAdding = false
    @State private var name = ""
    @Binding var isRemoving: Bool
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            FlowLayout(spacing: 8) {
                ForEach(OwnNotes.choices(own, selected: selection)) { note in
                    if note.isOwn, removes, isListed(note) {
                        Button { remove(note) } label: { ChipLabel(text: "× " + note.title, on: false) }
                            .buttonStyle(.plain)
                            .accessibilityLabel(note.title)
                            .accessibilityHint(T("note.own.remove"))
                    } else if note.isOwn {
                        chip(note).contextMenu {
                            Button(T("note.own.remove"), role: .destructive) { remove(note) }
                        }
                    } else {
                        chip(note)
                    }
                }
                if EveningNote.decode(own).count < OwnNotes.limit {
                    Button {
                        name = ""
                        isRemoving = false
                        isAdding = true
                    } label: { ChipLabel(text: "+ " + T("note.own"), on: false) }
                    .buttonStyle(.plain)
                    .accessibilityLabel(T("note.own"))
                }
            }
            if hasOwn {
                if removes {
                    Text(T("note.own.hint")).font(Typo.text(15)).foregroundStyle(Palette.muted)
                        .fixedSize(horizontal: false, vertical: true)
                }
                if !removes {
                    Button { isRemoving = true } label: {
                        Text(T("note.own.edit")).font(Typo.text(15, bold: true)).foregroundStyle(Palette.ink)
                            .multilineTextAlignment(.leading)
                            .fixedSize(horizontal: false, vertical: true)
                            .frame(minWidth: 44, minHeight: 44, alignment: .leading)
                            .contentShape(Rectangle())
                    }
                    .buttonStyle(.plain)
                }
            }
        }
        .alert(T("note.own"), isPresented: $isAdding) {
            TextField(T("note.own.example"), text: $name)
            Button(T("common.done"), action: add)
            Button(T("common.cancel"), role: .cancel) {}
        }
    }

    private var hasOwn: Bool { !EveningNote.decode(own).isEmpty }
    private var removes: Bool { isRemoving && hasOwn }
    /// Steht sie noch in der Auswahl? Sonst gehört sie nur zu dieser Nacht und lässt sich wie jede andere abwählen.
    private func isListed(_ note: EveningNote) -> Bool { EveningNote.decode(own).contains(note) }

    private func chip(_ note: EveningNote) -> some View {
        let on = selection.contains(note)
        return Button {
            if on { selection.remove(note) } else { selection.insert(note) }
        } label: { ChipLabel(text: note.title, on: on) }
        .buttonStyle(.plain)
        .accessibilityAddTraits(on ? .isSelected : [])
    }

    /// Neu angelegt gilt gleich für diesen Abend.
    private func add() {
        withAnimation(reduceMotion ? nil : .easeOut(duration: 0.2)) {
            guard let note = OwnNotes.add(name, to: &own) else { return }
            selection.insert(note)
        }
    }

    private func remove(_ note: EveningNote) {
        withAnimation(reduceMotion ? nil : .easeOut(duration: 0.2)) {
            OwnNotes.remove(note, from: &own)
            _ = selection.remove(note)
        }
    }
}

/// Was den gestellten Wecker gerade gefährdet; nur, was zutrifft. Auf der Startseite und auf dem Nachtbildschirm dieselben Sätze.
struct AlarmWarnings: View {
    let ink: Color
    let mark: Color
    /// `false`, wo die fehlende Sicherung schon als Überschrift dasteht (`OpenOnly`).
    var withSafety = true
    @Environment(AlarmEngine.self) private var engine

    @MainActor
    static func texts(_ engine: AlarmEngine, isShot: Bool = UserDefaults.standard.bool(forKey: "seedDemo"), withSafety: Bool = true) -> [String] {
        var texts: [String] = []
        if engine.volumeTooLow, !isShot { texts.append(T("night.warn.volume")) }
        if engine.playsElsewhere, !isShot { texts.append(T("night.warn.route")) }
        if withSafety, engine.safety.checked, engine.safety.isEmpty { texts.append(T("night.safety.none")) }
        return texts
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 10) {
            ForEach(Self.texts(engine, withSafety: withSafety), id: \.self) { text in
                HStack(alignment: .firstTextBaseline, spacing: 10) {
                    Image(systemName: "exclamationmark.triangle.fill").foregroundStyle(mark)
                    Text(text).foregroundStyle(ink).fixedSize(horizontal: false, vertical: true)
                }
                .font(Typo.text(17))
            }
        }
    }
}

/// Nachtbildschirm, aufgebaut wie die Startseite mit gestelltem Wecker: gleiche Plätze für Tag, Weckzeit, Haken und Horizont. Nur die Sonne sinkt.
/// Dahinter liegt ein fast schwarzes Tal; nach 20 Sekunden bleibt nur das Nötigste, matt auf Schwarz. Klingelt es, steht die Sonne wieder da,
/// und mit dem Ton kommen die Ringe und die Dämmerung.
struct NightScreen: View {
    /// Die gestellte Weckzeit, ohne Schlummern.
    let alarmTime: Date?
    let snooze: Int
    let isNew: Bool
    let onChange: () -> Void
    /// „Noch nicht im Bett“; `nil`, wenn keine Nacht begonnen hat.
    let onBack: (() -> Void)?
    let onStop: () -> Void
    let onCancel: () -> Void

    init(alarmTime: Date?, snooze: Int, isNew: Bool, startsLight: Bool,
         onChange: @escaping () -> Void, onBack: (() -> Void)?, onStop: @escaping () -> Void, onCancel: @escaping () -> Void) {
        self.alarmTime = alarmTime
        self.snooze = snooze
        self.isNew = isNew
        self.onChange = onChange
        self.onBack = onBack
        self.onStop = onStop
        self.onCancel = onCancel
        _isDark = State(initialValue: !startsLight)
        _isSunk = State(initialValue: !isNew)
        _dimmed = State(initialValue: UserDefaults.standard.string(forKey: "shotOpen") == "nightDim")
    }

    @Environment(AlarmEngine.self) private var engine
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @Environment(\.accessibilityVoiceOverEnabled) private var voiceOver
    @Environment(\.dynamicTypeSize) private var typeSize
    @State private var dimmed: Bool
    @State private var dimTask: Task<Void, Never>?
    @State private var confirmEnd = false
    @State private var isDark: Bool
    /// Die Sonne ist untergegangen.
    @State private var isSunk: Bool

    // Vor dem Dunkelwerden die Farben der hellen Startseite; feste Werte, damit sie weich ineinander übergehen.
    private var ground: Color { isDark ? Palette.night : Palette.dayGround }
    private var ink: Color { isDark ? Palette.nightInk : Palette.dayInk }
    private var muted: Color { isDark ? Palette.nightMuted : Palette.dayMuted }
    /// Die Linie der Startseite; nachts sind die Hügel der Horizont.
    private var line: Color { Palette.dayInk.opacity(isDark ? 0 : 1) }
    /// Vor dem Dunkelwerden weiß wie die Startseite, dann das Tal bei Nacht.
    private var nightLayers: [LightScene.Layer] { [.init(photo: .night, opacity: isDark ? 1 : 0)] }
    private var card: Color { isDark ? Palette.nightCard : Palette.dayCard }

    private var isBig: Bool { typeSize.isAccessibilitySize }

    private func isRinging(_ now: Date) -> Bool {
        guard let alarm = engine.currentAlarm else { return false }
        if case .ringing = engine.state { return true }
        return AlarmPlan.isRinging(at: now, alarm: alarm, windowMinutes: engine.currentWindow)
    }

    private func clock(_ date: Date) -> String { date.local(date: .omitted, time: .shortened) }

    /// Nach der gestellten Weckzeit gibt es nichts mehr zu ändern: Eine frühere Uhrzeit hieße sonst „morgen“.
    static func canChange(alarmTime: Date?, now: Date) -> Bool { alarmTime.map { now < $0 } ?? false }

    var body: some View {
        TimelineView(.periodic(from: .now, by: 1)) { timeline in
            let now = ShotClock.now(timeline.date)
            let ringing = isRinging(now)
            Group {
                if ringing, let alarm = engine.currentAlarm {
                    ringingPage(alarm: alarm, now: now)
                } else if dimmed {
                    dimmedPage(now: now)
                } else if let alarm = engine.currentAlarm {
                    setPage(alarm: alarm, now: now)
                } else {
                    freePage(now: now)
                }
            }
            // Mit Bild rollt nichts unter der Statusleiste durch, dort steht der Himmel.
            .coversStatusBar(isBig || (dimmed && !ringing) ? ground : .clear)
            .background(ground.ignoresSafeArea())
            .contentShape(Rectangle())
            .onTapGesture { brighten() }
        }
        .background(ground.ignoresSafeArea())
        .statusBarHidden(dimmed)
        .preferredColorScheme(isDark ? .dark : nil)
        .onAppear { if !dimmed { brighten() } }
        .onDisappear { dimTask?.cancel() }
        .task { await nightfall() }
        .confirmationDialog(T("night.end.title"), isPresented: $confirmEnd, titleVisibility: .visible) {
            // Jede Wahl sagt selbst, ob der Wecker danach noch klingelt.
            let hasAlarm = engine.currentAlarm != nil
            Button(T(hasAlarm ? "night.end.up.off" : "night.end.up"), action: onStop)
            if hasAlarm, !isAwakeLabel(ShotClock.now()), let onBack { Button(T("night.end.back"), action: onBack) }
            Button(T(hasAlarm ? "night.end.discard.off" : "night.end.discard"), role: .destructive, action: onCancel)
            Button(T("night.wake.no"), role: .cancel) {}
        }
    }

    /// Die Startseite wird zur Nacht: Die Sonne sinkt, die Fläche wird dunkel.
    private func nightfall() async {
        guard isNew, !isSunk else { return }
        guard !reduceMotion else {
            isDark = true
            isSunk = true
            return
        }
        // Ein Bild lang die Farben der Startseite, damit der Übergang sichtbar beginnt.
        try? await Task.sleep(nanoseconds: 60_000_000)
        withAnimation(.easeInOut(duration: 0.8)) {
            isDark = true
            isSunk = true
        }
    }

    // MARK: Gerüst

    /// Inhalt oben, Horizont immer an derselben Stelle, darunter die Knöpfe. Sie bleiben bei jeder Schriftgröße fest: Morgens im Halbschlaf
    /// darf niemand danach suchen müssen.
    private func page<Content: View, Picture: View, Actions: View>(
        below: CGFloat = Metrics.belowHorizon,
        @ViewBuilder content: () -> Content,
        @ViewBuilder light: @escaping (_ size: CGSize) -> Picture,
        @ViewBuilder actions: () -> Actions
    ) -> some View {
        let main = content()
        return VStack(spacing: 0) {
            GeometryReader { proxy in
                ScrollView {
                    main
                        .padding(.horizontal, Metrics.side)
                        .padding(.top, 4)
                        .padding(.bottom, 16)
                        .frame(maxWidth: .infinity, minHeight: proxy.size.height, alignment: .topLeading)
                }
                .scrollBounceBehavior(.basedOnSize)
                .lightBehind(proxy) { if !isBig { light(proxy.size) } }
            }
            actions()
                .padding(.horizontal, Metrics.side)
                .padding(.bottom, isBig ? 12 : 0)
                .frame(maxWidth: .infinity, minHeight: isBig ? 0 : below, alignment: .top)
        }
    }

    // MARK: Gestellt

    /// Gleiche Plätze wie auf der Startseite: Tag, Weckzeit, Zustand; darunter, worauf es ankommt.
    private func setPage(alarm: Date, now: Date) -> some View {
        let day = NightHomeView.dayTitle(alarm: alarm, now: now)
        // Beginnt am Horizont der Startseite, der mit der Sonne auf den der Nacht sinkt.
        let lift = isSunk ? 0 : Metrics.setLift
        return page(below: Metrics.belowHorizon + lift) {
            VStack(alignment: .leading, spacing: 0) {
                HStack(alignment: .center, spacing: 12) {
                    Text(day).font(Typo.scaled(21, weight: .semibold, limit: 34)).foregroundStyle(ink)
                        .fixedSize(horizontal: false, vertical: true)
                        .accessibilityHidden(true)
                    Spacer(minLength: 0)
                    if Self.canChange(alarmTime: alarmTime, now: now) {
                        Button(action: onChange) { PillLabel(text: T("morning.times.hint"), fill: card, ink: ink).fixedSize() }
                            .buttonStyle(.plain)
                            .accessibilityLabel(T("home.alarm.change"))
                    }
                }
                .frame(minHeight: 44)
                BigClock(text: clock(alarm), color: ink).padding(.top, 6).accessibilityHidden(true)
                HStack(spacing: 12) {
                    StateCircle(on: true, size: 32, fill: Palette.nightAccent)
                    Text(T("night.set")).font(Typo.scaled(28, weight: .semibold, limit: 36)).foregroundStyle(ink)
                }
                .accessibilityElement(children: .ignore)
                .accessibilityLabel([T("night.set"), day, clock(alarm)].joined(separator: ", "))
                .accessibilityAddTraits(.isHeader)
                .fixedSize(horizontal: false, vertical: true)
                .padding(.top, 14)
                details(alarm: alarm)
            }
        } light: { size in
            // Beginnt genau wie die Startseite: gleiche Sonne, gleiche Ringe. Dann verschwinden die Ringe und die Sonne geht unter.
            let home = Metrics.homeSunRadius(width: size.width, above: size.height + lift)
            let small = Metrics.setSunRadius(radius: home)
            let large = Metrics.sunRadius(width: size.width, above: size.height)
            LightScene(layers: nightLayers, visible: isSunk ? 0.055 : NightHomeView.setVisible, radius: isSunk ? large : small,
                     rings: isSunk ? 0 : SunScene.rings(window: engine.currentWindow), ringScale: Metrics.setRingScale(radius: home),
                     glow: isSunk ? 0.42 : 0, warmth: 0.35,
                     top: isSunk ? Color(hex: 0xFFC766) : nil, line: line, day: isDark ? 0 : 1,
                     height: max(large * 1.9, Metrics.homeSceneHeight(radius: home)))
        } actions: {
            offButton(now).padding(.top, 32)
        }
    }

    private func details(alarm: Date) -> some View {
        let backup = Self.backup(engine.safety)
        return VStack(alignment: .leading, spacing: 0) {
            // Zuerst, was Sie tun müssen, damit er klingelt; darunter die Uhrzeiten.
            Text(T("night.keep")).font(Self.keepFont).foregroundStyle(ink).padding(.top, 4)
            Text(T("night.charge")).font(Self.keepFont).foregroundStyle(ink).padding(.top, 2)
            Text(Self.times(alarm: alarm, window: engine.currentWindow)).font(Typo.scaled(17, weight: .regular, limit: 34)).monospacedDigit()
                .foregroundStyle(muted).padding(.top, 10)
            if let backup { Text(backup.keepingEnd).font(Typo.text(16)).monospacedDigit().foregroundStyle(muted).padding(.top, 4) }
            warnings.padding(.top, 20)
        }
        .fixedSize(horizontal: false, vertical: true)
    }

    /// „App nicht schließen, nur sperren.“: eine Stufe unter „Wecker gestellt“, deutlich über allem anderen.
    static var keepFont: Font { Typo.scaled(22, weight: .semibold, limit: 28) }

    /// „Leise ab 6:40, laut um 7:00“, auch auf der Startseite.
    static func times(alarm: Date, window: Int) -> String {
        func clock(_ date: Date) -> String { date.local(date: .omitted, time: .shortened) }
        guard window > 0 else { return T("night.loud", clock(alarm)) }
        return T("night.quiet.loud", clock(AlarmPlan.windowStart(alarm: alarm, windowMinutes: window)), clock(alarm))
    }

    /// Wer sonst weckt. Den Ersatz nennt der Satz nur, wenn iOS ihn wirklich angenommen hat, sonst `nil`.
    static func backup(_ safety: AlarmEngine.Safety) -> String? {
        func clock(_ date: Date) -> String { date.local(date: .omitted, time: .shortened) }
        if let system = safety.system { return T("night.backup.system", clock(system)) }
        return safety.notification.map { T("night.backup.notification", clock($0)) }
    }

    private var warnings: some View {
        AlarmWarnings(ink: dimmed ? Palette.nightDim : ink, mark: dimmed ? Palette.nightDimAccent : Palette.nightAccent)
    }

    // MARK: Mitten in der Nacht

    /// Nach 20 Sekunden ohne Berührung: die jetzige Uhrzeit und ob der Wecker steht. Feste matte Farben, damit es lesbar bleibt.
    private func dimmedPage(now: Date) -> some View {
        page {
            VStack(alignment: .leading, spacing: 0) {
                Text(T("night.now")).font(Typo.scaled(21, weight: .semibold, limit: 34)).frame(minHeight: 44)
                BigClock(text: clock(now), size: 96, color: Palette.nightDim).padding(.top, 6)
                HStack(spacing: 12) {
                    if engine.currentAlarm != nil { StateCircle(on: true, size: 32, fill: Palette.nightDimAccent, mark: Palette.night) }
                    Text(engine.currentAlarm.map { T("night.alarm.at", clock($0)) } ?? T("home.without"))
                        .font(Typo.scaled(28, weight: .semibold, limit: 36)).monospacedDigit()
                        .fixedSize(horizontal: false, vertical: true)
                }
                .padding(.top, 14)
                warnings.padding(.top, 20)
            }
            .foregroundStyle(Palette.nightDim)
        } light: { size in
            // Kein Bild: Mitten in der Nacht leuchtet nur, was man braucht. Die Linie steht am Horizont.
            Rectangle().fill(Palette.nightDimLine).frame(width: size.width, height: 2)
                .frame(maxHeight: .infinity, alignment: .bottom)
                .padding(.bottom, LightScene.below)
        } actions: {
            if isAwakeLabel(now) {
                offButton(now).padding(.top, 32)
            } else {
                Text(T("night.tap")).font(Typo.text(17)).foregroundStyle(Palette.nightDim)
                    .multilineTextAlignment(.center)
                    .frame(maxWidth: .infinity, minHeight: 56)
                    .padding(.top, 32)
            }
        }
    }

    // MARK: Ohne Wecker

    /// Deckkraft der blauen Stunde in einer Nacht ohne Wecker.
    static let afterglow = 0.4

    private func freePage(now: Date) -> some View {
        page {
            VStack(alignment: .leading, spacing: 0) {
                Text(now.local(.dateTime.weekday(.wide).day().month(.wide)))
                    .font(Typo.text(17)).foregroundStyle(muted)
                    .frame(minHeight: 44)
                BigClock(text: clock(now), size: 96, color: ink).padding(.top, 6)
                Text(T("home.without"))
                    .font(Typo.scaled(28, weight: .semibold, limit: 36)).foregroundStyle(ink)
                    .padding(.top, 24)
                    .accessibilityAddTraits(.isHeader)
                Text(T("night.free.detail")).font(Typo.text(17)).foregroundStyle(muted)
                    .padding(.top, 8)
            }
            .fixedSize(horizontal: false, vertical: true)
        } light: { size in
            let radius = Metrics.homeSunRadius(width: size.width, above: size.height)
            // Ohne Wecker steht keine Sonne bereit: Sie ist ganz untergegangen. Es bleiben ihr Nachglühen und ein Rest Blau, in dem man
            // das Tal sieht; nach 20 Sekunden ist auch das aus (`dimmedPage`).
            LightScene(layers: nightLayers + [LightScene.Layer(photo: .blue, opacity: isDark ? Self.afterglow : 0)],
                       visible: isSunk ? 0 : NightHomeView.sunVisible, radius: radius, glow: isSunk ? 0.42 : 0, warmth: 0.35,
                       line: line, day: isDark ? 0 : NightHomeView.idleGlow, height: radius * 1.9)
        } actions: {
            offButton(now).padding(.top, 32)
        }
    }

    // MARK: Es klingelt

    private func ringingPage(alarm: Date, now: Date) -> some View {
        let window = engine.currentWindow
        let rising = AlarmPlan.isRising(at: now, alarm: alarm, windowMinutes: window)
        let share = rising ? AlarmPlan.progress(at: now, alarm: alarm, windowMinutes: window) : 1
        // Der Horizont steht höher als sonst: Beide Knöpfe bleiben weg von der Leiste am unteren Rand.
        return page(below: Metrics.belowHorizon + 16) {
            VStack(alignment: .leading, spacing: 0) {
                BigClock(text: clock(now), color: Palette.nightInk).padding(.top, 14)
                Text(T("alarm.backup.title")).font(Typo.scaled(28, weight: .semibold, limit: 40)).foregroundStyle(Palette.nightInk)
                    .padding(.top, 14)
                    .accessibilityAddTraits(.isHeader)
                if rising {
                    Text(T("night.rising", clock(alarm))).font(Typo.text(18)).monospacedDigit().foregroundStyle(Palette.nightOnSky)
                        .padding(.top, 4)
                }
            }
            .fixedSize(horizontal: false, vertical: true)
        } light: { size in
            let radius = min(84, max(48, (size.height - 230) / 3.4))
            // Mit dem Ton wird es Morgen: Aus der Nacht wird die blaue Stunde, dann das erste Licht. Heller wird es nicht,
            // sonst blendet es im dunklen Zimmer und die weiße Schrift wäre unterwegs nicht zu lesen.
            LightScene(layers: Self.wakingSky(share: share), visible: NightHomeView.sunVisible, radius: radius,
                       rings: SunScene.rings(share: share), warmth: 0.5 + 0.5 * share, top: Palette.sunLight, height: radius * 3.4)
                .animation(reduceMotion ? nil : .easeOut(duration: 0.6), value: share)
        } actions: {
            ringingButtons(alarm: alarm, now: now)
        }
    }

    /// Der Himmel beim Wecken: Nacht, darüber die blaue Stunde, darüber das erste Licht.
    static func wakingSky(share: Double) -> [LightScene.Layer] {
        [.init(photo: .night), .init(photo: .blue, opacity: dawn(share: share)), .init(photo: .first, opacity: firstLight(share: share))]
    }

    /// Deckkraft der blauen Stunde: beim ersten leisen Ton ein Schimmer, zur Mitte des Anstiegs ganz da.
    static func dawn(share: Double) -> Double { min(1, 0.1 + 1.8 * max(0, share)) }

    /// Deckkraft des ersten Lichts: beginnt, wenn die blaue Stunde fast da ist, zur Weckzeit ganz.
    static func firstLight(share: Double) -> Double { min(1, max(0, (share - 0.4) / 0.6)) }

    /// Viel Abstand, damit man schlaftrunken das Richtige trifft.
    private func ringingButtons(alarm: Date, now: Date) -> some View {
        let next = AlarmPlan.snoozeEnd(now: now, minutes: snooze, alarm: alarm)
        let title = T("night.snooze.until", clock(next))
        return VStack(spacing: 20) {
            Button(T("night.up.off"), action: onStop)
                .buttonStyle(MainButtonStyle(height: 68, size: 21, fill: Palette.nightInk, ink: Color(hex: 0x111418)))
            Button { engine.snooze(minutes: snooze) } label: {
                if let late = Self.late(next: next, goal: alarmTime, now: now) {
                    TwoLineLabel(title: title, detail: late)
                } else {
                    Text(title)
                }
            }
            .buttonStyle(QuietButtonStyle(fill: Palette.nightCard, ink: Palette.nightInk))
        }
        .padding(.top, 20)
    }

    /// „4 Minuten nach Ihrer Weckzeit“: nur, solange die Weckzeit noch bevorsteht und das Schlummern darüber hinausgeht.
    static func late(next: Date, goal: Date?, now: Date) -> String? {
        guard let goal, now < goal else { return nil }
        let minutes = Int((next.timeIntervalSince(goal) / 60).rounded())
        guard minutes > 0 else { return nil }
        return minutes == 1 ? T("night.snooze.late.one") : T("night.snooze.late", minutes)
    }

    // MARK: Knöpfe

    /// Laufende Nacht: zurückhaltend und mit Rückfrage, sonst verschläft man durch einen Fehltipp.
    private func offButton(_ now: Date) -> some View {
        Button {
            brighten()
            confirmEnd = true
        } label: {
            // Die wichtigste Frage beantwortet der Knopf selbst: Der Tipp allein stellt nichts aus.
            if let alarm = engine.currentAlarm {
                TwoLineLabel(title: T("night.awake"), detail: T("night.stays", clock(alarm)))
            } else {
                Text(T("night.awake"))
            }
        }
        .buttonStyle(QuietButtonStyle(fill: card, ink: dimmed ? Palette.nightMuted : ink))
    }

    private func isAwakeLabel(_ now: Date) -> Bool {
        guard let alarm = engine.currentAlarm else { return true }
        return AlarmPlan.isNearlyMorning(at: now, alarm: alarm, windowMinutes: engine.currentWindow)
    }

    private func brighten() {
        withAnimation(.easeInOut(duration: 0.3)) { dimmed = false }
        dimTask?.cancel()
        // Mit VoiceOver bleibt alles stehen, sonst verschwänden Knöpfe unter dem Finger.
        guard !voiceOver else { return }
        dimTask = Task {
            try? await Task.sleep(nanoseconds: 20_000_000_000)
            if !Task.isCancelled { withAnimation(.easeInOut(duration: 0.8)) { dimmed = true } }
        }
    }
}
