import SwiftUI
import SwiftData
import PhotoCore

/// Hauptbereich (Entwurf Runde 2: helle Leiste mit feiner Linie oben, Beschriftung immer sichtbar, Auswahl in Akzentfarbe):
/// Flüge · Neu · Rechte · Logbuch · Ich. Eigene Leiste, weil `TabShell` des Kerns einen Kamera-Knopf mit Foto-Auswertung startet.
struct RootView: View {
    @Environment(CoreServices.self) private var core
    @Environment(\.modelContext) private var context
    @Query private var flights: [Flight]
    @State private var nav = AppNav()
    @AppStorage(Prefs.appearanceKey) private var appearance = 0

    var body: some View {
        VStack(spacing: 0) {
            Group {
                switch nav.tab {
                case .flights: FlightsView()
                case .add: AddFlightView()
                case .rights: RightsView()
                case .logbook: LogbookView()
                case .me: ProfileView()
                }
            }
            .frame(maxWidth: .infinity, maxHeight: .infinity)
            if let removal = nav.removal {
                UndoBar(removal: removal) {
                    guard removal.restore(among: flights, context: context) else { return }
                    nav.removal = nil
                    Haptics.success()
                } onClose: { nav.removal = nil }
                .id(removal.id)
            }
            bar
        }
        #if DEBUG
        .opacity(ShotTime.wantsSheet && !nav.sheetSeen ? 0 : 1)
        #endif
        .background(Palette.paper)
        .tint(Palette.accent)
        .preferredColorScheme(appearance == 1 ? .light : appearance == 2 ? .dark : nil)
        .environment(nav)
        .tellsWhenNotSaved()
        .onChange(of: nav.tab) { _, _ in nav.removal = nil }
        .reviewPrompt(core: core, isBusy: nav.tab == .add)
        .onAppear(perform: start)
        .onChange(of: core.wantsImmediateScan) { _, want in if want { core.wantsImmediateScan = false; nav.tab = .add } }
        // Was in den Mitteilungen steht, entscheidet: Auch ein neues Gate, eine andere Nummer oder Strecke plant neu.
        .onChange(of: ReminderPlanner.plans(flights: flights)) { _, _ in replan() }
        .onChange(of: core.purchases.hasAccess) { _, _ in replan() }
    }

    private var bar: some View {
        HStack(spacing: 0) {
            tabButton(.flights, "tab.flights", .plane)
            tabButton(.add, "tab.add", .plus)
            tabButton(.rights, "tab.rights", .scales)
            tabButton(.logbook, "tab.logbook", .book)
            tabButton(.me, "tab.me", .person)
        }
        .padding(.horizontal, 4)
        // Ohne Home-Balken ist die Leiste 58 hoch, sonst liegt darunter der freie Rand.
        .padding(.bottom, Screen.isSmall ? 0 : -8)
        .background(Palette.paper.ignoresSafeArea(edges: .bottom))
        .overlay(alignment: .top) { Line() }
    }

    private func tabButton(_ tab: AppNav.Tab, _ key: String, _ glyph: Glyph) -> some View {
        let on = nav.tab == tab
        return Button {
            if !on { Haptics.tick() }
            nav.tab = tab
        } label: {
            VStack(spacing: 4) {
                Icon(glyph)
                // Feste Größe wie in Apples Leisten; langes Drücken zeigt den Reiter groß.
                Text(T(key)).font(.custom("Onest-SemiBold", fixedSize: 11)).lineLimit(1)
            }
            .foregroundStyle(on ? Palette.accent : Palette.muted)
            .padding(.top, 8)
            .frame(maxWidth: .infinity, minHeight: 58, alignment: .top)
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .accessibilityLabel(T(key))
        .accessibilityShowsLargeContentViewer {
            VStack { Icon(glyph, size: 60); Text(T(key)) }
        }
        .accessibilityAddTraits(on ? .isSelected : [])
        .accessibilityIdentifier("tab." + tab.rawValue)
    }

    private func start() {
        #if DEBUG
        if ShotTime.isShot {
            let defaults = UserDefaults.standard
            if let raw = defaults.string(forKey: "startTab"), let tab = AppNav.Tab(rawValue: raw) { nav.tab = tab }
            DemoData.seedShot(into: context)
            nav.remindersDenied = defaults.bool(forKey: "shotDenied")
            // `-shotUndo YES`: Der letzte Flug ist eben gelöscht, über der Leiste steht „Rückgängig“.
            if defaults.bool(forKey: "shotUndo") {
                let all = (try? context.fetch(FetchDescriptor<Flight>(sortBy: [SortDescriptor(\.scheduledDeparture)]))) ?? []
                if let last = all.last { nav.removal = Removal.remove(last, from: all, context: context) }
            }
            return
        }
        #endif
        DemoData.removeAutomaticSamples(context)
        // Mitten in der Eingabe beendet: gleich dorthin zurück.
        if HeldEntry.load() != nil { nav.tab = .add }
        replan()
    }

    private func replan() {
        // Bildschirmfotos fragen nicht nach Mitteilungen.
        guard !ShotTime.isShot else { return }
        let f = flights, access = core.purchases.hasAccess
        Task { nav.remindersDenied = await ReminderPlanner.refresh(flights: f, hasAccess: access) == .denied }
    }
}

/// Beispielflüge zum Ansehen: nur auf Tipp („Beispiel ansehen“), mit „Beispiel“ gekennzeichnet, ohne Einfluss auf Gratis-Plätze,
/// Rechte, Logbuch und Erinnerungen. Mit dem ersten eigenen Flug verschwinden sie.
enum DemoData {
    /// Merker älterer Fassungen, die beim ersten Start von selbst Beispiele angelegt haben.
    static let seededKey = "flug.seeded"
    static let cleanedKey = "flug.samplesCleaned"

    @MainActor
    static func seed(into context: ModelContext, source: FlightSource = .sample, now: Date = .now) {
        let existing = (try? context.fetch(FetchDescriptor<Flight>())) ?? []
        if source == .sample { existing.filter(\.isSample).forEach { context.delete($0) } } else if !existing.isEmpty { return }
        for f in flights(now: now, source: source) { context.insert(f) }
        context.keep()
    }

    @MainActor
    static func removeSamples(from context: ModelContext) {
        dropSamples(from: context)
        context.keep()
    }

    /// Ohne zu sichern: Das tut, wer dafür einen eigenen Flug einträgt.
    @MainActor
    static func dropSamples(from context: ModelContext) {
        let existing = (try? context.fetch(FetchDescriptor<Flight>())) ?? []
        existing.filter(\.isSample).forEach { context.delete($0) }
    }

    /// Einmalig die von einer älteren Fassung ungefragt angelegten Beispiele entfernen.
    @MainActor
    static func removeAutomaticSamples(_ context: ModelContext, defaults: UserDefaults = .standard) {
        guard defaults.bool(forKey: seededKey), !defaults.bool(forKey: cleanedKey) else { return }
        defaults.set(true, forKey: cleanedKey)
        removeSamples(from: context)
    }

    /// Reise nach New York mit Umstieg in Frankfurt (morgen), Rückflug, und drei vergangene Flüge (einer mit Anspruch).
    static func flights(now: Date = .now, calendar: Calendar = .app, source: FlightSource = .sample) -> [Flight] {
        func make(_ r: SampleFlights.Route, _ d: Int) -> Flight {
            let day = calendar.date(byAdding: .day, value: d, to: calendar.startOfDay(for: now)) ?? now
            return SampleFlights.flight(r, day: day, source: source, calendar: calendar)
        }
        let a = make(SampleFlights.connectionOut, 1); a.seat = "14A"
        a.leaveAt = a.scheduledDeparture.addingTimeInterval(-150 * 60); a.boardingAt = a.scheduledDeparture.addingTimeInterval(-40 * 60)
        let b = make(SampleFlights.longOut, 1); b.seat = "32K"; b.arrivalTerminal = "1"
        let c = make(SampleFlights.longBack, 6)
        let p1 = make(SampleFlights.palma, -42); p1.actualArrival = p1.scheduledArrival.addingTimeInterval(221 * 60)
        p1.bookingCode = "K7Q2MX"
        let p2 = make(SampleFlights.lisbon, -185); p2.actualArrival = p2.scheduledArrival.addingTimeInterval(12 * 60)
        let p3 = make(SampleFlights.zurich, -120); p3.disruption = .cancellation; p3.cancellationNoticeDays = 2; p3.cause = .airline; p3.rerouted = false
        return [a, b, c, p1, p2, p3]
    }
}
