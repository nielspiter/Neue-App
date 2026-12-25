import SwiftUI
import SwiftData
import PhotosUI
import PhotoCore

/// Ort für neue Einträge: übergeben (Sitz, langer Druck, Kartenmitte), sonst eigener Standort, sonst Mitte des ersten Reviers.
/// Prüfung 22.12. (P2): kein erfundener Beispiel-Ort mehr – ohne Ort muss man ihn auf der Karte wählen.
@MainActor
func startCoord(_ given: Coord?, location: LocationProvider, reviere: [Revier]) -> Coord? {
    given ?? location.last ?? reviere.first?.center
}

extension ModelContext {
    /// Löscht erst, wenn das Blatt zu ist: Solange es noch gezeichnet wird, liest es den Eintrag – bei einem schon gelöschten stürzt SwiftData ab.
    @MainActor
    func deleteAfterDismiss(_ model: some PersistentModel) {
        Task { @MainActor in
            try? await Task.sleep(for: .milliseconds(500))
            self.delete(model)
            try? self.save()
        }
    }
}

/// Ort-Zeile in Formularen: zeigt den Ort (Sitzname oder Koordinate) und öffnet die Kartenwahl.
struct PlaceRow: View {
    let text: String?
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            LabeledContent {
                Text(text ?? T("place.pick")).foregroundStyle(text == nil ? AppRecipe.bad : Color.readableSecondary)
            } label: {
                Label(T("form.place"), systemImage: "map").foregroundStyle(Color.primary)
            }
        }
        .accessibilityHint(T("place.pick"))
    }
}

/// Zeitpunkt eines Eintrags: nie in der Zukunft (höchstens bis Mitternacht heute).
func entryDates(calendar: Calendar = .current, now: Date = Date()) -> ClosedRange<Date> {
    let start = calendar.date(from: DateComponents(year: 1950, month: 1, day: 1)) ?? .distantPast
    let end = calendar.date(byAdding: .day, value: 1, to: calendar.startOfDay(for: now)) ?? now
    return start...end.addingTimeInterval(-1)
}

/// Wahlfelder für die Wildart; „Mehr …“ öffnet die ganze Liste.
struct SpeciesChips: View {
    let picked: Species?
    let onPick: (Species) -> Void
    let onMore: () -> Void

    private var other: Species? { picked.flatMap { Species.quick.contains($0) ? nil : $0 } }

    var body: some View {
        FlowLayout(spacing: 8) {
            ForEach(Species.quick) { s in
                SelectChip(title: s.title, selected: picked == s) { onPick(s) }
            }
            SelectChip(title: other?.title ?? T("form.more"), selected: other != nil, action: onMore)
        }
        .padding(.vertical, 4)
    }
}

/// Große Frage als Kopf des ersten Kastens.
private struct FormQuestion: View {
    let text: String

    var body: some View {
        Text(text)
            .font(JKFont.heading(28))
            .foregroundStyle(Color.primary)
            .textCase(nil)
            .fixedSize(horizontal: false, vertical: true)
            .padding(.bottom, 6)
            .accessibilityAddTraits(.isHeader)
    }
}

/// Knopfleiste am unteren Rand eines Formulars, auf festem Grund.
private struct SaveBar: View {
    let title: String
    let enabled: Bool
    /// Warum der Knopf gesperrt ist.
    let missing: String?
    let action: () -> Void

    var body: some View {
        VStack(spacing: 6) {
            if !enabled, let missing {
                Text(missing).font(JKFont.note).foregroundStyle(Color.readableSecondary)
            }
            Button(title, action: action)
                .buttonStyle(.jkPrimary)
                .disabled(!enabled)
        }
        .dynamicTypeSize(...DynamicTypeSize.accessibility1)
        .padding(.horizontal, PremiumMetrics.outer)
        .padding(.vertical, PremiumMetrics.tight)
        .jkFooter()
    }
}

/// Abschuss eintragen: alles auf einer Seite, Speichern unten immer sichtbar.
struct HarvestForm: View {
    let start: Coord?
    let facilityID: UUID?
    /// Gesetzt: vorhandenen Abschuss bearbeiten (Ort und Wind bleiben, wie sie waren).
    var editing: Harvest? = nil
    @Environment(\.dismiss) private var dismiss
    @Environment(\.modelContext) private var context
    @Environment(WindStore.self) private var wind
    @Environment(LocationProvider.self) private var location
    @Query(sort: \Facility.name) private var facilities: [Facility]
    @Query(sort: \Revier.created) private var reviere: [Revier]

    /// Nichts ist vorgewählt: Wildart muss man antippen, Geschlecht und Alter bleiben sonst ehrlich „offen“.
    @State private var species: Species?
    @State private var sex: Sex = .unknown
    @State private var age: AgeClass = .unknown
    @State private var weight = ""
    @State private var date = ScreenshotSupport.now
    @State private var seat: UUID?
    @State private var hunt: HuntType = .stand
    @State private var note = ""
    @State private var photoItem: PhotosPickerItem?
    @State private var photo: Data?
    @State private var photoImage: UIImage?
    @State private var photoFailed = false
    @State private var loadingPhoto = false
    @State private var showAll = false
    @State private var loaded = false
    @State private var showDetails = false
    @State private var picked: Coord?
    @State private var pickPlace = false
    @State private var confirmDelete = false
    /// Vom Formular selbst vorgeschlagener Sitz (Umkreis 150 m); ein anders gewählter Sitz bestimmt den Ort.
    @State private var autoSeat: UUID?
    @FocusState private var weightFocused: Bool

    /// Gewicht steht da, ist aber keine Zahl in vernünftiger Größe.
    private var weightInvalid: Bool { !weight.trimmingCharacters(in: .whitespaces).isEmpty && WeightInput.parse(weight) == nil }
    private var canSave: Bool { coord != nil && species != nil && !weightInvalid && !loadingPhoto }
    private var missing: String? {
        if species == nil { return T("form.missing.species") }
        if coord == nil { return T("place.pick") }
        return weightInvalid ? T("form.weight.invalid") : nil
    }

    var body: some View {
        NavigationStack {
            Form {
                speciesSection
                if let species { pieceSection(species) }
                weightSection
                detailSection
                photoSection
                Section { TextField(T("form.note"), text: $note, axis: .vertical) }
                if editing != nil {
                    Section { Button(T("form.delete.harvest"), role: .destructive) { confirmDelete = true } }
                }
            }
            .contentMargins(.top, 8, for: .scrollContent)
            .jkPage()
            .scrollDismissesKeyboard(.interactively)
            .navigationTitle(editing == nil ? T("entry.harvest") : T("form.edit.harvest"))
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) { Button(T("common.cancel")) { dismiss() } }
                ToolbarItemGroup(placement: .keyboard) {
                    Spacer()
                    if weightFocused { Button(T("common.done")) { weightFocused = false } }
                }
            }
            .safeAreaInset(edge: .bottom) {
                if !weightFocused {
                    SaveBar(title: editing == nil ? T("form.save.harvest") : T("form.update"), enabled: canSave, missing: missing, action: save)
                }
            }
            .sheet(isPresented: $showAll) { SpeciesPicker(selection: species) { pick($0) } }
            .sheet(isPresented: $pickPlace) { PlacePicker(start: coord) { picked = $0 } }
            .confirmationDialog(T("form.delete.named", titleText), isPresented: $confirmDelete, titleVisibility: .visible) {
                Button(T("common.delete"), role: .destructive, action: deleteEntry)
                Button(T("common.cancel"), role: .cancel) {}
            }
            .onChange(of: photoItem) { _, item in
                guard let item else { return }
                Task { await loadPhoto(item) }
            }
            .onAppear(perform: load)
        }
    }

    // MARK: Abschnitte

    private var titleText: String {
        guard let species else { return T("form.whichGame") }
        guard species.isHoofed, sex != .unknown || age != .unknown else { return species.title }
        let choice = GameName.choices(for: species).first { isSelected($0, species) }
        return choice?.title ?? GameName.name(species, sex, age)
    }

    /// Der weidmännische Name wächst oben mit jeder Wahl (Wildart, dann Stück).
    private var speciesSection: some View {
        Section {
            SpeciesChips(picked: species, onPick: pick) { showAll = true }
        } header: {
            FormQuestion(text: titleText)
        }
    }

    private func isSelected(_ c: GameName.Choice, _ species: Species) -> Bool {
        sex == c.sex && (age == c.age || !species.isHoofed)
    }

    private func pieceSection(_ species: Species) -> some View {
        Section(T("form.sexAge")) {
            FlowLayout(spacing: 8) {
                ForEach(GameName.choices(for: species)) { c in
                    SelectChip(title: c.title, selected: isSelected(c, species)) {
                        // Zweiter Tipp nimmt die Wahl zurück.
                        if species.isHoofed, isSelected(c, species) {
                            sex = .unknown
                            age = .unknown
                        } else {
                            sex = c.sex
                            age = c.age
                        }
                    }
                }
            }
            .padding(.vertical, 4)
        }
    }

    private var weightSection: some View {
        Section {
            LabeledContent(T("form.weight")) {
                HStack(spacing: 4) {
                    TextField("–", text: $weight)
                        .keyboardType(.decimalPad)
                        .multilineTextAlignment(.trailing)
                        .focused($weightFocused)
                        .foregroundStyle(weightInvalid ? AppRecipe.bad : Color.primary)
                        .accessibilityLabel(T("form.weight"))
                    Text("kg").foregroundStyle(Color.readableSecondary)
                }
                .monospacedDigit()
            }
        } footer: {
            if weightInvalid { Text(T("form.weight.invalid")).foregroundStyle(AppRecipe.bad) }
        }
    }

    /// Zeit, Sitz, Jagdart und Ort als eine antippbare Zusammenfassung (vorbelegt), aufgeklappt zum Ändern.
    private var detailSection: some View {
        Section {
            DisclosureGroup(isExpanded: $showDetails) {
                DatePicker(T("form.date"), selection: $date, in: entryDates())
                SeatPicker(seat: $seat, facilities: facilities)
                Picker(T("form.hunt"), selection: $hunt) {
                    ForEach(HuntType.allCases) { Text($0.title).tag($0) }
                }
                PlaceRow(text: placeText) { pickPlace = true }
            } label: {
                VStack(alignment: .leading, spacing: 2) {
                    Text(summary).font(JKFont.bodyStrong).fixedSize(horizontal: false, vertical: true)
                    if seatName == nil, let c = coord {
                        Text(c.text).font(JKFont.note).foregroundStyle(Color.readableSecondary)
                    }
                }
            }
            if coord == nil { PlaceRow(text: nil) { pickPlace = true } }
        }
    }

    private var summary: String {
        let place = seatName ?? (coord == nil ? T("place.missing") : T("form.place"))
        let time = Calendar.current.isDateInToday(date) ? T("form.todayAt", date.clock)
            : date.formatted(.dateTime.day().month(.abbreviated).hour().minute().locale(LanguageChoice.locale))
        return place + " · " + time
    }

    private var photoSection: some View {
        Section {
            if let photoImage {
                Image(uiImage: photoImage)
                    .resizable()
                    .scaledToFit()
                    .clipShape(RoundedRectangle(cornerRadius: 12, style: .continuous))
                    // Helle Fotos verlieren sonst auf dem hellen Grund ihren Rand.
                    .overlay(RoundedRectangle(cornerRadius: 12, style: .continuous).strokeBorder(AppRecipe.ink.opacity(0.18), lineWidth: 1))
                    .frame(maxWidth: .infinity, maxHeight: 280)
                    .accessibilityLabel(T("form.photo.label"))
            }
            PhotosPicker(selection: $photoItem, matching: .images) {
                HStack {
                    Label(photo == nil ? T("form.photo") : T("form.photo.change"), systemImage: "camera")
                    if loadingPhoto { Spacer(); ProgressView() }
                }
            }
            if photo != nil {
                Button(T("form.photo.remove"), role: .destructive) {
                    photo = nil
                    photoImage = nil
                    photoItem = nil
                }
            }
        } footer: {
            if photoFailed {
                Text(T("form.photo.failed")).foregroundStyle(AppRecipe.bad)
            } else {
                Text(T("form.photo.footer"))
            }
        }
    }

    // MARK: Laden und Sichern

    private func loadPhoto(_ item: PhotosPickerItem) async {
        loadingPhoto = true
        defer { loadingPhoto = false }
        let raw = try? await item.loadTransferable(type: Data.self)
        // Verkleinert und ohne Kameradaten: ein 48-Megapixel-Foto würde sonst jeden Eintrag um viele Megabyte vergrößern.
        guard let raw, let image = ImagePrep.downsampled(data: raw, maxSide: 2000), let jpeg = image.jpegData(compressionQuality: 0.8) else {
            photoFailed = true
            return
        }
        photoFailed = false
        photo = jpeg
        photoImage = image
    }

    private func load() {
        guard !loaded else { return }
        loaded = true
        guard let h = editing else {
            seat = facilityID ?? nearestSeat()?.id
            autoSeat = facilityID == nil ? seat : nil
            if ScreenshotSupport.open == "harvestFilled" {
                species = .reh
                sex = .male
                age = .adult
                weight = "17"
            }
            return
        }
        species = h.species
        sex = h.sex
        age = h.age
        weight = WeightInput.text(h.weightKg)
        date = h.date
        seat = h.facilityID
        hunt = h.hunt
        note = h.note
        photo = h.photo
        photoImage = h.photo.flatMap { ImagePrep.downsampled(data: $0, maxSide: 1200) }
    }

    private var coord: Coord? {
        if let picked { return picked }
        if let h = editing {
            // Beim Bearbeiten bleibt der Ort, außer man wählt einen anderen Sitz (nie still der eigene Standort).
            if let seat, seat != h.facilityID, let f = facilities.first(where: { $0.id == seat }) { return f.coord }
            return h.coord
        }
        // Ein im Formular gewählter Sitz bestimmt den Ort – auch wenn [+] einen Startpunkt mitgab.
        if let seat, let f = facilities.first(where: { $0.id == seat }), start == nil || seat != autoSeat || seat == facilityID { return f.coord }
        return startCoord(start, location: location, reviere: reviere)
    }

    /// Sitzname, wenn der Eintrag genau am Sitz liegt.
    private var seatName: String? {
        guard picked == nil, let id = seat, let f = facilities.first(where: { $0.id == id }), coord == f.coord else { return nil }
        return f.name
    }

    private var placeText: String? { seatName ?? coord?.text }

    private func pick(_ s: Species) {
        guard s != species else { return }
        species = s
        sex = .unknown
        age = .unknown
    }

    /// Nächster Sitz im Umkreis von 150 m wird vorgeschlagen (man sitzt meist darauf).
    private func nearestSeat() -> Facility? {
        guard let here = startCoord(start, location: location, reviere: reviere) else { return nil }
        return facilities.filter { $0.kind.isSeat && $0.coord.distance(to: here) < 150 }
            .min { $0.coord.distance(to: here) < $1.coord.distance(to: here) }
    }

    private func save() {
        guard let species else { return }
        guard let coord else { pickPlace = true; return }
        let h = editing ?? Harvest(species: species, sex: sex, age: age, date: date, at: coord)
        h.species = species
        h.sex = sex
        h.age = species.isHoofed ? age : .unknown
        h.date = date
        h.coord = coord
        h.weightKg = WeightInput.parse(weight)
        h.facilityID = seat
        h.revierID = reviere.first { Geo.contains($0.boundary, coord) }?.id
        h.hunt = hunt
        // Der Wind von jetzt gehört nur zu einem Abschuss von eben, nicht zu einem nachgetragenen.
        if editing == nil { h.wind = abs(date.timeIntervalSince(ScreenshotSupport.now)) <= 3 * 3600 ? wind.direction : nil }
        h.note = note
        h.photo = photo
        if editing == nil { context.insert(h) }
        try? context.save()
        dismiss()
    }

    private func deleteEntry() {
        guard let editing else { return }
        dismiss()
        context.deleteAfterDismiss(editing)
    }
}

/// Sitz-Auswahl in Formularen. Ein gelöschter Sitz erscheint als „keiner“, statt den Eintrag ungültig zu machen.
private struct SeatPicker: View {
    @Binding var seat: UUID?
    let facilities: [Facility]

    var body: some View {
        Picker(T("form.seat"), selection: Binding(get: { facilities.contains { $0.id == seat } ? seat : nil }, set: { seat = $0 })) {
            Text(T("form.none")).tag(UUID?.none)
            ForEach(facilities.filter { $0.kind.isSeat }) { f in Text(f.name).tag(Optional(f.id)) }
        }
    }
}

/// Sichtung eintragen oder ändern: Wildart, Anzahl, Uhrzeit, Sitz, Notiz.
struct SightingForm: View {
    let start: Coord?
    let facilityID: UUID?
    /// Gesetzt: vorhandene Sichtung bearbeiten.
    var editing: Sighting? = nil
    @Environment(\.dismiss) private var dismiss
    @Environment(\.modelContext) private var context
    @Environment(LocationProvider.self) private var location
    @Query(sort: \Facility.name) private var facilities: [Facility]
    @Query(sort: \Revier.created) private var reviere: [Revier]
    @State private var species: Species?
    @State private var count = 1
    @State private var date = ScreenshotSupport.now
    @State private var seat: UUID?
    @State private var note = ""
    @State private var showAll = false
    @State private var picked: Coord?
    @State private var pickPlace = false
    @State private var loaded = false
    @State private var confirmDelete = false

    var body: some View {
        NavigationStack {
            Form {
                Section {
                    SpeciesChips(picked: species, onPick: { species = $0 }) { showAll = true }
                } header: {
                    FormQuestion(text: species?.title ?? T("form.whichGame"))
                }
                Section {
                    Stepper(T("form.count", count), value: $count, in: 1...99)
                    DatePicker(T("form.date"), selection: $date, in: entryDates())
                    SeatPicker(seat: $seat, facilities: facilities)
                    PlaceRow(text: placeText) { pickPlace = true }
                    TextField(T("form.note"), text: $note, axis: .vertical)
                }
                if editing != nil {
                    Section { Button(T("form.delete.sighting"), role: .destructive) { confirmDelete = true } }
                }
            }
            .contentMargins(.top, 8, for: .scrollContent)
            .jkPage()
            .scrollDismissesKeyboard(.interactively)
            .navigationTitle(editing == nil ? T("entry.sighting") : T("form.edit.sighting"))
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) { Button(T("common.cancel")) { dismiss() } }
            }
            .safeAreaInset(edge: .bottom) {
                SaveBar(title: editing == nil ? T("form.save.sighting") : T("form.update"), enabled: coord != nil && species != nil,
                        missing: species == nil ? T("form.missing.species") : T("place.pick"), action: save)
            }
            .sheet(isPresented: $showAll) { SpeciesPicker(selection: species) { species = $0 } }
            .sheet(isPresented: $pickPlace) { PlacePicker(start: coord) { picked = $0 } }
            .confirmationDialog(T("form.delete.named", T("log.sighting.title", count, species?.title ?? T("entry.sighting"))), isPresented: $confirmDelete, titleVisibility: .visible) {
                Button(T("common.delete"), role: .destructive, action: deleteEntry)
                Button(T("common.cancel"), role: .cancel) {}
            }
            .onAppear(perform: load)
        }
    }

    private func load() {
        guard !loaded else { return }
        loaded = true
        guard let s = editing else { seat = facilityID; return }
        species = s.species
        count = s.count
        date = s.date
        seat = s.facilityID
        note = s.note
    }

    private var coord: Coord? {
        if let picked { return picked }
        if let s = editing {
            if let seat, seat != s.facilityID, let f = facilities.first(where: { $0.id == seat }) { return f.coord }
            return s.coord
        }
        if let seat, let f = facilities.first(where: { $0.id == seat }) { return f.coord }  // gewählter Sitz bestimmt den Ort
        return startCoord(start, location: location, reviere: reviere)
    }

    private var placeText: String? {
        if picked == nil, let id = seat, let f = facilities.first(where: { $0.id == id }), coord == f.coord { return f.name }
        return coord?.text
    }

    private func save() {
        guard let species else { return }
        guard let c = coord else { pickPlace = true; return }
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

    private func deleteEntry() {
        guard let editing else { return }
        dismiss()
        context.deleteAfterDismiss(editing)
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
    @State private var lastCheck = ScreenshotSupport.now
    @State private var confirmDelete = false
    @State private var picked: Coord?
    @State private var pickPlace = false
    @State private var loaded = false

    private var newCoord: Coord? { picked ?? startCoord(start, location: location, reviere: reviere) }
    private var hasName: Bool { !name.trimmingCharacters(in: .whitespaces).isEmpty }

    var body: some View {
        NavigationStack {
            Form {
                Section {
                    TextField(T("facility.name"), text: $name)
                    Picker(T("facility.kind"), selection: $kind) {
                        ForEach(FacilityKind.allCases) { Label($0.title, systemImage: $0.symbol).tag($0) }
                    }
                    if facility == nil { PlaceRow(text: newCoord?.text) { pickPlace = true } }
                }
                if kind.isSeat {
                    Section {
                        // Beim Antippen wird der Bogen außen an der Scheibe grün: aus diesen Richtungen ist der Wind gut.
                        WindRose(wind: nil, good: winds, isOn: { winds.contains($0) }) { d in
                            if let i = winds.firstIndex(of: d) { winds.remove(at: i) } else { winds.append(d) }
                        }
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 8)
                        .listRowInsets(EdgeInsets(top: 8, leading: 8, bottom: 8, trailing: 8))
                    } header: {
                        Text(T("facility.winds"))
                    } footer: {
                        Text(T("facility.winds.footer"))
                    }
                }
                Section {
                    Toggle(T("facility.checked"), isOn: $checked)
                    if checked { DatePicker(T("facility.lastCheck"), selection: $lastCheck, in: entryDates(), displayedComponents: .date) }
                    TextField(T("form.note"), text: $note, axis: .vertical)
                }
                if facility != nil {
                    Section {
                        Button(T("facility.delete"), role: .destructive) { confirmDelete = true }
                    }
                }
            }
            .jkPage()
            .scrollDismissesKeyboard(.interactively)
            .navigationTitle(facility == nil ? T("entry.facility") : T("facility.edit"))
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) { Button(T("common.cancel")) { dismiss() } }
            }
            .safeAreaInset(edge: .bottom) {
                SaveBar(title: facility == nil ? T("form.save.facility") : T("form.update"), enabled: hasName && (facility != nil || newCoord != nil),
                        missing: hasName ? T("place.pick") : T("form.missing.name"), action: save)
            }
            .confirmationDialog(T("form.delete.named", facility?.name ?? T("entry.facility")), isPresented: $confirmDelete, titleVisibility: .visible) {
                Button(T("common.delete"), role: .destructive) {
                    dismiss()
                    if let facility { context.deleteAfterDismiss(facility) }
                }
                Button(T("common.cancel"), role: .cancel) {}
            } message: {
                Text(T("facility.delete.note"))
            }
            .sheet(isPresented: $pickPlace) { PlacePicker(start: newCoord) { picked = $0 } }
            .onAppear(perform: load)
        }
    }

    private func load() {
        guard !loaded else { return }
        loaded = true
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
            guard let c = newCoord else { pickPlace = true; return }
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

/// Acht Windrichtungen zum Antippen; bei sehr großer Schrift zwei statt vier Spalten.
struct WindGrid: View {
    let isOn: (WindDir) -> Bool
    let action: (WindDir) -> Void
    @Environment(\.dynamicTypeSize) private var typeSize

    var body: some View {
        let columns = Array(repeating: GridItem(.flexible(), spacing: 8), count: typeSize.isAccessibilitySize ? 2 : 4)
        LazyVGrid(columns: columns, spacing: 8) {
            ForEach(WindDir.allCases) { d in
                SelectChip(title: d.title, selected: isOn(d), showsCheck: false, fills: true) { action(d) }
                    .accessibilityLabel(d.longTitle)
            }
        }
    }
}

/// Alle Wildarten zur Auswahl.
struct SpeciesPicker: View {
    let selection: Species?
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
                        Text(s.title).foregroundStyle(Color.primary)
                        Spacer()
                        if s == selection { Image(systemName: "checkmark").foregroundStyle(AppRecipe.ink) }
                    }
                }
                .accessibilityAddTraits(s == selection ? .isSelected : [])
            }
            .jkPage()
            .navigationTitle(T("form.species"))
            .navigationBarTitleDisplayMode(.inline)
            .toolbar { ToolbarItem(placement: .cancellationAction) { Button(T("common.cancel")) { dismiss() } } }
        }
    }
}
