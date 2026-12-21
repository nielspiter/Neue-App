import SwiftUI
import SwiftData
import PhotosUI
import PhotoCore

/// Welche Frage ein Formular gerade stellt: immer nur eine.
private enum EntryStep { case species, piece }

/// Abschuss eintragen: erst Wildart, dann Geschlecht und Alter, danach der Rest auf einer Seite mit vorbelegtem Sitz, Ort und Zeit.
struct HarvestForm: View {
    let start: Coord?
    let facilityID: UUID?
    /// Gesetzt: vorhandenen Abschuss bearbeiten (Ort und Wind bleiben, wie sie waren).
    var editing: Harvest? = nil
    @Environment(\.dismiss) private var dismiss
    @Environment(\.modelContext) private var context
    @Environment(\.now) private var now
    @Environment(WindStore.self) private var wind
    @Environment(SitPlan.self) private var plan
    @Environment(LocationProvider.self) private var location
    @Environment(MapFocus.self) private var focus
    @Query(sort: \Facility.name) private var facilities: [Facility]
    @Query(sort: \Revier.created) private var reviere: [Revier]

    @State private var species: Species?
    @State private var piece: GameName.Choice?
    /// Beantwortete Frage noch einmal öffnen.
    @State private var again: EntryStep?
    @State private var weight: Double = 0
    @State private var date = AppClock.now
    @State private var seat: UUID?
    @State private var hunt: HuntType = .stand
    @State private var note = ""
    @State private var picked: Coord?
    @State private var photoItem: PhotosPickerItem?
    @State private var photo: Data?
    @State private var showAll = false
    @State private var loaded = false

    private var step: EntryStep? { species == nil ? .species : (again ?? (piece == nil ? .piece : nil)) }

    var body: some View {
        NavigationStack {
            Form {
                if let species {
                    // Runde 3, Nr. 2: der weidmännische Name groß oben – er wächst mit jeder Wahl.
                    Section {
                        Text(piece.map { species.isHoofed ? $0.title : species.title } ?? species.title)
                            .font(JKFont.display(34)).lineLimit(2).minimumScaleFactor(0.7)
                            .listRowBackground(Color.clear)
                    }
                }
                if step == .species {
                    Section(T("form.species")) {
                        SpeciesChips(selection: species, onMore: { showAll = true }, onPick: pick)
                    }
                } else if step == .piece, let species {
                    Section(species.isHoofed ? T("form.sexAge") : T("form.sex")) {
                        FlowLayout(spacing: 8) {
                            ForEach(GameName.choices(for: species)) { c in
                                SelectChip(title: c.title, selected: piece == c) {
                                    piece = c
                                    again = nil
                                }
                            }
                        }
                        .padding(.vertical, 4)
                    }
                }
                if let species, step != .species {
                    Section {
                        AnsweredRow(title: T("form.species"), value: species.title) { again = .species }
                        if step == nil, let piece {
                            AnsweredRow(title: species.isHoofed ? T("form.sexAge") : T("form.sex"), value: piece.title) { again = .piece }
                        }
                    }
                }
                if step == nil { details }
            }
            .navigationTitle(editing == nil ? T("entry.harvest") : T("form.edit.harvest"))
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) { Button(T("common.cancel")) { dismiss() } }
            }
            .safeAreaInset(edge: .bottom) {
                if step == nil {
                    Button(action: save) { Text(editing == nil ? T("form.save.harvest") : T("form.update")).frame(maxWidth: .infinity) }
                        .buttonStyle(.primary)
                        .disabled(place == nil)
                        .opacity(place == nil ? 0.4 : 1)
                        .padding(.horizontal, PremiumMetrics.outer)
                        .padding(.vertical, PremiumMetrics.tight)
                        .background(.bar)
                }
            }
            .sheet(isPresented: $showAll) { SpeciesPicker(selected: species, onPick: pick) }
            .onChange(of: photoItem) { _, item in
                Task { photo = try? await item?.loadTransferable(type: Data.self) }
            }
            .onAppear(perform: load)
        }
    }

    @ViewBuilder private var details: some View {
        Section {
            PlaceRow(place: place, picked: $picked)
            Picker(T("form.seat"), selection: $seat) {
                Text(T("form.none")).tag(UUID?.none)
                ForEach(facilities.filter { $0.kind.isSeat || $0.id == seat }) { f in Text(f.name).tag(Optional(f.id)) }
            }
            DatePicker(T("form.date"), selection: $date)
            Picker(T("form.hunt"), selection: $hunt) {
                ForEach(HuntType.allCases) { Text($0.title).tag($0) }
            }
        } footer: {
            Text(place == nil ? T("place.missing") : T("form.place.footer"))
        }
        Section {
            Stepper(value: $weight, in: 0...250, step: 0.5) {
                HStack {
                    Text(T("form.weight"))
                    Spacer()
                    Text(weight > 0 ? T("form.kg", weight.oneDecimal) : T("form.optional")).foregroundStyle(.secondary)
                }
            }
            PhotosPicker(selection: $photoItem, matching: .images) {
                Label(photo == nil ? T("form.photo") : T("form.photo.change"), systemImage: "camera")
            }
            TextField(T("form.note"), text: $note, axis: .vertical)
        } footer: {
            Text(T("form.photo.footer"))
        }
    }

    private func load() {
        guard !loaded else { return }
        loaded = true
        guard let h = editing else {
            species = ScreenshotSupport.species
            if ScreenshotSupport.piece, let species { piece = GameName.choices(for: species).first { $0.age == .yearling } }
            seat = facilityID ?? plannedSeat ?? nearestSeat()?.id
            return
        }
        species = h.species
        let known = GameName.choices(for: h.species).first { $0.sex == h.sex && ($0.age == h.age || !h.species.isHoofed) }
        piece = .init(sex: h.sex, age: h.age, title: known?.title ?? h.displayName)
        weight = h.weightKg ?? 0
        date = h.date
        seat = h.facilityID
        hunt = h.hunt
        note = h.note
        photo = h.photo
    }

    /// „Hier ansitzen“ heute gewählt; ein auf der Karte gedrückter Ort geht vor.
    private var plannedSeat: UUID? { start == nil ? plan.seatID.flatMap { id in facilities.contains { $0.id == id } ? id : nil } : nil }

    private var place: EntryPlace? { place(seat: seat) }

    private func place(seat: UUID?) -> EntryPlace? {
        EntryPlace.resolve(
            picked: picked,
            stored: editing.flatMap { seat == nil || seat == $0.facilityID ? $0.coord : nil },
            // Auf der Karte gedrückt und nur ein naher Sitz vorgeschlagen: Der gedrückte Ort bleibt.
            seat: facilityID != nil || start == nil ? seat.flatMap { id in facilities.first { $0.id == id }?.coord } : nil,
            pressed: start, here: location.last, mapCenter: focus.usable, boundaries: reviere.map(\.boundary)
        )
    }

    private func pick(_ s: Species) {
        if species != s { piece = nil }
        species = s
        again = nil
    }

    /// Nächster Sitz im Umkreis von 150 m wird vorgeschlagen (man sitzt meist darauf) – nicht bei geratener Kartenmitte.
    private func nearestSeat() -> Facility? {
        guard let here = place(seat: nil), here.source != .mapCenter else { return nil }
        return facilities.filter { $0.kind.isSeat && $0.coord.distance(to: here.coord) < 150 }
            .min { $0.coord.distance(to: here.coord) < $1.coord.distance(to: here.coord) }
    }

    private func save() {
        guard let species, let piece, let coord = place?.coord else { return }
        let h = editing ?? Harvest(species: species, sex: piece.sex, age: piece.age, date: date, at: coord)
        h.species = species
        h.sex = piece.sex
        h.age = piece.age
        h.date = date
        h.coord = coord
        h.weightKg = weight > 0 ? weight : nil
        h.facilityID = seat
        h.revierID = reviere.first { Geo.contains($0.boundary, coord) }?.id
        h.hunt = hunt
        // Nachgetragener Abschuss von einem anderen Tag: Der Wind von heute gehört nicht dazu.
        if editing == nil, Calendar.current.isDate(date, inSameDayAs: now) { h.wind = wind.direction }
        h.note = note
        h.photo = photo
        if editing == nil { context.insert(h) }
        try? context.save()
        dismiss()
    }
}

/// Wildart als Auswahlfelder, seltenere hinter „Mehr …“.
struct SpeciesChips: View {
    let selection: Species?
    let onMore: () -> Void
    let onPick: (Species) -> Void

    var body: some View {
        let rare = selection.flatMap { Species.quick.contains($0) ? nil : $0 }
        FlowLayout(spacing: 8) {
            ForEach(Species.quick) { s in
                SelectChip(title: s.title, selected: selection == s) { onPick(s) }
            }
            SelectChip(title: rare?.title ?? T("form.more"), selected: rare != nil, action: onMore)
        }
        .padding(.vertical, 4)
    }
}

/// Sichtung eintragen oder ändern: erst Wildart, dann Anzahl, Uhrzeit, Ort, Sitz, Notiz.
struct SightingForm: View {
    let start: Coord?
    let facilityID: UUID?
    var editing: Sighting? = nil
    @Environment(\.dismiss) private var dismiss
    @Environment(\.modelContext) private var context
    @Environment(SitPlan.self) private var plan
    @Environment(LocationProvider.self) private var location
    @Environment(MapFocus.self) private var focus
    @Query(sort: \Facility.name) private var facilities: [Facility]
    @Query(sort: \Revier.created) private var reviere: [Revier]
    @State private var species: Species?
    @State private var asking = false
    @State private var count = 1
    @State private var date = AppClock.now
    @State private var seat: UUID?
    @State private var note = ""
    @State private var picked: Coord?
    @State private var showAll = false
    @State private var loaded = false

    var body: some View {
        NavigationStack {
            Form {
                if let species, !asking {
                    Section { AnsweredRow(title: T("form.species"), value: species.title) { asking = true } }
                    Section {
                        Stepper(T("form.count", count), value: $count, in: 1...99)
                        DatePicker(T("form.date"), selection: $date)
                    }
                    Section {
                        PlaceRow(place: place, picked: $picked)
                        Picker(T("form.seat"), selection: $seat) {
                            Text(T("form.none")).tag(UUID?.none)
                            ForEach(facilities.filter { $0.kind.isSeat || $0.id == seat }) { f in Text(f.name).tag(Optional(f.id)) }
                        }
                        TextField(T("form.note"), text: $note, axis: .vertical)
                    } footer: {
                        Text(place == nil ? T("place.missing") : T("form.place.footer"))
                    }
                } else {
                    Section(T("form.species")) {
                        SpeciesChips(selection: species, onMore: { showAll = true }, onPick: pick)
                    }
                }
            }
            .navigationTitle(editing == nil ? T("entry.sighting") : T("form.edit.sighting"))
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) { Button(T("common.cancel")) { dismiss() } }
                ToolbarItem(placement: .confirmationAction) {
                    Button(T("common.save"), action: save).disabled(species == nil || asking || place == nil)
                }
            }
            .sheet(isPresented: $showAll) { SpeciesPicker(selected: species, onPick: pick) }
            .onAppear(perform: load)
        }
    }

    private func pick(_ s: Species) {
        species = s
        asking = false
    }

    private func load() {
        guard !loaded else { return }
        loaded = true
        guard let s = editing else {
            species = ScreenshotSupport.species
            seat = facilityID ?? (start == nil ? plan.seatID.flatMap { id in facilities.contains { $0.id == id } ? id : nil } : nil)
            return
        }
        species = s.species
        count = s.count
        date = s.date
        seat = s.facilityID
        note = s.note
    }

    private var place: EntryPlace? {
        EntryPlace.resolve(
            picked: picked,
            stored: editing.flatMap { seat == nil || seat == $0.facilityID ? $0.coord : nil },
            seat: facilityID != nil || start == nil ? seat.flatMap { id in facilities.first { $0.id == id }?.coord } : nil,
            pressed: start, here: location.last, mapCenter: focus.usable, boundaries: reviere.map(\.boundary)
        )
    }

    private func save() {
        guard let species, let c = place?.coord else { return }
        let s = editing ?? Sighting(species: species, count: count, date: date, at: c)
        s.species = species
        s.count = count
        s.date = date
        s.coord = c
        s.facilityID = seat
        s.revierID = reviere.first { Geo.contains($0.boundary, c) }?.id
        s.note = note
        if editing == nil { context.insert(s) }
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
    @Environment(MapFocus.self) private var focus
    @Query(sort: \Revier.created) private var reviere: [Revier]
    @State private var picked: Coord?
    @State private var name = ""
    @State private var kind: FacilityKind = .highSeat
    @State private var winds: [WindDir] = []
    @State private var note = ""
    @State private var checked = false
    @State private var lastCheck = AppClock.now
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
                    PlaceRow(place: place, picked: $picked)
                } footer: {
                    if place == nil { Text(T("place.missing")) }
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
                    Button(T("common.save"), action: save).disabled(name.trimmingCharacters(in: .whitespaces).isEmpty || place == nil)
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

    private var place: EntryPlace? {
        EntryPlace.resolve(picked: picked, stored: facility?.coord, pressed: start, here: location.last,
                           mapCenter: focus.usable, boundaries: reviere.map(\.boundary))
    }

    private func save() {
        guard let c = place?.coord else { return }
        let trimmed = name.trimmingCharacters(in: .whitespaces)
        if let f = facility {
            f.name = trimmed
            f.kind = kind
            f.goodWinds = kind.isSeat ? winds : []
            f.note = note
            f.lastCheck = checked ? lastCheck : nil
            if picked != nil {
                f.coord = c
                f.revierID = reviere.first { Geo.contains($0.boundary, c) }?.id ?? f.revierID
            }
        } else {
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
    let selected: Species?
    let onPick: (Species) -> Void
    @Environment(\.dismiss) private var dismiss

    var body: some View {
        NavigationStack {
            List(Species.allCases) { s in
                Button {
                    onPick(s)
                    dismiss()
                } label: {
                    HStack {
                        Text(s.title).foregroundStyle(.primary)
                        Spacer()
                        if s == selected { Image(systemName: "checkmark").foregroundStyle(AppRecipe.ink) }
                    }
                }
            }
            .navigationTitle(T("form.species"))
            .navigationBarTitleDisplayMode(.inline)
        }
    }
}
