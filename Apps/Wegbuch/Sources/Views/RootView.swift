import SwiftUI
import PhotoCore

/// Was über dem Hauptbereich geöffnet ist.
enum Sheet: Identifiable {
    case plus
    case newTrip
    /// Fahrt von Hand mit vorgewähltem Ziel (Etikett „Zuletzt:“ im Plus-Menü).
    case newTripTo(String)
    /// Lücke nachtragen: Fahrt von Hand mit Tacho von–bis.
    case fillGap(Double, Double)
    case edit(Trip)
    case odometer
    case record

    var id: String {
        switch self {
        case .plus: return "plus"
        case .newTrip: return "new"
        case .newTripTo(let to): return "new-\(to)"
        case .fillGap(let a, let b): return "gap-\(a)-\(b)"
        case .edit(let trip): return "edit-\(trip.id)"
        case .odometer: return "odo"
        case .record: return "record"
        }
    }

    /// Legt eine neue Fahrt an (zählt für die Gratis-Grenze).
    var addsTrip: Bool {
        switch self {
        case .newTrip, .newTripTo, .fillGap: return true
        default: return false
        }
    }
}

/// Hauptbereich wie beim Leitbild: Eingang · Fahrten · NEU · Bericht · Mehr, mit eigener Menüleiste („Dock“).
struct RootView: View {
    @Environment(CoreServices.self) private var core
    @Environment(LogbookStore.self) private var store
    @Environment(AutoTracker.self) private var tracker
    @Environment(TripNotifier.self) private var notifier
    @Environment(\.scenePhase) private var scenePhase
    @State private var tab = "inbox"
    @State private var sheet: Sheet?
    /// Gewählter Zeitraum im Bericht (nil = laufender Monat); hier, damit die Berichts-Erinnerung den Vormonat vorwählen kann.
    @State private var reportChoice: Int?
    @MainActor private static var didSeed = false

    var body: some View {
        VStack(spacing: 0) {
            TabView(selection: $tab) {
                InboxView(sheet: $sheet, openMore: { tab = "more" })
                    .tag("inbox")
                    .toolbar(.hidden, for: .tabBar)
                TripsView(sheet: $sheet)
                    .tag("trips")
                    .toolbar(.hidden, for: .tabBar)
                ReportView(choice: $reportChoice)
                    .tag("report")
                    .toolbar(.hidden, for: .tabBar)
                MoreView()
                    .tag("more")
                    .toolbar(.hidden, for: .tabBar)
            }
            WegDock(selection: $tab, openCount: store.openTrips.count) { sheet = .plus }
        }
        .ignoresSafeArea(.keyboard, edges: .bottom)
        .wegScreen()
        .sheet(item: $sheet) { item in
            switch item {
            case .plus:
                PlusView { next in
                    sheet = nil
                    DispatchQueue.main.asyncAfter(deadline: .now() + 0.35) { open(next) }
                }
                .presentationDetents([.large])
            case .newTrip:
                TripEditorView(mode: .new)
            case .newTripTo(let to):
                TripEditorView(mode: .new, presetTo: to)
            case .fillGap(let a, let b):
                TripEditorView(mode: .new, presetOdo: (a, b))
            case .edit(let trip):
                if trip.isOpen {
                    ClassifyView(first: trip)
                } else {
                    TripEditorView(mode: .edit(trip))
                }
            case .odometer:
                OdometerSheet()
                    .presentationDetents([.medium, .large])
            case .record:
                RecordSheet()
                    .presentationDetents([.medium, .large])
            }
        }
        .reviewPrompt(core: core, isBusy: sheet != nil)
        .onAppear(perform: prepare)
        // Fahrterkennung gehört zum Abo: Zugang nach dem Laden der Käufe weitergeben (auch wenn er endet).
        .task {
            await core.purchases.refreshEntitlements()
            tracker.setAccess(core.purchases.hasAccess)
        }
        .onChange(of: core.purchases.hasAccess) { _, access in tracker.setAccess(access) }
        // Tippen auf die Mitteilung „Fahrt erkannt“: Eingang und Einordnen dieser Fahrt öffnen.
        .onChange(of: notifier.openTripID, initial: true) { _, id in openFromNotice(id) }
        // Tippen auf „Monatsbericht bereit“: Bericht mit dem Vormonat öffnen.
        .onChange(of: notifier.openReport, initial: true) { _, open in
            guard open else { return }
            notifier.openReport = false
            sheet = nil
            reportChoice = ReportView.previousMonthIndex
            tab = "report"
        }
        // Kurzbefehl (Siri, Kurzbefehle-App): „Fahrt starten / beenden“, „Offene Fahrten zeigen“.
        .onChange(of: ShortcutRouter.shared.pending, initial: true) { _, _ in openFromShortcut() }
        // App verlassen: wartende Einordnungen („Rückgängig“) sofort ins Buch schreiben.
        .onChange(of: scenePhase) { _, phase in
            if phase != .active { store.commitPending() }
        }
    }

    private func openFromNotice(_ id: UUID?) {
        guard let id else { return }
        notifier.openTripID = nil
        guard let trip = store.trips.first(where: { $0.id == id }), trip.isOpen else { return }
        tab = "inbox"
        if sheet == nil {
            sheet = .edit(trip)
        } else {
            sheet = nil
            DispatchQueue.main.asyncAfter(deadline: .now() + 0.35) { sheet = .edit(trip) }
        }
    }

    /// Führt den Wunsch eines Kurzbefehls aus wie ein Tippen im Plus-Menü (`open(.record)`), sonst Eingang.
    private func openFromShortcut() {
        guard let action = ShortcutRouter.shared.take() else { return }
        tab = "inbox"
        guard ShortcutRoute.route(for: action, isRunning: store.running != nil) == .record else { return }
        if sheet == nil {
            open(.record)
        } else {
            sheet = nil
            DispatchQueue.main.asyncAfter(deadline: .now() + 0.35) { open(.record) }
        }
    }

    /// Neue Fahrt nur innerhalb der Gratis-Grenze oder mit Abo; sonst ehrlich die Bezahlseite.
    private func open(_ next: Sheet) {
        let overLimit = !core.purchases.hasAccess && store.tripsThisMonth() >= Rules.freeTripsPerMonth
        if next.addsTrip, overLimit {
            core.isPaywallPresented = true
            return
        }
        if case .record = next, store.running == nil {
            if overLimit {
                core.isPaywallPresented = true
                return
            }
            // „Startstand oben wird übernommen“: mit bekanntem Tachostand startet die Fahrt sofort.
            if let odo = store.suggestedOdoStart(vehicleID: store.activeVehicleID) {
                store.startRecording(odoStart: odo)
                Haptics.success()
                tab = "inbox"
                return
            }
        }
        sheet = next
    }

    private func prepare() {
        let defaults = UserDefaults.standard
        if let start = defaults.string(forKey: "startTab") { tab = start }
        guard defaults.bool(forKey: "seedDemo"), !Self.didSeed else { return }
        Self.didSeed = true
        DemoData.seed(into: store)
    }
}

/// Eigene Menüleiste (Design A1 Buchfalz): hell, oben eine feine Linie; aktiver Reiter mit Symbol und Wort in Kobalt
/// und einem Doppelfalz als Unterstrich, inaktive Reiter grau; „Neu“ nur getönt (Kobalt auf hellblauem Kreis, 44 pt).
/// Zähler offener Fahrten als kleine gelbe Marke mit Zahl am Eingang.
struct WegDock: View {
    @Binding var selection: String
    let openCount: Int
    let onNew: () -> Void
    @Environment(\.dynamicTypeSize) private var typeSize

    var body: some View {
        VStack(spacing: 0) {
            WegRule(color: W.line)
            HStack(alignment: .center, spacing: 0) {
                item("inbox", T("tab.inbox"), .inbox, badge: openCount)
                item("trips", T("tab.trips"), .trips)
                item("report", T("tab.report"), .report)
                item("more", T("tab.more"), .more)
                newButton
            }
            .padding(.horizontal, 8)
            .padding(.top, 4)
            .padding(.bottom, 2)
        }
        .background(W.card.ignoresSafeArea(edges: .bottom))
    }

    private var showsLabels: Bool { !typeSize.isAccessibilitySize }

    private func item(_ id: String, _ title: String, _ glyph: WegGlyphKind, badge: Int = 0) -> some View {
        let active = selection == id
        return Button {
            if selection != id { Haptics.tick() }
            selection = id
        } label: {
            VStack(spacing: 4) {
                WegIcon(kind: glyph, size: 22)
                    .overlay(alignment: .topTrailing) {
                        if badge > 0 {
                            Text(verbatim: badge > 99 ? "99+" : String(badge))
                                .weg(.noteStrong)
                                .monospacedDigit()
                                .padding(.horizontal, 5)
                                .foregroundStyle(W.onAc2)
                                .background(W.ac2, in: Capsule(style: .continuous))
                                .fixedSize()
                                .offset(x: 10, y: -6)
                        }
                    }
                    .padding(.top, 4)
                if showsLabels {
                    Text(title)
                        .weg(.tab)
                        .fontWeight(active ? .semibold : .regular)
                        .lineLimit(2)
                        .minimumScaleFactor(0.8)
                        .multilineTextAlignment(.center)
                }
                DoubleFold(axis: .horizontal)
                    .fill(active ? W.ac : Color.clear)
                    .frame(width: 30, height: 4)
                    .accessibilityHidden(true)
            }
            .foregroundStyle(active ? W.ac : W.mute)
            .frame(maxWidth: .infinity, minHeight: 50, alignment: .top)
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .accessibilityLabel(badge > 0 ? T("tab.inbox.count", badge) : title)
        .accessibilityAddTraits(active ? [.isSelected] : [])
    }

    /// „Neu“: nur getönt – Kobalt-Plus auf hellblauem Kreis (44 pt), kein gefüllter schwerer Knopf.
    private var newButton: some View {
        Button(action: {
            Haptics.tap()
            onNew()
        }) {
            WegIcon(kind: .plus, size: 20)
                .foregroundStyle(W.ac)
                .frame(width: 44, height: 44)
                .background(W.acTint, in: Circle())
                .contentShape(Circle())
        }
        .buttonStyle(.plain)
        .frame(minWidth: 56)
        .accessibilityLabel(T("plus.title"))
    }
}

/// Plus-Menü als eigener Bildschirm (Design A1 Buchfalz, `entwuerfe/v2/astra/a1-3-plus`): großer Titel, Fahrzeug,
/// Tacho laut Buch als Kilometer-Komponente in der Randspalte, eine weiße Karte „Fahrt starten“ mit schwarzem
/// Hauptknopf, darunter zwei schlichte Zeilen mit feinen Symbolen in der Randspalte (Fahrt von Hand, Kilometerstand).
struct PlusView: View {
    @Environment(LogbookStore.self) private var store
    @Environment(\.dismiss) private var dismiss
    @Environment(\.dynamicTypeSize) private var typeSize
    let choose: (Sheet) -> Void

    var body: some View {
        let vehicle = store.activeVehicle
        let odo = store.suggestedOdoStart(vehicleID: store.activeVehicleID)
        ScrollView {
            VStack(alignment: .leading, spacing: 0) {
                WegHeader(title: T("plus.title")) {
                    Button { dismiss() } label: {
                        Image(systemName: "xmark")
                            .font(.system(size: 20, weight: .light))
                            .foregroundStyle(W.fg)
                    }
                    .buttonStyle(.plain)
                    .frame(minWidth: 44, minHeight: 44)
                    .accessibilityLabel(T("common.close"))
                }
                Text(vehicleLine(vehicle)).weg(.body).foregroundStyle(W.mute)
                    .padding(.top, 28)
                MarginRow(bottom: 0) {
                    Text(T("plus.odoByBook")).weg(.note).foregroundStyle(W.mute)
                } content: {
                    KmField(value: odo, fold: false)
                }
                .padding(.top, 12)
                startCard
                    .padding(.top, 32)
                VStack(alignment: .leading, spacing: 0) {
                    manualRow
                    odometerRow
                }
                .padding(.top, 32)
            }
            .wegMargin()
            .padding(.top, 16)
            .padding(.bottom, 24)
        }
        .wegScreen()
    }

    private var showsSubtitles: Bool { typeSize < .xxLarge }

    private func vehicleLine(_ vehicle: Vehicle?) -> String {
        guard let vehicle else { return T("vehicle.default") }
        return [vehicle.name, vehicle.plate].filter { !$0.trimmed.isEmpty }.joined(separator: " · ")
    }

    /// Karte „Fahrt starten“ bzw. „Fahrt beenden“: weiß mit feiner Linie, schwarzer Hauptknopf (der einzige der Seite).
    private var startCard: some View {
        let running = store.running != nil
        let title: String = running
            ? T("plus.card.running", store.running?.start.timeShort ?? "")
            : T("plus.card.start")
        return VStack(alignment: .leading, spacing: 8) {
            Text(title).font(.system(.title3, design: .default, weight: .semibold)).foregroundStyle(W.fg)
                .fixedSize(horizontal: false, vertical: true)
            Text(running ? T("plus.record.footStop") : T("plus.record.sub")).weg(.body).foregroundStyle(W.mute)
                .fixedSize(horizontal: false, vertical: true)
            if showsSubtitles && !running {
                Text(T("plus.record.foot")).weg(.note).foregroundStyle(W.mute)
                    .fixedSize(horizontal: false, vertical: true)
            }
            Button { choose(.record) } label: {
                Text(running ? T("plus.record.stop") : T("plus.record"))
                    .weg(.button)
                    .multilineTextAlignment(.center)
            }
            .buttonStyle(WegButtonStyle(kind: .block))
            .padding(.top, 12)
        }
        .padding(20)
        .frame(maxWidth: .infinity, alignment: .leading)
        .wegFrame()
    }

    /// Zeile „Fahrt von Hand“ mit den letzten Zielen (Tippen auf ein Ziel legt die Fahrt dorthin an).
    private var manualRow: some View {
        let recent = recentDestinations
        return MarginRow(capStart: true, bottom: 28) {
            rowSymbol("square.and.pencil")
        } content: {
            VStack(alignment: .leading, spacing: 6) {
                Button { choose(.newTrip) } label: {
                    rowHead(T("plus.manual"), sub: T("plus.manual.sub"))
                }
                .buttonStyle(.plain)
                if !recent.isEmpty {
                    FlowLayout(spacing: 6) {
                        Text(T("plus.recent")).weg(.note).foregroundStyle(W.mute)
                        ForEach(recent, id: \.self) { place in
                            Button { choose(.newTripTo(place)) } label: {
                                Text(place)
                                    .weg(.noteStrong)
                                    .lineLimit(1)
                                    .foregroundStyle(W.ac)
                                    .frame(minHeight: 32)
                                    .contentShape(Rectangle())
                            }
                            .buttonStyle(.plain)
                            .accessibilityLabel(T("plus.recent.a11y", place))
                        }
                    }
                }
            }
        }
    }

    /// Zeile „Kilometerstand“ mit dem letzten Ablesen.
    private var odometerRow: some View {
        MarginRow(capEnd: true, bottom: 4) {
            rowSymbol("gauge.with.dots.needle.33percent")
        } content: {
            VStack(alignment: .leading, spacing: 6) {
                Button { choose(.odometer) } label: {
                    rowHead(T("plus.odometer"), sub: T("plus.odometer.sub"))
                }
                .buttonStyle(.plain)
                Text(lastReadingText).weg(.note).foregroundStyle(W.mute)
                    .fixedSize(horizontal: false, vertical: true)
            }
        }
    }

    private func rowSymbol(_ name: String) -> some View {
        Image(systemName: name)
            .font(.system(size: 22, weight: .light))
            .foregroundStyle(W.ac)
            .accessibilityHidden(true)
    }

    private func rowHead(_ title: String, sub: String) -> some View {
        HStack(alignment: .firstTextBaseline, spacing: 8) {
            VStack(alignment: .leading, spacing: 2) {
                Text(title).weg(.bodyStrong).foregroundStyle(W.fg)
                if showsSubtitles {
                    Text(sub).weg(.note).foregroundStyle(W.mute)
                        .fixedSize(horizontal: false, vertical: true)
                }
            }
            Spacer(minLength: 8)
            Image(systemName: "chevron.right")
                .font(.system(size: 15, weight: .light))
                .foregroundStyle(W.mute)
        }
        .frame(minHeight: 44)
        .contentShape(Rectangle())
    }

    /// Letzte drei verschiedene Ziele des aktiven Fahrzeugs.
    private var recentDestinations: [String] {
        var seen = Set<String>()
        var result: [String] = []
        for trip in store.trips where !trip.deleted && trip.vehicleID == store.activeVehicleID {
            let to = trip.to.trimmed
            guard !to.isEmpty, !seen.contains(to.lowercased()) else { continue }
            seen.insert(to.lowercased())
            result.append(to)
            if result.count == 3 { break }
        }
        return result
    }

    private var lastReadingText: String {
        let end = Calendar.current.dateInterval(of: .month, for: .now).map { $0.end.addingTimeInterval(-1) } ?? .now
        guard let last = store.readings.first(where: { $0.vehicleID == store.activeVehicleID }) else {
            return T("plus.odometer.none", end.dayMonth)
        }
        return T("plus.odometer.last", Date(timeIntervalSince1970: last.time).dayMonth, end.dayMonth)
    }
}

/// Beispieldaten nur für Bildschirmfotos (`-seedDemo YES`).
enum DemoData {
    @MainActor
    static func seed(into store: LogbookStore) {
        guard store.trips.isEmpty else { return }
        let cal = Calendar.current
        let today = cal.startOfDay(for: .now)
        func at(_ daysAgo: Int, _ hour: Int, _ minute: Int) -> Double {
            let day = cal.date(byAdding: .day, value: -daysAgo, to: today) ?? today
            return (cal.date(bySettingHour: hour, minute: minute, second: 0, of: day) ?? day).timeIntervalSince1970
        }
        var vehicle = store.activeVehicle ?? Vehicle(name: T("vehicle.default"), plate: "")
        vehicle.name = T("demo.vehicle")
        vehicle.plate = "BI-WB 214"
        vehicle.odoYearStart = 61_020
        store.saveVehicle(vehicle)
        store.selectVehicle(vehicle.id)
        store.savePlace(Place(name: T("demo.office"), address: "Herforder Str. 3, Bielefeld", purpose: nil))
        store.savePlace(Place(name: "Meier GmbH", address: "Bielefeld", purpose: .business, partner: "Meier GmbH"))
        let v = vehicle.id
        let done: [Trip] = [
            Trip(vehicleID: v, startTime: at(9, 7, 51), endTime: at(9, 8, 10), from: T("demo.home"), to: T("demo.office"),
                 odoStart: 84_467, odoEnd: 84_480, purpose: .commute),
            Trip(vehicleID: v, startTime: at(9, 17, 2), endTime: at(9, 17, 21), from: T("demo.office"), to: T("demo.home"),
                 odoStart: 84_480, odoEnd: 84_493, purpose: .commute),
            Trip(vehicleID: v, startTime: at(8, 9, 0), endTime: at(8, 9, 40), from: T("demo.office"), to: "Steuerbüro Lenz, Herford",
                 odoStart: 84_512, odoEnd: 84_530, purpose: .business, reason: T("demo.reason2"), partner: "Steuerbüro Lenz")
        ]
        for trip in done { store.add(trip, now: trip.end) }
        let open: [Trip] = [
            Trip(vehicleID: v, startTime: at(5, 8, 12), endTime: at(5, 8, 41), from: T("demo.office"), to: "Meier GmbH",
                 odoStart: 84_530, odoEnd: 84_553, origin: .recorded),
            Trip(vehicleID: v, startTime: at(5, 16, 5), endTime: at(5, 16, 38), from: "Meier GmbH", to: T("demo.office"),
                 odoStart: 84_553, odoEnd: 84_577, origin: .recorded),
            Trip(vehicleID: v, startTime: at(2, 18, 20), endTime: at(2, 18, 31), from: T("demo.home"), to: T("demo.shop"),
                 odoStart: 84_590, odoEnd: 84_594, origin: .recorded)
        ]
        for trip in open { store.add(trip, now: trip.end) }
    }
}
