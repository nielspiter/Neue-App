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
    /// Offene Fahrt, deren Zweck auf der Startseite schon gewählt ist; es fehlen noch Angaben.
    case classify(Trip, Purpose)
    /// Eingeordnete Fahrt, der noch Pflichtangaben fehlen.
    case complete(Trip)
    case odometer
    case record

    var id: String {
        switch self {
        case .plus: return "plus"
        case .newTrip: return "new"
        case .newTripTo(let to): return "new-\(to)"
        case .fillGap(let a, let b): return "gap-\(a)-\(b)"
        case .edit(let trip): return "edit-\(trip.id)"
        case .classify(let trip, let purpose): return "classify-\(trip.id)-\(purpose.rawValue)"
        case .complete(let trip): return "complete-\(trip.id)"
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

/// Hauptbereich: Eingang · Fahrten · Neu · Bericht · Mehr, mit eigener Menüleiste.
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
                InboxView(sheet: gated, openMore: { tab = "more" }, openTrips: { tab = "trips" })
                    .tag("inbox")
                    .toolbar(.hidden, for: .tabBar)
                TripsView(sheet: gated)
                    .tag("trips")
                    .toolbar(.hidden, for: .tabBar)
                ReportView(choice: $reportChoice, sheet: gated, openTab: { tab = $0 })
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
        // Um Mitternacht und bei neuer Zeitzone rechnen Fristen, Datum und Erinnerungen neu.
        .onReceive(NotificationCenter.default.publisher(for: .NSCalendarDayChanged).receive(on: DispatchQueue.main)) { _ in
            store.refresh()
        }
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
            case .classify(let trip, let purpose):
                ClassifyView(first: trip, chosen: purpose)
            case .complete(let trip):
                TripEditorView(mode: .complete(trip))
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
            if phase == .active {
                store.refresh()
                tracker.saveWaiting()
            } else {
                store.commitPending()
            }
        }
    }

    /// Alle Seiten öffnen Blätter über diese Bindung: Neue Fahrten gehen dadurch immer durch die Gratis-Grenze in `open`.
    private var gated: Binding<Sheet?> {
        Binding(get: { sheet }, set: { next in
            if let next { open(next) } else { sheet = nil }
        })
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
        // Laufende Fahrt aus dem Eingang beenden: kein Start, sondern das Blatt.
        if case .record = next, store.running == nil {
            if overLimit {
                core.isPaywallPresented = true
                return
            }
            // „Startstand oben wird übernommen“: mit bekanntem Tachostand startet die Fahrt sofort.
            if let odo = store.suggestedOdoStart(vehicleID: store.drivingVehicleID) {
                store.startRecording(odoStart: odo)
                Haptics.success()
                tab = "inbox"
                return
            }
        }
        sheet = next
    }

    /// Nur für Bildschirmfotos (`-shotOpen …`, zusammen mit `-seedDemo YES`).
    private func openForShot(_ name: String) {
        switch name {
        case "plus": sheet = .plus
        case "classify": sheet = store.openTrips.first.map { .edit($0) }
        case "new": sheet = .newTrip
        case "edit": sheet = store.trips.first { $0.purpose == .business }.map { .edit($0) }
        case "odometer": sheet = .odometer
        case "complete":
            if store.incompleteTrips.isEmpty, let model = store.trips.first(where: { $0.purpose == .business }) {
                // Beispiel einer geschäftlichen Fahrt, bei der Anlass und Partner noch fehlen.
                let begin = model.endTime + 3_600
                store.add(Trip(vehicleID: model.vehicleID, startTime: begin, endTime: begin + 1_500, from: model.to, to: "Meier GmbH",
                               odoStart: model.odoEnd, odoEnd: model.odoEnd.map { $0 + 12 }, purpose: .business),
                          now: Date(timeIntervalSince1970: begin + 1_500))
            }
            sheet = store.incompleteTrips.first.map { .complete($0) }
        default: break
        }
    }

    private func prepare() {
        let defaults = UserDefaults.standard
        if let start = defaults.string(forKey: "startTab") { tab = start }
        guard defaults.bool(forKey: "seedDemo"), !Self.didSeed else { return }
        Self.didSeed = true
        DemoData.seed(into: store, complete: defaults.bool(forKey: "shotAllDone"))
        openForShot(defaults.string(forKey: "shotOpen") ?? "")
    }
}

/// Eigene Menüleiste: fünf gleiche Plätze mit Zeichen und Wort, der aktive in Tinte und kräftiger. Die Zahl offener Fahrten
/// steht gelb am Eingang, wie überall, wo noch etwas fehlt.
struct WegDock: View {
    @Binding var selection: String
    let openCount: Int
    let onNew: () -> Void

    var body: some View {
        VStack(spacing: 0) {
            WegRule()
            HStack(alignment: .top, spacing: 0) {
                item("inbox", T("tab.inbox"), .inbox, badge: openCount)
                item("trips", T("tab.trips"), .trips)
                newButton
                item("report", T("tab.report"), .report)
                item("more", T("tab.more"), .more)
            }
            .padding(.horizontal, 6)
            .padding(.top, 7)
            .padding(.bottom, 2)
        }
        // Die Leiste wächst nur wenig mit; bei großer Schrift zeigt langes Drücken das Wort groß.
        .dynamicTypeSize(...DynamicTypeSize.xxLarge)
        .background(W.bg.ignoresSafeArea(edges: .bottom))
    }

    private func item(_ id: String, _ title: String, _ glyph: WegGlyphKind, badge: Int = 0) -> some View {
        let active = selection == id
        return Button {
            if selection != id { Haptics.tick() }
            selection = id
        } label: {
            face(title, glyph, strong: active)
                .overlay(alignment: .top) {
                    if badge > 0 {
                        Text(verbatim: badge > 99 ? "99+" : String(badge))
                            .font(.custom("SofiaSans-Bold", fixedSize: 13))
                            .monospacedDigit()
                            .foregroundStyle(W.onAc2)
                            .padding(.horizontal, 5)
                            .frame(minWidth: 19, minHeight: 19)
                            .background(W.ac2, in: Capsule(style: .continuous))
                            .overlay(Capsule(style: .continuous).stroke(W.bg, lineWidth: 2))
                            .fixedSize()
                            .offset(x: 15, y: -5)
                    }
                }
                .foregroundStyle(active ? W.fg : W.mute)
        }
        .buttonStyle(.plain)
        .accessibilityLabel(badge > 0 ? T("tab.inbox.count", badge) : title)
        .accessibilityAddTraits(active ? [.isSelected] : [])
        .accessibilityShowsLargeContentViewer { Text(title) }
    }

    private var newButton: some View {
        Button {
            Haptics.tap()
            onNew()
        } label: {
            face(T("plus.title"), .plus, strong: true).foregroundStyle(W.fg)
        }
        .buttonStyle(.plain)
        .accessibilityLabel(T("plus.title"))
        .accessibilityShowsLargeContentViewer { Text(T("plus.title")) }
    }

    private func face(_ title: String, _ glyph: WegGlyphKind, strong: Bool) -> some View {
        VStack(spacing: 4) {
            WegIcon(kind: glyph, size: 24, strong: strong)
            Text(title)
                .font(.custom(strong ? "SofiaSans-Bold" : "SofiaSans-SemiBold", size: 12, relativeTo: .caption))
                .lineLimit(1)
                .minimumScaleFactor(0.7)
        }
        .frame(maxWidth: .infinity, minHeight: 48, alignment: .top)
        .contentShape(Rectangle())
    }
}

/// „Neu“: das Zählwerk mit dem Stand, mit dem die nächste Fahrt beginnt, der Hauptknopf „Fahrt starten“, darunter die Fahrt
/// von Hand mit den letzten Zielen und der Kilometerstand.
struct PlusView: View {
    @Environment(LogbookStore.self) private var store
    @Environment(\.dismiss) private var dismiss
    let choose: (Sheet) -> Void

    var body: some View {
        let odo = store.suggestedOdoStart(vehicleID: store.drivingVehicleID)
        let running = store.running
        ScrollView {
            VStack(alignment: .leading, spacing: 0) {
                WegCloseButton { dismiss() }
                Text(running.map { T("plus.card.running", $0.start.timeShort) } ?? T("plus.head")).weg(.screenTitle)
                    .foregroundStyle(W.fg)
                    .dynamicTypeSize(...DynamicTypeSize.accessibility3)
                    .fixedSize(horizontal: false, vertical: true)
                    .accessibilityAddTraits(.isHeader)
                    .padding(.top, 4)
                VStack(spacing: 8) {
                    OdoCounter(value: odo)
                    Text(vehicleLine(store.drivingVehicle)).weg(.note).foregroundStyle(W.mute)
                        .multilineTextAlignment(.center)
                }
                .frame(maxWidth: .infinity)
                .padding(.top, 20)
                Button { choose(.record) } label: {
                    Text(running != nil ? T("plus.record.stop") : T("plus.record"))
                }
                .buttonStyle(WegButtonStyle())
                .padding(.top, 20)
                Text(running != nil ? T("plus.record.footStop") : T("plus.record.foot")).weg(.note).foregroundStyle(W.mute)
                    .fixedSize(horizontal: false, vertical: true)
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .padding(.top, 8)
                    .padding(.bottom, 20)
                WegRule()
                row(T("plus.manual"), sub: T("plus.manual.sub")) { choose(.newTrip) }
                recentPlaces
                WegRule()
                row(T("plus.odometer"), sub: lastReadingText) { choose(.odometer) }
                WegRule()
            }
            .wegMargin()
            .padding(.top, 8)
            .padding(.bottom, 24)
        }
        .wegScreen()
    }

    private func vehicleLine(_ vehicle: Vehicle?) -> String {
        guard let vehicle else { return T("vehicle.default") }
        return [vehicle.name, vehicle.plate].filter { !$0.trimmed.isEmpty }.joined(separator: " · ")
    }

    private func row(_ title: String, sub: String, action: @escaping () -> Void) -> some View {
        Button(action: action) {
            HStack(spacing: 10) {
                VStack(alignment: .leading, spacing: 2) {
                    Text(title).weg(.rowTitle).foregroundStyle(W.fg)
                    Text(sub).weg(.note).foregroundStyle(W.mute)
                }
                .multilineTextAlignment(.leading)
                .fixedSize(horizontal: false, vertical: true)
                .frame(maxWidth: .infinity, alignment: .leading)
                WegChevron()
            }
            .padding(.vertical, 14)
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .accessibilityElement(children: .combine)
    }

    /// Letzte Ziele: Antippen legt die Fahrt dorthin an.
    @ViewBuilder
    private var recentPlaces: some View {
        let recent = recentDestinations
        if !recent.isEmpty {
            FlowLayout(spacing: 8) {
                ForEach(recent, id: \.self) { place in
                    Button { choose(.newTripTo(place)) } label: {
                        Text(verbatim: "→\u{00A0}" + place).weg(.noteStrong)
                            .multilineTextAlignment(.leading)
                            .foregroundStyle(W.fg)
                            .padding(.horizontal, 12)
                            .padding(.vertical, 8)
                            .background(W.soft, in: RoundedRectangle(cornerRadius: 8, style: .continuous))
                            .frame(minHeight: 44)
                            .contentShape(Rectangle())
                    }
                    .buttonStyle(.plain)
                    .accessibilityLabel(T("plus.recent.a11y", place))
                }
            }
            .padding(.bottom, 14)
        }
    }

    /// Letzte drei verschiedene Ziele des aktiven Fahrzeugs.
    private var recentDestinations: [String] {
        var seen = Set<String>()
        var result: [String] = []
        for trip in store.trips where !trip.deleted && trip.vehicleID == store.drivingVehicleID {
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
        guard let last = store.readings.first(where: { $0.vehicleID == store.drivingVehicleID }) else {
            return T("plus.odometer.none", end.dayMonth)
        }
        return T("plus.odometer.last", Date(timeIntervalSince1970: last.time).dayMonth, end.dayMonth)
    }
}

/// Beispieldaten nur für Bildschirmfotos (`-seedDemo YES`). Mit `complete` (`-shotAllDone YES`) steht alles im Buch.
enum DemoData {
    @MainActor
    static func seed(into store: LogbookStore, complete: Bool = false) {
        // Immer frisch: Sonst blieben Orte und Daten eines früheren Laufs in anderer Sprache stehen.
        let keep = WegLanguage.stored
        store.deleteAll()
        WegLanguage.restore(keep)
        let cal = Calendar.current
        let today = cal.startOfDay(for: .now)
        // Nur Werktage: Ein Weg zur Arbeit am Sonntag wäre kein glaubhaftes Beispiel.
        var workdays: [Date] = []
        for back in 1...16 {
            guard let day = cal.date(byAdding: .day, value: -back, to: today), !cal.isDateInWeekend(day) else { continue }
            workdays.append(day)
        }
        func at(_ workdaysAgo: Int, _ hour: Int, _ minute: Int) -> Double {
            let day = workdays[min(max(workdaysAgo, 1), workdays.count) - 1]
            return (cal.date(bySettingHour: hour, minute: minute, second: 0, of: day) ?? day).timeIntervalSince1970
        }
        var vehicle = store.activeVehicle ?? Vehicle(name: T("vehicle.default"), plate: "")
        vehicle.name = T("demo.vehicle")
        vehicle.plate = "BI-WB 214"
        store.saveVehicle(vehicle)
        store.selectVehicle(vehicle.id)
        store.addReading(OdometerReading(vehicleID: vehicle.id, time: at(6, 7, 0), value: 84_467),
                         now: Date(timeIntervalSince1970: at(6, 7, 0)))
        store.savePlace(Place(name: T("demo.office"), address: "Herforder Str. 3, Bielefeld", purpose: nil))
        store.savePlace(Place(name: "Meier GmbH", address: "Bielefeld", purpose: .business, partner: "Meier GmbH"))
        let v = vehicle.id
        let done: [Trip] = [
            Trip(vehicleID: v, startTime: at(6, 7, 51), endTime: at(6, 8, 10), from: T("demo.home"), to: T("demo.office"),
                 odoStart: 84_467, odoEnd: 84_480, purpose: .commute),
            Trip(vehicleID: v, startTime: at(6, 17, 2), endTime: at(6, 17, 21), from: T("demo.office"), to: T("demo.home"),
                 odoStart: 84_480, odoEnd: 84_493, purpose: .commute),
            Trip(vehicleID: v, startTime: at(5, 9, 0), endTime: at(5, 9, 40), from: T("demo.office"), to: T("demo.adviser") + ", Herford",
                 odoStart: 84_512, odoEnd: 84_530, purpose: .business, reason: T("demo.reason2"), partner: T("demo.adviser"))
        ]
        for trip in done { store.add(trip, now: trip.end) }
        // Eine Korrektur mit altem und neuem Wert.
        var corrected = done[2]
        corrected.odoEnd = 84_529
        store.update(corrected, reason: T("demo.correction"), now: corrected.end.addingTimeInterval(86_400))
        var latest: [Trip] = [
            Trip(vehicleID: v, startTime: at(3, 8, 12), endTime: at(3, 8, 41), from: T("demo.office"), to: "Meier GmbH",
                 odoStart: 84_529, odoEnd: 84_553, origin: .recorded),
            Trip(vehicleID: v, startTime: at(3, 16, 5), endTime: at(3, 16, 38), from: "Meier GmbH", to: T("demo.office"),
                 odoStart: 84_553, odoEnd: 84_577, origin: .recorded),
            Trip(vehicleID: v, startTime: at(1, 18, 20), endTime: at(1, 18, 31), from: T("demo.home"), to: T("demo.shop"),
                 odoStart: 84_590, odoEnd: 84_594, origin: .recorded)
        ]
        if complete {
            for index in latest.indices {
                latest[index].purpose = index == 2 ? .privat : .business
                latest[index].classifiedTime = latest[index].endTime
                if index < 2 {
                    latest[index].reason = T("reason.preset.customer")
                    latest[index].partner = "Meier GmbH"
                }
            }
            latest.append(Trip(vehicleID: v, startTime: at(5, 7, 50), endTime: at(5, 8, 20), from: T("demo.home"), to: T("demo.office"),
                             odoStart: 84_493, odoEnd: 84_512, purpose: .commute))
            latest.append(Trip(vehicleID: v, startTime: at(3, 17, 2), endTime: at(3, 17, 21), from: T("demo.office"), to: T("demo.home"),
                             odoStart: 84_577, odoEnd: 84_590, purpose: .commute))
        }
        for trip in latest { store.add(trip, now: trip.end) }
    }
}
