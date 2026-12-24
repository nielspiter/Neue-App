import SwiftUI
import UIKit
import UniformTypeIdentifiers
import PhotoCore

/// „Mehr“: oben die Fahrzeugkarte mit dem letzten Stand, darunter Vorschläge, Aufzeichnung, Erinnerungen und Verwaltung.
/// Jede Zeile ist gleich gebaut: Titel, darunter der Wert, rechts entweder ein Schalter oder ein Pfeil.
/// Danach das Profil des Kerns (Abo, Datenschutz, Hilfe, Rechtliches, Alle Daten löschen).
struct MoreView: View {
    @Environment(LogbookStore.self) private var store
    @Environment(CoreServices.self) private var core
    @Environment(AutoTracker.self) private var tracker
    @Environment(\.openURL) private var openURL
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
    @State private var backupURL: URL?
    @State private var backupMessage: String?
    @State private var importing = false
    @State private var waitingBackup: BookBackup?

    /// Unterseiten von „Mehr“.
    enum Page: String, Identifiable, Hashable {
        case vehicles, places, hours, readings
        var id: String { rawValue }
    }

    var body: some View {
        NavigationStack {
            settings
                .scrollContentBackground(.hidden)
                // Luft unten, damit auch die letzte Gruppe ganz über die Menüleiste geschoben werden kann.
                .contentMargins(.bottom, 100, for: .scrollContent)
                .wegScreen()
                .wegStatusBar()
                .toolbar(.hidden, for: .navigationBar)
                .navigationTitle(T("tab.more"))
                .navigationDestination(item: $page) { target in
                    destination(target)
                }
        }
        .sheet(isPresented: $explainAuto) { AutoExplainView() }
        .fileImporter(isPresented: $importing, allowedContentTypes: [.json]) { result in
            readBackup(result)
        }
        .alert(T("backup.restore.confirm"), isPresented: restoreQuestion, presenting: waitingBackup) { backup in
            Button(T("backup.restore.replace"), role: .destructive) { restore(backup) }
            Button(T("common.cancel"), role: .cancel) {}
        } message: { _ in
            Text(TN("backup.restore.message", store.trips.count))
        }
        .task(id: scenePhase) { await readPermission() }
    }

    private var restoreQuestion: Binding<Bool> {
        Binding(get: { waitingBackup != nil }, set: { if !$0 { waitingBackup = nil } })
    }

    private var settings: some View {
        CoreSettingsView(appSectionFirst: true, onDeleteAllData: {
            store.deleteAll()
            tracker.reset()
        }) {
            Section {
                WegHeader(title: T("tab.more"))
                    .listRowInsets(EdgeInsets(top: 8, leading: 12, bottom: 4, trailing: 12))
                Group {
                    vehicleCard
                    suggestionsGroup
                    recordingGroup
                    remindersGroup
                    adminGroup
                    stamp
                }
                .listRowInsets(EdgeInsets(top: 4, leading: 12, bottom: 8, trailing: 12))
            }
            .listRowBackground(Color.clear)
            .listRowSeparator(.hidden)
            // Mehrere Knöpfe je Zeile: jeder nur für sich antippbar (sonst löst die ganze Zeile alle aus).
            .buttonStyle(.plain)
        }
    }

    @ViewBuilder
    private func destination(_ target: Page) -> some View {
        switch target {
        case .vehicles: VehiclesView()
        case .places: PlacesView()
        case .hours: WorkHoursView()
        case .readings: ReadingsView()
        }
    }

    // MARK: Fahrzeug

    /// Fahrzeugkarte: Name und Kennzeichen, darunter das Zählwerk mit dem letzten Stand im Buch. Tippen öffnet die Fahrzeuge.
    private var vehicleCard: some View {
        let vehicle = store.activeVehicle
        let odo = store.suggestedOdoStart(vehicleID: store.activeVehicleID)
        let plate = vehicle?.plate.trimmed ?? ""
        return Button { page = .vehicles } label: {
            VStack(alignment: .leading, spacing: 12) {
                HStack(alignment: .center, spacing: 12) {
                    VStack(alignment: .leading, spacing: 2) {
                        Text(vehicle?.name ?? T("vehicle.default")).weg(.rowTitle).foregroundStyle(W.fg)
                        Text(plate.isEmpty ? T("more.plate.add") : plate).font(Self.valueFont).foregroundStyle(W.mute)
                    }
                    .frame(maxWidth: .infinity, alignment: .leading)
                    chevron
                }
                OdoCounter(value: odo, size: .medium)
                // Letzter Stand im Buch (nie als scheinbar aktueller Tachostand).
                Text(T("more.odo.last") + " · " + sinceText).weg(.note).foregroundStyle(W.mute)
            }
            .multilineTextAlignment(.leading)
            .fixedSize(horizontal: false, vertical: true)
            .wegCard()
            .contentShape(Rectangle())
        }
        .accessibilityElement(children: .combine)
        .accessibilityHint(T("more.vehicle.switch"))
    }

    /// „seit 1.1.2026 im Buch“: erste Zeile des Buchs.
    private var sinceText: String {
        guard let first = store.chain.entries.first?.date else { return T("more.since.none") }
        return T("more.since", first.dayYear)
    }

    // MARK: Bausteine

    /// Werte unter dem Titel: 14 pt, wächst mit der Schriftgröße.
    private static var valueFont: Font {
        .system(size: UIFontMetrics(forTextStyle: .subheadline).scaledValue(for: 14))
    }

    private func group<Content: View>(_ title: String, @ViewBuilder _ content: () -> Content) -> some View {
        VStack(alignment: .leading, spacing: 10) {
            Text(title).font(.system(.title3, design: .default, weight: .semibold)).foregroundStyle(W.fg)
                .accessibilityAddTraits(.isHeader)
                .padding(.top, 12)
                .padding(.leading, 4)
            VStack(alignment: .leading, spacing: 0) {
                content()
            }
            .padding(.horizontal, 18)
            .frame(maxWidth: .infinity, alignment: .leading)
            .wegFrame()
        }
    }

    /// Titel 17 pt, darunter der Wert 14 pt in Grau.
    private func words(_ title: String, _ value: String) -> some View {
        VStack(alignment: .leading, spacing: 3) {
            Text(title).font(.system(.body)).foregroundStyle(W.fg)
            if !value.isEmpty {
                Text(value).font(Self.valueFont).monospacedDigit().foregroundStyle(W.mute)
            }
        }
        .multilineTextAlignment(.leading)
        .fixedSize(horizontal: false, vertical: true)
        .frame(maxWidth: .infinity, alignment: .leading)
    }

    private var chevron: some View {
        Image(systemName: "chevron.right")
            .font(.system(size: 14, weight: .semibold))
            .foregroundStyle(W.mute)
            .accessibilityHidden(true)
    }

    private func linkRow(_ title: String, _ value: String, arrow: Bool = true, action: @escaping () -> Void) -> some View {
        Button(action: action) {
            HStack(alignment: .center, spacing: 12) {
                words(title, value)
                if arrow { chevron }
            }
            .padding(.vertical, 13)
            .frame(minHeight: 56)
            .contentShape(Rectangle())
        }
        .accessibilityElement(children: .combine)
    }

    private func toggleRow(_ title: String, _ value: String, isOn: Binding<Bool>) -> some View {
        Toggle(isOn: isOn) { words(title, value) }
            .toggleStyle(.switch)
            .tint(W.ac)
            .padding(.vertical, 13)
            .frame(minHeight: 56)
    }

    private var settingsButton: some View {
        Button {
            if let url = URL(string: UIApplication.openSettingsURLString) { openURL(url) }
        } label: {
            Text(T("auto.settings")).weg(.bodyStrong).multilineTextAlignment(.center)
        }
        .buttonStyle(WegButtonStyle(kind: .frame, compact: true))
        .padding(.bottom, 14)
    }

    // MARK: Gruppen

    private var suggestionsGroup: some View {
        let hours = store.workHours
        let hoursValue: String = hours.enabled ? T("more.hours.value", hours.startHour, hours.endHour) : T("toggle.off")
        let count = store.places.count
        let placesValue: String = count == 0 ? T("places.empty") : TN("more.places.value", count)
        return group(T("more.group.suggest")) {
            linkRow(T("more.hours"), hoursValue) { page = .hours }
            WegRule()
            linkRow(T("more.places"), placesValue) { page = .places }
        }
    }

    /// Aufzeichnung: automatische Fahrterkennung (Abo, Standard aus) und die Mitteilung danach.
    private var recordingGroup: some View {
        let limited: Bool = tracker.permission == .denied || tracker.permission == .whenInUse
        let needsSettings: Bool = tracker.enabled && core.purchases.hasAccess && limited
        return group(T("more.group.record")) {
            toggleRow(T("more.auto"), autoStatus, isOn: Binding(get: { tracker.isOn }, set: { on in switchAuto(on) }))
            if needsSettings { settingsButton }
            if tracker.enabled {
                WegRule()
                toggleRow(T("more.notify"), notifyStatus, isOn: $notifyTrips)
                    .onChange(of: notifyTrips) { _, on in
                        if on { Task { await askNotifications() } }
                    }
                    // Erkennung gerade eingeschaltet: einmal nach Mitteilungen fragen, falls noch nie gefragt.
                    .task(id: tracker.isOn) {
                        if tracker.isOn && notifyTrips { await askNotifications() }
                    }
                if notifyTrips && notifyDenied { settingsButton }
            }
        }
    }

    private var notifyStatus: String {
        guard notifyTrips else { return T("notify.status.off") }
        return notifyDenied ? T("notify.status.denied") : T("notify.status.on")
    }

    private var remindersGroup: some View {
        let anyOn: Bool = remindersOn || odoReminderOn || reportReminderOn
        return group(T("more.group.remind")) {
            toggleRow(T("more.remind.trip"), T("more.remind.trip.value"), isOn: $remindersOn)
                .onChange(of: remindersOn) { _, on in remindersChanged(on) }
            WegRule()
            toggleRow(T("reminder.odo.title"), T("more.remind.odo.value"), isOn: $odoReminderOn)
                .onChange(of: odoReminderOn) { _, on in remindersChanged(on) }
            WegRule()
            toggleRow(T("more.remind.report"), T("more.remind.report.value"), isOn: $reportReminderOn)
                .onChange(of: reportReminderOn) { _, on in remindersChanged(on) }
            if anyOn && notifyDenied {
                WegRule()
                Text(T("notify.status.denied")).font(Self.valueFont).foregroundStyle(W.fg)
                    .fixedSize(horizontal: false, vertical: true)
                    .padding(.vertical, 12)
                settingsButton
            }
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

    // MARK: Verwaltung

    private var adminGroup: some View {
        group(T("more.group.admin")) {
            linkRow(T("readings.title"), TN("readings.value", store.readingLines.count)) { page = .readings }
            WegRule()
            Menu {
                Picker(selection: $language) {
                    ForEach(WegLanguage.codes, id: \.self) { Text(WegLanguage.name($0)).tag($0) }
                } label: {
                    EmptyView()
                }
            } label: {
                HStack(alignment: .center, spacing: 12) {
                    words(T("more.language"), WegLanguage.name(language))
                    chevron
                }
                .padding(.vertical, 13)
                .frame(minHeight: 56)
                .contentShape(Rectangle())
            }
            WegRule()
            linkRow(T("more.check"), checkResult ?? T("more.check.sub"), arrow: false) {
                checkResult = store.chainProblem == nil ? TN("more.check.ok", store.chain.entries.count) : T("error.chain")
                Haptics.tick()
            }
            WegRule()
            backup
        }
    }

    private var backupStatus: String {
        let added = store.tripsAdded(since: store.lastBackup)
        guard let last = store.lastBackup else { return T("backup.none") + " · " + TN("backup.inBook", added) }
        return T("backup.last", last.dayMonth) + " · " + TN("backup.new", added)
    }

    /// Datensicherung: Stand, Erklärung und die beiden Knöpfe „Sicherung exportieren“ und „Sicherung einlesen“.
    /// Die Datei entsteht erst beim Tippen; wohin sie geht, wählt der Nutzer im Teilen-Menü.
    private var backup: some View {
        VStack(alignment: .leading, spacing: 10) {
            words(T("backup.title"), backupStatus)
            Text(T("backup.note")).font(Self.valueFont).foregroundStyle(W.mute)
                .fixedSize(horizontal: false, vertical: true)
            Button { exportBackup() } label: {
                Text(T("backup.export")).weg(.bodyStrong).multilineTextAlignment(.center)
            }
            .buttonStyle(WegButtonStyle(kind: .frame, compact: true))
            Button { importing = true } label: {
                Text(T("backup.restore")).weg(.bodyStrong).multilineTextAlignment(.center)
            }
            .buttonStyle(WegButtonStyle(kind: .frame, compact: true))
            if let backupMessage {
                Text(backupMessage).weg(.noteStrong).foregroundStyle(W.fg)
                    .fixedSize(horizontal: false, vertical: true)
            }
        }
        .padding(.vertical, 14)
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

    /// Alles bleibt auf diesem iPhone.
    private var stamp: some View {
        HStack(alignment: .top, spacing: 8) {
            Image(systemName: "lock").font(.system(size: 13, weight: .light)).foregroundStyle(W.mute)
            Text(T("more.local")).weg(.note).foregroundStyle(W.mute)
                .fixedSize(horizontal: false, vertical: true)
            Spacer(minLength: 0)
        }
        .padding(.vertical, 8)
        .accessibilityElement(children: .combine)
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
                Button { editing = Vehicle(name: "", plate: "") } label: {
                    HStack(spacing: 8) {
                        WegIcon(kind: .plus, size: 16)
                        Text(T("vehicle.add")).weg(.bodyStrong)
                    }
                    .frame(minHeight: 44)
                }
            } footer: {
                Text(T("vehicle.footer"))
            }
        }
        .scrollContentBackground(.hidden)
        .wegScreen()
        .tint(W.ac)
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
                    if active { WegIcon(kind: .check, size: 18).foregroundStyle(W.ac) }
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
        Button(action: run) { Text(title).weg(.bodyStrong) }
            .buttonStyle(WegButtonStyle(kind: .frame, compact: true))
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
            .scrollContentBackground(.hidden)
            .wegScreen()
            .tint(W.ac)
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
                        VStack(alignment: .leading, spacing: 2) {
                            Text(T("report.km", line.reading.value.odo)).weg(.bodyStrong).monospacedDigit().foregroundStyle(W.fg)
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
        .scrollContentBackground(.hidden)
        .wegScreen()
        .tint(W.ac)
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
            .scrollContentBackground(.hidden)
            .wegScreen()
            .tint(W.ac)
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
            Button { editing = Place(name: "", address: "") } label: {
                HStack(spacing: 8) { WegIcon(kind: .plus, size: 16); Text(T("places.add")).weg(.bodyStrong) }
            }
        }
        .scrollContentBackground(.hidden)
        .wegScreen()
        .tint(W.ac)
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
            .scrollContentBackground(.hidden)
            .wegScreen()
            .tint(W.ac)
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
        .scrollContentBackground(.hidden)
        .wegScreen()
        .tint(W.ac)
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

/// Erste Einrichtung nach dem Fragebogen: Kennzeichen, Tachostand, „Abgelesen am“, Fahrzeugname und Orte, dann direkt ins
/// Buch (A7). Der Knopf nennt den Anfangsstand („Mit 35.186 km beginnen“). Wer die Begrüßung später noch einmal ansieht,
/// bekommt keinen zweiten, gleichen Tachostand eingetragen.
struct FirstSetupView: View {
    @Environment(LogbookStore.self) private var store
    let onContinue: () -> Void
    @State private var name = ""
    @State private var plate = ""
    @State private var odo: Double?
    /// Schon bekannter Stand beim Öffnen; unverändert wird er nicht noch einmal eingetragen.
    @State private var knownOdo: Double?
    @State private var readAt = Date()
    @State private var showsName = false
    @State private var home = ""
    @State private var work = ""
    @Environment(\.dynamicTypeSize) private var typeSize
    @FocusState private var focus: Field?
    @FocusState private var odoFocus: Bool

    private enum Field: Hashable { case plate, name, home, work }

    /// Eigener init: Der automatische wäre wegen des privaten `Field` im `@FocusState` evtl. nicht von außen aufrufbar.
    init(onContinue: @escaping () -> Void) { self.onContinue = onContinue }

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 0) {
                HStack(alignment: .firstTextBaseline) {
                    Text(verbatim: "Kilovia").weg(.rowTitle).foregroundStyle(W.ac)
                    Spacer(minLength: 8)
                }
                .padding(.bottom, 8)

                Text(T("setup.first.title")).weg(.screenTitle).foregroundStyle(W.fg)
                    .fixedSize(horizontal: false, vertical: true)
                    .accessibilityAddTraits(.isHeader)
                    .padding(.top, 18)
                Text(T("setup.first.intro")).weg(.body).foregroundStyle(W.mute)
                    .fixedSize(horizontal: false, vertical: true)
                    .padding(.top, 6)

                // Ohne Randspalte und senkrechte Linie: schlichte Felder auf hellgrauer Fläche, damit klar ist, was einzutragen ist.
                fieldCaption(T("vehicle.plate")).padding(.top, 32)
                TextField("", text: $plate, prompt: Self.prompt(Text(T("setup.plate.example"))))
                    .font(.system(.title2, design: .default, weight: .semibold))
                    .textInputAutocapitalization(.characters)
                    .autocorrectionDisabled()
                    .focused($focus, equals: .plate)
                    .submitLabel(.next)
                    .onSubmit { odoFocus = true }
                    .foregroundStyle(W.fg)
                    .accessibilityLabel(T("vehicle.plate"))
                    .filledField()

                fieldCaption(T("setup.odo.now")).padding(.top, 24)
                HStack(alignment: .firstTextBaseline, spacing: 8) {
                    DigitField(value: $odo, prompt: Self.prompt(Text(T("setup.odo.prompt"))))
                        .font(.system(.title2, design: .default, weight: .semibold).monospacedDigit())
                        .focused($odoFocus)
                        .foregroundStyle(W.fg)
                        .accessibilityLabel(T("setup.odo.now"))
                    Text(T("unit.km")).weg(.body).foregroundStyle(W.mute)
                        .accessibilityHidden(true)
                }
                .filledField()
                OdoScanRow(value: $odo, hint: nil)
                    .padding(.top, 8)
                if let odo, let knownOdo, odo + Rules.gapTolerance < knownOdo {
                    Text(T("odo.inconsistent")).weg(.noteStrong).foregroundStyle(W.fg)
                        .fixedSize(horizontal: false, vertical: true)
                }

                DatePicker(selection: $readAt, in: ...Date(), displayedComponents: .date) {
                    Text(T("setup.readAt")).weg(.body).foregroundStyle(W.fg)
                }
                .tint(W.ac)
                .padding(.top, 16)

                if showsName {
                    fieldCaption(T("setup.name")).padding(.top, 24)
                    TextField("", text: $name, prompt: Text(T("vehicle.name")))
                        .font(W.font(.rowTitle))
                        .focused($focus, equals: .name)
                        .foregroundStyle(W.fg)
                        .filledField()
                } else {
                    Button {
                        showsName = true
                        focus = .name
                    } label: {
                        HStack(spacing: 6) {
                            Text(T("setup.name.add")).weg(.bodyStrong)
                            Image(systemName: "chevron.right").font(.system(size: 13, weight: .light))
                        }
                        .foregroundStyle(W.ac)
                        .frame(minHeight: 44)
                        .contentShape(Rectangle())
                    }
                    .buttonStyle(.plain)
                    .padding(.top, 8)
                }

                placesBlock

                HStack(alignment: .top, spacing: 8) {
                    Image(systemName: "lock").font(.system(size: 13, weight: .light)).foregroundStyle(W.mute)
                    Text(T("setup.noAccount")).weg(.note).foregroundStyle(W.mute)
                        .fixedSize(horizontal: false, vertical: true)
                }
                .fixedSize(horizontal: false, vertical: true)
                .padding(.top, 32)
            }
            .wegMargin()
            .padding(.top, 24)
            .padding(.bottom, 24)
        }
        .scrollDismissesKeyboard(.interactively)
        // Weiter-Knopf fest unten, damit er ohne Scrollen erreichbar ist (gleiche Aktion wie bisher).
        .safeAreaInset(edge: .bottom, spacing: 0) {
            Button { finish() } label: {
                HStack(spacing: 10) {
                    Text(odo.map { T("setup.startWith", $0.odo) } ?? T("setup.create"))
                        .weg(.button)
                        .multilineTextAlignment(.center)
                }
            }
            .buttonStyle(WegButtonStyle(kind: .block))
            .wegMargin()
            .padding(.top, 12)
            .padding(.bottom, 12)
            .background(W.bg)
            .wegTopFade()
        }
        .wegScreen()
        .wegStatusBar()
        .wegKeyboardDone()
        .onAppear {
            if let vehicle = store.drivingVehicle {
                plate = vehicle.plate
                if vehicle.name != T("vehicle.default") && !vehicle.name.trimmed.isEmpty {
                    name = vehicle.name
                    showsName = true
                }
            }
            knownOdo = store.suggestedOdoStart(vehicleID: store.drivingVehicleID)
            if odo == nil { odo = knownOdo }
            if home.isEmpty { home = store.places.first { $0.role == .home }?.address ?? "" }
            if work.isEmpty { work = store.places.first { $0.role == .work }?.address ?? "" }
        }
    }

    /// Platzhalter: kleiner und leichter als der eingegebene Wert, in ruhigem Grau mit ausreichendem Kontrast.
    private static func prompt(_ text: Text) -> Text {
        text.font(.system(.title3, design: .default, weight: .regular)).foregroundColor(W.mute)
    }

    private func fieldTitle(_ text: String) -> some View {
        Text(text).weg(.bodyStrong).foregroundStyle(W.fg).padding(.bottom, 6)
    }

    /// Beschriftung über einem gefüllten Feld (Nebentext, ruhig).
    private func fieldCaption(_ text: String) -> some View {
        Text(text).weg(.label).foregroundStyle(W.mute)
            .fixedSize(horizontal: false, vertical: true)
            .padding(.bottom, 8)
    }

    /// „Zuhause“ und „Büro“ gleich im Einstieg (Driversnote-Ablauf, VIDEO_AUSWERTUNG Prio 2), beides freiwillig.
    private var placesBlock: some View {
        VStack(alignment: .leading, spacing: 0) {
            fieldTitle(T("setup.places.title")).padding(.top, 32)
            Text(T("setup.places.hint")).weg(.note).foregroundStyle(W.mute)
                .fixedSize(horizontal: false, vertical: true)
                .padding(.bottom, 8)
            VStack(spacing: 0) {
                placeField(T("setup.home"), text: $home, field: .home, next: .work)
                WegRule()
                placeField(T("setup.work"), text: $work, field: .work, next: nil)
            }
            .padding(.horizontal, 16)
            .background(W.fieldFill, in: RoundedRectangle(cornerRadius: W.radius, style: .continuous))
            .overlay(RoundedRectangle(cornerRadius: W.radius, style: .continuous).strokeBorder(W.line, lineWidth: W.hairline))
        }
    }

    private func placeField(_ title: String, text: Binding<String>, field: Field, next: Field?) -> some View {
        let large = typeSize.isAccessibilitySize
        let layout = large
            ? AnyLayout(VStackLayout(alignment: .leading, spacing: 4))
            : AnyLayout(HStackLayout(spacing: 12))
        return layout {
            Text(title).weg(.bodyStrong).foregroundStyle(W.fg)
                .frame(minWidth: 72, alignment: .leading)
            TextField("", text: text, prompt: Text(T("setup.address.prompt")))
                .font(W.font(.body))
                .foregroundStyle(W.fg)
                .textContentType(.fullStreetAddress)
                .focused($focus, equals: field)
                .submitLabel(next == nil ? .done : .next)
                .onSubmit { focus = next }
        }
        .padding(.vertical, large ? 12 : 0)
        .frame(minHeight: 48)
    }

    private func finish() {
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

private extension View {
    /// Gefülltes Eingabefeld (Runde 3): weiße Fläche mit feiner Linie auf dem hellgrauen Grund, abgerundet.
    /// Immer voll sichtbar (keine Deckkraft- oder Einblend-Animation).
    func filledField() -> some View {
        padding(.horizontal, 16)
            .padding(.vertical, 14)
            .frame(maxWidth: .infinity, alignment: .leading)
            .background(W.fieldFill, in: RoundedRectangle(cornerRadius: W.radius, style: .continuous))
            .overlay(RoundedRectangle(cornerRadius: W.radius, style: .continuous).strokeBorder(W.line, lineWidth: W.hairline))
    }
}
