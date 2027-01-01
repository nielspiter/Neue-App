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

/// Ort in Worten: das Revier, in dem er liegt; nur außerhalb aller Reviere die Koordinaten.
@MainActor
func placeName(_ coord: Coord?, reviere: [Revier]) -> String? {
    coord.map { c in reviere.first { Geo.contains($0.boundary, c) }?.name ?? c.text }
}

/// Zeitpunkt eines Eintrags: nie in der Zukunft.
func entryDates(calendar: Calendar = TextLanguage.calendar, now: Date = ScreenshotSupport.now) -> ClosedRange<Date> {
    // Im islamischen Kalender läge das Jahr 1950 in der Zukunft, und es ließe sich kein Tag mehr wählen.
    let start = LanguageChoice.calendar(device: calendar).date(from: DateComponents(year: 1950, month: 1, day: 1)) ?? .distantPast
    return start...max(start, now)
}

/// Wildart wählen: Kreise mit Trittsiegel für die drei zuletzt genutzten Arten, „Mehr“ öffnet die ganze Liste.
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
            VStack(spacing: 8) {
                TrackIcon(species: species, size: 40, color: isOn ? AppRecipe.onInk : AppRecipe.ink)
                    .frame(width: 64, height: 64)
                    .background(isOn ? AppRecipe.ink : AppRecipe.soft, in: Circle())
                Text(title).jk(14, isOn ? .semibold : .medium).lineLimit(1).minimumScaleFactor(0.7).foregroundStyle(AppRecipe.ink)
            }
            .frame(maxWidth: .infinity, minHeight: 92)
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
    /// Kartenstück oben: Titel und Kreuz liegen darüber, der Inhalt liegt als Blatt darunter. Bei sehr großer Schrift folgt es auf den Titel.
    var hero: AnyView?
    /// Etwas steht anders da als beim Öffnen: Dann fragt das Kreuz, statt es wegzuwerfen.
    let isChanged: Bool
    var hasPhoto = false
    /// Das Sichern ist gescheitert; das Formular bleibt offen.
    @Binding var notSaved: Bool
    let onSave: () -> Void
    @ViewBuilder var title: Title
    @ViewBuilder var content: Content
    @Environment(\.dismiss) private var dismiss
    @Environment(\.dynamicTypeSize) private var typeSize
    @State private var edge = FooterEdge()
    @State private var asksDrop = false

    var body: some View {
        let big = typeSize.isAccessibilitySize
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 0) {
                    if let hero, !big {
                        hero.overlay(alignment: .top) { head.padding(.horizontal, 20) }
                        VStack(alignment: .leading, spacing: 0) { content }
                            .frame(maxWidth: .infinity, alignment: .leading)
                            .padding(.horizontal, 20)
                            .padding(.top, 10)
                            .jkSheet()
                            // Schatten nur oben über der Karte: Unten geht das Blatt ohne Kante in die Seite über.
                            .mask(Rectangle().padding(.top, -40).padding(.horizontal, -40))
                            .padding(.top, -PlaceCard.overlap)
                    } else {
                        head.padding(.horizontal, 20)
                        if let hero { hero.padding(.top, 10) }
                        VStack(alignment: .leading, spacing: 0) {
                            content
                            if big { saveButton.padding(.top, 24) }
                        }
                        .frame(maxWidth: .infinity, alignment: .leading)
                        .padding(.horizontal, 20)
                    }
                }
                .jkEnds(edge)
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
        .formNotSavedAlert($notSaved)
        .accessibilityAction(.escape) { close() }
        .task {
            // Foto: die Frage vor dem Verwerfen.
            guard ScreenshotSupport.open == "harvestDrop" else { return }
            try? await Task.sleep(for: .seconds(1))
            asksDrop = true
        }
    }

    private func close() {
        if isChanged { asksDrop = true } else { dismiss() }
    }

    private var head: some View {
        HStack(alignment: .top, spacing: 10) {
            VStack(alignment: .leading, spacing: 0) { title }.frame(minHeight: 44)
            Spacer(minLength: 0)
            Button(action: close) { RoundIcon(symbol: "xmark") }
                .buttonStyle(.plain)
                .accessibilityLabel(T("common.cancel"))
                .askBeforeDropping($asksDrop, hasPhoto: hasPhoto) { dismiss() }
        }
        .padding(.top, 2)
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

/// Große Zahl zwischen zwei runden Knöpfen 56, auch mit Handschuhen zu treffen.
private struct StepRow<Middle: View>: View {
    let canLess: Bool
    let canMore: Bool
    let less: String
    let more: String
    let onStep: (Int) -> Void
    @ViewBuilder var middle: Middle

    var body: some View {
        HStack(spacing: 8) {
            button("minus", -1, less).disabled(!canLess)
            middle.frame(maxWidth: .infinity)
            button("plus", 1, more).disabled(!canMore)
        }
    }

    private func button(_ symbol: String, _ step: Int, _ label: String) -> some View {
        Button { Haptics.tick(); onStep(step) } label: {
            Image(systemName: symbol).font(.system(size: 20, weight: .medium)).frame(width: 56, height: 56)
                .background(AppRecipe.soft, in: Circle()).contentShape(Circle())
        }
        .buttonStyle(QuietSymbolStyle())
        // Gedrückt halten zählt weiter: Eine Rotte oder 60 kg sind sonst viele Tipps.
        .buttonRepeatBehavior(.enabled)
        .accessibilityLabel(label)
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
    var wind: Binding<WindDir?>?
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
                if let wind {
                    Picker(T("form.wind"), selection: wind) {
                        Text(T("form.wind.none")).tag(WindDir?.none)
                        ForEach(WindDir.allCases) { Text($0.longTitle).tag(WindDir?.some($0)) }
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
            .navigationTitle(T(wind == nil ? "form.whereWhen" : "form.whereWhenWind"))
            .navigationBarTitleDisplayMode(.inline)
            .toolbar { ToolbarItem(placement: .confirmationAction) { Button(T("common.done")) { dismiss() } } }
            .sheet(isPresented: $pickPlace) { PlacePicker(start: coord, onPick: onPlace) }
        }
        .tint(AppRecipe.ink)
        .presentationDetents([.medium, .large])
        .presentationBackground(AppRecipe.page)
    }
}

/// Sitz oder Revier, darunter „heute 9:41, Ansitz, Wind SW 3 Bft“; Tipp öffnet die Änderung.
private struct WhereWhenRow: View {
    let title: String
    let detail: String
    let isMissing: Bool
    var hint = "form.whereWhen"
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
        .accessibilityHint(T(hint))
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

/// Wo auf dem Kartenstück der Sitz steht, damit Stück und Fahne daneben Platz haben.
enum PlaceSpot {
    /// Bildpunkte je Meter.
    static let perMeter: CGFloat = 0.26
    /// Weiter weg gehört der Sitz nicht mehr ins Bild.
    static let reach = 300.0

    /// `piece`: vom Sitz zum Stück in Bildpunkten. `toWest`: Die Fahne weht nach Westen, dann steht der Sitz rechts.
    static func mid(width: CGFloat, piece: CGVector, toWest: Bool) -> CGPoint {
        func fit(_ wanted: CGFloat, _ low: CGFloat, _ high: CGFloat, _ shift: CGFloat) -> CGFloat {
            let from = low + max(-shift, 0), to = high - max(shift, 0)
            return from <= to ? min(max(wanted, from), to) : (from + to) / 2
        }
        return CGPoint(x: fit(width * (toWest ? 0.67 : 0.33), 44, width - 44, piece.dx), y: fit(142, 104, 168, piece.dy))
    }
}

/// Kartenstück am Ort des Eintrags: das Trittsiegel der gewählten Art und daneben der Sitz mit der Fahne, mit der man dort saß.
private struct PlaceCard: View {
    let coord: Coord?
    /// Gewählter Sitz.
    let seat: Facility?
    let species: Species?
    let wind: WindDir?
    let strength: Int?
    let onMove: () -> Void
    @Environment(\.dynamicTypeSize) private var typeSize
    @Environment(CoreServices.self) private var core

    /// So weit liegt das Blatt über dem Bild.
    static let overlap: CGFloat = 30
    private var big: Bool { typeSize.isAccessibilitySize }

    var body: some View {
        let near = coord.flatMap { c in seat.flatMap { $0.coord.distance(to: c) <= PlaceSpot.reach ? $0 : nil } }
        // Weht die Fahne nach Westen, steht der Sitz rechts, damit sie ins Bild passt.
        let toWest = wind.map { [WindDir.ne, .e, .se].contains($0) } ?? false
        GeometryReader { g in
            ZStack {
                if let coord { ground(coord, near, toWest, g.size) } else { AppRecipe.soft }
            }
            .frame(width: g.size.width, height: g.size.height)
        }
        .frame(height: 246)
        .clipped()
        .accessibilityHidden(true)
        .overlay(alignment: .top) {
            if !big {
                LinearGradient(stops: [.init(color: AppRecipe.page, location: 0), .init(color: AppRecipe.page.opacity(0.9), location: 0.5),
                                       .init(color: AppRecipe.page.opacity(0), location: 1)], startPoint: .top, endPoint: .bottom)
                    .frame(height: 92)
                    .allowsHitTesting(false)
            }
        }
        .overlay(alignment: .bottom) {
            // Der Knopf auf der Seite, auf der die Marke nicht steht.
            // Passen beide nicht ganz nebeneinander, steht die Herkunft der Karte über dem Knopf, statt gekürzt zu werden.
            ViewThatFits(in: .horizontal) {
                HStack(alignment: .bottom, spacing: 12) {
                    if toWest { moveButton } else { credit }
                    Spacer(minLength: 0)
                    if toWest { credit } else { moveButton }
                }
                VStack(alignment: toWest ? .leading : .trailing, spacing: 6) {
                    credit
                    moveButton
                }
                .frame(maxWidth: .infinity, alignment: toWest ? .leading : .trailing)
            }
            .padding(.horizontal, 16)
            .padding(.bottom, big ? 10 : Self.overlap + 10)
        }
    }

    @ViewBuilder private var credit: some View {
        if coord != nil { MapCredit().modifier(Halo()) }
    }

    private var moveButton: some View {
        Button { Haptics.tap(); onMove() } label: {
            Text(T(coord == nil ? "place.pick" : "form.place.move")).jk(15, .semibold).foregroundStyle(AppRecipe.ink)
                .lineLimit(big ? 2 : 1).minimumScaleFactor(0.7)
                .multilineTextAlignment(.leading)
                .padding(.horizontal, 16)
                .padding(.vertical, big ? 6 : 0)
                .frame(minHeight: 44)
                .jkFloat(RoundedRectangle(cornerRadius: 22, style: .continuous))
                .contentShape(Capsule())
        }
        .buttonStyle(.plain)
    }

    @ViewBuilder private func ground(_ coord: Coord, _ near: Facility?, _ toWest: Bool, _ size: CGSize) -> some View {
        let anchor = near?.coord ?? coord
        let flat = RevierFit(around: anchor, meters: 100, radius: 100 * PlaceSpot.perMeter, mid: .zero).point(coord)
        let mid = PlaceSpot.mid(width: size.width, piece: CGVector(dx: flat.x, dy: flat.y), toWest: toWest)
        let map = RevierFit(around: anchor, meters: 100, radius: 100 * PlaceSpot.perMeter, mid: mid)
        let piece = CGPoint(x: mid.x + flat.x, y: mid.y + flat.y)
        let good = near.map { GuestGate.winds($0, hasAccess: core.purchases.hasAccess, now: ScreenshotSupport.now) } ?? []
        let fit = WindFit.rate(wind: wind, good: good)
        // Liegt das Stück fast am Sitz, deckte es ihn zu: Dann steht nur das Stück da, und die Fahne kommt weiter vom Sitz.
        let isApart = near != nil && hypot(flat.x, flat.y) >= 40
        // Mit Fahne die blasse Karte, ohne die kräftige.
        MapImage(fit: map, size: size, isCalm: near != nil && wind != nil)
        Canvas { ctx, _ in
            if near != nil, let wind {
                WindArt.plume(ctx, at: mid, length: map.length(meters: ScentFlag.length(strength)), bearing: wind.scentDegrees,
                              color: fit == .unknown ? AppRecipe.ink : AppRecipe.flagColor(fit))
            }
            if isApart || (near != nil && species == nil) { WindArt.seat(ctx, at: mid, radius: 15, fit: fit) }
            if let species {
                TrackArt.disc(ctx, species, at: piece, radius: isApart ? 23 : 27, isLatest: true)
            } else if near == nil || isApart {
                let dot = Path(ellipseIn: CGRect(x: piece.x - 11, y: piece.y - 11, width: 22, height: 22))
                ctx.fill(dot, with: .color(AppRecipe.ink))
                ctx.stroke(dot, with: .color(AppRecipe.page), lineWidth: 3)
            }
        }
    }
}

/// Eine Wahl als grauer Streifen, das Gewählte als weißes Feld darin. Zweiter Tipp nimmt die Wahl zurück; ohne Wahl gibt es kein Feld.
/// Bei sehr großer Schrift untereinander.
private struct SegmentStrip<Value: Hashable>: View {
    let items: [(value: Value, title: String)]
    let picked: Value?
    let onPick: (Value?) -> Void
    @Environment(\.dynamicTypeSize) private var typeSize

    var body: some View {
        if typeSize.isAccessibilitySize {
            VStack(spacing: 6) {
                ForEach(items, id: \.value) { item in
                    SelectChip(title: item.title, selected: item.value == picked, fills: true) { onPick(item.value == picked ? nil : item.value) }
                }
            }
        } else {
            HStack(spacing: 0) { ForEach(items, id: \.value) { field($0.value, $0.title) } }
                .padding(.horizontal, 3)
                .background(AppRecipe.soft, in: Capsule())
        }
    }

    private func field(_ value: Value, _ title: String) -> some View {
        let isOn = value == picked
        return Button { Haptics.tick(); onPick(isOn ? nil : value) } label: {
            Text(title).jk(15, isOn ? .semibold : .medium).foregroundStyle(AppRecipe.ink)
                .lineLimit(1).minimumScaleFactor(0.7)
                .padding(.horizontal, 6)
                .frame(maxWidth: .infinity, minHeight: 38)
                .background { if isOn { Capsule().fill(AppRecipe.segment).shadow(color: .black.opacity(0.14), radius: 2, y: 1) } }
                // Tippfläche 44, das Feld lässt oben und unten 3 frei.
                .padding(.vertical, 3)
                .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .accessibilityAddTraits(isOn ? .isSelected : [])
    }
}

/// Abschuss eintragen: alles auf einer Seite, Speichern unten immer sichtbar.
struct HarvestForm: View {
    let start: Coord?
    let facilityID: UUID?
    /// Gesetzt: vorhandenen Abschuss bearbeiten (Ort und Wind bleiben, bis man sie ändert).
    var editing: Harvest? = nil
    @Environment(\.dismiss) private var dismiss
    @Environment(\.modelContext) private var context
    @Environment(WindStore.self) private var wind
    @Environment(LocationProvider.self) private var location
    @Environment(MapFocus.self) private var focus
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
    @State private var windEntry = EntryWind()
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
    @State private var pickPlace = false
    @State private var confirmDelete = false
    /// Vom Formular selbst vorgeschlagener Sitz (Umkreis 150 m); ein anders gewählter Sitz bestimmt den Ort.
    @State private var autoSeat: UUID?
    /// Stand beim Öffnen.
    @State private var opened: HarvestInput?
    @State private var notSaved = false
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
                 endTyping: weightFocused ? { weightFocused = false } : nil, hero: AnyView(placeCard),
                 isChanged: isChanged, hasPhoto: hasNewPhoto, notSaved: $notSaved, onSave: save) {
            FormTitle(text: editing == nil ? T("entry.harvest") : T("form.edit.harvest"))
        } content: {
            WhereWhenRow(title: seatFacility?.name ?? placeText ?? T("place.pick"), detail: summary, isMissing: coord == nil, hint: "form.whereWhenWind") { showDetails = true }
            // Zu alt, um ihn still einzutragen: fragen, mit Uhrzeit.
            if let offer {
                Button(offer.text(for: date)) { Haptics.tap(); windEntry.take(offer) }.buttonStyle(.jkQuiet).padding(.bottom, 6)
            }
            speciesSection
            weightSection
            extras
            if editing != nil {
                JKLine().padding(.top, 20)
                DeleteButton(title: T("form.delete.harvest")) { confirmDelete = true }
            }
        }
        .sheet(isPresented: $showDetails) {
            WhereWhenSheet(date: $date, seat: $seat, hunt: $hunt, wind: Binding(get: { entryWind }, set: { windEntry.pick($0) }), facilities: facilities, place: placeText, coord: coord) { picked = $0 }
                // Ein anders gewählter Sitz bestimmt den Ort neu.
                .onChange(of: seat) { _, _ in picked = nil }
        }
        .sheet(isPresented: $pickPlace) { PlacePicker(start: coord) { picked = $0 } }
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
        .onChange(of: date) { _, new in windEntry.moved(to: new) }
        .onAppear(perform: load)
    }

    private var input: HarvestInput {
        HarvestInput(species: species, sex: sex, age: age, weight: weight, date: date, seat: seat, hunt: hunt, wind: windEntry, note: note,
                     photoBytes: photo?.count, place: picked)
    }
    private var isChanged: Bool {
        guard let opened else { return false }
        return loadingPhoto || opened != input
    }
    private var hasNewPhoto: Bool { photo != nil && photo?.count != opened?.photoBytes }

    // MARK: Abschnitte

    private var titleText: String {
        guard let species else { return T("entry.harvest") }
        guard species.isHoofed, sex != .unknown || age != .unknown else { return species.title }
        return GameName.label(species, sex, age)
    }

    /// Wind, der zu diesem Eintrag gehört: gewählt, gespeichert oder der von eben.
    private var entryWind: WindDir? { windEntry.direction(entrySlot) }
    private var entryStrength: Int? { windEntry.strength ?? entrySlot?.strength }
    /// Von selbst nur zu einem Abschuss von eben, nicht zu einem nachgetragenen; derselbe Wert wie auf der Karte.
    private var entrySlot: WindSlot? { windEntry.automatic(wind.entryWind(at: date)) }
    private var offer: WindOffer? { entryWind == nil && !windEntry.isWithout ? wind.offer(at: date) : nil }

    private var seatFacility: Facility? { facilities.first { $0.id == seat } }

    private var placeCard: some View {
        PlaceCard(coord: coord, seat: seatFacility, species: species, wind: entryWind, strength: entryStrength) { pickPlace = true }
    }

    /// „heute 9:41, Ansitz, Wind SW 3 Bft“
    private var summary: String {
        let wind = entryWind.map { T("map.wind", SeatText.wind($0, entryStrength)) } ?? T("form.wind.none")
        let source = windEntry.source(entrySlot, at: date)
        return [date.entryTime, hunt.title, wind, source].compactMap { $0 }.joined(separator: ", ")
    }

    /// Wildart als Kreise, dann das Alter, dann das Geschlecht. Beides steht bei jedem Schalenwild, auch bei Frischling, Überläufer und Kitz.
    private var speciesSection: some View {
        VStack(alignment: .leading, spacing: 8) {
            SpeciesTiles(quick: Species.quick(recent: harvests.map(\.species)), picked: species, onPick: pick) { showAll = true }
                .padding(.bottom, species == nil ? 0 : 14)
            if let species {
                // Zweiter Tipp nimmt die Wahl zurück.
                if species.isHoofed {
                    SegmentStrip(items: GameName.ages(for: species).map { (value: $0, title: GameName.ageTitle(species, $0)) },
                                 picked: age == .unknown ? nil : age) { age = $0 ?? .unknown }
                }
                SegmentStrip(items: [Sex.male, .female].map { (value: $0, title: $0.title) }, picked: sex == .unknown ? nil : sex) { sex = $0 ?? .unknown }
            }
        }
        .padding(.top, 10)
    }

    /// Gewicht als große Zahl. Tipp auf die Zahl öffnet die Tasten.
    private var weightSection: some View {
        VStack(spacing: 4) {
            let kg = WeightInput.parse(weight) ?? 0
            StepRow(canLess: kg > 1, canMore: kg < 400, less: T("form.weight.less"), more: T("form.weight.more")) {
                weight = WeightInput.step(weight, by: Double($0))
            } middle: {
                VStack(spacing: 2) {
                    HStack(alignment: .firstTextBaseline, spacing: 6) {
                        // Gleich breit wie rechts: So stehen Zahl, Linie und „aufgebrochen“ auf einer Achse.
                        Text("kg").jk(22).hidden().accessibilityHidden(true)
                        TextField("–", text: $weight)
                            .keyboardType(.decimalPad)
                            .multilineTextAlignment(.center)
                            .focused($weightFocused)
                            .jk(typeSize.isAccessibilitySize ? 52 : 76, .light)
                            .monospacedDigit()
                            .foregroundStyle(weightInvalid ? AppRecipe.bad : AppRecipe.ink)
                            .fixedSize()
                            // Die Linie zeigt, dass man hier tippen kann.
                            .overlay(alignment: .bottom) { Rectangle().fill(AppRecipe.other).frame(height: 1) }
                            .accessibilityLabel(T("form.weight"))
                        Text("kg").jk(22).foregroundStyle(AppRecipe.muted).accessibilityHidden(true)
                    }
                    .lineLimit(1)
                    Text(T("form.dressed")).jk(15).foregroundStyle(AppRecipe.muted).accessibilityHidden(true)
                }
                .contentShape(Rectangle())
                .onTapGesture { weightFocused = true }
            }
            if weightInvalid { Text(T("form.weight.invalid")).jk(13).foregroundStyle(AppRecipe.bad) }
        }
        .padding(.top, 24)
        .padding(.bottom, 12)
    }

    /// Foto und Notiz: zwei Textknöpfe, mit Inhalt zeigen sie ihn.
    private var extras: some View {
        let layout = typeSize.isAccessibilitySize ? AnyLayout(VStackLayout(spacing: 4)) : AnyLayout(HStackLayout(spacing: 34))
        return VStack(spacing: 4) {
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
                    .frame(minHeight: 48).contentShape(Rectangle())
                }
                .accessibilityLabel(T(photo == nil ? "form.photo" : "form.photo.change"))
                Button { showNote = true } label: {
                    HStack(spacing: 10) {
                        Image(systemName: "pencil").imageScale(.medium)
                        Text(note.isEmpty ? T("form.note") : note).lineLimit(1)
                    }
                    .frame(minHeight: 48).contentShape(Rectangle())
                }
            }
            .jk(17, .medium)
            .buttonStyle(QuietSymbolStyle())
            if photoFailed { Text(T("form.photo.failed")).jk(13).foregroundStyle(AppRecipe.bad).fixedSize(horizontal: false, vertical: true) }
        }
        .frame(maxWidth: .infinity)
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
        // Inzwischen ein anderes Foto gewählt: Dann lädt jenes noch.
        defer { if photoItem == nil || photoItem == item { loadingPhoto = false } }
        let raw = try? await item.loadTransferable(type: Data.self)
        // Ein spät fertiges altes Foto ersetzt weder das neue noch ein entferntes.
        guard photoItem == item else { return }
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
        fill()
        opened = input
    }

    private func fill() {
        guard let h = editing else {
            seat = facilityID ?? nearestSeat()?.id
            autoSeat = facilityID == nil ? seat : nil
            if ScreenshotSupport.open == "harvestFilled" || ScreenshotSupport.open == "harvestDrop" {
                species = .schwarzwild
                sex = .female
                age = .yearling
                weight = "42"
                // Stück und Sitz liegen getrennt, eine knappe Stunde nach dem Schuss.
                picked = start?.offset(meters: 180, bearing: 110)
                date = ScreenshotSupport.now.addingTimeInterval(-50 * 60)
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
        windEntry = EntryWind(saved: h.wind)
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

    private var placeText: String? { seatName ?? placeName(coord, reviere: reviere) }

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
        h.wind = entryWind
        h.note = note
        h.photo = photo
        if editing == nil { context.insert(h) }
        guard context.saveOrRestore() else { notSaved = true; return }
        Haptics.success()
        if editing == nil {
            // Gleich zur Strecke: Dort steht das neue Stück obenan und als schwarzer Punkt im Revier.
            focus.seatID = nil
            focus.logPart = .harvests
            focus.tab = "log"
        }
        dismiss()
    }

    private func deleteEntry() {
        guard let editing else { return }
        dismiss()
        context.deleteAfterDismiss(editing, focus: focus)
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
    @Environment(MapFocus.self) private var focus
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
    @State private var pickPlace = false
    @State private var showDetails = false
    @State private var showNote = false
    @State private var loaded = false
    @State private var confirmDelete = false
    /// Stand beim Öffnen.
    @State private var opened: SightingInput?
    @State private var notSaved = false

    private var input: SightingInput { SightingInput(species: species, count: count, date: date, seat: seat, note: note, place: picked) }
    private var isChanged: Bool { opened.map { $0 != input } ?? false }

    var body: some View {
        FormPage(save: editing == nil ? T("form.save.sighting") : T("form.update"), enabled: coord != nil && species != nil,
                 missing: species == nil ? T("form.missing.species") : T("place.pick"), hero: AnyView(placeCard),
                 isChanged: isChanged, notSaved: $notSaved, onSave: save) {
            FormTitle(text: editing == nil ? T("entry.sighting") : T("form.edit.sighting"))
        } content: {
            WhereWhenRow(title: seatFacility?.name ?? placeText ?? T("place.pick"), detail: date.entryTime, isMissing: coord == nil) {
                showDetails = true
            }
            SpeciesTiles(quick: Species.quick(recent: sightings.map(\.species)), picked: species, onPick: { species = $0 }) { showAll = true }
                .padding(.top, 10)
            StepRow(canLess: count > 1, canMore: count < 99, less: T("form.number"), more: T("form.number")) { count += $0 } middle: {
                VStack(spacing: 2) {
                    Text("\(count)").jk(76, .light).monospacedDigit().foregroundStyle(AppRecipe.ink).lineLimit(1).minimumScaleFactor(0.6)
                    Text(T("form.number")).jk(15).foregroundStyle(AppRecipe.muted)
                }
            }
            .padding(.vertical, 22)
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
        .sheet(isPresented: $pickPlace) { PlacePicker(start: coord) { picked = $0 } }
        .sheet(isPresented: $showAll) { SpeciesPicker(selection: species) { species = $0 } }
        .sheet(isPresented: $showNote) { NoteSheet(note: $note) }
        .confirmationDialog(T("form.delete.named", T("log.sighting.title", count, species?.title ?? T("entry.sighting"))), isPresented: $confirmDelete, titleVisibility: .visible) {
            Button(T("common.delete"), role: .destructive, action: deleteEntry)
            Button(T("common.cancel"), role: .cancel) {}
        }
        .onAppear(perform: load)
    }

    private var seatFacility: Facility? { facilities.first { $0.id == seat } }

    /// Ohne Wind: Eine Sichtung merkt sich keinen.
    private var placeCard: some View {
        PlaceCard(coord: coord, seat: seatFacility, species: species, wind: nil, strength: nil) { pickPlace = true }
    }

    private func load() {
        guard !loaded else { return }
        loaded = true
        fill()
        opened = input
    }

    private func fill() {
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
        return placeName(coord, reviere: reviere)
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
        guard context.saveOrRestore() else { notSaved = true; return }
        Haptics.success()
        dismiss()
    }

    private func deleteEntry() {
        guard let editing else { return }
        dismiss()
        context.deleteAfterDismiss(editing, focus: focus)
    }
}

/// Einrichtung anlegen oder bearbeiten: Name, Art, gute Windrichtungen, Notiz, letzte Kontrolle.
struct FacilityForm: View {
    let facility: Facility?
    let start: Coord?
    @Environment(\.dismiss) private var dismiss
    @Environment(MapFocus.self) private var focus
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
    /// Stand beim Öffnen.
    @State private var opened: FacilityInput?
    @State private var notSaved = false

    private var input: FacilityInput {
        FacilityInput(name: name, kind: kind, winds: winds, note: note, lastCheck: checked ? lastCheck : nil, place: picked)
    }
    private var isChanged: Bool { opened.map { $0 != input } ?? false }

    private var newCoord: Coord? { picked ?? startCoord(start, location: location, reviere: reviere) }
    private var hasName: Bool { !name.trimmingCharacters(in: .whitespaces).isEmpty }

    var body: some View {
        FormPage(save: facility == nil ? T("form.save.facility") : T("form.update"), enabled: hasName && (facility != nil || newCoord != nil),
                 missing: hasName ? T("place.pick") : T("form.missing.name"), isChanged: isChanged, notSaved: $notSaved, onSave: save) {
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
                    Button { pickPlace = true } label: { JKRow(title: T("form.place"), value: placeName(newCoord, reviere: reviere) ?? T("place.pick")) }.buttonStyle(.plain)
                } else {
                    JKLine()
                    DeleteButton(title: T("facility.delete")) { confirmDelete = true }
                }
            }
            .padding(.top, 18)
        }
        .confirmationDialog(T("form.delete.named", facility?.name ?? T("entry.facility")), isPresented: $confirmDelete, titleVisibility: .visible) {
            Button(T("common.delete"), role: .destructive) {
                if let facility { Self.delete(facility, focus: focus, context: context) { dismiss() } }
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

    /// Erst das Sitzblatt darunter schließen, dann das Formular, dann löschen: Beide lesen die Einrichtung, solange sie zu sehen sind.
    static func delete(_ facility: Facility, focus: MapFocus, context: ModelContext, dismiss: () -> Void) {
        focus.closeSeat(facility.id)
        dismiss()
        context.deleteAfterDismiss(facility, focus: focus)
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
        fill()
        opened = input
    }

    private func fill() {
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
        let old = facility?.kind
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
        guard context.saveOrRestore() else { notSaved = true; return }
        OthersLayer.reveal(kind, was: old)
        Haptics.success()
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
                        TrackIcon(species: s, size: 26)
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
