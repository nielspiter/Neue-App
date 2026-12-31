import SwiftUI
import SwiftData
import PhotoCore

/// Menü: vier Text-Reiter Nacht · Tagebuch · Verlauf · Ich. Auf der Seite Nacht wird erst der Wecker gestellt, dann beginnt mit
/// „Bettzeit merken“ die Nacht. Klingelt es, ohne dass „Bettzeit merken“ getippt war, tritt der Morgen an die Stelle des Menüs.
struct RootView: View {
    @Environment(\.modelContext) private var context
    @Environment(\.scenePhase) private var scenePhase
    @Environment(CoreServices.self) private var core
    @Environment(AlarmEngine.self) private var engine
    @State private var tab = RootView.lastTab
    @State private var evening: NightEntry?
    @State private var morning: MorningDraft?
    /// Geänderter, noch nicht gespeicherter Stand des offenen Eintrags.
    @State private var unsaved: MorningDraft?
    /// Eintrag, den der Wecker unterbrochen hat. Er kommt nach dem Aufstehen wieder.
    @State private var interrupted: MorningDraft?
    /// Solange der Wecker und der neue Morgen vorgehen.
    @State private var holdsBack = false
    @Environment(UndoCenter.self) private var undo
    @AppStorage(LookVariant.key) private var look = ""
    /// Gerade eingetragene Nacht: Ihre Linie wächst im Tagebuch einmal.
    @State private var fresh: UUID?
    /// Neuer Wert baut das Menü neu auf und schließt damit alles, was darüber offen ist.
    @State private var shell = 0
    @MainActor private static var didSeed = false
    /// Ein Sprachwechsel zeichnet alles neu; man bleibt trotzdem auf seinem Reiter.
    @MainActor private static var lastTab = "night"

    /// Eine laufende Nacht auf dem Nachtbildschirm.
    struct NightEntry: Identifiable {
        let id = UUID()
        let night: Night
        /// Gerade begonnen; sonst läuft sie nach einem Neustart weiter.
        var isNew = false
    }

    var body: some View {
        @Bindable var core = core
        ZStack {
            // Kein Blatt darüber, sondern statt des Menüs: So kann nichts Offenes den Knopf zum Ausschalten verdecken.
            if engine.isSet, engine.hasRung {
                NightFlowView(night: nil, alarmTime: engine.goal, isNew: false) { night in
                    if let night {
                        openMorning(night)
                    } else {
                        holdsBack = false
                        morningClosed()
                    }
                }
            } else {
                menu.id(shell)
            }
        }
        .fullScreenCover(item: $evening) { entry in
            NightFlowView(night: entry.night, alarmTime: entry.night.alarmTime, isNew: entry.isNew) { night in
                evening = nil
                if let night { openMorning(night) }
            }
            .saveAlert()
        }
        .saveAlert(isActive: evening == nil && morning == nil)
        .onChange(of: engine.hasRung) { _, hasRung in
            guard hasRung, engine.isSet else { return }
            // Blätter dieser Ebene liegen über allem und müssen selbst weichen.
            setAside()
            core.isPaywallPresented = false
        }
        .onReceive(NotificationCenter.default.publisher(for: AlarmEngine.stoppedBySystem, object: engine)) { _ in
            // „Aufstehen“ auf dem Sperrbildschirm, ohne dass eine Nacht begonnen hatte. Läuft eine, übernimmt der Nachtbildschirm.
            guard evening == nil, let night = NightStart.wake(in: context, engine: engine) else { return }
            shell += 1
            setAside()
            core.isPaywallPresented = false
            Task {
                // Erst muss Offenes verschwinden, sonst erscheint das neue Blatt nicht.
                try? await Task.sleep(nanoseconds: 600_000_000)
                openMorning(night)
            }
        }
        .sheet(item: $morning, onDismiss: morningClosed) { draft in
            MorningEntryView(draft: draft, onSaved: { night, isFirst in
                guard isFirst else { return }
                fresh = night.id
                tab = "diary"
            }, onEdit: { unsaved = $0 })
        }
        .modifier(UndoEnds(tab: tab, opened: morning?.id ?? evening?.id, hasRung: engine.hasRung))
        .fullScreenCover(isPresented: $core.isPaywallPresented) {
            PlusScreen { core.isPaywallPresented = false }
        }
        .onAppear {
            prepareForScreenshots()
            NightZones.adopt(in: context)
            continueOpenNight()
        }
        .onChange(of: scenePhase) { _, phase in
            guard phase == .active else { return }
            continueOpenNight()
            engine.secureAgain()
            // Wurde die Erlaubnis inzwischen entzogen, darf der Schalter nicht auf „an“ stehen bleiben.
            Task { await BedtimeReminder.refresh() }
        }
        .onChange(of: tab) { _, new in
            Self.lastTab = new
            if new != "diary" { fresh = nil }
        }
        .task { await BedtimeReminder.refresh() }
    }

    private var menu: some View {
        NachtShell(selection: $tab, tabs: [
            ("night", T("tab.night")), ("diary", T("tab.diary")), ("trend", T("tab.trend")), ("me", T("tab.me"))
        ], skyTabs: LookVariant.make(look) == .bold ? ["night", "trend"] : [], pictureTabs: LookVariant.make(look) == .bold ? ["me", "diary"] : [],
           bigPictureTabs: LookVariant.make(look) == .bold ? ["diary"] : []) { id in
            switch id {
            case "diary": DiaryView(fresh: fresh, onEdit: { morning = $0 }, onNight: { tab = "night" })
            case "trend": TrendView(onNight: { tab = "night" }, onDiary: { tab = "diary" }, onEdit: { morning = $0 })
            case "me": ProfileScreen(onAlarm: { setAlarm($0) }, onNight: { tab = "night" }, onEdit: { morning = $0 })
            default: NightHomeView(onAlarm: { setAlarm($0) }, onNight: beginNight, onFree: beginFreeNight, onOpenNight: { morning = MorningDraft(night: $0) })
            }
        }
    }

    /// Wecker stellen oder die gestellte Zeit ändern. Man bleibt, wo man ist; die Startseite zeigt den Haken.
    private func setAlarm(_ chosen: AlarmDraft? = nil) {
        let wasSet = engine.isSet
        if wasSet {
            NightStart.change(nil, to: chosen ?? AlarmDraft(.standard), in: context, engine: engine)
        } else {
            guard NightStart.set(chosen, engine: engine) else { return }
        }
        Haptics.success()
        guard let alarm = engine.currentAlarm else { return }
        let words = [T("night.set"), NightHomeView.dayTitle(alarm: alarm, now: ShotClock.now()), alarm.local(date: .omitted, time: .shortened)]
        UIAccessibility.post(notification: .announcement, argument: words.joined(separator: ", "))
    }

    /// „Bettzeit merken“: Erst jetzt beginnt die Nacht.
    private func beginNight() {
        guard evening == nil, let night = NightStart.begin(in: context, engine: engine) else { return }
        showNight(night)
    }

    private func beginFreeNight() {
        guard evening == nil, let night = NightStart.beginWithoutAlarm(in: context, engine: engine) else { return }
        showNight(night)
    }

    /// Ohne Hereinfahren: Der Nachtbildschirm liegt auf der Startseite und wird dort dunkel.
    private func showNight(_ night: Night) {
        Haptics.tap()
        // Vom Himmel der neuen Startseite aus fährt der Nachtbildschirm herein: Sein heller Anfang zeigt die bisherige Seite.
        guard LookVariant.current == .classic else {
            evening = NightEntry(night: night, isNew: true)
            return
        }
        var still = Transaction()
        still.disablesAnimations = true
        withTransaction(still) { evening = NightEntry(night: night, isNew: true) }
    }

    private func openMorning(_ night: Night) {
        holdsBack = false
        morning = MorningDraft(night: night, isFresh: true)
    }

    /// Der Wecker geht vor: Ein offener Eintrag weicht, was darin geändert war, bleibt aufgehoben.
    private func setAside() {
        if var kept = unsaved {
            kept.wasEdited = true
            interrupted = kept
        }
        unsaved = nil
        holdsBack = interrupted != nil
        morning = nil
    }

    private func morningClosed() {
        unsaved = nil
        guard !holdsBack, let kept = interrupted else { return }
        interrupted = nil
        unsaved = kept
        morning = kept
    }

    /// Wurde die App beendet, steht noch ein gestellter Wecker oder eine Nacht ohne Aufstehzeit da: weitermachen oder abschließen, nie
    /// verlieren.
    private func continueOpenNight() {
        guard evening == nil, morning == nil else { return }
        guard !engine.isRunning else {
            // Wirft auch den stillen Ton wieder an, falls ein Anruf ihn beendet hat.
            engine.tick(now: .now)
            // Eine laufende Nacht hat immer ihren Nachtbildschirm.
            if engine.hasNight, let night = NightStart.openNights(in: context).first { evening = NightEntry(night: night) }
            return
        }
        // Zuerst der gestellte Wecker ohne Nacht: Im Tagebuch steht von ihm noch nichts.
        if let decision = NightRecovery.decide(set: NightState.load()) {
            switch decision {
            case let .resume(state): engine.resume(state)
            case .finish: if let night = NightStart.wake(in: context, engine: engine, isGuess: true) { openMorning(night) }
            }
            return
        }
        let nights = NightStart.openNights(in: context)
        guard let latest = nights.first else {
            NightState.clear()
            return
        }
        // Ältere offene Nächte (sollte es nicht geben) mit der Weckzeit als Vorschlag abschließen, damit sie im Tagebuch stehen.
        for old in nights.dropFirst() { old.getUp(at: old.alarmTime ?? old.bedtime.addingTimeInterval(8 * 3600), isGuess: true) }
        switch NightRecovery.decide(bedtime: latest.bedtime, storedAlarm: latest.alarmTime, state: NightState.load()) {
        case let .resume(state):
            // Sofort, nicht erst mit dem Nachtbildschirm: Der Wecker darf nicht am Erscheinen einer Ansicht hängen.
            engine.resume(state)
            evening = NightEntry(night: latest)
        case let .finish(wake, isGuess):
            NightStart.getUp(latest, at: wake, isGuess: isGuess, in: context)
            // Räumt auch übrig gebliebene Mitteilungen und den System-Wecker weg.
            engine.stop()
            openMorning(latest)
        }
        if nights.count > 1 { DiaryStore.save(context) }
    }

    /// Nur für automatische Bildschirmfotos in der CI (`-seedDemo YES -startTab diary`, `-shotOpen set|change|bedtime|morning|night|nightDim|ringing`).
    private func prepareForScreenshots() {
        let defaults = UserDefaults.standard
        guard !Self.didSeed else { return }
        Self.didSeed = true
        if let start = defaults.string(forKey: "startTab") { tab = start }
        let shot = defaults.string(forKey: "shotOpen")
        if defaults.bool(forKey: "seedDemo") {
            // Ersetzt immer alles, auch Beispiele eines früheren Fotos. Auf jedem Foto gelten dieselben Nächte, damit „Letzte
            // Nacht“ zum Tagebuch passt; `-shotEvening YES` trägt nur die Abend-Notiz ein.
            let isEvening = defaults.bool(forKey: "shotEvening")
            DemoNights.insert(into: context)
            defaults.set(isEvening ? EveningDraft.encode([.sport]) : "", forKey: AlarmSettings.eveningKey)
            let own = shot == "ownNotes" ? [T("note.own.sample")].compactMap { EveningNote(own: $0) } : []
            defaults.set(EveningNote.encode(own), forKey: AlarmSettings.ownNotesKey)
            for (key, value) in [(AlarmSettings.hourKey, 7), (AlarmSettings.minuteKey, 0), (AlarmSettings.windowKey, 20), (SleepPlan.needKey, 450)] {
                defaults.set(value, forKey: key)
            }
            // Der Schalter der Erinnerung lässt sich ohne Erlaubnis nicht setzen; gezeigt wird der eingeschaltete Zustand.
            defaults.set(true, forKey: AlarmSettings.reminderKey)
            defaults.set(23, forKey: AlarmSettings.reminderHourKey)
            defaults.set(0, forKey: AlarmSettings.reminderMinuteKey)
            NightState.clear()
        }
        let latest = try? context.fetch(FetchDescriptor<Night>(sortBy: [SortDescriptor(\.bedtime, order: .reverse)])).first
        switch shot {
        case "set", "change":
            setAlarm()
        case "nightFree":
            beginFreeNight()
        case "night", "nightDim":
            setAlarm()
            shotNight()
        case "ringing":
            setAlarm()
            // Fünf Minuten vor der Weckzeit, der Ton ist zu drei Vierteln laut.
            let alarm = ShotClock.now().addingTimeInterval(300)
            shotNight { night in
                night.alarmTime = alarm
                engine.resume(NightState(startedAt: .now, alarm: alarm, window: 20, setAt: .now, goal: alarm))
            }
        case "bedtime":
            guard let latest else { break }
            // „Bettzeit merken“ vergessen: Der Vorschlag kommt aus dem Schlafplan.
            latest.feeling = 0
            latest.bedtimeIsOpen = true
            latest.bedtime = AlarmPlan.lastTime(hour: 23, minute: 15, before: latest.wakeTime ?? .now)
            openMorning(latest)
        case "nap":
            // Wecker am Tag, nie „Bettzeit merken“ getippt: nur ein Vorschlag, den man ablehnen kann.
            guard let wake = Calendar.current.date(bySettingHour: 13, minute: 45, second: 0, of: ShotClock.now()) else { break }
            let nap = Night(bedtime: wake.addingTimeInterval(-45 * 60), alarmTime: wake)
            nap.getUp(at: wake)
            nap.bedtimeIsOpen = true
            context.insert(nap)
            openMorning(nap)
        case "wakeTime":
            guard let latest else { break }
            latest.feeling = 0
            latest.wakeTimeIsOpen = true
            openMorning(latest)
        case "napDiary":
            guard let day = Calendar.current.date(byAdding: .day, value: -1, to: ShotClock.now()),
                  let bed = Calendar.current.date(bySettingHour: 13, minute: 0, second: 0, of: day) else { break }
            let nap = Night(bedtime: bed)
            nap.getUp(at: bed.addingTimeInterval(45 * 60))
            nap.feeling = 4
            context.insert(nap)
        case "morning", "morningOpen":
            guard let latest else { break }
            // Eintrag direkt nach dem Aufstehen: In der Nacht steht noch nichts, der Entwurf zeigt die Auswahl (oder nichts).
            let chosen = MorningDraft(night: latest, isFresh: true)
            latest.feeling = 0
            latest.latency = .unknown
            latest.wakeupCount = nil
            morning = shot == "morning" ? chosen : MorningDraft(night: latest, isFresh: true)
        case "undo":
            // Nur das Angebot, gelöscht wird nichts. Kurz danach, weil der Wechsel zum Reiter es sonst wieder wegnimmt.
            Task { @MainActor in
                try? await Task.sleep(nanoseconds: 500_000_000)
                undo.propose(T("undo.night")) {}
            }
        case "edit":
            morning = latest.map { MorningDraft(night: $0) }
        case "add":
            morning = .missed(existing: ((try? context.fetch(FetchDescriptor<Night>())) ?? []).mainDays(), now: ShotClock.now())
        case "overlap":
            guard let latest, let wake = latest.wakeTime else { break }
            var draft = MorningDraft(bed: latest.bedtime.addingTimeInterval(3600), wake: wake)
            draft.feeling = 4
            morning = draft
        case "shift":
            // Schichtarbeit: nur kurzer Schlaf am Vormittag, dazu ein Schläfchen am Abend.
            for night in (try? context.fetch(FetchDescriptor<Night>())) ?? [] { context.delete(night) }
            for back in 1...5 {
                guard let day = Calendar.current.date(byAdding: .day, value: -back, to: ShotClock.now()),
                      let bed = Calendar.current.date(bySettingHour: 9, minute: 30, second: 0, of: day) else { continue }
                for (start, length) in [(bed, 210.0), (bed.addingTimeInterval(9 * 3600), 45.0)] where back < 3 || length > 60 {
                    let night = Night(bedtime: start)
                    night.getUp(at: start.addingTimeInterval(length * 60))
                    night.feeling = length > 60 ? 3 : 4
                    context.insert(night)
                }
            }
            try? context.save()
        case "noPlan":
            for key in [AlarmSettings.hourKey, AlarmSettings.minuteKey, SleepPlan.needKey] { defaults.removeObject(forKey: key) }
        case "few", "unrated":
            // Erst zwei Nächte im Tagebuch; die jüngste ohne Angabe zum Morgen.
            let all = (try? context.fetch(FetchDescriptor<Night>(sortBy: [SortDescriptor(\.bedtime, order: .reverse)]))) ?? []
            if shot == "few" { for night in all.dropFirst(2) { context.delete(night) } } else { latest?.feeling = 0 }
            try? context.save()
        case "empty":
            for night in (try? context.fetch(FetchDescriptor<Night>())) ?? [] { context.delete(night) }
            try? context.save()
        default:
            break
        }
    }

    /// „Bettzeit merken“ auf einem Foto, ohne die Sperre gegen den Doppeltipp abzuwarten.
    private func shotNight(_ prepare: (Night) -> Void = { _ in }) {
        guard let night = NightStart.begin(in: context, engine: engine, now: .now.addingTimeInterval(NightStart.tapLock + 1)) else { return }
        prepare(night)
        showNight(night)
    }
}

/// Eigene Menüleiste: vier Wörter ohne Symbole, aktiver Reiter mit Strich. Bleibt bei jeder Schriftgröße eine Zeile und
/// wächst so weit mit, wie alle vier Wörter gleich groß hineinpassen; gedrückt halten zeigt das Wort groß.
struct NachtShell<Content: View>: View {
    @Binding var selection: String
    let tabs: [(String, String)]
    /// Reiter, deren Bild bis unter die Statusleiste und bis an die Leiste reicht.
    var skyTabs: Set<String> = []
    /// Reiter mit Bild unter der Statusleiste, aber einer Liste darunter: Die Trennlinie über der Leiste bleibt. Bei sehr großer Schrift
    /// haben sie kein Bild.
    var pictureTabs: Set<String> = []
    /// Ausnahme davon: Diese zeigen ihr Bild auch bei sehr großer Schrift.
    var bigPictureTabs: Set<String> = []
    @ViewBuilder let content: (String) -> Content
    @Environment(\.dynamicTypeSize) private var typeSize
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @Namespace private var marks

    private var isBig: Bool { typeSize.isAccessibilitySize }
    private var isUnderStatusBar: Bool { skyTabs.contains(selection) || (pictureTabs.contains(selection) && !isBig) || (isBig && bigPictureTabs.contains(selection)) }

    var body: some View {
        VStack(spacing: 0) {
            content(selection)
                .frame(maxWidth: .infinity, maxHeight: .infinity)
                .coversStatusBar(isUnderStatusBar ? .clear : Palette.ground)
            UndoBar()
            Hairline().opacity(skyTabs.contains(selection) ? 0 : 1)
            Group {
                if isBig {
                    ViewThatFits(in: .horizontal) {
                        bigItems(24)
                        bigItems(22)
                        bigItems(20)
                        bigItems(18)
                        HStack(spacing: 0) { items }
                    }
                } else {
                    HStack(spacing: 0) { items }
                }
            }
                .animation(reduceMotion ? nil : .easeOut(duration: 0.2), value: selection)
                .padding(.horizontal, 12)
                .padding(.top, 5)
                .background(Palette.ground.ignoresSafeArea(edges: .bottom))
        }
        .background(Palette.ground.ignoresSafeArea())
    }

    /// Natürliche Breiten mit gleichen Lücken.
    private func bigItems(_ size: CGFloat) -> some View {
        HStack(spacing: 0) {
            ForEach(tabs.indices, id: \.self) { index in
                if index > 0 { Spacer(minLength: 10) }
                item(index, size: size).fixedSize()
            }
        }
        .padding(.horizontal, 8)
    }

    @ViewBuilder private var items: some View {
        ForEach(tabs.indices, id: \.self) { index in
            item(index, size: 16).frame(maxWidth: .infinity)
        }
    }

    /// Der Strich gleitet zum neuen Reiter. Bei sehr großer Schrift stehen mehrere Fassungen der Leiste zur Wahl, dort springt er.
    @ViewBuilder private var mark: some View {
        if isBig {
            Capsule().fill(Palette.ink)
        } else {
            Capsule().fill(Palette.ink).matchedGeometryEffect(id: "strich", in: marks)
        }
    }

    private func item(_ index: Int, size: CGFloat) -> some View {
        let id = tabs[index].0
        let on = id == selection
        return Button { selection = id } label: {
            VStack(spacing: 4) {
                Text(tabs[index].1)
                    .font(.system(size: size, weight: on ? .semibold : .regular))
                    .foregroundStyle(on ? Palette.ink : Palette.muted)
                    .lineLimit(1)
                    .minimumScaleFactor(0.7)
                Color.clear.frame(width: 24, height: 3).overlay { if on { mark } }
            }
            .frame(maxWidth: .infinity, minHeight: 44)
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .accessibilityShowsLargeContentViewer { Text(tabs[index].1) }
        .accessibilityAddTraits(on ? [.isSelected, .isButton] : .isButton)
    }
}
