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
/// Sitz-Ampel-Reihe unten, Sitze mit Geruchsfahne, Strecke und Sichtungen.
/// Langer Druck setzt einen Punkt (wie beim Abgleich onX), Tipp auf einen Sitz zeigt alles für den Ansitz.
/// Designprüfung 22.12.: D1 (Knöpfe unter der Statusleiste, Logo frei), D2 (Geruchsfahne), D3 (keine Zeichenhaufen), D4 (Sitzkarte).
struct MapScreen: View {
    let drawRequest: Int
    let onEntry: (EntryKind, Coord?, UUID?) -> Void

    @Environment(\.modelContext) private var context
    @Environment(WindStore.self) private var wind
    @Environment(CoreServices.self) private var core
    @Environment(LocationProvider.self) private var location
    @Environment(MapFocus.self) private var focus
    @Query(sort: \Revier.created) private var reviere: [Revier]
    @Query(sort: \Facility.name) private var facilities: [Facility]
    @Query(sort: \Harvest.date, order: .reverse) private var harvests: [Harvest]
    @Query(sort: \Sighting.date, order: .reverse) private var sightings: [Sighting]

    @AppStorage("map.kind") private var kindRaw = MapKind.standard.rawValue
    @AppStorage("map.facilities") private var showFacilities = true
    // D3: Abschüsse und Sichtungen nur auf Wunsch oder beim Hineinzoomen (neue Schlüssel, damit die Vorgabe „aus“ gilt).
    @AppStorage("map.harvests.on") private var showHarvests = false
    @AppStorage("map.sightings.on") private var showSightings = false
    @AppStorage("map.revier") private var revierRaw = ""

    @Namespace private var mapScope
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
    /// Sichtbare Höhe der Karte in Grad Breite (klein = nah).
    @State private var span: Double = 1
    @State private var mapSize: CGSize = .zero
    /// Gesetzt: die Grenze dieses Reviers wird neu gezeichnet.
    @State private var redrawing: Revier?
    @State private var locationDenied = false

    private var kind: MapKind { MapKind(rawValue: kindRaw) ?? .standard }
    private var selected: Facility? { facilities.first { $0.id == selectedID } }
    private var currentRevier: Revier? { reviere.first { $0.id.uuidString == revierRaw } ?? reviere.first }
    /// Sitze des gewählten Reviers (mit Premium kann es mehrere geben): nur für sie gelten Wind und Licht im Kopf.
    private var revierSeats: [Facility] { facilities.filter { $0.kind.isSeat && $0.belongs(to: currentRevier, known: reviere) } }
    private var seatsGood: Int { revierSeats.filter { $0.fit(wind.direction) == .good }.count }
    /// Nah genug für Einzelheiten (etwa 1 km sichtbar).
    private var near: Bool { span < 0.010 }
    private var lineColor: Color { kind == .standard ? AppRecipe.ink : .white }
    /// Auf der Karte steht gerade ein eigener Hauptknopf; das Plus der Leiste tritt dann zurück.
    private var ownsMainButton: Bool { drawing || moving != nil || selected != nil || reviere.isEmpty }

    /// Alles außerhalb der eigenen Reviere liegt unter einem Schleier: das Revier steht als eigenes Bild auf der Karte.
    private var veil: MKPolygon? {
        let grounds = reviere.map(\.boundary).filter { $0.count >= 3 }
        let all = grounds.flatMap { $0 }
        guard span < 1.5, let minLat = all.map(\.lat).min(), let maxLat = all.map(\.lat).max(),
              let minLon = all.map(\.lon).min(), let maxLon = all.map(\.lon).max() else { return nil }
        let south = max(minLat - 2, -85), north = min(maxLat + 2, 85), west = max(minLon - 3, -179), east = min(maxLon + 3, 179)
        let frame = [
            CLLocationCoordinate2D(latitude: south, longitude: west), CLLocationCoordinate2D(latitude: south, longitude: east),
            CLLocationCoordinate2D(latitude: north, longitude: east), CLLocationCoordinate2D(latitude: north, longitude: west)
        ]
        let holes = grounds.map { points -> MKPolygon in
            let corners = points.map(\.clCoordinate)
            return MKPolygon(coordinates: corners, count: corners.count)
        }
        return MKPolygon(coordinates: frame, count: frame.count, interiorPolygons: holes)
    }
    private var veilColor: Color { kind == .standard ? AppRecipe.page.opacity(0.62) : .black.opacity(0.42) }

    var body: some View {
        ZStack(alignment: .top) {
            MapReader { proxy in
                let hidden = hiddenNames(proxy)
                Map(position: $position, scope: mapScope) {
                    UserAnnotation()
                    if !drawing, let veil {
                        MapPolygon(veil).foregroundStyle(veilColor)
                    }
                    ForEach(reviere) { r in
                        if r.boundary.count >= 3 {
                            MapPolygon(coordinates: r.boundary.map(\.clCoordinate))
                                .foregroundStyle(.clear)
                                .stroke(lineColor, lineWidth: 3)
                        }
                    }
                    // Witterungsfahne je Sitz, dieselbe Form wie in allen gezeichneten Revieren (`ScentPlume`).
                    if let w = wind.direction, showFacilities, !drawing {
                        scent(w)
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
                    if showHarvests || near {
                        ForEach(harvests) { h in
                            Annotation(h.displayName, coordinate: h.coord.clCoordinate) {
                                EntryDot(color: AppRecipe.ink, symbol: "scope", foreground: AppRecipe.onInk, size: 20)  // Blindtest R5: kein „x“ (wirkte wie Schließen)
                            }
                            .annotationTitles(.hidden)
                        }
                    }
                    if showSightings || near {
                        ForEach(sightings) { s in
                            Annotation(s.species.title, coordinate: s.coord.clCoordinate) {
                                EntryDot(color: AppRecipe.card, symbol: "eye", foreground: AppRecipe.ink, size: 20)
                            }
                            .annotationTitles(.hidden)
                        }
                    }
                    if showFacilities {
                        ForEach(facilities) { f in
                            Annotation(f.name, coordinate: f.coord.clCoordinate) {
                                Button { selectedID = f.id } label: {
                                    FacilityPin(facility: f, wind: wind.direction, selected: f.id == selectedID,
                                                showName: f.id == selectedID || !hidden.contains(f.id))  // D17: jedes Zeichen beschriftet, Überdeckung blendet aus
                                }
                                .buttonStyle(.plain)
                            }
                            .annotationTitles(.hidden)
                        }
                    }
                }
                .mapStyle(kind.style)
                // D1: keine Knöpfe von Apple oben rechts (lagen auf der Batterie); eigene Knöpfe stehen unter der Statusleiste.
                .mapControls { MapCompass().mapControlVisibility(.hidden) }
                .onMapCameraChange(frequency: .continuous) { ctx in
                    let c = Crosshair.coordinate(proxy, size: mapSize) ?? Coord(ctx.region.center)
                    mapCenter = c
                    span = ctx.region.span.latitudeDelta
                    focus.center = span < 0.05 ? c : nil  // Lauf 4: nur nah genug (etwa 5 km) gilt die Kartenmitte als Ort
                }
                .onGeometryChange(for: CGSize.self) { $0.size } action: { mapSize = $0 }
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

            VStack(spacing: PremiumMetrics.row) {
                if !drawing, moving == nil, !reviere.isEmpty { topBar }
                Spacer()
                // Alles zum Tippen steht unten beim Daumen.
                if let f = moving {
                    moveBar(f)
                } else if drawing {
                    drawBar
                } else if reviere.isEmpty {
                    mapButtons
                    firstRevier
                } else if let s = selected {
                    seatCard(s)
                } else {
                    mapButtons
                    seatStrip
                }
            }
            // Auf der Karte wächst die Schrift nur begrenzt, sonst verdecken die Felder das Revier. Dieselben Angaben stehen groß im Reiter „Ansitz“.
            .dynamicTypeSize(...DynamicTypeSize.xxxLarge)
            .padding(.horizontal, 12)
            // D1: untere Karten 12 pt über dem Karten-Logo von Apple, damit es ganz lesbar bleibt.
            .padding(.bottom, 46)
        }
        .mapScope(mapScope)
        .onAppear(perform: frameCamera)
        // Datenschutz: an Apple Wetter geht nur der gerundete Reviermittelpunkt, nie der eigene Standort.
        // Läuft neu, wenn ein anderes Revier gewählt, seine Grenze geändert oder es gelöscht wird.
        .task(id: currentRevier?.center) {
            if let c = currentRevier?.center { await wind.refresh(at: c) } else { wind.forgetPlace() }
        }
        .onChange(of: ownsMainButton, initial: true) { _, owns in focus.hidesPlus = owns }
        .onChange(of: drawRequest) { _, _ in startDrawing() }
        .onChange(of: currentRevier?.id) { _, _ in frameCamera() }
        .confirmationDialog(T("map.press.title"), isPresented: Binding(get: { pressed != nil }, set: { if !$0 { pressed = nil } }),
                            titleVisibility: .visible, presenting: pressed) { place in
            // `presenting` hält den Punkt fest, auch wenn der Dialog ihn beim Schließen schon zurückgesetzt hat.
            Button(T("entry.harvest")) { onEntry(.harvest, place, nil) }
            Button(T("entry.sighting")) { onEntry(.sighting, place, nil) }
            Button(T("entry.facility")) { onEntry(.facility, place, nil) }
            Button(T("common.cancel"), role: .cancel) {}
        }
        .alert(T("location.off.title"), isPresented: $locationDenied) {
            Button(T("location.off.settings")) {
                if let url = URL(string: UIApplication.openSettingsURLString) { UIApplication.shared.open(url) }
            }
            Button(T("common.cancel"), role: .cancel) {}
        } message: {
            Text(T("location.off.message"))
        }
        .alert(T("draw.name.title"), isPresented: $askName) {
            TextField(T("draw.name.placeholder"), text: $newName)
            Button(T("common.save"), action: saveRevier)
            Button(T("common.cancel"), role: .cancel) {}
        } message: {
            Text(T("draw.name.message", Geo.hectares(draft).whole))
        }
        .sheet(item: $editing) { f in FacilityForm(facility: f, start: nil) }
        .sheet(isPresented: $showWind) { WindPicker().presentationDetents([.large]) }
        .onChange(of: facilities.count, initial: true) { _, _ in
            guard ScreenshotSupport.open != nil else { return }
            if ScreenshotSupport.open == "seat", selectedID == nil { selectedID = facilities.first { $0.name == DemoData.photoSeat }?.id ?? facilities.first { $0.kind.isSeat }?.id }
            if ScreenshotSupport.open == "wind" { showWind = true }
        }
    }

    // MARK: Kopfzeile

    /// Ein Feld für alles, was heute zählt: Revier, passende Sitze, Wind mit Uhrzeit und Büchsenlicht.
    private var topBar: some View {
        VStack(alignment: .leading, spacing: 0) {
            revierMenu
            // Jede Minute neu: „bis 16:00“ wird nach dem Lichtende zu „wieder ab 7:38“.
            TimelineView(.periodic(from: .now, by: 60)) { _ in windButton }
            if wind.fromForecast, wind.direction != nil {
                WeatherCredit().padding(.horizontal, 16).padding(.bottom, 12)
            }
        }
        .jkCard()
        .padding(.top, 8)
    }

    private var revierMenu: some View {
        Menu {
            ForEach(reviere) { r in
                Button { revierRaw = r.id.uuidString } label: {
                    if r.id == currentRevier?.id { Label(r.name, systemImage: "checkmark") } else { Text(r.name) }
                }
            }
            Divider()
            if let current = currentRevier {
                Button { startDrawing(redraw: current) } label: { Label(T("draw.redo"), systemImage: "arrow.triangle.2.circlepath") }
            }
            Button { onEntry(.revier, nil, nil) } label: { Label(T("entry.revier"), systemImage: "pencil.and.outline") }
        } label: {
            HStack(spacing: 5) {
                Text(currentRevier?.name ?? T("map.noRevier")).font(JKFont.sub).lineLimit(1)
                Image(systemName: "chevron.down").font(.caption.weight(.semibold))
            }
            .foregroundStyle(Color.readableSecondary)
            .padding(.leading, 16).padding(.trailing, 24)
            .frame(minHeight: 44)
            .contentShape(Rectangle())
        }
    }

    /// Kartenart und Standort, je 56 pt, rechts unten beim Daumen.
    private var mapButtons: some View {
        HStack(alignment: .bottom) {
            MapScaleView(scope: mapScope)
            Spacer()
            VStack(spacing: 10) {
                MapCompass(scope: mapScope)
                Menu {
                    Picker(T("map.kind"), selection: $kindRaw) {
                        ForEach(MapKind.allCases) { Text($0.title).tag($0.rawValue) }
                    }
                    Toggle(T("map.layer.facilities"), isOn: $showFacilities)
                    Toggle(T("map.layer.harvests"), isOn: $showHarvests)
                    Toggle(T("map.layer.sightings"), isOn: $showSightings)
                } label: {
                    roundButton("square.3.layers.3d")
                }
                .accessibilityLabel(T("map.layers"))
                Button(action: locate) { roundButton("location") }
                    .accessibilityLabel(T("map.locate"))
            }
        }
    }

    /// Noch kein Revier: was es bringt und der eine Knopf dazu.
    private var firstRevier: some View {
        VStack(alignment: .leading, spacing: 14) {
            Text(T("map.empty.title")).font(JKFont.heading(24)).foregroundStyle(AppRecipe.ink)
            Text(T("map.empty.message")).font(JKFont.body).foregroundStyle(Color.readableSecondary)
            Button(T("map.empty")) { onEntry(.revier, nil, nil) }.buttonStyle(.jkPrimary)
        }
        .fixedSize(horizontal: false, vertical: true)
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(18)
        .jkCard()
    }

    private func locate() {
        if location.isDenied { locationDenied = true; return }
        location.request()
        position = .userLocation(fallback: position)
    }

    private func roundButton(_ symbol: String) -> some View {
        Image(systemName: symbol)
            .font(.system(size: 21, weight: .medium))
            .foregroundStyle(AppRecipe.ink)
            .frame(width: 56, height: 56)
            .background(AppRecipe.card, in: Circle())
            .overlay(Circle().strokeBorder(AppRecipe.hairline, lineWidth: 1))
            .contentShape(Circle())
    }

    // MARK: Wind-Kopf

    private var windButton: some View {
        let center = currentRevier?.center ?? location.last
        let light = center.flatMap { Astro.light(ScreenshotSupport.now, lat: $0.lat, lon: $0.lon) }.map(\.line)
        // P1: Uhrzeit des Windes zeigen („Stand 16:40“), damit niemand mit altem Wind ansitzt.
        let stamp = wind.direction == nil ? nil : wind.updatedAt.map { T(wind.fromForecast ? "wind.asOf.apple" : "wind.asOf", $0.clock) }
        let windLine = wind.direction.map { dir in
            [T("map.wind", WindText.short(dir, wind.strength)), stamp].compactMap { $0 }.joined(separator: " · ")
        }
        return Button { showWind = true } label: {
            HStack(spacing: 14) {
                WindCompass(good: [], wind: wind.direction, size: 60, neutral: true)
                    .accessibilityHidden(true)
                VStack(alignment: .leading, spacing: 2) {
                    Text(headTitle).font(JKFont.heading(23)).foregroundStyle(AppRecipe.ink)
                        .padding(.bottom, 2)
                    if let windLine { Text(windLine) }
                    if let light { Text(light) }
                }
                .font(JKFont.sub).monospacedDigit().foregroundStyle(Color.readableSecondary)
                .multilineTextAlignment(.leading)
                .fixedSize(horizontal: false, vertical: true)
                Spacer(minLength: 0)
            }
            .padding(.horizontal, 16).padding(.bottom, 16)
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .accessibilityElement(children: .combine)
        .accessibilityHint(T("wind.choose"))
    }

    /// Die eine Aussage oben: wie viele Sitze heute passen. Ohne Wind oder ohne Sitze der nächste Schritt.
    private var headTitle: String {
        guard wind.direction != nil else { return T(wind.forecastFailed ? "wind.unavailable.short" : "wind.choose") }
        if revierSeats.isEmpty { return T("sit.noSeats.title") }
        return seatsGood == 0 ? T("map.fitNone") : seatsGood == 1 ? T("map.fitOne") : T("map.fitShort", seatsGood)
    }

    /// Fahnen aller Sitze: Lagen übereinander ergeben das Auslaufen, darüber die Windfäden.
    @MapContentBuilder private func scent(_ w: WindDir) -> some MapContent {
        ForEach(facilities.filter { $0.kind.isSeat }) { f in
            ForEach(Array(ScentPlume.layers.enumerated()), id: \.offset) { item in
                MapPolygon(coordinates: plume(ScentPlume.outline, f.coord, w, scale: item.element.scale, closes: true))
                    .foregroundStyle(scentColor(f, w).opacity(item.element.opacity))
            }
            ForEach(Array(ScentPlume.threads.enumerated()), id: \.offset) { item in
                MapPolyline(coordinates: plume(item.element, f.coord, w, scale: 1, closes: false))
                    .stroke(kind == .standard ? scentColor(f, w).opacity(0.85) : Color.white.opacity(0.9), lineWidth: 1.5)
            }
        }
    }

    private func scentColor(_ f: Facility, _ w: WindDir) -> Color {
        let fit = f.fit(w)
        return fit == .unknown ? lineColor : AppRecipe.flagColor(fit)
    }

    private func plume(_ shape: [CGPoint], _ seat: Coord, _ dir: WindDir, scale: Double, closes: Bool) -> [CLLocationCoordinate2D] {
        let points = ScentPlume.coords(shape, from: seat, bearing: dir.scentDegrees, meters: ScentFlag.length * scale)
        return ((closes ? [seat] : []) + points).map(\.clCoordinate)
    }

    // MARK: Sitz-Ampel-Reihe (Markenzeichen 2)

    /// Alle Sitze nach heutigem Wind sortiert, als Reihe feiner Karten über der Menüleiste; Tippen wählt den Sitz auf der Karte.
    private var seatStrip: some View {
        let seats = SeatRanking.sorted(revierSeats, wind: wind.direction)
        return ScrollView(.horizontal, showsIndicators: false) {
            HStack(spacing: 8) {
                ForEach(seats) { f in
                    let fit = f.fit(wind.direction)
                    Button { selectedID = f.id } label: {
                        HStack(spacing: 10) {
                            WindCompass(good: f.goodWinds, wind: wind.direction, size: 46)
                            VStack(alignment: .leading, spacing: 1) {
                                Text(f.name).font(JKFont.bodyStrong).foregroundStyle(AppRecipe.ink).lineLimit(1)
                                Text(fit.title).font(JKFont.sub.weight(.semibold)).foregroundStyle(AppRecipe.color(fit))
                            }
                        }
                        .padding(.leading, 12).padding(.trailing, 18).padding(.vertical, 10)
                        .frame(minHeight: 72, alignment: .leading)
                        .jkCard()
                    }
                    .buttonStyle(.plain)
                    .accessibilityElement(children: .combine)
                }
            }
            .padding(.horizontal, 12)
        }
        .padding(.horizontal, -12)
        // Weiches Ausblenden an den Rändern (Blindtest Runde 2, Nr. 4): zeigt, dass die Reihe weitergeht, ohne harte Kante.
        .mask(
            LinearGradient(stops: [.init(color: .clear, location: 0), .init(color: .black, location: 0.04),
                                   .init(color: .black, location: 0.96), .init(color: .clear, location: 1)],
                           startPoint: .leading, endPoint: .trailing)
        )
        .frame(height: seats.isEmpty ? 0 : nil)
    }

    // MARK: Sitz-Karte (D4: zwei Zeilen, ein beschrifteter Hauptknopf, Rest unter „…“)

    private func seatCard(_ f: Facility) -> some View {
        let fit = f.fit(wind.direction)
        let lastHarvest = harvests.first { $0.facilityID == f.id }
        let lastSighting = sightings.first { $0.facilityID == f.id }
        return VStack(alignment: .leading, spacing: 14) {
            HStack(alignment: .top, spacing: 14) {
                if f.kind.isSeat {
                    WindCompass(good: f.goodWinds, wind: wind.direction, size: 76).accessibilityHidden(true)
                }
                VStack(alignment: .leading, spacing: 2) {
                    Text(f.name).font(JKFont.heading(24)).foregroundStyle(AppRecipe.ink)
                    if f.kind.isSeat, fit != .unknown {
                        Text(fit.title).font(JKFont.bodyStrong).foregroundStyle(AppRecipe.color(fit))
                    }
                    Text(seatLine(f)).font(JKFont.sub).foregroundStyle(Color.readableSecondary)
                }
                .fixedSize(horizontal: false, vertical: true)
                Spacer(minLength: 0)
                Button { selectedID = nil } label: {
                    Image(systemName: "xmark").font(.system(size: 19, weight: .semibold)).frame(width: 52, height: 52)
                        .contentShape(Rectangle())
                }
                .foregroundStyle(AppRecipe.ink)
                .accessibilityLabel(T("common.close"))
                .padding(.top, -12).padding(.trailing, -12)
            }
            HStack(spacing: 10) {
                // Nachprüfung D4: „Abschuss hier“ nur an Sitzen; an Kirrung oder Wildkamera ist der Hauptknopf „Sichtung hier“ (ohne Sitz).
                Button { f.kind.isSeat ? onEntry(.harvest, f.coord, f.id) : onEntry(.sighting, f.coord, nil) } label: {
                    Text(T(f.kind.isSeat ? "seat.harvest" : "seat.sighting"))
                }
                .buttonStyle(.jkPrimary)
                Menu {
                    if f.kind.isSeat {
                        Toggle(isOn: $showRings) { Label(T("seat.rings"), systemImage: "circle.circle") }
                    }
                    if f.kind.isSeat {
                        Button { onEntry(.sighting, f.coord, f.id) } label: { Label(T("seat.sighting"), systemImage: "eye") }
                    }
                    Button { moving = f; selectedID = nil } label: { Label(T("move.button"), systemImage: "arrow.up.and.down.and.arrow.left.and.right") }
                    Button { editing = f } label: { Label(T("facility.edit"), systemImage: "pencil") }
                } label: {
                    Image(systemName: "ellipsis").font(.system(size: 20, weight: .semibold)).foregroundStyle(AppRecipe.ink)
                        .frame(width: 60, height: 60)
                        .overlay(Circle().strokeBorder(AppRecipe.chipLine, lineWidth: 1.5))
                        .contentShape(Circle())
                }
                .accessibilityLabel(T("seat.more"))
            }
            if lastHarvest != nil || lastSighting != nil {
                Text(lastText(lastHarvest, lastSighting)).jkRole(.note).foregroundStyle(Color.readableSecondary)
            }
        }
        .padding(18)
        .jkCard()
    }

    /// Nachprüfung D3: Namen, die sich auf dem Bildschirm überdecken würden, ausblenden – passende Sitze haben Vorrang.
    private func hiddenNames(_ proxy: MapProxy) -> Set<UUID> {
        let order = facilities.sorted { ($0.kind.isSeat ? 0 : 1, $0.fit(wind.direction)) < ($1.kind.isSeat ? 0 : 1, $1.fit(wind.direction)) }
        // Lauf 4 (D19): Pins und der Auswahlring zählen als Hindernis, Abstand 6 pt.
        var placed: [CGRect] = facilities.compactMap { f in
            guard let p = proxy.convert(f.coord.clCoordinate, to: .local) else { return nil }
            let r = FacilityPin.size(isSeat: f.kind.isSeat, selected: f.id == selectedID) / 2 + 2
            return CGRect(x: p.x - r, y: p.y - r, width: 2 * r, height: 2 * r)
        }
        var hidden: Set<UUID> = []
        for f in order {
            guard let p = proxy.convert(f.coord.clCoordinate, to: .local) else { continue }
            let w = CGFloat(f.name.count) * 8 + 12
            let top = FacilityPin.size(isSeat: f.kind.isSeat, selected: f.id == selectedID) / 2 + 6
            let box = CGRect(x: p.x - w / 2, y: p.y + top, width: w, height: 18).insetBy(dx: -2, dy: -2)
            if placed.contains(where: { $0.intersects(box) }) { hidden.insert(f.id) } else { placed.append(box) }
        }
        return hidden
    }

    /// Zweite Zeile der Sitzkarte: was der Wind für diesen Sitz heißt.
    private func seatLine(_ f: Facility) -> String {
        guard f.kind.isSeat else {
            return f.kind.title + (f.lastCheck.map { " · " + T("seat.checked", $0.shortDay) } ?? "")
        }
        let good = orList(f.goodWinds.map(\.title))
        guard let w = wind.direction else { return f.goodWinds.isEmpty ? T("seat.noWinds") : T("seat.goodWinds", good) }
        let scent = WindDir.nearest(w.scentDegrees).title
        switch f.fit(w) {
        case .good: return T("seat.scentOnly", w.title, scent)
        case .borderline, .bad: return T("seat.better", good)
        case .unknown: return T("seat.noWinds")
        }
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
            Text(redrawing.map { T("draw.redo.title", $0.name) } ?? T("draw.title")).font(JKFont.heading(22)).foregroundStyle(AppRecipe.ink)
            Text(T("draw.hint", draft.count)).font(JKFont.sub).foregroundStyle(Color.readableSecondary)
                .fixedSize(horizontal: false, vertical: true)
            Button { if let c = mapCenter { draft.append(c); Haptics.tick() } } label: { Text(T("draw.setHere")) }
                .buttonStyle(.jkPrimary)
                .disabled(mapCenter == nil)
            HStack(spacing: 8) {
                drawButton("common.cancel") { drawing = false; draft = []; redrawing = nil }
                drawButton("draw.undo") { if !draft.isEmpty { draft.removeLast() } }
                    .disabled(draft.isEmpty)
                drawButton("draw.done", action: finishDrawing)
                    .disabled(draft.count < 3)
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(18)
        .jkCard()
        // Das Fadenkreuz in der Kartenmitte muss über dem Feld frei bleiben.
        .dynamicTypeSize(...DynamicTypeSize.xLarge)
    }

    private func drawButton(_ key: String, action: @escaping () -> Void) -> some View {
        Button(action: action) {
            Text(T(key)).lineLimit(1).minimumScaleFactor(0.7).frame(maxWidth: .infinity)
        }
        .buttonStyle(.jkOutline)
    }

    private func moveBar(_ f: Facility) -> some View {
        VStack(alignment: .leading, spacing: 12) {
            Text(T("move.title")).font(JKFont.heading(22)).foregroundStyle(AppRecipe.ink)
            Text(T("move.hint", f.name)).font(JKFont.sub).foregroundStyle(Color.readableSecondary)
                .fixedSize(horizontal: false, vertical: true)
            Button { if let c = mapCenter { move(f, to: c) } } label: { Text(T("move.here")) }
                .buttonStyle(.jkPrimary)
                .disabled(mapCenter == nil)
            Button(T("common.cancel")) { moving = nil; selectedID = f.id }
                .buttonStyle(.jkOutline)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(18)
        .jkCard()
    }

    private func move(_ f: Facility, to c: Coord) {
        f.coord = c
        f.revierID = reviere.first { Geo.contains($0.boundary, c) }?.id ?? f.revierID
        try? context.save()
        moving = nil
        selectedID = f.id
    }

    private func startDrawing(redraw: Revier? = nil) {
        redrawing = redraw
        moving = nil
        selectedID = nil
        draft = []
        drawing = true
    }

    /// Neues Revier: erst nach dem Namen fragen. Neu gezeichnete Grenze: gleich übernehmen.
    private func finishDrawing() {
        guard draft.count >= 3 else { return }
        guard let r = redrawing else {
            newName = ""
            askName = true
            return
        }
        r.boundary = draft
        RevierAssign.apply(r, known: reviere, facilities: facilities, harvests: harvests, sightings: sightings)
        try? context.save()
        drawing = false
        draft = []
        redrawing = nil
        frameCamera()
    }

    private func saveRevier() {
        let name = newName.trimmingCharacters(in: .whitespaces)
        let r = Revier(name: name.isEmpty ? T("draw.defaultName", reviere.count + 1) : name, boundary: draft)
        context.insert(r)
        // Sitze und Einträge, die schon in der Grenze liegen, gehören ab jetzt dazu.
        RevierAssign.apply(r, known: reviere + [r], facilities: facilities, harvests: harvests, sightings: sightings)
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
        // Mindestens etwa 200 m, falls die Ecken aus Versehen fast aufeinander liegen.
        let latDelta = max((lats.max()! - lats.min()!) * 1.9, 0.002)
        let lonDelta = max((lons.max()! - lons.min()!) * 1.45, 0.002)
        let span = MKCoordinateSpan(latitudeDelta: latDelta, longitudeDelta: lonDelta)
        position = .region(MKCoordinateRegion(center: center, span: span))
    }
}

/// Wind für heute: von Hand, auf Wunsch aus Apple Wetter.
struct WindPicker: View {
    @Environment(WindStore.self) private var wind
    @Environment(LocationProvider.self) private var location
    @Environment(\.dismiss) private var dismiss
    @Query(sort: \Revier.created) private var reviere: [Revier]
    @AppStorage(WindStore.forecastKey) private var forecast = false
    @AppStorage("map.revier") private var revierRaw = ""

    private var place: Coord? { (reviere.first { $0.id.uuidString == revierRaw } ?? reviere.first)?.center }

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(spacing: 28) {
                    WindRose(wind: wind.direction, good: [], isOn: { wind.direction == $0 }) { wind.set(direction: $0) }
                        .padding(.top, 8)
                    words
                    strengthRow
                    forecastPart
                }
                .frame(maxWidth: .infinity)
                .padding(20)
            }
            .background(AppRecipe.page.ignoresSafeArea())
            .navigationTitle(T("wind.title"))
            .navigationBarTitleDisplayMode(.inline)
            .toolbar { ToolbarItem(placement: .confirmationAction) { Button(T("common.done")) { dismiss() } } }
        }
    }

    /// Gewählter Wind in Worten und was er bedeutet; ohne Wahl die Aufforderung.
    private var words: some View {
        VStack(spacing: 4) {
            if let d = wind.direction {
                Text(T("map.wind", WindText.short(d, nil))).font(JKFont.heading(28)).foregroundStyle(AppRecipe.ink)
                Text(T("wind.scentTo", WindDir.nearest(d.scentDegrees).longTitle)).font(JKFont.body).foregroundStyle(Color.readableSecondary)
            } else {
                Text(T("wind.from")).font(JKFont.heading(28)).foregroundStyle(AppRecipe.ink)
            }
        }
        .multilineTextAlignment(.center)
        .fixedSize(horizontal: false, vertical: true)
        .accessibilityElement(children: .combine)
    }

    /// Windstärke mit zwei großen Knöpfen statt des kleinen Systemschalters.
    private var strengthRow: some View {
        HStack(spacing: 12) {
            strengthButton("minus", label: "wind.weaker", step: -1)
                .disabled((wind.strength ?? 0) == 0)
            Text(wind.strength.map { "\($0)\u{00A0}Bft" } ?? T("wind.strength.none"))
                .font(wind.strength == nil ? JKFont.body : JKFont.heading(26)).monospacedDigit()
                .foregroundStyle(AppRecipe.ink)
                .multilineTextAlignment(.center)
                .fixedSize(horizontal: false, vertical: true)
                .frame(maxWidth: .infinity)
            strengthButton("plus", label: "wind.stronger", step: 1)
                .disabled((wind.strength ?? 0) == 8)
        }
        .padding(.vertical, 14)
        .overlay(alignment: .top) { Rectangle().fill(AppRecipe.hairline).frame(height: 1) }
        .overlay(alignment: .bottom) { Rectangle().fill(AppRecipe.hairline).frame(height: 1) }
    }

    private func strengthButton(_ symbol: String, label: String, step: Int) -> some View {
        Button {
            Haptics.tick()
            wind.set(strength: (wind.strength ?? 0) + step)
        } label: {
            Image(systemName: symbol).font(.system(size: 20, weight: .semibold))
        }
        .buttonStyle(.jkOutline)
        .accessibilityLabel(T(label))
        .accessibilityValue(wind.strength.map { "\($0) Bft" } ?? "")
    }

    /// Aufgabe 30: Wind aus Apple Wetter, nur auf Wunsch (Datenblatt: gerundeter Ort an Apple).
    private var forecastPart: some View {
        VStack(alignment: .leading, spacing: 8) {
            Toggle(T("wind.forecast"), isOn: $forecast)
                .font(JKFont.bodyStrong)
                .tint(AppRecipe.flagGood)
                .frame(minHeight: 56)
                .onChange(of: forecast) { _, on in
                    if on, let c = place { Task { await wind.refresh(at: c, force: true) } }
                    if !on { wind.forecastSwitchedOff() }
                }
            // Prüfung 22.12. (P3): nicht still scheitern – sagen, warum kein Apple-Wind kommt.
            if forecast, place == nil {
                Text(T("wind.noPlace")).foregroundStyle(AppRecipe.bad)
            } else if forecast, wind.forecastFailed {
                Text(T("wind.unavailable")).foregroundStyle(AppRecipe.bad)
            } else if forecast, wind.fromForecast, let t = wind.updatedAt {
                Text(T("wind.asOf.apple", t.clock))
            }
            if wind.fromForecast, wind.direction != nil { WeatherCredit() }
            Text(T("wind.forecast.footer"))
            Text(T("wind.footer"))
        }
        .font(JKFont.note)
        .foregroundStyle(Color.readableSecondary)
        .fixedSize(horizontal: false, vertical: true)
        .frame(maxWidth: .infinity, alignment: .leading)
    }
}

/// Fadenkreuz in der Kartenmitte beim Zeichnen und Verschieben (hell und dunkel lesbar).
struct Crosshair: View {
    /// Punkt genau unter dem Fadenkreuz. Die von MapKit gemeldete Kartenmitte rechnet Ränder heraus und kann einige Meter danebenliegen.
    static func coordinate(_ proxy: MapProxy, size: CGSize) -> Coord? {
        guard size.width > 0, size.height > 0 else { return nil }
        return proxy.convert(CGPoint(x: size.width / 2, y: size.height / 2), from: .local).map { Coord($0) }
    }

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
