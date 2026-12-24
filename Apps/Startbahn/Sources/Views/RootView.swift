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
            bar
        }
        .opacity(ShotTime.wantsSheet && !nav.sheetSeen ? 0 : 1)
        .background(Palette.paper)
        .tint(Palette.accent)
        .preferredColorScheme(appearance == 1 ? .light : appearance == 2 ? .dark : nil)
        .environment(nav)
        .reviewPrompt(core: core, isBusy: nav.tab == .add)
        .onAppear(perform: start)
        .onChange(of: core.wantsImmediateScan) { _, want in if want { core.wantsImmediateScan = false; nav.tab = .add } }
        // Was in den Mitteilungen steht, entscheidet: Auch ein neues Gate, eine andere Nummer oder Strecke plant neu.
        .onChange(of: ReminderPlanner.plans(flights: flights)) { _, _ in replan() }
        .onChange(of: core.purchases.hasAccess) { _, _ in replan() }
    }

    private var bar: some View {
        HStack(spacing: 0) {
            tabButton(.flights, "tab.flights", "airplane")
            tabButton(.add, "tab.add", "plus")
            tabButton(.rights, "tab.rights", nil)
            tabButton(.logbook, "tab.logbook", "book.closed")
            tabButton(.me, "tab.me", "person")
        }
        .padding(.horizontal, 4)
        .padding(.top, 6)
        .frame(maxWidth: .infinity)
        .background(Palette.paper.ignoresSafeArea(edges: .bottom))
        .overlay(alignment: .top) { Rectangle().fill(Palette.hair).frame(height: Palette.rule) }
    }

    private func tabButton(_ tab: AppNav.Tab, _ key: String, _ symbol: String?) -> some View {
        let on = nav.tab == tab
        return Button {
            if !on { Haptics.tick() }
            nav.tab = tab
        } label: {
            VStack(spacing: 4) {
                Group {
                    if let symbol {
                        Image(systemName: symbol).font(.system(size: 19, weight: on ? .semibold : .regular))
                    } else {
                        ScalesIcon().stroke(style: StrokeStyle(lineWidth: on ? 2.1 : 1.75, lineCap: .round, lineJoin: .round)).frame(width: 24, height: 24)
                    }
                }
                .frame(height: 24)
                // Feste Größe wie in Apples Leisten; langes Drücken zeigt den Reiter groß.
                Text(T(key)).font(.custom("Onest-SemiBold", fixedSize: 11)).lineLimit(1)
            }
            .foregroundStyle(on ? Palette.accent : Palette.muted)
            .frame(maxWidth: .infinity, minHeight: 50)
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .accessibilityLabel(T(key))
        .accessibilityShowsLargeContentViewer { if let symbol { Label(T(key), systemImage: symbol) } else { Text(T(key)) } }
        .accessibilityAddTraits(on ? .isSelected : [])
        .accessibilityIdentifier("tab." + tab.rawValue)
    }

    private func start() {
        let defaults = UserDefaults.standard
        if let raw = defaults.string(forKey: "startTab"), let tab = AppNav.Tab(rawValue: raw) { nav.tab = tab }
        DemoData.removeAutomaticSamples(context)
        // Nur für Bildschirmfotos in der CI: Flüge, wie sie jemand von Hand eingetragen hätte.
        if defaults.bool(forKey: "seedDemo") { DemoData.seed(into: context, source: .user, only: defaults.string(forKey: "shotOnly")) }
        if ShotTime.isShot { DemoData.seedShotCases(into: context, number: defaults.string(forKey: "shotCase"), delay: defaults.integer(forKey: "shotDelay")) }
        replan()
    }

    private func replan() {
        let f = flights, access = core.purchases.hasAccess
        Task { nav.remindersDenied = await ReminderPlanner.refresh(flights: f, hasAccess: access) == .denied }
    }
}

/// Waage für „Rechte“, im Feld 24 gezeichnet: Säule, Fuß, Balken, je Seite zwei Fäden und eine Schale.
struct ScalesIcon: Shape {
    func path(in r: CGRect) -> Path {
        let s = r.width / 24
        func pt(_ x: CGFloat, _ y: CGFloat) -> CGPoint { CGPoint(x: r.minX + x * s, y: r.minY + y * s) }
        var p = Path()
        p.move(to: pt(12, 3.5))
        p.addLine(to: pt(12, 20))
        p.move(to: pt(7.5, 20.5))
        p.addLine(to: pt(16.5, 20.5))
        p.addLines([pt(4.5, 7.5), pt(12, 5.5), pt(19.5, 7.5)])
        for x: CGFloat in [5, 19] {
            p.move(to: pt(x - 3, 14))
            p.addLine(to: pt(x, 7.5))
            p.addLine(to: pt(x + 3, 14))
            p.move(to: pt(x - 3, 14))
            p.addCurve(to: pt(x + 3, 14), control1: pt(x - 3, 17.4), control2: pt(x + 3, 17.4))
        }
        return p
    }
}

/// Beispielflüge zum Ansehen: nur auf Tipp („Beispiel ansehen“), mit „Beispiel“ gekennzeichnet, ohne Einfluss auf Gratis-Plätze,
/// Rechte, Logbuch und Erinnerungen. Mit dem ersten eigenen Flug verschwinden sie.
enum DemoData {
    /// Merker älterer Fassungen, die beim ersten Start von selbst Beispiele angelegt haben.
    static let seededKey = "flug.seeded"
    static let cleanedKey = "flug.samplesCleaned"

    @MainActor
    static func seed(into context: ModelContext, source: FlightSource = .sample, only number: String? = nil, now: Date = .now) {
        let existing = (try? context.fetch(FetchDescriptor<Flight>())) ?? []
        if source == .sample { existing.filter(\.isSample).forEach { context.delete($0) } } else if !existing.isEmpty { return }
        for f in flights(now: now, source: source) where number == nil || f.number == number { context.insert(f) }
        try? context.save()
    }

    /// Nur für Bildschirmfotos: ein Fall außerhalb der EU (`UA12`), einer ohne Ankunft (`OS455`), einer in die EU ohne Angabe, wer flog (`LH401`), ein vorverlegter (`OS453`), ein verspäteter nächster Abflug (`-shotDelay 60`).
    @MainActor
    static func seedShotCases(into context: ModelContext, number: String?, delay: Int, now: Date = .now) {
        let dep = Calendar.current.startOfDay(for: now).addingTimeInterval(-6 * 86_400 + 9 * 3600)
        if number == "UA12" {
            let f = Flight(number: "UA12", origin: "JFK", destination: "LAX", scheduledDeparture: dep, scheduledArrival: dep.addingTimeInterval(380 * 60))
            f.actualArrival = f.scheduledArrival.addingTimeInterval(240 * 60)
            context.insert(f)
        } else if number == "OS455" {
            context.insert(Flight(number: "OS455", origin: "VIE", destination: "LHR", scheduledDeparture: dep, scheduledArrival: dep.addingTimeInterval(150 * 60)))
        }
        if number == "LH401" {
            let f = Flight(number: "LH401", origin: "JFK", destination: "FRA", scheduledDeparture: dep, scheduledArrival: dep.addingTimeInterval(440 * 60))
            f.actualArrival = f.scheduledArrival.addingTimeInterval(250 * 60)
            context.insert(f)
        } else if number == "OS453" {
            let f = Flight(number: "OS453", origin: "VIE", destination: "LHR", scheduledDeparture: dep, scheduledArrival: dep.addingTimeInterval(150 * 60))
            f.setNewDeparture(dep.addingTimeInterval(-95 * 60))
            context.insert(f)
        }
        if delay > 0, let next = ((try? context.fetch(FetchDescriptor<Flight>())) ?? []).filter({ $0.isUpcoming(now: now) }).min(by: { $0.departure < $1.departure }) {
            next.setNewDeparture(next.scheduledDeparture.addingTimeInterval(TimeInterval(delay * 60)))
        }
        try? context.save()
    }

    @MainActor
    static func removeSamples(from context: ModelContext) {
        let existing = (try? context.fetch(FetchDescriptor<Flight>())) ?? []
        existing.filter(\.isSample).forEach { context.delete($0) }
        try? context.save()
    }

    /// Einmalig die von einer älteren Fassung ungefragt angelegten Beispiele entfernen.
    @MainActor
    static func removeAutomaticSamples(_ context: ModelContext, defaults: UserDefaults = .standard) {
        guard defaults.bool(forKey: seededKey), !defaults.bool(forKey: cleanedKey) else { return }
        defaults.set(true, forKey: cleanedKey)
        removeSamples(from: context)
    }

    /// Reise nach New York mit Umstieg in Frankfurt (morgen), Rückflug, und drei vergangene Flüge (einer mit Anspruch).
    static func flights(now: Date = .now, calendar: Calendar = .current, source: FlightSource = .sample) -> [Flight] {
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
