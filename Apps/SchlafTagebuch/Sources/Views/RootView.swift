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
    @State private var checkedOpenNight = false
    @MainActor private static var didSeed = false
    /// Ein Sprachwechsel zeichnet alles neu; man bleibt trotzdem auf seinem Reiter.
    @MainActor private static var lastTab = "night"

    /// Einstieg in den Nachtablauf: neu oder eine Nacht, die nach einem Neustart weiterläuft.
    struct NightEntry: Identifiable {
        let id = UUID()
        var running: Night?
    }

    var body: some View {
        @Bindable var core = core
        NachtShell(selection: $tab, tabs: [
            ("night", T("tab.night")), ("diary", T("tab.diary")), ("trend", T("tab.trend")), ("me", T("tab.me"))
        ]) { id in
            switch id {
            case "diary": DiaryView(onOpen: { morning = MorningDraft(night: $0) }, onAdd: { morning = .missed(existing: $0) })
            case "trend": TrendView()
            case "me": ProfileScreen()
            default: NightHomeView(onSleep: { evening = NightEntry() }, onOpenNight: { morning = MorningDraft(night: $0) })
            }
        }
        .fullScreenCover(item: $evening) { entry in
            NightFlowView(running: entry.running) { night in
                evening = nil
                if let night { morning = MorningDraft(night: night) }
            }
        }
        .sheet(item: $morning) { draft in
            MorningEntryView(draft: draft)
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
        .onChange(of: tab) { _, new in Self.lastTab = new }
        .task { await BedtimeReminder.refresh() }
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
            morning = MorningDraft(night: latest)
        }
        try? context.save()
    }

    /// Nur für automatische Bildschirmfotos in der CI (`-seedDemo YES -startTab diary`, `-shotOpen morning|night|ringing`).
    private func prepareForScreenshots() {
        let defaults = UserDefaults.standard
        guard !Self.didSeed else { return }
        Self.didSeed = true
        if let start = defaults.string(forKey: "startTab") { tab = start }
        if defaults.bool(forKey: "seedDemo"), ((try? context.fetchCount(FetchDescriptor<Night>())) ?? 0) == 0 {
            DemoNights.insert(into: context)
        }
        if defaults.bool(forKey: "seedDemo") {
            // Reste einer früheren Aufnahme entfernen (offene oder nur Minuten lange Nächte).
            for night in (try? context.fetch(FetchDescriptor<Night>())) ?? [] where (night.inBed ?? 0) < 3600 { context.delete(night) }
            try? context.save()
            NightState.clear()
        }
        switch defaults.string(forKey: "shotOpen") {
        case "night", "ringing":
            evening = NightEntry()
        case "morning":
            let latest = try? context.fetch(FetchDescriptor<Night>(sortBy: [SortDescriptor(\.bedtime, order: .reverse)])).first
            morning = latest.map { MorningDraft(night: $0) }
        case "add":
            morning = .missed(existing: ((try? context.fetch(FetchDescriptor<Night>())) ?? []).compactMap(\.wakeTime))
        case "empty":
            try? context.delete(model: Night.self)
        default:
            break
        }
    }
}

/// Eigene Menüleiste: vier Wörter ohne Symbole, aktiver Reiter mit Strich. Bei sehr großer Schrift 2 × 2 statt einer Zeile.
struct NachtShell<Content: View>: View {
    @Binding var selection: String
    let tabs: [(String, String)]
    @ViewBuilder let content: (String) -> Content
    @Environment(\.dynamicTypeSize) private var typeSize

    var body: some View {
        VStack(spacing: 0) {
            content(selection)
                .frame(maxWidth: .infinity, maxHeight: .infinity)
                .coversStatusBar()
            Rectangle().fill(Palette.line).frame(height: 1)
            Group {
                if typeSize.isAccessibilitySize {
                    LazyVGrid(columns: [GridItem(.flexible()), GridItem(.flexible())], spacing: 0) { items }
                } else {
                    HStack(spacing: 4) { items }
                }
            }
            .padding(.horizontal, 12)
            .padding(.top, 4)
            .background(Palette.ground.ignoresSafeArea(edges: .bottom))
        }
        .background(Palette.ground.ignoresSafeArea())
    }

    @ViewBuilder private var items: some View {
        ForEach(tabs.indices, id: \.self) { index in
            let id = tabs[index].0
            let on = id == selection
            Button { selection = id } label: {
                VStack(spacing: 5) {
                    Text(tabs[index].1)
                        .font(Typo.scaled(typeSize.isAccessibilitySize ? 12 : 16, weight: on ? .semibold : .regular))
                        .foregroundStyle(on ? Palette.ink : Palette.muted)
                        .lineLimit(1)
                        .minimumScaleFactor(0.7)
                    Capsule().fill(on ? Palette.accent : .clear).frame(width: 24, height: 3)
                }
                .frame(maxWidth: .infinity, minHeight: 44)
                .contentShape(Rectangle())
            }
            .buttonStyle(.plain)
            .accessibilityAddTraits(on ? [.isSelected, .isButton] : .isButton)
        }
    }
}
