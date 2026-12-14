import SwiftUI
import UIKit
import PhotoCore

/// „Mehr“ – Platz 1 „Fahrzeugschein oben“ (`entwuerfe/bilder/mehr-2.jpg`): Fahrzeug mit Kennzeichen und
/// Kilometer-Rolle, Regeln „So ordnet Wegbuch vor“ als Sätze mit Schalter (an/aus), kleine Rahmen-Knöpfe, Stempel.
/// Darunter das Profil des Kerns (Abo, Datenschutz, Hilfe, Rechtliches, Alle Daten löschen).
struct MoreView: View {
    @Environment(LogbookStore.self) private var store
    @Environment(CoreServices.self) private var core
    @Environment(AutoTracker.self) private var tracker
    @Environment(\.dynamicTypeSize) private var typeSize
    @Environment(\.openURL) private var openURL
    @AppStorage("wb.remindersOn") private var remindersOn = true
    @AppStorage(WegLanguage.key) private var language = ""
    @State private var checkResult: String?
    @State private var explainAuto = false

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
                        .listRowInsets(EdgeInsets(top: 4, leading: 12, bottom: 8, trailing: 12))
                    rules
                        .listRowInsets(EdgeInsets(top: 4, leading: 12, bottom: 8, trailing: 12))
                    buttons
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
            .wegScreen()
            .toolbar(.hidden, for: .navigationBar)
            .navigationTitle(T("tab.more"))
            .sheet(isPresented: $explainAuto) { AutoExplainView() }
        }
    }

    // MARK: Fahrzeug

    private var vehicleCard: some View {
        let vehicle = store.activeVehicle
        let odo = store.suggestedOdoStart(vehicleID: store.activeVehicleID)
        let plate = vehicle?.plate.trimmed ?? ""
        return VStack(alignment: .leading, spacing: 10) {
            HStack(alignment: .firstTextBaseline, spacing: 8) {
                VStack(alignment: .leading, spacing: 2) {
                    Text(vehicle?.name ?? T("vehicle.default")).weg(.screenTitle).foregroundStyle(W.fg)
                    Text(sinceText).weg(.note).foregroundStyle(W.mute)
                }
                Spacer(minLength: 8)
                NavigationLink { VehiclesView() } label: {
                    Text(T("more.vehicle.switch")).weg(.noteStrong).underline().foregroundStyle(W.fg)
                }
            }
            if typeSize.isAccessibilitySize {
                VStack(alignment: .leading, spacing: 8) {
                    plateView(plate)
                    KmRoll(value: odo, compact: true)
                }
            } else {
                HStack(alignment: .center) {
                    plateView(plate)
                    Spacer(minLength: 8)
                    KmRoll(value: odo, compact: true)
                }
            }
        }
        .padding(12)
        .wegFrame()
    }

    /// Kennzeichen mit Länder-Streifen; ohne Kennzeichen ein Hinweis zum Eintragen.
    @ViewBuilder
    private func plateView(_ plate: String) -> some View {
        if plate.isEmpty {
            NavigationLink { VehiclesView() } label: {
                Text(T("more.plate.add")).weg(.bodyStrong).underline().foregroundStyle(W.fg)
            }
        } else {
            HStack(spacing: 0) {
                Text(verbatim: "D")
                    .weg(.noteStrong)
                    .foregroundStyle(W.onAc)
                    .frame(width: 16)
                    .frame(maxHeight: .infinity)
                    .background(W.ac)
                Text(plate)
                    .weg(.figure)
                    .monospacedDigit()
                    .lineLimit(1)
                    .minimumScaleFactor(0.6)
                    .foregroundStyle(W.fg)
                    .padding(.horizontal, 10)
                    .padding(.vertical, 2)
            }
            .fixedSize(horizontal: false, vertical: true)
            .background(W.card)
            .overlay(RoundedRectangle(cornerRadius: W.radius).strokeBorder(W.line, lineWidth: W.border))
            .clipShape(RoundedRectangle(cornerRadius: W.radius))
            .accessibilityElement(children: .ignore)
            .accessibilityLabel(T("vehicle.plate") + ": " + plate)
        }
    }

    /// „seit 1.1.2026 im Buch“: erste Zeile des Buchs.
    private var sinceText: String {
        guard let first = store.chain.entries.first?.date else { return T("more.since.none") }
        return T("more.since", first.formatted(.dateTime.day().month(.defaultDigits).year().locale(WegLanguage.locale)))
    }

    // MARK: Regeln

    private var rules: some View {
        let hours = store.workHours
        return VStack(alignment: .leading, spacing: 0) {
            Text(T("more.rules")).weg(.label).foregroundStyle(W.fg).padding(.bottom, 6)
            WegRule(thick: true)
            HStack(spacing: 8) {
                NavigationLink { WorkHoursView() } label: {
                    sentence(T("more.rule.hours"), T("more.rule.hours.link", hours.startHour, hours.endHour))
                }
                Toggle(isOn: Binding(get: { store.workHours.enabled }, set: { on in
                    var next = store.workHours
                    next.enabled = on
                    store.saveWorkHours(next)
                })) { EmptyView() }
                .toggleStyle(WegToggleStyle())
                .fixedSize()
                .accessibilityLabel(T("hours.enabled"))
            }
            .padding(.vertical, 10)
            WegRule()
            NavigationLink { PlacesView() } label: {
                HStack {
                    sentence(T("more.rule.places"), T("more.rule.places.link", store.places.count))
                    Spacer(minLength: 8)
                    WegIcon(kind: .arrowRight, size: 18).foregroundStyle(W.fg)
                }
            }
            .padding(.vertical, 10)
            WegRule()
            Toggle(isOn: $remindersOn) {
                sentence(T("more.rule.remind"), T("more.rule.remind.days", Rules.deadlineDays - Rules.reminderLeadDays))
            }
            .toggleStyle(WegToggleStyle())
            .onChange(of: remindersOn) { _, _ in
                Task { await DeadlineReminders.refresh(open: store.openTrips) }
            }
            .padding(.vertical, 10)
            WegRule()
            autoRule
            WegRule()
        }
    }

    // MARK: Automatische Fahrterkennung (Abo, Standard aus)

    private var autoRule: some View {
        VStack(alignment: .leading, spacing: 6) {
            Toggle(isOn: Binding(get: { tracker.isOn }, set: { on in switchAuto(on) })) {
                sentence(T("more.rule.auto"), T("more.rule.auto.part"))
            }
            .toggleStyle(WegToggleStyle())
            Text(autoStatus).weg(.note).foregroundStyle(W.mute)
                .fixedSize(horizontal: false, vertical: true)
            if tracker.enabled && core.purchases.hasAccess && (tracker.permission == .denied || tracker.permission == .whenInUse) {
                Button {
                    if let url = URL(string: UIApplication.openSettingsURLString) { openURL(url) }
                } label: {
                    Text(T("auto.settings")).weg(.noteStrong).underline().foregroundStyle(W.fg)
                }
                .buttonStyle(.plain)
            }
        }
        .padding(.vertical, 10)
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
        return (Text(before) + Text(part).bold().underline() + Text(after))
            .font(W.font(.body))
            .foregroundStyle(W.fg)
            .multilineTextAlignment(.leading)
            .frame(maxWidth: .infinity, alignment: .leading)
    }

    // MARK: Knöpfe und Stempel

    private var buttons: some View {
        VStack(alignment: .leading, spacing: 8) {
            FlowLayout(spacing: 8) {
                Menu {
                    Picker(selection: $language) {
                        ForEach(WegLanguage.codes, id: \.self) { Text(WegLanguage.name($0)).tag($0) }
                    } label: {
                        EmptyView()
                    }
                } label: {
                    smallFrame(T("more.language.value", WegLanguage.name(language)))
                }
                NavigationLink { VehiclesView() } label: {
                    smallFrame(T("more.vehicles.count", store.vehicles.count))
                }
                NavigationLink { WorkHoursView() } label: { smallFrame(T("more.hours")) }
                Button {
                    checkResult = store.chainProblem == nil ? T("more.check.ok", store.chain.entries.count) : T("error.chain")
                    Haptics.tick()
                } label: {
                    smallFrame(T("more.check"))
                }
                .buttonStyle(.plain)
            }
            if let checkResult { Text(checkResult).weg(.note).foregroundStyle(W.fg) }
        }
    }

    private func smallFrame(_ title: String) -> some View {
        Text(title)
            .weg(.bodyStrong)
            .foregroundStyle(W.fg)
            .padding(.horizontal, 10)
            .frame(minHeight: 40)
            .wegFrame()
    }

    private var stamp: some View {
        HStack(alignment: .top, spacing: 12) {
            WegIcon(kind: .lock, size: 20).foregroundStyle(W.fg)
            Text(T("more.local")).weg(.body).foregroundStyle(W.fg)
                .fixedSize(horizontal: false, vertical: true)
            Spacer(minLength: 0)
        }
        .padding(12)
        .wegFrame(fill: Color.clear, dashed: true)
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

/// Erste Einrichtung nach dem Fragebogen: Fahrzeug, Kennzeichen, Tachostand (A7). Danach direkt in den Eingang.
struct FirstSetupView: View {
    @Environment(LogbookStore.self) private var store
    let onContinue: () -> Void
    @State private var name = ""
    @State private var plate = ""
    @State private var odo: Double?

    var body: some View {
        NavigationStack {
            Form {
                Section {
                    Text(T("setup.intro")).weg(.body).foregroundStyle(W.fg)
                }
                Section(T("setup.vehicle")) {
                    TextField(T("vehicle.name"), text: $name)
                    TextField(T("vehicle.plate"), text: $plate).textInputAutocapitalization(.characters)
                    OdometerField(title: T("setup.odo"), value: $odo)
                }
                Section {
                    BlockButton(title: T("setup.go"), glyph: .arrowRight) { finish() }
                        .listRowBackground(Color.clear)
                } footer: {
                    Text(T("more.local"))
                }
            }
            .scrollContentBackground(.hidden)
            .wegScreen()
            .tint(W.ac)
            .navigationTitle(T("setup.title"))
            .onAppear {
                if let vehicle = store.activeVehicle {
                    name = vehicle.name
                    plate = vehicle.plate
                }
            }
        }
    }

    private func finish() {
        var vehicle = store.activeVehicle ?? Vehicle(name: "", plate: "")
        vehicle.name = name.trimmed.isEmpty ? T("vehicle.default") : name.trimmed
        vehicle.plate = plate.trimmed
        store.saveVehicle(vehicle)
        store.selectVehicle(vehicle.id)
        if let odo { store.addReading(OdometerReading(vehicleID: vehicle.id, time: Date().timeIntervalSince1970, value: odo)) }
        onContinue()
    }
}
