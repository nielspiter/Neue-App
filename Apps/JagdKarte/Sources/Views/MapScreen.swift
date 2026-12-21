import SwiftUI
import SwiftData
import MapKit
import PhotoCore

/// Kartenart (Apple-Karten).
enum MapKind: String, CaseIterable, Identifiable {
    case standard, hybrid, imagery
    var id: String { rawValue }
    var title: String { T("map.kind.\(rawValue)") }
    var style: MapStyle {
        switch self {
        // Runde 5, Nr. 1: gedämpfte Farben – hell und ruhig wie eine Wanderkarte, damit Sitze und Reviergrenze vorne stehen.
        case .standard: return .standard(elevation: .realistic, emphasis: .muted)
        case .hybrid: return .hybrid(elevation: .realistic)
        case .imagery: return .imagery(elevation: .realistic)
        }
    }
}

/// Startbildschirm „Karte“ (Entwürfe v3 Platz 1 „Daumen-Karte“, Projektstandard Design): Wind-Kopf mit Büchsenlicht oben,
/// Sitz-Ampel-Reihe unten, Sitze mit Witterungspfeil, Strecke und Sichtungen.
/// Langer Druck setzt einen Punkt (wie beim Abgleich onX), Tipp auf einen Sitz zeigt alles für den Ansitz.
struct MapScreen: View {
    let drawRequest: Int
    let onEntry: (EntryKind, Coord?, UUID?) -> Void

    @Environment(\.modelContext) private var context
    @Environment(WindStore.self) private var wind
    @Environment(CoreServices.self) private var core
    @Environment(\.theme) private var theme
    @Query(sort: \Revier.created) private var reviere: [Revier]
    @Query(sort: \Facility.name) private var facilities: [Facility]
    @Query(sort: \Harvest.date, order: .reverse) private var harvests: [Harvest]
    @Query(sort: \Sighting.date, order: .reverse) private var sightings: [Sighting]

    @AppStorage("map.kind") private var kindRaw = MapKind.standard.rawValue
    @AppStorage("map.facilities") private var showFacilities = true
    @AppStorage("map.harvests") private var showHarvests = true
    @AppStorage("map.sightings") private var showSightings = true
    @AppStorage("map.revier") private var revierRaw = ""

    @State private var position: MapCameraPosition = .automatic
    @State private var selectedID: UUID?
    @State private var showRings = true
    @State private var editing: Facility?
    @State private var pressed: Coord?
    @State private var drawing = false
    @State private var draft: [Coord] = []
    @State private var askName = false
    @State private var newName = ""
    @State private var showWind = false
    /// Gesetzt: nächster Tipp auf die Karte setzt diese Einrichtung an die neue Stelle.
    @State private var moving: Facility?
    @State private var mapCenter: Coord?  // Kartenmitte = Fadenkreuz (Video-Abgleich: Finger verdeckt die Stelle nicht)

    private var kind: MapKind { MapKind(rawValue: kindRaw) ?? .standard }
    private var selected: Facility? { facilities.first { $0.id == selectedID } }
    private var currentRevier: Revier? { reviere.first { $0.id.uuidString == revierRaw } ?? reviere.first }
    private var seatsGood: Int { facilities.filter { $0.kind.isSeat && $0.fit(wind.direction) == .good }.count }

    var body: some View {
        ZStack(alignment: .top) {
            MapReader { proxy in
                Map(position: $position) {
                    UserAnnotation()
                    ForEach(reviere) { r in
                        if r.boundary.count >= 3 {
                            MapPolygon(coordinates: r.boundary.map(\.clCoordinate))
                                .foregroundStyle(AppRecipe.signal.opacity(0.08))
                                .stroke(kind == .standard ? AppRecipe.ink : AppRecipe.signal, style: StrokeStyle(lineWidth: 3, dash: [9, 6]))  // helle Karte: Tinte statt Gelb (v8)
                        }
                    }
                    if drawing, draft.count >= 2 {
                        MapPolyline(coordinates: (draft + [draft[0]]).map(\.clCoordinate))
                            .stroke(AppRecipe.ink, lineWidth: 3)
                    }
                    if drawing {
                        ForEach(Array(draft.enumerated()), id: \.offset) { item in
                            Annotation("", coordinate: item.element.clCoordinate) {
                                Circle().fill(AppRecipe.ink).frame(width: 14, height: 14)
                                    .overlay(Circle().stroke(.white, lineWidth: 2))
                            }
                        }
                    }
                    if showRings, let s = selected, s.kind.isSeat {
                        ForEach([100.0, 200.0, 300.0], id: \.self) { r in
                            MapCircle(center: s.coord.clCoordinate, radius: r)
                                .foregroundStyle(.clear)
                                .stroke(kind == .standard ? AppRecipe.ink.opacity(0.55) : .white.opacity(0.85), style: StrokeStyle(lineWidth: 1.5, dash: [4, 4]))
                        }
                    }
                    if showHarvests {
                        ForEach(harvests) { h in
                            Annotation(h.displayName, coordinate: h.coord.clCoordinate) {
                                EntryDot(color: AppRecipe.signal, symbol: "scope", foreground: AppRecipe.onSignal, size: 18)  // Blindtest R5: kein „x“ (wirkte wie Schließen)
                            }
                            .annotationTitles(.hidden)
                        }
                    }
                    if showSightings {
                        ForEach(sightings) { s in
                            Annotation(s.species.title, coordinate: s.coord.clCoordinate) {
                                EntryDot(color: AppRecipe.onSignal.opacity(0.7), symbol: "eye", size: 16)
                            }
                            .annotationTitles(.hidden)
                        }
                    }
                    if showFacilities {
                        ForEach(facilities) { f in
                            Annotation(f.name, coordinate: f.coord.clCoordinate) {
                                Button { selectedID = f.id } label: {
                                    FacilityPin(facility: f, wind: wind.direction, selected: f.id == selectedID)
                                }
                                .buttonStyle(.plain)
                            }
                            .annotationTitles(.hidden)
                        }
                    }
                }
                .mapStyle(kind.style)
                .mapControls {
                    MapCompass()
                    MapScaleView()
                    MapUserLocationButton()
                }
                .onMapCameraChange(frequency: .continuous) { ctx in mapCenter = Coord(ctx.region.center) }
                .overlay {
                    if drawing || moving != nil { Crosshair().allowsHitTesting(false) }
                }
                .onTapGesture(coordinateSpace: .local) { point in
                    if let f = moving {
                        if let c = proxy.convert(point, from: .local) { move(f, to: Coord(c)) }
                    } else if drawing {
                        if let c = proxy.convert(point, from: .local) { draft.append(Coord(c)) }
                    } else {
                        selectedID = nil
                    }
                }
                .simultaneousGesture(
                    LongPressGesture(minimumDuration: 0.6)
                        .sequenced(before: DragGesture(minimumDistance: 0, coordinateSpace: .local))
                        .onEnded { value in
                            guard !drawing, moving == nil, case .second(true, let drag?) = value,
                                  let c = proxy.convert(drag.location, from: .local) else { return }
                            pressed = Coord(c)
                        }
                )
            }
            .ignoresSafeArea(edges: .top)

            VStack(spacing: PremiumMetrics.tight) {
                if let f = moving { moveBar(f) } else if drawing { drawBar } else { topBar }
                Spacer()
                if !drawing, moving == nil {
                    if let s = selected { seatCard(s) } else { seatStrip }
                }
            }
            .padding(.horizontal, PremiumMetrics.outer)
            .padding(.bottom, PremiumMetrics.tight)
        }
        .onAppear(perform: frameCamera)
        .task { if let c = currentRevier?.center ?? reviere.first?.center { await wind.refresh(at: c) } }
        .onChange(of: drawRequest) { _, _ in startDrawing() }
        .onChange(of: revierRaw) { _, _ in frameCamera() }
        .confirmationDialog(T("map.press.title"), isPresented: Binding(get: { pressed != nil }, set: { if !$0 { pressed = nil } }),
                            titleVisibility: .visible) {
            Button(T("entry.harvest")) { onEntry(.harvest, pressed, nil); pressed = nil }
            Button(T("entry.sighting")) { onEntry(.sighting, pressed, nil); pressed = nil }
            Button(T("entry.facility")) { onEntry(.facility, pressed, nil); pressed = nil }
        }
        .alert(T("draw.name.title"), isPresented: $askName) {
            TextField(T("draw.name.placeholder"), text: $newName)
            Button(T("common.save"), action: saveRevier)
            Button(T("common.cancel"), role: .cancel) {}
        } message: {
            Text(T("draw.name.message", Geo.hectares(draft).whole))
        }
        .sheet(item: $editing) { f in FacilityForm(facility: f, start: nil) }
        .sheet(isPresented: $showWind) { WindPicker().presentationDetents([.medium]) }
        .onAppear {
            if ScreenshotSupport.open == "seat" { selectedID = facilities.first { $0.kind.isSeat }?.id }
        }
    }

    // MARK: Kopfzeile

    private var topBar: some View {
        VStack(alignment: .leading, spacing: PremiumMetrics.tight) {
            HStack(spacing: PremiumMetrics.tight) {
                Menu {
                    ForEach(reviere) { r in
                        Button(r.name) { revierRaw = r.id.uuidString }
                    }
                    Divider()
                    Button { onEntry(.revier, nil, nil) } label: { Label(T("entry.revier"), systemImage: "pencil.and.outline") }
                } label: {
                    HStack {
                        Image(systemName: "mappin.and.ellipse")
                        Text(currentRevier?.name ?? T("map.noRevier")).jkRole(.bodyStrong).lineLimit(1)
                        Image(systemName: "chevron.down").font(.footnote.weight(.semibold))
                    }
                    .foregroundStyle(.primary)
                    .padding(.horizontal, 14)
                    .frame(minHeight: 44)
                    .background(.regularMaterial, in: Capsule())
                }
                Spacer()
                Menu {
                    Picker(T("map.kind"), selection: $kindRaw) {
                        ForEach(MapKind.allCases) { Text($0.title).tag($0.rawValue) }
                    }
                    Toggle(T("map.layer.facilities"), isOn: $showFacilities)
                    Toggle(T("map.layer.harvests"), isOn: $showHarvests)
                    Toggle(T("map.layer.sightings"), isOn: $showSightings)
                } label: {
                    Image(systemName: "square.3.layers.3d")
                        .font(.title3)
                        .foregroundStyle(.primary)
                        .frame(width: 44, height: 44)
                        .background(.regularMaterial, in: Circle())
                }
                .accessibilityLabel(T("map.layers"))
            }
            if reviere.isEmpty {
                Button { onEntry(.revier, nil, nil) } label: {
                    Label(T("map.empty"), systemImage: "pencil.and.outline").frame(maxWidth: .infinity)
                }
                .buttonStyle(.primary)
            } else {
                windHead
            }
        }
        .padding(.top, PremiumMetrics.tight)
    }

    // MARK: Wind-Kopf (Markenzeichen 1, Entwürfe v3 Platz 1 „Daumen-Karte“)

    /// Eine feine Karte oben: Wind groß, wie viele Sitze heute passen und bis wann Büchsenlicht ist. Tippen = Wind wählen.
    private var windHead: some View {
        let center = currentRevier?.center ?? DemoData.center
        let dusk = Astro.day(Date(), lat: center.lat, lon: center.lon).civilDusk
        return Button { showWind = true } label: {
            HStack(spacing: 12) {
                Image(systemName: "wind")
                    .font(.title3.weight(.semibold))
                    .foregroundStyle(AppRecipe.onSignal)
                    .frame(width: 44, height: 44)
                    .background(AppRecipe.signal, in: Circle())
                    .accessibilityHidden(true)
                VStack(alignment: .leading, spacing: 2) {
                    if let w = wind.direction {
                        Text("\(w.title) \(wind.strength) · \(seatsGood == 0 ? T("map.fitNone") : seatsGood == 1 ? T("map.fitOne") : T("map.fitShort", seatsGood))")
                            .font(JKFont.heading(20)).foregroundStyle(.primary).lineLimit(1).minimumScaleFactor(0.7)
                    } else {
                        Text(T("wind.choose")).font(JKFont.heading(20)).foregroundStyle(.primary)
                    }
                    if let dusk {
                        Text("\(T("sit.lightUntil")) \(dusk.clock)").jkRole(.note).foregroundStyle(.secondary)
                    }
                }
                Spacer(minLength: 0)
            }
            .padding(12)
            .jkCard()
        }
        .buttonStyle(.plain)
    }

    // MARK: Sitz-Ampel-Reihe (Markenzeichen 2)

    /// Alle Sitze nach heutigem Wind sortiert, als Reihe feiner Karten über der Menüleiste; Tippen wählt den Sitz auf der Karte.
    private var seatStrip: some View {
        let seats = facilities.filter(\.kind.isSeat).sorted { ($0.fit(wind.direction), $0.name) < ($1.fit(wind.direction), $1.name) }
        return ScrollView(.horizontal, showsIndicators: false) {
            HStack(spacing: 8) {
                ForEach(seats) { f in
                    let fit = f.fit(wind.direction)
                    Button { selectedID = f.id } label: {
                        HStack(spacing: 10) {
                            WindCompass(good: f.goodWinds, wind: wind.direction, size: 32)
                            VStack(alignment: .leading, spacing: 2) {
                                Text(f.name).jkRole(.bodyStrong).foregroundStyle(.primary).lineLimit(1)
                                Text(fit.title).jkRole(.note).foregroundStyle(.secondary)
                            }
                        }
                        .padding(.horizontal, 14).padding(.vertical, 10)
                        .frame(minWidth: 120, minHeight: 56, alignment: .leading)
                        .jkCard()
                    }
                    .buttonStyle(.plain)
                    .accessibilityElement(children: .combine)
                }
            }
            .padding(.vertical, 4)
            .padding(.horizontal, 12)
        }
        // Weiches Ausblenden an den Rändern (Blindtest Runde 2, Nr. 4): zeigt, dass die Reihe weitergeht, ohne harte Kante.
        .mask(
            LinearGradient(stops: [.init(color: .clear, location: 0), .init(color: .black, location: 0.04),
                                   .init(color: .black, location: 0.96), .init(color: .clear, location: 1)],
                           startPoint: .leading, endPoint: .trailing)
        )
        .opacity(seats.isEmpty ? 0 : 1)
    }

    // MARK: Sitz-Karte

    private func seatCard(_ f: Facility) -> some View {
        let fit = f.fit(wind.direction)
        let lastHarvest = harvests.first { $0.facilityID == f.id }
        let lastSighting = sightings.first { $0.facilityID == f.id }
        return VStack(alignment: .leading, spacing: PremiumMetrics.row) {
            HStack(alignment: .top) {
                Image(systemName: f.kind.symbol).font(.title2).foregroundStyle(AppRecipe.ink).frame(width: 36)
                VStack(alignment: .leading, spacing: 2) {
                    Text(f.name).jkRole(.bodyStrong)
                    Text(f.kind.title + (f.lastCheck.map { " · " + T("seat.checked", $0.shortDay) } ?? ""))
                        .jkRole(.note).foregroundStyle(.secondary)
                }
                Spacer()
                if f.kind.isSeat { FitPill(fit: fit) }
                Button { selectedID = nil } label: { Image(systemName: "xmark").frame(width: 44, height: 44) }
                    .foregroundStyle(.secondary)
                    .accessibilityLabel(T("common.close"))
            }
            if f.kind.isSeat {
                Text(seatWindText(f)).jkRole(.note)
            }
            HStack(spacing: PremiumMetrics.tight) {
                if f.kind.isSeat {
                    // Nur Symbol (Foto 20.12.: Text wurde zu „Ring…“ gekürzt); der volle Name steht für VoiceOver bereit.
                    Toggle(isOn: $showRings) { Image(systemName: "circle.circle") }
                        .toggleStyle(.button)
                        .accessibilityLabel(T("seat.rings"))
                }
                Spacer(minLength: 0)
                Button { onEntry(.harvest, f.coord, f.id) } label: {
                    // Eine Zeile, auch in langen Sprachen (Foto 20.12.: „Ab-schus s hier“ brach um).
                    Label(T("seat.harvest"), systemImage: "scope").lineLimit(1).minimumScaleFactor(0.75)
                }
                    .buttonStyle(.bordered)
                    .layoutPriority(1)
                Button { moving = f; selectedID = nil } label: { Image(systemName: "arrow.up.and.down.and.arrow.left.and.right") }
                    .buttonStyle(.bordered)
                    .accessibilityLabel(T("move.button"))
                Button { editing = f } label: { Image(systemName: "pencil") }
                    .buttonStyle(.bordered)
                    .accessibilityLabel(T("facility.edit"))
            }
            if lastHarvest != nil || lastSighting != nil {
                Text(lastText(lastHarvest, lastSighting)).jkRole(.note).foregroundStyle(.secondary)
            }
        }
        .padding(PremiumMetrics.outer)
        .jkCard()
    }

    private func seatWindText(_ f: Facility) -> String {
        let good = f.goodWinds.map(\.title).joined(separator: ", ")
        guard let w = wind.direction else {
            return good.isEmpty ? T("seat.noWinds") : T("seat.goodWinds", good)
        }
        let scent = WindDir.nearest(w.scentDegrees).title
        return good.isEmpty ? T("seat.scentOnly", w.title, scent) : T("seat.windText", w.title, scent, good)
    }

    private func lastText(_ h: Harvest?, _ s: Sighting?) -> String {
        var parts: [String] = []
        if let h { parts.append(T("seat.lastHarvest", h.displayName, h.date.shortDay)) }
        if let s { parts.append(T("seat.lastSighting", s.count, s.species.title, s.date.shortDay)) }
        return parts.joined(separator: " · ")
    }

    // MARK: Revier zeichnen

    private var drawBar: some View {
        VStack(alignment: .leading, spacing: PremiumMetrics.tight) {
            Text(T("draw.title")).jkRole(.bodyStrong)
            Text(T("draw.hint", draft.count)).jkRole(.note).foregroundStyle(.secondary)
            Button { if let c = mapCenter { draft.append(c) } } label: {
                Label(T("draw.setHere"), systemImage: "scope").frame(maxWidth: .infinity)
            }
            .buttonStyle(.bordered)
            .disabled(mapCenter == nil)
            HStack {
                Button(T("common.cancel")) { drawing = false; draft = [] }
                    .buttonStyle(.bordered)
                Button { if !draft.isEmpty { draft.removeLast() } } label: { Label(T("draw.undo"), systemImage: "arrow.uturn.backward") }
                    .buttonStyle(.bordered)
                    .disabled(draft.isEmpty)
                Spacer()
                Button(T("draw.done")) { newName = ""; askName = true }
                    .buttonStyle(.borderedProminent)
                    .disabled(draft.count < 3)
            }
        }
        .padding(PremiumMetrics.outer)
        .background(.regularMaterial, in: RoundedRectangle(cornerRadius: PremiumMetrics.cardRadius, style: .continuous))
        .padding(.top, PremiumMetrics.tight)
    }

    private func moveBar(_ f: Facility) -> some View {
        VStack(alignment: .leading, spacing: PremiumMetrics.tight) {
            Text(T("move.title")).jkRole(.bodyStrong)
            Text(T("move.hint", f.name)).jkRole(.note).foregroundStyle(.secondary)
            HStack {
                Button(T("common.cancel")) { moving = nil; selectedID = f.id }
                    .buttonStyle(.bordered)
                Spacer()
                Button { if let c = mapCenter { move(f, to: c) } } label: { Label(T("move.here"), systemImage: "scope") }
                    .buttonStyle(.borderedProminent)
                    .disabled(mapCenter == nil)
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(PremiumMetrics.outer)
        .background(.regularMaterial, in: RoundedRectangle(cornerRadius: PremiumMetrics.cardRadius, style: .continuous))
        .padding(.top, PremiumMetrics.tight)
    }

    private func move(_ f: Facility, to c: Coord) {
        f.coord = c
        f.revierID = reviere.first { Geo.contains($0.boundary, c) }?.id ?? f.revierID
        try? context.save()
        moving = nil
        selectedID = f.id
    }

    private func startDrawing() {
        moving = nil
        selectedID = nil
        draft = []
        drawing = true
    }

    private func saveRevier() {
        let name = newName.trimmingCharacters(in: .whitespaces)
        let r = Revier(name: name.isEmpty ? T("draw.defaultName", reviere.count + 1) : name, boundary: draft)
        context.insert(r)
        try? context.save()
        revierRaw = r.id.uuidString
        drawing = false
        draft = []
    }

    /// Kamera auf das gewählte Revier, sonst auf den eigenen Standort.
    private func frameCamera() {
        guard let b = currentRevier?.boundary, b.count >= 3 else {
            position = .userLocation(fallback: .automatic)
            return
        }
        let lats = b.map(\.lat), lons = b.map(\.lon)
        let center = CLLocationCoordinate2D(latitude: (lats.min()! + lats.max()!) / 2, longitude: (lons.min()! + lons.max()!) / 2)
        let span = MKCoordinateSpan(latitudeDelta: (lats.max()! - lats.min()!) * 1.6, longitudeDelta: (lons.max()! - lons.min()!) * 1.6)
        position = .region(MKCoordinateRegion(center: center, span: span))
    }
}

/// Wind für heute wählen (bis Apple Wetter angebunden ist; danach als Rückfall).
struct WindPicker: View {
    @Environment(WindStore.self) private var wind
    @Environment(LocationProvider.self) private var location
    @Environment(\.dismiss) private var dismiss
    @Query(sort: \Revier.created) private var reviere: [Revier]
    @AppStorage(WindStore.forecastKey) private var forecast = false
    @Environment(\.colorScheme) private var scheme

    var body: some View {
        NavigationStack {
            Form {
                Section {
                    LazyVGrid(columns: Array(repeating: GridItem(.flexible(), spacing: 8), count: 4), spacing: 8) {
                        ForEach(WindDir.allCases) { d in
                            SelectChip(title: d.title, selected: wind.direction == d) { wind.set(direction: d) }
                        }
                    }
                    .padding(.vertical, 4)
                } header: {
                    Text(T("wind.from"))
                } footer: {
                    Text(T("wind.footer"))
                }
                Section {
                    Stepper(T("wind.strength", wind.strength), value: Binding(get: { wind.strength }, set: { wind.set(strength: $0) }), in: 0...8)
                }
                // Aufgabe 30: Wind aus Apple Wetter, nur auf Wunsch (Datenblatt: gerundeter Ort an Apple).
                Section {
                    Toggle(T("wind.forecast"), isOn: $forecast)
                        .onChange(of: forecast) { _, on in
                            if on, let c = reviere.first?.center ?? location.last { Task { await wind.refresh(at: c, force: true) } }
                        }
                    if let a = wind.attribution, wind.fromForecast {
                        HStack {
                            AsyncImage(url: scheme == .dark ? a.combinedMarkDarkURL : a.combinedMarkLightURL) { img in
                                img.resizable().scaledToFit()
                            } placeholder: { Color.clear }
                            .frame(height: 14)
                            Spacer()
                            Link(T("wind.legal"), destination: a.legalPageURL).jkRole(.note)
                        }
                    }
                } footer: {
                    Text(T("wind.forecast.footer"))
                }
            }
            .navigationTitle(T("wind.title"))
            .navigationBarTitleDisplayMode(.inline)
            .toolbar { ToolbarItem(placement: .confirmationAction) { Button(T("common.done")) { dismiss() } } }
        }
    }
}

/// Fadenkreuz in der Kartenmitte beim Zeichnen und Verschieben (hell und dunkel lesbar).
private struct Crosshair: View {
    var body: some View {
        ZStack {
            Circle().stroke(.white, lineWidth: 5).frame(width: 30, height: 30)
            Circle().stroke(AppRecipe.ink, lineWidth: 2).frame(width: 30, height: 30)
            Image(systemName: "plus").font(.system(size: 14, weight: .semibold)).foregroundStyle(AppRecipe.ink)
        }
        .shadow(color: .black.opacity(0.15), radius: 2, y: 1)
        .accessibilityHidden(true)
    }
}
