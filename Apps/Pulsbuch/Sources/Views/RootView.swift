import SwiftUI
import SwiftData
import PhotoCore

/// Unten nur Heute · Verlauf · Bericht, „Einstellungen“ oben rechts auf Heute. Eintragen ist eine Handlung (der eine Knopf auf
/// Heute), kein Bereich. Eigene Leiste statt `TabShell`, weil der Kern-Leiste immer ein Mittelknopf gehört.
struct RootView: View {
    @Environment(CoreServices.self) private var core
    @Environment(BadgeStore.self) private var badges
    @Environment(People.self) private var people
    @Environment(VeryHighNotes.self) private var notes
    @Environment(UndoCenter.self) private var undo
    @Environment(\.modelContext) private var context
    @Environment(\.scenePhase) private var scenePhase
    @Environment(\.dynamicTypeSize) private var dynamicTypeSize
    @Query(sort: \Reading.date, order: .reverse) private var everyone: [Reading]
    @AppStorage(LookVariant.storageKey) private var lookRaw = LookVariant.classic.rawValue
    @State private var tab = "today"
    /// „Heute“ steht in der neuen Gestaltung da: Ihr Grund reicht bis unter die Leiste.
    @State private var todayIsOnSky = false
    @State private var cover: Page?
    @State private var showsGuide = false
    @State private var showsOffer = false
    @State private var fullWeekEnd = AppClock.now

    enum Page: String, Identifiable {
        case entry, settings, week
        var id: String { rawValue }
    }

    private struct TabItem: Identifiable {
        let id: String
        let title: String
        let glyph: StrokeGlyph.Kind
    }

    private var tabs: [TabItem] {
        [TabItem(id: "today", title: T("tab.today"), glyph: .today),
         TabItem(id: "history", title: T("tab.history"), glyph: .history),
         TabItem(id: "report", title: T("tab.report"), glyph: .report)]
    }

    /// Messungen der angezeigten Person, neueste zuerst.
    private var readings: [Reading] { everyone.alive.filter { $0.person == people.activeID } }

    /// Sehr hohe Werte aller Personen mit ihrem Zeitpunkt.
    private var high: [ReadingValue] {
        everyone.alive.filter { Insights.isVeryHigh(systolic: $0.systolic, diastolic: $0.diastolic) }.map(\.value)
    }

    /// Heute ein sehr hoher Wert oder noch ein offener Hinweis, egal bei wem: keine Feier, keine Frage nach einer Bewertung.
    private var isQuiet: Bool { notes.hasOpen || VeryHighNotes.isQuietDay(high, now: AppClock.now) }

    /// Neunzig Tage; für automatische Bildschirmfotos auch `-shotPeriod month`.
    private static var offerPeriod: Period {
        #if DEBUG
        if let wanted = UserDefaults.standard.string(forKey: "shotPeriod").flatMap(Period.init(rawValue:)) { return wanted }
        #endif
        return .quarter
    }

    var body: some View {
        VStack(spacing: 0) {
            Group {
                switch tab {
                case "history": HistoryView(readings: readings, onAdd: { cover = .entry })
                case "report": ReportView(readings: readings)
                default: TodayView(readings: readings, onAdd: { cover = .entry }, onGuide: { showsGuide = true },
                                  onSettings: { cover = .settings }, isOnSky: $todayIsOnSky)
                }
            }
            // Andere Person oder andere Schriftgröße: Seite frisch aufbauen.
            .id("\(people.activeID)-\(dynamicTypeSize)")
            .frame(maxWidth: .infinity, maxHeight: .infinity)
            .readableWidth()
            UndoBar()
            wordBar
        }
        .background { if isOnSky { BoldSkyView() } }
        .background(Praxis.paper)
        .tint(Praxis.ink)
        .modifier(MomentNotice(badges: badges))
        .offerCover($showsOffer, period: Self.offerPeriod)
        .fullScreenCover(item: $cover, onDismiss: celebrateIfDue) { page in
            switch page {
            case .entry: EntryView(existing: nil) { tab = "today" }
            case .settings: MeView()
            case .week:
                WeekDoneView(readings: readings.map(\.value), lastDay: fullWeekEnd, onReport: {
                    tab = "report"
                    cover = nil
                }, onClose: { cover = nil })
            }
        }
        .sheet(isPresented: $showsGuide) { MeasuringGuideView() }
        .onAppear(perform: start)
        .onChange(of: high) { _, _ in updateNotes() }
        .modifier(UndoEnds(tab: tab, opened: cover?.rawValue, person: people.activeID))
        .task {
            await HealthSync.flush(from: context)
            await importFromHealth()
        }
        .onChange(of: scenePhase) { _, phase in
            if phase == .background { undo.clear() }
            guard phase == .active else { return }
            updateNotes()
            Task {
                await HealthSync.flush(from: context)
                await importFromHealth()
            }
            // Mitteilungen inzwischen in den iPhone-Einstellungen erlaubt: Erinnerungen nachholen.
            ReminderScheduler.apply(ask: false)
        }
        // Als eigene, unsichtbare Fläche: An einem Tag mit sehr hohem Wert gibt es sie nicht, also fragt auch niemand.
        .background { if !isQuiet { Color.clear.reviewPrompt(core: core, isBusy: cover != nil) } }
    }

    private var isOnSky: Bool {
        if tab == "history" { return LookVariant.shown(lookRaw) == .bold }
        return tab == "today" && todayIsOnSky
    }

    private func updateNotes() {
        let all = Dictionary(grouping: everyone.alive, by: \.person)
        for person in people.list { notes.update((all[person.id] ?? []).map(\.value), person: person.id) }
    }

    private func importFromHealth() async {
        let count = await HealthSync.importNew(into: context)
        if count > 0 { celebrateIfDue() }
    }

    /// Sieben Tage morgens und abends gemessen: einmal groß zeigen, frühestens nach einer Woche wieder.
    private func celebrateIfDue() {
        let now = AppClock.now
        guard cover == nil, !showsGuide, !showsOffer, !isQuiet,
              let end = Insights.fullWeekEnd(readings.map(\.value), now: now),
              WeekMilestone.isDue(person: people.activeID, now: now) else { return }
        WeekMilestone.mark(person: people.activeID, now: now)
        fullWeekEnd = end
        cover = .week
    }

    /// Startargumente für automatische Bildschirmfotos.
    private func start() {
        let defaults = UserDefaults.standard
        DemoData.seedIfRequested(context: context, people: people, notes: notes)
        updateNotes()
        if let wanted = defaults.string(forKey: "startTab") {
            if wanted == "me" { cover = .settings } else { tab = wanted }
        }
        switch defaults.string(forKey: "shotOpen") {
        case "entry": cover = .entry
        case "week": cover = .week
        case "guide": showsGuide = true
        // Verlauf nach dem Löschen: nur das Angebot, gelöscht wird nichts.
        case "undo":
            Task {
                // Erst nach dem Wechsel zum Reiter, der das Angebot sonst wieder wegnimmt.
                try? await Task.sleep(nanoseconds: 500_000_000)
                undo.propose(T("undo.reading", "134/84")) {}
            }
        default: break
        }
        if defaults.bool(forKey: "showPaywall") { showsOffer = true }
    }

    private var wordBar: some View {
        HStack(spacing: 0) {
            ForEach(tabs) { item in
                let on = item.id == tab
                Button {
                    tab = item.id
                } label: {
                    VStack(spacing: 4) {
                        StrokeGlyph(kind: item.glyph, color: on ? Praxis.ink : Praxis.mute).frame(height: 24)
                        Text(item.title)
                            .font(Praxis.text(13, on ? .semibold : .regular, relativeTo: .footnote, max: 22))
                            .foregroundStyle(on ? Praxis.ink : Praxis.mute)
                            .lineLimit(1)
                            .minimumScaleFactor(0.7)
                    }
                    .padding(.top, 8)
                    .frame(maxWidth: .infinity, minHeight: 50, alignment: .top)
                    .contentShape(Rectangle())
                }
                .buttonStyle(.plain)
                .accessibilityAddTraits(on ? [.isSelected] : [])
                .accessibilityIdentifier("tab.\(item.id)")
            }
        }
        .padding(.horizontal, 12)
        .background(isOnSky ? Color.clear : Praxis.card)
        .overlay(alignment: .top) { if !isOnSky { Rectangle().fill(Praxis.line).frame(height: 1) } }
    }
}
