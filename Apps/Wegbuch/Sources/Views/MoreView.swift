import SwiftUI
import UIKit
import PhotoCore

/// „Mehr“ – Platz 1 Astra „Betriebsblatt“, Aussehen Runde 3 (Blindtest 16.12.2026): oben die Fahrzeugkarte (Name und
/// Kennzeichen-Marke, darunter der letzte Stand groß in SF Pro Rounded), darunter die Gruppen Vorschläge · Aufzeichnung ·
/// Erinnerungen · Verwaltung als weiße Karten mit SF Symbols in kleinen Kobalt-Kacheln, echten iOS-Schaltern, den
/// Vorschlagsregeln als Sätze und der Datensicherung als eigene Zeile, unten „nur auf diesem iPhone“.
/// Darunter das Profil des Kerns (Abo, Datenschutz, Hilfe, Rechtliches, Alle Daten löschen).
struct MoreView: View {
    @Environment(LogbookStore.self) private var store
    @Environment(CoreServices.self) private var core
    @Environment(AutoTracker.self) private var tracker
    @Environment(\.dynamicTypeSize) private var typeSize
    @Environment(\.openURL) private var openURL
    @AppStorage("wb.remindersOn") private var remindersOn = true
    @AppStorage(OdoReminders.key) private var odoReminderOn = true
    @AppStorage(ReportReminders.key) private var reportReminderOn = true
    @AppStorage(TripNotice.settingKey) private var notifyTrips = true
    @State private var notifyDenied = false
    @AppStorage(WegLanguage.key) private var language = ""
    @State private var checkResult: String?
    @State private var explainAuto = false
    @State private var backupURL: URL?
    @State private var backupError = false

    var body: some View {
        NavigationStack {
            CoreSettingsView(appSectionFirst: true, onDeleteAllData: {
                tracker.setEnabled(false)
                store.deleteAll()
            }) {
                Section {
                    WegHeader(title: T("tab.more"))
                        .listRowInsets(EdgeInsets(top: 8, leading: 12, bottom: 4, trailing: 12))
                    vehicleCard
                        .listRowInsets(EdgeInsets(top: 8, leading: 12, bottom: 8, trailing: 12))
                    suggestionsGroup
                        .listRowInsets(EdgeInsets(top: 4, leading: 12, bottom: 8, trailing: 12))
                    recordingGroup
                        .listRowInsets(EdgeInsets(top: 4, leading: 12, bottom: 8, trailing: 12))
                    remindersGroup
                        .listRowInsets(EdgeInsets(top: 4, leading: 12, bottom: 8, trailing: 12))
                    adminGroup
                        .listRowInsets(EdgeInsets(top: 4, leading: 12, bottom: 8, trailing: 12))
                    stamp
                        .listRowInsets(EdgeInsets(top: 4, leading: 12, bottom: 12, trailing: 12))
                }
                .listRowBackground(Color.clear)
                .listRowSeparator(.hidden)
                // Mehrere Knöpfe je Zeile: jeder nur für sich antippbar (sonst löst die ganze Zeile alle aus).
                .buttonStyle(.plain)
            }
            .scrollContentBackground(.hidden)
            // Luft unten, damit auch die letzte Gruppe ganz über die Menüleiste geschoben werden kann.
            .contentMargins(.bottom, 100, for: .scrollContent)
            .wegScreen()
            .toolbar(.hidden, for: .navigationBar)
            .navigationTitle(T("tab.more"))
            .sheet(isPresented: $explainAuto) { AutoExplainView() }
        }
    }

    // MARK: Fahrzeug

    /// Fahrzeugkarte: oben Name und Kennzeichen als Marke, rechts „wechseln“; darunter der letzte Stand im Buch groß
    /// (SF Pro Rounded, leicht) mit kleiner Einheit, darunter klein „letzter Stand im Buch“ und „seit … im Buch“.
    private var vehicleCard: some View {
        let vehicle = store.activeVehicle
        let odo = store.suggestedOdoStart(vehicleID: store.activeVehicleID)
        let plate = vehicle?.plate.trimmed ?? ""
        return VStack(alignment: .leading, spacing: 0) {
            HStack(alignment: .center, spacing: 10) {
                Text(vehicle?.name ?? T("vehicle.default")).weg(.rowTitle).foregroundStyle(W.fg)
                    .lineLimit(1)
                plateView(plate)
                Spacer(minLength: 8)
                NavigationLink { VehiclesView() } label: {
                    Text(T("more.vehicle.switch")).weg(.noteStrong).foregroundStyle(W.ac)
                        .frame(minHeight: 44)
                        .contentShape(Rectangle())
                }
            }
            // Letzter Stand im Buch (nie als scheinbar aktueller Tachostand).
            HStack(alignment: .firstTextBaseline, spacing: 6) {
                Text(odo?.odo ?? "–")
                    .font(W.number(48))
                    .foregroundStyle(W.fg)
                    .lineLimit(1)
                    .minimumScaleFactor(0.5)
                Text(T("unit.km")).weg(.body).foregroundStyle(W.mute)
                    .accessibilityHidden(true)
            }
            .accessibilityElement(children: .ignore)
            .accessibilityLabel(T("more.odo.last") + ": " + (odo.map { T("a11y.km", $0.odo) } ?? T("a11y.noOdo")))
            .padding(.top, 8)
            Text(T("more.odo.last") + " · " + sinceText).weg(.note).foregroundStyle(W.mute)
                .fixedSize(horizontal: false, vertical: true)
                .padding(.top, 2)
        }
        .wegCard()
    }

    /// Kennzeichen als kleine Marke (helles Grau, feine Linie, gerundete Ziffern); ohne Kennzeichen ein Hinweis zum Eintragen.
    @ViewBuilder
    private func plateView(_ plate: String) -> some View {
        if plate.isEmpty {
            NavigationLink { VehiclesView() } label: {
                Text(T("more.plate.add")).weg(.note).foregroundStyle(W.ac)
                    .lineLimit(1)
            }
        } else {
            Text(plate)
                .font(.system(.subheadline, design: .rounded, weight: .semibold))
                .foregroundStyle(W.fg)
                .lineLimit(1)
                .padding(.horizontal, 8)
                .padding(.vertical, 3)
                .background(W.bg, in: RoundedRectangle(cornerRadius: 6, style: .continuous))
                .overlay(RoundedRectangle(cornerRadius: 6, style: .continuous).strokeBorder(W.line, lineWidth: W.hairline))
                .fixedSize()
                .accessibilityLabel(T("vehicle.plate") + ": " + plate)
        }
    }

    /// „seit 1.1.2026 im Buch“: erste Zeile des Buchs.
    private var sinceText: String {
        guard let first = store.chain.entries.first?.date else { return T("more.since.none") }
        return T("more.since", first.formatted(.dateTime.day().month(.defaultDigits).year().locale(WegLanguage.locale)))
    }

    // MARK: Gruppen

    /// Gruppenkopf über der Karte: halbfetter Titel in Textfarbe, ohne Linie.
    private func groupHead(_ title: String) -> some View {
        Text(title).font(.system(.title3, design: .default, weight: .semibold)).foregroundStyle(W.fg)
            .accessibilityAddTraits(.isHeader)
            .padding(.top, 12)
            .padding(.bottom, 10)
            .padding(.leading, 4)
    }

    /// Weiße Gruppenkarte (Zeilen mit Kacheln, feine Trennlinien).
    private func groupCard<Content: View>(@ViewBuilder _ content: () -> Content) -> some View {
        VStack(alignment: .leading, spacing: 0) {
            content()
        }
        .padding(.horizontal, 16)
        .frame(maxWidth: .infinity, alignment: .leading)
        .wegFrame()
    }

    /// Trennlinie in einer Gruppenkarte, eingerückt bis hinter die Kachel.
    private var rowDivider: some View {
        WegRule().padding(.leading, 42)
    }

    /// Feiner Pfeil am Zeilenende (SF Symbol, leicht).
    private var chevron: some View {
        Image(systemName: "chevron.right")
            .font(.system(size: 14, weight: .semibold))
            .foregroundStyle(W.line)
            .accessibilityHidden(true)
    }

    /// Vorschläge: die Regeln als ganze Sätze („So ordnet Kilovia vor“ nur für VoiceOver).
    private var suggestionsGroup: some View {
        let hours = store.workHours
        return VStack(alignment: .leading, spacing: 0) {
            groupHead(T("more.group.suggest"))
                .accessibilityHint(T("more.rules"))
            groupCard {
                HStack(alignment: .center, spacing: 12) {
                    WegIconTile(symbol: "clock")
                    NavigationLink { WorkHoursView() } label: {
                        sentence(T("more.rule.hours"), T("more.rule.hours.link", hours.startHour, hours.endHour))
                    }
                    Toggle(isOn: Binding<Bool>(get: { store.workHours.enabled }, set: { on in
                        var next = store.workHours
                        next.enabled = on
                        store.saveWorkHours(next)
                    })) { EmptyView() }
                    .labelsHidden()
                    .toggleStyle(.switch)
                    .tint(W.ac)
                    .accessibilityLabel(T("hours.enabled"))
                }
                .padding(.vertical, 14)
                rowDivider
                NavigationLink { PlacesView() } label: {
                    HStack(alignment: .center, spacing: 12) {
                        WegIconTile(symbol: "mappin.and.ellipse")
                        sentence(T("more.rule.places"), T("more.rule.places.link", store.places.count))
                        chevron
                    }
                    .contentShape(Rectangle())
                }
                .padding(.vertical, 14)
            }
        }
    }

    /// Aufzeichnung: automatische Fahrterkennung (Abo).
    private var recordingGroup: some View {
        VStack(alignment: .leading, spacing: 0) {
            groupHead(T("more.group.record"))
            groupCard {
                autoRule
                if tracker.enabled {
                    rowDivider
                    notifyRule
                }
            }
        }
    }

    /// Mitteilung nach jeder erkannten Fahrt (Knöpfe Geschäftlich / Privat). Gleiche iOS-Erlaubnis wie die Frist-Erinnerung.
    private var notifyRule: some View {
        VStack(alignment: .leading, spacing: 6) {
            Toggle(isOn: $notifyTrips) {
                HStack(alignment: .center, spacing: 12) {
                    WegIconTile(symbol: "bell.badge")
                    sentence(T("more.rule.notify"), T("more.rule.notify.part"))
                }
            }
            .toggleStyle(.switch)
            .tint(W.ac)
            .onChange(of: notifyTrips) { _, on in
                if on { Task { await askNotifications() } }
            }
            Text(notifyStatus).weg(.note).foregroundStyle(W.mute)
                .fixedSize(horizontal: false, vertical: true)
                .padding(.leading, 42)
            if notifyTrips && notifyDenied {
                Button {
                    if let url = URL(string: UIApplication.openSettingsURLString) { openURL(url) }
                } label: {
                    Text(T("auto.settings")).weg(.noteStrong).foregroundStyle(W.ac)
                }
                .buttonStyle(.plain)
                .padding(.leading, 42)
            }
        }
        .padding(.vertical, 14)
        // Erkennung gerade eingeschaltet (oder Mehr geöffnet): einmal nach Mitteilungen fragen, falls noch nie gefragt.
        .task(id: tracker.isOn) {
            if tracker.isOn && notifyTrips { await askNotifications() }
        }
    }

    private var notifyStatus: String {
        guard notifyTrips else { return T("notify.status.off") }
        return notifyDenied ? T("notify.status.denied") : T("notify.status.on")
    }

    /// Fragt nur, solange iOS noch nie gefragt hat; danach nur den Stand lesen.
    private func askNotifications() async {
        _ = await Reminders.requestPermission()
        let promise: Reminders.Promise = await Reminders.promise()
        switch promise {
        case .sure, .ifAllowed: notifyDenied = false
        case .none: notifyDenied = true
        }
    }

    /// Erinnerungen: Frist-Erinnerung an/aus.
    private var remindersGroup: some View {
        VStack(alignment: .leading, spacing: 0) {
            groupHead(T("more.group.remind"))
            groupCard {
                Toggle(isOn: $remindersOn) {
                    HStack(alignment: .center, spacing: 12) {
                        WegIconTile(symbol: "calendar.badge.clock")
                        sentence(T("more.rule.remind"), T("more.rule.remind.days", Rules.deadlineDays - Rules.reminderLeadDays))
                    }
                }
                .toggleStyle(.switch)
                .tint(W.ac)
                .onChange(of: remindersOn) { _, _ in
                    Task { await DeadlineReminders.refresh(open: store.openTrips) }
                }
                .padding(.vertical, 14)
                rowDivider
                Toggle(isOn: $odoReminderOn) {
                    HStack(alignment: .center, spacing: 12) {
                        WegIconTile(symbol: "gauge.with.dots.needle.33percent")
                        sentence(T("more.rule.odo"), T("more.rule.odo.when"))
                    }
                }
                .toggleStyle(.switch)
                .tint(W.ac)
                .onChange(of: odoReminderOn) { _, on in
                    Task {
                        if on { _ = await Reminders.requestPermission() }
                        await OdoReminders.refresh(readings: store.readings)
                    }
                }
                .padding(.vertical, 14)
                rowDivider
                Toggle(isOn: $reportReminderOn) {
                    HStack(alignment: .center, spacing: 12) {
                        WegIconTile(symbol: "doc.text")
                        sentence(T("more.rule.report"), T("more.rule.report.when"))
                    }
                }
                .toggleStyle(.switch)
                .tint(W.ac)
                .onChange(of: reportReminderOn) { _, on in
                    Task {
                        if on { _ = await Reminders.requestPermission() }
                        await ReportReminders.refresh()
                    }
                }
                .padding(.vertical, 14)
            }
        }
    }

    // MARK: Automatische Fahrterkennung (Abo, Standard aus)

    private var autoRule: some View {
        VStack(alignment: .leading, spacing: 6) {
            Toggle(isOn: Binding(get: { tracker.isOn }, set: { on in switchAuto(on) })) {
                HStack(alignment: .center, spacing: 12) {
                    WegIconTile(symbol: "location")
                    sentence(T("more.rule.auto"), T("more.rule.auto.part"))
                }
            }
            .toggleStyle(.switch)
            .tint(W.ac)
            Text(autoStatus).weg(.note).foregroundStyle(W.mute)
                .fixedSize(horizontal: false, vertical: true)
                .padding(.leading, 42)
            if tracker.enabled && core.purchases.hasAccess && (tracker.permission == .denied || tracker.permission == .whenInUse) {
                Button {
                    if let url = URL(string: UIApplication.openSettingsURLString) { openURL(url) }
                } label: {
                    Text(T("auto.settings")).weg(.noteStrong).foregroundStyle(W.ac)
                }
                .buttonStyle(.plain)
                .padding(.leading, 42)
            }
        }
        .padding(.vertical, 14)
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

    /// Satz mit unterstrichenem, fettem Teil (der Teil öffnet die Einstellung). Vorlage enthält „%@“.
    private func sentence(_ template: String, _ part: String) -> some View {
        let pieces = template.components(separatedBy: "%@")
        let before = pieces.first ?? ""
        let after = pieces.count > 1 ? pieces[1...].joined(separator: "") : ""
        return (Text(before) + Text(part).fontWeight(.semibold).foregroundColor(W.ac) + Text(after))
            .font(W.font(.body))
            .foregroundStyle(W.fg)
            .multilineTextAlignment(.leading)
            .frame(maxWidth: .infinity, alignment: .leading)
    }

    // MARK: Datensicherung

    /// „Noch keine Sicherung“ bzw. „Zuletzt gesichert 10.12. · 3 neue Fahrten seitdem“ mit „Sicherung exportieren“.
    /// Die Datei entsteht erst beim Tippen; wohin sie geht, wählt der Nutzer im Teilen-Menü.
    private var backup: some View {
        let last = store.lastBackup
        let added = store.tripsAdded(since: last)
        let status: String = {
            guard let last else { return T("backup.none", added) }
            return added == 1 ? T("backup.last.one", last.dayMonth) : T("backup.last.many", last.dayMonth, added)
        }()
        return VStack(alignment: .leading, spacing: 8) {
            HStack(alignment: .center, spacing: 12) {
                WegIconTile(symbol: "externaldrive")
                VStack(alignment: .leading, spacing: 2) {
                    Text(T("backup.title")).weg(.body).foregroundStyle(W.fg)
                    Text(status).weg(.note).monospacedDigit().foregroundStyle(W.mute)
                        .fixedSize(horizontal: false, vertical: true)
                }
            }
            Text(T("backup.note")).weg(.note).foregroundStyle(W.mute)
                .fixedSize(horizontal: false, vertical: true)
                .padding(.leading, 42)
            Button { exportBackup() } label: {
                HStack(spacing: 8) {
                    Image(systemName: "square.and.arrow.up").font(.system(size: 17, weight: .regular))
                    Text(T("backup.export")).weg(.bodyStrong).multilineTextAlignment(.center)
                }
            }
            .buttonStyle(WegButtonStyle(kind: .frame, compact: true))
            .padding(.top, 6)
            if backupError {
                Text(T("backup.error")).weg(.noteStrong).foregroundStyle(W.danger)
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
            backupError = true
            return
        }
        backupError = false
        backupURL = url
        Haptics.tick()
    }

    // MARK: Verwaltung und Stempel

    /// Verwaltung: Fahrzeuge, Orte, Arbeitszeiten, Sprache, Buch prüfen und die Datensicherung als eigene Zeile.
    private var adminGroup: some View {
        let hours = store.workHours
        let hoursValue: String = hours.enabled ? T("more.hours.value", hours.startHour, hours.endHour) : T("toggle.off")
        return VStack(alignment: .leading, spacing: 0) {
            groupHead(T("more.group.admin"))
            groupCard {
                NavigationLink { VehiclesView() } label: {
                    adminRow("car.2", T("more.vehicles"), value: "\(store.vehicles.count)")
                }
                rowDivider
                NavigationLink { PlacesView() } label: {
                    adminRow("mappin", T("more.places"), value: "\(store.places.count)")
                }
                rowDivider
                NavigationLink { WorkHoursView() } label: {
                    adminRow("clock", T("more.hours"), value: hoursValue)
                }
                rowDivider
                Menu {
                    Picker(selection: $language) {
                        ForEach(WegLanguage.codes, id: \.self) { Text(WegLanguage.name($0)).tag($0) }
                    } label: {
                        EmptyView()
                    }
                } label: {
                    adminRow("globe", T("more.language"), value: WegLanguage.name(language))
                }
                rowDivider
                Button {
                    checkResult = store.chainProblem == nil ? T("more.check.ok", store.chain.entries.count) : T("error.chain")
                    Haptics.tick()
                } label: {
                    adminRow("checkmark.shield", T("more.check"), value: "")
                }
                .buttonStyle(.plain)
                if let checkResult {
                    Text(checkResult).weg(.note).foregroundStyle(W.fg)
                        .fixedSize(horizontal: false, vertical: true)
                        .padding(.leading, 42)
                        .padding(.bottom, 12)
                }
                rowDivider
                backup
            }
        }
    }

    /// Zeile der Verwaltung: Kachel, Name (17 pt) links, Wert grau rechts, Pfeil (mindestens 52 pt hoch).
    private func adminRow(_ symbol: String, _ title: String, value: String) -> some View {
        HStack(alignment: .center, spacing: 12) {
            WegIconTile(symbol: symbol)
            Text(title).weg(.body).foregroundStyle(W.fg)
                .fixedSize(horizontal: false, vertical: true)
            Spacer(minLength: 8)
            if !value.isEmpty {
                Text(value).weg(.body).monospacedDigit().foregroundStyle(W.mute)
                    .multilineTextAlignment(.trailing)
                    .lineLimit(1)
            }
            chevron
        }
        .padding(.vertical, 11)
        .frame(minHeight: 52)
        .contentShape(Rectangle())
    }

    /// Schlichte Zeile in Nebentext (früher Stempel): alles bleibt auf diesem iPhone.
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

struct VehiclesView: View {
    @Environment(LogbookStore.self) private var store
    @State private var editing: Vehicle?

    var body: some View {
        List {
            ForEach(store.vehicles) { vehicle in
                Button { editing = vehicle } label: {
                    HStack {
                        VStack(alignment: .leading) {
                            Text(vehicle.name).weg(.bodyStrong).foregroundStyle(W.fg)
                            if !vehicle.plate.isEmpty { Text(vehicle.plate).weg(.note).foregroundStyle(W.mute) }
                        }
                        Spacer()
                        if vehicle.id == store.activeVehicleID { WegIcon(kind: .check, size: 18).foregroundStyle(W.ac) }
                    }
                }
                .buttonStyle(.plain)
                .swipeActions {
                    if store.vehicles.count > 1 {
                        Button(T("common.remove"), role: .destructive) { store.removeVehicle(vehicle.id) }
                    }
                    Button(T("vehicle.use")) { store.selectVehicle(vehicle.id) }
                }
            }
            Button { editing = Vehicle(name: "", plate: "") } label: {
                HStack(spacing: 8) { WegIcon(kind: .plus, size: 16); Text(T("vehicle.add")).weg(.bodyStrong) }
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
}

struct VehicleForm: View {
    @Environment(LogbookStore.self) private var store
    @Environment(\.dismiss) private var dismiss
    @State var vehicle: Vehicle

    var body: some View {
        NavigationStack {
            Form {
                TextField(T("vehicle.name"), text: $vehicle.name)
                TextField(T("vehicle.plate"), text: $vehicle.plate).textInputAutocapitalization(.characters)
                OdometerField(title: T("vehicle.yearStart"), value: $vehicle.odoYearStart)
            }
            .navigationTitle(T("more.vehicles"))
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
                    VStack(alignment: .leading) {
                        Text(place.name).weg(.bodyStrong).foregroundStyle(W.fg)
                        Text([place.address, place.purpose.map { T($0.titleKey) } ?? ""].filter { !$0.isEmpty }.joined(separator: " · "))
                            .weg(.note).foregroundStyle(W.mute)
                    }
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
            }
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
                Stepper(T("hours.from", hours.startHour), value: $hours.startHour, in: 0...23)
                Stepper(T("hours.to", hours.endHour), value: $hours.endHour, in: 1...24)
                ForEach(weekdayOrder, id: \.self) { day in
                    Toggle(Calendar.current.weekdaySymbols[day - 1], isOn: Binding(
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
        .onChange(of: hours) { _, new in store.saveWorkHours(new) }
    }

    private var weekdayOrder: [Int] { [2, 3, 4, 5, 6, 7, 1] }
}

/// Erste Einrichtung nach dem Fragebogen (Astra „Erster Eintrag“): Kennzeichen und Tachostand als gefüllte Felder auf
/// hellgrauer Fläche (Blindtest 16.12.: ohne Randspalte), „Abgelesen am“, optionalem Fahrzeugnamen und dem Start direkt ins Buch (A7).
/// Der Knopf nennt den Anfangsstand („Mit 35.186 km beginnen“, aus Astra „Kilometer null“).
struct FirstSetupView: View {
    @Environment(LogbookStore.self) private var store
    let onContinue: () -> Void
    @State private var name = ""
    @State private var plate = ""
    @State private var odo: Double?
    @State private var readAt = Date()
    @State private var showsName = false
    @State private var home = ""
    @State private var work = ""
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
                TextField("", text: $plate, prompt: Self.prompt(Text(verbatim: "B AB 123")))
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
                    TextField("", value: $odo, format: .number.precision(.fractionLength(0)),
                              prompt: Self.prompt(Text(T("setup.odo.prompt"))))
                        .font(.system(.title2, design: .default, weight: .semibold).monospacedDigit())
                        .keyboardType(.numberPad)
                        .focused($odoFocus)
                        .foregroundStyle(W.fg)
                        .accessibilityLabel(T("setup.odo.now"))
                    Text(T("unit.km")).weg(.body).foregroundStyle(W.mute)
                        .accessibilityHidden(true)
                }
                .filledField()
                OdoScanRow(value: $odo, hint: nil)
                    .padding(.top, 8)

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
        .onAppear {
            if let vehicle = store.activeVehicle {
                plate = vehicle.plate
                if vehicle.name != T("vehicle.default") && !vehicle.name.trimmed.isEmpty {
                    name = vehicle.name
                    showsName = true
                }
            }
            if odo == nil { odo = store.suggestedOdoStart(vehicleID: store.activeVehicleID) }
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
                WegRule(color: W.bg)
                placeField(T("setup.work"), text: $work, field: .work, next: nil)
            }
            .padding(.horizontal, 16)
            .background(W.fieldFill, in: RoundedRectangle(cornerRadius: W.radius, style: .continuous))
            .overlay(RoundedRectangle(cornerRadius: W.radius, style: .continuous).strokeBorder(W.line, lineWidth: W.hairline))
        }
    }

    private func placeField(_ title: String, text: Binding<String>, field: Field, next: Field?) -> some View {
        HStack(spacing: 12) {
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
        .frame(minHeight: 48)
    }

    private func finish() {
        var vehicle = store.activeVehicle ?? Vehicle(name: "", plate: "")
        vehicle.name = name.trimmed.isEmpty ? T("vehicle.default") : name.trimmed
        vehicle.plate = plate.trimmed
        store.saveVehicle(vehicle)
        store.selectVehicle(vehicle.id)
        if let odo {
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
    /// Großes Eingabefeld: weiße Karte mit feiner Linie und abgerundeten Ecken.
    func bigField() -> some View {
        padding(.horizontal, 16)
            .padding(.vertical, 12)
            .frame(maxWidth: .infinity, alignment: .leading)
            .wegFrame()
    }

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
