import SwiftUI
import SwiftData
import PhotosUI
import PhotoCore

/// Ort für neue Einträge: übergeben, sonst eigener Standort, sonst Mitte des ersten Reviers, sonst Beispiel-Mitte.
@MainActor
func startCoord(_ given: Coord?, location: LocationProvider, reviere: [Revier]) -> Coord {
    given ?? location.last ?? reviere.first?.center ?? DemoData.center
}

/// Abschuss eintragen (Platz 1: Abschuss-B1): alles auf einer Seite, Speichern unten immer sichtbar.
struct HarvestForm: View {
    let start: Coord?
    let facilityID: UUID?
    /// Gesetzt: vorhandenen Abschuss bearbeiten (Ort und Wind bleiben, wie sie waren).
    var editing: Harvest? = nil
    @Environment(\.dismiss) private var dismiss
    @Environment(\.modelContext) private var context
    @Environment(WindStore.self) private var wind
    @Environment(LocationProvider.self) private var location
    @Environment(\.theme) private var theme
    @Query(sort: \Facility.name) private var facilities: [Facility]
    @Query(sort: \Revier.created) private var reviere: [Revier]

    @State private var species: Species = .reh
    @State private var sex: Sex = .male
    @State private var age: AgeClass = .yearling
    @State private var weight: Double = 0
    @State private var date = Date()
    @State private var seat: UUID?
    @State private var hunt: HuntType = .stand
    @State private var note = ""
    @State private var photoItem: PhotosPickerItem?
    @State private var photo: Data?
    @State private var showAll = false
    @State private var loaded = false
    @State private var showDetails = false

    var body: some View {
        NavigationStack {
            Form {
                // Runde 3, Nr. 2: der weidmännische Name groß oben – er wächst mit jeder Wahl (Wildart, Geschlecht, Alter).
                Section {
                    VStack(alignment: .leading, spacing: 2) {
                        Text(GameName.choices(for: species).first { $0.sex == sex && ($0.age == age || !species.isHoofed) }?.title
                             ?? GameName.name(species, sex, age)).font(JKFont.display(34)).lineLimit(2).minimumScaleFactor(0.7)
                    }
                    .padding(.vertical, 4)
                    .listRowBackground(Color.clear)
                    .accessibilityElement(children: .combine)
                }
                Section(T("form.species")) {
                    FlowLayout(spacing: 8) {
                        ForEach(Species.quick) { s in
                            SelectChip(title: s.title, selected: species == s) { pick(s) }
                        }
                        SelectChip(title: Species.quick.contains(species) ? T("form.more") : species.title,
                                   selected: !Species.quick.contains(species)) { showAll = true }
                    }
                    .padding(.vertical, 4)
                }
                // Runde 4, Nr. 1: Geschlecht und Alter in einem Schritt – große Wahlfelder mit dem weidmännischen Namen statt zwei Umschaltern.
                Section(T("form.sexAge")) {
                    FlowLayout(spacing: 8) {
                        ForEach(GameName.choices(for: species)) { c in
                            SelectChip(title: c.title, selected: sex == c.sex && (age == c.age || !species.isHoofed)) {
                                sex = c.sex
                                if species.isHoofed { age = c.age }
                            }
                        }
                    }
                    .padding(.vertical, 4)
                }
                Section {
                    Stepper(value: $weight, in: 0...250, step: 0.5) {
                        HStack {
                            Text(T("form.weight"))
                            Spacer()
                            Text(weight > 0 ? T("form.kg", weight.oneDecimal) : T("form.optional")).foregroundStyle(.secondary)
                        }
                    }
                }
                // Runde 4, Nr. 1: Zeit, Sitz, Jagdart und Ort als EINE antippbare Zusammenfassung (vorbelegt), aufgeklappt zum Ändern.
                Section {
                    DisclosureGroup(isExpanded: $showDetails) {
                        DatePicker(T("form.date"), selection: $date)
                        Picker(T("form.seat"), selection: $seat) {
                            Text(T("form.none")).tag(UUID?.none)
                            ForEach(facilities.filter { $0.kind.isSeat }) { f in Text(f.name).tag(Optional(f.id)) }
                        }
                        Picker(T("form.hunt"), selection: $hunt) {
                            ForEach(HuntType.allCases) { Text($0.title).tag($0) }
                        }
                        LabeledContent(T("form.place"), value: placeText)
                    } label: {
                        Text([Calendar.current.isDateInToday(date) ? date.clock
                              : date.formatted(.dateTime.day().month(.abbreviated).hour().minute().locale(LanguageChoice.locale)),
                              placeText, hunt.title].joined(separator: " · "))
                            .jkRole(.bodyStrong).lineLimit(2)
                    }
                } footer: {
                    Text(T("form.place.footer"))
                }
                Section {
                    PhotosPicker(selection: $photoItem, matching: .images) {
                        Label(photo == nil ? T("form.photo") : T("form.photo.change"), systemImage: "camera")
                    }
                    TextField(T("form.note"), text: $note, axis: .vertical)
                } footer: {
                    Text(T("form.photo.footer"))
                }
            }
            .navigationTitle(editing == nil ? T("entry.harvest") : T("form.edit.harvest"))
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) { Button(T("common.cancel")) { dismiss() } }
            }
            .safeAreaInset(edge: .bottom) {
                Button(action: save) { Text(editing == nil ? T("form.save.harvest") : T("form.update")).frame(maxWidth: .infinity) }
                    .buttonStyle(.primary)
                    .padding(.horizontal, PremiumMetrics.outer)
                    .padding(.vertical, PremiumMetrics.tight)
                    .background(.bar)
            }
            .sheet(isPresented: $showAll) { SpeciesPicker(selection: Binding(get: { species }, set: { pick($0) })) }
            .onChange(of: photoItem) { _, item in
                Task { photo = try? await item?.loadTransferable(type: Data.self) }
            }
            .onAppear(perform: load)
        }
    }

    private func load() {
        guard !loaded else { return }
        loaded = true
        guard let h = editing else {
            seat = facilityID ?? nearestSeat()?.id
            return
        }
        species = h.species
        sex = h.sex
        age = h.age
        weight = h.weightKg ?? 0
        date = h.date
        seat = h.facilityID
        hunt = h.hunt
        note = h.note
        photo = h.photo
    }

    private var coord: Coord {
        if let h = editing, seat == h.facilityID { return h.coord }
        if let seat, let f = facilities.first(where: { $0.id == seat }), start == nil { return f.coord }
        return startCoord(start, location: location, reviere: reviere)
    }

    private var placeText: String {
        let name = seat.flatMap { id in facilities.first { $0.id == id }?.name }
        return name ?? String(format: "%.4f° N · %.4f° O", coord.lat, coord.lon)
    }

    private func pick(_ s: Species) {
        species = s
        if !s.isHoofed { age = .unknown }
        else if age == .unknown { age = .adult }
    }

    /// Nächster Sitz im Umkreis von 150 m wird vorgeschlagen (man sitzt meist darauf).
    private func nearestSeat() -> Facility? {
        let here = startCoord(start, location: location, reviere: reviere)
        return facilities.filter { $0.kind.isSeat && $0.coord.distance(to: here) < 150 }
            .min { $0.coord.distance(to: here) < $1.coord.distance(to: here) }
    }

    private func save() {
        let h = editing ?? Harvest(species: species, sex: sex, age: age, date: date, at: coord)
        h.species = species
        h.sex = sex
        h.age = age
        h.date = date
        h.coord = coord
        h.weightKg = weight > 0 ? weight : nil
        h.facilityID = seat
        h.revierID = reviere.first { Geo.contains($0.boundary, coord) }?.id
        h.hunt = hunt
        if editing == nil { h.wind = wind.direction }
        h.note = note
        h.photo = photo
        if editing == nil { context.insert(h) }
        try? context.save()
        dismiss()
    }
}

/// Sichtung: Wildart, Anzahl, Uhrzeit, Sitz, Notiz.
struct SightingForm: View {
    let start: Coord?
    let facilityID: UUID?
    @Environment(\.dismiss) private var dismiss
    @Environment(\.modelContext) private var context
    @Environment(LocationProvider.self) private var location
    @Query(sort: \Facility.name) private var facilities: [Facility]
    @Query(sort: \Revier.created) private var reviere: [Revier]
    @State private var species: Species = .reh
    @State private var count = 1
    @State private var date = Date()
    @State private var seat: UUID?
    @State private var note = ""
    @State private var showAll = false

    var body: some View {
        NavigationStack {
            Form {
                Section(T("form.species")) {
                    FlowLayout(spacing: 8) {
                        ForEach(Species.quick) { s in SelectChip(title: s.title, selected: species == s) { species = s } }
                        SelectChip(title: Species.quick.contains(species) ? T("form.more") : species.title,
                                   selected: !Species.quick.contains(species)) { showAll = true }
                    }
                    .padding(.vertical, 4)
                }
                Section {
                    Stepper(T("form.count", count), value: $count, in: 1...99)
                    DatePicker(T("form.date"), selection: $date)
                    Picker(T("form.seat"), selection: $seat) {
                        Text(T("form.none")).tag(UUID?.none)
                        ForEach(facilities.filter { $0.kind.isSeat }) { f in Text(f.name).tag(Optional(f.id)) }
                    }
                    TextField(T("form.note"), text: $note, axis: .vertical)
                }
            }
            .navigationTitle(T("entry.sighting"))
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) { Button(T("common.cancel")) { dismiss() } }
                ToolbarItem(placement: .confirmationAction) { Button(T("common.save"), action: save) }
            }
            .sheet(isPresented: $showAll) { SpeciesPicker(selection: $species) }
            .onAppear { seat = facilityID }
        }
    }

    private func save() {
        var c = startCoord(start, location: location, reviere: reviere)
        if start == nil, let seat, let f = facilities.first(where: { $0.id == seat }) { c = f.coord }
        let s = Sighting(species: species, count: count, date: date, at: c)
        s.facilityID = seat
        s.revierID = reviere.first { Geo.contains($0.boundary, c) }?.id
        s.note = note
        context.insert(s)
        try? context.save()
        dismiss()
    }
}

/// Einrichtung anlegen oder bearbeiten: Name, Art, gute Windrichtungen, Notiz, letzte Kontrolle.
struct FacilityForm: View {
    let facility: Facility?
    let start: Coord?
    @Environment(\.dismiss) private var dismiss
    @Environment(\.modelContext) private var context
    @Environment(LocationProvider.self) private var location
    @Query(sort: \Revier.created) private var reviere: [Revier]
    @State private var name = ""
    @State private var kind: FacilityKind = .highSeat
    @State private var winds: [WindDir] = []
    @State private var note = ""
    @State private var checked = false
    @State private var lastCheck = Date()
    @State private var confirmDelete = false

    var body: some View {
        NavigationStack {
            Form {
                Section {
                    TextField(T("facility.name"), text: $name)
                    Picker(T("facility.kind"), selection: $kind) {
                        ForEach(FacilityKind.allCases) { Label($0.title, systemImage: $0.symbol).tag($0) }
                    }
                }
                if kind.isSeat {
                    Section {
                        LazyVGrid(columns: Array(repeating: GridItem(.flexible(), spacing: 8), count: 4), spacing: 8) {
                            ForEach(WindDir.allCases) { d in
                                SelectChip(title: d.title, selected: winds.contains(d)) {
                                    if let i = winds.firstIndex(of: d) { winds.remove(at: i) } else { winds.append(d) }
                                }
                            }
                        }
                        .padding(.vertical, 4)
                    } header: {
                        Text(T("facility.winds"))
                    } footer: {
                        Text(T("facility.winds.footer"))
                    }
                }
                Section {
                    Toggle(T("facility.checked"), isOn: $checked)
                    if checked { DatePicker(T("facility.lastCheck"), selection: $lastCheck, displayedComponents: .date) }
                    TextField(T("form.note"), text: $note, axis: .vertical)
                }
                if facility != nil {
                    Section {
                        Button(T("common.delete"), role: .destructive) { confirmDelete = true }
                    }
                }
            }
            .navigationTitle(facility == nil ? T("entry.facility") : T("facility.edit"))
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) { Button(T("common.cancel")) { dismiss() } }
                ToolbarItem(placement: .confirmationAction) {
                    Button(T("common.save"), action: save).disabled(name.trimmingCharacters(in: .whitespaces).isEmpty)
                }
            }
            .confirmationDialog(T("facility.delete.q"), isPresented: $confirmDelete, titleVisibility: .visible) {
                Button(T("common.delete"), role: .destructive) {
                    if let facility { context.delete(facility) }
                    try? context.save()
                    dismiss()
                }
            }
            .onAppear(perform: load)
        }
    }

    private func load() {
        guard let f = facility else { return }
        name = f.name
        kind = f.kind
        winds = f.goodWinds
        note = f.note
        if let d = f.lastCheck { checked = true; lastCheck = d }
    }

    private func save() {
        let trimmed = name.trimmingCharacters(in: .whitespaces)
        if let f = facility {
            f.name = trimmed
            f.kind = kind
            f.goodWinds = kind.isSeat ? winds : []
            f.note = note
            f.lastCheck = checked ? lastCheck : nil
        } else {
            let c = startCoord(start, location: location, reviere: reviere)
            let f = Facility(name: trimmed, kind: kind, at: c, goodWinds: kind.isSeat ? winds : [],
                             revierID: reviere.first { Geo.contains($0.boundary, c) }?.id)
            f.note = note
            f.lastCheck = checked ? lastCheck : nil
            context.insert(f)
        }
        try? context.save()
        dismiss()
    }
}

/// Alle Wildarten zur Auswahl.
struct SpeciesPicker: View {
    @Binding var selection: Species
    @Environment(\.dismiss) private var dismiss

    var body: some View {
        NavigationStack {
            List(Species.allCases) { s in
                Button {
                    selection = s
                    dismiss()
                } label: {
                    HStack {
                        Text(s.title).foregroundStyle(.primary)
                        Spacer()
                        if s == selection { Image(systemName: "checkmark").foregroundStyle(AppRecipe.ink) }
                    }
                }
            }
            .navigationTitle(T("form.species"))
            .navigationBarTitleDisplayMode(.inline)
        }
    }
}
