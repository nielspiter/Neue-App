import MapKit
import SwiftUI
import PhotoCore

// Die Strecke in der neuen Gestaltung (`LookVariant.bold`): das ganze Revier als stehende Apple-Karte über die volle Breite, darauf ein Trittsiegel
// je Eintrag, das jüngste schwarz, am Sitz des jüngsten Stücks die Geruchsfahne von damals. Ohne Netz bleibt die gezeichnete Grenze.

/// Ausschnitt der Karte: die ganze Grenze, darunter Platz für Apples Zeichen und „Rechtliche Informationen“, ganz unten der runde Rand des Blatts.
/// Reine Rechnung, getestet.
struct LogGround {
    /// Unterer Streifen, über den das weiße Blatt mit seinen runden Ecken reicht.
    static let cap: CGFloat = 28
    static let side: CGFloat = 16
    private static let top: CGFloat = 20

    let size: CGSize
    /// Dieser Ausschnitt füllt genau die Fläche zwischen den Rändern `side` und über `cap`.
    let rect: MKMapRect
    /// Bildpunkte je Kartenpunkt.
    let scale: Double
    private let perMeter: Double

    /// `credit`: Höhe der Zeile mit Apples Hinweis; die Grenze läuft nicht hindurch.
    init?(_ boundary: [Coord], size: CGSize, credit: CGFloat = 36) {
        let points = boundary.filter(\.isValid).map { MKMapPoint($0.clCoordinate) }
        guard points.count >= 3, let first = boundary.first(where: \.isValid) else { return nil }
        let area = CGSize(width: size.width - 2 * Self.side, height: size.height - Self.cap)
        let inner = CGSize(width: area.width, height: area.height - Self.top - credit)
        guard inner.width > 40, inner.height > 40 else { return nil }
        let xs = points.map(\.x), ys = points.map(\.y)
        let left = xs.min() ?? 0, right = xs.max() ?? 0, up = ys.min() ?? 0, down = ys.max() ?? 0
        let meter = MKMapPointsPerMeterAtLatitude(first.lat)
        // Mindestens etwa 200 m, falls die Ecken aus Versehen fast aufeinander liegen.
        let wide = max(right - left, 200 * meter), tall = max(down - up, 200 * meter)
        let k = min(Double(inner.width) / wide, Double(inner.height) / tall)
        let middle = Double(Self.top + inner.height / 2)
        self.size = size
        scale = k
        perMeter = meter
        rect = MKMapRect(x: (left + right) / 2 - Double(area.width) / 2 / k, y: (up + down) / 2 - middle / k,
                         width: Double(area.width) / k, height: Double(area.height) / k)
    }

    func point(_ c: Coord) -> CGPoint {
        let p = MKMapPoint(c.clCoordinate)
        return CGPoint(x: Self.side + CGFloat((p.x - rect.minX) * scale), y: CGFloat((p.y - rect.minY) * scale))
    }

    func length(meters: Double) -> CGFloat { CGFloat(meters * perMeter * scale) }

    /// Hier dürfen Zeichen und Namen stehen.
    func room(credit: CGFloat = 20) -> CGRect {
        CGRect(x: 4, y: 4, width: size.width - 8, height: size.height - Self.cap - credit - 4)
    }

    /// Ändert sich nur, wenn die Karte neu ausgerichtet werden muss.
    var key: [Double] { [rect.minX, rect.minY, rect.width, rect.height] }

    /// Höhe des Bands: mit wenigen Einträgen größer, denn dann bleibt unter der Liste sonst Leere. `page` = Höhe der Seite ohne Statusleiste.
    static func height(page: CGFloat, entries: Int, isLarge: Bool) -> CGFloat {
        let isSmall = page < 680
        let share: CGFloat
        switch entries {
        case _ where isLarge: share = 0.4
        case 0, 1: share = isSmall ? 0.5 : 0.62
        case 2: share = isSmall ? 0.42 : 0.54
        default: share = isSmall ? 0.41 : 0.45
        }
        return max((page * share).rounded(), 220)
    }
}

/// Ein Zeichen auf der Karte: ein Eintrag, oder mehrere, die so dicht liegen, dass sie sich verdecken würden.
struct LogMark: Identifiable {
    struct Entry {
        var coord: Coord
        var species: Species
        /// Stücke; bei Sichtungen die Zahl der Tiere.
        var count = 1
    }

    /// Platz des jüngsten Eintrags in der Liste.
    let id: Int
    let coord: Coord
    /// `nil` = verschiedene Wildarten, dann steht statt des Siegels die Zahl.
    let species: Species?
    let count: Int
    let isLatest: Bool
    let radius: CGFloat
    /// So weit rückt das Zeichen zur Seite, um seine Nachbarn frei zu lassen.
    var shift = CGPoint.zero

    /// Die Zeichen für alle Einträge mit Ort, die auf dem Ausschnitt liegen; `entries` beginnt mit dem jüngsten. Einträge ohne Ort stehen nur in
    /// der Liste. Zuerst weichen die Zeichen einander aus; wo das nicht reicht, werden sie zusammengefasst.
    static func layout(_ entries: [Entry], on ground: LogGround, radius: CGFloat, seat: CGPoint? = nil, seatRadius: CGFloat = 0) -> [LogMark] {
        let room = ground.room()
        let placed: [(index: Int, entry: Entry, point: CGPoint)] = entries.enumerated().compactMap { index, entry in
            guard hasPlace(entry.coord) else { return nil }
            let p = ground.point(entry.coord)
            guard room.contains(p) else { return nil }
            return (index: index, entry: entry, point: p)
        }
        guard !placed.isEmpty else { return [] }
        for share in [0.6, 1.0, 1.6] as [CGFloat] {
            let groups = grouped(placed.map(\.point), within: radius * share)
            // Sehr viele Zeichen: gleich gröber zusammenfassen.
            guard groups.count <= 40 else { continue }
            let marks = moved(make(groups, placed, radius), on: ground, seat: seat, seatRadius: seatRadius)
            if isClear(marks, on: ground) { return marks }
        }
        let few = make(grouped(placed.map(\.point), within: radius * 2.4), placed, radius)
        return moved(few, on: ground, seat: seat, seatRadius: seatRadius)
    }

    /// 0/0 liegt im Atlantik: So steht ein Eintrag ohne Ort in alten Daten.
    static func hasPlace(_ c: Coord) -> Bool { c.isValid && !(c.lat == 0 && c.lon == 0) }

    /// Gruppen von Punkten, die höchstens `reach` vom ersten (jüngsten) ihrer Gruppe entfernt liegen.
    static func grouped(_ points: [CGPoint], within reach: CGFloat) -> [[Int]] {
        var groups: [[Int]] = []
        for i in points.indices {
            let home = groups.firstIndex { group in
                let first = points[group[0]]
                return hypot(first.x - points[i].x, first.y - points[i].y) < reach
            }
            if let home { groups[home].append(i) } else { groups.append([i]) }
        }
        return groups
    }

    private static func make(_ groups: [[Int]], _ placed: [(index: Int, entry: Entry, point: CGPoint)], _ radius: CGFloat) -> [LogMark] {
        groups.map { group -> LogMark in
            let first = placed[group[0]]
            let kinds = Set(group.map { placed[$0].entry.species })
            let count = group.reduce(0) { $0 + placed[$1].entry.count }
            let isLatest = first.index == 0
            return LogMark(id: first.index, coord: first.entry.coord, species: kinds.count == 1 ? first.entry.species : nil, count: count,
                           isLatest: isLatest, radius: isLatest ? radius * 1.2 : radius)
        }
    }

    /// Der Sitz steht fest, ohne ihn das jüngste Stück; die übrigen weichen aus.
    private static func moved(_ marks: [LogMark], on ground: LogGround, seat: CGPoint?, seatRadius: CGFloat) -> [LogMark] {
        var points = marks.map { ground.point($0.coord) }
        var radii = marks.map(\.radius)
        var fixed = marks.firstIndex(where: \.isLatest)
        if let seat {
            points.append(seat)
            radii.append(seatRadius)
            fixed = points.count - 1
        }
        // Oft ist ein Stück direkt am Sitz eingetragen: Dann rückt es ganz neben ihn.
        let limit: CGFloat = seat == nil ? 16 : max(16, seatRadius + (marks.map(\.radius).max() ?? 0) + 1)
        let targets = SpotLayout.nudged(points, radii: radii, fixed: fixed, limit: limit)
        let shifted = marks.indices.map { i -> LogMark in
            var mark = marks[i]
            mark.shift = CGPoint(x: targets[i].x - points[i].x, y: targets[i].y - points[i].y)
            return mark
        }
        return kept(shifted, on: ground)
    }

    /// Ganz am Rand rückt ein Zeichen herein: Es wird nicht abgeschnitten und liegt nie auf Apples Hinweis.
    private static func kept(_ marks: [LogMark], on ground: LogGround) -> [LogMark] {
        let room = ground.room()
        return marks.map { old in
            var mark = old
            let p = old.place(on: ground), r = old.radius
            mark.shift.x += min(max(p.x, room.minX + r), room.maxX - r) - p.x
            mark.shift.y += min(max(p.y, room.minY + r), room.maxY - r) - p.y
            return mark
        }
    }

    /// Verdeckt kein Zeichen ein anderes nennenswert?
    private static func isClear(_ marks: [LogMark], on ground: LogGround) -> Bool {
        let points = marks.map { $0.place(on: ground) }
        for i in marks.indices {
            for j in marks.indices where j > i {
                let far = hypot(points[i].x - points[j].x, points[i].y - points[j].y)
                if far < 0.85 * (marks[i].radius + marks[j].radius) { return false }
            }
        }
        return true
    }

    /// Wo das Zeichen im Bild steht.
    func place(on ground: LogGround) -> CGPoint {
        let p = ground.point(coord)
        return CGPoint(x: p.x + shift.x, y: p.y + shift.y)
    }

    func box(on ground: LogGround) -> CGRect {
        let p = place(on: ground)
        return CGRect(x: p.x - radius, y: p.y - radius, width: 2 * radius, height: 2 * radius)
    }
}

/// Sitz des jüngsten Stücks. Die Fahne gibt es nur, wenn beim Stück auch der Wind steht.
struct LogSeat {
    let name: String
    let coord: Coord
    let wind: WindDir?
    let fit: WindFit

    /// `nil` ohne eingetragenen Sitz; ist er gelöscht oder liegt außerhalb des Bilds, ebenso.
    init?(_ harvest: Harvest?, facilities: [Facility]) {
        guard let harvest, let id = harvest.facilityID, let seat = facilities.first(where: { $0.id == id }),
              seat.kind.isSeat, LogMark.hasPlace(seat.coord) else { return nil }
        name = seat.name
        coord = seat.coord
        wind = harvest.wind
        fit = WindFit.rate(wind: harvest.wind, good: seat.goodWinds)
    }
}

/// Wo Sitzname und „Dein Geruch“ stehen, gemessen vom Sitz. Reine Rechnung, getestet.
enum LogCaption {
    /// Mitte der Beschriftung: unter dem Zeichen, sonst daneben oder darüber. Ist nirgends frei, die erste Stelle, die im Bild liegt.
    static func name(_ size: CGSize, at p: CGPoint, radius: CGFloat, avoiding boxes: [CGRect], in room: CGRect) -> CGPoint? {
        let down = radius + 4 + size.height / 2, over = radius + 5 + size.width / 2, half = size.width / 2 - radius
        let offsets: [CGPoint] = [CGPoint(x: 0, y: down), CGPoint(x: half, y: down), CGPoint(x: -half, y: down), CGPoint(x: 0, y: -down),
                                  CGPoint(x: half, y: -down), CGPoint(x: -half, y: -down), CGPoint(x: over, y: 0), CGPoint(x: -over, y: 0)]
        let inside = offsets.filter { room.contains(box(size, p, $0)) }
        let free = inside.first { offset in !boxes.contains { $0.intersects(box(size, p, offset)) } }
        return free ?? inside.first
    }

    /// Hinter der Spitze der Fahne, nur wo dort frei ist.
    static func scent(_ size: CGSize, at p: CGPoint, reach: CGVector, avoiding boxes: [CGRect], in room: CGRect) -> CGPoint? {
        let length = hypot(reach.dx, reach.dy)
        guard length > 1 else { return nil }
        let ux = reach.dx / length, uy = reach.dy / length
        let beyond = length + 5 + abs(ux) * size.width / 2 + abs(uy) * size.height / 2
        let offset = CGPoint(x: ux * beyond, y: uy * beyond)
        let own = box(size, p, offset)
        return room.contains(own) && !boxes.contains { $0.intersects(own) } ? offset : nil
    }

    static func box(_ size: CGSize, _ p: CGPoint, _ offset: CGPoint) -> CGRect {
        CGRect(x: p.x + offset.x - size.width / 2, y: p.y + offset.y - size.height / 2, width: size.width, height: size.height)
    }
}

/// Das Band mit der Karte, oben weich in die Seite übergehend, unten vom Blatt überdeckt.
struct BoldLogMap: View {
    let boundary: [Coord]
    /// Das Jüngste zuerst.
    let entries: [LogMark.Entry]
    let seat: LogSeat?
    let size: CGSize
    let isOnline: Bool
    @Environment(\.colorScheme) private var scheme
    @Environment(\.dynamicTypeSize) private var typeSize
    @State private var position: MapCameraPosition = .automatic

    private var isLarge: Bool { typeSize.isAccessibilitySize }
    private var isDark: Bool { scheme == .dark }

    var body: some View {
        ZStack {
            AppRecipe.page
            if let ground = LogGround(boundary, size: size, credit: isLarge ? 44 : 36) {
                let scene = LogScene(entries: entries, seat: seat, ground: ground, isLarge: isLarge)
                if isOnline { live(scene) } else { drawn(scene) }
            }
        }
        .frame(width: size.width, height: size.height)
        .overlay(alignment: .top) {
            LinearGradient(colors: [AppRecipe.page, AppRecipe.page.opacity(0)], startPoint: .top, endPoint: .bottom)
                .frame(height: 30)
                .allowsHitTesting(false)
        }
        .overlay(alignment: .bottom) { cap }
        .clipped()
    }

    /// Oberkante des Blatts mit Zahl und Liste. Apples Zeile steht darüber.
    private var cap: some View {
        let shape = UnevenRoundedRectangle(topLeadingRadius: 28, topTrailingRadius: 28, style: .continuous)
        return shape.fill(AppRecipe.page)
            .shadow(color: .black.opacity(isDark ? 0 : 0.07), radius: 10, y: -4)
            .frame(height: LogGround.cap)
            .allowsHitTesting(false)
            .accessibilityHidden(true)
    }

    // MARK: Mit Netz

    /// Stehende Karte von Apple: Nur „Rechtliche Informationen“ lässt sich antippen, alles andere rollt mit der Seite.
    private func live(_ scene: LogScene) -> some View {
        let look = MapTone.look(.standard, dark: isDark, isBold: true)
        return Map(position: $position, interactionModes: []) {
            backdrop(scene.ground)
            signs(scene, look)
        }
        .mapStyle(MapKind.standard.style(relief: false))
        .mapControlVisibility(.hidden)
        .safeAreaPadding(EdgeInsets(top: 0, leading: LogGround.side, bottom: LogGround.cap, trailing: LogGround.side))
        .mapLook(look)
        .onChange(of: scene.ground.key, initial: true) { _, _ in position = .rect(scene.ground.rect) }
    }

    /// Farbton, Schleier außerhalb und Grenze, wie auf der laufenden Karte.
    @MapContentBuilder private func backdrop(_ ground: LogGround) -> some MapContent {
        let outer = MapScreen.surroundings(boundary[0])
        let shade = MKPolygon(coordinates: outer, count: outer.count)
        MapPolygon(shade).foregroundStyle(isDark ? MapTone.boldNightTint : MapTone.dayTint).mapOverlayLevel(level: .aboveRoads)
        MapPolygon(veil(outer, ground)).foregroundStyle(veilColor).mapOverlayLevel(level: isDark ? .aboveRoads : .aboveLabels)
        MapPolyline(coordinates: (boundary + [boundary[0]]).map(\.clCoordinate))
            .stroke(AppRecipe.ink, style: StrokeStyle(lineWidth: 2.6, lineCap: .round, lineJoin: .round))
            .mapOverlayLevel(level: .aboveLabels)
    }

    private func veil(_ outer: [CLLocationCoordinate2D], _ ground: LogGround) -> MKPolygon {
        // Der Schleier beginnt erst neben der Linie, sonst wäre deren äußere Hälfte grau.
        let corners = MapScreen.widened(boundary, by: 1.4 / ground.scale)
        let hole = MKPolygon(points: corners, count: corners.count)
        return MKPolygon(coordinates: outer, count: outer.count, interiorPolygons: [hole])
    }

    private var veilColor: Color {
        isDark ? Color(white: MapTone.night.undone(0.045)).opacity(0.55) : AppRecipe.page.opacity(0.74)
    }

    @MapContentBuilder private func signs(_ scene: LogScene, _ look: MapTone.Look) -> some MapContent {
        if let sign = scene.seat {
            Annotation(sign.name, coordinate: sign.coord.clCoordinate) {
                LogSeatView(sign: sign).environment(\.colorScheme, scheme).mapLookUndone(look)
            }
            .annotationTitles(.hidden)
        }
        // Das Jüngste zuletzt, damit es obenauf liegt.
        ForEach(scene.marks) { mark in
            Annotation(mark.title, coordinate: mark.coord.clCoordinate) {
                LogDisc(mark: mark)
                    .offset(x: mark.shift.x, y: mark.shift.y)
                    .environment(\.colorScheme, scheme)
                    .mapLookUndone(look)
            }
            .annotationTitles(.hidden)
        }
    }

    // MARK: Ohne Netz

    /// Nur die gezeichnete Grenze mit denselben Zeichen. Ohne Kartenbild gehört auch kein Hinweis von Apple dazu, dort steht dann, warum.
    private func drawn(_ scene: LogScene) -> some View {
        let border = Path { path in
            path.addLines(boundary.map { scene.ground.point($0) })
            path.closeSubpath()
        }
        return ZStack {
            border.fill(AppRecipe.soft)
            border.stroke(AppRecipe.ink, style: StrokeStyle(lineWidth: 2.6, lineCap: .round, lineJoin: .round))
            if let sign = scene.seat { LogSeatView(sign: sign).position(scene.ground.point(sign.coord)) }
            ForEach(scene.marks) { mark in LogDisc(mark: mark).position(mark.place(on: scene.ground)) }
        }
        .frame(width: size.width, height: size.height)
        .overlay(alignment: .bottomLeading) {
            Text(T("net.off")).jk(13).foregroundStyle(AppRecipe.muted)
                .lineLimit(1).minimumScaleFactor(0.5)
                .padding(.horizontal, 20)
                .padding(.bottom, LogGround.cap + 4)
        }
    }
}

/// Alles, was auf dem Ausschnitt steht, fertig ausgerechnet: für die Karte und für die Zeichnung ohne Netz dasselbe.
@MainActor
struct LogScene {
    struct SeatSign {
        let name: String
        let coord: Coord
        let fit: WindFit
        let radius: CGFloat
        /// Geruchsfahne in Bildpunkten, nur mit eingetragenem Wind.
        var plume: CGVector?
        /// Lage der Beschriftungen, `nil` = kein Platz.
        var nameAt: CGPoint?
        var scentAt: CGPoint?
        let nameSize: CGFloat
    }

    let ground: LogGround
    let marks: [LogMark]
    let seat: SeatSign?

    init(entries: [LogMark.Entry], seat: LogSeat?, ground: LogGround, isLarge: Bool) {
        self.ground = ground
        let isTight = ground.size.height < 300
        let radius: CGFloat = isLarge ? 18 : isTight ? 12 : 15
        let pin: CGFloat = isLarge ? 17 : isTight ? 11 : 14
        let room = ground.room()
        let place = seat.map { ground.point($0.coord) }
        guard let seat, let place, room.contains(place) else {
            marks = LogMark.layout(entries, on: ground, radius: radius).sorted { $0.id > $1.id }
            self.seat = nil
            return
        }
        let found = LogMark.layout(entries, on: ground, radius: radius, seat: place, seatRadius: pin).sorted { $0.id > $1.id }
        marks = found
        var boxes = found.map { $0.box(on: ground) }
        var sign = SeatSign(name: seat.name, coord: seat.coord, fit: seat.fit, radius: pin, nameSize: isTight ? 14 : 15)
        if let wind = seat.wind {
            let length = min(max(ground.length(meters: ScentFlag.length(nil)) * 1.12, 56), 120)
            let bearing = wind.scentDegrees * .pi / 180
            let whole = CGVector(dx: sin(bearing) * length, dy: -cos(bearing) * length)
            let others = found.map { (point: $0.place(on: ground), radius: $0.radius) }
            let reach = PlumeRoom.trimmed(whole, from: place, start: pin, others: others)
            sign.plume = reach
            boxes += ScentPlumeView.outline(at: place, reach: reach).dropFirst().map { CGRect(x: $0.x - 3, y: $0.y - 3, width: 6, height: 6) }
            if !isLarge, !isTight {
                sign.scentAt = LogCaption.scent(Self.measure(T("welcome.scent"), 14), at: place, reach: reach, avoiding: boxes, in: room)
            }
        }
        if !isLarge {
            let size = Self.measure(seat.name, sign.nameSize)
            if let scent = sign.scentAt { boxes.append(LogCaption.box(Self.measure(T("welcome.scent"), 14), place, scent)) }
            sign.nameAt = LogCaption.name(size, at: place, radius: pin, avoiding: boxes, in: room)
        }
        self.seat = sign
    }

    private static func measure(_ text: String, _ size: CGFloat) -> CGSize {
        (text as NSString).size(withAttributes: [.font: UIFont.systemFont(ofSize: size, weight: .semibold)])
    }
}

/// Der Sitz mit Fahne und Beschriftung; feste Schriftgröße wie alle Namen auf der Karte.
private struct LogSeatView: View {
    let sign: LogScene.SeatSign

    var body: some View {
        let color = AppRecipe.flagColor(sign.fit)
        SeatPin(fit: sign.fit, radius: sign.radius, showsMark: false)
            .background {
                if let plume = sign.plume, let reach = ScentPlumeView.capped(plume) {
                    ScentPlumeView(reach: reach, color: color, threadColor: color.opacity(0.85))
                }
            }
            .overlay { if let at = sign.nameAt { caption(sign.name, sign.nameSize, AppRecipe.ink, at) } }
            .overlay { if let at = sign.scentAt { caption(T("welcome.scent"), 14, AppRecipe.color(sign.fit), at) } }
            .allowsHitTesting(false)
            .accessibilityElement(children: .ignore)
            .accessibilityLabel(sign.name)
    }

    private func caption(_ text: String, _ size: CGFloat, _ color: Color, _ at: CGPoint) -> some View {
        Text(text).font(.system(size: size, weight: .semibold)).foregroundStyle(color)
            .lineLimit(1)
            .fixedSize()
            .modifier(Halo())
            .offset(x: at.x, y: at.y)
    }
}

/// Weiße Scheibe mit Trittsiegel, das jüngste schwarz. Liegen mehrere beieinander, steht ihre Zahl dabei, bei verschiedenen Arten nur die Zahl.
private struct LogDisc: View {
    let mark: LogMark

    var body: some View {
        let r = mark.radius
        let fill = mark.isLatest ? AppRecipe.ink : AppRecipe.card
        ZStack {
            if let species = mark.species {
                Canvas { ctx, area in
                    TrackArt.disc(ctx, species, at: CGPoint(x: area.width / 2, y: area.height / 2), radius: r, isLatest: mark.isLatest)
                }
            } else {
                Circle().fill(fill).shadow(color: .black.opacity(0.2), radius: 1, y: 1).frame(width: 2 * r, height: 2 * r)
                Text("\(mark.count)").font(.system(size: r, weight: .semibold)).monospacedDigit()
                    .foregroundStyle(mark.isLatest ? AppRecipe.onInk : AppRecipe.ink)
                    .lineLimit(1).minimumScaleFactor(0.5)
                    .frame(width: 1.6 * r)
            }
        }
        .frame(width: 2 * r + 6, height: 2 * r + 6)
        .overlay(alignment: .topTrailing) {
            if mark.species != nil, mark.count > 1 {
                Text("\(mark.count)").font(.system(size: 11, weight: .bold)).monospacedDigit()
                    .foregroundStyle(AppRecipe.onInk)
                    .padding(.horizontal, 4)
                    .frame(minWidth: 17, minHeight: 17)
                    .background(AppRecipe.ink, in: Capsule())
                    .overlay(Capsule().strokeBorder(AppRecipe.page, lineWidth: 1.5))
                    .offset(x: 4, y: -3)
            }
        }
        .allowsHitTesting(false)
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(mark.title)
    }
}

extension LogMark {
    /// Vorgelesen: „Rehwild“, bei mehreren „3 × Rehwild“; verschiedene Arten zusammen nur mit ihrer Zahl.
    var title: String {
        guard let species else { return "\(count)" }
        return count > 1 ? T("log.sighting.title", count, species.title) : species.title
    }
}

/// Zeile unter der Karte: das Zeichen wie auf der Karte, Name, darunter Tag, Uhrzeit und Sitz, rechts das Gewicht.
struct BoldLogRow: View {
    let species: Species
    let title: String
    let detail: String
    var weight: String?
    var hasPhoto = false
    let isLatest: Bool
    @Environment(\.dynamicTypeSize) private var typeSize

    /// „19. Dez., 16:34, Eichenkanzel“; die Jagdart steht nur dabei, wenn es kein Ansitz war.
    static func detail(date: Date, seat: String?, hunt: HuntType = .stand, now: Date = ScreenshotSupport.now) -> String {
        let day = Calendar.current.isDate(date, inSameDayAs: now) ? T("sit.day.today") : date.shortDay
        let parts: [String?] = [day, date.clock, hunt == .stand ? nil : hunt.title, seat]
        return parts.compactMap { $0 }.joined(separator: ", ")
    }

    var body: some View {
        let big = typeSize.isAccessibilitySize
        let layout = big ? AnyLayout(VStackLayout(alignment: .leading, spacing: 4)) : AnyLayout(HStackLayout(alignment: .center, spacing: 14))
        layout {
            TrackIcon(species: species, size: 27, color: isLatest ? AppRecipe.onInk : AppRecipe.ink)
                .frame(width: 42, height: 42)
                .background(isLatest ? AppRecipe.ink : AppRecipe.soft, in: Circle())
            VStack(alignment: .leading, spacing: 1) {
                HStack(spacing: 6) {
                    Text(title).jk(17, .semibold).foregroundStyle(AppRecipe.ink)
                    if hasPhoto {
                        Image(systemName: "photo").jk(12).foregroundStyle(AppRecipe.muted).accessibilityLabel(T("form.photo.label"))
                    }
                }
                Text(detail).jk(15).foregroundStyle(AppRecipe.muted)
            }
            .multilineTextAlignment(.leading)
            .fixedSize(horizontal: false, vertical: true)
            if !big { Spacer(minLength: 0) }
            if let weight { Text(weight).jk(17).monospacedDigit().foregroundStyle(AppRecipe.ink).lineLimit(1).fixedSize() }
        }
        .padding(.vertical, 8)
        .frame(maxWidth: .infinity, minHeight: 66, alignment: .leading)
        .contentShape(Rectangle())
        .accessibilityElement(children: .combine)
    }
}
