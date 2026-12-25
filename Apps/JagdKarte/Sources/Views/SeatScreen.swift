import SwiftUI
import SwiftData
import PhotoCore

/// Ein Sitz (oder eine andere Einrichtung) allein auf der Karte: Rose mit den guten Winden, seine Geruchsfahne und darunter das Blatt mit
/// Urteil, Lichtende, Winddrehung und den Knöpfen. Nachbarn und Grenze bleiben ausgeblendet, damit nichts verwechselt wird.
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
    @AppStorage("map.rings") private var showRings = false
    /// Gemessene Höhe des Blatts: Die Rose steht mittig zwischen Kopf und Blatt.
    @State private var sheetHeight: CGFloat = 326

    private var kind: MapKind { MapKind(rawValue: kindRaw) ?? .standard }
    private var lineColor: Color { kind == .standard ? AppRecipe.ink : .white }
    private var big: Bool { typeSize.isAccessibilitySize }
    private var isSeat: Bool { seat.kind.isSeat }
    private var day: WindTimeline { timeline.starting(at: hour) }
    private var slot: WindSlot? { day.now }
    private var outlook: SeatOutlook { day.outlook(good: seat.goodWinds) }
    private var revier: Revier? { reviere.first { $0.id.uuidString == revierRaw } ?? reviere.first }
    /// Erste Stunde mit einer anderen Windrichtung: der weiße Zeiger an der Rose.
    private var turn: WindSlot? { isSeat ? day.turn : nil }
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
                                .overlay(alignment: .bottom) { credits.padding(.horizontal, 20).padding(.bottom, SeatFrame.overlap + 10) }
                            sheet.padding(.bottom, 40).jkSheet().padding(.top, -SeatFrame.overlap)
                        }
                    }
                    .background(AppRecipe.page)
                } else {
                    let frame = SeatFrame(width: g.size.width, screen: height, headBottom: top + 88, sheet: sheetHeight, foot: 30)
                    ZStack(alignment: .bottom) {
                        VStack(spacing: 0) {
                            picture(frame, fade: top + 112)
                            Spacer(minLength: 0)
                        }
                        credits.padding(.horizontal, 20).padding(.bottom, sheetHeight + 10)
                        sheet
                            .padding(.bottom, max(g.safeAreaInsets.bottom, 16))
                            .jkSheet()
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

    /// Kartenbild, Kreise, Fahne, Rose und Sitz rechnen alle mit derselben Abbildung (`SeatFrame.map`). Früher lag die Rose über einer
    /// laufenden Karte und fragte sie, wo der Sitz gerade steht; auf zwei Geräten stand er dadurch am falschen Ort.
    private func picture(_ frame: SeatFrame, fade: CGFloat) -> some View {
        let map = frame.map(around: seat.coord)
        return ZStack(alignment: .topLeading) {
            MapImage(fit: map, size: frame.size, kind: kind)
            Canvas { ctx, _ in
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

    /// Quellen von Karte und Wind auf der Karte, knapp über dem Blatt; in langen Sprachen untereinander.
    private var credits: some View {
        ViewThatFits(in: .horizontal) {
            HStack(alignment: .firstTextBaseline, spacing: 12) {
                MapCredit()
                Spacer(minLength: 0)
                weatherCredit
            }
            VStack(alignment: .leading, spacing: 4) {
                weatherCredit
                MapCredit()
            }
            .frame(maxWidth: .infinity, alignment: .leading)
        }
        .modifier(Halo())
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
                WindRing(good: seat.goodWinds, wind: slot?.direction, radius: frame.ring, labelSize: big ? 20 : 15, later: turn?.direction, notes: notes)
                    .modifier(Halo())
                SeatPin(fit: outlook.fit, radius: 19, markLeads: SeatPin.markLeads(slot?.direction))
            } else {
                Circle().fill(AppRecipe.page).overlay(Circle().strokeBorder(AppRecipe.ink, lineWidth: 3)).frame(width: 22, height: 22)
            }
        }
        .fixedSize()
        .allowsHitTesting(false)
    }

    /// „jetzt“ und „16 Uhr“ an den beiden Zeigern. Dreht der Wind nicht, gibt es nur einen und nichts zu erklären.
    private var notes: [WindDir: String] {
        guard let slot, let turn else { return [:] }
        return [slot.direction: slot.isNow ? T("sit.now") : SeatText.hour(slot.date), turn.direction: SeatText.hour(turn.date)]
    }

    private var head: some View {
        HStack(alignment: .top, spacing: 10) {
            VStack(alignment: .leading, spacing: 0) {
                Text(seat.name).jk(28, .semibold).foregroundStyle(AppRecipe.ink)
                    .lineLimit(big ? 2 : 1).minimumScaleFactor(0.7)
                    .frame(minHeight: 44)
                    .accessibilityAddTraits(.isHeader)
                Text(isSeat ? windLine : seat.kind.title).jk(17).foregroundStyle(AppRecipe.ink)
                    .fixedSize(horizontal: false, vertical: true)
            }
            Spacer(minLength: 0)
            moreMenu
            Button(action: close) { RoundIcon(symbol: "xmark") }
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
            if isSeat {
                FitLabel(fit: outlook.fit, text: outlook.fit == .unknown ? seat.kind.title : SeatText.headline(outlook), size: 24)
                    .accessibilityAddTraits(.isHeader)
            } else {
                Text(seat.kind.title).jk(24, .semibold).foregroundStyle(AppRecipe.ink)
            }
            Group {
                if let lightLine { lightLine.jk(17).padding(.top, 5) }
                if let line { Text(line).jk(17).foregroundStyle(AppRecipe.ink).padding(.top, 8) }
                if isSeat, !seat.goodWinds.isEmpty { legend.padding(.top, 10) }
                if let last { Text(last).jk(15).foregroundStyle(AppRecipe.muted).padding(.top, 8) }
            }
            .fixedSize(horizontal: false, vertical: true)
            buttons.padding(.top, 18)
        }
        .padding(.horizontal, 20)
        .padding(.top, 20)
        .frame(maxWidth: .infinity, alignment: .leading)
    }

    /// „16:59, noch 2 Std. 53 Min.“, nur wenn der Sitz bis dahin passt.
    private var lightLine: Text? {
        guard isSeat, outlook.fitsToTheEnd, let end = outlook.goodUntil else { return nil }
        let left = T("sit.remaining", end.timeIntervalSince(ScreenshotSupport.now).hoursMinutes)
        return Text(end.clock).fontWeight(.semibold).foregroundStyle(AppRecipe.ink) + Text(", " + left).foregroundStyle(AppRecipe.muted)
    }

    /// Kleiner Kranz wie oben: Was dort grün ist, passt.
    private var legend: some View {
        HStack(alignment: .center, spacing: 12) {
            WindRing(good: seat.goodWinds, wind: nil, radius: 10, width: 5, labels: .none)
            Text(T("seat.legend", orList(seat.goodWinds.map(\.title)))).jk(15).foregroundStyle(AppRecipe.ink)
        }
        .accessibilityElement(children: .combine)
    }

    private var line: String? {
        guard isSeat else { return seat.lastCheck.map { T("seat.checkedOn", $0.shortDay) } }
        return SeatText.advice(outlook, good: seat.goodWinds, wind: slot?.direction, turn: turn)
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
        } else {
            VStack(alignment: .leading, spacing: 10) {
                if let better { betterRow(better) }
                Text(T("map.press.title")).jk(15).foregroundStyle(AppRecipe.muted).accessibilityAddTraits(.isHeader)
                pair {
                    entryButton(.harvest, "scope")
                    entryButton(.sighting, "eye")
                }
            }
        }
    }

    private func entryButton(_ kind: EntryKind, _ symbol: String) -> some View {
        Button { onEntry(kind, seat.coord, seat.id) } label: {
            HStack(spacing: 9) {
                Image(systemName: symbol).accessibilityHidden(true)
                Text(kind.title)
            }
        }
        .buttonStyle(.jkQuiet)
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
    static let maxRing: CGFloat = 112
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
    /// `foot`: Platz für die Quellenzeile knapp über dem Blatt.
    init(width: CGFloat, screen: CGFloat, headBottom: CGFloat, sheet: CGFloat, foot: CGFloat = 0) {
        let free = max(screen - sheet - headBottom - foot, 0)
        // 30 für die Buchstaben außen am Kranz.
        let ring = min(max(free / 2 - 30, 72), Self.maxRing)
        self.init(width: width, height: max(screen - sheet + Self.overlap, headBottom + 2 * ring), mid: headBottom + max(free / 2, ring + 30), ring: ring)
    }

    /// Eine Abbildung für Kartenbild, Grenze, Kreise und Fahne; der Sitz liegt immer genau auf `mid`. 300 m reichen bis kurz vor die Rose.
    func map(around seat: Coord) -> RevierFit { RevierFit(around: seat, meters: 300, radius: ring * 0.78, mid: mid) }

    /// Die Zahlen an den Kreisen stehen schräg unten, wo weder Fahne noch Windzeiger liegen.
    static func labelBearing(_ wind: WindDir?) -> Double { wind == .se || wind == .nw ? 225 : 135 }
}
