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

/// Zeitpunkt eines Eintrags: nie in der Zukunft (höchstens bis Mitternacht heute).
func entryDates(calendar: Calendar = .current, now: Date = ScreenshotSupport.now) -> ClosedRange<Date> {
    let start = calendar.date(from: DateComponents(year: 1950, month: 1, day: 1)) ?? .distantPast
    let end = calendar.date(byAdding: .day, value: 1, to: calendar.startOfDay(for: now)) ?? now
    return start...end.addingTimeInterval(-1)
}

/// Wildart wählen: Kacheln mit Tierzeichen für die drei zuletzt genutzten Arten, „Mehr …“ öffnet die ganze Liste.
struct SpeciesTiles: View {
    let quick: [Species]
    let picked: Species?
    let onPick: (Species) -> Void
    let onMore: () -> Void
    @Environment(\.dynamicTypeSize) private var typeSize

    var body: some View {
        let columns = Array(repeating: GridItem(.flexible(), spacing: 6), count: typeSize.isAccessibilitySize ? 2 : 4)
        LazyVGrid(columns: columns, spacing: 6) {
            ForEach(Species.tiles(quick: quick, picked: picked)) { s in
                tile(s, title: s.title, isOn: s == picked) { onPick(s) }
            }
            tile(nil, title: T("form.more"), isOn: false, action: onMore)
        }
    }

    private func tile(_ species: Species?, title: String, isOn: Bool, action: @escaping () -> Void) -> some View {
        Button { Haptics.tick(); action() } label: {
            VStack(spacing: 5) {
                GameIcon(species: species)
                Text(title).jk(13, isOn ? .semibold : .medium).lineLimit(1).minimumScaleFactor(0.7)
            }
            .foregroundStyle(isOn ? AppRecipe.onInk : AppRecipe.ink)
            .padding(.horizontal, 5)
            .frame(maxWidth: .infinity, minHeight: 74)
            .background(isOn ? AppRecipe.ink : AppRecipe.soft, in: RoundedRectangle(cornerRadius: 18, style: .continuous))
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .accessibilityLabel(title)
        .accessibilityAddTraits(isOn ? .isSelected : [])
    }
}

/// Grundgerüst aller Formulare: Kopf wie auf allen Seiten (Titel links, rundes Kreuz rechts), unten fest der Hauptknopf mit dem Grund, solange etwas fehlt.
/// Bei sehr großer Schrift rollt der Knopf mit.
private struct FormPage<Title: View, Content: View>: View {
    let save: String
    let enabled: Bool
    /// Warum der Knopf gesperrt ist.
    let missing: String?
    /// Gesetzt, solange die Zifferntastatur offen ist: „Fertig“ über den Tasten statt des Hauptknopfs.
    var endTyping: (() -> Void)?
    let onSave: () -> Void
    @ViewBuilder var title: Title
    @ViewBuilder var content: Content
    @Environment(\.dismiss) private var dismiss
    @Environment(\.dynamicTypeSize) private var typeSize
    @State private var edge = FooterEdge()

    var body: some View {
        let big = typeSize.isAccessibilitySize
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 0) {
                    HStack(alignment: .top, spacing: 10) {
                        VStack(alignment: .leading, spacing: 0) { title }.frame(minHeight: 44)
                        Spacer(minLength: 0)
                        Button { dismiss() } label: { RoundIcon(symbol: "xmark") }
                            .buttonStyle(.plain)
                            .accessibilityLabel(T("common.cancel"))
                    }
                    .padding(.top, 2)
                    content
                    if big { saveButton.padding(.top, 24) }
                }
                .jkEnds(edge)
                .frame(maxWidth: .infinity, alignment: .leading)
                .padding(.horizontal, 20)
                .padding(.bottom, 24)
            }
            .scrollDismissesKeyboard(.interactively)
            .safeAreaInset(edge: .bottom, spacing: 0) {
                if !big, endTyping == nil { saveButton.padding(.horizontal, 20).padding(.top, 8).padding(.bottom, 4).jkFooter(edge) }
            }
            .jkCoversStatusBar()
            .background(AppRecipe.page.ignoresSafeArea())
            .toolbar(.hidden, for: .navigationBar)
            .toolbar {
                ToolbarItemGroup(placement: .keyboard) {
                    Spacer()
                    if let endTyping { Button(T("common.done"), action: endTyping) }
                }
            }
        }
        .tint(AppRecipe.ink)
    }

    private var saveButton: some View {
        VStack(spacing: 6) {
            if !enabled, let missing { Text(missing).jk(13).foregroundStyle(AppRecipe.muted).multilineTextAlignment(.center) }
            Button(save, action: onSave).buttonStyle(.jkPrimary).disabled(!enabled)
        }
    }
}

private struct FormTitle: View {
    let text: String

    var body: some View {
        Text(text).jk(30, .semibold).foregroundStyle(AppRecipe.ink)
            .fixedSize(horizontal: false, vertical: true)
            .accessibilityAddTraits(.isHeader)
    }
}

/// Zeichen im Feld: Tinte, gesperrt blass.
private struct QuietSymbolStyle: ButtonStyle {
    @Environment(\.isEnabled) private var isEnabled

    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .foregroundStyle(isEnabled ? AppRecipe.ink : AppRecipe.muted.opacity(0.5))
            .opacity(configuration.isPressed ? 0.5 : 1)
    }
}

/// Überschrift eines Abschnitts im Formular.
private struct FormLabel: View {
    let text: String

    var body: some View { Text(text).jk(15, .semibold).foregroundStyle(AppRecipe.ink).accessibilityAddTraits(.isHeader) }
}

/// Roter Knopf am Ende eines Formulars.
private struct DeleteButton: View {
    let title: String
    let action: () -> Void

    var body: some View {
        Button(role: .destructive, action: action) {
            Text(title).jk(16).foregroundStyle(AppRecipe.bad).frame(maxWidth: .infinity, minHeight: 54, alignment: .leading).contentShape(Rectangle())
        }
        .buttonStyle(.plain)
    }
}

/// Sitz, Uhrzeit, Jagdart und Ort eines Eintrags ändern.
private struct WhereWhenSheet: View {
    @Binding var date: Date
    @Binding var seat: UUID?
    /// Nur beim Abschuss.
    var hunt: Binding<HuntType>?
    let facilities: [Facility]
    let place: String?
    let coord: Coord?
    let onPlace: (Coord) -> Void
    @Environment(\.dismiss) private var dismiss
    @State private var pickPlace = false

    var body: some View {
        NavigationStack {
            Form {
                SeatPicker(seat: $seat, facilities: facilities)
                DatePicker(T("form.date"), selection: $date, in: entryDates())
                if let hunt {
                    Picker(T("form.hunt"), selection: hunt) {
                        ForEach(HuntType.allCases) { Text($0.title).tag($0) }
                    }
                }
                Button { pickPlace = true } label: {
                    LabeledContent {
                        Text(place ?? T("place.pick")).foregroundStyle(place == nil ? AppRecipe.bad : AppRecipe.muted)
                    } label: {
                        Text(T("form.place")).foregroundStyle(AppRecipe.ink)
                    }
                }
                .accessibilityHint(T("place.pick"))
            }
            .scrollContentBackground(.hidden)
            .background(AppRecipe.page)
            .navigationTitle(T("form.whereWhen"))
            .navigationBarTitleDisplayMode(.inline)
            .toolbar { ToolbarItem(placement: .confirmationAction) { Button(T("common.done")) { dismiss() } } }
            .sheet(isPresented: $pickPlace) { PlacePicker(start: coord, onPick: onPlace) }
        }
        .tint(AppRecipe.ink)
        .presentationDetents([.medium, .large])
        .presentationBackground(AppRecipe.page)
    }
}

/// Name oder Koordinate, darunter „heute 9:41, Ansitz, Wind SW 3 Bft“; Tipp öffnet die Änderung.
private struct WhereWhenRow: View {
    let title: String
    let detail: String
    let isMissing: Bool
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            HStack(spacing: 12) {
                VStack(alignment: .leading, spacing: 2) {
                    Text(title).jk(16, .semibold).foregroundStyle(isMissing ? AppRecipe.bad : AppRecipe.ink)
                    Text(detail).jk(15).foregroundStyle(AppRecipe.muted)
                }
                .multilineTextAlignment(.leading)
                .fixedSize(horizontal: false, vertical: true)
                Spacer(minLength: 0)
                Image(systemName: "chevron.right").jk(14, .semibold).foregroundStyle(AppRecipe.muted).accessibilityHidden(true)
            }
            .padding(.vertical, 12)
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .accessibilityElement(children: .combine)
        .accessibilityHint(T("form.whereWhen"))
    }
}

/// Notiz schreiben, auf einer eigenen kleinen Seite.
private struct NoteSheet: View {
    @Binding var note: String
    @Environment(\.dismiss) private var dismiss
    @FocusState private var focused: Bool

    var body: some View {
        NavigationStack {
            ScrollView {
                TextField(T("form.note"), text: $note, axis: .vertical).jk(16).focused($focused).lineLimit(4...).padding(20)
            }
            .navigationTitle(T("form.note"))
            .navigationBarTitleDisplayMode(.inline)
            .toolbar { ToolbarItem(placement: .confirmationAction) { Button(T("common.done")) { dismiss() } } }
            .onAppear { focused = true }
        }
        .tint(AppRecipe.ink)
        .presentationDetents([.medium, .large])
        .presentationBackground(AppRecipe.page)
    }
}

/// Kartenstück am Ort des Eintrags mit der Fahne des Sitzes.
private struct PlaceCard: View {
    let coord: Coord?
    let isSeat: Bool
    let fit: WindFit
    let wind: WindDir?
    let strength: Int?
    let boundary: [Coord]

    var body: some View {
        GeometryReader { g in
            let mid = CGPoint(x: g.size.width * 0.445, y: g.size.height * 0.59)
            if let coord {
                let map = RevierFit(around: coord, meters: 500, radius: 87, mid: mid)
                MapImage(fit: map, size: g.size)
                Canvas { ctx, _ in
                    if boundary.count >= 3 {
                        ctx.stroke(map.path(boundary), with: .color(AppRecipe.ink), style: StrokeStyle(lineWidth: 2.2, lineJoin: .round))
                    }
                    if isSeat, let wind {
                        WindArt.plume(ctx, at: mid, length: map.length(meters: ScentFlag.length(strength)), bearing: wind.scentDegrees,
                                      color: fit == .unknown ? AppRecipe.ink : AppRecipe.flagColor(fit))
                    }
                }
                Group {
                    if isSeat { SeatPin(fit: fit, radius: 18, showsMark: false) } else { SpotDot(rank: 0) }
                }
                .position(mid)
            } else {
                AppRecipe.soft
            }
        }
        .frame(height: 116)
        .clipShape(RoundedRectangle(cornerRadius: 24, style: .continuous))
        .accessibilityHidden(true)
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
    @Query(sort: \Harvest.date, order: .reverse) private var harvests: [Harvest]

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
    @State private var showNote = false
    @State private var showPhoto = false
    @State private var pickPhoto = false
    @State private var picked: Coord?
    @State private var confirmDelete = false
    /// Vom Formular selbst vorgeschlagener Sitz (Umkreis 150 m); ein anders gewählter Sitz bestimmt den Ort.
    @State private var autoSeat: UUID?
    @FocusState private var weightFocused: Bool
    @Environment(\.dynamicTypeSize) private var typeSize

    /// Gewicht steht da, ist aber keine Zahl in vernünftiger Größe.
    private var weightInvalid: Bool { !weight.trimmingCharacters(in: .whitespaces).isEmpty && WeightInput.parse(weight) == nil }
    private var canSave: Bool { coord != nil && species != nil && !weightInvalid && !loadingPhoto }
    private var missing: String? {
        if species == nil { return T("form.missing.species") }
        if coord == nil { return T("place.pick") }
        return weightInvalid ? T("form.weight.invalid") : nil
    }

    var body: some View {
        FormPage(save: editing == nil ? T("form.save.harvest") : T("form.update"), enabled: canSave, missing: missing,
                 endTyping: weightFocused ? { weightFocused = false } : nil, onSave: save) {
            FormTitle(text: editing == nil ? T("entry.harvest") : T("form.edit.harvest"))
        } content: {
            placeSection.padding(.top, 8)
            speciesSection
            weightSection
            extras
            if editing != nil {
                JKLine().padding(.top, 20)
                DeleteButton(title: T("form.delete.harvest")) { confirmDelete = true }
            }
        }
        .sheet(isPresented: $showDetails) {
            WhereWhenSheet(date: $date, seat: $seat, hunt: $hunt, facilities: facilities, place: placeText, coord: coord) { picked = $0 }
                // Ein anders gewählter Sitz bestimmt den Ort neu.
                .onChange(of: seat) { _, _ in picked = nil }
        }
        .sheet(isPresented: $showAll) { SpeciesPicker(selection: species) { pick($0) } }
        .sheet(isPresented: $showNote) { NoteSheet(note: $note) }
        .sheet(isPresented: $showPhoto) { photoSheet }
        .photosPicker(isPresented: $pickPhoto, selection: $photoItem, matching: .images)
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

    // MARK: Abschnitte

    private var titleText: String {
        guard let species else { return T("entry.harvest") }
        guard species.isHoofed, sex != .unknown || age != .unknown else { return species.title }
        let choice = GameName.choices(for: species).first { isSelected($0, species) }
        return choice?.title ?? GameName.name(species, sex, age)
    }

    /// Wind, der zu diesem Eintrag gehört: beim Bearbeiten der von damals, sonst der von jetzt.
    private var entryWind: WindDir? { editing.map(\.wind) ?? (isFresh ? wind.direction : nil) }
    private var entryStrength: Int? { editing == nil && isFresh ? wind.strength : nil }
    /// Der Wind von jetzt gehört nur zu einem Abschuss von eben, nicht zu einem nachgetragenen.
    private var isFresh: Bool { abs(date.timeIntervalSince(ScreenshotSupport.now)) <= 3 * 3600 }

    private var placeSection: some View {
        VStack(alignment: .leading, spacing: 0) {
            let f = facilities.first { $0.id == seat }
            PlaceCard(coord: coord, isSeat: seatName != nil, fit: seatName == nil ? .unknown : f?.fit(entryWind) ?? .unknown,
                      wind: entryWind, strength: entryStrength, boundary: reviere.first { r in coord.map { Geo.contains(r.boundary, $0) } ?? false }?.boundary ?? [])
            if coord != nil { MapCredit().padding(.top, 5) }
            WhereWhenRow(title: f?.name ?? placeText ?? T("place.pick"), detail: summary, isMissing: coord == nil) { showDetails = true }
            JKLine()
        }
    }

    /// „heute 9:41, Ansitz, Wind SW 3 Bft“
    private var summary: String {
        let wind = entryWind.map { T("map.wind", SeatText.wind($0, entryStrength)) }
        return [date.entryTime, hunt.title, wind].compactMap { $0 }.joined(separator: ", ")
    }

    private var speciesSection: some View {
        VStack(alignment: .leading, spacing: 0) {
            FormLabel(text: T("form.species")).padding(.top, 14).padding(.bottom, 8)
            SpeciesTiles(quick: Species.quick(recent: harvests.map(\.species)), picked: species, onPick: pick) { showAll = true }
            if let species {
                FormLabel(text: T(species.isHoofed ? "form.sexAge" : "csv.sex")).padding(.top, 16).padding(.bottom, 8)
                if species.isHoofed {
                    // Je Alter eine Reihe, links männlich, rechts weiblich; ein Feld ohne Geschlecht („Rehkitz“) füllt sie ganz.
                    let layout = typeSize.isAccessibilitySize ? AnyLayout(VStackLayout(spacing: 6)) : AnyLayout(HStackLayout(spacing: 6))
                    VStack(spacing: 6) {
                        ForEach(GameName.rows(for: species), id: \.self) { row in
                            layout {
                                ForEach(row) { choiceChip($0, species, fills: true) }
                            }
                        }
                    }
                } else {
                    FlowLayout(spacing: 6) { ForEach(GameName.choices(for: species)) { choiceChip($0, species, fills: false) } }
                }
            }
        }
    }

    private func choiceChip(_ c: GameName.Choice, _ species: Species, fills: Bool) -> some View {
        SelectChip(title: c.title, selected: isSelected(c, species), fills: fills) {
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

    private func isSelected(_ c: GameName.Choice, _ species: Species) -> Bool {
        sex == c.sex && (age == c.age || !species.isHoofed)
    }

    private var weightSection: some View {
        VStack(alignment: .leading, spacing: 0) {
            JKLine().padding(.top, 18)
            let layout = typeSize.isAccessibilitySize ? AnyLayout(VStackLayout(alignment: .leading, spacing: 2)) : AnyLayout(HStackLayout(spacing: 12))
            layout {
                Text(T("form.weight")).jk(16).foregroundStyle(AppRecipe.ink).fixedSize(horizontal: false, vertical: true)
                if !typeSize.isAccessibilitySize { Spacer(minLength: 0) }
                weightField
            }
            .padding(.vertical, 10)
            if weightInvalid { Text(T("form.weight.invalid")).jk(13).foregroundStyle(AppRecipe.bad).padding(.bottom, 8) }
        }
    }

    /// Ein Feld mit Minus und Plus: Man sieht, dass es zu bedienen ist. Tipp auf die Zahl öffnet die Tasten.
    private var weightField: some View {
        HStack(spacing: 0) {
            weightButton("minus", -1, "form.weight.less").disabled((WeightInput.parse(weight) ?? 0) <= 1)
            HStack(alignment: .firstTextBaseline, spacing: 5) {
                TextField("–", text: $weight)
                    .keyboardType(.decimalPad)
                    .multilineTextAlignment(.trailing)
                    .focused($weightFocused)
                    .jk(26)
                    .foregroundStyle(weightInvalid ? AppRecipe.bad : AppRecipe.ink)
                    .fixedSize()
                    .accessibilityLabel(T("form.weight"))
                Text("kg").jk(15).foregroundStyle(AppRecipe.muted).accessibilityHidden(true)
            }
            .lineLimit(1)
            .frame(minWidth: 74, minHeight: 48)
            .contentShape(Rectangle())
            .onTapGesture { weightFocused = true }
            weightButton("plus", 1, "form.weight.more").disabled((WeightInput.parse(weight) ?? 0) >= 400)
        }
        .fixedSize()
        .background(AppRecipe.soft, in: Capsule())
    }

    private func weightButton(_ symbol: String, _ delta: Double, _ label: String) -> some View {
        Button { Haptics.tick(); weight = WeightInput.step(weight, by: delta) } label: {
            Image(systemName: symbol).font(.system(size: 17, weight: .medium)).frame(width: 48, height: 48).contentShape(Rectangle())
        }
        .buttonStyle(QuietSymbolStyle())
        .accessibilityLabel(T(label))
    }

    /// Foto und Notiz: zwei ruhige Knöpfe, mit Inhalt zeigen sie ihn.
    private var extras: some View {
        let layout = typeSize.isAccessibilitySize ? AnyLayout(VStackLayout(spacing: 10)) : AnyLayout(HStackLayout(spacing: 10))
        return VStack(alignment: .leading, spacing: 8) {
            layout {
                Button { if photo == nil { pickPhoto = true } else { showPhoto = true } } label: {
                    HStack(spacing: 10) {
                        if loadingPhoto {
                            ProgressView()
                        } else if let photoImage {
                            Image(uiImage: photoImage).resizable().scaledToFill().frame(width: 32, height: 32)
                                .clipShape(RoundedRectangle(cornerRadius: 7, style: .continuous))
                        } else {
                            Image(systemName: "camera").imageScale(.medium)
                        }
                        Text(T("form.photo.short"))
                    }
                }
                .accessibilityLabel(T(photo == nil ? "form.photo" : "form.photo.change"))
                Button { showNote = true } label: {
                    HStack(spacing: 10) {
                        Image(systemName: "pencil").imageScale(.medium)
                        Text(note.isEmpty ? T("form.note") : note).lineLimit(1)
                    }
                }
            }
            .buttonStyle(JKQuietStyle(minHeight: 48))
            if photoFailed { Text(T("form.photo.failed")).jk(13).foregroundStyle(AppRecipe.bad).fixedSize(horizontal: false, vertical: true) }
        }
        .padding(.top, 4)
    }

    private var photoSheet: some View {
        ScrollView {
            VStack(spacing: 12) {
                if let photoImage {
                    Image(uiImage: photoImage).resizable().scaledToFit()
                        .clipShape(RoundedRectangle(cornerRadius: 20, style: .continuous))
                        .accessibilityLabel(T("form.photo.label"))
                }
                Text(T("form.photo.footer")).jk(13).foregroundStyle(AppRecipe.muted).multilineTextAlignment(.center)
                PhotosPicker(selection: $photoItem, matching: .images) { Text(T("form.photo.change")) }.buttonStyle(.jkQuiet)
                DeleteButton(title: T("form.photo.remove")) {
                    photo = nil
                    photoImage = nil
                    photoItem = nil
                    showPhoto = false
                }
            }
            .padding(20)
        }
        .presentationDetents([.large])
        .presentationDragIndicator(.visible)
        .presentationBackground(AppRecipe.page)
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
                sex = .female
                age = .adult
                weight = "16"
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
        guard let coord else { showDetails = true; return }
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
        if editing == nil { h.wind = entryWind }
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

extension Date {
    /// „heute 9:41“, sonst Tag und Uhrzeit.
    var entryTime: String {
        Calendar.current.isDate(self, inSameDayAs: ScreenshotSupport.now) ? T("form.todayAt", clock) : shortDay + ", " + clock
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
    @Query(sort: \Sighting.date, order: .reverse) private var sightings: [Sighting]
    @State private var species: Species?
    @State private var count = 1
    @State private var date = ScreenshotSupport.now
    @State private var seat: UUID?
    @State private var note = ""
    @State private var showAll = false
    @State private var picked: Coord?
    @State private var showDetails = false
    @State private var showNote = false
    @State private var loaded = false
    @State private var confirmDelete = false

    var body: some View {
        FormPage(save: editing == nil ? T("form.save.sighting") : T("form.update"), enabled: coord != nil && species != nil,
                 missing: species == nil ? T("form.missing.species") : T("place.pick"), onSave: save) {
            FormTitle(text: editing == nil ? T("entry.sighting") : T("form.edit.sighting"))
        } content: {
            WhereWhenRow(title: facilities.first { $0.id == seat }?.name ?? placeText ?? T("place.pick"), detail: date.entryTime, isMissing: coord == nil) {
                showDetails = true
            }
            JKLine()
            FormLabel(text: T("form.species")).padding(.top, 14).padding(.bottom, 8)
            SpeciesTiles(quick: Species.quick(recent: sightings.map(\.species)), picked: species, onPick: { species = $0 }) { showAll = true }
            JKLine().padding(.top, 18)
            HStack(spacing: 14) {
                Text(T("form.number")).jk(16).foregroundStyle(AppRecipe.ink)
                Spacer(minLength: 0)
                countButton("minus", -1).disabled(count <= 1)
                Text("\(count)").jk(36, .light).foregroundStyle(AppRecipe.ink).frame(minWidth: 44)
                countButton("plus", 1).disabled(count >= 99)
            }
            .padding(.vertical, 8)
            // Vorgelesen ein Regler: nach oben und unten wischen ändert die Zahl.
            .accessibilityElement(children: .ignore)
            .accessibilityLabel(T("form.number"))
            .accessibilityValue("\(count)")
            .accessibilityAdjustableAction { direction in
                switch direction {
                case .increment: count = min(count + 1, 99)
                case .decrement: count = max(count - 1, 1)
                @unknown default: break
                }
            }
            JKLine()
            Button { showNote = true } label: { JKRow(title: T("form.note"), value: note.isEmpty ? nil : note) }.buttonStyle(.plain)
            if editing != nil {
                JKLine()
                DeleteButton(title: T("form.delete.sighting")) { confirmDelete = true }
            }
        }
        .sheet(isPresented: $showDetails) {
            WhereWhenSheet(date: $date, seat: $seat, hunt: nil, facilities: facilities, place: placeText, coord: coord) { picked = $0 }
                .onChange(of: seat) { _, _ in picked = nil }
        }
        .sheet(isPresented: $showAll) { SpeciesPicker(selection: species) { species = $0 } }
        .sheet(isPresented: $showNote) { NoteSheet(note: $note) }
        .confirmationDialog(T("form.delete.named", T("log.sighting.title", count, species?.title ?? T("entry.sighting"))), isPresented: $confirmDelete, titleVisibility: .visible) {
            Button(T("common.delete"), role: .destructive, action: deleteEntry)
            Button(T("common.cancel"), role: .cancel) {}
        }
        .onAppear(perform: load)
    }

    private func countButton(_ symbol: String, _ step: Int) -> some View {
        Button { Haptics.tick(); count += step } label: { RoundIcon(symbol: symbol) }.buttonStyle(.plain)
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
        guard let c = coord else { showDetails = true; return }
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
    @State private var showNote = false
    @State private var showCheck = false
    @FocusState private var nameFocused: Bool
    @State private var loaded = false

    private var newCoord: Coord? { picked ?? startCoord(start, location: location, reviere: reviere) }
    private var hasName: Bool { !name.trimmingCharacters(in: .whitespaces).isEmpty }

    var body: some View {
        FormPage(save: facility == nil ? T("form.save.facility") : T("form.update"), enabled: hasName && (facility != nil || newCoord != nil),
                 missing: hasName ? T("place.pick") : T("form.missing.name"), onSave: save) {
            nameField
            Text(facility == nil ? T("facility.new", kind.title) : kind.title).jk(15).foregroundStyle(AppRecipe.muted)
                .fixedSize(horizontal: false, vertical: true)
        } content: {
            if kind.isSeat { windSection }
            VStack(spacing: 0) {
                JKLine()
                kindRow
                JKLine()
                checkRow
                JKLine()
                Button { showNote = true } label: { JKRow(title: T("form.note"), value: note.isEmpty ? nil : note) }.buttonStyle(.plain)
                if facility == nil {
                    JKLine()
                    Button { pickPlace = true } label: { JKRow(title: T("form.place"), value: newCoord?.text ?? T("place.pick")) }.buttonStyle(.plain)
                } else {
                    JKLine()
                    DeleteButton(title: T("facility.delete")) { confirmDelete = true }
                }
            }
            .padding(.top, 18)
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
        .sheet(isPresented: $showNote) { NoteSheet(note: $note) }
        .sheet(isPresented: $showCheck) { checkSheet }
        .onAppear(perform: load)
    }

    /// Der Name ist der Titel und gleich das Textfeld.
    private var nameField: some View {
        HStack(spacing: 10) {
            TextField(T("facility.name.short"), text: $name)
                .jk(30, .semibold)
                .foregroundStyle(AppRecipe.ink)
                .focused($nameFocused)
                .submitLabel(.done)
                .accessibilityLabel(T("facility.name"))
            Button { nameFocused = true } label: {
                Image(systemName: "pencil").jk(18).foregroundStyle(AppRecipe.muted).frame(width: 44, height: 44).contentShape(Rectangle())
            }
            .buttonStyle(.plain)
            .accessibilityHidden(true)
        }
    }

    /// Winde auf der Rose antippen: Das Feld wird grün, innen erscheint je Richtung die Fahne, darunter steht die Folge.
    private var windSection: some View {
        VStack(alignment: .leading, spacing: 0) {
            FormLabel(text: T("facility.winds")).padding(.top, 20)
            Text(T("facility.winds.tap")).jk(15).foregroundStyle(AppRecipe.muted).fixedSize(horizontal: false, vertical: true)
            RosePicker(selected: winds, color: AppRecipe.flagGood, onColor: AppRecipe.page) { d in
                if let i = winds.firstIndex(of: d) { winds.remove(at: i) } else { winds.append(d) }
            } center: {
                lens
            }
            .frame(maxWidth: .infinity)
            .padding(.top, 12)
            if facility != nil || newCoord != nil { MapCredit().frame(maxWidth: .infinity, alignment: .trailing) }
            Text(scentLine).jk(15).foregroundStyle(AppRecipe.ink).multilineTextAlignment(.center)
                .fixedSize(horizontal: false, vertical: true)
                .frame(maxWidth: .infinity)
                .padding(.top, 10)
        }
    }

    @ViewBuilder private var lens: some View {
        if let c = facility?.coord ?? newCoord {
            SeatLens(center: c, boundary: reviere.first { Geo.contains($0.boundary, c) }?.boundary ?? [], radius: 90, reach: 640,
                     plumes: winds.map { (bearing: $0.scentDegrees, color: AppRecipe.flagGood) }, fit: .unknown)
        } else {
            Circle().fill(AppRecipe.soft).frame(width: 180, height: 180)
        }
    }

    private var scentLine: String {
        guard !winds.isEmpty else { return T("facility.winds.footer") }
        let directions = WindDir.allCases.filter { d in winds.contains { WindDir.nearest($0.scentDegrees) == d } }
        return T("facility.scentTo", andList(directions.map(\.title)))
    }

    private var kindRow: some View {
        Menu {
            Picker(T("facility.kind"), selection: $kind) {
                ForEach(FacilityKind.allCases) { Text($0.title).tag($0) }
            }
        } label: {
            JKRow(title: T("facility.kind"), value: kind.title)
        }
    }

    private var checkRow: some View {
        Button { if !checked { checked = true; lastCheck = ScreenshotSupport.now }; showCheck = true } label: {
            JKRow(title: T("facility.checked"), value: checked ? lastCheck.shortDay : nil)
        }
        .buttonStyle(.plain)
    }

    private var checkSheet: some View {
        NavigationStack {
            ScrollView {
                VStack(spacing: 8) {
                    DatePicker(T("facility.lastCheck"), selection: $lastCheck, in: entryDates(), displayedComponents: .date)
                        .datePickerStyle(.graphical).labelsHidden()
                    DeleteButton(title: T("facility.check.remove")) { checked = false; showCheck = false }
                }
                .padding(20)
            }
            .navigationTitle(T("facility.checked"))
            .navigationBarTitleDisplayMode(.inline)
            .toolbar { ToolbarItem(placement: .confirmationAction) { Button(T("common.done")) { showCheck = false } } }
        }
        .tint(AppRecipe.ink)
        .presentationDetents([.large])
        .presentationBackground(AppRecipe.page)
    }

    private func load() {
        guard !loaded else { return }
        loaded = true
        guard let f = facility else {
            if ScreenshotSupport.open == "facilityFilled" {
                name = T("demo.new")
                winds = [.w, .nw]
                checked = true
            }
            return
        }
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
                SelectChip(title: d.title, selected: isOn(d), fills: true) { action(d) }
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
                    HStack(spacing: 12) {
                        GameIcon(species: s, height: 24).foregroundStyle(AppRecipe.ink)
                        Text(s.title).jk(16).foregroundStyle(AppRecipe.ink)
                        Spacer()
                        if s == selection { Image(systemName: "checkmark").foregroundStyle(AppRecipe.ink) }
                    }
                }
                .accessibilityAddTraits(s == selection ? .isSelected : [])
            }
            .listStyle(.plain)
            .scrollContentBackground(.hidden)
            .background(AppRecipe.page)
            .navigationTitle(T("form.species"))
            .navigationBarTitleDisplayMode(.inline)
            .toolbar { ToolbarItem(placement: .cancellationAction) { Button(T("common.cancel")) { dismiss() } } }
        }
    }
}
