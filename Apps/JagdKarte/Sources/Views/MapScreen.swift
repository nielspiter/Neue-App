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
    @Environment(\.theme) private var theme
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

    private var kind: MapKind { MapKind(rawValue: kindRaw) ?? .standard }
    private var selected: Facility? { facilities.first { $0.id == selectedID } }
    private var currentRevier: Revier? { reviere.first { $0.id.uuidString == revierRaw } ?? reviere.first }
    private var seatsGood: Int { facilities.filter { $0.kind.isSeat && $0.fit(wind.direction) == .good }.count }
    /// Nah genug für Einzelheiten (etwa 1 km sichtbar).
    private var near: Bool { span < 0.010 }
    private var lineColor: Color { kind == .standard ? Color(red: 0x14 / 255, green: 0x18 / 255, blue: 0x1A / 255) : .white }

    var body: some View {
        ZStack(alignment: .top) {
            MapReader { proxy in
                let hidden = hiddenNames(proxy)
                Map(position: $position, scope: mapScope) {
                    UserAnnotation()
                    ForEach(reviere) { r in
                        if r.boundary.count >= 3 {
                            // D3: Grenze durchgehend 2,5 pt statt schwarzer 6-pt-Striche.
                            MapPolygon(coordinates: r.boundary.map(\.clCoordinate))
                                .foregroundStyle(AppRecipe.signal.opacity(0.06))
                                .stroke(lineColor, lineWidth: 2.5)
                        }
                    }
                    // D2: Geruchsfahne je Sitz in Windrichtung, Farbe = passt/knapp/heute nicht, außen auslaufend.
                    if let w = wind.direction, showFacilities, !drawing {
                        ForEach(facilities.filter { $0.kind.isSeat }) { f in
                            let color = AppRecipe.flagColor(f.fit(w))
                            ForEach(Array(ScentFlag.bands.enumerated()), id: \.offset) { item in
                                MapPolygon(coordinates: ScentFlag.polygon(from: f.coord, bearing: w.scentDegrees,
                                                                          inner: item.element.inner * ScentFlag.length,
                                                                          outer: item.element.outer * ScentFlag.length).map(\.clCoordinate))
                                    .foregroundStyle(color.opacity(item.element.opacity))
                            }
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
                    if showHarvests || near {
                        ForEach(harvests) { h in
                            Annotation(h.displayName, coordinate: h.coord.clCoordinate) {
                                EntryDot(color: AppRecipe.signal, symbol: "scope", foreground: AppRecipe.onSignal, size: 18)  // Blindtest R5: kein „x“ (wirkte wie Schließen)
                            }
                            .annotationTitles(.hidden)
                        }
                    }
                    if showSightings || near {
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
                    let c = Coord(ctx.region.center)
                    mapCenter = c
                    span = ctx.region.span.latitudeDelta
                    focus.center = span < 0.05 ? c : nil  // Lauf 4: nur nah genug (etwa 5 km) gilt die Kartenmitte als Ort
                }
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
            // D1: untere Karten 12 pt über dem Karten-Logo von Apple, damit es ganz lesbar bleibt.
            .padding(.bottom, 46)
        }
        .mapScope(mapScope)
        .onAppear(perform: frameCamera)
        // Datenschutz: an Apple Wetter geht nur der gerundete Reviermittelpunkt, nie der eigene Standort.
        .task { if let c = currentRevier?.center { await wind.refresh(at: c) } }
        .onChange(of: drawRequest) { _, _ in startDrawing() }
        .onChange(of: revierRaw) { _, _ in
            frameCamera()
            if let c = currentRevier?.center { Task { await wind.refresh(at: c, force: wind.fromForecast) } }
        }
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
        .sheet(isPresented: $showWind) { WindPicker().presentationDetents([.medium, .large]) }
        .onAppear {
            if ScreenshotSupport.open == "seat" { selectedID = facilities.first { $0.name == "Bachsitz" }?.id ?? facilities.first { $0.kind.isSeat }?.id }
        }
    }

    // MARK: Kopfzeile

    private var topBar: some View {
        HStack(alignment: .top, spacing: PremiumMetrics.tight) {
            VStack(alignment: .leading, spacing: PremiumMetrics.tight) {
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
                if reviere.isEmpty {
                    Button { onEntry(.revier, nil, nil) } label: {
                        Label(T("map.empty"), systemImage: "pencil.and.outline").frame(maxWidth: .infinity)
                    }
                    .buttonStyle(.primary)
                } else {
                    windHead
                }
            }
            // D1: Ebenen und Standort gestapelt rechts, je 44 pt.
            VStack(spacing: 8) {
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
                Button { position = .userLocation(fallback: position) } label: { roundButton("location") }
                    .accessibilityLabel(T("map.locate"))
                MapCompass(scope: mapScope)
                MapScaleView(scope: mapScope)
            }
        }
        .padding(.top, 12)
    }

    private func roundButton(_ symbol: String) -> some View {
        Image(systemName: symbol)
            .font(.title3)
            .foregroundStyle(.primary)
            .frame(width: 44, height: 44)
            .background(.regularMaterial, in: Circle())
    }

    // MARK: Wind-Kopf (Markenzeichen 1, Entwürfe v3 Platz 1 „Daumen-Karte“)

    /// Eine feine Karte oben: Wind groß, wie viele Sitze heute passen und bis wann Büchsenlicht ist. Tippen = Wind wählen.
    private var windHead: some View {
        let center = currentRevier?.center ?? location.last
        let dusk = center.flatMap { Astro.day(Date(), lat: $0.lat, lon: $0.lon).civilDusk }
        // P1: Uhrzeit des Windes zeigen („Stand 16:40“), damit niemand mit altem Wind ansitzt.
        let stamp = wind.direction == nil ? nil : wind.updatedAt.map { T(wind.fromForecast ? "wind.asOf.apple" : "wind.asOf", $0.clock) }
        let second = [dusk.map { "\(T("sit.lightUntil")) \($0.clock)" }, stamp].compactMap { $0 }.joined(separator: " · ")
        return Button { showWind = true } label: {
            HStack(spacing: 12) {
                // Designprüfung D18: Markenzeichen Windfahne statt Wetter-Symbol im gelben Kreis.
                WindFlagBadge(wind: wind.direction, fit: seatsGood > 0 ? .good : (wind.direction == nil ? .unknown : .bad), size: 44)
                    .accessibilityHidden(true)
                VStack(alignment: .leading, spacing: 2) {
                    if let w = wind.direction {
                        Text("\(w.title) \(wind.strength) · \(seatsGood == 0 ? T("map.fitNone") : seatsGood == 1 ? T("map.fitOne") : T("map.fitShort", seatsGood))")
                            .font(JKFont.heading(20)).foregroundStyle(.primary).lineLimit(1).minimumScaleFactor(0.6)
                    } else {
                        Text(T(wind.forecastFailed ? "wind.unavailable.short" : "wind.choose")).font(JKFont.heading(20)).foregroundStyle(.primary)
                    }
                    if !second.isEmpty {
                        Text(second).jkRole(.note).foregroundStyle(.secondary).lineLimit(1).minimumScaleFactor(0.8)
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

    // MARK: Sitz-Karte (D4: zwei Zeilen, ein beschrifteter Hauptknopf, Rest unter „…“)

    private func seatCard(_ f: Facility) -> some View {
        let fit = f.fit(wind.direction)
        let lastHarvest = harvests.first { $0.facilityID == f.id }
        let lastSighting = sightings.first { $0.facilityID == f.id }
        return VStack(alignment: .leading, spacing: 12) {
            HStack(alignment: .firstTextBaseline) {
                (Text(f.name) + Text(f.kind.isSeat && fit != .unknown ? " · " + fit.title : "").foregroundColor(AppRecipe.color(fit)))
                    .font(JKFont.heading(22)).lineLimit(1).minimumScaleFactor(0.7)
                Spacer(minLength: 8)
                Button { selectedID = nil } label: {
                    Image(systemName: "xmark").font(.body.weight(.semibold)).frame(width: 44, height: 44)
                }
                .foregroundStyle(.secondary)
                .accessibilityLabel(T("common.close"))
            }
            .padding(.top, -8)
            Text(seatLine(f)).font(.system(size: 15)).foregroundStyle(.secondary)
                .fixedSize(horizontal: false, vertical: true)
                .padding(.top, -14)
            HStack(spacing: 8) {
                // Nachprüfung D4: „Abschuss hier“ nur an Sitzen; an Kirrung oder Wildkamera ist der Hauptknopf „Sichtung hier“ (ohne Sitz).
                Button { f.kind.isSeat ? onEntry(.harvest, f.coord, f.id) : onEntry(.sighting, f.coord, nil) } label: {
                    Label(T(f.kind.isSeat ? "seat.harvest" : "seat.sighting"), systemImage: f.kind.isSeat ? "scope" : "eye").font(.body.weight(.semibold))
                        .lineLimit(1).minimumScaleFactor(0.75)
                        .frame(maxWidth: .infinity, minHeight: 52)
                        .foregroundStyle(AppRecipe.onInk)
                        .background(AppRecipe.ink, in: RoundedRectangle(cornerRadius: 14, style: .continuous))
                }
                .buttonStyle(.plain)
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
                    Image(systemName: "ellipsis").font(.body.weight(.semibold)).foregroundStyle(.primary)
                        .frame(width: 52, height: 52)
                        .overlay(RoundedRectangle(cornerRadius: 14, style: .continuous).strokeBorder(Color(uiColor: .separator), lineWidth: 1))
                }
                .accessibilityLabel(T("seat.more"))
            }
            if lastHarvest != nil || lastSighting != nil {
                Text(lastText(lastHarvest, lastSighting)).jkRole(.note).foregroundStyle(.secondary)
            }
        }
        .padding(PremiumMetrics.outer)
        .jkCard()
    }

    /// Nachprüfung D3: Namen, die sich auf dem Bildschirm überdecken würden, ausblenden – passende Sitze haben Vorrang.
    private func hiddenNames(_ proxy: MapProxy) -> Set<UUID> {
        let order = facilities.sorted { ($0.kind.isSeat ? 0 : 1, $0.fit(wind.direction)) < ($1.kind.isSeat ? 0 : 1, $1.fit(wind.direction)) }
        // Lauf 4 (D19): Pins und der Auswahlring zählen als Hindernis, Abstand 6 pt.
        var placed: [CGRect] = facilities.compactMap { f in
            guard let p = proxy.convert(f.coord.clCoordinate, to: .local) else { return nil }
            let r: CGFloat = f.id == selectedID ? 34 : (f.kind.isSeat ? 19 : 15)
            return CGRect(x: p.x - r, y: p.y - r, width: 2 * r, height: 2 * r)
        }
        var hidden: Set<UUID> = []
        for f in order {
            guard let p = proxy.convert(f.coord.clCoordinate, to: .local) else { continue }
            let w = CGFloat(f.name.count) * 7.5 + 16
            let box = CGRect(x: p.x - w / 2, y: p.y + (f.kind.isSeat ? 19 : 15) + 6, width: w, height: 18).insetBy(dx: -3, dy: -3)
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
    @AppStorage("map.revier") private var revierRaw = ""

    private var place: Coord? { (reviere.first { $0.id.uuidString == revierRaw } ?? reviere.first)?.center }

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
                            if on, let c = place { Task { await wind.refresh(at: c, force: true) } }
                            if !on { wind.forecastSwitchedOff() }
                        }
                    // Prüfung 22.12. (P3): nicht still scheitern – sagen, warum kein Apple-Wind kommt.
                    if forecast, place == nil {
                        Text(T("wind.noPlace")).jkRole(.note).foregroundStyle(AppRecipe.bad)
                    } else if forecast, wind.forecastFailed {
                        Text(T("wind.unavailable")).jkRole(.note).foregroundStyle(AppRecipe.bad)
                    } else if forecast, wind.fromForecast, let t = wind.updatedAt {
                        Text(T("wind.asOf.apple", t.clock)).jkRole(.note).foregroundStyle(.secondary)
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
struct Crosshair: View {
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
