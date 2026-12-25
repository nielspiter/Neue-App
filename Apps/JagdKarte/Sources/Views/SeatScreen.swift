import SwiftUI
import SwiftData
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
    /// Gemessene Höhe des Blatts: Die Rose steht mittig zwischen Kopf und Blatt.
    @State private var sheetHeight: CGFloat = 308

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
                            picture(SeatFrame(width: g.size.width, height: 540, mid: 374, ring: SeatFrame.maxRing), fade: top + 150)
                                .overlay(alignment: .top) { head.padding(.top, top) }
                            sheet.padding(.bottom, 40)
                        }
                    }
                    .background(AppRecipe.page)
                } else {
                    let frame = SeatFrame(width: g.size.width, screen: height, headBottom: top + 88, sheet: sheetHeight)
                    ZStack(alignment: .bottom) {
                        VStack(spacing: 0) {
                            picture(frame, fade: top + 112)
                            Spacer(minLength: 0)
                        }
                        sheet
                            .padding(.bottom, max(g.safeAreaInsets.bottom, 16))
                            .frame(minHeight: 308, alignment: .top)
                            .background(AppRecipe.page, in: UnevenRoundedRectangle(topLeadingRadius: 30, topTrailingRadius: 30, style: .continuous))
                            .onGeometryChange(for: CGFloat.self) { $0.size.height.rounded() } action: { sheetHeight = $0 }
                    }
                    .background(AppRecipe.page)
                }
            }
            .frame(height: height)
            .ignoresSafeArea()
            .overlay(alignment: .top) { if !big { head } }
        }
        .accessibilityAction(.escape) { close() }
    }

    private func close() { focus.seatID = nil }

    // MARK: Karte

    /// Kartenbild, Grenze, Kreise, Fahne, Rose und Sitz rechnen alle mit derselben Abbildung (`SeatFrame.map`). Früher lag die Rose über einer
    /// laufenden Karte und fragte sie, wo der Sitz gerade steht; auf zwei Geräten stand er dadurch am falschen Ort.
    private func picture(_ frame: SeatFrame, fade: CGFloat) -> some View {
        let map = frame.map(around: seat.coord)
        return ZStack(alignment: .topLeading) {
            MapImage(fit: map, size: frame.size, kind: kind)
            Canvas { ctx, size in
                let grounds = reviere.map(\.boundary).filter { $0.count >= 3 }.map { map.path($0) }
                if !grounds.isEmpty {
                    var veil = Path(CGRect(origin: .zero, size: size))
                    grounds.forEach { veil.addPath($0) }
                    ctx.fill(veil, with: .color(kind == .standard ? AppRecipe.veil : .black.opacity(0.42)), style: FillStyle(eoFill: true))
                }
                for ground in grounds { ctx.stroke(ground, with: .color(lineColor), style: StrokeStyle(lineWidth: 2.5, lineJoin: .round)) }
                guard isSeat else { return }
                if showRings {
                    for meters in SeatFrame.circles {
                        let r = map.length(meters: meters)
                        let circle = Path(ellipseIn: CGRect(x: frame.mid.x - r, y: frame.mid.y - r, width: 2 * r, height: 2 * r))
                        ctx.stroke(circle, with: .color(lineColor.opacity(0.4)), lineWidth: 1)
                    }
                }
                if let slot {
                    // Endet 4 Punkte vor der Rose.
                    let length = min(map.length(meters: ScentFlag.length(slot.strength)), frame.ring - 8)
                    let color = outlook.fit == .unknown ? lineColor : AppRecipe.flagColor(outlook.fit)
                    WindArt.plume(ctx, at: frame.mid, length: length, bearing: slot.direction.scentDegrees, color: color, lineWidth: 1.6)
                }
            }
            // Zum Blatt hin läuft die Karte aus, sonst steht dort ein loses Stück der Grenze.
            VStack(spacing: 0) {
                Spacer(minLength: 0)
                LinearGradient(stops: [.init(color: AppRecipe.page.opacity(0), location: 0), .init(color: AppRecipe.page.opacity(0.88), location: 0.7),
                                       .init(color: AppRecipe.page, location: 1)], startPoint: .top, endPoint: .bottom)
                    .frame(height: 64)
                AppRecipe.page.frame(height: SeatFrame.overlap)
            }
            .allowsHitTesting(false)
            marks(frame, map).position(frame.mid)
        }
        .frame(width: frame.size.width, height: frame.size.height)
        .overlay(alignment: .top) {
            LinearGradient(stops: [.init(color: AppRecipe.page, location: 0), .init(color: AppRecipe.page.opacity(0.92), location: 0.72),
                                   .init(color: AppRecipe.page.opacity(0), location: 1)], startPoint: .top, endPoint: .bottom)
                .frame(height: fade)
        }
        .clipped()
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(slot.map { WindText.spoken($0.direction, $0.strength) + ", " + outlook.fit.title } ?? seat.kind.title)
    }

    /// Quellen von Wind und Karte in einer Zeile, in langen Sprachen untereinander. Sie stehen im Blatt: Auf der Karte lief die Grenze hindurch.
    private var credits: some View {
        ViewThatFits(in: .horizontal) {
            HStack(alignment: .firstTextBaseline, spacing: 12) {
                weatherCredit
                Spacer(minLength: 0)
                MapCredit()
            }
            VStack(alignment: .leading, spacing: 4) {
                weatherCredit
                MapCredit()
            }
            .frame(maxWidth: .infinity, alignment: .leading)
        }
    }

    @ViewBuilder private var weatherCredit: some View {
        if isSeat, wind.fromForecast, slot != nil { WeatherCredit() }
    }

    /// Rose, Entfernungen und Zeichen, alle um denselben Mittelpunkt.
    private func marks(_ frame: SeatFrame, _ map: RevierFit) -> some View {
        ZStack {
            if isSeat {
                if showRings {
                    let bearing = SeatFrame.labelBearing(slot?.direction)
                    ForEach(SeatFrame.circles, id: \.self) { meters in
                        let p = WindArt.place(CGPoint(x: 1, y: 0), from: .zero, length: map.length(meters: meters), bearing: bearing)
                        Text(meters == SeatFrame.circles.last ? "\(Int(meters))\u{00A0}m" : "\(Int(meters))")
                            .font(.system(size: 11, weight: .medium)).foregroundStyle(AppRecipe.ink).modifier(Halo())
                            .offset(x: p.x, y: p.y)
                    }
                }
                WindRing(good: seat.goodWinds, wind: slot?.direction, radius: frame.ring, labelSize: big ? 20 : 15)
                    .modifier(Halo())
                SeatPin(fit: outlook.fit, radius: 19, markLeads: SeatPin.markLeads(slot?.direction))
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
            credits.padding(.top, 14)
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
                betterRow(better)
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

    /// Der bessere Sitz mit Rose, Name und Urteil statt eines schwarzen Knopfs: Man sieht vor dem Tippen, wohin es geht.
    private func betterRow(_ better: Facility) -> some View {
        Button { Haptics.tap(); focus.seatID = better.id } label: {
            HStack(spacing: 14) {
                if !big {
                    ZStack {
                        WindRing(good: better.goodWinds, wind: slot?.direction, radius: 21, width: 5, labels: .none)
                        SeatIcon(size: 22, line: 1.9).foregroundStyle(AppRecipe.ink)
                    }
                    .frame(width: 50, height: 50)
                }
                VStack(alignment: .leading, spacing: 1) {
                    Text(T("seat.showBetter")).jk(13, .medium).foregroundStyle(AppRecipe.muted)
                    Text(better.name).jk(18, .semibold).foregroundStyle(AppRecipe.ink)
                    FitLabel(fit: .good, text: SeatText.state(day.outlook(good: better.goodWinds)))
                }
                .multilineTextAlignment(.leading)
                .fixedSize(horizontal: false, vertical: true)
                Spacer(minLength: 0)
                Image(systemName: "chevron.right").jk(15, .medium).foregroundStyle(AppRecipe.muted).accessibilityHidden(true)
            }
            .padding(.horizontal, 14)
            .padding(.vertical, 10)
            .frame(maxWidth: .infinity, minHeight: 78, alignment: .leading)
            .overlay { RoundedRectangle(cornerRadius: 22, style: .continuous).strokeBorder(AppRecipe.flagGood, lineWidth: 2) }
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .accessibilityElement(children: .combine)
        .accessibilityAddTraits(.isButton)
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

/// Maße der Sitzansicht: wo der Sitz im Bild steht und wie groß die Rose ist. Der Maßstab hängt nur daran, nie an einer laufenden Karte.
struct SeatFrame: Equatable {
    static let maxRing: CGFloat = 108
    /// So weit reicht das Bild unter die runden Ecken des Blatts.
    static let overlap: CGFloat = 30
    /// Entfernungskreise in Metern.
    static let circles = [100.0, 200.0, 300.0]

    let size: CGSize
    let mid: CGPoint
    /// Halbmesser der Rose.
    let ring: CGFloat

    init(width: CGFloat, height: CGFloat, mid: CGFloat, ring: CGFloat) {
        size = CGSize(width: width, height: height)
        self.mid = CGPoint(x: width / 2, y: mid)
        self.ring = ring
    }

    /// Mittig zwischen Kopf und Blatt; auf kleinen iPhones schrumpft die Rose, statt unter das Blatt zu geraten.
    init(width: CGFloat, screen: CGFloat, headBottom: CGFloat, sheet: CGFloat) {
        let free = max(screen - sheet - headBottom, 0)
        // 30 für die Buchstaben außen am Kranz.
        let ring = min(max(free / 2 - 30, 72), Self.maxRing)
        self.init(width: width, height: max(screen - sheet + Self.overlap, headBottom + 2 * ring), mid: headBottom + max(free / 2, ring + 30), ring: ring)
    }

    /// Eine Abbildung für Kartenbild, Grenze, Kreise und Fahne; der Sitz liegt immer genau auf `mid`. 300 m reichen bis kurz vor die Rose.
    func map(around seat: Coord) -> RevierFit { RevierFit(around: seat, meters: 300, radius: ring * 0.78, mid: mid) }

    /// Die Zahlen an den Kreisen stehen schräg unten, wo weder Fahne noch Windzeiger liegen.
    static func labelBearing(_ wind: WindDir?) -> Double { wind == .se || wind == .nw ? 225 : 135 }
}
