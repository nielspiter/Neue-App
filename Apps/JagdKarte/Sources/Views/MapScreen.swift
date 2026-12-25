import SwiftUI
import SwiftData
import MapKit
import PhotoCore

/// Kartenart (Apple-Karten).
enum MapKind: String, CaseIterable, Identifiable {
    case standard, hybrid, imagery
    var id: String { rawValue }
    var title: String { T("map.kind.\(rawValue)") }
    /// Dieselbe Kartenart für stehende Bilder.
    var imageType: MKMapType {
        switch self {
        case .standard: return .mutedStandard
        case .hybrid: return .hybrid
        case .imagery: return .satellite
        }
    }
    var style: MapStyle {
        switch self {
        // Gedämpft und flach: Fahnen, Sitze und Grenze stehen vorne.
        case .standard: return .standard(elevation: .flat, emphasis: .muted, pointsOfInterest: .excludingAll)
        case .hybrid: return .hybrid(elevation: .flat, pointsOfInterest: .excludingAll)
        case .imagery: return .imagery(elevation: .flat)
        }
    }
}

/// Startbildschirm „Karte“: Die Karte füllt den Schirm, die Geruchsfahne am Sitz ist die Antwort. Oben Wind und Büchsenlicht,
/// unten genau eine Karte mit der besten Wahl und den Stunden bis zum Lichtende; Tippen auf eine Stunde dreht die Fahnen.
/// Langer Druck setzt einen Eintrag, Tipp auf einen Sitz öffnet `SeatScreen`.
struct MapScreen: View {
    let drawRequest: Int
    let onEntry: (EntryKind, Coord?, UUID?) -> Void

    @Environment(\.modelContext) private var context
    @Environment(WindStore.self) private var wind
    @Environment(LocationProvider.self) private var location
    @Environment(MapFocus.self) private var focus
    @Environment(\.dynamicTypeSize) private var typeSize
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @Query(sort: \Revier.created) private var reviere: [Revier]
    @Query(sort: \Facility.name) private var facilities: [Facility]
    @Query(sort: \Harvest.date, order: .reverse) private var harvests: [Harvest]
    @Query(sort: \Sighting.date, order: .reverse) private var sightings: [Sighting]

    @AppStorage("map.kind") private var kindRaw = MapKind.standard.rawValue
    @AppStorage("map.facilities") private var showFacilities = true
    // Abschüsse und Sichtungen nur auf Wunsch oder beim Hineinzoomen.
    @AppStorage("map.harvests.on") private var showHarvests = false
    @AppStorage("map.sightings.on") private var showSightings = false
    @AppStorage("map.revier") private var revierRaw = ""

    @State private var position: MapCameraPosition = .automatic
    @State private var editing: Facility?
    @State private var pressed: Coord?
    @State private var drawing = false
    @State private var draft: [Coord] = []
    @State private var askName = false
    @State private var newName = ""
    @State private var showWind = false
    /// Gesetzt: nächster Tipp auf die Karte setzt diese Einrichtung an die neue Stelle.
    @State private var moving: Facility?
    @State private var mapCenter: Coord?  // Kartenmitte = Fadenkreuz (der Finger verdeckt die Stelle nicht)
    /// Sichtbare Höhe der Karte in Grad Breite (klein = nah).
    @State private var span: Double = 1
    @State private var mapSize: CGSize = .zero
    /// Gesetzt: die Grenze dieses Reviers wird neu gezeichnet.
    @State private var redrawing: Revier?
    @State private var locationDenied = false
    /// Gewählte Stunde der Stundenleiste, `nil` = jetzt.
    @State private var hour: Date?
    /// Länge der Fahnen beim Wechsel des Windes (0…1), wächst aus dem Sitz.
    @State private var growth = 1.0
    /// Läuft jede Minute mit, damit Büchsenlicht und Stunden stimmen.
    @State private var now = ScreenshotSupport.now

    static let space = "jk.map"

    private var kind: MapKind { MapKind(rawValue: kindRaw) ?? .standard }
    private var big: Bool { typeSize.isAccessibilitySize }
    private var currentRevier: Revier? { reviere.first { $0.id.uuidString == revierRaw } ?? reviere.first }
    /// Sitze des gewählten Reviers (mit Premium kann es mehrere geben): nur für sie gelten Wind und Licht im Kopf.
    private var revierSeats: [Facility] { facilities.filter { $0.kind.isSeat && $0.belongs(to: currentRevier, known: reviere) } }
    /// Nah genug für Einzelheiten (etwa 1 km sichtbar).
    private var near: Bool { span < 0.010 }
    private var lineColor: Color { kind == .standard ? AppRecipe.ink : .white }
    private var openSeat: Facility? { facilities.first { $0.id == focus.seatID } }

    // MARK: Wind und Licht

    private var place: Coord? { currentRevier?.center ?? location.last }
    private var dusk: Date? { place.flatMap { Astro.day(now, lat: $0.lat, lon: $0.lon).civilDusk } }
    /// Wind von jetzt bis zum Lichtende.
    private var timeline: WindTimeline { wind.timeline(now: now, dusk: dusk) }
    /// Der Wind, den Kopf, Fahnen und Farben zeigen: jetzt oder zur gewählten Stunde.
    private var slot: WindSlot? { timeline.starting(at: hour).now }

    /// Alles außerhalb der eigenen Reviere liegt unter einem Schleier: das Revier steht als eigenes Bild auf der Karte.
    private var veil: MKPolygon? {
        let grounds = reviere.map(\.boundary).filter { $0.count >= 3 }
        return span < 1.5 ? MapVeil.polygon(around: grounds) : nil
    }

    var body: some View {
        ZStack {
            map.ignoresSafeArea().accessibilityHidden(openSeat != nil)
            if !drawing, moving == nil { header.accessibilityHidden(openSeat != nil) }
            footer.accessibilityHidden(openSeat != nil)
            if let seat = openSeat {
                SeatScreen(seat: seat, timeline: timeline, hour: hour, near: location.last, onEntry: onEntry,
                           onMove: { focus.seatID = nil; moving = seat; aim(at: seat.coord, span: 0.008) }, onEdit: { editing = seat })
                    .transition(.opacity)
            }
        }
        .animation(reduceMotion ? nil : .easeOut(duration: 0.2), value: focus.seatID)
        .onAppear(perform: frameCamera)
        // Datenschutz: an Apple Wetter geht nur der gerundete Reviermittelpunkt, nie der eigene Standort.
        // Läuft neu, wenn ein anderes Revier gewählt, seine Grenze geändert oder es gelöscht wird.
        .task(id: currentRevier?.center) {
            if let c = currentRevier?.center { await wind.refresh(at: c) } else { wind.forgetPlace() }
        }
        .task {
            while !Task.isCancelled {
                try? await Task.sleep(for: .seconds(30))
                now = ScreenshotSupport.now
                // Vergangene Stunde: zurück auf „jetzt“.
                if let h = hour, h <= now { hour = nil }
            }
        }
        .onChange(of: drawing || moving != nil, initial: true) { _, busy in focus.isEditingMap = busy }
        .onChange(of: drawRequest) { _, _ in startDrawing() }
        .onChange(of: currentRevier?.id) { _, _ in hour = nil; frameCamera() }
        .onChange(of: slot?.direction) { _, _ in regrow() }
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
        .fullScreenCover(item: $editing) { f in FacilityForm(facility: f, start: nil) }
        .sheet(isPresented: $showWind) { WindPicker().presentationDetents([.large]) }
        .onChange(of: facilities.count, initial: true) { _, _ in
            if ScreenshotSupport.lastHour, hour == nil { hour = timeline.picks.last?.date }
            if ScreenshotSupport.open == "seat", focus.seatID == nil { focus.seatID = facilities.first { $0.name == DemoData.photoSeat }?.id }
            if ScreenshotSupport.open == "wind" { showWind = true }
        }
    }

    /// Fahnen wachsen beim Wechsel des Windes in 0,28 s aus dem Sitz. MapKit blendet Flächen nicht selbst über, darum in kleinen Schritten.
    private func regrow() {
        guard !reduceMotion, !ScreenshotSupport.isShot else { return }
        Task { @MainActor in
            for step in 1...14 {
                let t = Double(step) / 14
                growth = 1 - pow(1 - t, 3)
                try? await Task.sleep(for: .milliseconds(20))
            }
            growth = 1
        }
    }

    // MARK: Karte

    private var map: some View {
        MapReader { proxy in
            let names = nameOffsets(proxy)
            let reach = threadReach(proxy)
            Map(position: $position) {
                UserAnnotation()
                if !drawing, let veil {
                    MapPolygon(veil).foregroundStyle(kind == .standard ? AppRecipe.veil : .black.opacity(0.42))
                }
                ForEach(reviere) { r in
                    if r.boundary.count >= 3 {
                        // Nur die Linie: Mit durchsichtiger Fläche darunter war auf dem Gerät ein grauer zweiter Rand zu sehen.
                        MapPolyline(coordinates: (r.boundary + [r.boundary[0]]).map(\.clCoordinate))
                            .stroke(lineColor, style: StrokeStyle(lineWidth: 2.5, lineCap: .round, lineJoin: .round))
                    }
                }
                if let slot, showFacilities, !drawing { scent(slot, drawn: Set(reach.keys)) }
                if drawing { draftContent }
                if showHarvests || near {
                    ForEach(harvests) { h in
                        Annotation(h.displayName, coordinate: h.coord.clCoordinate) {
                            EntryDot(color: AppRecipe.ink, symbol: "scope", foreground: AppRecipe.onInk, size: 20)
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
                            Button { focus.seatID = f.id } label: {
                                FacilityPin(facility: f, wind: slot?.direction, nameOffset: names[f.id],
                                            threads: reach[f.id].map { ScentThreads(reach: $0, color: threadColor(f)) })
                            }
                            .buttonStyle(.plain)
                            .allowsHitTesting(!drawing && moving == nil)
                        }
                        .annotationTitles(.hidden)
                    }
                }
            }
            .mapStyle(kind.style)
            // Kompass und Maßstab von Apple erscheinen nur beim Drehen und Zoomen, unter dem Kopf.
            .mapControls { MapCompass(); MapScaleView() }
            // Karten-Zeichen und „Rechtliche Informationen“ von Apple stehen dadurch frei über der unteren Karte.
            // Beim Zeichnen und Verschieben oben und unten gleich viel: Nur dann ist die gemeldete Kartenmitte genau die Bildmitte mit dem Fadenkreuz.
            .safeAreaPadding(EdgeInsets(top: isAiming ? 266 : reviere.isEmpty ? 120 : big ? 262 : 230, leading: 16,
                                        bottom: isAiming ? 266 : big ? 296 : 266, trailing: 16))
            .onMapCameraChange(frequency: .continuous) { ctx in
                let c = Coord(ctx.camera.centerCoordinate)
                mapCenter = c
                span = ctx.region.span.latitudeDelta
                focus.center = span < 0.05 ? c : nil  // nur nah genug (etwa 5 km) gilt die Kartenmitte als Ort
            }
            .onGeometryChange(for: CGSize.self) { $0.size } action: { mapSize = $0 }
            .overlay {
                if reviere.isEmpty, !drawing { ExampleOutline().allowsHitTesting(false) }
                if isAiming { Crosshair().allowsHitTesting(false) }
            }
            .onTapGesture(coordinateSpace: .named(Self.space)) { point in
                guard isAiming, let c = tapped(point, proxy) else { return }
                if let f = moving { move(f, to: c) } else { draft.append(c) }
            }
            .simultaneousGesture(
                LongPressGesture(minimumDuration: 0.6)
                    .sequenced(before: DragGesture(minimumDistance: 0, coordinateSpace: .named(Self.space)))
                    .onEnded { value in
                        guard !drawing, moving == nil, case .second(true, let drag?) = value,
                              let c = proxy.convert(drag.location, from: .named(Self.space)) else { return }
                        pressed = Coord(c)
                    }
            )
            .coordinateSpace(.named(Self.space))
        }
    }

    private var isAiming: Bool { drawing || moving != nil }

    /// Stelle unter dem Finger, gemessen vom Fadenkreuz aus: Ein Versatz in der Umrechnung der Karte hebt sich dadurch auf.
    private func tapped(_ point: CGPoint, _ proxy: MapProxy) -> Coord? {
        guard let raw = proxy.convert(point, from: .named(Self.space)).map({ Coord($0) }) else { return nil }
        guard let mapCenter, let middle = Crosshair.coordinate(proxy, size: mapSize, in: .named(Self.space)) else { return raw }
        return Crosshair.corrected(raw, middle: middle, center: mapCenter)
    }

    /// Richtet die Karte neu aus, bevor man zielt: Die Mitte steht danach fest, auch wenn die Karte keine Bewegung meldet.
    private func aim(at c: Coord, span: Double) {
        mapCenter = c
        position = .region(MKCoordinateRegion(center: c.clCoordinate, span: MKCoordinateSpan(latitudeDelta: span, longitudeDelta: span)))
    }

    @MapContentBuilder private var draftContent: some MapContent {
        if draft.count >= 2 {
            MapPolyline(coordinates: (draft + [draft[0]]).map(\.clCoordinate)).stroke(lineColor, lineWidth: 2.5)
        }
        ForEach(Array(draft.enumerated()), id: \.offset) { item in
            Annotation("", coordinate: item.element.clCoordinate) {
                Circle().fill(AppRecipe.ink).frame(width: 14, height: 14).overlay(Circle().stroke(AppRecipe.page, lineWidth: 2))
            }
        }
    }

    /// Fahnen aller Sitze: Lagen übereinander ergeben das Auslaufen, darüber die Windfäden.
    /// `drawn`: Sitze, deren Fäden `ScentThreads` am Sitz selbst zeichnet.
    @MapContentBuilder private func scent(_ slot: WindSlot, drawn: Set<UUID>) -> some MapContent {
        ForEach(facilities.filter { $0.kind.isSeat }) { f in
            let color = scentColor(f, slot.direction)
            ForEach(Array(ScentPlume.layers.enumerated()), id: \.offset) { item in
                MapPolygon(coordinates: plume(ScentPlume.outline, f.coord, slot, scale: item.element.scale, closes: true))
                    .foregroundStyle(color.opacity(item.element.opacity))
            }
            if !drawn.contains(f.id) {
                ForEach(Array(ScentPlume.threads.enumerated()), id: \.offset) { item in
                    MapPolyline(coordinates: plume(item.element, f.coord, slot, scale: 1, closes: false))
                        .stroke(threadColor(f), lineWidth: 1.5)
                }
            }
        }
    }

    private func threadColor(_ f: Facility) -> Color {
        kind == .standard ? scentColor(f, slot?.direction).opacity(0.85) : .white.opacity(0.9)
    }

    /// Wie weit und wohin die Fahne jedes Sitzes auf dem Bildschirm reicht. Gemessen wird nur der Abstand zweier Punkte, ein Versatz der Karte hebt sich auf.
    private func threadReach(_ proxy: MapProxy) -> [UUID: CGVector] {
        guard let slot, showFacilities, !drawing, mapSize.width > 0, span < 0.2 else { return [:] }
        var result: [UUID: CGVector] = [:]
        for f in facilities where f.kind.isSeat {
            guard let tip = plume([CGPoint(x: 1, y: 0)], f.coord, slot, scale: 1, closes: false).first,
                  let from = proxy.convert(f.coord.clCoordinate, to: .named(Self.space)),
                  let to = proxy.convert(tip, to: .named(Self.space)) else { continue }
            let reach = CGVector(dx: to.x - from.x, dy: to.y - from.y)
            if ScentThreads.lengths.contains(hypot(reach.dx, reach.dy)) { result[f.id] = reach }
        }
        return result
    }

    private func scentColor(_ f: Facility, _ w: WindDir?) -> Color {
        let fit = f.fit(w)
        return fit == .unknown ? lineColor : AppRecipe.flagColor(fit)
    }

    private func plume(_ shape: [CGPoint], _ seat: Coord, _ slot: WindSlot, scale: Double, closes: Bool) -> [CLLocationCoordinate2D] {
        let meters = ScentFlag.length(slot.strength) * scale * max(growth, 0.05)
        let points = ScentPlume.coords(shape, from: seat, bearing: slot.direction.scentDegrees, meters: meters)
        return ((closes ? [seat] : []) + points).map(\.clCoordinate)
    }

    /// Namen dort, wo sie nichts verdecken und nicht auf der Grenze stehen. Bei sehr großer Schrift stehen die Sitze immer da.
    private func nameOffsets(_ proxy: MapProxy) -> [UUID: CGPoint] {
        guard showFacilities, !drawing, mapSize.width > 0, span < 0.2 else { return [:] }
        let items = facilities.compactMap { f -> NameLayout.Item? in
            guard let p = proxy.convert(f.coord.clCoordinate, to: .named(Self.space)) else { return nil }
            let isSeat = f.kind.isSeat
            let font = UIFont.systemFont(ofSize: FacilityPin.nameSize(isSeat: isSeat, large: big), weight: isSeat ? .semibold : .medium)
            let size = (f.name as NSString).size(withAttributes: [.font: font])
            return NameLayout.Item(id: f.id, isSeat: isSeat, point: p, radius: FacilityPin.radius(isSeat: isSeat), size: size)
        }
        let borders = reviere.map(\.boundary).filter { $0.count >= 3 }.map { points in
            points.compactMap { proxy.convert($0.clCoordinate, to: .named(Self.space)) }
        }
        return NameLayout.place(items, in: CGRect(origin: .zero, size: mapSize).insetBy(dx: 8, dy: 0), avoiding: borders, keepsSeats: big && span < 0.06)
    }

    // MARK: Kopf

    private var header: some View {
        VStack(alignment: .leading, spacing: 0) {
            HStack(spacing: 10) {
                if reviere.isEmpty {
                    Text(T("tab.map")).jk(30, .semibold).foregroundStyle(AppRecipe.ink).accessibilityAddTraits(.isHeader)
                } else {
                    revierMenu
                }
                Spacer(minLength: 0)
                layersMenu
            }
            .frame(minHeight: 44)
            if !reviere.isEmpty { conditions }
            Spacer(minLength: 0)
        }
        .padding(.top, 2)
        .padding(.horizontal, 20)
        .background(alignment: .top) {
            // Deckt bis unter die letzte Zeile, dann schnell aus, damit die Grenze oben klar bleibt.
            LinearGradient(stops: [.init(color: AppRecipe.page, location: 0), .init(color: AppRecipe.page.opacity(0.94), location: reviere.isEmpty ? 0.7 : 0.88),
                                   .init(color: AppRecipe.page.opacity(0), location: 1)], startPoint: .top, endPoint: .bottom)
                .frame(height: reviere.isEmpty ? 130 : big ? 275 : 252)
                .ignoresSafeArea(edges: .top)
                .allowsHitTesting(false)
        }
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
            HStack(spacing: 10) {
                Text(currentRevier?.name ?? "").jk(30, .semibold).lineLimit(1).minimumScaleFactor(0.6)
                Image(systemName: "chevron.down").jk(14, .semibold)
            }
            .foregroundStyle(AppRecipe.ink)
            .frame(minHeight: 44)
            .contentShape(Rectangle())
        }
    }

    private var layersMenu: some View {
        Menu {
            Picker(T("map.kind"), selection: $kindRaw) {
                ForEach(MapKind.allCases) { Text($0.title).tag($0.rawValue) }
            }
            Toggle(T("map.layer.facilities"), isOn: $showFacilities)
            Toggle(T("map.layer.harvests"), isOn: $showHarvests)
            Toggle(T("map.layer.sightings"), isOn: $showSightings)
            if big {
                Button(action: locate) { Label(T("map.locate"), systemImage: "location") }
                let others = facilities.filter { !$0.kind.isSeat }
                if !others.isEmpty {
                    Section(T("map.others")) {
                        ForEach(others) { f in Button(f.name) { focus.seatID = f.id } }
                    }
                }
            }
        } label: {
            RoundIcon(symbol: "square.3.layers.3d", floats: true)
        }
        .accessibilityLabel(T("map.layers"))
    }

    /// Wind groß, rechts was er heißt: wie viele Sitze passen und wie lange Büchsenlicht ist.
    private var conditions: some View {
        let light = place.flatMap { Astro.light(now, lat: $0.lat, lon: $0.lon) }.map(\.line)
        let value: String = slot.map { WindText.spoken($0.direction, $0.strength) } ?? T("wind.choose")
        let spoken: [String?] = [value, windCaption, countLine, light]
        return VStack(alignment: .leading, spacing: 0) {
            // Apples Zeichen und die Datenquellen stehen unten bei den Angaben zur Karte (`footer`).
            if !big { Text(windCaption).jk(15).foregroundStyle(AppRecipe.muted).accessibilityHidden(true) }
            Button { showWind = true } label: {
                VStack(alignment: .leading, spacing: 0) {
                    windValue
                    if !big {
                        Group {
                            if let countLine { Text(countLine).jk(20, .semibold).foregroundStyle(AppRecipe.ink) }
                            if let light { Text(light).jk(15).foregroundStyle(AppRecipe.muted) }
                        }
                        .lineLimit(1).minimumScaleFactor(0.7)
                    }
                    if big, let light { Text(light).jk(20).foregroundStyle(AppRecipe.muted).fixedSize(horizontal: false, vertical: true) }
                }
                .contentShape(Rectangle())
            }
            .buttonStyle(.plain)
            .accessibilityElement(children: .ignore)
            .accessibilityLabel(spoken.compactMap { $0 }.joined(separator: ", "))
            .accessibilityHint(T("wind.choose"))
            .accessibilityAddTraits(.isButton)
        }
    }

    @ViewBuilder private var windValue: some View {
        if let slot {
            HStack(alignment: .firstTextBaseline, spacing: 7) {
                Text(WindText.word(slot.direction).trimmingCharacters(in: .whitespaces)).jk(17).foregroundStyle(AppRecipe.muted)
                Text(WindText.short(slot.direction, slot.strength)).jk(52, .light).foregroundStyle(AppRecipe.ink)
                    .contentTransition(reduceMotion ? .identity : .opacity)
                if slot.strength != nil { Text("Bft").jk(17).foregroundStyle(AppRecipe.muted) }
            }
            .lineLimit(1)
            .minimumScaleFactor(0.6)
            // Große Ziffern bringen viel leere Zeilenhöhe mit.
            .padding(.vertical, -4)
        } else {
            HStack(spacing: 6) {
                Text(T("wind.choose")).jk(26, .semibold)
                Image(systemName: "chevron.right").jk(15, .semibold)
            }
            .foregroundStyle(AppRecipe.ink)
            .frame(minHeight: 50)
        }
    }

    /// Woher der Wert kommt und für wann er gilt. Ein älterer Wert nennt seine Uhrzeit, damit niemand mit altem Wind ansitzt.
    private var windCaption: String {
        guard let slot else { return T(wind.forecastFailed ? "wind.unavailable.short" : "wind.title") }
        let when: String? = slot.isNow ? (wind.isOld(now: now) ? wind.updatedAt?.clock : nil) : SeatText.hour(slot.date)
        if wind.fromForecast { return when.map { T("wind.at", $0) } ?? T("wind.now") }
        return when.map { T("wind.at.hand", $0) } ?? T("wind.now.hand")
    }

    /// „2 Sitze passen jetzt“ oder „… um 16 Uhr“.
    private var countLine: String? {
        guard let slot, !revierSeats.isEmpty, revierSeats.contains(where: { !$0.goodWinds.isEmpty }) else { return nil }
        let count = revierSeats.filter { $0.fit(slot.direction) == .good }.count
        if slot.isNow { return count == 0 ? T("map.fit.now.none") : count == 1 ? T("map.fit.now.one") : T("map.fit.now", count) }
        let time = SeatText.hour(slot.date)
        return count == 0 ? T("map.fit.at.none", time) : count == 1 ? T("map.fit.at.one", time) : T("map.fit.at", count, time)
    }

    private func locate() {
        if location.isDenied { locationDenied = true; return }
        location.request()
        position = .userLocation(fallback: position)
    }

    // MARK: Unten

    private var footer: some View {
        VStack(spacing: 0) {
            Spacer(minLength: 0)
            if let f = moving {
                moveBar(f).padding(.bottom, 20)
            } else if drawing {
                drawBar.padding(.bottom, 20)
            } else {
                HStack(alignment: .bottom, spacing: 12) {
                    // Woher der Wind kommt, gleich über Apples Zeichen zur Karte.
                    if !reviere.isEmpty, wind.fromForecast, wind.direction != nil { WeatherCredit().modifier(Halo()) }
                    Spacer(minLength: 0)
                    if !big {
                        Button(action: locate) { RoundIcon(symbol: "location", floats: true) }
                            .buttonStyle(.plain)
                            .accessibilityLabel(T("map.locate"))
                    }
                }
                // Etwas höher als im Entwurf: darunter stehen Apples rechtliche Hinweise.
                .padding(.bottom, 32)
                Group { if reviere.isEmpty { firstRevier } else { choiceCard } }
                    .padding(.bottom, 106)
            }
        }
        .padding(.horizontal, 16)
        .ignoresSafeArea(edges: .bottom)
        // Auf der Karte wächst die Schrift nur begrenzt, sonst verdecken die Felder das Revier. Dieselben Angaben stehen größer im Reiter „Ansitz“.
        .dynamicTypeSize(...DynamicTypeSize.accessibility2)
    }

    /// Noch kein Revier: was es bringt und der eine Knopf dazu.
    private var firstRevier: some View {
        VStack(alignment: .leading, spacing: 0) {
            Text(T("map.empty.title")).jk(26, .semibold).foregroundStyle(AppRecipe.ink).accessibilityAddTraits(.isHeader)
            Text(T("map.empty.message")).jk(16).foregroundStyle(AppRecipe.muted).padding(.top, 6).padding(.bottom, 16)
            Button(T("map.empty")) { onEntry(.revier, nil, nil) }.buttonStyle(.jkPrimary)
        }
        .fixedSize(horizontal: false, vertical: true)
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(20)
        .jkCard()
    }

    /// Die eine Karte unten: beste Wahl, darunter die Stunden bis zum Lichtende.
    private var choiceCard: some View {
        let day = timeline
        let picks = day.picks
        return VStack(spacing: 0) {
            choice(day)
            if picks.count > 1 {
                JKLine().padding(.horizontal, 16)
                if big { hourStepper(picks) } else { hourRow(picks) }
            }
        }
        .jkCard()
    }

    @ViewBuilder private func choice(_ timeline: WindTimeline) -> some View {
        if revierSeats.isEmpty {
            step(T("sit.noSeats.title"), T("sit.noSeats.message"), T("map.seat.add")) { onEntry(.facility, nil, nil) }
        } else if timeline.now == nil {
            step(nil, T("sit.wind.why"), T("wind.choose")) { showWind = true }
        } else {
            let best = SeatRanking.best(revierSeats, timeline: timeline, near: location.last)
            let message = best == nil ? NoSeat(seats: revierSeats, timeline: timeline) : nil
            Button {
                if let best { focus.seatID = best.id } else { focus.tab = "sit" }
            } label: {
                HStack(spacing: 14) {
                    if !big {
                        ZStack {
                            WindRing(good: best?.goodWinds ?? [], wind: slot?.direction, radius: 23, width: 5, labels: .none)
                            SeatIcon(size: 24, line: 1.9).foregroundStyle(AppRecipe.ink)
                        }
                        .frame(width: 54, height: 54)
                    }
                    VStack(alignment: .leading, spacing: 1) {
                        if let best {
                            if !big { Text(T(timeline.hasForecast ? "sit.best.today" : "sit.best.now")).jk(13, .medium).foregroundStyle(AppRecipe.muted) }
                            Text(best.name).jk(20, .semibold).foregroundStyle(AppRecipe.ink)
                            FitLabel(fit: .good, text: SeatText.state(timeline.outlook(good: best.goodWinds)))
                        } else if let message {
                            Text(message.title).jk(20, .semibold).foregroundStyle(AppRecipe.ink)
                            if let detail = message.detail { Text(detail).jk(15).foregroundStyle(AppRecipe.muted) }
                        }
                    }
                    .multilineTextAlignment(.leading)
                    .fixedSize(horizontal: false, vertical: true)
                    Spacer(minLength: 0)
                    Image(systemName: "chevron.right").jk(15, .medium).foregroundStyle(AppRecipe.muted).accessibilityHidden(true)
                }
                .padding(.horizontal, 16)
                .padding(.vertical, 12)
                .frame(minHeight: 89)
                .contentShape(Rectangle())
            }
            .buttonStyle(.plain)
            .accessibilityElement(children: .combine)
        }
    }

    /// Es fehlt noch etwas: ein Satz und der Knopf dazu.
    private func step(_ title: String?, _ text: String, _ button: String, action: @escaping () -> Void) -> some View {
        VStack(alignment: .leading, spacing: 0) {
            if let title { Text(title).jk(20, .semibold).foregroundStyle(AppRecipe.ink).padding(.bottom, 2) }
            Text(text).jk(15).foregroundStyle(AppRecipe.muted)
            Button(button, action: action).buttonStyle(.jkPrimary).padding(.top, 12)
        }
        .fixedSize(horizontal: false, vertical: true)
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(16)
    }

    private func isChosen(_ s: WindSlot) -> Bool { s.isNow ? hour == nil : hour == s.date }

    private func title(_ s: WindSlot) -> String { s.isNow ? T("sit.nowTitle") : SeatText.hour(s.date) }

    private func hourRow(_ picks: [WindSlot]) -> some View {
        HStack(spacing: 4) {
            ForEach(picks) { s in
                let chosen = isChosen(s)
                Button { Haptics.tick(); hour = s.isNow ? nil : s.date } label: {
                    VStack(spacing: 2) {
                        Text(title(s)).font(.system(size: 13, weight: chosen ? .semibold : .regular))
                            .foregroundStyle(chosen ? AppRecipe.ink : AppRecipe.muted)
                        Text(WindText.from(s.direction, s.strength)).font(.system(size: 15, weight: .semibold)).foregroundStyle(AppRecipe.ink)
                    }
                    .monospacedDigit().lineLimit(1).minimumScaleFactor(0.8)
                    .frame(maxWidth: .infinity, minHeight: 52)
                    .background(chosen ? AppRecipe.soft : .clear, in: RoundedRectangle(cornerRadius: 16, style: .continuous))
                    .contentShape(Rectangle())
                }
                .buttonStyle(.plain)
                .accessibilityElement(children: .ignore)
                .accessibilityLabel(title(s) + ", " + WindText.spoken(s.direction, s.strength))
                .accessibilityAddTraits(chosen ? [.isButton, .isSelected] : .isButton)
            }
        }
        .padding(.horizontal, 8)
        .padding(.vertical, 4)
    }

    /// Sehr große Schrift: eine Stunde, davor und danach ein großer Pfeil.
    private func hourStepper(_ picks: [WindSlot]) -> some View {
        let index = picks.firstIndex { isChosen($0) } ?? 0
        let s = picks[index]
        return HStack(spacing: 0) {
            arrow("chevron.left", "map.hour.before", index > 0) { choose(picks, index - 1) }
            Text(title(s) + ", " + WindText.from(s.direction, s.strength)).jk(17, .semibold).minimumScaleFactor(0.7).lineLimit(1)
                .foregroundStyle(AppRecipe.ink)
                .frame(maxWidth: .infinity)
            .accessibilityElement(children: .ignore)
            .accessibilityLabel(title(s) + ", " + WindText.spoken(s.direction, s.strength))
            arrow("chevron.right", "map.hour.after", index < picks.count - 1) { choose(picks, index + 1) }
        }
        .frame(minHeight: 64)
    }

    private func choose(_ picks: [WindSlot], _ index: Int) { hour = picks[index].isNow ? nil : picks[index].date }

    private func arrow(_ symbol: String, _ label: String, _ enabled: Bool, action: @escaping () -> Void) -> some View {
        Button { Haptics.tick(); action() } label: {
            Image(systemName: symbol).font(.system(size: 22, weight: .semibold))
                .foregroundStyle(enabled ? AppRecipe.ink : AppRecipe.muted.opacity(0.6))
                .frame(width: 60, height: 60).contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .disabled(!enabled)
        .accessibilityLabel(T(label))
    }

    // MARK: Revier zeichnen

    private var drawBar: some View {
        VStack(alignment: .leading, spacing: 10) {
            Text(redrawing.map { T("draw.redo.title", $0.name) } ?? T("draw.title")).jk(22, .semibold).foregroundStyle(AppRecipe.ink)
            Text(T("draw.hint", draft.count)).jk(15).foregroundStyle(AppRecipe.muted)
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
        .padding(16)
        .jkCard()
        // Das Fadenkreuz in der Kartenmitte muss über dem Feld frei bleiben.
        .dynamicTypeSize(...DynamicTypeSize.xLarge)
    }

    private func drawButton(_ key: String, action: @escaping () -> Void) -> some View {
        Button(action: action) {
            Text(T(key)).lineLimit(1).minimumScaleFactor(0.7).frame(maxWidth: .infinity)
        }
        .buttonStyle(JKQuietStyle(minHeight: 46))
    }

    private func moveBar(_ f: Facility) -> some View {
        VStack(alignment: .leading, spacing: 12) {
            Text(T("move.title")).jk(22, .semibold).foregroundStyle(AppRecipe.ink)
            Text(T("move.hint", f.name)).jk(15).foregroundStyle(AppRecipe.muted)
                .fixedSize(horizontal: false, vertical: true)
            Button { if let c = mapCenter { move(f, to: c) } } label: { Text(T("move.here")) }
                .buttonStyle(.jkPrimary)
                .disabled(mapCenter == nil)
            Button(T("common.cancel")) { moving = nil; focus.seatID = f.id; frameCamera() }
                .buttonStyle(JKQuietStyle(minHeight: 46))
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(16)
        .jkCard()
    }

    private func move(_ f: Facility, to c: Coord) {
        f.coord = c
        f.revierID = reviere.first { Geo.contains($0.boundary, c) }?.id ?? f.revierID
        try? context.save()
        moving = nil
        focus.seatID = f.id
        frameCamera()
    }

    private func startDrawing(redraw: Revier? = nil) {
        redrawing = redraw
        moving = nil
        focus.seatID = nil
        draft = []
        drawing = true
        // Foto: Die Grenze ist halb gezeichnet.
        if ScreenshotSupport.open == "draw" { draft = Array(DemoData.boundary.prefix(6)) }
        // Nur aus der Nähe: Eine Landkarte wird nicht neu ausgerichtet, dort bewegt man die Karte ohnehin zuerst.
        if let mapCenter, span < 0.2 { aim(at: mapCenter, span: span) }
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

    /// Kamera auf das gewählte Revier, sonst auf den eigenen Standort. Die Ränder für Kopf und untere Karte rechnet die Karte selbst ein.
    private func frameCamera() {
        guard let b = currentRevier?.boundary, b.count >= 3 else {
            // Fotos ohne Standort zeigen die Gegend des Beispiel-Reviers statt einer Weltkarte.
            position = ScreenshotSupport.isShot
                ? .region(MKCoordinateRegion(center: DemoData.center.clCoordinate, latitudinalMeters: 2600, longitudinalMeters: 2600))
                : .userLocation(fallback: .automatic)
            return
        }
        let lats = b.map(\.lat), lons = b.map(\.lon)
        let south = lats.min() ?? 0, north = lats.max() ?? 0, west = lons.min() ?? 0, east = lons.max() ?? 0
        let tall = north - south, wide = east - west
        // Unten mehr Rand: Dort stehen Apples Zeichen, „Rechtliche Informationen“ und die Wetterquelle, die Grenze läuft nicht hindurch.
        let center = CLLocationCoordinate2D(latitude: (south + north) / 2 - tall * 0.06, longitude: (west + east) / 2)
        // Mindestens etwa 200 m, falls die Ecken aus Versehen fast aufeinander liegen.
        let span = MKCoordinateSpan(latitudeDelta: max(tall * 1.17, 0.002), longitudeDelta: max(wide * 1.03, 0.002))
        position = .region(MKCoordinateRegion(center: center, span: span))
    }
}

/// Passt jetzt keiner: warum, und was heute noch kommt.
struct NoSeat {
    let title: String
    let detail: String?

    init(seats: [Facility], timeline: WindTimeline) {
        if seats.allSatisfy({ $0.goodWinds.isEmpty }) {
            title = T("sit.reason.noWinds")
            detail = nil
        } else if let next = SeatRanking.next(seats, timeline: timeline) {
            title = T("map.fit.now.none")
            detail = T("sit.next", next.seat.name, SeatText.hour(next.slot.date))
        } else {
            title = T(timeline.hasForecast ? "map.fitNone" : "map.fit.now.none")
            detail = nil
        }
    }
}

/// Fläche um alle Reviere herum, mit den Revieren als Aussparung.
enum MapVeil {
    static func polygon(around grounds: [[Coord]]) -> MKPolygon? {
        let all = grounds.flatMap { $0 }
        guard let minLat = all.map(\.lat).min(), let maxLat = all.map(\.lat).max(),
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
}

/// Leere Karte: So sieht eine Grenze aus. Gepunktet, blass und mit dem Wort „Beispiel“, damit sie niemand für echt hält.
private struct ExampleOutline: View {
    private static let corners: [CGPoint] = [
        CGPoint(x: -820, y: 760), CGPoint(x: -100, y: 960), CGPoint(x: 760, y: 860), CGPoint(x: 900, y: 60), CGPoint(x: 620, y: -640), CGPoint(x: -560, y: -560)
    ]

    var body: some View {
        GeometryReader { g in
            let points = Self.corners.map { CGPoint(x: g.size.width / 2 + ($0.x - 60) * 0.165, y: 345 - ($0.y - 140) * 0.165) }
            ZStack(alignment: .topLeading) {
                Path { p in
                    p.addLines(points)
                    p.closeSubpath()
                }
                .stroke(AppRecipe.ink, style: StrokeStyle(lineWidth: 3, lineCap: .round, dash: [0.1, 7.5]))
                .opacity(0.38)
                ForEach(points.indices, id: \.self) { i in
                    Circle().fill(AppRecipe.page).overlay(Circle().strokeBorder(AppRecipe.ink.opacity(0.38), lineWidth: 2.5))
                        .frame(width: 14, height: 14)
                        .position(points[i])
                }
                Text(T("map.example")).font(.system(size: 15, weight: .semibold)).foregroundStyle(AppRecipe.ink)
                    .modifier(Halo())
                    .position(x: points[0].x + 58, y: points[0].y + 38)
            }
        }
        .accessibilityHidden(true)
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

    /// Jemand stellt den Wind gerade selbst, obwohl Apple Wetter eingeschaltet ist.
    @State private var byHand = false

    private var place: Coord? { (reviere.first { $0.id.uuidString == revierRaw } ?? reviere.first)?.center }
    /// Immer nur eine Quelle auf der Seite: Kommt der Wind von Apple, ist hier nichts von Hand zu stellen.
    private var showsApple: Bool { forecast && !byHand && wind.fromForecast && wind.direction != nil }

    var body: some View {
        ScrollView {
            VStack(spacing: 22) {
                PageHead(title: T("wind.title")) {
                    Button { dismiss() } label: { RoundIcon(symbol: "xmark") }
                        .buttonStyle(.plain)
                        .accessibilityLabel(T("common.close"))
                }
                if showsApple { applePart } else { handPart }
                forecastPart
            }
            .frame(maxWidth: .infinity)
            .padding(.horizontal, 20)
            .padding(.top, 14)
            .padding(.bottom, 20)
        }
        .background(AppRecipe.page.ignoresSafeArea())
        .tint(AppRecipe.ink)
        .presentationBackground(AppRecipe.page)
    }

    /// Wind aus Apple Wetter: ansehen, nicht stellen. Der Keil am Kranz zeigt, woher er kommt.
    @ViewBuilder private var applePart: some View {
        ZStack {
            rose
            WindRing(good: [], wind: wind.direction, radius: 108)
        }
        .frame(maxWidth: .infinity)
        words
        VStack(spacing: 6) {
            if let t = wind.updatedAt { Text(T("wind.asOf.apple", t.clock)).jk(15).foregroundStyle(AppRecipe.muted) }
            WeatherCredit()
        }
        Button(T("wind.byHand")) { byHand = true }.buttonStyle(.jkQuiet)
    }

    @ViewBuilder private var handPart: some View {
        RosePicker(selected: wind.direction.map { [$0] } ?? [], color: AppRecipe.ink, onColor: AppRecipe.onInk) {
            wind.set(direction: $0)
        } center: {
            rose
        }
        words
        strengthRow
        VStack(spacing: 12) {
            Text(T("wind.footer")).jk(13).foregroundStyle(AppRecipe.muted).multilineTextAlignment(.center).fixedSize(horizontal: false, vertical: true)
            if forecast, let c = place {
                Button(T("wind.useApple")) {
                    byHand = false
                    if !wind.fromForecast { Task { await wind.refresh(at: c, force: true) } }
                }
                .buttonStyle(.jkQuiet)
            }
        }
    }

    /// In der Mitte die Fahne: dorthin zieht der Geruch bei diesem Wind.
    private var rose: some View {
        Canvas { ctx, size in
            let c = CGPoint(x: size.width / 2, y: size.height / 2)
            ctx.fill(Path(ellipseIn: CGRect(origin: .zero, size: size)), with: .color(AppRecipe.soft))
            if let d = wind.direction {
                WindArt.plume(ctx, at: c, length: size.width / 2 - 6, bearing: d.scentDegrees, color: AppRecipe.ink)
            }
            WindArt.seat(ctx, at: c, radius: 18, fit: .unknown)
        }
        .frame(width: 180, height: 180)
    }

    /// Gewählter Wind in Worten und was er bedeutet; ohne Wahl die Aufforderung.
    private var words: some View {
        VStack(spacing: 4) {
            if let d = wind.direction {
                Text(T("map.wind", showsApple ? SeatText.wind(d, wind.strength) : WindText.from(d))).jk(28, .semibold).foregroundStyle(AppRecipe.ink)
                Text(T("wind.scentTo", WindDir.nearest(d.scentDegrees).longTitle)).jk(16).foregroundStyle(AppRecipe.muted)
            } else {
                Text(T("wind.from")).jk(28, .semibold).foregroundStyle(AppRecipe.ink)
            }
        }
        .multilineTextAlignment(.center)
        .fixedSize(horizontal: false, vertical: true)
        .accessibilityElement(children: .combine)
    }

    /// Windstärke mit zwei großen Knöpfen statt des kleinen Systemschalters.
    private var strengthRow: some View {
        VStack(spacing: 0) {
            HStack(spacing: 12) {
                strengthButton("minus", label: "wind.weaker", step: -1)
                    .disabled((wind.strength ?? 0) == 0)
                Group {
                    if let strength = wind.strength {
                        Text("\(strength)\u{00A0}Bft").jk(26, .semibold)
                    } else {
                        Text(T("wind.strength.none")).jk(16)
                    }
                }
                .foregroundStyle(AppRecipe.ink)
                .multilineTextAlignment(.center)
                .fixedSize(horizontal: false, vertical: true)
                .frame(maxWidth: .infinity)
                strengthButton("plus", label: "wind.stronger", step: 1)
                    .disabled((wind.strength ?? 0) == 8)
            }
        }
    }

    private func strengthButton(_ symbol: String, label: String, step: Int) -> some View {
        Button {
            Haptics.tick()
            wind.set(strength: (wind.strength ?? 0) + step)
        } label: {
            Image(systemName: symbol)
        }
        .buttonStyle(.jkQuiet)
        .frame(width: 84)
        .accessibilityLabel(T(label))
        .accessibilityValue(wind.strength.map { "\($0) Bft" } ?? "")
    }

    /// Wind aus Apple Wetter, nur auf Wunsch (Datenblatt: gerundeter Ort an Apple).
    private var forecastPart: some View {
        VStack(alignment: .leading, spacing: 8) {
            JKLine()
            Toggle(isOn: $forecast) { Text(T("wind.forecast")).jk(16, .semibold).foregroundStyle(AppRecipe.ink) }
                .tint(AppRecipe.flagGood)
                // Der Schalter bleibt innerhalb der Trennlinie.
                .padding(.trailing, 2)
                .frame(minHeight: 54)
                .onChange(of: forecast) { _, on in
                    byHand = false
                    if on, let c = place { Task { await wind.refresh(at: c, force: true) } }
                    if !on { wind.forecastSwitchedOff() }
                }
            // Nicht still scheitern: sagen, warum kein Apple-Wind kommt.
            if forecast, place == nil {
                Text(T("wind.noPlace")).foregroundStyle(AppRecipe.bad)
            } else if forecast, wind.forecastFailed {
                Text(T("wind.unavailable")).foregroundStyle(AppRecipe.bad)
            }
            Text(T("wind.forecast.footer"))
        }
        .jk(13)
        .foregroundStyle(AppRecipe.muted)
        .fixedSize(horizontal: false, vertical: true)
        .frame(maxWidth: .infinity, alignment: .leading)
    }
}

/// Fadenkreuz in der Kartenmitte beim Zeichnen und Verschieben (hell und dunkel lesbar).
struct Crosshair: View {
    /// Bildmitte in der Umrechnung der Karte. Sie kann um die Ränder danebenliegen und dient darum nur als Bezugspunkt für `corrected`.
    static func coordinate(_ proxy: MapProxy, size: CGSize, in space: some CoordinateSpaceProtocol) -> Coord? {
        guard size.width > 0, size.height > 0 else { return nil }
        return proxy.convert(CGPoint(x: size.width / 2, y: size.height / 2), from: space).map { Coord($0) }
    }

    /// Umgerechneter Punkt, verschoben um den Fehler, den dieselbe Umrechnung in der Bildmitte macht.
    static func corrected(_ raw: Coord, middle: Coord, center: Coord) -> Coord {
        Coord(lat: center.lat + raw.lat - middle.lat, lon: center.lon + raw.lon - middle.lon)
    }

    var body: some View {
        ZStack {
            Circle().stroke(AppRecipe.page, lineWidth: 5).frame(width: 30, height: 30)
            Circle().stroke(AppRecipe.ink, lineWidth: 2).frame(width: 30, height: 30)
            Image(systemName: "plus").font(.system(size: 14, weight: .semibold)).foregroundStyle(AppRecipe.ink)
        }
        .shadow(color: .black.opacity(0.15), radius: 2, y: 1)
        .accessibilityHidden(true)
    }
}
