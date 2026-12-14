import SwiftUI
import SwiftData
import PhotoCore

/// Hauptbereich (Entwurf: flache Leiste mit Linie oben, Beschriftung immer sichtbar):
/// Flüge · Suche · Rechte · Logbuch · Ich. Eigene Leiste, weil `TabShell` des Kerns einen Kamera-Knopf mit Foto-Auswertung startet.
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
        .background(Palette.paper)
        .tint(Palette.accent)
        .preferredColorScheme(appearance == 1 ? .light : appearance == 2 ? .dark : nil)
        .environment(nav)
        .reviewPrompt(core: core, isBusy: nav.tab == .add)
        .onAppear(perform: start)
        .onChange(of: core.wantsImmediateScan) { _, want in if want { core.wantsImmediateScan = false; nav.tab = .add } }
        .onChange(of: flights.map { "\($0.uuid)\($0.departure.timeIntervalSince1970)\($0.statusRaw)" }) { _, _ in replan() }
        .onChange(of: core.purchases.hasAccess) { _, _ in replan() }
    }

    private var bar: some View {
        HStack(spacing: 0) {
            tabButton(.flights, "tab.flights", "airplane")
            tabButton(.add, "tab.add", "magnifyingglass")
            tabButton(.rights, "tab.rights", "scalemass")
            tabButton(.logbook, "tab.logbook", "book.closed")
            tabButton(.me, "tab.me", "person")
        }
        .padding(.horizontal, 4)
        .padding(.top, 6)
        .frame(maxWidth: .infinity)
        .background(Palette.paper.ignoresSafeArea(edges: .bottom))
        .overlay(alignment: .top) { Rectangle().fill(Palette.ink).frame(height: Palette.rule) }
    }

    private func tabButton(_ tab: AppNav.Tab, _ key: String, _ symbol: String) -> some View {
        let on = nav.tab == tab
        return Button {
            if !on { Haptics.tick() }
            nav.tab = tab
        } label: {
            VStack(spacing: 4) {
                Rectangle().fill(on ? Palette.accent : Color.clear).frame(width: 24, height: 3)
                Image(systemName: symbol).font(.system(size: 19, weight: on ? .bold : .regular)).frame(height: 24)
                Text(T(key)).font(Typo.text(10.5, .semibold, .caption2)).lineLimit(1).minimumScaleFactor(0.7)
            }
            .foregroundStyle(on ? Palette.ink : Palette.muted)
            .frame(maxWidth: .infinity, minHeight: 50)
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .accessibilityLabel(T(key))
        .accessibilityAddTraits(on ? .isSelected : [])
        .accessibilityIdentifier("tab." + tab.rawValue)
    }

    private func start() {
        let defaults = UserDefaults.standard
        if let raw = defaults.string(forKey: "startTab"), let tab = AppNav.Tab(rawValue: raw) { nav.tab = tab }
        // Beim ersten Start Beispielflüge zeigen (als „Beispiel“ gekennzeichnet), solange es keine Flugdaten-Quelle gibt.
        DemoData.seed(into: context, force: defaults.bool(forKey: "seedDemo"))
        replan()
    }

    private func replan() {
        let f = flights, access = core.purchases.hasAccess
        Task { await ReminderPlanner.refresh(flights: f, hasAccess: access) }
    }
}

/// Beispielflüge (Fassung 1 ohne Flugdaten-Quelle; auch für Bildschirmfotos in der CI mit `-seedDemo YES`).
/// Alle als `sample` markiert und in der App mit „BEISPIEL“ gekennzeichnet.
enum DemoData {
    static let seededKey = "flug.seeded"

    @MainActor
    static func seed(into context: ModelContext, force: Bool = false, now: Date = .now) {
        let defaults = UserDefaults.standard
        guard force || !defaults.bool(forKey: seededKey) else { return }
        defaults.set(true, forKey: seededKey)
        let existing = (try? context.fetch(FetchDescriptor<Flight>())) ?? []
        if force { existing.filter(\.isSample).forEach { context.delete($0) } } else if !existing.isEmpty { return }
        for f in flights(now: now) { context.insert(f) }
        try? context.save()
    }

    /// Reise nach New York mit Umstieg in Frankfurt (morgen), Rückflug, und drei vergangene Flüge (einer mit Anspruch).
    static func flights(now: Date = .now, calendar: Calendar = .current) -> [Flight] {
        let src = SampleFlightSource(calendar: calendar)
        func day(_ n: Int) -> Date { calendar.date(byAdding: .day, value: n, to: calendar.startOfDay(for: now)) ?? now }
        func make(_ n: String, _ d: Int) -> Flight {
            let r = SampleFlightSource.routes.first { $0.number == n } ?? SampleFlightSource.invented(n)
            return Flight(info: src.info(r, day: day(d)))
        }
        let a = make("OS111", 1); a.seat = "14A"; a.inboundNumber = "OS112"; a.inboundOrigin = "Frankfurt"; a.inboundLanded = true
        let b = make("LH400", 1); b.seat = "32K"; b.arrivalTerminal = "1"; b.estimatedArrival = b.scheduledArrival.addingTimeInterval(15 * 60)
        b.registration = "D-AIXP"; b.inboundNumber = "LH107"; b.inboundOrigin = "München"; b.inboundLanded = true
        let c = make("OS88", 6)
        let p1 = make("EW9581", -42); p1.status = .landed; p1.actualArrival = p1.scheduledArrival.addingTimeInterval(221 * 60)
        p1.bookingCode = "K7Q2MX"
        let p2 = make("TP1271", -185); p2.status = .landed; p2.actualArrival = p2.scheduledArrival.addingTimeInterval(12 * 60)
        let p3 = make("LX1571", -120); p3.status = .cancelled; p3.cancellationNoticeDays = 2; p3.cause = .airline
        return [a, b, c, p1, p2, p3]
    }
}
