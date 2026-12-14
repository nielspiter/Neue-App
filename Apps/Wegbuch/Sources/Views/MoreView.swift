import SwiftUI
import PhotoCore

/// „Mehr“ (Entwurf Mehr A1): Fahrzeuge, Orte, Arbeitszeiten, Erinnerung, Sprache, Buch prüfen; darunter das Profil des Kerns
/// (Abo, Datenschutz, Hilfe, Rechtliches, Alle Daten löschen).
struct MoreView: View {
    @Environment(LogbookStore.self) private var store
    @AppStorage("wb.remindersOn") private var remindersOn = true
    @AppStorage(AppLanguage.key) private var language = ""
    @State private var checkResult: String?

    var body: some View {
        NavigationStack {
            CoreSettingsView(appSectionFirst: true, onDeleteAllData: { store.deleteAll() }) {
                Section {
                    NavigationLink { VehiclesView() } label: {
                        KeyValueRow(T("more.vehicles"), value: "\(store.vehicles.count)", systemImage: "car")
                    }
                    NavigationLink { PlacesView() } label: {
                        KeyValueRow(T("more.places"), value: "\(store.places.count)", systemImage: "mappin.and.ellipse")
                    }
                    NavigationLink { WorkHoursView() } label: {
                        KeyValueRow(T("more.hours"), value: hoursText, systemImage: "clock")
                    }
                    Toggle(isOn: $remindersOn) {
                        Label(T("more.reminders"), systemImage: "bell")
                    }
                    .onChange(of: remindersOn) { _, _ in
                        Task { await DeadlineReminders.refresh(open: store.openTrips) }
                    }
                    Picker(selection: $language) {
                        ForEach(AppLanguage.codes, id: \.self) { Text(AppLanguage.name($0)).tag($0) }
                    } label: {
                        Label(T("more.language"), systemImage: "globe")
                    }
                    Button {
                        checkResult = store.chainProblem == nil ? T("more.check.ok", store.chain.entries.count) : T("error.chain")
                    } label: {
                        Label(T("more.check"), systemImage: "checkmark.seal")
                    }
                    if let checkResult { Text(checkResult).font(.footnote).foregroundStyle(Palette.muted) }
                } header: {
                    Text(T("more.title"))
                } footer: {
                    Text(T("more.local"))
                }
            }
            .navigationTitle(T("tab.more"))
        }
    }

    private var hoursText: String {
        let h = store.workHours
        return h.enabled ? "\(h.startHour)–\(h.endHour)" : T("more.hours.off")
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
                            Text(vehicle.name).textRole(.bodyStrong)
                            if !vehicle.plate.isEmpty { Text(vehicle.plate).font(.caption).foregroundStyle(Palette.muted) }
                        }
                        Spacer()
                        if vehicle.id == store.activeVehicleID { Image(systemName: "checkmark").foregroundStyle(Palette.accent) }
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
            Button { editing = Vehicle(name: "", plate: "") } label: { Label(T("vehicle.add"), systemImage: "plus") }
        }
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
                Text(T("places.empty")).foregroundStyle(Palette.muted)
            }
            ForEach(store.places) { place in
                Button { editing = place } label: {
                    VStack(alignment: .leading) {
                        Text(place.name).textRole(.bodyStrong)
                        Text([place.address, place.purpose.map { T($0.titleKey) } ?? ""].filter { !$0.isEmpty }.joined(separator: " · "))
                            .font(.caption).foregroundStyle(Palette.muted)
                    }
                }
                .buttonStyle(.plain)
                .swipeActions { Button(T("common.remove"), role: .destructive) { store.removePlace(place.id) } }
            }
            Button { editing = Place(name: "", address: "") } label: { Label(T("places.add"), systemImage: "plus") }
        }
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
                Text(T("places.hint")).font(.footnote).foregroundStyle(Palette.muted)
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
            Text(T("hours.hint")).font(.footnote).foregroundStyle(Palette.muted)
        }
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
                    Text(T("setup.intro")).textRole(.body)
                }
                Section(T("setup.vehicle")) {
                    TextField(T("vehicle.name"), text: $name)
                    TextField(T("vehicle.plate"), text: $plate).textInputAutocapitalization(.characters)
                    OdometerField(title: T("setup.odo"), value: $odo)
                }
                Section {
                    BlockButton(title: T("setup.go"), systemImage: "arrow.right") { finish() }
                        .listRowBackground(Color.clear)
                } footer: {
                    Text(T("more.local"))
                }
            }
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
