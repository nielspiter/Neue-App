import SwiftUI
import SwiftData
import PhotoCore

/// Menü: vier Text-Reiter Nacht · Tagebuch · Verlauf · Ich. „Gute Nacht“ ist eine getrennte Hauptaktion auf der Seite Nacht.
struct RootView: View {
    @Environment(\.modelContext) private var context
    @Environment(\.scenePhase) private var scenePhase
    @Environment(CoreServices.self) private var core
    @State private var tab = RootView.lastTab
    @State private var evening: NightEntry?
    @State private var morning: MorningDraft?
    /// Gerade eingetragene Nacht: Ihre Linie wächst im Tagebuch einmal.
    @State private var fresh: UUID?
    @MainActor private static var didSeed = false
    /// Ein Sprachwechsel zeichnet alles neu; man bleibt trotzdem auf seinem Reiter.
    @MainActor private static var lastTab = "night"

    /// Einstieg in den Nachtablauf: neu oder eine Nacht, die nach einem Neustart weiterläuft.
    struct NightEntry: Identifiable {
        let id = UUID()
        var running: Night?
        var withAlarm = true
    }

    var body: some View {
        @Bindable var core = core
        NachtShell(selection: $tab, tabs: [
            ("night", T("tab.night")), ("diary", T("tab.diary")), ("trend", T("tab.trend")), ("me", T("tab.me"))
        ]) { id in
            switch id {
            case "diary": DiaryView(fresh: fresh, onEdit: { morning = $0 }, onNight: { tab = "night" })
            case "trend": TrendView(onNight: { tab = "night" })
            case "me": ProfileScreen()
            default: NightHomeView(onSleep: { startNight(withAlarm: $0) }, onOpenNight: { morning = MorningDraft(night: $0) })
            }
        }
        .fullScreenCover(item: $evening) { entry in
            NightFlowView(running: entry.running, withAlarm: entry.withAlarm) { night in
                evening = nil
                if let night { morning = MorningDraft(night: night, isFresh: true) }
            }
        }
        .sheet(item: $morning) { draft in
            MorningEntryView(draft: draft) { night, isFirst in
                guard isFirst else { return }
                fresh = night.id
                tab = "diary"
            }
        }
        .fullScreenCover(isPresented: $core.isPaywallPresented) {
            PlusScreen { core.isPaywallPresented = false }
        }
        .onAppear {
            prepareForScreenshots()
            continueOpenNight()
        }
        .onChange(of: scenePhase) { _, phase in
            guard phase == .active else { return }
            continueOpenNight()
            // Wurde die Erlaubnis inzwischen entzogen, darf der Schalter nicht auf „an“ stehen bleiben.
            Task { await BedtimeReminder.refresh() }
        }
        .onChange(of: tab) { _, new in
            Self.lastTab = new
            if new != "diary" { fresh = nil }
        }
        .task { await BedtimeReminder.refresh() }
    }

    /// Ohne Hereinfahren: Der Nachtbildschirm liegt auf der Startseite und wird dort dunkel.
    private func startNight(withAlarm: Bool) {
        var still = Transaction()
        still.disablesAnimations = true
        withTransaction(still) { evening = NightEntry(withAlarm: withAlarm) }
    }

    /// Wurde die App nachts beendet, ist noch eine Nacht ohne Aufstehzeit da: weitermachen oder abschließen, nie verlieren.
    private func continueOpenNight() {
        guard evening == nil, morning == nil, !AlarmEngine.shared.isRunning else { return }
        let open = FetchDescriptor<Night>(predicate: #Predicate { $0.wakeTime == nil }, sortBy: [SortDescriptor(\.bedtime, order: .reverse)])
        guard let nights = try? context.fetch(open), let latest = nights.first else {
            NightState.clear()
            return
        }
        // Ältere offene Nächte (sollte es nicht geben) mit der Weckzeit abschließen, damit sie im Tagebuch stehen.
        for old in nights.dropFirst() { old.wakeTime = old.alarmTime ?? old.bedtime.addingTimeInterval(8 * 3600) }
        switch NightRecovery.decide(bedtime: latest.bedtime, storedAlarm: latest.alarmTime, state: NightState.load()) {
        case .resume:
            evening = NightEntry(running: latest)
        case let .finish(wake):
            latest.wakeTime = wake
            // Räumt auch übrig gebliebene Mitteilungen und den System-Wecker weg.
            AlarmEngine.shared.stop()
            morning = MorningDraft(night: latest, isFresh: true)
        }
        try? context.save()
    }

    /// Nur für automatische Bildschirmfotos in der CI (`-seedDemo YES -startTab diary`, `-shotOpen morning|night|ringing`).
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
        case "night", "ringing":
            evening = NightEntry()
        case "nightFree":
            evening = NightEntry(withAlarm: false)
        case "morning", "morningOpen":
            guard let latest else { break }
            // Eintrag direkt nach dem Aufstehen: In der Nacht steht noch nichts, der Entwurf zeigt die Auswahl (oder nichts).
            let chosen = MorningDraft(night: latest, isFresh: true)
            latest.feeling = 0
            latest.latency = .unknown
            latest.wakeupCount = nil
            morning = shot == "morning" ? chosen : MorningDraft(night: latest, isFresh: true)
        case "edit":
            morning = latest.map { MorningDraft(night: $0) }
        case "add":
            morning = .missed(existing: ((try? context.fetch(FetchDescriptor<Night>())) ?? []).compactMap(\.wakeTime), now: ShotClock.now())
        case "empty":
            for night in (try? context.fetch(FetchDescriptor<Night>())) ?? [] { context.delete(night) }
            try? context.save()
        default:
            break
        }
    }
}

/// Eigene Menüleiste: vier Wörter ohne Symbole, aktiver Reiter mit Strich. Bleibt bei jeder Schriftgröße eine Zeile und
/// wächst so weit mit, wie alle vier Wörter gleich groß hineinpassen; gedrückt halten zeigt das Wort groß.
struct NachtShell<Content: View>: View {
    @Binding var selection: String
    let tabs: [(String, String)]
    @ViewBuilder let content: (String) -> Content
    @Environment(\.dynamicTypeSize) private var typeSize

    private var isBig: Bool { typeSize.isAccessibilitySize }

    var body: some View {
        VStack(spacing: 0) {
            content(selection)
                .frame(maxWidth: .infinity, maxHeight: .infinity)
                .coversStatusBar()
            // Bei sehr großer Schrift eine Fläche statt einer Linie: Sonst stünde sie oft doppelt neben der Trennlinie einer Zeile.
            if !isBig { Hairline() }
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
                .padding(.horizontal, 12)
                .padding(.top, 5)
                .background((isBig ? Palette.card : Palette.ground).ignoresSafeArea(edges: .bottom))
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
                Capsule().fill(on ? Palette.accent : .clear).frame(width: 24, height: 3)
            }
            .frame(maxWidth: .infinity, minHeight: 44)
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .accessibilityShowsLargeContentViewer { Text(tabs[index].1) }
        .accessibilityAddTraits(on ? [.isSelected, .isButton] : .isButton)
    }
}
