import SwiftUI
import PhotoCore

/// Was über dem Hauptbereich geöffnet ist.
enum Sheet: Identifiable {
    case plus
    case newTrip
    case edit(Trip)
    case odometer
    case record

    var id: String {
        switch self {
        case .plus: return "plus"
        case .newTrip: return "new"
        case .edit(let trip): return "edit-\(trip.id)"
        case .odometer: return "odo"
        case .record: return "record"
        }
    }
}

/// Hauptbereich wie beim Leitbild: Eingang · Fahrten · ＋ · Bericht · Mehr.
struct RootView: View {
    @Environment(CoreServices.self) private var core
    @Environment(LogbookStore.self) private var store
    @State private var tab = "inbox"
    @State private var sheet: Sheet?
    @MainActor private static var didSeed = false

    var body: some View {
        TabShell(
            tabs: [
                ShellTab(id: "inbox", title: inboxTitle, systemImage: "tray") { InboxView(sheet: $sheet) },
                ShellTab(id: "trips", title: T("tab.trips"), systemImage: "list.bullet.rectangle") { TripsView(sheet: $sheet) },
                ShellTab(id: "report", title: T("tab.report"), systemImage: "doc.text") { ReportView() },
                ShellTab(id: "more", title: T("tab.more"), systemImage: "ellipsis.circle") { MoreView() }
            ],
            selection: $tab,
            scanLabel: T("plus.title"),
            labelsAllTabs: true,
            onScan: { sheet = .plus }
        )
        .sheet(item: $sheet) { item in
            switch item {
            case .plus:
                PlusSheet { next in
                    sheet = nil
                    DispatchQueue.main.asyncAfter(deadline: .now() + 0.35) { open(next) }
                }
                .presentationDetents([.medium])
            case .newTrip:
                TripEditorView(mode: .new)
            case .edit(let trip):
                TripEditorView(mode: trip.isOpen ? .classify(trip) : .edit(trip))
            case .odometer:
                OdometerSheet()
                    .presentationDetents([.medium])
            case .record:
                RecordSheet()
                    .presentationDetents([.medium, .large])
            }
        }
        .reviewPrompt(core: core, isBusy: sheet != nil)
        .onAppear(perform: prepare)
    }

    /// „Eingang 3“: Zahl der offenen Fahrten am Reiter (Wunsch W5 an den Kern: echtes Kennzeichen).
    private var inboxTitle: String {
        let count = store.openTrips.count
        return count == 0 ? T("tab.inbox") : T("tab.inbox.count", count)
    }

    /// Neue Fahrt nur innerhalb der Gratis-Grenze oder mit Abo; sonst ehrlich die Bezahlseite.
    private func open(_ next: Sheet) {
        if case .newTrip = next, !core.purchases.hasAccess, store.tripsThisMonth() >= Rules.freeTripsPerMonth {
            core.isPaywallPresented = true
            return
        }
        if case .record = next, store.running == nil, !core.purchases.hasAccess, store.tripsThisMonth() >= Rules.freeTripsPerMonth {
            core.isPaywallPresented = true
            return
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

/// Mittelknopf: drei Wege wie beim Leitbild (von Hand, Kilometerstand, Fahrt starten).
struct PlusSheet: View {
    @Environment(LogbookStore.self) private var store
    let choose: (Sheet) -> Void

    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            Text(T("plus.title")).textRole(.title).padding(.horizontal, 20).padding(.top, 20).padding(.bottom, 8)
            row(T("plus.manual"), T("plus.manual.sub"), "square.and.pencil") { choose(.newTrip) }
            Divider().padding(.leading, 60)
            row(T("plus.odometer"), T("plus.odometer.sub"), "gauge.with.dots.needle.33percent") { choose(.odometer) }
            Divider().padding(.leading, 60)
            row(store.running == nil ? T("plus.record") : T("plus.record.stop"), T("plus.record.sub"),
                store.running == nil ? "play.circle" : "stop.circle") { choose(.record) }
            Spacer()
        }
    }

    private func row(_ title: String, _ subtitle: String, _ symbol: String, action: @escaping () -> Void) -> some View {
        Button(action: action) {
            HStack(spacing: 14) {
                Image(systemName: symbol).font(.title2).frame(width: 32).foregroundStyle(Palette.accent)
                VStack(alignment: .leading, spacing: 2) {
                    Text(title).textRole(.bodyStrong)
                    Text(subtitle).textRole(.note).foregroundStyle(Palette.muted)
                }
                Spacer()
                Image(systemName: "chevron.right").foregroundStyle(Palette.muted)
            }
            .padding(.horizontal, 20)
            .padding(.vertical, 14)
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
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
