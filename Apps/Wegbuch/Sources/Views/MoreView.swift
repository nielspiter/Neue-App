import SwiftUI
import UIKit
import UniformTypeIdentifiers
import PhotoCore

/// „Mehr“: Fahrzeug mit seinem Stand, dann Vorschläge, Erkennung und alles rund ums Buch, Werte rechts, Pfeile zu den
/// Unterseiten. Danach das Profil des Kerns (Abo, Datenschutz, Hilfe, Rechtliches, Alle Daten löschen).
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
    @State private var notifyDenied = false
    @State private var page: Page?
    @State private var checkResult: String?
    @State private var explainAuto = false

    /// Unterseiten von „Mehr“.
    enum Page: String, Identifiable, Hashable {
        case vehicles, places, hours, readings, reminders, backup
        var id: String { rawValue }
    }

    var body: some View {
        NavigationStack {
            settings
                .wegForm()
                // Luft unten, damit auch die letzte Gruppe ganz über die Menüleiste geschoben werden kann.
                .contentMargins(.bottom, 48, for: .scrollContent)
                .wegStatusBar(W.formBg)
                .toolbar(.hidden, for: .navigationBar)
                .navigationTitle(T("tab.more"))
                .navigationDestination(item: $page) { target in
                    destination(target)
                }
        }
        .sheet(isPresented: $explainAuto) { AutoExplainView() }
        .task(id: scenePhase) { await readPermission() }
    }

    private var settings: some View {
        CoreSettingsView(appSectionFirst: true, onDeleteAllData: {
            store.deleteAll()
            tracker.reset()
        }) {
            titleSection
            suggestSection
            autoSection
            bookSection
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
        }
    }

    // MARK: Gruppen

    /// Titel und Fahrzeug: Name, Kennzeichen und letzter Stand im Buch (nie als scheinbar aktueller Tachostand).
    private var titleSection: some View {
        let vehicle = store.activeVehicle
        let plate: String = vehicle?.plate.trimmed ?? ""
        return Section {
            Button { page = .vehicles } label: {
                HStack(spacing: 8) {
                    VStack(alignment: .leading, spacing: 8) {
                        VStack(alignment: .leading, spacing: 2) {
                            Text(vehicle?.name ?? T("vehicle.default")).weg(.rowTitle).foregroundStyle(W.fg)
                            Text(plate.isEmpty ? T("more.plate.add") : plate).weg(.note).foregroundStyle(W.mute)
                        }
                        StandWindow(value: store.suggestedOdoStart(vehicleID: store.activeVehicleID), big: true)
                        Text(T("more.odo.last") + " · " + sinceText).weg(.note).foregroundStyle(W.mute)
                    }
                    .multilineTextAlignment(.leading)
                    .fixedSize(horizontal: false, vertical: true)
                    .frame(maxWidth: .infinity, alignment: .leading)
                    WegChevron()
                }
                .padding(.vertical, 6)
                .contentShape(Rectangle())
            }
            .buttonStyle(.plain)
            .accessibilityElement(children: .combine)
            .accessibilityHint(T("more.vehicle.switch"))
        } header: {
            Text(T("tab.more")).weg(.screenTitle).foregroundStyle(W.fg)
                .textCase(nil)
                .accessibilityAddTraits(.isHeader)
                .listRowInsets(EdgeInsets(top: 8, leading: 0, bottom: 12, trailing: 0))
        }
    }

    /// „seit 1.1.2026 im Buch“: erste Zeile des Buchs.
    private var sinceText: String {
        guard let first = store.chain.entries.first?.date else { return T("more.since.none") }
        return T("more.since", first.dayYear)
    }

    private var suggestSection: some View {
        let hours = store.workHours
        let hoursValue: String = hours.enabled ? T("more.hours.value", hours.startHour, hours.endHour) : T("toggle.off")
        return Section {
            WegValueRow(T("more.hours"), hoursValue) { page = .hours }
            WegValueRow(T("more.places"), String(store.places.count)) { page = .places }
        } header: {
            Text(T("places.purpose"))
        }
    }

    /// Automatische Fahrterkennung (Abo, Standard aus) und die Mitteilung danach.
    private var autoSection: some View {
        let limited: Bool = tracker.permission == .denied || tracker.permission == .whenInUse
        let needsSettings: Bool = tracker.enabled && core.purchases.hasAccess && limited
        let footer: String = tracker.enabled && core.purchases.hasAccess ? autoStatus + "\n" + notifyStatus : autoStatus
        let deniedNotice: Bool = tracker.enabled && notifyTrips && notifyDenied
        return Section {
            Toggle(T("more.auto"), isOn: Binding(get: { tracker.isOn }, set: { on in switchAuto(on) }))
            if tracker.enabled {
                Toggle(T("more.notify"), isOn: $notifyTrips)
                    .onChange(of: notifyTrips) { _, on in
                        if on { Task { await askNotifications() } }
                    }
                    // Erkennung gerade eingeschaltet: einmal nach Mitteilungen fragen, falls noch nie gefragt.
                    .task(id: tracker.isOn) {
                        if tracker.isOn && notifyTrips { await askNotifications() }
                    }
            }
            if needsSettings || deniedNotice { SystemSettingsButton() }
        } header: {
            Text(T("more.group.record"))
        } footer: {
            Text(footer)
        }
    }

    private var bookSection: some View {
        let remindersCount: Int = [remindersOn, odoReminderOn, reportReminderOn].filter { $0 }.count
        return Section {
            WegValueRow(T("readings.title"), String(store.readingLines.count)) { page = .readings }
            WegValueRow(T("more.group.remind"), remindersCount == 0 ? T("toggle.off") : T("more.remind.value", remindersCount)) {
                page = .reminders
            }
            WegValueRow(T("backup.title"), store.lastBackup?.dayMonth ?? T("backup.never")) { page = .backup }
            VStack(alignment: .leading, spacing: 4) {
                WegValueRow(T("more.check"), "", arrow: false) {
                    checkResult = store.chainProblem == nil ? TN("more.check.ok", store.chain.entries.count) : T("error.chain")
                    Haptics.tick()
                }
                Text(checkResult ?? T("more.check.sub")).weg(.note)
                    .foregroundStyle(checkResult == nil ? W.mute : (store.chainProblem == nil ? W.ac : W.danger))
                    .fixedSize(horizontal: false, vertical: true)
            }
            Picker(T("more.language"), selection: $language) {
                ForEach(WegLanguage.codes, id: \.self) { Text(WegLanguage.name($0)).tag($0) }
            }
            .pickerStyle(.menu)
        } header: {
            Text(T("report.file"))
        }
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
        if let last = tracker.lastDetected { return T("auto.status.on") + " " + T("auto.status.last", "\(last.dayShort) · \(last.timeShort)") }
        return T("auto.status.on")
    }

    /// Einschalten nur mit Abo (sonst ehrlich die Bezahlseite) und nach dem Erklärschritt vor der Standort-Abfrage.
    private func switchAuto(_ on: Bool) {
        guard on else {
            tracker.setEnabled(false)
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
        Button(T("auto.settings")) {
            if let url = URL(string: UIApplication.openSettingsURLString) { openURL(url) }
        }
    }
}

/// Welche Erinnerungen kommen und wann.
struct RemindersView: View {
    @Environment(LogbookStore.self) private var store
    @Environment(\.scenePhase) private var scenePhase
    @AppStorage(DeadlineReminders.key) private var remindersOn = true
    @AppStorage(OdoReminders.key) private var odoReminderOn = true
    @AppStorage(ReportReminders.key) private var reportReminderOn = true
    @State private var notifyDenied = false

    var body: some View {
        let anyOn: Bool = remindersOn || odoReminderOn || reportReminderOn
        Form {
            Section {
                toggle(T("more.remind.trip"), T("more.remind.trip.value"), isOn: $remindersOn)
                toggle(T("reminder.odo.title"), T("more.remind.odo.value"), isOn: $odoReminderOn)
                toggle(T("more.remind.report"), T("more.remind.report.value"), isOn: $reportReminderOn)
            }
            if anyOn && notifyDenied {
                Section {
                    WegWarning(T("notify.status.denied"))
                    SystemSettingsButton()
                }
            }
        }
        .wegForm()
        .toolbar(.visible, for: .navigationBar)
        .navigationTitle(T("more.group.remind"))
        .navigationBarTitleDisplayMode(.inline)
        .onChange(of: remindersOn) { _, on in remindersChanged(on) }
        .onChange(of: odoReminderOn) { _, on in remindersChanged(on) }
        .onChange(of: reportReminderOn) { _, on in remindersChanged(on) }
        .task(id: scenePhase) { await readPermission() }
    }

    private func toggle(_ title: String, _ detail: String, isOn: Binding<Bool>) -> some View {
        Toggle(isOn: isOn) {
            VStack(alignment: .leading, spacing: 2) {
                Text(title).weg(.body).foregroundStyle(W.fg)
                Text(detail).weg(.note).foregroundStyle(W.mute)
            }
            .fixedSize(horizontal: false, vertical: true)
        }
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
    @State private var backupURL: URL?
    @State private var backupMessage: String?
    @State private var importing = false
    @State private var waitingBackup: BookBackup?

    var body: some View {
        Form {
            Section {
                Text(backupStatus).weg(.bodyStrong).foregroundStyle(W.fg)
                Button(T("backup.export"), action: exportBackup)
                Button(T("backup.restore")) { importing = true }
                if let backupMessage {
                    Text(backupMessage).weg(.noteStrong).foregroundStyle(W.fg)
                }
            } footer: {
                Text(T("backup.note"))
            }
        }
        .wegForm()
        .toolbar(.visible, for: .navigationBar)
        .navigationTitle(T("backup.title"))
        .navigationBarTitleDisplayMode(.inline)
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
        guard let last = store.lastBackup else { return T("backup.none") + " · " + TN("backup.inBook", added) }
        return T("backup.last", last.dayMonth) + " · " + TN("backup.new", added)
    }

    private func exportBackup() {
        let now = Date()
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
        guard case .success(let url) = result else { return }
        let scoped = url.startAccessingSecurityScopedResource()
        defer { if scoped { url.stopAccessingSecurityScopedResource() } }
        guard let data = try? Data(contentsOf: url), let found = ReportBuilder.readBackup(data) else {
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
            backupMessage = T("backup.restore.bad")
            store.clearError()
            Haptics.warning()
        }
    }
}

/// Fahrzeuge: antippen zum Bearbeiten, „Verwenden“ wählt das Fahrzeug für neue Fahrten. Mit Fahrten im Buch wird ein
/// Fahrzeug stillgelegt statt gelöscht.
struct VehiclesView: View {
    @Environment(LogbookStore.self) private var store
    @State private var editing: Vehicle?

    var body: some View {
        List {
            Section {
                ForEach(store.vehicles) { vehicle in row(vehicle) }
                Button(T("vehicle.add")) { editing = Vehicle(name: "", plate: "") }
            } footer: {
                Text(T("vehicle.footer"))
            }
        }
        .wegForm()
        .toolbar(.visible, for: .navigationBar)
        .navigationTitle(T("more.vehicles"))
        .sheet(item: $editing) { vehicle in
            VehicleForm(vehicle: vehicle)
        }
    }

    private func row(_ vehicle: Vehicle) -> some View {
        let active: Bool = vehicle.id == store.activeVehicleID
        return VStack(alignment: .leading, spacing: 10) {
            Button { editing = vehicle } label: {
                HStack(spacing: 12) {
                    VStack(alignment: .leading, spacing: 2) {
                        Text(vehicle.name).weg(.bodyStrong).foregroundStyle(W.fg)
                        if !vehicle.plate.isEmpty { Text(vehicle.plate).weg(.note).foregroundStyle(W.mute) }
                        if vehicle.isRetired { Text(T("vehicle.retired")).weg(.note).foregroundStyle(W.mute) }
                    }
                    .frame(maxWidth: .infinity, alignment: .leading)
                    if active {
                        Image(systemName: "checkmark").font(.system(.body, weight: .bold)).foregroundStyle(W.ac)
                    }
                }
                .frame(minHeight: 44)
                .contentShape(Rectangle())
            }
            .buttonStyle(.plain)
            .accessibilityAddTraits(active ? [.isSelected] : [])
            if vehicle.isRetired {
                action(T("vehicle.revive")) { store.reviveVehicle(vehicle.id) }
            } else if !active {
                action(T("vehicle.use")) {
                    store.selectVehicle(vehicle.id)
                    Haptics.tick()
                }
            }
        }
        .swipeActions {
            if !vehicle.isRetired && store.usableVehicles.count > 1 {
                Button(store.hasEntries(vehicleID: vehicle.id) ? T("vehicle.retire") : T("common.remove"), role: .destructive) {
                    store.removeVehicle(vehicle.id)
                }
            }
        }
    }

    private func action(_ title: String, _ run: @escaping () -> Void) -> some View {
        Button(action: run) { Text(title) }
            .buttonStyle(WegButtonStyle(kind: .frame))
    }
}

struct VehicleForm: View {
    @Environment(LogbookStore.self) private var store
    @Environment(\.dismiss) private var dismiss
    @State var vehicle: Vehicle

    private var known: Vehicle? { store.vehicle(vehicle.id) }

    private var removable: Bool {
        guard let known else { return false }
        return !known.isRetired && store.usableVehicles.count > 1
    }

    var body: some View {
        NavigationStack {
            Form {
                Section {
                    TextField(T("vehicle.name"), text: $vehicle.name)
                    TextField(T("vehicle.plate"), text: $vehicle.plate).textInputAutocapitalization(.characters)
                }
                if removable {
                    Section {
                        Button(store.hasEntries(vehicleID: vehicle.id) ? T("vehicle.retire") : T("common.remove"), role: .destructive) {
                            store.removeVehicle(vehicle.id)
                            dismiss()
                        }
                    } footer: {
                        Text(T("vehicle.footer"))
                    }
                }
            }
            .wegForm()
            .navigationTitle(known == nil ? T("vehicle.add") : T("trips.vehicle"))
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) { Button(T("common.cancel")) { dismiss() } }
                ToolbarItem(placement: .confirmationAction) {
                    Button(T("common.save")) {
                        store.saveVehicle(vehicle)
                        dismiss()
                    }
                    .disabled(vehicle.name.trimmed.isEmpty)
                }
            }
        }
    }
}

/// Abgelesene Tachostände: antippen zum Berichtigen oder Entfernen. Die alte Angabe bleibt im Buch sichtbar.
struct ReadingsView: View {
    @Environment(LogbookStore.self) private var store
    @State private var editing: ReadingLine?

    var body: some View {
        let lines = store.readingLines
        List {
            Section {
                if lines.isEmpty {
                    Text(T("readings.empty")).weg(.body).foregroundStyle(W.mute)
                }
                ForEach(lines) { line in
                    Button { editing = line } label: {
                        VStack(alignment: .leading, spacing: 6) {
                            StandWindow(value: line.reading.value)
                            Text(subtitle(line.reading)).weg(.note).foregroundStyle(W.mute)
                        }
                        .frame(maxWidth: .infinity, minHeight: 44, alignment: .leading)
                        .contentShape(Rectangle())
                    }
                    .buttonStyle(.plain)
                }
            } footer: {
                if !lines.isEmpty { Text(T("readings.footer")) }
            }
        }
        .wegForm()
        .toolbar(.visible, for: .navigationBar)
        .navigationTitle(T("readings.title"))
        .sheet(item: $editing) { line in ReadingForm(line: line) }
    }

    private func subtitle(_ reading: OdometerReading) -> String {
        let date = Date(timeIntervalSince1970: reading.time)
        let when = date.dayYear + ", " + date.timeShort
        guard store.vehicles.count > 1, let vehicle = store.vehicle(reading.vehicleID) else { return when }
        return when + " · " + vehicle.name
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

    init(line: ReadingLine) {
        self.line = line
        _value = State(initialValue: line.reading.value)
        _date = State(initialValue: Date(timeIntervalSince1970: line.reading.time))
    }

    private var changed: Bool {
        value != line.reading.value || date.timeIntervalSince1970 != line.reading.time
    }

    var body: some View {
        NavigationStack {
            Form {
                Section {
                    OdometerField(title: T("odo.value"), value: $value)
                    DatePicker(T("setup.readAt"), selection: $date, in: ...max(Date(), date))
                }
                Section {
                    TextField(T("editor.changeReason"), text: $reason)
                } header: {
                    Text(T("editor.changeReason.header"))
                } footer: {
                    Text(T("editor.changeReason.footer"))
                }
                Section {
                    Button(T("readings.delete"), role: .destructive) { confirmDelete = true }
                }
                if let error = store.lastError {
                    Text(error).weg(.note).foregroundStyle(W.danger)
                }
            }
            .wegForm()
            .wegKeyboardDone()
            .navigationTitle(T("odo.value"))
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) { Button(T("common.cancel")) { dismiss() } }
                ToolbarItem(placement: .confirmationAction) {
                    Button(T("common.save"), action: save)
                        .disabled(value == nil || !changed || reason.trimmed.isEmpty)
                }
            }
            .alert(T("readings.delete"), isPresented: $confirmDelete) {
                Button(T("common.remove"), role: .destructive, action: remove)
                Button(T("common.cancel"), role: .cancel) {}
            } message: {
                Text(T("readings.delete.message"))
            }
        }
    }

    private func save() {
        guard let value else { return }
        var next = line.reading
        next.value = value
        next.time = date.timeIntervalSince1970
        if store.correctReading(line, to: next, reason: reason.trimmed) { dismiss() }
    }

    private func remove() {
        var next = line.reading
        next.deleted = true
        let note = reason.trimmed.isEmpty ? T("reason.deleted") : reason.trimmed
        if store.correctReading(line, to: next, reason: note) { dismiss() }
    }
}

struct PlacesView: View {
    @Environment(LogbookStore.self) private var store
    @State private var editing: Place?

    var body: some View {
        List {
            if store.places.isEmpty {
                Text(T("places.empty")).weg(.body).foregroundStyle(W.mute)
            }
            ForEach(store.places) { place in
                Button { editing = place } label: {
                    VStack(alignment: .leading, spacing: 2) {
                        Text(place.name).weg(.bodyStrong).foregroundStyle(W.fg)
                        Text([place.address, place.purpose.map { T($0.titleKey) } ?? ""].filter { !$0.isEmpty }.joined(separator: " · "))
                            .weg(.note).foregroundStyle(W.mute)
                    }
                    .frame(maxWidth: .infinity, minHeight: 44, alignment: .leading)
                    .contentShape(Rectangle())
                }
                .buttonStyle(.plain)
                .swipeActions { Button(T("common.remove"), role: .destructive) { store.removePlace(place.id) } }
            }
            Button(T("places.add")) { editing = Place(name: "", address: "") }
        }
        .wegForm()
        .toolbar(.visible, for: .navigationBar)
        .navigationTitle(T("more.places"))
        .sheet(item: $editing) { place in PlaceForm(place: place) }
    }
}

struct PlaceForm: View {
    @Environment(LogbookStore.self) private var store
    @Environment(\.dismiss) private var dismiss
    @State var place: Place

    var body: some View {
        NavigationStack {
            Form {
                TextField(T("places.name"), text: $place.name)
                TextField(T("places.address"), text: $place.address)
                Picker(T("places.purpose"), selection: $place.purpose) {
                    Text(T("places.purpose.none")).tag(Purpose?.none)
                    ForEach(Purpose.allCases) { Text(T($0.titleKey)).tag(Purpose?.some($0)) }
                }
                if place.purpose == .business {
                    TextField(T("field.partner"), text: $place.partner)
                }
                Text(T("places.hint")).weg(.note).foregroundStyle(W.mute)
                if store.places.contains(where: { $0.id == place.id }) {
                    Button(T("common.remove"), role: .destructive) {
                        store.removePlace(place.id)
                        dismiss()
                    }
                }
            }
            .wegForm()
            .navigationTitle(T("more.places"))
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) { Button(T("common.cancel")) { dismiss() } }
                ToolbarItem(placement: .confirmationAction) {
                    Button(T("common.save")) {
                        store.savePlace(place)
                        dismiss()
                    }
                    .disabled(place.name.trimmed.isEmpty)
                }
            }
        }
    }
}

struct WorkHoursView: View {
    @Environment(LogbookStore.self) private var store
    @State private var hours = WorkHours()

    var body: some View {
        Form {
            Toggle(T("hours.enabled"), isOn: $hours.enabled)
            if hours.enabled {
                Stepper(T("hours.from", hours.startHour), value: $hours.startHour, in: 0...max(0, hours.endHour - 1))
                Stepper(T("hours.to", hours.endHour), value: $hours.endHour, in: min(24, hours.startHour + 1)...24)
                ForEach(weekdayOrder, id: \.self) { day in
                    Toggle(Self.dayNames[day - 1], isOn: Binding(
                        get: { hours.weekdays.contains(day) },
                        set: { on in if on { hours.weekdays.insert(day) } else { hours.weekdays.remove(day) } }
                    ))
                }
            }
            Text(T("hours.hint")).weg(.note).foregroundStyle(W.mute)
        }
        .wegForm()
        .toolbar(.visible, for: .navigationBar)
        .navigationTitle(T("more.hours"))
        .onAppear { hours = store.workHours }
        .onChange(of: hours) { _, new in
            if new != store.workHours { store.saveWorkHours(new) }
        }
    }

    private var weekdayOrder: [Int] { [2, 3, 4, 5, 6, 7, 1] }

    /// Wochentage in der Sprache der App, Sonntag zuerst.
    private static var dayNames: [String] {
        var calendar = Calendar(identifier: .gregorian)
        calendar.locale = WegLanguage.locale
        return calendar.standaloneWeekdaySymbols
    }
}

/// Erste Einrichtung nach der Begrüßung: Tachostand am Zählwerk, Kennzeichen, Arbeitszeit und auf Wunsch Name und Orte, dann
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
    @State private var readAt = Date()
    /// Auswahl „Wann arbeiten Sie meistens?“ (`AppRecipe.workHours`).
    @State private var hours = "office"
    @State private var home = ""
    @State private var work = ""
    @FocusState private var focus: Field?

    private enum Field: Hashable { case plate, name, home, work }

    /// Eigener init: Der automatische wäre wegen des privaten `Field` im `@FocusState` evtl. nicht von außen aufrufbar.
    init(onContinue: @escaping () -> Void) { self.onContinue = onContinue }

    var body: some View {
        Form {
            Section {
                OdoEntry(value: $odo, caption: T("setup.odo.now"))
                OdoScanRow(value: $odo, hint: nil)
                if let odo, let knownOdo, odo + Rules.gapTolerance < knownOdo {
                    WegWarning(T("odo.inconsistent"))
                }
                DatePicker(T("setup.readAt"), selection: $readAt, in: ...Date(), displayedComponents: .date)
            } header: {
                VStack(alignment: .leading, spacing: 4) {
                    Text(T("setup.first.title")).weg(.screenTitle).foregroundStyle(W.fg)
                        .accessibilityAddTraits(.isHeader)
                    Text(T("setup.first.intro")).weg(.body).foregroundStyle(W.mute)
                }
                .textCase(nil)
                .fixedSize(horizontal: false, vertical: true)
                .listRowInsets(EdgeInsets(top: 16, leading: 0, bottom: 14, trailing: 0))
            }
            Section(T("trips.vehicle")) {
                TextField(T("vehicle.plate"), text: $plate, prompt: Text(T("vehicle.plate") + ", " + T("setup.plate.example")))
                    .textInputAutocapitalization(.characters)
                    .autocorrectionDisabled()
                    .focused($focus, equals: .plate)
                    .submitLabel(.next)
                    .onSubmit { focus = .name }
                TextField(T("setup.name"), text: $name)
                    .focused($focus, equals: .name)
                    .submitLabel(.next)
                    .onSubmit { focus = .home }
            }
            if store.chain.entries.isEmpty {
                Section {
                    Picker(T("more.hours"), selection: $hours) {
                        Text(T("q.hours.office")).tag("office")
                        Text(T("q.hours.long")).tag("long")
                        Text(T("q.hours.none")).tag("none")
                    }
                    .pickerStyle(.menu)
                } footer: {
                    Text(T("hours.hint"))
                }
            }
            Section {
                TextField(T("setup.home"), text: $home, prompt: Text(T("setup.home") + ": " + T("setup.address.prompt")))
                    .textContentType(.fullStreetAddress)
                    .focused($focus, equals: .home)
                    .submitLabel(.next)
                    .onSubmit { focus = .work }
                TextField(T("setup.work"), text: $work, prompt: Text(T("setup.work") + ": " + T("setup.address.prompt")))
                    .textContentType(.fullStreetAddress)
                    .focused($focus, equals: .work)
                    .submitLabel(.done)
            } header: {
                Text(T("setup.places.title"))
            } footer: {
                VStack(alignment: .leading, spacing: 10) {
                    Text(T("setup.places.hint"))
                    Text(T("setup.noAccount"))
                }
            }
        }
        .wegForm()
        .scrollDismissesKeyboard(.interactively)
        // Weiter-Knopf fest unten, damit er ohne Scrollen erreichbar ist.
        .safeAreaInset(edge: .bottom, spacing: 0) {
            Button { finish() } label: { Text(odo.map { T("setup.startWith", $0.odo) } ?? T("setup.create")) }
                .buttonStyle(WegButtonStyle())
                .wegMargin()
                .padding(.top, 12)
                .padding(.bottom, 12)
                .background(W.formBg)
        }
        .wegStatusBar(W.formBg)
        .wegKeyboardDone()
        .onAppear {
            if let vehicle = store.drivingVehicle {
                plate = vehicle.plate
                if vehicle.name != T("vehicle.default") && !vehicle.name.trimmed.isEmpty {
                    name = vehicle.name
                }
            }
            knownOdo = store.suggestedOdoStart(vehicleID: store.drivingVehicleID)
            if odo == nil { odo = knownOdo }
            if home.isEmpty { home = store.places.first { $0.role == .home }?.address ?? "" }
            if work.isEmpty { work = store.places.first { $0.role == .work }?.address ?? "" }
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
            let time = Calendar.current.isDateInToday(readAt) ? Date() : readAt
            store.addReading(OdometerReading(vehicleID: vehicle.id, time: time.timeIntervalSince1970, value: odo))
        }
        for place in Rules.setupPlaces(home: home, work: work, homeName: T("setup.home"), workName: T("setup.work"),
                                       existing: store.places) {
            store.savePlace(place)
        }
        onContinue()
    }
}
