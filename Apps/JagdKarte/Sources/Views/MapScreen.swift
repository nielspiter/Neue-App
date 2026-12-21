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
/// Sitz-Ampel-Reihe unten. Markenzeichen: Von jedem Sitz zieht eine Geruchsfahne mit dem Wind.
/// Langer Druck setzt einen Punkt (wie beim Abgleich onX), Tipp auf einen Sitz zeigt, ob er heute passt.
struct MapScreen: View {
    let drawRequest: Int
    let onEntry: (EntryKind, Coord?, UUID?) -> Void
    /// „Hier ansitzen“ gewählt: zum Ansitz wechseln.
    let onSit: () -> Void

    @Environment(\.modelContext) private var context
    @Environment(\.now) private var now
    @Environment(\.openURL) private var openURL
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @Environment(WindStore.self) private var wind
    @Environment(SitPlan.self) private var plan
    @Environment(MapFocus.self) private var focus
    @Environment(LocationProvider.self) private var location
    @Query(sort: \Revier.created) private var reviere: [Revier]
    @Query(sort: \Facility.name) private var facilities: [Facility]
    @Query(sort: \Harvest.date, order: .reverse) private var harvests: [Harvest]
    @Query(sort: \Sighting.date, order: .reverse) private var sightings: [Sighting]

    @AppStorage("map.kind") private var kindRaw = MapKind.standard.rawValue
    @AppStorage("map.facilities") private var showFacilities = true
    /// Abschüsse und Sichtungen erscheinen beim Heranzoomen von selbst; eingeschaltet auch in der Übersicht.
    @AppStorage("map.harvests.always") private var alwaysHarvests = false
    @AppStorage("map.sightings.always") private var alwaysSightings = false
    @AppStorage(Ground.storageKey) private var revierRaw = ""
    /// Reviere, deren Karte schon einmal geladen war: Dort nie wieder den hellen Grund darüberlegen (Apple hält Karten vor).
    @AppStorage("map.loaded") private var loadedRaw = ""

    @Namespace private var mapScope
    @State private var position: MapCameraPosition = .automatic
    @State private var selectedID: UUID?
    @State private var showRings = false
    @State private var editing: Facility?
    @State private var pressed: Coord?
    @State private var drawing = false
    @State private var draft: [Coord] = []
    @State private var askName = false
    @State private var newName = ""
    @State private var showWind = false
    @State private var askLocation = false
    /// Gesetzt: nächster Tipp auf die Karte setzt diese Einrichtung an die neue Stelle.
    @State private var moving: Facility?
    /// Maßstab und Drehung der Karte, nur bei merklicher Änderung neu gesetzt.
    @State private var scale: Double?
    @State private var heading: Double = 0
    @State private var cross = CGPoint.zero
    /// Richtung der Geruchsfahnen; schwenkt beim Ändern des Windes.
    @State private var flagDegrees: Double?
    @State private var swing: Task<Void, Never>?

    private var kind: MapKind { MapKind(rawValue: kindRaw) ?? .standard }
    private var selected: Facility? { facilities.first { $0.id == selectedID } }
    private var currentRevier: Revier? { Ground.current(reviere, revierRaw) }
    private var seats: [Facility] { Ground.seats(facilities, in: reviere.count > 1 ? currentRevier : nil, wind: wind.direction) }
    private var place: Coord? { Ground.place(currentRevier, facilities) ?? location.last }

    // MARK: Maßstab

    /// Meter je Punkt, wenn das ganze Revier zu sehen ist (wie `frameCamera`).
    private var overviewScale: Double? {
        guard let b = currentRevier?.boundary, b.count >= 3 else { return nil }
        let r = Self.region(b)
        let k = cos(r.center.latitude * .pi / 180)
        return max(r.span.latitudeDelta * 111_320 / 760, r.span.longitudeDelta * 111_320 * k / 400)
    }

    private var currentScale: Double { scale ?? overviewScale ?? 8 }
    /// Nah genug, um einzelne Abschüsse und Sichtungen zu zeigen.
    private var isNear: Bool { currentScale <= min(3, (overviewScale ?? 5) * 0.6) }
    /// Länge der Geruchsfahne: 90 pt in der Revieransicht und näher, weiter weg schrumpft sie mit der Karte.
    private var flagMeters: Double { min(90 * min(currentScale, overviewScale ?? 5), 800) }

    /// Alles, was auf der Karte steht, schon entzerrt.
    private struct Marks {
        var facilities: [Facility] = []
        var names: [UUID: MapLayout.Spot] = [:]
        var widths: [UUID: CGFloat] = [:]
        var onPin: [UUID: Int] = [:]
        var harvests: [Dot<Harvest>] = []
        var sightings: [Dot<Sighting>] = []
    }

    private struct Dot<Entry: Identifiable>: Identifiable {
        var entry: Entry
        var count: Int
        var id: Entry.ID { entry.id }
    }

    private func marks() -> Marks {
        guard let origin = place ?? facilities.first?.coord ?? harvests.first?.coord ?? sightings.first?.coord else { return Marks() }
        let proj = MapProjection(origin: origin, metersPerPoint: currentScale, heading: heading)
        var m = Marks()
        var pins: [MapLayout.Pin] = []
        if showFacilities {
            let w = wind.direction
            let order = facilities.sorted {
                func rank(_ f: Facility) -> Int { f.id == selectedID ? 0 : f.kind.isSeat ? 1 + f.fit(w).rawValue : 9 }
                return (rank($0), $0.name) < (rank($1), $1.name)
            }
            for f in order {
                let width = MapName.width(f.name, fit: f.kind.isSeat ? f.fit(w) : .unknown)
                m.widths[f.id] = width
                pins.append(.init(id: f.id, center: proj.point(f.coord), radius: FacilityPin.radius(f, selected: f.id == selectedID), nameWidth: width))
            }
            pins = MapLayout.visible(pins)
            let borders = reviere.map(\.boundary).filter { $0.count >= 3 }.map { $0.map(proj.point) }
            m.names = MapLayout.names(pins, borders: borders)
            let ids = Set(pins.map(\.id))
            m.facilities = facilities.filter { ids.contains($0.id) }
        }
        let h = alwaysHarvests || isNear ? harvests : [], s = alwaysSightings || isNear ? sightings : []
        let dots = MapLayout.dots((h.map(\.coord) + s.map(\.coord)).map(proj.point), radius: 10, pins: pins)
        m.onPin = dots.onPin
        m.harvests = h.enumerated().compactMap { i, e in dots.shown[i].map { Dot(entry: e, count: $0) } }
        m.sightings = s.enumerated().compactMap { i, e in dots.shown[i + h.count].map { Dot(entry: e, count: $0) } }
        return m
    }

    var body: some View {
        ZStack(alignment: .top) {
            mapLayer
            VStack(spacing: PremiumMetrics.tight) {
                if let f = moving { moveBar(f) } else if drawing { drawBar } else { topBar }
                Spacer(minLength: 0)
                if !drawing, moving == nil {
                    if let s = selected { seatCard(s) } else { seatStrip }
                }
            }
            .padding(.horizontal, PremiumMetrics.outer)
            // Kartenlogo von Apple: endet 24 pt über der Leiste; 12 pt Luft darüber.
            .padding(.bottom, 36)
        }
        .mapScope(mapScope)
        .onAppear {
            frameCamera()
            flagDegrees = wind.direction?.scentDegrees
        }
        .task(id: currentRevier?.id) { await waitForMap() }
        .onChange(of: wind.direction) { _, d in turnFlags(to: d?.scentDegrees) }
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
        .alert(T("location.off.title"), isPresented: $askLocation) {
            Button(T("location.off.open")) { if let url = URL(string: UIApplication.openSettingsURLString) { openURL(url) } }
            Button(T("common.cancel"), role: .cancel) {}
        } message: {
            Text(T("location.off.message"))
        }
        .sheet(item: $editing) { f in FacilityForm(facility: f, start: nil) }
        .sheet(isPresented: $showWind) {
            // Karte bleibt darüber sichtbar: Die Fahnen schwenken beim Antippen einer Richtung.
            WindPicker().presentationDetents([.medium, .large])
                .presentationBackgroundInteraction(.enabled(upThrough: .medium))
        }
        .onAppear {
            if ScreenshotSupport.open == "seat" { selectedID = facilities.first { $0.kind.isSeat }?.id }
            if ScreenshotSupport.open == "wind" { showWind = true }
        }
    }

    // MARK: Karte

    private var mapLayer: some View {
        let m = marks()
        return MapReader { proxy in
            Map(position: $position, scope: mapScope) {
                if needsGround { ground }
                UserAnnotation()
                boundaries
                if showFacilities, !drawing, moving == nil { flags }
                if drawing { draftMarks }
                if showRings, let s = selected, s.kind.isSeat { rings(s) }
                entryMarks(m)
                facilityMarks(m)
            }
            .mapStyle(kind.style)
            // Eigene Knöpfe statt der Vorgabe: Die lag auf der Batterie-Anzeige.
            .mapControls {}
            .onMapCameraChange(frequency: .continuous) { ctx in cameraChanged(ctx, proxy) }
            .overlay {
                Color.clear.allowsHitTesting(false).reportCenter { cross = $0 }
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
    }

    private func cameraChanged(_ ctx: MapCameraUpdateContext, _ proxy: MapProxy) {
        focus.center = Coord(proxy.coordinate(under: cross) ?? ctx.region.center)
        if let mpp = proxy.metersPerPoint {
            focus.metersPerPoint = mpp
            if abs(mpp - (scale ?? 0)) > 0.04 * mpp { scale = mpp }
        }
        if abs(ctx.camera.heading - heading) > 4 { heading = ctx.camera.heading }
    }

    /// Kühler heller Grund, bis Apple die Karte geladen hat (sonst zeigt MapKit eine beige Fläche mit Raster).
    @MapContentBuilder private var ground: some MapContent {
        if let c = currentRevier?.center {
            let m = MKMapPoint(c.clCoordinate), d = 5_000_000.0  // rund 500 km in jede Richtung
            MapPolygon(points: [MKMapPoint(x: m.x - d, y: m.y - d), MKMapPoint(x: m.x + d, y: m.y - d),
                                MKMapPoint(x: m.x + d, y: m.y + d), MKMapPoint(x: m.x - d, y: m.y + d)])
                .foregroundStyle(AppRecipe.mapGround)
                .mapOverlayLevel(level: .aboveRoads)
        }
    }

    @MapContentBuilder private var boundaries: some MapContent {
        ForEach(reviere) { r in
            if r.boundary.count >= 3 {
                MapPolygon(coordinates: r.boundary.map(\.clCoordinate))
                    .foregroundStyle(AppRecipe.signal.opacity(0.05))
                    .stroke(kind == .standard ? AppRecipe.ink : AppRecipe.signal, lineWidth: 2.5)
            }
        }
    }

    /// Geruchsfahnen (Markenzeichen): Keil von 40° in Richtung der Witterung, am Ende auslaufende Bögen.
    @MapContentBuilder private var flags: some MapContent {
        if let w = wind.direction {
            let deg = flagDegrees ?? w.scentDegrees
            let length = flagMeters
            ForEach(facilities.filter(\.kind.isSeat)) { f in
                let c = f.coord
                let color = AppRecipe.flag(f.fit(w))
                MapPolygon(coordinates: Geo.wedge(c, bearing: deg, meters: length).map(\.clCoordinate))
                    .foregroundStyle(color.opacity(0.28))
                MapPolyline(coordinates: Geo.arc(c, bearing: deg, spread: 40, meters: length * 1.06).map(\.clCoordinate))
                    .stroke(color.opacity(0.5), lineWidth: 2)
                MapPolyline(coordinates: Geo.arc(c, bearing: deg, spread: 36, meters: length * 1.14).map(\.clCoordinate))
                    .stroke(color.opacity(0.32), lineWidth: 2)
                MapPolyline(coordinates: Geo.arc(c, bearing: deg, spread: 30, meters: length * 1.24).map(\.clCoordinate))
                    .stroke(color.opacity(0.16), lineWidth: 2)
            }
        }
    }

    @MapContentBuilder private var draftMarks: some MapContent {
        if draft.count >= 2 {
            MapPolyline(coordinates: (draft + [draft[0]]).map(\.clCoordinate))
                .stroke(AppRecipe.ink, lineWidth: 3)
        }
        ForEach(Array(draft.enumerated()), id: \.offset) { item in
            Annotation("", coordinate: item.element.clCoordinate) {
                Circle().fill(AppRecipe.ink).frame(width: 14, height: 14)
                    .overlay(Circle().stroke(.white, lineWidth: 2))
            }
        }
    }

    @MapContentBuilder private func rings(_ s: Facility) -> some MapContent {
        ForEach([100.0, 200.0, 300.0], id: \.self) { r in
            MapCircle(center: s.coord.clCoordinate, radius: r)
                .foregroundStyle(.clear)
                .stroke(kind == .standard ? AppRecipe.ink.opacity(0.55) : .white.opacity(0.85), style: StrokeStyle(lineWidth: 1.5, dash: [4, 4]))
        }
    }

    @MapContentBuilder private func entryMarks(_ m: Marks) -> some MapContent {
        ForEach(m.sightings) { d in
            Annotation(d.entry.species.title, coordinate: d.entry.coord.clCoordinate) {
                EntryDot(color: AppRecipe.onSignal, symbol: "eye", count: d.count)
            }
            .annotationTitles(.hidden)
        }
        ForEach(m.harvests) { d in
            Annotation(d.entry.displayName, coordinate: d.entry.coord.clCoordinate) {
                EntryDot(color: AppRecipe.signal, symbol: "scope", foreground: AppRecipe.onSignal, count: d.count)
            }
            .annotationTitles(.hidden)
        }
    }

    @MapContentBuilder private func facilityMarks(_ m: Marks) -> some MapContent {
        ForEach(m.facilities) { f in
            Annotation(f.name, coordinate: f.coord.clCoordinate) {
                Button { selectedID = f.id } label: {
                    FacilityPin(facility: f, wind: wind.direction, selected: f.id == selectedID,
                                name: m.names[f.id], nameWidth: m.widths[f.id] ?? 0, entries: m.onPin[f.id] ?? 0)
                }
                .buttonStyle(.plain)
            }
            .annotationTitles(.hidden)
        }
    }

    // MARK: Fahnen schwenken

    private func turnFlags(to target: Double?) {
        swing?.cancel()
        guard let target, let from = flagDegrees, !reduceMotion else {
            flagDegrees = target
            return
        }
        let delta = Self.shortestTurn(from: from, to: target)
        swing = Task { @MainActor in
            for i in 1...16 {
                try? await Task.sleep(for: .milliseconds(24))
                if Task.isCancelled { return }
                let t = 1 - pow(1 - Double(i) / 16, 3)
                flagDegrees = from + delta * t
            }
            flagDegrees = target
        }
    }

    /// Kürzester Drehweg in Grad (−180 … 180).
    nonisolated static func shortestTurn(from: Double, to: Double) -> Double {
        let d = (to - from).truncatingRemainder(dividingBy: 360)
        return d > 180 ? d - 360 : d < -180 ? d + 360 : d
    }

    // MARK: Karte geladen?

    private var needsGround: Bool {
        guard let id = currentRevier?.id.uuidString else { return false }
        return !loadedRaw.split(separator: ",").contains(Substring(id))
    }

    /// Fragt Apple nach einem kleinen Bild derselben Gegend. Kommt es, ist die Karte da und der Grund verschwindet; sonst alle 10 Sekunden erneut.
    private func waitForMap() async {
        while needsGround, !Task.isCancelled {
            guard let revier = currentRevier, revier.boundary.count >= 3 else { return }
            let options = MKMapSnapshotter.Options()
            options.region = Self.region(revier.boundary)
            options.size = CGSize(width: 200, height: 400)
            if (try? await MKMapSnapshotter(options: options).start()) != nil {
                try? await Task.sleep(for: .milliseconds(500))
                loadedRaw += (loadedRaw.isEmpty ? "" : ",") + revier.id.uuidString
                return
            }
            try? await Task.sleep(for: .seconds(10))
        }
    }

    // MARK: Kopfzeile

    /// Links Revier und Wind, rechts Standort und Ebenen übereinander, je 44 pt, 12 pt unter der Statusleiste.
    private var topBar: some View {
        VStack(alignment: .leading, spacing: PremiumMetrics.tight) {
            HStack(alignment: .top, spacing: PremiumMetrics.tight) {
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
                Spacer(minLength: 0)
                roundButton("location", label: T("map.locate"), action: showMyLocation)
            }
            HStack(alignment: .top, spacing: PremiumMetrics.tight) {
                if reviere.isEmpty, facilities.isEmpty {
                    Button { onEntry(.revier, nil, nil) } label: {
                        Label(T("map.empty"), systemImage: "pencil.and.outline").frame(maxWidth: .infinity)
                    }
                    .buttonStyle(.primary)
                } else {
                    windHead
                }
                VStack(spacing: PremiumMetrics.tight) {
                    Menu {
                        Picker(T("map.kind"), selection: $kindRaw) {
                            ForEach(MapKind.allCases) { Text($0.title).tag($0.rawValue) }
                        }
                        Toggle(T("map.layer.facilities"), isOn: $showFacilities)
                        Section(T("map.layer.note")) {
                            Toggle(T("map.layer.harvests"), isOn: $alwaysHarvests)
                            Toggle(T("map.layer.sightings"), isOn: $alwaysSightings)
                        }
                    } label: { roundLabel("square.3.layers.3d") }
                        .accessibilityLabel(T("map.layers"))
                    MapCompass(scope: mapScope)
                }
                .frame(width: 44)
            }
        }
        .padding(.top, 12)
    }

    private func roundButton(_ symbol: String, label: String, action: @escaping () -> Void) -> some View {
        Button(action: action) { roundLabel(symbol) }
            .buttonStyle(.plain)
            .accessibilityLabel(label)
    }

    private func roundLabel(_ symbol: String) -> some View {
        Image(systemName: symbol)
            .font(.system(size: 18, weight: .medium))
            .foregroundStyle(.primary)
            .frame(width: 44, height: 44)
            .background(.regularMaterial, in: Circle())
    }

    private func showMyLocation() {
        if location.status == .denied || location.status == .restricted {
            askLocation = true
        } else {
            location.request()
            withAnimation { position = .userLocation(fallback: position) }
        }
    }

    // MARK: Wind-Kopf (Entwürfe v3 Platz 1 „Daumen-Karte“)

    /// Eine feine Karte oben: Wind groß, wie viele Sitze heute passen, bis wann Büchsenlicht ist und von wann der Wind stammt.
    private var windHead: some View {
        let dusk = place.flatMap { Astro.day(now, lat: $0.lat, lon: $0.lon).civilDusk }
        let good = seats.filter { $0.fit(wind.direction) == .good }.count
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
                        Text("\(w.title) \(wind.strength) · \(good == 0 ? T("map.fitNone") : good == 1 ? T("map.fitOne") : T("map.fitShort", good))")
                            .font(JKFont.heading(20)).foregroundStyle(.primary).lineLimit(2).minimumScaleFactor(0.8)
                    } else {
                        Text(T("wind.choose")).font(JKFont.heading(20)).foregroundStyle(.primary)
                    }
                    if let dusk {
                        Text("\(T("sit.lightUntil")) \(dusk.clock)").jkRole(.note).foregroundStyle(.secondary)
                    }
                    if let state = wind.stateText {
                        Text(state).jkRole(.note).foregroundStyle(.secondary)
                    }
                }
                .multilineTextAlignment(.leading)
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
        ScrollView(.horizontal, showsIndicators: false) {
            HStack(spacing: 8) {
                ForEach(seats) { f in
                    Button { select(f) } label: {
                        HStack(spacing: 10) {
                            WindCompass(good: f.goodWinds, wind: wind.direction, size: 32)
                            VStack(alignment: .leading, spacing: 2) {
                                Text(f.name).jkRole(.bodyStrong).foregroundStyle(.primary).lineLimit(1)
                                Text(f.fit(wind.direction).title).jkRole(.note).foregroundStyle(.secondary)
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
        .allowsHitTesting(!seats.isEmpty)
    }

    private func select(_ f: Facility) {
        selectedID = f.id
        showRings = false
    }

    // MARK: Sitz-Karte

    /// Name und Urteil groß, darunter ein Satz, ein Hauptknopf; alles andere unter „…“.
    private func seatCard(_ f: Facility) -> some View {
        let fit = f.fit(wind.direction)
        return VStack(alignment: .leading, spacing: 12) {
            HStack(alignment: .top, spacing: 0) {
                VStack(alignment: .leading, spacing: 4) {
                    HStack(spacing: 6) {
                        if f.kind.isSeat {
                            Text("\(f.name) · \(Text(fit.title).foregroundStyle(fit == .unknown ? Color.secondary : AppRecipe.color(fit)))")
                        } else {
                            Text(f.name)
                        }
                    }
                    .font(JKFont.heading(22)).lineLimit(2).minimumScaleFactor(0.7)
                    Text(f.kind.isSeat ? f.windAdvice(wind.direction) : f.kindAndCheck).font(.system(size: 15)).foregroundStyle(.secondary)
                    if let last = lastText(f) { Text(last).jkRole(.note).foregroundStyle(.secondary) }
                }
                Spacer(minLength: 8)
                Menu {
                    Button { onEntry(.harvest, f.coord, f.id) } label: { Label(T("seat.harvest"), systemImage: "scope") }
                    Button { onEntry(.sighting, f.coord, f.id) } label: { Label(T("seat.sighting"), systemImage: "eye") }
                    if f.kind.isSeat { Toggle(isOn: $showRings) { Label(T("seat.rings"), systemImage: "circle.circle") } }
                    Divider()
                    Button { moving = f; selectedID = nil } label: { Label(T("move.button"), systemImage: "arrow.up.and.down.and.arrow.left.and.right") }
                    Button { editing = f } label: { Label(T("facility.edit"), systemImage: "pencil") }
                } label: {
                    Image(systemName: "ellipsis").font(.body.weight(.semibold)).foregroundStyle(.primary)
                        .frame(width: 44, height: 44).contentShape(Rectangle())
                }
                .accessibilityLabel(T("seat.more"))
                Button { selectedID = nil } label: {
                    Image(systemName: "xmark").font(.body.weight(.semibold)).foregroundStyle(.secondary)
                        .frame(width: 44, height: 44).contentShape(Rectangle())
                }
                .buttonStyle(.plain)
                .accessibilityLabel(T("common.close"))
            }
            Button {
                if f.kind.isSeat {
                    plan.choose(f.id)
                    onSit()
                } else {
                    f.lastCheck = now
                    try? context.save()
                }
            } label: {
                Text(f.kind.isSeat ? T("seat.sitHere") : T("facility.checkNow"))
                    .font(JKFont.bodyStrong).foregroundStyle(AppRecipe.onInk)
                    .frame(maxWidth: .infinity, minHeight: 52)
                    .background(AppRecipe.ink, in: Capsule())
            }
            .buttonStyle(.plain)
        }
        .padding(PremiumMetrics.outer)
        .jkCard()
    }

    private func lastText(_ f: Facility) -> String? {
        var parts: [String] = []
        if let h = harvests.first(where: { $0.facilityID == f.id }) { parts.append(T("seat.lastHarvest", h.displayName, h.date.shortDay)) }
        if let s = sightings.first(where: { $0.facilityID == f.id }) { parts.append(T("seat.lastSighting", s.count, s.species.title, s.date.shortDay)) }
        return parts.isEmpty ? nil : parts.joined(separator: " · ")
    }

    // MARK: Revier zeichnen

    private var drawBar: some View {
        VStack(alignment: .leading, spacing: PremiumMetrics.tight) {
            Text(T("draw.title")).jkRole(.bodyStrong)
            Text(T("draw.hint", draft.count)).jkRole(.note).foregroundStyle(.secondary)
            Button { if let c = focus.center { draft.append(c) } } label: {
                Label(T("draw.setHere"), systemImage: "scope").frame(maxWidth: .infinity)
            }
            .buttonStyle(.bordered)
            .disabled(focus.center == nil)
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
                Button { if let c = focus.center { move(f, to: c) } } label: { Label(T("move.here"), systemImage: "scope") }
                    .buttonStyle(.borderedProminent)
                    .disabled(focus.center == nil)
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
        var r = Self.region(b)
        if let zoom = ScreenshotSupport.zoom {
            r.span = MKCoordinateSpan(latitudeDelta: r.span.latitudeDelta * zoom, longitudeDelta: r.span.longitudeDelta * zoom)
        }
        position = .region(r)
    }

    /// Ausschnitt mit Luft um die Grenze.
    private static func region(_ b: [Coord]) -> MKCoordinateRegion {
        let lats = b.map(\.lat), lons = b.map(\.lon)
        let center = CLLocationCoordinate2D(latitude: (lats.min()! + lats.max()!) / 2, longitude: (lons.min()! + lons.max()!) / 2)
        return MKCoordinateRegion(center: center, span: MKCoordinateSpan(latitudeDelta: (lats.max()! - lats.min()!) * 1.6,
                                                                          longitudeDelta: (lons.max()! - lons.min()!) * 1.6))
    }
}

/// Wind für heute wählen, von Hand oder aus Apple Wetter.
struct WindPicker: View {
    @Environment(WindStore.self) private var wind
    @Environment(\.dismiss) private var dismiss
    @Query(sort: \Revier.created) private var reviere: [Revier]
    @Query(sort: \Facility.name) private var facilities: [Facility]
    @AppStorage(Ground.storageKey) private var revierRaw = ""
    @AppStorage(WindStore.forecastKey) private var forecast = false
    @Environment(\.colorScheme) private var scheme

    /// Nur der Ort des Reviers (oder des ersten Sitzes) geht an Apple, nie der eigene Standort.
    private var place: Coord? { Ground.place(Ground.current(reviere, revierRaw), facilities) }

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
                    Stepper(T("wind.strength", wind.strength), value: Binding(get: { wind.strength }, set: { wind.set(strength: $0) }), in: 0...8)
                } header: {
                    Text(T("wind.from"))
                } footer: {
                    Text([wind.stateText, T("wind.footer")].compactMap { $0 }.joined(separator: "\n"))
                }
                // Aufgabe 30: Wind aus Apple Wetter, nur auf Wunsch (Datenblatt: gerundeter Ort an Apple).
                Section {
                    Toggle(T("wind.forecast"), isOn: $forecast)
                        .onChange(of: forecast) { _, on in if on { load() } }
                    if forecast {
                        if wind.loading {
                            HStack(spacing: 10) { ProgressView(); Text(T("wind.loading")).foregroundStyle(.secondary) }
                        } else if place == nil {
                            Text(T("wind.needsPlace")).foregroundStyle(.secondary)
                        } else if wind.failed {
                            VStack(alignment: .leading, spacing: 4) {
                                Label(T("wind.failed"), systemImage: "exclamationmark.triangle").jkRole(.bodyStrong)
                                Text(T("wind.failed.d")).jkRole(.note).foregroundStyle(.secondary)
                            }
                            Button(T("wind.retry"), action: load)
                        }
                    }
                    if let a = wind.attribution, wind.fromForecast || !wind.hours.isEmpty {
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

    private func load() {
        guard let place else { return }
        Task { await wind.refresh(at: place, force: true) }
    }
}

extension WindStore {
    /// „Stand 16:40 · Apple Wetter“ bzw. der Fehlersatz, wenn kein Wert da ist.
    var stateText: String? {
        if let stamp, direction != nil {
            return T("wind.stamp", stamp.clock, fromForecast ? T("wind.source.apple") : T("wind.source.hand"))
        }
        return failed ? T("wind.failed") : nil
    }
}

extension Facility {
    /// Ein Satz zum heutigen Wind: „Wind SW passt“, „Besser bei W oder NW“ oder „Gut bei W oder NW“.
    func windAdvice(_ wind: WindDir?) -> String {
        guard !goodWinds.isEmpty else { return T("seat.noWinds") }
        let list = goodWinds.map(\.title).formatted(.list(type: .or).locale(LanguageChoice.locale))
        guard let wind else { return T("seat.goodAt", list) }
        return fit(wind) == .good ? T("seat.fits", wind.title) : T("seat.betterAt", list)
    }

    var kindAndCheck: String { kind.title + (lastCheck.map { " · " + T("seat.checked", $0.shortDay) } ?? "") }
}
