import SwiftUI
import PhotoCore

/// Was über dem Hauptbereich geöffnet ist.
enum Sheet: Identifiable {
    case plus
    case newTrip
    /// Fahrt von Hand mit vorgewähltem Ziel (Etikett „Zuletzt:“ im Plus-Menü).
    case newTripTo(String)
    /// Vorbereiteter Entwurf (nur für Bildschirmfotos).
    case draft(Trip)
    /// Lücke nachtragen: Tacho von–bis.
    case fillGap(Double, Double)
    case edit(Trip)
    /// Offene Fahrt, deren Zweck auf der Startseite schon gewählt ist; es fehlen noch Angaben.
    case classify(Trip, Purpose)
    /// Eingeordnete Fahrt, der noch Pflichtangaben fehlen.
    case complete(Trip)
    case odometer
    case record
    /// Unterschiede zum Tacho in einem Zeitraum (nil = ganzes Buch), dessen Name und das Fahrzeug.
    case differences(DateInterval?, String, vehicleID: String)
    /// Fahrten, deren Tacho von der Messung abweicht, sonst wie `differences`.
    case deviations(DateInterval?, String, vehicleID: String)

    /// Weg, eine Lücke zu schließen: Stehen dazwischen Fahrten ohne Tachostand, deren Stände der Reihe nach ergänzen, sonst würden
    /// dieselben Kilometer ein zweites Mal eingetragen.
    /// Kann es auch ein Messfehler sein, führt der Weg zur Seite mit allen Möglichkeiten: Sonst trüge jemand eine Fahrt ein, die es nie gab.
    static func closing(_ gap: OdometerGap, trips: [Trip], vehicleID: String) -> Sheet {
        if gap.mayBeMeasuring { return .differences(nil, T("inbox.differences.all"), vehicleID: vehicleID) }
        guard let trip = Rules.nextToComplete(gap, trips: trips) else { return .fillGap(gap.fromKm, gap.toKm) }
        return trip.isOpen ? .edit(trip) : .complete(trip)
    }

    /// Beschriftung dazu.
    static func closingTitle(_ gap: OdometerGap) -> String {
        gap.mayBeMeasuring ? T("gap.maybe.action") : gap.tripIDs.isEmpty ? T("gap.fill") : T("gap.stands")
    }

    var id: String {
        switch self {
        case .plus: return "plus"
        case .newTrip: return "new"
        case .newTripTo(let to): return "new-\(to)"
        case .draft(let trip): return "draft-\(trip.id)"
        case .fillGap(let a, let b): return "gap-\(a)-\(b)"
        case .edit(let trip): return "edit-\(trip.id)"
        case .classify(let trip, let purpose): return "classify-\(trip.id)-\(purpose.rawValue)"
        case .complete(let trip): return "complete-\(trip.id)"
        case .odometer: return "odo"
        case .record: return "record"
        case .differences: return "differences"
        case .deviations: return "deviations"
        }
    }

    /// Legt eine neue Fahrt an (zählt für die Gratis-Grenze).
    var addsTrip: Bool {
        switch self {
        case .newTrip, .newTripTo, .draft, .fillGap: return true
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
    @State private var reportChoice: ReportChoice?
    @MainActor private static var didSeed = false

    var body: some View {
        VStack(spacing: 0) {
            TabView(selection: $tab) {
                InboxView(sheet: gated, openMore: { tab = "more" }, openReport: { openReport(back: $0) })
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
            case .newTrip:
                TripEditorView(mode: .new)
            case .newTripTo(let to):
                TripEditorView(mode: .new, presetTo: to)
            case .fillGap(let a, let b):
                TripEditorView(mode: .gap(a, b))
            case .draft(let trip):
                TripEditorView(mode: .new, presetTrip: trip)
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
                OdometerSheet { known, value in
                    // Der Stand ist gesichert; gleich danach die fehlenden Kilometer einer Fahrt zuordnen.
                    DispatchQueue.main.asyncAfter(deadline: .now() + 0.6) { open(.fillGap(known, value)) }
                }
            case .record:
                RecordSheet()
            case .differences(let interval, let period, let vehicleID):
                DifferencesPage(interval: interval, period: period, vehicleID: vehicleID) { next in
                    sheet = nil
                    DispatchQueue.main.asyncAfter(deadline: .now() + 0.35) { open(next) }
                }
            case .deviations(let interval, let period, let vehicleID):
                DeviationsPage(interval: interval, period: period, vehicleID: vehicleID) { next in
                    sheet = nil
                    DispatchQueue.main.asyncAfter(deadline: .now() + 0.35) { open(next) }
                }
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
            reportChoice = .month(1)
            tab = "report"
        }
        // Kurzbefehl (Siri, Kurzbefehle-App): „Fahrt starten / beenden“, „Offene Fahrten zeigen“.
        .onChange(of: ShortcutRouter.shared.pending, initial: true) { _, _ in openFromShortcut() }
        // Eingang verlassen: „Rückgängig“ ist nicht mehr zu sehen, und Fahrten und Bericht zeigen, was wirklich im Buch steht.
        .onChange(of: tab) { _, now in
            if now != "inbox" { store.commitPending() }
        }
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

    /// Vom Monatsbild im Eingang zum Bericht dieses Monats und dieses Fahrzeugs.
    private func openReport(back: Int) {
        if store.activeVehicleID != store.drivingVehicleID { store.selectVehicle(store.drivingVehicleID) }
        reportChoice = .month(back)
        tab = "report"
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
            if let odo = store.startStand(vehicleID: store.drivingVehicleID) {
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
        #if DEBUG
        switch name {
        case "plus": sheet = .plus
        case "classify": sheet = store.openTrips.first.map { .edit($0) }
        case "gap":
            let id = store.drivingVehicleID
            sheet = Rules.gaps(store.trips, readings: store.readings, vehicleID: id).first.map { .fillGap($0.fromKm, $0.toKm) }
        case "new": sheet = .draft(DemoData.errand(store, purpose: .business))
        case "edit": sheet = store.trips.last { $0.purpose == .business }.map { .edit($0) }
        case "odometer", "complete":
            store.add(DemoData.errand(store, purpose: .business))
            if name == "odometer" {
                sheet = .odometer
            } else if let trip = store.incompleteTrips.first {
                sheet = .complete(trip)
            }
        case "lacking":
            // Eine eingeordnete Fahrt, der nur der Reisezweck fehlt (mit `-shotAllDone YES`), ohne Blatt darüber.
            store.add(DemoData.errand(store, purpose: .business))
        case "running": store.startRecording(odoStart: 84_333, now: WegClock.now.addingTimeInterval(-36 * 60))
        case "stop":
            store.startRecording(odoStart: 84_333, now: WegClock.now.addingTimeInterval(-36 * 60))
            sheet = .record
        case "stands", "standsForm", "confirm":
            // Zwei erkannte Fahrten ohne Tachostand: eine in der Lücke, eine, für die der Tacho keinen Platz lässt.
            for trip in DemoData.detected(store) { store.add(trip, now: trip.end) }
            let gap = Rules.gaps(store.trips, readings: store.readings, vehicleID: store.drivingVehicleID).first { !$0.tripIDs.isEmpty }
            guard name != "stands", let gap, let next = Rules.nextToComplete(gap, trips: store.trips) else { break }
            if name == "standsForm" {
                sheet = .closing(gap, trips: store.trips, vehicleID: store.drivingVehicleID)
            } else if let proposal = Rules.odoProposal(for: next, trips: store.trips, readings: store.readings) {
                store.update(Rules.taking(proposal, for: next), reason: T("reason.completed"))
            }
        case "difference", "differences", "unread", "checked", "checkedList", "doubt", "doubtList":
            // Eine lange Fahrt mit gerechnetem Ende, danach abgelesen: Der Tacho zeigt 2 km mehr (mit `-shotAllDone YES`).
            let id = store.drivingVehicleID
            var trip = DemoData.detected(store)[1]
            trip.startTime = DemoData.at(12, 21, 18, 0)
            trip.endTime = DemoData.at(12, 21, 19, 40)
            trip.gpsKm = 120
            store.add(trip, now: trip.end)
            guard let proposal = Rules.odoProposal(for: trip, trips: store.trips, readings: store.readings) else { break }
            store.update(Rules.taking(proposal, for: trip), reason: T("reason.completed"))
            // `unread`: danach nicht mehr abgelesen. `doubt`: so viel mehr, dass es eine Fahrt oder ein Messfehler sein kann.
            func read(_ more: Double) -> OdometerReading { OdometerReading(vehicleID: id, time: DemoData.at(12, 21, 20, 0), value: proposal.end + more) }
            let more: Double = !name.hasPrefix("doubt") ? 2 : (3...10).map(Double.init).first { km in
                Rules.gaps(store.trips, readings: store.readings + [read(km)], vehicleID: id).contains(where: \.mayBeMeasuring)
            } ?? 5
            if name != "unread" { store.addReading(read(more)) }
            if name.hasPrefix("checked"), let span = Rules.spans(store.trips, readings: store.readings, vehicleID: id).last(where: {
                $0.section?.isCheckable ?? false
            }) { store.confirmDifference(span, vehicleID: id) }
            if name == "differences" || name.hasSuffix("List") { sheet = .differences(nil, T("inbox.differences.all"), vehicleID: id) }
        case "deviation", "deviationList", "deviationChecked":
            // Eine Fahrt vergessen, die nächste erkannt, das Ende abgelesen: gemessen 12 km, Tacho 52 km.
            var trip = DemoData.detected(store)[1]
            trip.gpsKm = 12
            trip.odoStart = store.suggestedOdoStart(vehicleID: store.drivingVehicleID)
            trip.odoEnd = trip.odoStart.map { $0 + 52 }
            trip.startTime = DemoData.at(12, 22, 18, 0)
            trip.endTime = DemoData.at(12, 22, 18, 24)
            store.add(trip, now: trip.end)
            if name == "deviationChecked" { store.confirmMeasure(trip.id) }
            if name == "deviationList" { sheet = .deviations(nil, T("inbox.differences.all"), vehicleID: store.drivingVehicleID) }
        case "booked":
            if let first = store.openTrips.first { store.stageClassify(first, as: .business) }
        default: break
        }
        #endif
    }

    private func prepare() {
        let defaults = UserDefaults.standard
        if let start = defaults.string(forKey: "startTab") { tab = start }
        guard defaults.bool(forKey: "seedDemo"), !Self.didSeed else { return }
        Self.didSeed = true
        #if DEBUG
        DemoData.seed(into: store, stage: DemoData.stage(defaults))
        #endif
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
            // Kein Reiter, deshalb nie so kräftig wie der aktive.
            face(T("plus.title"), .plus, strong: false).foregroundStyle(W.mute)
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

/// Blatt „Neu“ genau so hoch wie sein Inhalt; bei großer Schrift ganz.
private struct PlusHeight: ViewModifier {
    let height: CGFloat
    @Environment(\.dynamicTypeSize) private var typeSize

    func body(content: Content) -> some View {
        content
            .presentationDetents(typeSize >= .xxLarge ? [.large] : [.height(height), .large])
            .presentationCornerRadius(32)
            .presentationDragIndicator(.visible)
    }
}

/// „Neu“: die freie Straße nach der letzten Fahrt ist die Startfläche, mit dem Stand und „Fahrt starten“. Darunter die
/// Fahrt von Hand mit den letzten Zielen und der Kilometerstand.
struct PlusView: View {
    @Environment(LogbookStore.self) private var store
    @Environment(\.dismiss) private var dismiss
    let choose: (Sheet) -> Void
    /// Gemessene Höhe des Inhalts; der Startwert gilt nur für das erste Bild.
    @State private var contentHeight: CGFloat = 390
    /// Schließen-Knopf mit seinen Rändern und der Rand unter dem Inhalt (`WegPage`).
    private static let frameHeight: CGFloat = 102

    init(choose: @escaping (Sheet) -> Void) { self.choose = choose }

    var body: some View {
        WegPage("", onLeave: { dismiss() }) {
            content.onGeometryChange(for: CGFloat.self) { $0.size.height.rounded() } action: { contentHeight = $0 }
        }
        .modifier(PlusHeight(height: contentHeight + Self.frameHeight))
    }

    private var content: some View {
        let last = store.roadTrips.first { !$0.deleted && $0.vehicleID == store.drivingVehicleID }
        return VStack(alignment: .leading, spacing: 0) {
            if store.usableVehicles.count > 1 {
                Text(TripText.vehicle(store.drivingVehicle)).wegNote().wegMargin().padding(.bottom, 8)
            }
            RoadStart(before: last.map { RoadKind($0) }, stand: store.startStand(vehicleID: store.drivingVehicleID),
                      runningSince: store.running?.start) { choose(.record) }
                .padding(.top, 4)
                .padding(.bottom, 8)
            VStack(alignment: .leading, spacing: 0) {
                WegRow(T("plus.manual"), sub: T("plus.manual.sub"), line: recentDestinations.isEmpty) { choose(.newTrip) }
                recentPlaces
                WegRow(T("plus.odometer"), sub: lastReadingText) { choose(.odometer) }
            }
            .wegMargin()
        }
    }

    /// Letzte Ziele: Antippen legt die Fahrt dorthin an.
    @ViewBuilder
    private var recentPlaces: some View {
        let recent = recentDestinations
        if !recent.isEmpty {
            FlowLayout(spacing: 8) {
                ForEach(recent, id: \.self) { place in
                    WegChip(title: "→\u{00A0}" + place) { choose(.newTripTo(place)) }
                        .accessibilityLabel(T("plus.recent.a11y", place))
                }
            }
            .padding(.top, 4)
            .padding(.bottom, 14)
            WegRule()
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
        let now = WegClock.now
        let end = TextLanguage.calendar.dateInterval(of: .month, for: now).map { $0.end.addingTimeInterval(-1) } ?? now
        guard let last = store.readings.first(where: { $0.vehicleID == store.drivingVehicleID }) else {
            return T("plus.odometer.none", end.dayMonthName)
        }
        return T("plus.odometer.last", Date(timeIntervalSince1970: last.time).dayMonthName)
    }
}

#if DEBUG
/// Beispieldaten nur für Bildschirmfotos (`-seedDemo YES`), immer am 22. Dezember 2026 (`WegClock`).
enum DemoData {
    enum Stage {
        /// Nur Fahrzeug und erster Stand (`-shotEmpty YES`).
        case empty
        /// Drei offene Fahrten und eine Lücke.
        case open
        /// Alles im Buch (`-shotAllDone YES`).
        case complete
        /// Nichts offen, aber der Arbeitsweg vom 16. Dezember fehlt (`-shotGap YES`).
        case gap
    }

    static func stage(_ defaults: UserDefaults) -> Stage {
        if defaults.bool(forKey: "shotEmpty") { return .empty }
        if defaults.bool(forKey: "shotGap") { return .gap }
        return defaults.bool(forKey: "shotAllDone") ? .complete : .open
    }

    static let firstOdo: Double = 84_118

    /// Uhrzeit an einem Tag im November oder Dezember 2026.
    static func at(_ month: Int, _ day: Int, _ hour: Int, _ minute: Int) -> Double {
        let parts = DateComponents(year: 2026, month: month, day: day, hour: hour, minute: minute)
        return (TextLanguage.calendar.date(from: parts) ?? .distantPast).timeIntervalSince1970
    }

    /// Alle Fahrten in Fahrtenfolge. `complete` ordnet die offenen ein und schließt die Lücke.
    static func trips(vehicleID v: String, complete: Bool) -> [Trip] {
        let home = T("demo.home"), office = T("demo.office"), adviser = T("demo.adviser"), gym = T("demo.gym")
        let client = "Meier GmbH"
        var result: [Trip] = []
        func add(_ day: Int, _ start: (Int, Int), _ end: (Int, Int), _ from: String, _ to: String, _ a: Double, _ b: Double,
                 _ purpose: Purpose?, _ reason: String = "", _ partner: String = "") {
            var trip = Trip(vehicleID: v, startTime: at(12, day, start.0, start.1), endTime: at(12, day, end.0, end.1),
                            from: from, to: to, odoStart: a, odoEnd: b, purpose: purpose, reason: reason, partner: partner)
            trip.origin = purpose == nil ? .recorded : .manual
            if purpose != nil { trip.classifiedTime = trip.endTime }
            result.append(trip)
        }
        let customer = T("reason.preset.customer")
        add(3, (7, 48), (8, 7), home, office, 84_118, 84_131, .commute)
        add(3, (10, 2), (10, 31), office, client, 84_131, 84_155, .business, customer, client)
        add(3, (15, 40), (16, 8), client, office, 84_155, 84_179, .business, customer, client)
        add(3, (17, 5), (17, 24), office, home, 84_179, 84_192, .commute)
        add(8, (9, 0), (9, 28), home, adviser, 84_192, 84_213, .business, T("demo.reason2"), adviser)
        add(8, (11, 10), (11, 38), adviser, home, 84_213, 84_234, .business, T("demo.reason2"), adviser)
        add(11, (18, 20), (18, 31), home, gym, 84_234, 84_240, .privat)
        add(11, (20, 5), (20, 16), gym, home, 84_240, 84_246, .privat)
        if complete { add(16, (8, 20), (8, 39), home, office, 84_246, 84_259, .commute) }
        let visit: Purpose? = complete ? .business : nil
        add(16, (9, 12), (9, 41), office, client, 84_259, 84_283, visit, complete ? customer : "", complete ? client : "")
        add(16, (14, 5), (14, 38), client, office, 84_283, 84_307, visit, complete ? customer : "", complete ? client : "")
        add(16, (17, 4), (17, 23), office, home, 84_307, 84_320, .commute)
        add(22, (8, 31), (8, 50), home, office, 84_320, 84_333, complete ? .commute : nil)
        return result
    }

    /// Kurze Fahrt nach der letzten: Büro → Stadtwerke, 7 km, der Reisezweck fehlt noch.
    @MainActor
    static func errand(_ store: LogbookStore, purpose: Purpose) -> Trip {
        Trip(vehicleID: store.drivingVehicleID, startTime: at(12, 22, 9, 5), endTime: at(12, 22, 9, 20), from: T("demo.office"),
             to: T("demo.utility"), odoStart: 84_333, odoEnd: 84_340, purpose: purpose, partner: T("demo.utility"))
    }

    /// Zwei erkannte Privatfahrten ohne Tachostand (`-shotOpen stands`).
    @MainActor
    static func detected(_ store: LogbookStore) -> [Trip] {
        [(14, 5.2), (19, 6.4)].map { day, km in
            var trip = Trip(vehicleID: store.drivingVehicleID, startTime: at(12, day, 18, 10), endTime: at(12, day, 18, 24),
                            from: T("demo.home"), to: T("demo.gym"), purpose: .privat)
            trip.origin = .automatic
            trip.gpsKm = km
            trip.classifiedTime = trip.endTime
            return trip
        }
    }

    @MainActor
    static func seed(into store: LogbookStore, stage: Stage = .open) {
        // Immer frisch: Sonst blieben Orte und Daten eines früheren Laufs in anderer Sprache stehen.
        let keep = WegLanguage.stored
        store.deleteAll()
        WegLanguage.restore(keep)
        let defaults = UserDefaults.standard
        defaults.set(true, forKey: "wb.reminderAsked")
        defaults.set(true, forKey: "wb.swipeHintSeen")
        var vehicle = store.activeVehicle ?? Vehicle(name: T("vehicle.default"), plate: "")
        vehicle.name = T("demo.vehicle")
        vehicle.plate = "BI-WB 214"
        store.saveVehicle(vehicle)
        store.selectVehicle(vehicle.id)
        let begin = Date(timeIntervalSince1970: at(11, 30, 18, 0))
        store.addReading(OdometerReading(vehicleID: vehicle.id, time: begin.timeIntervalSince1970, value: firstOdo), now: begin)
        store.savePlace(Place(name: T("demo.home"), address: "Detmolder Str. 48, Bielefeld", purpose: nil, role: .home))
        store.savePlace(Place(name: T("demo.office"), address: "Herforder Str. 3, Bielefeld", purpose: nil, role: .work))
        store.markBackedUp(now: begin)
        guard stage != .empty else { return }
        let all: [Trip] = trips(vehicleID: vehicle.id, complete: stage == .complete || stage == .gap)
        for trip in all where stage != .gap || trip.odoStart != 84_246 {
            // Eine Fahrt kam mit falsch abgelesenem Endstand ins Buch und wurde am Tag danach berichtigt.
            guard trip.odoEnd == 84_213 else {
                store.add(trip, now: trip.end)
                continue
            }
            var wrong = trip
            wrong.odoEnd = 84_214
            store.add(wrong, now: trip.end)
            store.update(trip, reason: T("demo.correction"), now: trip.end.addingTimeInterval(86_400))
        }
    }
}
#endif
