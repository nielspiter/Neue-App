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
        case .standard: return .standard
        case .hybrid: return .hybrid
        case .imagery: return .satellite
        }
    }
    /// `relief`: mit Gelände. Beim Zielen flach, damit jeder Punkt genau unter dem Fadenkreuz liegt.
    func style(relief: Bool) -> MapStyle {
        let ground: MapStyle.Elevation = relief ? .realistic : .flat
        switch self {
        // Mit Wald, Feld, Wasser und Wegen. `MapTone` nimmt die Farbe zurück und verstärkt die Kanten.
        case .standard: return .standard(elevation: ground, emphasis: .automatic, pointsOfInterest: .excludingAll)
        case .hybrid: return .hybrid(elevation: ground, pointsOfInterest: .excludingAll)
        case .imagery: return .imagery(elevation: ground)
        }
    }
}

/// Startbildschirm „Karte“: Die Karte füllt den Schirm, die Geruchsfahne am Sitz ist die Antwort. Oben Wind und Büchsenlicht,
/// unten ein Blatt mit der besten Wahl und dem Band des Büchsenlichts; Ziehen auf eine andere Stunde dreht die Fahnen.
/// Langer Druck setzt einen Eintrag, Tipp auf einen Sitz öffnet `SeatScreen`.
struct MapScreen: View {
    let drawRequest: Int
    let onEntry: (EntryKind, Coord?, UUID?) -> Void

    @Environment(\.modelContext) private var context
    @Environment(CoreServices.self) private var core
    @Environment(WindStore.self) private var wind
    @Environment(LocationProvider.self) private var location
    @Environment(MapFocus.self) private var focus
    @Environment(NetState.self) private var net
    @Environment(SittingLog.self) private var sittings
    @Environment(\.colorScheme) private var scheme
    @Environment(\.dynamicTypeSize) private var typeSize
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @Query(sort: \Revier.created) private var reviere: [Revier]
    @Query(sort: \Facility.name) private var facilities: [Facility]
    @Query(sort: \Harvest.date, order: .reverse) private var harvests: [Harvest]
    @Query(sort: \Sighting.date, order: .reverse) private var sightings: [Sighting]

    @AppStorage("map.kind") private var kindRaw = MapKind.standard.rawValue
    @AppStorage("map.facilities") private var showSeats = true
    /// Kirrung, Suhle, Kamera … erst auf Wunsch oder beim Hineinzoomen: Die Karte beantwortet zuerst, wohin man heute geht.
    @AppStorage(OthersLayer.key) private var showOthers = false
    // Abschüsse nur auf Wunsch oder beim Hineinzoomen.
    @AppStorage("map.harvests.on") private var showHarvests = false
    /// Eigene Sichtungen als Trittsiegel: Sie zeigen, welches Wild wo steht und ob der Geruch dorthin zieht. Auf Wunsch unter „Ebenen“
    /// oder beim Hineinzoomen.
    @AppStorage("map.sightings.on") private var showSightings = false
    @AppStorage("map.revier") private var revierRaw = ""
    @AppStorage(LookVariant.storageKey) private var lookRaw = LookVariant.classic.rawValue

    @State private var position: MapCameraPosition = .automatic
    @State private var editing: Facility?
    @State private var pressed: Coord?
    @State private var drawing = false
    @State private var draft: [Coord] = []
    @State private var askName = false
    @State private var newName = ""
    @State private var showWind = false
    @State private var showLayers = false
    @State private var showQuick = false
    /// Gesetzt: nächster Tipp auf die Karte setzt diese Einrichtung an die neue Stelle.
    @State private var moving: Facility?
    @State private var mapCenter: Coord?  // Kartenmitte = Fadenkreuz (der Finger verdeckt die Stelle nicht)
    /// Sichtbare Höhe der Karte in Grad Breite (klein = nah).
    @State private var span: Double = 1
    @State private var mapSize: CGSize = .zero
    /// Gesetzt: die Grenze dieses Reviers wird neu gezeichnet.
    @State private var redrawing: Revier?
    /// Gesetzt nach dem Neuzeichnen: die neue Größe. Die Namensfrage, die sie beim ersten Zeichnen nennt, kommt dann nicht.
    @State private var newSize: String?
    /// Alte Grenze, solange die Meldung danach offen ist.
    @State private var before: RevierAssign.Before?
    @State private var asksDrop = false
    /// Laufendes Wachsen der Fahnen. Dreht der Wind schon wieder, beginnt es neu, statt dass zwei gegeneinander laufen.
    @State private var growing: Task<Void, Never>?
    /// Flächen aus einer Datei, noch nicht gesichert. Solange welche da sind, zeigt die Karte die Vorschau statt des Fadenkreuzes.
    @State private var found: [BorderFile.Shape] = []
    @State private var foundIndex = 0
    @State private var picksFile = false
    @State private var fileProblem: String?
    @State private var locationDenied = false
    /// Gewählte Stunde auf dem Lichtband, `nil` = jetzt.
    @State private var pickedHour: Date?
    /// Länge der Fahnen beim Wechsel des Windes (0…1), wächst aus dem Sitz.
    @State private var growth = 1.0
    /// Die gemeinsame Uhr, damit Büchsenlicht, Stunden und Wind hier und im „Ansitz“ dieselben sind.
    private var now: Date { focus.clock.now }
    /// Ist die gewählte Stunde vorbei, gilt wieder „jetzt“.
    private var hour: Date? { focus.clock.upcoming(pickedHour) }

    /// Gemessene Höhe der unteren Karte: Apples Zeile und die Wetterquelle stehen immer knapp darüber, in jeder Sprache und Schriftgröße.
    @State private var cardHeight: CGFloat = 214
    /// Gemessene Unterkante des Kopfs, vom oberen Bildschirmrand.
    @State private var headBottom: CGFloat = 118
    /// Gemessene Höhe der Wetterquelle über dem Blatt (neue Gestaltung).
    @State private var creditHeight: CGFloat = 0
    /// Die leere Karte wurde berührt: Statt des Beispiels ist die laufende Karte zu sehen.
    @State private var explored = false

    static let space = "jk.map"
    /// Verbindet Kompass und Karte: Er steht unter unseren Knöpfen, nicht darauf.
    @Namespace private var scope

    private var kind: MapKind { MapKind(rawValue: kindRaw) ?? .standard }
    private var big: Bool { typeSize.isAccessibilitySize }
    private var currentRevier: Revier? {
        reviere.first { !$0.isGone && $0.id.uuidString == revierRaw } ?? reviere.first { !$0.isGone }
    }
    /// Sitze des gewählten Reviers (mit Premium kann es mehrere geben): nur für sie gelten Wind und Licht im Kopf.
    private var revierSeats: [Facility] { facilities.filter { $0.kind.isSeat && $0.belongs(to: currentRevier, known: reviere) } }
    /// Sitze, für die es ein Urteil gibt: alle eigenen; die eines Mitjägers beim Probieren oder mit Abo.
    private var openSeats: [Facility] { revierSeats.filter { !isLocked($0) } }
    private func isLocked(_ f: Facility) -> Bool { GuestGate.locks(f.sharedAt, hasAccess: core.purchases.hasAccess, now: now) }
    private func winds(_ f: Facility) -> [WindDir] { GuestGate.winds(f, hasAccess: core.purchases.hasAccess, now: now) }
    /// Nah genug für Einzelheiten (etwa 1 km sichtbar).
    private var near: Bool { span < 0.010 }
    private var lineColor: Color { kind == .standard ? AppRecipe.ink : .white }
    /// Auf Luftbildern immer die Nachtfarben: weiße Schrift mit dunklem Schein ist über Wald und Feld klar zu lesen.
    private var markScheme: ColorScheme { kind == .standard ? scheme : .dark }
    private var shownFacilities: [Facility] { Self.shown(facilities, seats: showSeats, others: showOthers, near: near) }
    /// Sitze nach ihrem Schalter; Kirrung, Kamera und Co. nach ihrem oder aus der Nähe immer, unabhängig von den Sitzen.
    static func shown(_ facilities: [Facility], seats: Bool, others: Bool, near: Bool) -> [Facility] {
        facilities.filter { $0.kind.isSeat ? seats : others || near }
    }
    private var openSeat: Facility? { facilities.first { $0.id == focus.seatID } }
    /// In der Übersicht stehen neben den Sitzen schon viele andere Zeichen.
    private var isCrowded: Bool {
        let others: Int = showOthers ? facilities.filter { !$0.kind.isSeat }.count : 0
        let animals: Int = (showSightings ? sightings.count : 0) + (showHarvests ? harvests.count : 0)
        return Self.isCrowded(extras: others + animals, near: near)
    }
    /// Dann tragen die übrigen Sitze nur ihren Namen. Haken, Halbkreis oder Kreuz bleiben, die Zeile kommt beim Hineinzoomen und steht immer im „Ansitz“.
    static func isCrowded(extras: Int, near: Bool) -> Bool { !near && extras >= 5 }
    /// Wer in der neuen Gestaltung zuerst einen Platz für seinen Namen bekommt: wer passt, wer heute noch passt, wer nicht passt, zuletzt ohne Urteil.
    static func nameRank(_ outlook: SeatOutlook) -> Int {
        if outlook.fit == .good { return 0 }
        if outlook.fit == .unknown { return 3 }
        return outlook.nextGood != nil ? 1 : 2
    }

    /// Beispiel nur, solange wirklich noch nichts eingetragen ist.
    private var showsExample: Bool {
        !explored && !isAiming && reviere.isEmpty && facilities.isEmpty && harvests.isEmpty && sightings.isEmpty
    }

    // MARK: Wind und Licht

    private var place: Coord? { currentRevier?.center ?? location.last }
    private var dusk: Date? { place.flatMap { Astro.day(now, lat: $0.lat, lon: $0.lon).civilDusk } }
    /// Wind von jetzt bis zum Lichtende.
    private var timeline: WindTimeline { wind.timeline(now: now, dusk: dusk) }
    /// Tag des Sitzblatts, wenn er im Ansitz gewählt wurde und nicht heute ist.
    private var seatDay: Date? { focus.seatDay.flatMap { Calendar.current.isDate($0, inSameDayAs: now) ? nil : $0 } }
    private var seatTimeline: WindTimeline { seatDay.map { wind.timeline(on: $0, now: now, place: place) } ?? timeline }
    /// Der Wind, den Kopf, Fahnen und Farben zeigen: jetzt oder zur gewählten Stunde.
    private var slot: WindSlot? { timeline.starting(at: hour).now }

    /// Beste Wahl zur gewählten Stunde. Sie steht im Blatt und trägt auf der Karte den Ring.
    private var best: Facility? { SeatRanking.best(openSeats, timeline: timeline.starting(at: hour), near: location.last) }

    // MARK: Neue Gestaltung

    private var isBold: Bool { LookVariant.shown(lookRaw) == .bold }
    /// Neuer Aufbau. Bei sehr großer Schrift gilt für beide Gestaltungen derselbe: Dort steht die Antwort schon oben.
    private var isNew: Bool { isBold && !big }
    /// Oberer Rand der freien Karte. Neu beginnt sie unter dem deckenden Kopf und seinem kurzen Auslauf.
    private var mapTop: CGFloat { headBottom + (big ? 34 : isNew ? (isShortScreen ? 8 : 14) : 10) }
    /// So viel bleibt zwischen Revier und Blatt frei für die Quellen von Karte und Wetter.
    private var creditRoom: CGFloat {
        let hasCredit = !reviere.isEmpty && timeline.now?.isApple == true
        return CreditRoom.height(credit: hasCredit ? creditHeight : 0, isSmall: isNew && isShortScreen)
    }
    /// Passt keiner: der Sitz, der am nächsten dran ist. Er trägt auf der Karte den Ring, ohne als Empfehlung zu gelten.
    private var nearest: Facility? {
        guard isBold, best == nil else { return nil }
        return SeatRanking.nearest(openSeats, timeline: timeline.starting(at: hour), near: location.last)
    }
    /// Die Karte fragt nach dem Wind, solange keiner bekannt ist und die Antwort einem Sitz etwas sagt.
    private var asksWind: Bool {
        guard isBold, !isAiming, slot == nil else { return false }
        return openSeats.contains { !$0.goodWinds.isEmpty }
    }
    /// Der Ring zum Antippen. Bei sehr großer Schrift, und auf dem kleinen iPhone schon früher, fragt das Blatt mit einem Knopf.
    private var askLayout: WindAskLayout? {
        guard asksWind, WindAskLayout.hasRoom(screen: mapSize, typeSize: typeSize) else { return nil }
        return WindAskLayout(screen: mapSize, top: mapTop, bottom: mapBottom)
    }

    /// Neue Gestaltung: kein Büchsenlicht, jetzt oder zur gewählten Stunde. Ein passender Wind heißt dann nicht, dass man ansitzen kann.
    private var isDark: Bool {
        guard isBold, let place else { return false }
        return MapHeadline.isDark(Astro.light(hour ?? now, lat: place.lat, lon: place.lon))
    }

    private var light: Astro.LightStatus? { place.flatMap { Astro.light(now, lat: $0.lat, lon: $0.lon) } }
    /// „noch 2 Std. 54 Min.“, nur solange Büchsenlicht ist.
    private var remaining: String? {
        guard case .some(.until(let dusk)) = light else { return nil }
        return T("sit.remaining", dusk.timeIntervalSince(now).hoursMinutes)
    }

    var body: some View {
        layers
        .mapScope(scope)
        .onAppear(perform: frameCamera)
        // Datenschutz: an Apple Wetter geht nur der gerundete Reviermittelpunkt, nie der eigene Standort.
        // Läuft neu, wenn ein anderes Revier gewählt, seine Grenze geändert oder es gelöscht wird.
        .task(id: currentRevier?.center) {
            if let c = currentRevier?.center { await wind.refresh(at: c) } else { wind.forgetPlace() }
        }
        .onChange(of: drawing || moving != nil, initial: true) { _, busy in focus.isEditingMap = busy }
        .onChange(of: drawRequest) { _, _ in startDrawing() }
        .onChange(of: currentRevier?.id) { _, _ in pickedHour = nil; frameCamera() }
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
        .sheet(isPresented: $showQuick) {
            QuickSeatSheet(fallback: focus.center) { c in
                pickedHour = nil
                if currentRevier == nil { aim(at: c, span: 0.008) }
            }
        }
        .sheet(isPresented: $showWind) { WindPicker().presentationDetents([.large]) }
        .sheet(isPresented: $showLayers) {
            LayersSheet(boundary: currentRevier?.boundary ?? [], others: facilities.filter { !$0.kind.isSeat }) { id in
                showLayers = false
                focus.seatID = id
            }
        }
        .onChange(of: facilities.count, initial: true) { _, _ in
            if ScreenshotSupport.lastHour, hour == nil { pickedHour = timeline.picks.last?.date }
            if ScreenshotSupport.open == "seat", focus.seatID == nil { focus.seatID = facilities.first { $0.name == DemoData.photoSeat }?.id }
            if ScreenshotSupport.open == "seatBest", focus.seatID == nil { focus.seatID = facilities.first { $0.name == DemoData.bestSeat }?.id }
            if ScreenshotSupport.open == "seatRunning", focus.seatID == nil, let f = facilities.first(where: { $0.name == DemoData.bestSeat }) {
                sittings.begin(seatID: f.id, name: f.name, revierID: f.revierID, at: ScreenshotSupport.now.addingTimeInterval(-95 * 60))
                focus.seatID = f.id
            }
            if ScreenshotSupport.open == "seatTomorrow", focus.seatID == nil, let f = facilities.first(where: { $0.name == DemoData.bestSeat }) {
                focus.open(f.id, on: ScreenshotSupport.now.addingTimeInterval(86_400))
            }
            if ScreenshotSupport.open == "wind" { showWind = true }
            if ScreenshotSupport.open == "layers" { showLayers = true }
        }
    }

    private var layers: some View {
        ZStack {
            map.ignoresSafeArea().accessibilityHidden(openSeat != nil)
            if showsExample {
                ExampleGround(kind: kind, top: headBottom + 16, bottom: mapBottom + 44)
                    .contentShape(Rectangle())
                    // Berühren holt die laufende Karte am eigenen Ort hervor.
                    .gesture(DragGesture(minimumDistance: 0).onEnded { _ in explored = true; location.request() })
                    .ignoresSafeArea()
                    .transition(.opacity)
            }
            if let ask = askLayout {
                WindAskRing(layout: ask) { wind.set(direction: $0) }
                    .position(ask.center)
                    .ignoresSafeArea()
                    .accessibilityHidden(openSeat != nil)
            }
            if !drawing, moving == nil { header.accessibilityHidden(openSeat != nil) }
            footer.accessibilityHidden(openSeat != nil)
            if let seat = openSeat {
                SeatScreen(seat: seat, timeline: seatTimeline, hour: seatDay == nil ? hour : nil, otherDay: seatDay, near: location.last, onEntry: onEntry,
                           onMove: { focus.seatID = nil; moving = seat; aim(at: seat.coord, span: 0.008) }, onEdit: { editing = seat })
                    .transition(.opacity)
            }
        }
        .animation(reduceMotion ? nil : .easeOut(duration: 0.2), value: focus.seatID)
        .animation(reduceMotion ? nil : .easeOut(duration: 0.2), value: showsExample)
        .alert(T("draw.redrawn"), isPresented: Binding(get: { newSize != nil }, set: { if !$0 { newSize = nil } }), presenting: newSize) { _ in
            Button(T("draw.redrawn.undo"), action: undoRedraw)
            Button(T("common.done"), role: .cancel) { before = nil }
        } message: { size in
            Text(size)
        }
        // Werden Kopf oder Blatt höher oder niedriger, passt sich der Ausschnitt an, solange niemand die Karte selbst bewegt hat.
        .onChange(of: cardHeight) { _, _ in reframe() }
        .onChange(of: headBottom) { _, _ in reframe() }
        .onChange(of: creditRoom) { _, _ in if isNew { reframe() } }
        .onChange(of: showsSigns) { _, _ in if isShortScreen { reframe() } }
        // Der Ring steht fest: Das Revier rückt hinein, sobald er erscheint, und danach zurück.
        .onChange(of: askLayout) { old, new in
            if new != nil, old == nil || !position.positionedByUser { frameCamera() } else { reframe() }
        }
    }

    private func reframe() {
        if currentRevier != nil, !isAiming, !position.positionedByUser, !position.followsUserLocation { frameCamera() }
    }

    /// Fahnen wachsen beim Wechsel des Windes in 0,28 s aus dem Sitz. MapKit blendet Flächen nicht selbst über, darum in kleinen Schritten.
    private func regrow() {
        guard !reduceMotion, !ScreenshotSupport.isShot else { return }
        growing?.cancel()
        growing = Task { @MainActor in
            for step in 1...14 {
                guard !Task.isCancelled else { return }
                let t = Double(step) / 14
                growth = 1 - pow(1 - t, 3)
                try? await Task.sleep(for: .milliseconds(20))
            }
            guard !Task.isCancelled else { return }
            growth = 1
        }
    }

    // MARK: Karte

    private var map: some View {
        MapReader { proxy in
            let lead = best?.id, day = timeline.starting(at: hour)
            let chosen = lead ?? nearest?.id
            let drawn = marks(proxy, chosen: chosen, hasChoice: lead != nil, day: day)
            let look = MapTone.look(kind, dark: scheme == .dark, isBold: isBold), isDark = self.isDark
            // Im Ring bleibt Norden oben, sonst stimmten seine Richtungen nicht mehr.
            Map(position: $position, interactionModes: asksWind ? [.pan, .zoom] : .all, scope: scope) {
                UserAnnotation()
                // Unter den Namen: nachts Waldgrün statt Apples Petrol, am Tag ein Hauch Weiß gegen das grelle Grün.
                if let shade { MapPolygon(shade).foregroundStyle(scheme == .dark ? (isBold ? MapTone.boldNightTint : MapTone.nightTint) : MapTone.dayTint).mapOverlayLevel(level: .aboveRoads) }
                if let veil { MapPolygon(veil).foregroundStyle(veilColor).mapOverlayLevel(level: veilLevel) }
                ForEach(reviere) { r in
                    if r.boundary.count >= 3 {
                        // Nur die Linie: Jede Fläche mit derselben Kante zeigte auf dem Gerät einen grauen zweiten Rand daneben.
                        MapPolyline(coordinates: (r.boundary + [r.boundary[0]]).map(\.clCoordinate))
                            .stroke(lineColor, style: StrokeStyle(lineWidth: 3, lineCap: .round, lineJoin: .round))
                            // Über dem Schleier, der auch die Orts- und Flussnamen außerhalb des Reviers zurücknimmt.
                            .mapOverlayLevel(level: .aboveLabels)
                    }
                }
                if drawing { draftContent }
                if showHarvests || near {
                    ForEach(harvests) { h in
                        Annotation(h.displayName, coordinate: h.coord.clCoordinate) {
                            TrackDot(species: h.species).environment(\.colorScheme, markScheme).mapLookUndone(look)
                        }
                        .annotationTitles(.hidden)
                    }
                }
                if showSightings || near {
                    ForEach(sightings.filter { near || drawn.traces[$0.id] != nil }) { s in
                        Annotation(s.species.title, coordinate: s.coord.clCoordinate) {
                            SightingTrace(species: s.species, day: s.date)
                                .offset(x: drawn.traces[s.id]?.x ?? 0, y: drawn.traces[s.id]?.y ?? 0)
                                .environment(\.colorScheme, markScheme)
                                .mapLookUndone(look)
                        }
                        .annotationTitles(.hidden)
                    }
                }
                ForEach(shownFacilities) { f in
                    Annotation(f.name, coordinate: f.coord.clCoordinate) {
                        Button { focus.seatID = f.id } label: {
                            pin(f, day: day, chosen: chosen, hasChoice: lead != nil, isDark: isDark, marks: drawn)
                        }
                        .buttonStyle(.plain)
                        .allowsHitTesting(!drawing && moving == nil)
                        .environment(\.colorScheme, markScheme)
                        .mapLookUndone(look)
                    }
                    .annotationTitles(.hidden)
                }
            }
            .mapStyle(kind.style(relief: !isAiming))
            // Der Maßstab erscheint nur beim Zoomen, der Kompass nur beim Drehen; er steht unter den Knöpfen oben rechts.
            .mapControls { MapScaleView() }
            // Karten-Zeichen und „Rechtliche Informationen“ von Apple stehen dadurch frei über der unteren Karte.
            // Beim Zeichnen und Verschieben oben und unten gleich viel: Nur dann ist die gemeldete Kartenmitte genau die Bildmitte mit dem Fadenkreuz.
            .safeAreaPadding(EdgeInsets(top: paddingTop, leading: 16, bottom: paddingBottom, trailing: 16))
            .onMapCameraChange(frequency: .continuous) { ctx in
                let c = Coord(ctx.camera.centerCoordinate)
                mapCenter = c
                span = ctx.region.span.latitudeDelta
                focus.center = span < 0.05 ? c : nil  // nur nah genug (etwa 5 km) gilt die Kartenmitte als Ort
            }
            .onGeometryChange(for: CGSize.self) { $0.size } action: { mapSize = $0 }
            .mapLook(look)
            .overlay {
                if isAiming, found.isEmpty { Crosshair().allowsHitTesting(false) }
            }
            .onTapGesture(coordinateSpace: .named(Self.space)) { point in
                guard isAiming, found.isEmpty, let c = tapped(point, proxy) else { return }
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
    private var paddingTop: CGFloat { isAiming ? 266 : mapTop }
    private var paddingBottom: CGFloat { isAiming ? 266 : mapBottom + (big ? 34 : 0) }

    /// Neue Gestaltung: Versatz der Umrechnung, gemessen an der Kartenmitte. Hat niemand die Karte bewegt, ist das die Mitte des gewählten Ausschnitts.
    private func fieldShift(_ proxy: MapProxy) -> CGVector {
        let framed: CLLocationCoordinate2D? = position.positionedByUser ? nil : position.region?.center
        guard let center = framed ?? mapCenter?.clCoordinate else { return .zero }
        return MapField.shift(middle: proxy.convert(center, to: .named(Self.space)), size: mapSize, top: paddingTop, bottom: paddingBottom)
    }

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
        // Eine Datei bringt Hunderte Punkte mit; dort genügt die Linie.
        ForEach(Array((found.isEmpty ? draft : []).enumerated()), id: \.offset) { item in
            Annotation("", coordinate: item.element.clCoordinate) {
                Circle().fill(AppRecipe.ink).frame(width: 14, height: 14).overlay(Circle().stroke(AppRecipe.page, lineWidth: 2))
            }
        }
    }

    /// Schleier über allem außerhalb der eigenen Reviere: Er hebt sie hervor, ohne die Karte zu verdecken. Nicht beim Zielen.
    private var veil: MKPolygon? {
        let grounds = reviere.map(\.boundary).filter { $0.count >= 3 }
        guard !isAiming, let first = grounds.first?.first else { return nil }
        let holes = grounds.map { points -> MKPolygon in
            let corners = Self.widened(points, by: borderHalf(points))
            return MKPolygon(points: corners, count: corners.count)
        }
        let outer = Self.surroundings(first)
        return MKPolygon(coordinates: outer, count: outer.count, interiorPolygons: holes)
    }

    /// Neue Gestaltung: Solange die Karte das ganze Revier zeigt, deckt der Schleier auch fremde Ortsnamen fast ganz zu. Wer sie selbst bewegt, sucht
    /// etwas und sieht sie wieder.
    private var hidesPlaces: Bool { isNew && kind == .standard && !position.positionedByUser && !position.followsUserLocation }

    /// Nachts liegt auch der Schleier unter den Namen, Flüsse und Orte wären sonst nicht zu lesen. Ausnahme: `hidesPlaces`.
    private var veilLevel: MKOverlayLevel { scheme == .dark && !hidesPlaces ? .aboveRoads : .aboveLabels }

    /// Auf Luftbildern immer dunkel: Heller Schleier sähe dort wie Nebel aus. Am Tag so dicht, dass Apples Ortsnamen, die sich nicht abschalten lassen,
    /// neben der Grenze kaum noch zu sehen sind.
    private var veilColor: Color {
        if kind != .standard { return Color.black.opacity(0.45) }
        guard scheme == .dark else { return AppRecipe.page.opacity(hidesPlaces ? 0.92 : 0.74) }
        // Liegt unter `mapLook` und wird mit abgestimmt: gegengerechnet, damit das Land außerhalb nicht schwarz wird.
        return Color(white: MapTone.night.undone(0.045)).opacity(hidesPlaces ? 0.85 : 0.55)
    }

    /// Gut die halbe Breite der Grenzlinie in Kartenpunkten bei der jetzigen Größe. Grob gestuft, damit nicht jeder Zoom einen neuen Schleier baut.
    private func borderHalf(_ points: [Coord]) -> Double {
        let lats = points.map(\.lat), height = (lats.max() ?? 0) - (lats.min() ?? 0)
        // Vor der ersten Kameramessung gilt die Größe des Reviers.
        let shown = min(span, height * 2.5)
        guard shown > 0, mapSize.height > 0, let c = points.first?.clCoordinate else { return 0 }
        let meters = shown * 111_000 / mapSize.height * 1.9
        return pow(1.2, (log(meters) / log(1.2)).rounded()) * MKMapPointsPerMeterAtLatitude(c.latitude)
    }

    /// Umriss, dessen Kanten um `d` nach außen rücken: Der Schleier beginnt erst neben der Grenzlinie. Die Karte ordnet beide nicht verlässlich,
    /// und läge er obenauf, wäre die äußere Hälfte der Linie grau.
    static func widened(_ border: [Coord], by d: Double) -> [MKMapPoint] {
        let p = border.map { MKMapPoint($0.clCoordinate) }
        guard d > 0, p.count >= 3 else { return p }
        let area = p.indices.reduce(0.0) { $0 + p[$1].x * p[($1 + 1) % p.count].y - p[($1 + 1) % p.count].x * p[$1].y }
        let side = area > 0 ? 1.0 : -1.0
        func outward(_ a: MKMapPoint, _ b: MKMapPoint) -> (x: Double, y: Double)? {
            let dx = b.x - a.x, dy = b.y - a.y, length = hypot(dx, dy)
            return length > 0 ? (dy / length * side, -dx / length * side) : nil
        }
        return p.indices.map { i in
            let here = p[i]
            guard let m = outward(p[(i + p.count - 1) % p.count], here) ?? outward(here, p[(i + 1) % p.count]),
                  let n = outward(here, p[(i + 1) % p.count]) ?? Optional(m) else { return here }
            // Spitze Ecken höchstens doppelt so weit, sonst stünde dort ein heller Zacken.
            let share = max(0.5, 1 + m.x * n.x + m.y * n.y)
            return MKMapPoint(x: here.x + (m.x + n.x) / share * d, y: here.y + (m.y + n.y) / share * d)
        }
    }

    /// Dieselbe Fläche ohne Aussparung, für den Farbton der Karte.
    private var shade: MKPolygon? {
        guard kind == .standard, !isAiming, let first = reviere.first(where: { $0.boundary.count >= 3 })?.boundary.first else { return nil }
        let outer = Self.surroundings(first)
        return MKPolygon(coordinates: outer, count: outer.count)
    }

    /// Gut 200 km in jede Richtung: Weiter hinaus zoomt niemand, der ein Revier ansieht.
    static func surroundings(_ c: Coord) -> [CLLocationCoordinate2D] {
        [(2.0, -3.0), (2.0, 3.0), (-2.0, 3.0), (-2.0, -3.0)].map { CLLocationCoordinate2D(latitude: c.lat + $0.0, longitude: c.lon + $0.1) }
    }

    private func scentColor(_ f: Facility, _ w: WindDir?) -> Color {
        let fit = WindFit.rate(wind: w, good: winds(f))
        return fit == .unknown ? lineColor : AppRecipe.flagColor(fit)
    }

    /// Was die Karte für die Zeichen ausrechnet: Namen, Fahnen, kleine Verschiebungen dicht stehender Zeichen und welche Sichtungen Platz haben.
    private struct Marks {
        var names: [UUID: NameLayout.Spot] = [:]
        var plumes: [UUID: CGVector] = [:]
        var shifts: [UUID: CGPoint] = [:]
        var traces: [UUID: CGPoint] = [:]
        /// Neue Gestaltung, viele Sitze im Bild (`SeatNames.isMany`): nur Namen, keine zweite Zeile.
        var isBare = false
        /// Dann die Sitze, die groß und mit Namen dastehen (`SeatNames.leading`); `nil` = alle.
        var leading: Set<UUID>?
        /// „Dein Geruch“ an der Fahne des empfohlenen Sitzes, gegenüber seinem Zeichen.
        var scentTag: CGPoint?
    }

    private func role(_ f: Facility, _ outlook: SeatOutlook, chosen: UUID?, hasChoice: Bool, leading: Set<UUID>?) -> FacilityPin.Role {
        let role = FacilityPin.role(f.kind.isSeat ? outlook.fit : .unknown, isChosen: f.id == chosen, isOpen: f.id == focus.seatID, hasChoice: hasChoice,
                                    isBold: isBold, near: near)
        guard f.kind.isSeat, let leading, !leading.contains(f.id) else { return role }
        return role.silent(hasFit: outlook.fit != .unknown)
    }

    /// Jeder Sitz trägt seine Fahne; nur der, von dem unten die Rede ist, die volle und den Ring. Neben ihm treten die übrigen zurück, in der neuen
    /// Gestaltung die unpassenden bis auf ein kleines Kreuz im Kreis (`FacilityPin.role`).
    private func pin(_ f: Facility, day: WindTimeline, chosen: UUID?, hasChoice: Bool, isDark: Bool, marks: Marks) -> FacilityPin {
        let outlook = day.outlook(good: winds(f))
        let role: FacilityPin.Role = self.role(f, outlook, chosen: chosen, hasChoice: hasChoice, leading: marks.leading)
        let plume: ScentPlumeView? = marks.plumes[f.id].map { plumeView(f, $0, isQuiet: hasChoice && f.id != chosen) }
        return FacilityPin(facility: f, wind: slot?.direction, outlook: outlook, isChosen: f.id == chosen, isNearest: !hasChoice,
                           isNeutral: askLayout != nil, isQuiet: role.isQuiet, isFaint: role.isFaint, isDot: role.isDot, isMild: role.isMild,
                           isRaised: role.isRaised, isBrief: isCrowded, isBare: marks.isBare,
                           isTight: marks.isBare && isShortScreen, isFramed: isBold, isDark: isDark,
                           name: marks.names[f.id], plume: plume,
                           scentTag: f.id == chosen ? marks.scentTag : nil, shift: marks.shifts[f.id] ?? .zero)
    }

    private func plumeView(_ f: Facility, _ reach: CGVector, isQuiet: Bool) -> ScentPlumeView {
        let color = scentColor(f, slot?.direction), isDrawn = kind == .standard
        // Auf dem Luftbild bleiben alle Fahnen kräftig, sonst gehen sie im Wald unter; nachts treten sie darum auch weniger zurück.
        let quiet = (scheme == .dark ? 0.8 : 0.55) * (WindFit.rate(wind: slot?.direction, good: winds(f)) == .good ? 1 : 0.8)
        return ScentPlumeView(reach: reach, color: color, threadColor: isDrawn ? color.opacity(0.85) : .white.opacity(0.9), strength: isQuiet && isDrawn ? quiet : 1)
    }

    /// Wie weit und wohin die Fahne eines Sitzes auf dem Bildschirm reicht. Gemessen wird nur der Abstand zweier Punkte, ein Versatz der Karte hebt sich auf.
    private func plumeReach(_ f: Facility, from: CGPoint, _ proxy: MapProxy) -> CGVector? {
        guard let slot else { return nil }
        let tip = f.coord.offset(meters: ScentFlag.length(slot.strength), bearing: slot.direction.scentDegrees)
        guard let to = proxy.convert(tip.clCoordinate, to: .named(Self.space)) else { return nil }
        return ScentPlumeView.capped(CGVector(dx: to.x - from.x, dy: to.y - from.y))
    }

    /// Fahnen und Beschriftungen dort, wo sie nichts verdecken und nicht auf der Grenze stehen. Sitze sind immer
    /// beschriftet, Kirrung, Suhle und Co. nah herangezoomt, in der Übersicht nur, wo ringsum frei ist. Hat ein Name keinen Platz, bleibt das Zeichen antippbar.
    private func marks(_ proxy: MapProxy, chosen: UUID?, hasChoice: Bool, day: WindTimeline) -> Marks {
        guard !drawing, mapSize.width > 0, span < 0.2 else { return Marks() }
        let facilities = shownFacilities
        guard !facilities.isEmpty else { return Marks(traces: traces(proxy, around: [])) }
        var result = Marks(), items: [NameLayout.Item] = [], short: [UUID: CGSize] = [:], reaches: [UUID: CGVector] = [:]
        let isDark = self.isDark
        // Nur wo die Karte frei liegt: nicht unter dem Kopf mit seinem Verlauf und nicht unter dem Blatt.
        let usualTop: CGFloat = big ? 30 : isNew ? (isShortScreen ? MapField.smallHeadGap : MapField.headGap) : 0
        let top: CGFloat = headBottom + (showsSigns ? max(usualTop, MapSigns.height(isSmall: isShortScreen) + 2) : usualTop)
        // Neu läuft auch kein Name durch die Quellen über dem Blatt. Bei sehr großer Schrift steht Apples Angabe höher.
        let sources: CGFloat = big ? (isBold ? 60 : 44) : isNew ? creditRoom - 6 : 0
        let open: CGRect = MapField.open(size: mapSize, top: top, bottom: mapBottom + sources, shift: isBold ? fieldShift(proxy) : .zero)
        if isNew {
            let seats: [CGPoint] = facilities.filter { $0.kind.isSeat }.compactMap { proxy.convert($0.coord.clCoordinate, to: .named(Self.space)) }
            result.isBare = SeatNames.isMany(seats, in: open)
        }
        let isBare: Bool = result.isBare, isTight: Bool = isBare && isShortScreen
        // Der gewählte Sitz zuerst: Sein Name bekommt den besten Platz. Neu folgen die passenden (`nameRank`).
        var rest: [Facility] = facilities.filter { $0.id != chosen }
        if isNew {
            let ranked: [(rank: Int, seat: Facility)] = rest.map { (rank: Self.nameRank(day.outlook(good: winds($0))), seat: $0) }
            rest = (0...3).flatMap { (rank: Int) -> [Facility] in ranked.filter { $0.rank == rank }.map { $0.seat } }
        }
        // Der gerade geöffnete gleich danach: Auch sein Name steht immer da.
        let opened: UUID? = isBold ? focus.seatID : nil
        if let opened { rest = rest.filter { $0.id == opened } + rest.filter { $0.id != opened } }
        // Viele Sitze in der Übersicht: Nur der gewählte und wenige weitere heißen beim Namen. Antippen oder Hineinzoomen nennt die übrigen.
        if isBare, !near, let chosen {
            let candidates: [SeatNames.Candidate] = rest.compactMap { f -> SeatNames.Candidate? in
                guard f.kind.isSeat, let p = proxy.convert(f.coord.clCoordinate, to: .named(Self.space)), open.contains(p) else { return nil }
                let outlook = day.outlook(good: winds(f))
                let isFitting: Bool = hasChoice ? outlook.fit == .good : outlook.nextGood != nil
                return isFitting ? SeatNames.Candidate(id: f.id, until: outlook.goodUntil) : nil
            }
            var leading: Set<UUID> = SeatNames.leading(candidates)
            leading.insert(chosen)
            if let opened { leading.insert(opened) }
            result.leading = leading
        }
        for f in facilities.filter({ $0.id == chosen }) + rest {
            guard let p = proxy.convert(f.coord.clCoordinate, to: .named(Self.space)) else { continue }
            let isSeat = f.kind.isSeat, isChosen = f.id == chosen
            let outlook = day.outlook(good: winds(f))
            let role: FacilityPin.Role = self.role(f, outlook, chosen: chosen, hasChoice: hasChoice, leading: result.leading)
            let isSilent: Bool = isSeat && !(result.leading?.contains(f.id) ?? true)
            let isQuiet: Bool = role.isQuiet
            let isNamed: Bool = FacilityPin.isNamed(isSeat: isSeat, near: near) && !(role.isFaint && big) && !isSilent
            let lines = isNamed ? FacilityPin.lines(f, outlook: outlook, wind: day.now?.direction, isChosen: isChosen, isQuiet: isQuiet, isBrief: isCrowded,
                                                      isBare: isBare, isTight: isTight, isDark: isDark, isFaint: role.isFaint,
                                                      isMild: role.isMild, isRaised: role.isRaised, large: big) : []
            short[f.id] = FacilityPin.shortSize(lines, isFramed: isBold, large: big)
            if isSeat, !role.isFaint { reaches[f.id] = plumeReach(f, from: p, proxy) }
            items.append(NameLayout.Item(id: f.id, isSeat: isSeat, point: p, home: p,
                                         radius: FacilityPin.radius(isSeat: isSeat, isChosen: isChosen, isQuiet: isQuiet, hasFit: outlook.fit != .unknown,
                                                                    isTight: isTight, isFaint: role.isFaint, isMild: role.isMild,
                                                                    isRaised: role.isRaised, isDot: role.isDot, large: big),
                                         size: FacilityPin.size(lines), isMinor: isQuiet || role.isFaint || !isSeat, isSpare: role.isFaint))
        }
        let points = SpotLayout.nudged(items.map(\.point), radii: items.map(\.radius), fixed: items.firstIndex { $0.id == chosen })
        for i in items.indices {
            result.shifts[items[i].id] = CGPoint(x: points[i].x - items[i].point.x, y: points[i].y - items[i].point.y)
            items[i].point = points[i]
        }
        // Der Haken am gewählten Sitz ragt über dessen Ring hinaus.
        if isBold, let i = items.firstIndex(where: { $0.id == chosen && $0.isSeat }), day.now != nil {
            let radius: CGFloat = FacilityPin.disc(isChosen: true, isQuiet: false, hasFit: true, isTight: isTight, large: big)
            items[i].mark = SeatPin.markBox(at: items[i].point, radius: radius, markLeads: SeatPin.markLeads(slot?.direction))
        }
        let borders: [[CGPoint]] = reviere.map(\.boundary).filter { $0.count >= 3 }.map { points in
            points.compactMap { proxy.convert($0.clCoordinate, to: .named(Self.space)) }
        }
        // `flags`: wie gezeichnet. `reserved`: vor dem Kürzen an der Grenze, danach richten sich die Namen; sie bleiben so, wo sie waren.
        var flags: [[CGPoint]] = [], reserved: [[CGPoint]] = [], leadReach: CGVector?
        for item in items {
            guard var reach = reaches[item.id] else { continue }
            let others = items.filter { $0.id != item.id }.map { (point: $0.point, radius: $0.radius) }
            if item.id == chosen {
                reach = PlumeRoom.leading(reach, from: item.point, start: item.radius, others: others)
            } else if isBare {
                reach = PlumeRoom.stub(reach, start: item.radius)
            } else {
                if hasChoice { reach = PlumeRoom.quiet(reach, start: item.radius) }
                reach = PlumeRoom.trimmed(reach, from: item.point, start: item.radius, others: others)
            }
            // Nah herangezoomt zeigt die Fahne ihre echte Länge: Dort zählt, wen sie erreicht.
            if isBold, !near { reach = PlumeRoom.clear(reach, from: item.point, others: others) }
            reserved.append(ScentPlumeView.outline(at: item.point, reach: reach))
            // In der Übersicht endet jede Fahne vor der Grenze ihres Reviers und im freien Kartenfeld. Nur die des gewählten Sitzes behält einen Rest.
            if isNew, !near {
                let least: CGFloat = item.id == chosen ? item.radius + PlumeRoom.stubLength : 0
                reach = PlumeRoom.inside(reach, from: item.point, borders: borders, field: open, least: least)
            }
            if item.id == chosen, hypot(reach.dx, reach.dy) > item.radius + PlumeRoom.stubLength { leadReach = reach }
            // Beim Wechsel des Windes wächst die Fahne; die Namen richten sich gleich nach ihrer vollen Länge und springen nicht.
            flags.append(ScentPlumeView.outline(at: item.point, reach: reach))
            let grown = max(growth, 0.05)
            result.plumes[item.id] = ScentPlumeView.capped(CGVector(dx: reach.dx * grown, dy: reach.dy * grown))
        }
        // Neu und bei sehr großer Schrift steht nie ein Name auf der Grenze: Erst wird er kleiner, dann entfällt er; das Zeichen bleibt antippbar.
        let always: Set<UUID> = Set([chosen, opened].compactMap { $0 })
        result.names = isBold ? SeatNames.spots(items, short: short, in: open, avoiding: borders, plumes: reserved, strict: big, always: always)
            : NameLayout.spots(items, short: short, in: open, avoiding: borders, plumes: reserved, strict: big)
        var boxes: [CGRect] = items.flatMap { item -> [CGRect] in
            let sign = CGRect(x: item.point.x - item.radius, y: item.point.y - item.radius, width: 2 * item.radius, height: 2 * item.radius)
            guard let spot = result.names[item.id] else { return [sign] }
            let size = spot.isShort ? short[item.id] ?? item.size : item.size
            return [sign, CGRect(x: item.point.x + spot.offset.x - size.width / 2, y: item.point.y + spot.offset.y - size.height / 2,
                                 width: size.width, height: size.height)]
        }
        if isNew, hasChoice, !isCrowded, !isBare, askLayout == nil, let lead = items.first(where: { $0.id == chosen }), let reach = leadReach {
            let tip = CGPoint(x: lead.point.x + reach.dx, y: lead.point.y + reach.dy), size = ScentTag.box
            if let middle = ScentTag.spot(tip: tip, size: size, around: boxes, in: open, avoiding: borders, plumes: flags) {
                result.scentTag = CGPoint(x: middle.x - lead.point.x, y: middle.y - lead.point.y)
                boxes.append(CGRect(x: middle.x - size.width / 2, y: middle.y - size.height / 2, width: size.width, height: size.height))
            }
        }
        result.traces = traces(proxy, around: boxes)
        // Bei sehr großer Schrift bleibt es in der Übersicht beim Zeichen, nah herangezoomt sind alle schon beschriftet.
        if !near, !big {
            let extras: [NameLayout.Item] = items.filter { !$0.isSeat }.map { item -> NameLayout.Item in
                var item = item
                let name = facilities.first { $0.id == item.id }?.name ?? ""
                item.size = FacilityPin.size([FacilityPin.Line(text: name, size: FacilityPin.otherName)])
                return item
            }
            let around: [CGRect] = boxes + animalBoxes(proxy, traces: result.traces)
            let free = NameLayout.extras(extras, around: around, in: open, avoiding: borders, plumes: flags)
            result.names.merge(free) { known, _ in known }
        }
        // Im Ring zählt nur die Richtung; die Namen liefen dort in seine Felder. Vorgelesen werden sie weiter.
        if askLayout != nil { result.names = [:] }
        return result
    }

    /// Flächen der Sichtungen und Abschüsse, die gerade auf der Karte stehen.
    private func animalBoxes(_ proxy: MapProxy, traces: [UUID: CGPoint]) -> [CGRect] {
        func box(_ c: Coord, _ shift: CGPoint) -> CGRect? {
            guard let p = proxy.convert(c.clCoordinate, to: .named(Self.space)) else { return nil }
            return CGRect(x: p.x + shift.x - 12, y: p.y + shift.y - 12, width: 24, height: 24)
        }
        let seen: [CGRect] = sightings.compactMap { s in traces[s.id].flatMap { box(s.coord, $0) } }
        guard showHarvests else { return seen }
        let shot: [CGRect] = harvests.compactMap { box($0.coord, .zero) }
        return seen + shot
    }

    /// Welche Sichtungen in der Übersicht stehen und wie weit sie ausweichen. Bei sehr großer Schrift erst nach dem Hineinzoomen: Dort zählen die Namen.
    private func traces(_ proxy: MapProxy, around boxes: [CGRect]) -> [UUID: CGPoint] {
        guard showSightings || near, near || !big else { return [:] }
        let places: [(id: UUID, point: CGPoint)] = sightings.prefix(300).compactMap { s in
            proxy.convert(s.coord.clCoordinate, to: .named(Self.space)).map { (id: s.id, point: $0) }
        }
        return TraceLayout.offsets(places, around: boxes, gap: near ? 0 : TraceLayout.gap, air: near ? 0 : TraceLayout.air)
    }

    // MARK: Kopf

    private var header: some View {
        HStack(alignment: .top, spacing: 10) {
            VStack(alignment: .leading, spacing: 0) {
                HStack(spacing: 8) {
                    if reviere.isEmpty {
                        Text(T("tab.map")).jk(hasSmallHead ? 17 : 30, .semibold).foregroundStyle(AppRecipe.ink).frame(minHeight: 44).accessibilityAddTraits(.isHeader)
                    } else {
                        revierMenu
                    }
                    if big || isNew {
                        // Neben dem Reviernamen statt auf der Karte: Dort verdeckten sie Grenze und Sitze.
                        Spacer(minLength: 0)
                        tools
                    }
                }
                if !reviere.isEmpty || !revierSeats.isEmpty { if big { bigAnswer } else if hasHeadline { headline.padding(.top, isShortScreen ? -4 : 0) } else { conditions } }
                // Die Empfehlung zuerst, wie auf der Sitzseite: Sie steht oben, das Licht unten.
                if leadsWithBest, !isNew { choice(timeline.starting(at: hour)).padding(.top, 4) }
                if let running = sittings.running {
                    RunningSittingRow(sitting: running) { openRunning(running) }.jkFloat(Capsule()).padding(.top, 8)
                }
                let current = timeline.now
                if let offline = NetText.line(isOnline: net.isOnline, fromForecast: current?.isApple == true && current?.forecastHour == nil, updatedAt: wind.updatedAt,
                                              forecastLoaded: current?.forecastHour == nil ? nil : current?.loaded) {
                    HStack(alignment: .firstTextBaseline, spacing: 6) {
                        Image(systemName: "wifi.slash").accessibilityHidden(true)
                        Text(offline).fixedSize(horizontal: false, vertical: true)
                    }
                    .jk(15, .medium).foregroundStyle(AppRecipe.ink)
                    .padding(.top, 2)
                }
            }
            .onGeometryChange(for: CGFloat.self) { $0.frame(in: .global).maxY.rounded() } action: { headBottom = $0 }
            // Zählt nicht zur Höhe des Kopfs: Die Zeile steht in der Luft über der Grenze, die Karte bleibt so groß wie ohne sie.
            .overlay(alignment: .bottomLeading) {
                if showsSigns {
                    // Verschoben statt ausgerichtet: Eine Ausrichtung gilt hinter dem `if` nicht, die Zeile lag dann auf der Aussage.
                    MapSigns(isSmall: isShortScreen, hasChoice: best != nil).offset(y: MapSigns.height(isSmall: isShortScreen))
                }
            }
            if !big, !isNew {
                Spacer(minLength: 0)
                VStack(spacing: 8) {
                    tools
                    MapCompass(scope: scope)
                }
            }
        }
        .padding(.top, 2)
        .padding(.horizontal, 20)
        .frame(maxHeight: .infinity, alignment: .top)
        .background(alignment: .top) {
            if isNew { calmGround } else {
                // Deckt bis unter die letzte Zeile, dann schnell aus, damit die Grenze oben klar bleibt.
                let drawn: [Gradient.Stop] = [.init(color: AppRecipe.page, location: 0), .init(color: AppRecipe.page.opacity(0.94), location: 0.86),
                                              .init(color: AppRecipe.page.opacity(0), location: 1)]
                LinearGradient(stops: kind == .standard ? drawn : HeadFade.stops, startPoint: .top, endPoint: .bottom)
                    .frame(height: headBottom / (kind == .standard ? 0.86 : HeadFade.text))
                    .ignoresSafeArea(edges: .top)
                    .allowsHitTesting(false)
            }
        }
    }

    /// Neue Gestaltung: Unter Namen und Aussage liegt die Seite ganz deckend, erst darunter läuft sie kurz in die Karte aus.
    private var calmGround: some View {
        let usual: CGFloat = kind == .standard ? (isShortScreen ? 10 : 20) : 40
        // Auch unter der Zeile mit den Zeichen ruhig, und trotzdem zu Ende, bevor die Grenze beginnt.
        let signs: CGFloat = showsSigns ? (isShortScreen ? 11 : 16) : 0
        let fade: CGFloat = showsSigns && kind == .standard ? (isShortScreen ? 5 : 12) : usual
        let end: CGFloat = headBottom + signs
        let solid: CGFloat = end / (end + fade)
        let stops: [Gradient.Stop] = [.init(color: AppRecipe.page, location: 0), .init(color: AppRecipe.page, location: solid),
                                      .init(color: AppRecipe.page.opacity(0), location: 1)]
        return LinearGradient(stops: stops, startPoint: .top, endPoint: .bottom)
            .frame(height: end + fade)
            .ignoresSafeArea(edges: .top)
            .allowsHitTesting(false)
    }

    /// Neue Gestaltung: Der Name des Reviers tritt zurück, groß steht die Antwort. Ohne Sitze gibt es noch keine.
    private var hasSmallHead: Bool { isNew && !revierSeats.isEmpty }
    private var hasHeadline: Bool { isNew && (leadsWithBest || nearest != nil) }
    /// Haken, halber Kreis und Kreuz erklärt, sobald sie auf der Karte stehen.
    private var showsSigns: Bool { hasHeadline && slot != nil && askLayout == nil && !isAiming }
    private var isShortScreen: Bool { mapSize.height > 0 && mapSize.height < 700 }

    /// „Eichenkanzel / passt bis 16:59“ oder „Jetzt passt kein Sitz“. Darunter steht der Wind, wenn es kein Band mit ihm gibt, sonst nur, was vom
    /// Üblichen abweicht.
    private var headline: some View {
        let day = timeline.starting(at: hour)
        return VStack(alignment: .leading, spacing: 2) {
            if let best {
                let outlook = day.outlook(good: best.goodWinds)
                let words: String = MapHeadline.words(outlook, slot: day.now, isDark: isDark)
                // „Beste Wahl jetzt“ sagt sie nur bei Büchsenlicht.
                let lead: [String] = isDark ? [] : [SeatText.lead(openSeats, timeline: day, best: best).title]
                let spoken: [String] = lead + [best.name, words]
                MapHeadline(title: best.name, verdict: words, isDark: isDark, isSmall: isShortScreen)
                    .accessibilityElement(children: .ignore)
                    .accessibilityLabel(spoken.joined(separator: ", "))
                    .accessibilityAddTraits(.isHeader)
            } else {
                MapHeadline(title: NoSeat(seats: openSeats, timeline: day).title, isSmall: isShortScreen)
                    .accessibilityElement(children: .combine)
                    .accessibilityAddTraits(.isHeader)
            }
            if timeline.hasForecast {
                if let caption { Text(caption).jk(15).foregroundStyle(AppRecipe.caption).fixedSize(horizontal: false, vertical: true) }
            } else if let slot {
                windSource(slot)
            }
        }
    }

    /// „Wind SW 3 Bft“ und woher er stammt. Tippen öffnet die Windwahl.
    private func windSource(_ slot: WindSlot) -> some View {
        let origin = SeatText.origin(slot, measured: wind.updatedAt)
        let value = Text(T("map.wind", SeatText.wind(slot.direction, slot.strength))).fontWeight(.semibold).foregroundStyle(AppRecipe.ink)
        let source = Text(origin).foregroundStyle(AppRecipe.caption)
        return Button { showWind = true } label: {
            ViewThatFits(in: .horizontal) {
                HStack(alignment: .firstTextBaseline, spacing: 9) { value; source }.lineLimit(1)
                VStack(alignment: .leading, spacing: 0) { value; source }
            }
            .jk(16).monospacedDigit()
            // Tippfläche 44, ohne die Zeile höher zu machen.
            .padding(.vertical, 12)
            .contentShape(Rectangle())
            .padding(.vertical, -12)
        }
        .buttonStyle(.plain)
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(WindText.spoken(slot.direction, slot.strength) + ", " + origin)
        .accessibilityHint(T("wind.choose"))
        .accessibilityAddTraits(.isButton)
    }

    /// Zum Sitz des laufenden Ansitzes. Ist er gelöscht, gibt es kein Blatt mehr: Dann führt der Weg zur Seite „Ansitz“, wo man ihn beendet.
    private func openRunning(_ sitting: Sitting) {
        if facilities.contains(where: { $0.id == sitting.seatID }) { focus.seatID = sitting.seatID } else { focus.tab = "sit" }
    }

    /// Kartenebenen und eigener Standort in einer Kapsel.
    private var tools: some View {
        // Steht der Wind nur im Lichtband, führt hier ein Knopf zur Windwahl.
        let hasWind = hasHeadline && timeline.hasForecast
        let layout = big || isNew ? AnyLayout(HStackLayout(spacing: 0)) : AnyLayout(VStackLayout(spacing: 0))
        let width: CGFloat? = big ? 116 : isNew ? nil : 46
        return layout {
            layersButton
            if isNew {
                if hasWind {
                    upright
                    Button { Haptics.tap(); showWind = true } label: { toolIcon("wind") }
                        .buttonStyle(.plain)
                        .accessibilityLabel(T("wind.choose"))
                }
                upright
            } else if !big {
                JKLine().frame(width: 28)
            }
            Button(action: locate) { toolIcon("location") }
                .buttonStyle(.plain)
                .accessibilityLabel(T("map.locate"))
        }
        .frame(width: width)
        .jkFloat(Capsule())
    }

    /// Senkrechte Linie zwischen zwei Knöpfen nebeneinander.
    private var upright: some View { Rectangle().fill(AppRecipe.hairline).frame(width: 1, height: 24).accessibilityHidden(true) }

    private func toolIcon(_ symbol: String) -> some View {
        Image(systemName: symbol).font(.system(size: big ? 24 : 18, weight: .medium)).foregroundStyle(AppRecipe.ink)
            .frame(width: big ? 58 : 46, height: big ? 58 : 46)
            .contentShape(Rectangle())
    }

    /// Sehr große Schrift: der Sitz und bis wann er passt, zwei Zeilen. Restzeit und Büchsenlicht stehen groß im Reiter „Ansitz“, damit die Karte hier
    /// groß bleibt.
    private var bigAnswer: some View {
        let day = timeline.starting(at: hour)
        return VStack(alignment: .leading, spacing: 0) {
            if let best {
                let outlook = day.outlook(good: best.goodWinds)
                let title = SeatText.lead(openSeats, timeline: day, best: best).title
                let words: String? = isDark ? MapHeadline.words(outlook, slot: day.now, isDark: true) : nil
                Button { focus.seatID = best.id } label: {
                    VStack(alignment: .leading, spacing: 0) {
                        Text(best.name).jk(26, .semibold).foregroundStyle(AppRecipe.ink).lineLimit(1).minimumScaleFactor(0.6)
                        FitLabel(fit: .good, text: words ?? SeatText.until(outlook).map { T("fit.until", $0) } ?? outlook.fit.title, size: 20)
                    }
                    .multilineTextAlignment(.leading)
                    .contentShape(Rectangle())
                }
                .buttonStyle(.plain)
                .accessibilityElement(children: .ignore)
                .accessibilityLabel(words.map { best.name + ", " + $0 } ?? title + ", " + best.name + ", " + SeatText.state(outlook))
                .accessibilityAddTraits(.isButton)
            } else if day.now != nil, !openSeats.isEmpty {
                let message = NoSeat(seats: openSeats, timeline: day)
                Text(message.title).jk(22, .semibold).foregroundStyle(AppRecipe.ink)
                if let nearest {
                    Button { focus.seatID = nearest.id } label: {
                        NearestWords(seat: nearest, outlook: day.outlook(good: nearest.goodWinds)).contentShape(Rectangle())
                    }
                    .buttonStyle(.plain)
                } else if let detail = message.detail {
                    Text(detail).jk(17).foregroundStyle(AppRecipe.muted)
                }
            }
            // Vorhersage statt Messung: Unten steht nur „Jetzt“. Einen älteren Wert nennt dort schon seine Uhrzeit.
            if let slot, slot.isApple, slot.old == nil, let caption { Text(caption).jk(17).foregroundStyle(AppRecipe.muted) }
            // Vor Tagesanbruch und nach dem letzten Licht muss das dabeistehen.
            if let light, remaining == nil {
                Text(light.line).jk(17).foregroundStyle(AppRecipe.ink).lineLimit(2).minimumScaleFactor(0.7)
            }
        }
        .fixedSize(horizontal: false, vertical: true)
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
                Text(currentRevier?.name ?? "").jk(big ? 18 : hasSmallHead ? 17 : 30, big ? .regular : .semibold).lineLimit(1).minimumScaleFactor(0.6)
                Image(systemName: "chevron.down").jk(14, .semibold)
            }
            .foregroundStyle(AppRecipe.ink)
            .frame(minHeight: 44)
            .contentShape(Rectangle())
        }
    }

    private var layersButton: some View {
        Button { Haptics.tap(); showLayers = true } label: { toolIcon("square.3.layers.3d") }
            .buttonStyle(.plain)
            .accessibilityLabel(T("map.layers"))
    }

    /// Eine Zeile: „2 Sitze passen · Wind SW 3 Bft“. Tippen öffnet die Windwahl. Darunter nur, was vom Üblichen abweicht.
    private var conditions: some View {
        let value: String = slot.map { WindText.spoken($0.direction, $0.strength) } ?? T("wind.choose")
        let spoken: [String?] = [countLine, value, caption]
        return VStack(alignment: .leading, spacing: 0) {
            // Fehlt der Wind, fragt das Blatt unten danach; ein zweiter Knopf oben wäre doppelt.
            if slot != nil || revierSeats.isEmpty {
                Button { showWind = true } label: {
                    ViewThatFits(in: .horizontal) {
                        HStack(alignment: .firstTextBaseline, spacing: 9) { windWords }.lineLimit(1)
                        VStack(alignment: .leading, spacing: 0) { windWords }
                    }
                    // Tippfläche 44, ohne die Zeile höher zu machen.
                    .padding(.vertical, 12)
                    .contentShape(Rectangle())
                    .padding(.vertical, -12)
                }
                .buttonStyle(.plain)
                .accessibilityElement(children: .ignore)
                .accessibilityLabel(spoken.compactMap { $0 }.joined(separator: ", "))
                .accessibilityHint(T("wind.choose"))
                .accessibilityAddTraits(.isButton)
            }
            if let caption { Text(caption).jk(15).foregroundStyle(AppRecipe.muted).fixedSize(horizontal: false, vertical: true).accessibilityHidden(slot != nil) }
        }
    }

    @ViewBuilder private var windWords: some View {
        if let countLine { Text(countLine).jk(17, .semibold).foregroundStyle(AppRecipe.ink) }
        if let slot {
            let value = T("map.wind", SeatText.wind(slot.direction, slot.strength))
            Text(slot.isNow ? value : SeatText.hour(slot.date) + ", " + value).jk(17).foregroundStyle(countLine == nil ? AppRecipe.ink : AppRecipe.muted)
        } else {
            Text(T("wind.choose")).jk(17, .semibold).foregroundStyle(AppRecipe.ink)
        }
    }

    /// Wind von Hand, ein älterer Wert oder gar keiner. Ein älterer Wert nennt seine Uhrzeit, damit niemand mit altem Wind ansitzt.
    private var caption: String? {
        guard let slot else { return wind.forecastFailed ? T("wind.unavailable.short") : nil }
        if !slot.isApple { return slot.old.map { T("wind.at.hand", $0.clock) } ?? T("wind.now.hand") }
        // Ohne Netz sagt es schon die Zeile darunter.
        guard net.isOnline else { return nil }
        return slot.old.map { T("wind.at", $0.clock) } ?? SeatText.source(slot).map { SeatText.capital($0) }
    }

    /// So hoch ist der untere Teil bis knapp über das Blatt. Dort beginnt Apples Zeile mit Zeichen und „Rechtliche Informationen“.
    private var mapBottom: CGFloat { TabStrip.height + cardHeight + 4 }

    /// „2 Sitze passen“. Passt keiner, sagt es schon das Blatt unten.
    private var countLine: String? {
        guard let slot else { return nil }
        let count = openSeats.filter { $0.fit(slot.direction) == .good }.count
        return count == 0 ? nil : count == 1 ? T("map.fit.now.one") : T("map.fit.now", count)
    }

    private func locate() {
        if location.isDenied { locationDenied = true; return }
        location.request()
        explored = true
        position = .userLocation(fallback: position)
    }

    // MARK: Unten

    private var footer: some View {
        VStack(spacing: 0) {
            Spacer(minLength: 0)
            if let f = moving {
                moveBar(f).padding(.horizontal, 16).padding(.bottom, 20)
            } else if drawing {
                drawBar.padding(.horizontal, 16).padding(.bottom, 20)
            } else {
                if big || isNew {
                    MapCompass(scope: scope)
                        .frame(maxWidth: .infinity, alignment: .trailing)
                        .padding(.trailing, 16)
                        // Darunter steht die Zeile mit den Quellen von Karte und Wetter.
                        .padding(.bottom, big ? 44 : creditRoom + 4)
                }
                VStack(spacing: 0) { if reviere.isEmpty && revierSeats.isEmpty { firstSeat } else { choiceSheet } }
                    .frame(maxWidth: .infinity)
                    .jkSheet()
                    .onGeometryChange(for: CGFloat.self) { $0.size.height.rounded() } action: { cardHeight = $0 }
                    .padding(.bottom, TabStrip.height)
            }
        }
        .frame(maxWidth: .infinity)
        .overlay(alignment: .bottom) {
            // Dieselbe Grundlinie wie Apples Zeichen links.
            // Bei sehr großer Schrift steht Apples Angabe höher, die Quelle des Winds darunter statt mitten darin.
            // Über dem Beispiel gibt es Apples Angabe nicht: Dort steht unsere Zeile immer ganz über dem Blatt.
            if !isAiming { credits.environment(\.colorScheme, markScheme).padding(.horizontal, 16).padding(.bottom, mapBottom + (big && !showsExample ? -18 : 8)) }
        }
        .ignoresSafeArea(edges: .bottom)
    }

    /// So breit ist Apples eigene Angabe zur Karte in der längsten Sprache (Niederländisch), gemessen auf Gerätefotos. Dort steht nie etwas von uns.
    private static let appleMarks: CGFloat = 192

    /// Quelle des Winds rechts neben Apples Angabe zur Karte; reicht der Platz nicht, eine Zeile darüber.
    @ViewBuilder private var credits: some View {
        if showsExample {
            MapCredit().modifier(Halo()).frame(maxWidth: .infinity, alignment: .leading)
        } else if !reviere.isEmpty, timeline.now?.isApple == true {
            ViewThatFits(in: .horizontal) {
                HStack(spacing: 0) {
                    Color.clear.frame(width: Self.appleMarks, height: 1).allowsHitTesting(false)
                    Spacer(minLength: 0)
                    WeatherCredit()
                }
                VStack(alignment: .leading, spacing: 0) {
                    WeatherCredit()
                    Color.clear.frame(height: 24).allowsHitTesting(false)
                }
                .padding(.leading, 10)
                .frame(maxWidth: .infinity, alignment: .leading)
            }
            .onGeometryChange(for: CGFloat.self) { $0.size.height.rounded() } action: { creditHeight = $0 }
            .modifier(Halo())
        }
    }

    /// Noch nichts da: ein Sitz am eigenen Standort bringt das erste Urteil, die Grenze kann später kommen.
    private var firstSeat: some View {
        VStack(alignment: .leading, spacing: 0) {
            Text(T("map.empty.title")).jk(26, .semibold).foregroundStyle(AppRecipe.ink).accessibilityAddTraits(.isHeader)
            // Bei sehr großer Schrift nähme der Satz der Karte fast die ganze Höhe; die beiden Knöpfe sagen dasselbe, vorgelesen wird er weiter.
            if !big { Text(T("map.first.message")).jk(16).foregroundStyle(AppRecipe.muted).padding(.top, 6) }
            Button(T("quick.here"), action: addQuickSeat).buttonStyle(.jkPrimary)
                .accessibilityHint(big ? T("map.first.message") : "")
                .padding(.top, big ? 12 : 16)
            Button(T("map.empty")) { onEntry(.revier, nil, nil) }.buttonStyle(JKQuietStyle(minHeight: 46)).padding(.top, 8)
        }
        .fixedSize(horizontal: false, vertical: true)
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(20)
    }

    /// Gratis-Grenze wie beim Plus.
    private func addQuickSeat() {
        if !core.purchases.hasAccess, facilities.filter({ $0.sharedAt == nil }).count >= AppRecipe.freeFacilities {
            focus.showsPremium = true
            return
        }
        location.request()
        explored = true
        showQuick = true
    }

    /// Das Blatt unten: beste Wahl zur gewählten Stunde, darunter das Büchsenlicht. Bei sehr großer Schrift steht die Wahl im Kopf und hier nur die Stunde.
    @ViewBuilder private var choiceSheet: some View {
        let day = timeline, chosen = day.starting(at: hour)
        if revierSeats.isEmpty {
            step(T("sit.noSeats.title"), T("sit.noSeats.message"), T("map.seat.add")) { onEntry(.facility, nil, nil) }
        } else if openSeats.isEmpty {
            step(T("share.lockedShort"), T("share.locked"), T("share.offer")) { focus.showsPremium = true }
        } else if asksWind {
            askPart
        } else if chosen.now == nil {
            step(nil, T("sit.wind.why"), T("wind.choose")) { showWind = true }
        } else if big {
            hourStepper(day)
        } else if let nearest {
            nearestPart(nearest, day: day, chosen: chosen)
        } else if isNew, leadsWithBest, let best {
            bestPart(best, day: day)
        } else {
            VStack(spacing: 14) {
                if !leadsWithBest { choice(chosen) }
                lightPart(day)
                // Ohne Grenze: Sie kommt, wann man will.
                if reviere.isEmpty {
                    Button(T("map.empty")) { onEntry(.revier, nil, nil) }.buttonStyle(JKQuietStyle(minHeight: 46))
                }
            }
            .padding(.horizontal, 20)
            .padding(.top, 14)
            .padding(.bottom, 10)
        }
    }

    /// Neue Gestaltung, Wind unbekannt: die Frage. Geantwortet wird im Ring auf der Karte, ohne Ring über die Windwahl.
    private var askPart: some View {
        let hasRing = WindAskLayout.hasRoom(screen: mapSize, typeSize: typeSize)
        return VStack(alignment: .leading, spacing: 0) {
            Text(T("map.wind.ask")).jk(big ? 20 : 26, .semibold).foregroundStyle(AppRecipe.ink).accessibilityAddTraits(.isHeader)
            if hasRing {
                Text(T("map.wind.ask.hint")).jk(16).foregroundStyle(AppRecipe.muted).padding(.top, 4).padding(.bottom, 12)
                JKLine()
                // Führt nur zum Schalter: Eingeschaltet wird Apple Wetter erst dort, wo steht, was dafür an Apple geht.
                Button { showWind = true } label: { JKRow(title: T("wind.forecast")) }.buttonStyle(.plain)
                JKLine()
            } else {
                Button(T("wind.choose")) { showWind = true }.buttonStyle(.jkPrimary).padding(.top, 12)
            }
            if let light { LightWords(light: light, showsMark: true).padding(.top, 12) }
        }
        .fixedSize(horizontal: false, vertical: true)
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(.horizontal, 20)
        .padding(.top, 20)
        .padding(.bottom, 14)
    }

    /// Neue Gestaltung, einer passt: Er steht groß über der Karte, hier das Büchsenlicht und der Weg zu ihm.
    private func bestPart(_ seat: Facility, day: WindTimeline) -> some View {
        VStack(alignment: .leading, spacing: 0) {
            lightWithBand(day)
            Button(T("map.nearest.open", seat.name)) { focus.seatID = seat.id }
                .buttonStyle(JKPrimaryStyle(minHeight: isShortScreen ? 48 : 54))
                .padding(.top, isShortScreen ? 4 : 10)
            // Ohne Grenze: Sie kommt, wann man will.
            if reviere.isEmpty {
                Button(T("map.empty")) { onEntry(.revier, nil, nil) }.buttonStyle(JKQuietStyle(minHeight: 46)).padding(.top, 8)
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(.horizontal, 20)
        .padding(.top, isShortScreen ? 8 : 14)
        .padding(.bottom, isShortScreen ? 2 : 10)
    }

    /// Nur vor Tagesanbruch: ab wann Büchsenlicht ist.
    private var dawn: Date? {
        guard case .some(.before(let dawn)) = light else { return nil }
        return dawn
    }

    /// Mit Vorhersage das beschriftete Band, sonst nur, was die App weiß: bis wann Licht ist und wie lange noch.
    @ViewBuilder private func lightWithBand(_ day: WindTimeline) -> some View {
        if let light {
            if day.hasForecast {
                VStack(alignment: .leading, spacing: isShortScreen ? 0 : 2) {
                    if let remaining { LightLeft(remaining: remaining) } else { LightWords(light: light) }
                    LightBand(timeline: day, hour: Binding(get: { hour }, set: { pickedHour = $0 }), isLabeled: true, isLow: isShortScreen, dawn: dawn)
                }
            } else {
                VStack(alignment: .leading, spacing: 0) {
                    LightWords(light: light, showsMark: true)
                    // Bündig mit den Wörtern neben dem Strich.
                    if let remaining { Text(remaining).jk(16).monospacedDigit().foregroundStyle(AppRecipe.caption).padding(.leading, 32) }
                }
            }
        }
    }

    /// Neue Gestaltung, keiner passt (das steht groß über der Karte): der Sitz, der am nächsten dran ist, und der Weg zur Vorhersage.
    private func nearestPart(_ seat: Facility, day: WindTimeline, chosen: WindTimeline) -> some View {
        VStack(alignment: .leading, spacing: 0) {
            if !day.hasForecast, let light { LightWords(light: light, showsMark: true) }
            NearestWords(seat: seat, outlook: chosen.outlook(good: seat.goodWinds), wind: chosen.now, isSmall: isShortScreen)
                .frame(maxWidth: .infinity, alignment: .leading)
                .padding(.vertical, isShortScreen ? 8 : 12)
            Button(T("map.nearest.open", seat.name)) { focus.seatID = seat.id }.buttonStyle(.jkPrimary)
            if day.hasForecast {
                lightWithBand(day).padding(.top, 12)
            } else if offersForecast {
                Button { showWind = true } label: {
                    Text(T("map.nearest.when")).jk(16, .medium).foregroundStyle(AppRecipe.ink)
                        .multilineTextAlignment(.center)
                        .fixedSize(horizontal: false, vertical: true)
                        .frame(maxWidth: .infinity, minHeight: 48)
                        .contentShape(Rectangle())
                }
                .buttonStyle(.plain)
            }
            // Ohne Grenze: Sie kommt, wann man will.
            if reviere.isEmpty {
                Button(T("map.empty")) { onEntry(.revier, nil, nil) }.buttonStyle(JKQuietStyle(minHeight: 46)).padding(.top, 8)
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(.horizontal, 20)
        .padding(.top, 14)
        .padding(.bottom, isShortScreen ? 4 : 10)
    }

    /// Nur wo eine Vorhersage heute noch etwas sagt: mit Revier, bei Handwind und vor dem letzten Licht.
    private var offersForecast: Bool {
        guard !reviere.isEmpty, let dusk, now < dusk, let slot else { return false }
        return !slot.isApple
    }

    /// Es gibt einen passenden Sitz: Dann steht er im Kopf. Ohne ihn erklärt das Blatt unten, warum keiner passt.
    private var leadsWithBest: Bool {
        guard !big, !revierSeats.isEmpty, !openSeats.isEmpty else { return false }
        return best != nil && timeline.starting(at: hour).now != nil
    }

    private func choice(_ timeline: WindTimeline) -> some View {
        let best = self.best
        let message = best == nil ? NoSeat(seats: openSeats, timeline: timeline) : nil
        return Button {
            if let best { focus.seatID = best.id } else { focus.tab = "sit" }
        } label: {
            HStack(spacing: 14) {
                VStack(alignment: .leading, spacing: 1) {
                    if let best {
                        let lead = SeatText.lead(openSeats, timeline: timeline, best: best)
                        Text(lead.title).jk(15).foregroundStyle(AppRecipe.muted)
                        Text(best.name).jk(26, .semibold).foregroundStyle(AppRecipe.ink)
                        // In langen Sprachen auf schmalen iPhones kürzer statt über zwei Zeilen.
                        ViewThatFits(in: .horizontal) {
                            FitLabel(fit: .good, text: lead.state, size: 17)
                            FitLabel(fit: .good, text: SeatText.until(timeline.outlook(good: best.goodWinds)).map { T("fit.goodUntil", $0) } ?? lead.state, size: 17)
                        }
                    } else if let message {
                        Text(message.title).jk(22, .semibold).foregroundStyle(AppRecipe.ink)
                        if let detail = message.detail { Text(detail).jk(16).foregroundStyle(AppRecipe.muted) }
                    }
                }
                .multilineTextAlignment(.leading)
                .fixedSize(horizontal: false, vertical: true)
                Spacer(minLength: 0)
                Image(systemName: "chevron.right").jk(17, .medium).foregroundStyle(AppRecipe.muted).accessibilityHidden(true)
            }
            .frame(minHeight: 60)
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .accessibilityElement(children: .combine)
        .accessibilityHint(best == nil ? "" : T("sit.best"))
    }

    /// Büchsenlicht: mit Vorhersage das maßstäbliche Band, sonst nur die Uhrzeit.
    @ViewBuilder private func lightPart(_ day: WindTimeline) -> some View {
        if let light {
            VStack(alignment: .leading, spacing: 6) {
                ViewThatFits(in: .horizontal) {
                    HStack(alignment: .firstTextBaseline, spacing: 12) {
                        lightUntil(light, day).lineLimit(1).fixedSize()
                        Spacer(minLength: 0)
                        lightLeft.lineLimit(1).fixedSize()
                    }
                    VStack(alignment: .leading, spacing: 0) {
                        lightUntil(light, day)
                        lightLeft
                    }
                    .fixedSize(horizontal: false, vertical: true)
                }
                .jk(15).monospacedDigit()
                .frame(maxWidth: .infinity, alignment: .leading)
                if day.hasForecast { LightBand(timeline: day, hour: Binding(get: { hour }, set: { pickedHour = $0 })) }
            }
        }
    }

    private func lightUntil(_ light: Astro.LightStatus, _ day: WindTimeline) -> some View {
        Text(light.line).foregroundStyle(AppRecipe.ink)
            // Mit Vorhersage liest das Band darunter denselben Satz vor.
            .accessibilityHidden(day.hasForecast)
    }

    /// „noch 7 Std. 18 Min. (Richtwert)“, nur solange Büchsenlicht ist.
    @ViewBuilder private var lightLeft: some View {
        if let remaining {
            Text(remaining + " (" + T("sit.guide") + ")").foregroundStyle(AppRecipe.muted)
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
        .padding(20)
    }

    private func isChosen(_ s: WindSlot) -> Bool { s.isNow ? hour == nil : hour == s.date }

    /// Sehr große Schrift: eine Stunde mit ihrem Wind, davor und danach ein großer Pfeil. Tippen auf den Wind öffnet die Windwahl.
    @ViewBuilder private func hourStepper(_ day: WindTimeline) -> some View {
        let picks = day.picks
        let index = picks.firstIndex { isChosen($0) } ?? 0
        if let s = picks.indices.contains(index) ? picks[index] : day.now {
            HStack(spacing: 0) {
                arrow("chevron.left", "map.hour.before", index > 0) { choose(picks, index - 1) }
                Button { showWind = true } label: {
                    // Eine Zeile: Jede weitere nähme der Karte Platz.
                    Group {
                        Text(LightBand.title(s)).fontWeight(.semibold) + Text("\u{2002}" + SeatText.wind(s.direction, s.strength))
                    }
                    .jk(20)
                    .lineLimit(1).minimumScaleFactor(0.6)
                    .foregroundStyle(AppRecipe.ink)
                    .frame(maxWidth: .infinity, minHeight: 60)
                    .contentShape(Rectangle())
                }
                .buttonStyle(.plain)
                .accessibilityElement(children: .ignore)
                .accessibilityLabel(LightBand.title(s) + ", " + WindText.spoken(s.direction, s.strength))
                .accessibilityHint(T("wind.choose"))
                .accessibilityAddTraits(.isButton)
                arrow("chevron.right", "map.hour.after", index < picks.count - 1) { choose(picks, index + 1) }
            }
            .padding(.horizontal, 6)
            .padding(.top, 6)
        }
    }

    private func choose(_ picks: [WindSlot], _ index: Int) { pickedHour = picks[index].isNow ? nil : picks[index].date }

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
            HStack(alignment: .top, spacing: 10) {
                Text(redrawing.map { T("draw.redo.title", $0.name) } ?? T("draw.title")).jk(22, .semibold).foregroundStyle(AppRecipe.ink)
                    .fixedSize(horizontal: false, vertical: true)
                    .frame(minHeight: 44)
                Spacer(minLength: 0)
                // Abbrechen ist das Kreuz wie auf jeder Seite; unten steht nur, was die Punkte betrifft.
                Button { if Self.asksBeforeStopping(points: draft.count, fromFile: !found.isEmpty) { asksDrop = true } else { stopDrawing() } } label: {
                    RoundIcon(symbol: "xmark")
                }
                    .buttonStyle(.plain)
                    .accessibilityLabel(T("common.cancel"))
                    .askBeforeDropping($asksDrop, points: draft.count, onDrop: stopDrawing)
            }
            if found.isEmpty { pointPart } else { filePart }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(16)
        .jkCard()
        // Das Fadenkreuz in der Kartenmitte muss über dem Feld frei bleiben.
        .dynamicTypeSize(...DynamicTypeSize.xLarge)
        .fileImporter(isPresented: $picksFile, allowedContentTypes: BorderFile.types, onCompletion: readFile)
        .alert(T("draw.file.failed"), isPresented: Binding(get: { fileProblem != nil }, set: { if !$0 { fileProblem = nil } }), presenting: fileProblem) { _ in
            Button(T("common.done"), role: .cancel) {}
        } message: { problem in
            Text(problem)
        }
    }

    /// Punkt für Punkt. Vor dem ersten Punkt steht an der Stelle von „Letzten löschen“ und „Fertig“ der Weg über eine Datei.
    @ViewBuilder private var pointPart: some View {
        Text(T("draw.hint", draft.count)).jk(15).foregroundStyle(AppRecipe.muted)
            .fixedSize(horizontal: false, vertical: true)
        Button { if let c = mapCenter { draft.append(c) } } label: { Text(T("draw.setHere")) }
            .buttonStyle(.jkPrimary)
            .disabled(mapCenter == nil)
        if draft.isEmpty {
            drawButton("draw.file") { picksFile = true }
        } else {
            HStack(spacing: 8) {
                drawButton("draw.undo") { if !draft.isEmpty { draft.removeLast() } }
                drawButton("draw.done", action: finishDrawing)
                    .disabled(draft.count < 3)
            }
        }
    }

    /// Vorschau einer Grenze aus einer Datei: Gesichert wird erst mit dem Knopf; er sagt, wenn dabei eine alte Grenze wegfällt.
    @ViewBuilder private var filePart: some View {
        Text(fileHint).jk(15).foregroundStyle(AppRecipe.muted)
            .fixedSize(horizontal: false, vertical: true)
        Button(T(redrawing == nil ? "draw.file.use" : "draw.file.replace"), action: finishDrawing)
            .buttonStyle(.jkPrimary)
        HStack(spacing: 8) {
            if found.count > 1 { drawButton("draw.file.next") { preview((foundIndex + 1) % found.count) } }
            drawButton("draw.file.discard") { found = []; draft = []; newName = "" }
        }
    }

    private var fileHint: String {
        var parts = [T("draw.file.hint", Geo.hectares(draft).whole)]
        if found.count > 1 { parts.append(T("draw.file.many", foundIndex + 1, found.count)) }
        if found.indices.contains(foundIndex), found[foundIndex].hasHoles { parts.append(T("draw.file.holes")) }
        return parts.joined(separator: " ")
    }

    private func readFile(_ result: Result<URL, Error>) {
        let url: URL
        switch result {
        case .success(let picked): url = picked
        case .failure(let error):
            fileProblem = BorderFile.pickFailure(error)
            return
        }
        do {
            found = try BorderFile.load(url)
            preview(0)
        } catch {
            fileProblem = ((error as? BorderFile.Problem) ?? .unreadable).text
        }
    }

    /// Zeigt eine Fläche der Datei auf der Karte, ohne etwas zu sichern.
    private func preview(_ index: Int) {
        guard found.indices.contains(index) else { return }
        foundIndex = index
        draft = found[index].points
        let lats = draft.map(\.lat), lons = draft.map(\.lon)
        let south = lats.min() ?? 0, north = lats.max() ?? 0, west = lons.min() ?? 0, east = lons.max() ?? 0
        let center = CLLocationCoordinate2D(latitude: (south + north) / 2, longitude: (west + east) / 2)
        position = .region(MKCoordinateRegion(center: center, span: MKCoordinateSpan(latitudeDelta: max((north - south) * 1.1, 0.002),
                                                                                    longitudeDelta: max((east - west) * 1.1, 0.002))))
    }

    /// Ab zwei gesetzten Punkten ist Arbeit weg. Eine Datei lässt sich dagegen jederzeit wieder öffnen.
    static func asksBeforeStopping(points: Int, fromFile: Bool) -> Bool { points >= 2 && !fromFile }

    private func stopDrawing() {
        drawing = false
        draft = []
        found = []
        redrawing = nil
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
        // Nicht gesichert: Der Sitz steht wieder am alten Ort, und man kann es gleich noch einmal versuchen.
        guard context.saveOrRestore() else { focus.reportNotSaved(); return }
        Haptics.tap()
        moving = nil
        focus.seatID = f.id
        frameCamera()
    }

    private func startDrawing(redraw: Revier? = nil) {
        redrawing = redraw
        moving = nil
        focus.seatID = nil
        draft = []
        found = []
        newName = ""
        drawing = true
        // Foto: Vorschau einer Grenze aus einer Datei.
        if ScreenshotSupport.open == "drawFile" {
            found = [BorderFile.Shape(name: T("demo.revier"), points: DemoData.boundary)]
            preview(0)
            return
        }
        // Foto: Die Grenze ist halb gezeichnet.
        if ScreenshotSupport.open == "draw" || ScreenshotSupport.open == "drawDrop" { draft = Array(DemoData.boundary.prefix(6)) }
        // Foto: die Frage vor dem Verwerfen.
        if ScreenshotSupport.open == "drawDrop" { DispatchQueue.main.asyncAfter(deadline: .now() + 1) { asksDrop = true } }
        // Nur aus der Nähe: Eine Landkarte wird nicht neu ausgerichtet, dort bewegt man die Karte ohnehin zuerst.
        if let mapCenter, span < 0.2 { aim(at: mapCenter, span: span) }
    }

    /// Neues Revier: erst nach dem Namen fragen. Neu gezeichnete Grenze: gleich übernehmen.
    private func finishDrawing() {
        guard draft.count >= 3 else { return }
        guard let r = redrawing else {
            // Von Hand gezeichnet bleibt ein schon getippter Name stehen, wenn man noch einmal zurückgeht.
            if found.indices.contains(foundIndex) { newName = String(found[foundIndex].name.prefix(60)) }
            askName = true
            return
        }
        let old = RevierAssign.Before(r, facilities: facilities, harvests: harvests, sightings: sightings)
        let size = RevierAssign.redraw(r, to: draft, known: reviere, facilities: facilities, harvests: harvests, sightings: sightings)
        // Die gesetzten Punkte bleiben stehen, bis die Grenze wirklich gesichert ist.
        guard context.saveOrRestore() else { focus.reportNotSaved(); return }
        Haptics.success()
        before = old
        newSize = size
        stopDrawing()
        frameCamera()
    }

    /// „Alte Grenze zurückholen“ gleich nach dem Neuzeichnen.
    private func undoRedraw() {
        guard let old = before else { return }
        before = nil
        old.restore()
        guard context.saveOrRestore() else { focus.reportNotSaved(); return }
        frameCamera()
    }

    private func saveRevier() {
        let name = newName.trimmingCharacters(in: .whitespaces)
        let r = Revier(name: name.isEmpty ? T("draw.defaultName", reviere.count + 1) : name, boundary: draft)
        context.insert(r)
        // Sitze und Einträge, die schon in der Grenze liegen, gehören ab jetzt dazu.
        RevierAssign.apply(r, known: reviere + [r], facilities: facilities, harvests: harvests, sightings: sightings)
        guard context.saveOrRestore() else { focus.reportNotSaved(); return }
        Haptics.success()
        revierRaw = r.id.uuidString
        stopDrawing()
    }

    /// Was in den Ring gehört: die Grenze, ohne sie die Sitze.
    private var groundPoints: [Coord] {
        if let b = currentRevier?.boundary, b.count >= 3 { return b }
        return revierSeats.map(\.coord)
    }

    /// Kamera auf das gewählte Revier, sonst auf den eigenen Standort. Die Ränder für Kopf und untere Karte rechnet die Karte selbst ein.
    private func frameCamera() {
        if let ask = askLayout, let region = ask.region(around: groundPoints) {
            position = .region(region)
            return
        }
        guard let b = currentRevier?.boundary, b.count >= 3 else {
            // Sitze ohne Grenze: Dorthin, auch wenn man gerade woanders ist.
            if currentRevier == nil, !ScreenshotSupport.isShot, let seat = revierSeats.first {
                position = .region(MKCoordinateRegion(center: seat.coord.clCoordinate, latitudinalMeters: 900, longitudinalMeters: 900))
                return
            }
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
        // Bei sehr großer Schrift sind es zwei Zeilen über einem kleineren Bild.
        let usual = big ? 0.16 : 0.145, free: CGFloat = mapSize.height - mapTop - mapBottom
        let least = isNew ? MapField.above(map: free, room: creditRoom, least: 0.025, top: isShortScreen ? MapField.smallTopRoom : MapField.topRoom) : 0.025
        let most = isNew ? CreditRoom.below(map: free, room: creditRoom, above: least, least: usual) : usual
        // Kleines iPhone: Das Revier rückt für die Zeile mit den Zeichen etwas nach unten, gleich groß.
        let raise: Double = showsSigns && isShortScreen ? MapField.raise(map: free, room: creditRoom, above: least, below: most) : 0
        let above: Double = least + raise, below: Double = most - raise
        let center = CLLocationCoordinate2D(latitude: (south + north) / 2 - tall * (below - above) / 2, longitude: (west + east) / 2)
        // Mindestens etwa 200 m, falls die Ecken aus Versehen fast aufeinander liegen.
        let span = MKCoordinateSpan(latitudeDelta: max(tall * (1 + above + below), 0.002), longitudeDelta: max(wide * 1.03, 0.002))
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
            title = Self.none(timeline)
            detail = T("sit.next", next.seat.name, SeatText.hour(next.slot.date))
        } else {
            title = timeline.hasForecast && timeline.now?.isNow == true ? T("map.fitNone") : Self.none(timeline)
            detail = nil
        }
    }

    /// „Jetzt passt kein Sitz“ oder „Um 16 Uhr passt kein Sitz“.
    private static func none(_ timeline: WindTimeline) -> String {
        if let old = timeline.now?.old { return T("map.fit.old.none", old.clock) }
        guard let slot = timeline.now, !slot.isNow else { return T("map.fit.now.none") }
        return T("map.fit.at.none", SeatText.hour(slot.date))
    }
}

/// Leere Karte: das Beispiel-Revier mit einem Sitz und seiner Fahne auf einem fertigen Kartenbild. Anders als die laufende Karte zeigt es nie
/// halb geladene Kacheln; ohne Netz bleibt eine ruhige graue Fläche. Das Wort „Beispiel“ und die gepunktete Grenze sagen, dass nichts davon echt ist.
private struct ExampleGround: View {
    let kind: MapKind
    /// Freier Platz zwischen Kopf und unterer Karte.
    let top: CGFloat
    let bottom: CGFloat

    var body: some View {
        GeometryReader { g in
            let room = max(g.size.height - top - bottom, 160)
            let half = min(g.size.width / 2 - 20, room / 2)
            // Das Beispiel-Revier misst gut 1000 m von der Mitte bis zum Rand.
            let fit = RevierFit(around: DemoData.center, meters: 1060, radius: half, mid: CGPoint(x: g.size.width / 2, y: top + room / 2))
            let line = kind == .standard ? AppRecipe.ink : Color.white
            ZStack(alignment: .topLeading) {
                MapImage(fit: fit, size: g.size, kind: kind)
                Canvas { ctx, _ in
                    let ground = fit.path(DemoData.boundary)
                    ctx.stroke(ground, with: .color(line.opacity(0.75)), style: StrokeStyle(lineWidth: 3, lineCap: .round, lineJoin: .round, dash: [0.1, 7.5]))
                    if let seat = Self.seat {
                        WindArt.plume(ctx, at: fit.point(seat.coord), length: fit.length(meters: ScentFlag.length(3)), bearing: WindDir.sw.scentDegrees, color: AppRecipe.flagGood)
                    }
                }
                if let seat = Self.seat {
                    let p = fit.point(seat.coord)
                    SeatPin(fit: .good).position(p)
                    Text(seat.name).font(.system(size: 14, weight: .semibold)).foregroundStyle(AppRecipe.ink).fixedSize()
                        .modifier(Halo())
                        .position(x: p.x, y: p.y + 30)
                }
                Text(T("map.example")).font(.system(size: 15, weight: .semibold)).foregroundStyle(AppRecipe.ink).fixedSize()
                    .modifier(Halo())
                    .position(fit.point(Coord(lat: DemoData.center.lat - 0.0035, lon: DemoData.center.lon + 0.0025)))
            }
        }
        .accessibilityHidden(true)
    }

    private static var seat: SeatMark? { SampleGround.seats.first }
}

/// Wind für heute: von Hand, auf Wunsch aus Apple Wetter.
struct WindPicker: View {
    @Environment(WindStore.self) private var wind
    @Environment(MapFocus.self) private var focus
    @Environment(LocationProvider.self) private var location
    @Environment(\.dismiss) private var dismiss
    @Query(sort: \Revier.created) private var reviere: [Revier]
    @AppStorage(WindStore.forecastKey) private var forecast = false
    @AppStorage("map.revier") private var revierRaw = ""

    /// Jemand stellt den Wind gerade selbst, obwohl Apple Wetter eingeschaltet ist.
    @State private var byHand = false

    private var place: Coord? { (reviere.first { $0.id.uuidString == revierRaw } ?? reviere.first)?.center }
    /// Immer nur eine Quelle auf der Seite: Kommt der Wind von Apple, ist hier nichts von Hand zu stellen.
    private var showsApple: Bool { forecast && !byHand && current?.isApple == true }
    /// Derselbe Wind wie auf der Karte und am Sitz.
    private var current: WindSlot? { wind.current(at: focus.clock.now) }
    private var direction: WindDir? { wind.choice(at: focus.clock.now).direction }
    private var strength: Int? { wind.choice(at: focus.clock.now).strength }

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
            WindRing(good: [], wind: direction, radius: 108)
        }
        .frame(maxWidth: .infinity)
        words
        VStack(spacing: 6) {
            if let current {
                Text(SeatText.origin(current, measured: wind.updatedAt)).jk(15).foregroundStyle(AppRecipe.muted).multilineTextAlignment(.center)
            }
            WeatherCredit()
        }
        Button(T("wind.byHand")) { byHand = true }.buttonStyle(.jkQuiet)
    }

    @ViewBuilder private var handPart: some View {
        RosePicker(selected: direction.map { [$0] } ?? [], color: AppRecipe.ink, onColor: AppRecipe.onInk) {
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
            if let d = direction {
                WindArt.plume(ctx, at: c, length: size.width / 2 - 6, bearing: d.scentDegrees, color: AppRecipe.ink)
            }
            WindArt.seat(ctx, at: c, radius: 18, fit: .unknown)
        }
        .frame(width: 180, height: 180)
    }

    /// Gewählter Wind in Worten und was er bedeutet; ohne Wahl die Aufforderung.
    private var words: some View {
        VStack(spacing: 4) {
            if let d = direction {
                Text(T("map.wind", showsApple ? SeatText.wind(d, strength) : WindText.from(d))).jk(28, .semibold).foregroundStyle(AppRecipe.ink)
                Text(T("wind.scentTo", WindDir.nearest(d.scentDegrees).longTitle)).jk(16).foregroundStyle(AppRecipe.muted)
                // Bei Apple Wetter steht der Stand in der Zeile darunter.
                if !showsApple, let current, let source = SeatText.source(current) { Text(SeatText.capital(source)).jk(16).foregroundStyle(AppRecipe.muted) }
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
                    .disabled((strength ?? 0) == 0)
                Group {
                    if let strength {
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
                    .disabled((strength ?? 0) == 8)
            }
        }
    }

    private func strengthButton(_ symbol: String, label: String, step: Int) -> some View {
        Button {
            Haptics.tick()
            wind.set(strength: (strength ?? 0) + step)
        } label: {
            Image(systemName: symbol)
        }
        .buttonStyle(.jkQuiet)
        .frame(width: 84)
        .accessibilityLabel(T(label))
        .accessibilityValue(strength.map { "\($0) Bft" } ?? "")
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
