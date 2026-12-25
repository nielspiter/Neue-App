import SwiftUI
import SwiftData
import MapKit
import PhotoCore

/// Ein Sitz (oder eine andere Einrichtung) allein auf der Karte: Rose mit den guten Winden, seine Geruchsfahne und darunter das Blatt mit
/// Zustand, nächster passender Stunde und den Knöpfen. Nachbarn bleiben ausgeblendet, damit nichts verwechselt wird.
struct SeatScreen: View {
    let seat: Facility
    let timeline: WindTimeline
    /// Gewählte Stunde der Karte, `nil` = jetzt.
    let hour: Date?
    let near: Coord?
    let onEntry: (EntryKind, Coord?, UUID?) -> Void
    let onMove: () -> Void
    let onEdit: () -> Void

    @Environment(MapFocus.self) private var focus
    @Environment(WindStore.self) private var wind
    @Environment(\.dynamicTypeSize) private var typeSize
    @Query(sort: \Revier.created) private var reviere: [Revier]
    @Query(sort: \Facility.name) private var facilities: [Facility]
    @Query(sort: \Harvest.date, order: .reverse) private var harvests: [Harvest]
    @Query(sort: \Sighting.date, order: .reverse) private var sightings: [Sighting]
    @AppStorage("map.kind") private var kindRaw = MapKind.standard.rawValue
    @AppStorage("map.revier") private var revierRaw = ""
    @AppStorage("map.rings") private var showRings = true
    @State private var position: MapCameraPosition = .automatic
    /// Lage des Sitzes im Bild und Punkte je Meter, von der Karte gemeldet.
    @State private var spot: CGPoint?
    @State private var scale: CGFloat = 0.28

    private static let space = "jk.seat"
    private static let ringRadius: CGFloat = 108
    private static let pointsPerMeter = 0.28

    private var kind: MapKind { MapKind(rawValue: kindRaw) ?? .standard }
    private var lineColor: Color { kind == .standard ? AppRecipe.ink : .white }
    private var big: Bool { typeSize.isAccessibilitySize }
    private var isSeat: Bool { seat.kind.isSeat }
    private var day: WindTimeline { timeline.starting(at: hour) }
    private var slot: WindSlot? { day.now }
    private var outlook: SeatOutlook { day.outlook(good: seat.goodWinds) }
    private var revier: Revier? { reviere.first { $0.id.uuidString == revierRaw } ?? reviere.first }
    /// Der Sitz, zu dem „Passenden Sitz zeigen“ springt.
    private var better: Facility? {
        guard isSeat, outlook.fit == .borderline || outlook.fit == .bad else { return nil }
        return SeatRanking.best(facilities.filter { $0.kind.isSeat && $0.id != seat.id && $0.belongs(to: revier, known: reviere) }, timeline: day, near: near)
    }

    var body: some View {
        GeometryReader { g in
            let top = g.safeAreaInsets.top
            let height = g.size.height + top + g.safeAreaInsets.bottom
            Group {
                if big {
                    // Sehr große Schrift: Karte und Blatt rollen zusammen, der Hauptknopf rollt mit.
                    ScrollView {
                        VStack(spacing: 0) {
                            picture(width: g.size.width, height: 500, center: 330)
                            sheet.padding(.bottom, 40)
                        }
                    }
                    .background(AppRecipe.page)
                } else {
                    ZStack(alignment: .bottom) {
                        VStack(spacing: 0) {
                            picture(width: g.size.width, height: max(height - 278, 420), center: 324)
                            Spacer(minLength: 0)
                        }
                        sheet
                            .padding(.bottom, max(g.safeAreaInsets.bottom, 16))
                            .frame(minHeight: 308, alignment: .top)
                            .background(AppRecipe.page, in: UnevenRoundedRectangle(topLeadingRadius: 30, topTrailingRadius: 30, style: .continuous))
                    }
                    .background(AppRecipe.page)
                }
            }
            .frame(height: height)
            .ignoresSafeArea()
            .overlay(alignment: .top) { head }
        }
        .accessibilityAction(.escape) { close() }
        .onAppear(perform: aim)
        .onChange(of: seat.id) { _, _ in aim() }
    }

    private func close() { focus.seatID = nil }

    /// Fester Maßstab: 0,28 Punkt je Meter, der Sitz steht mitten in der Rose.
    private func aim() {
        spot = nil
        let width = 393 / Self.pointsPerMeter
        position = .region(MKCoordinateRegion(center: seat.coord.clCoordinate, latitudinalMeters: 60, longitudinalMeters: width))
    }

    // MARK: Karte

    private func picture(width: CGFloat, height: CGFloat, center: CGFloat) -> some View {
        MapReader { proxy in
            Map(position: $position, interactionModes: []) {
                if let veil = MapVeil.polygon(around: reviere.map(\.boundary).filter { $0.count >= 3 }) {
                    MapPolygon(veil).foregroundStyle(kind == .standard ? AppRecipe.veil : .black.opacity(0.42))
                }
                ForEach(reviere) { r in
                    if r.boundary.count >= 3 {
                        MapPolygon(coordinates: r.boundary.map(\.clCoordinate))
                            .foregroundStyle(.clear)
                            .stroke(lineColor, style: StrokeStyle(lineWidth: 2.5, lineJoin: .round))
                    }
                }
                if isSeat, showRings {
                    ForEach([100.0, 200.0, 300.0], id: \.self) { r in
                        MapCircle(center: seat.coord.clCoordinate, radius: r)
                            .foregroundStyle(.clear)
                            .stroke(lineColor.opacity(0.45), lineWidth: 1)
                    }
                }
            }
            .mapStyle(kind.style)
            .mapControlVisibility(.hidden)
            // Oben und unten so viel Rand, dass der Sitz bei `center` steht und Apples Hinweise über dem Blatt frei bleiben.
            .safeAreaPadding(EdgeInsets(top: 40 + max(2 * center - height, 0), leading: 0, bottom: 40 + max(height - 2 * center, 0), trailing: 0))
            .onMapCameraChange(frequency: .continuous) { _ in measure(proxy) }
            .coordinateSpace(.named(Self.space))
        }
        .frame(width: width, height: height)
        .overlay(alignment: .top) {
            LinearGradient(stops: [.init(color: AppRecipe.page, location: 0), .init(color: AppRecipe.page.opacity(0.92), location: 0.72),
                                   .init(color: AppRecipe.page.opacity(0), location: 1)], startPoint: .top, endPoint: .bottom)
                .frame(height: 170)
        }
        .overlay { marks.position(spot ?? CGPoint(x: width / 2, y: center)) }
        .clipped()
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(slot.map { WindText.spoken($0.direction, $0.strength) + ", " + outlook.fit.title } ?? seat.kind.title)
    }

    private func measure(_ proxy: MapProxy) {
        guard let p = proxy.convert(seat.coord.clCoordinate, to: .named(Self.space)),
              let q = proxy.convert(seat.coord.offset(meters: 300, bearing: 90).clCoordinate, to: .named(Self.space)) else { return }
        spot = p
        scale = max(abs(q.x - p.x) / 300, 0.01)
    }

    /// Rose, Fahne und Zeichen liegen über der Karte, genau auf dem Sitz.
    private var marks: some View {
        ZStack {
            if isSeat {
                if let slot {
                    Canvas { ctx, size in
                        let c = CGPoint(x: size.width / 2, y: size.height / 2)
                        // Endet 4 Punkte vor der Rose.
                        let length = min(ScentFlag.length(slot.strength) * scale, Self.ringRadius - 8)
                        let color = outlook.fit == .unknown ? AppRecipe.ink : AppRecipe.flagColor(outlook.fit)
                        WindArt.plume(ctx, at: c, length: length, bearing: slot.direction.scentDegrees, color: color, lineWidth: 1.6)
                    }
                    .frame(width: 2 * Self.ringRadius, height: 2 * Self.ringRadius)
                }
                if showRings, 300 * scale < Self.ringRadius - 6 {
                    Text("300\u{00A0}m").font(.system(size: 13, weight: .medium)).foregroundStyle(AppRecipe.ink).modifier(Halo()).offset(y: 300 * scale)
                }
                WindRing(good: seat.goodWinds, wind: slot?.direction, radius: Self.ringRadius, labelSize: big ? 20 : 15)
                    .modifier(Halo())
            }
            if isSeat {
                SeatPin(fit: outlook.fit, radius: 21, markLeads: SeatPin.markLeads(slot?.direction))
            } else {
                Circle().fill(AppRecipe.page).overlay(Circle().strokeBorder(AppRecipe.ink, lineWidth: 3)).frame(width: 22, height: 22)
            }
        }
        .fixedSize()
        .allowsHitTesting(false)
    }

    private var head: some View {
        HStack(alignment: .top, spacing: 10) {
            VStack(alignment: .leading, spacing: 0) {
                Text(seat.name).jk(28, .semibold).foregroundStyle(AppRecipe.ink)
                    .lineLimit(big ? 2 : 1).minimumScaleFactor(0.7)
                    .frame(minHeight: 44)
                    .accessibilityAddTraits(.isHeader)
                Text(isSeat ? windLine : seat.kind.title).jk(15).foregroundStyle(AppRecipe.muted)
                    .fixedSize(horizontal: false, vertical: true)
                if isSeat, wind.fromForecast, slot != nil { WeatherCredit(compact: true).padding(.top, 2) }
            }
            Spacer(minLength: 0)
            Button(action: close) { RoundIcon(symbol: "xmark", floats: true) }
                .buttonStyle(.plain)
                .accessibilityLabel(T("common.close"))
        }
        .padding(.top, 2)
        .padding(.horizontal, 20)
    }

    private var windLine: String {
        guard let slot else { return T("sit.reason.noWind") }
        let value = T("map.wind", SeatText.wind(slot.direction, slot.strength))
        return slot.isNow ? value : SeatText.hour(slot.date) + ", " + value
    }

    // MARK: Blatt

    private var sheet: some View {
        VStack(alignment: .leading, spacing: 0) {
            HStack(alignment: .center, spacing: 10) {
                if isSeat {
                    FitLabel(fit: outlook.fit, text: outlook.fit == .unknown ? seat.kind.title : SeatText.state(outlook), size: 24)
                } else {
                    Text(seat.kind.title).jk(24, .semibold).foregroundStyle(AppRecipe.ink)
                }
                Spacer(minLength: 0)
                moreMenu
            }
            .frame(minHeight: 44)
            Group {
                if let line { Text(line).jk(16).foregroundStyle(AppRecipe.ink).padding(.top, 4) }
                if let last { Text(last).jk(15).foregroundStyle(AppRecipe.muted).padding(.top, 3) }
            }
            .fixedSize(horizontal: false, vertical: true)
            buttons.padding(.top, 18)
        }
        .padding(.horizontal, 20)
        .padding(.top, 20)
        .frame(maxWidth: .infinity, alignment: .leading)
    }

    private var line: String? {
        guard isSeat else { return seat.lastCheck.map { T("seat.checkedOn", $0.shortDay) } }
        return SeatText.advice(outlook, good: seat.goodWinds, wind: slot?.direction)
    }

    /// Der jüngste Eintrag von hier.
    private var last: String? {
        let harvest = harvests.first { $0.facilityID == seat.id }, sighting = sightings.first { $0.facilityID == seat.id }
        if let sighting, harvest.map({ $0.date < sighting.date }) ?? true {
            return T("seat.lastSighting", sighting.count, sighting.species.title, sighting.date.shortDay)
        }
        return harvest.map { T("seat.lastHarvest", $0.displayName, $0.date.shortDay) }
    }

    @ViewBuilder private var buttons: some View {
        let pair = big ? AnyLayout(VStackLayout(spacing: 10)) : AnyLayout(HStackLayout(spacing: 10))
        if !isSeat {
            Button(T("seat.sighting")) { onEntry(.sighting, seat.coord, nil) }.buttonStyle(.jkPrimary)
        } else if let better {
            VStack(spacing: 10) {
                Button(T("seat.showBetter")) { Haptics.tap(); focus.seatID = better.id }.buttonStyle(.jkPrimary)
                pair {
                    Button(T("seat.harvest")) { onEntry(.harvest, seat.coord, seat.id) }.buttonStyle(.jkQuiet)
                    Button(T("seat.sighting")) { onEntry(.sighting, seat.coord, seat.id) }.buttonStyle(.jkQuiet)
                }
            }
        } else {
            pair {
                Button(T("seat.harvest")) { onEntry(.harvest, seat.coord, seat.id) }.buttonStyle(.jkPrimary)
                Button(T("seat.sighting")) { onEntry(.sighting, seat.coord, seat.id) }.buttonStyle(.jkQuiet)
            }
        }
    }

    private var moreMenu: some View {
        Menu {
            if isSeat { Toggle(isOn: $showRings) { Label(T("seat.rings"), systemImage: "circle.circle") } }
            Button(action: onMove) { Label(T("move.button"), systemImage: "arrow.up.and.down.and.arrow.left.and.right") }
            Button(action: onEdit) { Label(T("facility.edit"), systemImage: "pencil") }
        } label: {
            RoundIcon(symbol: "ellipsis")
        }
        .accessibilityLabel(T("seat.more"))
    }
}
