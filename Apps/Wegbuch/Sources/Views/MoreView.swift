import SwiftUI
import UIKit
import UniformTypeIdentifiers
import PhotoCore

/// „Mehr“: der letzte Kilometerstand mit seinem Datum, dann Erkennung, Vorschläge und alles rund ums Buch. Danach das Profil des
/// Kerns (Abo, Hilfe, Datenschutz, Rechtliches, Alle Daten löschen).
struct MoreView: View {
    @Environment(LogbookStore.self) private var store
    @Environment(CoreServices.self) private var core
    @Environment(AutoTracker.self) private var tracker
    @Environment(\.scenePhase) private var scenePhase
    @AppStorage(DeadlineReminders.key) private var remindersOn = true
    @AppStorage(OdoReminders.key) private var odoReminderOn = true
    @AppStorage(ReportReminders.key) private var reportReminderOn = true
    @AppStorage(TripNotice.settingKey) private var notifyTrips = true
    @AppStorage(WegLanguage.key) private var language = ""
    @AppStorage(LookVariant.storageKey) private var lookRaw = LookVariant.classic.rawValue
    @State private var notifyDenied = false
    @State private var page: Page?
    @State private var checkResult: String?
    @State private var explainAuto = false
    @State private var askDrive = false

    /// Unterseiten von „Mehr“.
    enum Page: String, Identifiable, Hashable {
        case vehicles, places, hours, readings, reminders, backup, rules
        var id: String { rawValue }
    }

    var body: some View {
        NavigationStack {
            VStack(spacing: 0) {
                Text(T("tab.more")).wegTitle()
                    .wegMargin()
                    .frame(minHeight: 44)
                    .padding(.top, 8)
                    .padding(.bottom, 4)
                settings
                    .listStyle(.grouped)
                    .scrollContentBackground(.hidden)
                    .environment(\.defaultMinListRowHeight, 1)
                    .contentMargins(.top, 0, for: .scrollContent)
                    .contentMargins(.bottom, 24, for: .scrollContent)
            }
            .wegScreen()
            .wegStatusBar()
            .toolbar(.hidden, for: .navigationBar)
            .navigationTitle(T("tab.more"))
            .navigationDestination(item: $page) { target in
                destination(target)
            }
        }
        .sheet(isPresented: $explainAuto) { AutoExplainView() }
        .confirmationDialog(T("auto.off.title"), isPresented: $askDrive, titleVisibility: .visible) {
            Button(T("auto.off.keep")) { tracker.setEnabled(false) }
            Button(T("auto.off.discard"), role: .destructive) { tracker.setEnabled(false, keepsDrive: false) }
            Button(T("common.cancel"), role: .cancel) {}
        } message: {
            Text(T("auto.off.message"))
        }
        .task(id: scenePhase) { await readPermission() }
        #if DEBUG
        .onAppear { if UserDefaults.standard.string(forKey: "shotOpen") == "rules" { page = .rules } }
        #endif
    }

    private var settings: some View {
        CoreSettingsView(layout: CoreSettingsLayout(order: [.app, .subscription, .help, .privacy, .legal]), onDeleteAllData: {
            if store.deleteAll() { tracker.reset() }
        }) {
            Section {
                Group {
                    stand
                    autoRows
                    bookRows
                }
                .listRowInsets(EdgeInsets())
                .listRowSeparator(.hidden)
                .listRowBackground(W.bg)
            }
        }
    }

    @ViewBuilder
    private func destination(_ target: Page) -> some View {
        switch target {
        case .vehicles: VehiclesView()
        case .places: PlacesView()
        case .hours: WorkHoursView()
        case .readings: ReadingsView()
        case .reminders: RemindersView()
        case .backup: BackupView()
        case .rules: RulesView()
        }
    }

    // MARK: Stand

    /// Letzter Stand im Buch in denselben Ziffernfeldern wie beim Ablesen, darunter, von wann er ist (nie als scheinbar
    /// aktueller Stand). Tippen führt zu den Fahrzeugen.
    private var stand: some View {
        let vehicle = store.activeVehicle
        return Button { page = .vehicles } label: {
            VStack(alignment: .leading, spacing: 10) {
                HStack(spacing: 10) {
                    Text(TripText.vehicle(vehicle)).weg(.bodyStrong).foregroundStyle(W.fg)
                        .multilineTextAlignment(.leading)
                        .fixedSize(horizontal: false, vertical: true)
                        .frame(maxWidth: .infinity, alignment: .leading)
                    WegChevron()
                }
                DigitRow(value: store.latestStand(vehicleID: store.activeVehicleID)?.value)
                Text(standText).wegNote()
                if vehicle?.plate.trimmed.isEmpty ?? true {
                    Text(T("more.plate.add")).weg(.bodyStrong).foregroundStyle(W.acText)
                }
            }
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .accessibilityElement(children: .combine)
        .accessibilityHint(T("more.vehicle.switch"))
        .wegMargin()
        .padding(.top, 12)
        .padding(.bottom, 10)
    }

    /// „Stand vom 22. Dezember, Buch seit 30. November“: Datum des Stands und erste Zeile des Buchs.
    private var standText: String {
        guard let first = store.chain.entries.first?.date else { return T("more.since.none") }
        let began: String = T("more.began", dayText(first))
        guard let stand = store.latestStand(vehicleID: store.activeVehicleID) else { return began.capitalizedFirst }
        return T("more.stand", dayText(Date(timeIntervalSince1970: stand.time))) + ", " + began
    }

    private func dayText(_ date: Date) -> String {
        let sameYear: Bool = TextLanguage.calendar.isDate(date, equalTo: WegClock.now, toGranularity: .year)
        return sameYear ? date.dayMonthName : date.dayYear
    }

    // MARK: Zeilen

    /// Automatische Fahrterkennung (Abo, Standard aus) und die Mitteilung danach.
    @ViewBuilder
    private var autoRows: some View {
        let limited: Bool = tracker.permission == .denied || tracker.permission == .whenInUse
        let needsSettings: Bool = tracker.enabled && core.purchases.hasAccess && limited
        let deniedNotice: Bool = tracker.enabled && notifyTrips && notifyDenied
        WegToggleRow(title: T("more.auto"), sub: autoStatus, isOn: Binding(get: { tracker.isOn }, set: { on in switchAuto(on) }))
            .wegMargin()
        if tracker.enabled {
            WegToggleRow(title: T("more.notify"), sub: notifyStatus, isOn: $notifyTrips)
                .wegMargin()
                .onChange(of: notifyTrips) { _, on in
                    if on { Task { await askNotifications() } }
                }
                // Erkennung gerade eingeschaltet: einmal nach Mitteilungen fragen, falls noch nie gefragt.
                .task(id: tracker.isOn) {
                    if tracker.isOn && notifyTrips { await askNotifications() }
                }
        }
        if needsSettings || deniedNotice { SystemSettingsButton().wegMargin() }
    }

    @ViewBuilder
    private var bookRows: some View {
        let hours = store.workHours
        let hoursValue: String = hours.enabled ? T("more.hours.value", hours.startHour, hours.endHour) : T("toggle.off")
        let reminders: Int = [remindersOn, odoReminderOn, reportReminderOn].filter { $0 }.count
        let intact: Bool = store.chainProblem == nil
        Group {
            group("more.group.trips")
            WegRow(T("more.vehicles"), value: String(store.vehicles.count)) { page = .vehicles }
            WegRow(T("readings.title"), value: String(store.readingLines.count)) { page = .readings }
            WegRow(T("more.places"), value: String(store.places.count)) { page = .places }
            WegRow(T("more.hours"), value: hoursValue) { page = .hours }
            group("more.group.book")
            WegRow(T("more.group.remind"), value: reminders == 0 ? T("toggle.off") : T("more.remind.value", reminders)) { page = .reminders }
            WegRow(T("backup.title"), value: store.lastBackup?.dayMonthName ?? T("backup.never")) { page = .backup }
            WegRow(T("rules.title"), value: T("rules.country")) { page = .rules }
            WegRow(T("more.check"), sub: checkResult ?? T("more.check.sub"), arrow: false,
                   subInk: checkResult == nil ? W.mute : (intact ? W.acText : W.danger)) {
                checkResult = intact ? TN("more.check.ok", store.chain.entries.count) : T("error.chain")
                Haptics.tick()
            }
            Menu {
                Picker(T("more.language"), selection: $language) {
                    ForEach(WegLanguage.codes, id: \.self) { Text(WegLanguage.name($0)).tag($0) }
                }
            } label: {
                WegRowLabel(title: T("more.language"), value: WegLanguage.name(language))
            }
            .accessibilityLabel(T("more.language"))
            .accessibilityValue(WegLanguage.name(language))
            if LookVariant.isTestBuild { lookMenu }
        }
        .wegMargin()
    }

    /// Nur in Testversionen: bisherige oder neue Gestaltung des Eingangs.
    private var lookMenu: some View {
        let chosen: LookVariant = LookVariant(rawValue: lookRaw) ?? .classic
        return Menu {
            Picker(T("look.title"), selection: $lookRaw) {
                ForEach(LookVariant.allCases) { Text($0.title).tag($0.rawValue) }
            }
        } label: {
            WegRowLabel(title: T("look.title"), value: chosen.title)
        }
        .accessibilityLabel(T("look.title"))
        .accessibilityValue(chosen.title)
        .accessibilityIdentifier("more.lookVariant")
    }

    private func group(_ key: String) -> some View {
        Text(T(key)).wegSection().padding(.top, 26).padding(.bottom, 2)
    }

    // MARK: Erkennung und Mitteilungen

    private var notifyStatus: String {
        guard notifyTrips else { return T("notify.status.off") }
        return notifyDenied ? T("notify.status.denied") : T("notify.status.on")
    }

    /// Fragt nur, solange iOS noch nie gefragt hat; danach nur den Stand lesen.
    private func askNotifications() async {
        _ = await Reminders.requestPermission()
        await readPermission()
    }

    private func readPermission() async {
        let promise: Reminders.Promise = await Reminders.promise()
        if case .none = promise { notifyDenied = true } else { notifyDenied = false }
    }

    private var autoStatus: String {
        if !core.purchases.hasAccess { return T("auto.status.premium") }
        if tracker.enabled && tracker.permission == .denied { return T("auto.status.denied") }
        guard tracker.isOn else { return T("auto.status.off") }
        if tracker.isDriving { return T("auto.status.driving") }
        if tracker.permission == .whenInUse { return T("auto.status.whenInUse") }
        if let last = tracker.lastDetected { return T("auto.status.on") + " " + T("auto.status.last", last.dayAndTimeInside) }
        return T("auto.status.on")
    }

    /// Einschalten nur mit Abo (sonst ehrlich die Bezahlseite) und nach dem Erklärschritt vor der Standort-Abfrage.
    private func switchAuto(_ on: Bool) {
        guard on else {
            // Mitten in einer erkannten Fahrt: fragen, was mit der Strecke bis hierher geschieht.
            if tracker.isDriving { askDrive = true } else { tracker.setEnabled(false) }
            return
        }
        guard core.purchases.hasAccess else {
            core.isPaywallPresented = true
            return
        }
        tracker.setAccess(true)
        if tracker.permission == .always {
            tracker.setEnabled(true)
        } else {
            explainAuto = true
        }
    }
}

/// Knopf zu den iOS-Einstellungen von Kilovia.
struct SystemSettingsButton: View {
    @Environment(\.openURL) private var openURL

    var body: some View {
        WegTextButton(title: T("auto.settings")) {
            if let url = URL(string: UIApplication.openSettingsURLString) { openURL(url) }
        }
    }
}

/// Welche Erinnerungen kommen und wann.
struct RemindersView: View {
    @Environment(LogbookStore.self) private var store
    @Environment(\.dismiss) private var dismiss
    @Environment(\.scenePhase) private var scenePhase
    @AppStorage(DeadlineReminders.key) private var remindersOn = true
    @AppStorage(OdoReminders.key) private var odoReminderOn = true
    @AppStorage(ReportReminders.key) private var reportReminderOn = true
    @State private var notifyDenied = false

    var body: some View {
        let anyOn: Bool = remindersOn || odoReminderOn || reportReminderOn
        WegPage(T("more.group.remind"), lead: .back, onLeave: { dismiss() }) {
            VStack(alignment: .leading, spacing: 0) {
                WegToggleRow(title: T("more.remind.trip"), sub: T("more.remind.trip.value"), isOn: $remindersOn)
                WegToggleRow(title: T("reminder.odo.title"), sub: T("more.remind.odo.value"), isOn: $odoReminderOn)
                WegToggleRow(title: T("more.remind.report"), sub: T("more.remind.report.value"), isOn: $reportReminderOn)
                if anyOn && notifyDenied {
                    WegWarning(T("notify.status.denied")).padding(.top, 18)
                    SystemSettingsButton()
                }
            }
            .wegMargin()
            .padding(.top, 8)
        }
        .onChange(of: remindersOn) { _, on in remindersChanged(on) }
        .onChange(of: odoReminderOn) { _, on in remindersChanged(on) }
        .onChange(of: reportReminderOn) { _, on in remindersChanged(on) }
        .task(id: scenePhase) { await readPermission() }
    }

    private func remindersChanged(_ on: Bool) {
        Task {
            if on { await askNotifications() }
            store.planReminders()
        }
    }

    /// Fragt nur, solange iOS noch nie gefragt hat; danach nur den Stand lesen.
    private func askNotifications() async {
        _ = await Reminders.requestPermission()
        await readPermission()
    }

    private func readPermission() async {
        let promise: Reminders.Promise = await Reminders.promise()
        if case .none = promise { notifyDenied = true } else { notifyDenied = false }
    }
}

/// Datensicherung: Stand, Erklärung, „Sicherung exportieren“ und „Sicherung einlesen“. Die Datei entsteht erst beim Tippen;
/// wohin sie geht, wählt der Nutzer im Teilen-Menü.
struct BackupView: View {
    @Environment(LogbookStore.self) private var store
    @Environment(\.dismiss) private var dismiss
    @State private var backupURL: URL?
    @State private var backupMessage: String?
    @State private var importing = false
    @State private var waitingBackup: BookBackup?

    var body: some View {
        WegPage(T("backup.title"), note: backupStatus, lead: .back, onLeave: { dismiss() }) {
            VStack(alignment: .leading, spacing: 14) {
                Text(T("backup.note")).weg(.body).foregroundStyle(W.fg)
                    .fixedSize(horizontal: false, vertical: true)
                if let backupMessage { Text(backupMessage).weg(.bodyStrong).foregroundStyle(W.fg) }
            }
            .wegMargin()
            .padding(.top, 20)
        } foot: {
            VStack(spacing: 6) {
                Button(T("backup.export"), action: exportBackup).buttonStyle(WegButtonStyle())
                WegTextButton(title: T("backup.restore"), centered: true) { importing = true }
            }
        }
        .fileImporter(isPresented: $importing, allowedContentTypes: [.json]) { result in
            readBackup(result)
        }
        .alert(T("backup.restore.confirm"), isPresented: restoreQuestion, presenting: waitingBackup) { backup in
            Button(T("backup.restore.replace"), role: .destructive) { restore(backup) }
            Button(T("common.cancel"), role: .cancel) {}
        } message: { _ in
            Text(TN("backup.restore.message", store.trips.count))
        }
        .sheet(isPresented: Binding(get: { backupURL != nil }, set: { if !$0 { backupURL = nil } })) {
            if let url = backupURL {
                ShareSheet(items: [url]) { completed in
                    if completed { Task { @MainActor in store.markBackedUp() } }
                }
                .presentationDetents([.medium, .large])
                .ignoresSafeArea()
            }
        }
    }

    private var restoreQuestion: Binding<Bool> {
        Binding(get: { waitingBackup != nil }, set: { if !$0 { waitingBackup = nil } })
    }

    private var backupStatus: String {
        let added = store.tripsAdded(since: store.lastBackup)
        guard let last = store.lastBackup else { return T("backup.none") + ", " + TN("backup.inBook", added) }
        return T("backup.last", last.dayMonthName) + ", " + TN("backup.new", added)
    }

    private func exportBackup() {
        let now = WegClock.now
        guard let data = ReportBuilder.backup(store: store, now: now),
              let url = ReportBuilder.file(data, name: ReportBuilder.backupFileName(now)) else {
            backupMessage = T("backup.error")
            return
        }
        backupMessage = nil
        backupURL = url
        Haptics.tick()
    }

    /// Gewählte Datei lesen und prüfen. Steht schon etwas im Buch, erst nachfragen.
    private func readBackup(_ result: Result<URL, Error>) {
        guard case .success(let url) = result else {
            backupMessage = T("backup.restore.unopened")
            Haptics.warning()
            return
        }
        let scoped = url.startAccessingSecurityScopedResource()
        defer { if scoped { url.stopAccessingSecurityScopedResource() } }
        // Nicht lesbar (etwa noch in iCloud) heißt nicht „keine gültige Sicherung“.
        guard let data = try? Data(contentsOf: url) else {
            backupMessage = T("backup.restore.unopened")
            Haptics.warning()
            return
        }
        guard let found = ReportBuilder.readBackup(data) else {
            backupMessage = T("backup.restore.bad")
            Haptics.warning()
            return
        }
        if store.chain.entries.isEmpty { restore(found) } else { waitingBackup = found }
    }

    private func restore(_ found: BookBackup) {
        waitingBackup = nil
        if store.restore(found) {
            backupMessage = TN("backup.restore.done", store.trips.count)
            Haptics.success()
        } else {
            backupMessage = store.lastError ?? T("backup.restore.bad")
            store.clearError()
            Haptics.warning()
        }
    }
}

/// Fahrzeuge: antippen zum Bearbeiten, „Verwenden“ wählt das Fahrzeug für neue Fahrten. Mit Fahrten im Buch wird ein
/// Fahrzeug stillgelegt statt gelöscht (im Formular).
struct VehiclesView: View {
    @Environment(LogbookStore.self) private var store
    @Environment(\.dismiss) private var dismiss
    @State private var editing: Vehicle?
    /// Fehlerstand beim Öffnen: Ältere Meldungen gehören nicht hierher.
    @State private var errorsBefore: Int?

    var body: some View {
        WegPage(T("more.vehicles"), lead: .back, onLeave: { dismiss() }) {
            VStack(alignment: .leading, spacing: 0) {
                ForEach(store.vehicles) { vehicle in row(vehicle) }
                // „Wieder nutzen“ steht auch im Buch; ließ es sich dort nicht festhalten, bleibt das Fahrzeug stillgelegt.
                if let error = store.error(since: errorsBefore) { Text(error).wegNote(W.danger).padding(.top, 10) }
                Text(T("vehicle.footer")).wegNote().padding(.top, 14)
            }
            .wegMargin()
            .padding(.top, 8)
        } foot: {
            Button(T("vehicle.add")) { editing = Vehicle(name: "", plate: "") }
                .buttonStyle(WegButtonStyle(kind: .soft))
        }
        .onAppear { errorsBefore = store.errorCount }
        .sheet(item: $editing) { vehicle in
            VehicleForm(vehicle: vehicle)
        }
    }

    private func row(_ vehicle: Vehicle) -> some View {
        let active: Bool = vehicle.id == store.activeVehicleID
        let sub: String = [vehicle.plate.trimmed, vehicle.isRetired ? T("vehicle.retired") : (active ? T("vehicle.active") : "")]
            .filter { !$0.isEmpty }.joined(separator: ", ")
        return VStack(alignment: .leading, spacing: 0) {
            WegRow(vehicle.name, sub: sub.isEmpty ? nil : sub, line: false) { editing = vehicle }
                .accessibilityAddTraits(active ? [.isSelected] : [])
            if vehicle.isRetired {
                Button(T("vehicle.revive")) { store.reviveVehicle(vehicle.id) }
                    .buttonStyle(WegSmallButtonStyle(ink: W.acText))
                    .padding(.bottom, 12)
            } else if !active {
                Button(T("vehicle.use")) {
                    store.selectVehicle(vehicle.id)
                    Haptics.tick()
                }
                .buttonStyle(WegSmallButtonStyle(ink: W.acText))
                .padding(.bottom, 12)
            }
        }
        .overlay(alignment: .bottom) { WegRule() }
    }
}

struct VehicleForm: View {
    @Environment(LogbookStore.self) private var store
    @Environment(\.dismiss) private var dismiss
    @State var vehicle: Vehicle
    @State private var failed = false

    private var known: Vehicle? { store.vehicle(vehicle.id) }

    private var removable: Bool {
        guard let known else { return false }
        return !known.isRetired && store.usableVehicles.count > 1
    }

    var body: some View {
        let nameless: Bool = vehicle.name.trimmed.isEmpty
        WegPage(known == nil ? T("vehicle.add") : T("trips.vehicle"), onLeave: { dismiss() }) {
            VStack(alignment: .leading, spacing: 0) {
                WegField(T("vehicle.name"), missing: nameless) {
                    WegTextInput(title: T("vehicle.name"), text: $vehicle.name, missing: nameless)
                }
                WegField(T("vehicle.plate")) {
                    WegTextInput(title: T("vehicle.plate"), text: $vehicle.plate, prompt: T("setup.plate.example"))
                        .textInputAutocapitalization(.characters)
                        .autocorrectionDisabled()
                }
                if removable {
                    WegTextButton(title: store.hasEntries(vehicleID: vehicle.id) ? T("vehicle.retire") : T("common.remove"), ink: W.danger) {
                        if store.removeVehicle(vehicle.id) { dismiss() } else { failed = true }
                    }
                    .padding(.top, 14)
                    Text(T("vehicle.footer")).wegNote()
                }
                if known != nil && store.hasEntries(vehicleID: vehicle.id) {
                    Text(T("vehicle.logged")).wegNote().padding(.top, 10)
                }
                if failed { Text(store.lastError ?? T("error.save")).wegNote(W.danger).padding(.top, 10) }
            }
            .wegMargin()
            .padding(.top, 10)
        } foot: {
            Button(nameless ? T("wait.missing", T("vehicle.name")) : T("common.save")) {
                if store.saveVehicle(vehicle) { dismiss() } else { failed = true }
            }
            .buttonStyle(WegButtonStyle(kind: nameless ? .waiting : .main))
            .disabled(nameless)
        }
        .onDisappear { if failed { store.clearError() } }
    }
}

/// Abgelesene Tachostände: antippen zum Berichtigen oder Entfernen. Die alte Angabe bleibt im Buch sichtbar.
struct ReadingsView: View {
    @Environment(LogbookStore.self) private var store
    @Environment(\.dismiss) private var dismiss
    @State private var editing: ReadingLine?

    var body: some View {
        let lines = store.readingLines
        WegPage(T("readings.title"), note: lines.isEmpty ? T("readings.empty") : T("readings.footer"), lead: .back, onLeave: { dismiss() }) {
            VStack(alignment: .leading, spacing: 0) {
                ForEach(lines) { line in
                    WegRow(T("report.km", line.reading.value.odo), sub: subtitle(line.reading)) { editing = line }
                }
            }
            .wegMargin()
            .padding(.top, 12)
        }
        .sheet(item: $editing) { line in ReadingForm(line: line) }
    }

    private func subtitle(_ reading: OdometerReading) -> String {
        let date = Date(timeIntervalSince1970: reading.time)
        let when = date.dayYear + ", " + date.timeShort
        guard store.vehicles.count > 1, let vehicle = store.vehicle(reading.vehicleID) else { return when }
        return when + ", " + vehicle.name
    }
}

/// Einen abgelesenen Stand berichtigen oder entfernen, beides mit Grund.
struct ReadingForm: View {
    @Environment(LogbookStore.self) private var store
    @Environment(\.dismiss) private var dismiss
    let line: ReadingLine
    @State private var value: Double?
    @State private var date: Date
    @State private var reason = ""
    @State private var confirmDelete = false
    @State private var pickingDay = false
    @State private var failed = false

    init(line: ReadingLine) {
        self.line = line
        _value = State(initialValue: line.reading.value)
        _date = State(initialValue: Date(timeIntervalSince1970: line.reading.time))
    }

    private var changed: Bool {
        value != line.reading.value || date.timeIntervalSince1970 != line.reading.time
    }

    /// Was zum Sichern noch fehlt, als Wort auf dem Knopf.
    private var waiting: String? {
        if value == nil { return T("setup.odo.prompt") }
        if !changed { return T("wait.unchanged") }
        return reason.trimmed.isEmpty ? T("wait.missing", T("editor.changeReason")) : nil
    }

    var body: some View {
        WegPage(T("odo.value"), onLeave: { dismiss() }) {
            VStack(alignment: .leading, spacing: 0) {
                DigitCells(value: $value, caption: T("odo.value")).padding(.top, 18)
                WegTapField(title: T("setup.readAt"), value: date.dayAndTime) { pickingDay = true }.padding(.top, 8)
                WegField(T("editor.changeReason"), missing: changed && reason.trimmed.isEmpty) {
                    WegTextInput(title: T("editor.changeReason"), text: $reason)
                }
                Text(T("editor.changeReason.footer")).wegNote().padding(.top, 10)
                if failed { Text(store.lastError ?? T("error.save")).wegNote(W.danger).padding(.top, 10) }
                WegTextButton(title: T("readings.delete"), ink: W.danger) { confirmDelete = true }
                    .padding(.top, 14)
            }
            .wegMargin()
            .wegKeyboardDone()
        } foot: {
            Button(waiting ?? T("editor.saveChange"), action: save)
                .buttonStyle(WegButtonStyle(kind: waiting == nil ? .main : .waiting))
                .disabled(waiting != nil)
        }
        .onDisappear { if failed { store.clearError() } }
        .sheet(isPresented: $pickingDay) {
            DaySheet(title: T("setup.readAt"), date: date, limits: Date(timeIntervalSince1970: 0)...max(WegClock.now, date)) { date = $0 }
        }
        .alert(T("readings.delete"), isPresented: $confirmDelete) {
            Button(T("common.remove"), role: .destructive, action: remove)
            Button(T("common.cancel"), role: .cancel) {}
        } message: {
            Text(T("readings.delete.message"))
        }
    }

    private func save() {
        guard let value else { return }
        var next = line.reading
        next.value = value
        next.time = date.timeIntervalSince1970
        if store.correctReading(line, to: next, reason: reason.trimmed) { dismiss() } else { failed = true }
    }

    private func remove() {
        var next = line.reading
        next.deleted = true
        let note = reason.trimmed.isEmpty ? T("reason.deleted") : reason.trimmed
        if store.correctReading(line, to: next, reason: note) { dismiss() } else { failed = true }
    }
}

struct PlacesView: View {
    @Environment(LogbookStore.self) private var store
    @Environment(\.dismiss) private var dismiss
    @State private var editing: Place?

    var body: some View {
        WegPage(T("more.places"), note: store.places.isEmpty ? T("places.empty") : nil, lead: .back, onLeave: { dismiss() }) {
            VStack(alignment: .leading, spacing: 0) {
                ForEach(store.places) { place in
                    let detail: String = [place.address, place.purpose.map { T($0.titleKey) } ?? ""]
                        .filter { !$0.isEmpty }.joined(separator: ", ")
                    WegRow(place.name, sub: detail.isEmpty ? nil : detail) { editing = place }
                }
            }
            .wegMargin()
            .padding(.top, 8)
        } foot: {
            Button(T("places.add")) { editing = Place(name: "", address: "") }
                .buttonStyle(WegButtonStyle(kind: .soft))
        }
        .sheet(item: $editing) { place in PlaceForm(place: place) }
    }
}

struct PlaceForm: View {
    @Environment(LogbookStore.self) private var store
    @Environment(\.dismiss) private var dismiss
    @State var place: Place
    @State private var opened: Place?
    @State private var asksDiscard = false
    @State private var confirmRemove = false

    private var hasChanges: Bool { opened.map { $0 != place } ?? false }

    var body: some View {
        let known: Bool = store.places.contains { $0.id == place.id }
        let nameless: Bool = place.name.trimmed.isEmpty
        WegPage(known ? T("places.title.edit") : T("places.add"), onLeave: { if hasChanges { asksDiscard = true } else { dismiss() } }) {
            VStack(alignment: .leading, spacing: 0) {
                WegField(T("places.name"), missing: nameless) {
                    WegTextInput(title: T("places.name"), text: $place.name, missing: nameless)
                }
                WegField(T("places.address")) {
                    WegTextInput(title: T("places.address"), text: $place.address, prompt: T("setup.address.prompt"))
                }
                Text(T("places.purpose")).wegSection().padding(.top, 22)
                // Noch einmal antippen nimmt den Vorschlag wieder weg.
                PurposePicker(selected: place.purpose) { place.purpose = place.purpose == $0 ? nil : $0 }
                    .padding(.top, 10)
                Text(T("places.hint")).wegNote().padding(.top, 10)
                if place.purpose == .business {
                    WegField(T("field.partner")) { WegTextInput(title: T("field.partner"), text: $place.partner) }
                        .padding(.top, 6)
                }
                if known {
                    WegTextButton(title: T("common.remove"), ink: W.danger) { confirmRemove = true }
                        .padding(.top, 14)
                }
            }
            .wegMargin()
            .padding(.top, 10)
        } foot: {
            Button(nameless ? T("wait.missing", T("vehicle.name")) : T("common.save")) {
                store.savePlace(place)
                dismiss()
            }
            .buttonStyle(WegButtonStyle(kind: nameless ? .waiting : .main))
            .disabled(nameless)
        }
        .onAppear { if opened == nil { opened = place } }
        .keepsDraft(hasChanges, asking: $asksDiscard) { dismiss() }
        .alert(T("places.remove.ask"), isPresented: $confirmRemove) {
            Button(T("common.remove"), role: .destructive) {
                store.removePlace(place.id)
                dismiss()
            }
            Button(T("common.cancel"), role: .cancel) {}
        } message: {
            Text(place.name)
        }
    }
}

/// Arbeitszeiten als Woche: je Tag ein Band von 0 bis 24 Uhr, blau die Stunden, in denen Kilovia „geschäftlich“ vorschlägt.
/// Tippen auf einen Tag schaltet ihn an oder aus.
struct WorkHoursView: View {
    @Environment(LogbookStore.self) private var store
    @Environment(\.dismiss) private var dismiss
    @State private var hours = WorkHours()
    @ScaledMetric(relativeTo: .body) private var dayWidth: CGFloat = 36

    var body: some View {
        WegPage(T("more.hours"), note: T("hours.hint"), lead: .back, onLeave: { dismiss() }) {
            VStack(alignment: .leading, spacing: 0) {
                WegToggleRow(title: T("hours.enabled"), isOn: $hours.enabled)
                if hours.enabled {
                    VStack(spacing: 0) {
                        ForEach(weekdayOrder, id: \.self) { day in dayRow(day) }
                    }
                    .padding(.vertical, 16)
                    stepper(T("hours.from", hours.startHour), $hours.startHour, 0...max(0, hours.endHour - 1))
                    stepper(T("hours.to", hours.endHour), $hours.endHour, min(24, hours.startHour + 1)...24)
                }
            }
            .wegMargin()
            .padding(.top, 8)
        }
        .onAppear { hours = store.workHours }
        .onChange(of: hours) { _, new in
            if new != store.workHours { store.saveWorkHours(new) }
        }
    }

    private func dayRow(_ day: Int) -> some View {
        let isOn: Bool = hours.weekdays.contains(day)
        return Button {
            if isOn { hours.weekdays.remove(day) } else { hours.weekdays.insert(day) }
            Haptics.tick()
        } label: {
            HStack(spacing: 10) {
                Text(Self.shortDayNames[day - 1].capitalizedFirst).weg(.body).foregroundStyle(isOn ? W.fg : W.mute)
                    .lineLimit(1)
                    .minimumScaleFactor(0.6)
                    .frame(width: dayWidth, alignment: .leading)
                dayBand(isOn).frame(height: 28)
                Image(systemName: isOn ? "checkmark.circle.fill" : "circle")
                    .font(.system(size: 24))
                    .foregroundStyle(isOn ? W.ac : W.hole)
            }
            .frame(minHeight: 44)
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(Self.dayNames[day - 1].capitalizedFirst)
        .accessibilityValue(isOn ? T("more.hours.value", hours.startHour, hours.endHour) : T("toggle.off"))
        .accessibilityAddTraits(isOn ? [.isButton, .isSelected] : .isButton)
    }

    /// 24 Stunden im Maßstab; Beginn und Ende sind durch die Regler immer mindestens eine Stunde auseinander.
    private func dayBand(_ isOn: Bool) -> some View {
        let spans: [(kind: RoadKind, hours: Int)] = isOn
            ? [(.ahead, hours.startHour), (.booked(.business), hours.endHour - hours.startHour), (.ahead, 24 - hours.endHour)]
            : [(.ahead, 24)]
        let shown = spans.filter { $0.hours > 0 }
        return GeometryReader { geo in
            let room: CGFloat = max(geo.size.width - 3 * CGFloat(shown.count - 1), 1)
            HStack(spacing: 3) {
                ForEach(Array(shown.enumerated()), id: \.offset) { _, span in
                    RoadBlock(kind: span.kind).frame(width: room * CGFloat(span.hours) / 24)
                }
            }
        }
    }

    private func stepper(_ title: String, _ value: Binding<Int>, _ range: ClosedRange<Int>) -> some View {
        Stepper(value: value, in: range) { Text(title).weg(.body).foregroundStyle(W.fg) }
            .frame(minHeight: 56)
            .overlay(alignment: .bottom) { WegRule() }
    }

    private var weekdayOrder: [Int] { [2, 3, 4, 5, 6, 7, 1] }

    /// Wochentage in der Sprache der App, Sonntag zuerst.
    private static var dayNames: [String] {
        var calendar = Calendar(identifier: .gregorian)
        calendar.locale = WegLanguage.locale
        return calendar.standaloneWeekdaySymbols
    }

    /// „Mo“, „Di“ …, Sonntag zuerst.
    private static var shortDayNames: [String] {
        var calendar = Calendar(identifier: .gregorian)
        calendar.locale = WegLanguage.locale
        return calendar.shortStandaloneWeekdaySymbols
    }
}

/// Erste Einrichtung nach der Begrüßung: „Wo steht der Tacho?“ und Kennzeichen; Name, Arbeitszeiten und Orte erst nach „Weitere
/// Angaben“ (die voreingestellten Arbeitszeiten stehen dort schon in der Zeile). Dann
/// direkt ins Buch (A7). Der Knopf nennt den Anfangsstand („Mit 35.186 km beginnen“). Wer die Begrüßung später noch einmal
/// ansieht, bekommt keinen zweiten, gleichen Tachostand eingetragen.
struct FirstSetupView: View {
    @Environment(LogbookStore.self) private var store
    let onContinue: () -> Void
    @State private var name = ""
    @State private var plate = ""
    @State private var odo: Double?
    /// Schon bekannter Stand beim Öffnen; unverändert wird er nicht noch einmal eingetragen.
    @State private var knownOdo: Double?
    @State private var readAt = WegClock.now
    /// Auswahl „Wann arbeiten Sie meistens?“ (`AppRecipe.workHours`).
    @State private var hours = "office"
    @State private var home = ""
    @State private var work = ""
    @State private var pickingDay = false
    @State private var pickingPlaces = false
    @State private var showsMore = false

    init(onContinue: @escaping () -> Void) { self.onContinue = onContinue }

    var body: some View {
        WegPage(T("setup.first.title"), note: T("setup.first.intro"), lead: .none, pinsFoot: true, onLeave: {}) {
            VStack(alignment: .leading, spacing: 0) {
                DigitCells(value: $odo, caption: T("setup.odo.now")).padding(.top, 22)
                if let odo, let knownOdo, odo + Rules.gapTolerance < knownOdo {
                    WegWarning(T("odo.inconsistent")).padding(.top, 12)
                }
                OdoScanRow(value: $odo, hint: nil).padding(.top, 12)
                WegTapField(title: T("setup.readAt"), value: dayText) { pickingDay = true }.padding(.top, 8)
                WegField(T("vehicle.plate")) {
                    WegTextInput(title: T("vehicle.plate"), text: $plate, prompt: T("setup.plate.example"))
                        .textInputAutocapitalization(.characters)
                        .autocorrectionDisabled()
                }
                if showsMore { moreFields } else { moreRow }
                Text(T("setup.noAccount")).wegNote().padding(.top, 16)
            }
            .wegMargin()
            .wegKeyboardDone()
        } foot: {
            Button(odo.map { T("setup.startWith", $0.odo) } ?? T("setup.create")) { finish() }
                .buttonStyle(WegButtonStyle())
        }
        .sheet(isPresented: $pickingDay) {
            DaySheet(title: T("setup.readAt"), date: readAt, limits: Date(timeIntervalSince1970: 0)...WegClock.now, withTime: false) { readAt = $0 }
        }
        .sheet(isPresented: $pickingPlaces) { HomeWorkSheet(home: $home, work: $work) }
        .onAppear(perform: prefill)
    }

    /// „Weitere Angaben“ mit den Arbeitszeiten, die ohne Antippen gelten.
    private var moreRow: some View {
        let sub: String? = store.chain.entries.isEmpty ? T("more.hours") + " " + hoursText : nil
        return WegRow(T("setup.more"), sub: sub, value: T("common.optional")) { withAnimation { showsMore = true } }
    }

    @ViewBuilder
    private var moreFields: some View {
        WegField(T("setup.name")) { WegTextInput(title: T("setup.name"), text: $name) }
        if store.chain.entries.isEmpty { hoursRow }
        WegRow(T("setup.places.title"), value: placesText) { pickingPlaces = true }
    }

    /// „Heute, 30. November“.
    private var dayText: String {
        WegClock.isToday(readAt) ? T("day.today") + ", " + readAt.dayMonthName : readAt.dayMid
    }

    private var placesText: String {
        let filled: [String] = [home, work].map(\.trimmed).filter { !$0.isEmpty }
        return filled.isEmpty ? T("common.optional") : filled.joined(separator: ", ")
    }

    private var hourNames: [(String, String)] {
        [("office", T("q.hours.office")), ("long", T("q.hours.long")), ("none", T("q.hours.none"))]
    }

    private var hoursText: String { hourNames.first { $0.0 == hours }?.1 ?? "" }

    private var hoursRow: some View {
        let names: [(String, String)] = hourNames
        let shown: String = hoursText
        return Menu {
            Picker(T("more.hours"), selection: $hours) {
                ForEach(names, id: \.0) { item in Text(item.1).tag(item.0) }
            }
        } label: {
            WegRowLabel(title: T("more.hours"), value: shown)
        }
        .accessibilityLabel(T("more.hours"))
        .accessibilityValue(shown)
    }

    private func prefill() {
        if let vehicle = store.drivingVehicle {
            plate = vehicle.plate
            if vehicle.name != T("vehicle.default") && !vehicle.name.trimmed.isEmpty { name = vehicle.name }
        }
        knownOdo = store.suggestedOdoStart(vehicleID: store.drivingVehicleID)
        if odo == nil { odo = knownOdo }
        if home.isEmpty { home = store.places.first { $0.role == .home }?.address ?? "" }
        if work.isEmpty { work = store.places.first { $0.role == .work }?.address ?? "" }
        // Bildschirmfoto der ausgefüllten Seite.
        if let shot = WegShot.number("shotOdo") {
            odo = shot
            plate = "BI-WB 214"
            name = T("demo.vehicle")
        }
    }

    private func finish() {
        // Begrüßung später noch einmal angesehen: eigene Arbeitszeiten bleiben.
        if store.chain.entries.isEmpty { store.saveWorkHours(AppRecipe.workHours(hours)) }
        var vehicle = store.drivingVehicle ?? Vehicle(name: "", plate: "")
        vehicle.name = name.trimmed.isEmpty ? T("vehicle.default") : name.trimmed
        vehicle.plate = plate.trimmed
        store.saveVehicle(vehicle)
        store.selectVehicle(vehicle.id)
        if let odo, odo != knownOdo {
            // Heute abgelesen: jetzige Uhrzeit; sonst der gewählte Tag.
            let time = WegClock.isToday(readAt) ? WegClock.now : readAt
            store.addReading(OdometerReading(vehicleID: vehicle.id, time: time.timeIntervalSince1970, value: odo))
        }
        for place in Rules.setupPlaces(home: home, work: work, homeName: T("setup.home"), workName: T("setup.work"),
                                       existing: store.places) {
            store.savePlace(place)
        }
        onContinue()
    }
}

/// Adressen von Zuhause und Büro, beide freiwillig.
struct HomeWorkSheet: View {
    @Binding var home: String
    @Binding var work: String
    @Environment(\.dismiss) private var dismiss

    var body: some View {
        WegPage(T("setup.places.title"), note: T("setup.places.hint"), onLeave: { dismiss() }) {
            VStack(alignment: .leading, spacing: 0) {
                WegField(T("setup.home")) {
                    WegTextInput(title: T("setup.home"), text: $home, prompt: T("setup.address.prompt"))
                        .textContentType(.fullStreetAddress)
                }
                WegField(T("setup.work")) {
                    WegTextInput(title: T("setup.work"), text: $work, prompt: T("setup.address.prompt"))
                        .textContentType(.fullStreetAddress)
                }
            }
            .wegMargin()
            .padding(.top, 12)
        } foot: {
            Button(T("common.done")) { dismiss() }.buttonStyle(WegButtonStyle())
        }
        .presentationDetents([.medium, .large])
    }
}
