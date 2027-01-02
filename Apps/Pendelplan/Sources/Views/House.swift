import SwiftUI
import PhotoCore

// Das Bild der App: Ein Haus ist ein ganzer Aufenthalt, seine Breite sind die Nächte (oder der Anteil in Euro).
// Jedes Fenster ist eine Nacht, das helle Fenster die heutige. Die Häuser tragen immer Information, nie nur Schmuck: eine
// ruhige Wand und eine Dachkante, kein Glanz, kein Verlauf.

/// Umriss eines Hauses: Satteldach = du, Pultdach (steigt nach rechts) = die andere Person.
struct HouseShape: Shape {
    let role: ParentRole
    var roof: CGFloat
    var inset: CGFloat = 0

    func path(in rect: CGRect) -> Path {
        let left = rect.minX + inset
        let right = max(rect.maxX - inset, left)
        let top = rect.minY + inset
        let eave = top + min(roof, max(rect.height - inset, 0))
        var path = Path()
        path.move(to: CGPoint(x: left, y: rect.maxY))
        path.addLine(to: CGPoint(x: left, y: eave))
        switch role {
        case .me:
            path.addLine(to: CGPoint(x: (left + right) / 2, y: top))
            path.addLine(to: CGPoint(x: right, y: eave))
        case .other:
            path.addLine(to: CGPoint(x: right, y: top))
        }
        path.addLine(to: CGPoint(x: right, y: rect.maxY))
        path.closeSubpath()
        return path
    }
}

/// Dachkante entlang des Dachs, senkrecht gemessen `thickness` dick. Sie steht links und rechts um `overhang` über, darf also
/// aus dem Rahmen des Hauses ragen.
struct RoofEdge: Shape {
    let role: ParentRole
    var roof: CGFloat
    var thickness: CGFloat
    var overhang: CGFloat

    func path(in rect: CGRect) -> Path {
        guard rect.width > 0 else { return Path() }
        let left = rect.minX - overhang
        let right = rect.maxX + overhang
        let slope = role == .me ? roof / (rect.width / 2) : roof / rect.width
        // Bei sehr schmalen Häusern hinge die Kante sonst tief über die Wand.
        let drop = min(overhang * slope, roof * 0.25)
        let low = rect.minY + roof + drop
        var path = Path()
        path.move(to: CGPoint(x: left, y: low))
        switch role {
        case .me:
            path.addLine(to: CGPoint(x: rect.midX, y: rect.minY))
            path.addLine(to: CGPoint(x: right, y: low))
            path.addLine(to: CGPoint(x: right, y: low + thickness))
            path.addLine(to: CGPoint(x: rect.midX, y: rect.minY + thickness))
        case .other:
            path.addLine(to: CGPoint(x: right, y: rect.minY - drop))
            path.addLine(to: CGPoint(x: right, y: rect.minY - drop + thickness))
        }
        path.addLine(to: CGPoint(x: left, y: low + thickness))
        path.closeSubpath()
        return path
    }
}

/// Wand mit Dachkante. `isPlanned`: nur gestrichelt = noch nicht vereinbart, noch leer oder nicht nötig.
struct HouseBody: View {
    /// Schein des hellen Fensters auf der eigenen Wand.
    struct Glow: Equatable {
        var center: CGPoint
        var radius: CGFloat
    }

    let role: ParentRole
    var roof: CGFloat
    var edge: CGFloat = 9
    var overhang: CGFloat = 5
    var glow: Glow?
    var isPlanned = false

    var body: some View {
        if isPlanned {
            HouseShape(role: role, roof: roof, inset: 1)
                .stroke(Style.home(role), style: StrokeStyle(lineWidth: 1.8, lineJoin: .round, dash: [5, 4]))
                .accessibilityHidden(true)
        } else {
            let shape = HouseShape(role: role, roof: roof)
            shape.fill(Style.home(role))
                .overlay { if let glow { shine(glow) } }
                .clipShape(shape)
                .overlay { RoofEdge(role: role, roof: roof, thickness: edge, overhang: overhang).fill(Style.roof(role)) }
                .accessibilityHidden(true)
        }
    }

    private func shine(_ glow: Glow) -> some View {
        let stops = [Gradient.Stop(color: Style.light.opacity(0.55), location: 0.2),
                     Gradient.Stop(color: Style.light.opacity(0), location: 1)]
        return Circle()
            .fill(RadialGradient(gradient: Gradient(stops: stops), center: .center, startRadius: 0, endRadius: glow.radius))
            .frame(width: glow.radius * 2, height: glow.radius * 2)
            .position(glow.center)
    }
}

/// Kleines Haus für Zeilen und Legenden.
struct HouseMark: View {
    let role: ParentRole
    var isPlanned: Bool
    @ScaledMetric(relativeTo: .body) private var side: CGFloat = 20

    init(_ role: ParentRole, isPlanned: Bool = false) {
        self.role = role
        self.isPlanned = isPlanned
    }

    var body: some View {
        HouseBody(role: role, roof: side * 0.4, edge: side * 0.14, overhang: 0, isPlanned: isPlanned)
            .frame(width: side, height: side * 0.94)
            .frame(width: side, height: side)
    }
}

/// Fenster einer Nacht, hell nur in der heutigen. `isPlain`: ohne Sprossen und Bank, für kleine Häuser.
struct NightWindow: View {
    let role: ParentRole
    let width: CGFloat
    let height: CGFloat
    var isLit = false
    var isPlain = false

    private var bar: CGFloat { max(1.4, width * 0.07) }

    var body: some View {
        let shape = RoundedRectangle(cornerRadius: 2, style: .continuous)
        shape.fill(isLit ? Style.light : Style.glass(role))
            .overlay {
                if isLit, width > 30, !isPlain { CurtainShape().fill(Style.curtain) }
            }
            .overlay {
                if !isPlain {
                    ZStack {
                        Rectangle().frame(width: bar)
                        Rectangle().frame(height: bar).offset(y: -height * 0.1)
                    }
                    .foregroundStyle(Style.frame(role))
                }
            }
            .clipShape(shape)
            .overlay { shape.stroke(Style.frame(role), lineWidth: bar * 1.25) }
            .overlay(alignment: .bottom) {
                if !isPlain {
                    Rectangle()
                        .fill(Style.frame(role))
                        .frame(width: width * 1.24, height: max(2.4, width * 0.08))
                        .offset(y: bar * 0.4 + max(2.4, width * 0.08))
                }
            }
            .frame(width: width, height: height)
            .accessibilityHidden(true)
    }
}

/// Zwei Vorhanghälften, oben breit, unten zur Seite gebunden.
private struct CurtainShape: Shape {
    func path(in rect: CGRect) -> Path {
        var path = Path()
        for side in [CGFloat(0), 1] {
            let direction: CGFloat = side == 0 ? 1 : -1
            let edge = side == 0 ? rect.minX : rect.maxX
            func point(_ x: CGFloat, _ y: CGFloat) -> CGPoint {
                CGPoint(x: edge + direction * x * rect.width, y: rect.minY + y * rect.height)
            }
            path.move(to: point(0, 0))
            path.addLine(to: point(0.36, 0))
            path.addCurve(to: point(0, 0.74), control1: point(0.36, 0.42), control2: point(0.26, 0.62))
            path.closeSubpath()
        }
        return path
    }
}

/// Gehweg, auf dem die Häuser stehen.
struct GroundLine: View {
    var body: some View {
        VStack(spacing: 0) {
            Rectangle().fill(Style.curb).frame(height: 1.5)
            Rectangle().fill(Style.walk)
        }
        .frame(height: Style.ground)
        .accessibilityHidden(true)
    }
}

/// Aussehen einer Straße. Höhen sind vom Gehweg aus gemessen.
struct StreetLook: Equatable {
    var height: CGFloat
    var roof: CGFloat
    var edge: CGFloat
    /// Lücke zwischen zwei Häusern.
    var gap: CGFloat = 12
    /// Rand der Wand neben dem ersten und letzten Fenster.
    var pad: CGFloat = 5
    var nameSize: CGFloat = 18
    /// Mitte des Namens über dem Gehweg.
    var nameCenter: CGFloat = 0
    var showsNames = true
    var showsWindows = true
    /// Fensterbreite als Anteil einer Nacht, höchstens `windowLimit`.
    var windowShare: CGFloat = 0.6
    var windowLimit: CGFloat = 48
    var windowHeight: CGFloat = 54
    /// Mitte der Fenster über dem Gehweg.
    var windowCenter: CGFloat = 62
    var isPlain = false
    /// Häuser bis zwei Nächte haben ein niedrigeres Dach, sonst wäre es sehr steil.
    var shortRoof: CGFloat?
    /// Höhe der Tage unter den Häusern.
    var days: CGFloat = DayRow.height

    /// Begrüßung: zwei gleich große Häuser.
    static let intro = StreetLook(height: 348, roof: 112, edge: 15, gap: 18, pad: 9, nameSize: 26, nameCenter: 207,
                                  windowShare: 0.56, windowLimit: 60, windowHeight: 104, windowCenter: 104)
    /// „Heute“: dieser und der nächste Aufenthalt.
    static let week = StreetLook(height: 228, roof: 70, edge: 11, nameSize: 22, nameCenter: 136)
    /// „Heute“ auf niedrigen Bildschirmen.
    static let compact = StreetLook(height: 164, roof: 50, edge: 9, nameSize: 20, nameCenter: 94, windowHeight: 40, windowCenter: 44)
    /// „Heute“ auf niedrigen Bildschirmen mit einer Tauschanfrage: zwei Zeilen zum Einpacken, Anfrage und Antwort passen darunter.
    static let low = StreetLook(height: 76, roof: 24, edge: 6, nameSize: 16, nameCenter: 43, windowLimit: 26, windowHeight: 20,
                                windowCenter: 19, days: DayRow.lowHeight)
    /// So viel höher wird `low`, wo unter der Straße sonst nur eine halbe Zeile Platz hätte.
    static let lowStretch: CGFloat = 32
    /// „Heute“ bei größter Schrift: flach, damit die erste Zeile zum Einpacken im Bild ist.
    static let large = StreetLook(height: 132, roof: 40, edge: 8, nameSize: 28, nameCenter: 66, windowHeight: 34, windowCenter: 28,
                                  isPlain: true)
    /// Unter den Terminen eines Briefs.
    static let letter = StreetLook(height: 152, roof: 48, edge: 9, nameSize: 18, nameCenter: 80, windowHeight: 38, windowCenter: 40,
                                   isPlain: true, shortRoof: 40)
    /// Wochenenden einer Anfrage, vorher und nachher.
    static let weekend = StreetLook(height: 92, roof: 28, edge: 7, gap: 6, pad: 4, nameSize: 15, nameCenter: 48, windowShare: 0.5,
                                    windowLimit: 26, windowHeight: 22, windowCenter: 20, isPlain: true, shortRoof: 22)
    /// Dasselbe über den Feldern beim Eintragen.
    static let weekendCompact = StreetLook(height: 54, roof: 18, edge: 5, gap: 5, pad: 4, nameSize: 14, nameCenter: 17,
                                           showsWindows: false, shortRoof: 15)
    /// Vorschau im Assistenten.
    static let preview = StreetLook(height: 62, roof: 21, edge: 5, gap: 6, nameSize: 15, nameCenter: 18, showsWindows: false)
    /// Zeile einer Vorlage im Assistenten.
    static let row = StreetLook(height: 22, roof: 8, edge: 2.5, gap: 3, showsNames: false, showsWindows: false)
    /// Straße der nächsten zwei Wochen auf „Ich“.
    static let fortnight = StreetLook(height: 74, roof: 25, edge: 5, gap: 8, pad: 3, showsNames: false, windowHeight: 18,
                                      windowCenter: 24, isPlain: true)

    /// Sichtbare Höhe zwischen Statusleiste und Hauptknopf; 0 = noch nicht gemessen.
    /// Mit einer Tauschanfrage auch auf höheren Bildschirmen flacher: So stehen ihre beiden Knöpfe noch über dem Hauptknopf.
    static func today(room: CGFloat, hasRequest: Bool = false) -> StreetLook {
        let enough: CGFloat = hasRequest ? 740 : 610
        if room <= 0 || room >= enough { return week }
        return hasRequest && room < 585 ? low : compact
    }

    /// Wo der Titel von „Heute“ etwas kleiner steht, damit er meist in eine Zeile passt und die Liste darunter Platz hat.
    static func hasSmallTitle(room: CGFloat, hasRequest: Bool) -> Bool {
        room > 0 && room < (hasRequest ? 640 : 560)
    }

    /// Dieselbe Straße höher, in denselben Verhältnissen.
    func taller(by extra: CGFloat) -> StreetLook {
        guard extra > 0, height > 0 else { return self }
        let factor: CGFloat = (height + extra) / height
        var look = self
        look.height = height + extra
        look.roof = roof * factor
        look.nameCenter = nameCenter * factor
        look.nameSize = min(nameSize * factor, nameSize + 3)
        look.windowHeight = windowHeight * factor
        look.windowCenter = windowCenter * factor
        return look
    }

    func roof(nights: Int) -> CGFloat { nights <= 2 ? shortRoof ?? roof : roof }
    /// Höhe eines Hauses mit so vielen Nächten.
    func height(nights: Int) -> CGFloat { height - roof + roof(nights: nights) }
}

/// Wo die Häuser stehen und wo die Mitte jeder Nacht liegt. Zwischen zwei Häusern ist eine Lücke; die Fenster verteilen sich
/// gleichmäßig auf ihre Wand, und die Tage darunter stehen genau unter ihrem Fenster.
struct StreetLayout: Equatable {
    struct House: Equatable, Identifiable {
        /// Erste Nacht.
        let id: Int
        let role: ParentRole
        let nights: Int
        let x: CGFloat
        let width: CGFloat
    }

    private(set) var houses: [House] = []
    /// Mitte jeder Nacht.
    private(set) var centers: [CGFloat] = []
    /// Breite einer Nacht ohne Lücken.
    let night: CGFloat

    init(runs: [RangeBand.Run], width: CGFloat, look: StreetLook) {
        let nights = runs.reduce(0) { $0 + $1.count }
        let gaps = look.gap * CGFloat(max(runs.count - 1, 0))
        night = max((width - gaps) / CGFloat(max(nights, 1)), 0)
        var x: CGFloat = 0
        for run in runs {
            let wide = night * CGFloat(run.count)
            let pad = min(look.pad, wide * 0.1)
            let step = (wide - 2 * pad) / CGFloat(max(run.count, 1))
            if let role = run.role {
                houses.append(House(id: centers.count, role: role, nights: run.count, x: x, width: wide))
            }
            for index in 0..<run.count { centers.append(x + pad + step * (CGFloat(index) + 0.5)) }
            x += wide + look.gap
        }
    }

    /// Höhe der Dachlinie über dem Gehweg in der Mitte einer Nacht; nil ohne Haus.
    func roofLine(at night: Int, look: StreetLook) -> CGFloat? {
        guard centers.indices.contains(night),
              let house = houses.first(where: { night >= $0.id && night < $0.id + $0.nights }), house.width > 0 else { return nil }
        let part = (centers[night] - house.x) / house.width
        let rise = house.role == .me ? 1 - abs(part - 0.5) * 2 : part
        return look.height - look.roof + look.roof(nights: house.nights) * rise
    }
}

/// Straße: ein Haus je Aufenthalt, so breit wie seine Nächte. Tage ohne Plan bleiben leer.
struct Street: View {
    let layout: StreetLayout
    let look: StreetLook
    var names = ParentNames(me: "", other: "")
    /// Nacht, in der das Licht brennt.
    var lit: Int?

    var body: some View {
        ZStack(alignment: .bottomLeading) {
            Color.clear
            ForEach(layout.houses) { house in
                body(of: house).offset(x: house.x)
            }
        }
        .frame(height: look.height)
        .accessibilityHidden(true)
    }

    private func body(of house: StreetLayout.House) -> some View {
        let height = look.height(nights: house.nights)
        return HouseBody(role: house.role, roof: look.roof(nights: house.nights), edge: look.edge, overhang: min(6, look.gap / 2 - 1),
                         glow: glow(house, height: height))
            .overlay {
                if look.showsNames { name(house).position(x: house.width / 2, y: height - look.nameCenter) }
            }
            .overlay {
                if look.showsWindows { windows(house, y: height - look.windowCenter) }
            }
            .frame(width: house.width, height: height)
    }

    private func isLit(_ house: StreetLayout.House) -> Bool {
        lit.map { $0 >= house.id && $0 < house.id + house.nights } ?? false
    }

    private func glow(_ house: StreetLayout.House, height: CGFloat) -> HouseBody.Glow? {
        guard let lit, look.showsWindows, isLit(house) else { return nil }
        let center = CGPoint(x: layout.centers[lit] - house.x, y: height - look.windowCenter)
        return HouseBody.Glow(center: center, radius: look.windowHeight * 1.15)
    }

    private func name(_ house: StreetLayout.House) -> some View {
        Text(Self.label(names(house.role), width: house.width, size: look.nameSize))
            .font(.system(size: look.nameSize, weight: .semibold))
            .foregroundStyle(Style.onHome(house.role))
            .lineLimit(1)
            .fixedSize()
    }

    private func windows(_ house: StreetLayout.House, y: CGFloat) -> some View {
        let width = min(layout.night * look.windowShare, look.windowLimit)
        return ZStack {
            ForEach(0..<house.nights, id: \.self) { index in
                let night = house.id + index
                NightWindow(role: house.role, width: width, height: look.windowHeight, isLit: night == lit, isPlain: look.isPlain)
                    .position(x: layout.centers[night] - house.x, y: y)
            }
        }
    }

    /// Name auf dem Haus; passt er nicht, der Anfangsbuchstabe.
    nonisolated static func label(_ name: String, width: CGFloat, size: CGFloat = 17) -> String {
        let needed = CGFloat(name.count) * size * 0.56 + 18
        if width >= needed { return name }
        return name.first.map { String($0).uppercased() } ?? ""
    }
}

/// Straße, die ihre Breite füllt.
struct FittedStreet: View {
    let runs: [RangeBand.Run]
    var look = StreetLook.week
    var names = ParentNames(me: "", other: "")
    var lit: Int?

    var body: some View {
        GeometryReader { proxy in
            Street(layout: StreetLayout(runs: runs, width: proxy.size.width, look: look), look: look, names: names, lit: lit)
        }
        .frame(height: look.height)
    }
}

/// Zusammenhängende Nächte beim selben Elternteil.
enum RangeBand {
    struct Run: Hashable {
        /// nil = Tage vor dem ersten Plan.
        let role: ParentRole?
        let count: Int
    }

    static func runs(_ calculator: PlanCalculator, _ range: DayRange) -> [Run] {
        runs(range.days.map { day -> ParentRole? in day < calculator.firstDay ? nil : calculator.caretaker(on: day) })
    }

    /// Aus der Person je Nacht; nil = noch kein Plan.
    static func runs(_ roles: [ParentRole?]) -> [Run] {
        var result: [Run] = []
        for role in roles {
            if let last = result.last, last.role == role {
                result[result.count - 1] = Run(role: role, count: last.count + 1)
            } else {
                result.append(Run(role: role, count: 1))
            }
        }
        return result
    }

    /// Aus einem Muster (`true` = du).
    static func runs(_ pattern: [Bool]) -> [Run] {
        var result: [Run] = []
        for isMe in pattern {
            let role: ParentRole = isMe ? .me : .other
            if let last = result.last, last.role == role {
                result[result.count - 1] = Run(role: role, count: last.count + 1)
            } else {
                result.append(Run(role: role, count: 1))
            }
        }
        return result
    }

    /// Der ganze Aufenthalt, zu dem dieser Tag gehört. Länger als `limit` Nächte: nur dieser Tag.
    static func stay(_ calculator: PlanCalculator, around day: CivilDay, limit: Int = 31) -> DayRange {
        let role = calculator.caretaker(on: day)
        var start = day
        var end = day
        while start > calculator.firstDay, calculator.caretaker(on: start.adding(days: -1)) == role {
            start = start.adding(days: -1)
            if start.days(until: end) >= limit { return DayRange(day, day) }
        }
        while calculator.caretaker(on: end.adding(days: 1)) == role {
            end = end.adding(days: 1)
            if start.days(until: end) >= limit { return DayRange(day, day) }
        }
        return DayRange(start, end)
    }
}

/// Wo Licht brennt: in der Nacht, die heute beginnt, immer nur dort. Am Wechseltag also schon im neuen Zuhause; wo die Kinder bis
/// zur Übergabe sind, sagt der Satz darüber. nil vor dem ersten Plan.
enum LitNight {
    static func day(_ calculator: PlanCalculator, today: CivilDay) -> CivilDay? {
        today >= calculator.firstDay ? today : nil
    }
}

/// Seiten der Straße auf „Heute“: je zwei ganze Aufenthalte, zuerst der laufende und der nächste. Zusammen mehr als 14 Nächte
/// wären zu schmal: Dann sind es höchstens 14, auf der ersten Seite ab heute.
enum StayPages {
    static let limit = 14

    static func make(_ calculator: PlanCalculator, today: CivilDay, count: Int) -> [DayRange] {
        var result: [DayRange] = []
        var first = max(today, calculator.firstDay)
        for index in 0..<count {
            let current = RangeBand.stay(calculator, around: first, limit: 60)
            let next = RangeBand.stay(calculator, around: current.end.adding(days: 1), limit: 60)
            // Auf späteren Seiten beginnt ein angeschnittener Aufenthalt dort, wo die vorige Seite endet.
            let start = index == 0 ? current.start : first
            var range = DayRange(start, next.end)
            if range.count > limit { range = DayRange(first, min(next.end, first.adding(days: limit - 1))) }
            result.append(range)
            first = range.end.adding(days: 1)
        }
        return result
    }
}

/// Straße auf „Heute“: dieser und der nächste Aufenthalt, jedes Fenster eine Nacht, darunter die Tage. Seitlich wischen blättert um
/// zwei Aufenthalte, Antippen öffnet den Tag. Bei Bedienungshilfen-Schrift steht nur der heutige Tag darunter.
struct StayStreet: View {
    let calculator: PlanCalculator
    let today: CivilDay
    let names: ParentNames
    let look: StreetLook
    let onPick: (CivilDay) -> Void
    @State private var page: Int? = 0

    var body: some View {
        let pages = StayPages.make(calculator, today: today, count: 12)
        ScrollView(.horizontal) {
            HStack(alignment: .top, spacing: 0) {
                ForEach(pages.indices, id: \.self) { index in
                    StayPage(calculator: calculator, range: pages[index], today: today, names: names, look: look, onPick: onPick)
                        .containerRelativeFrame(.horizontal)
                        .accessibilityHidden(index != (page ?? 0))
                }
            }
            .scrollTargetLayout()
        }
        .scrollTargetBehavior(.paging)
        .scrollPosition(id: $page)
        .scrollIndicators(.hidden)
        // Die Dachkante ragt ein Stück über die Straße hinaus.
        .scrollClipDisabled()
    }
}

/// Die Straße auf niedrigen Bildschirmen: Ihre Häuser wachsen in die Luft, die eine `FoldColumn` sonst über ihr ließe.
struct StretchingStayStreet: View {
    let calculator: PlanCalculator
    let today: CivilDay
    let names: ParentNames
    let look: StreetLook
    let most: CGFloat
    let onPick: (CivilDay) -> Void

    var body: some View {
        let least: CGFloat = look.height + Style.ground + look.days
        GeometryReader { proxy in
            StayStreet(calculator: calculator, today: today, names: names, look: look.taller(by: proxy.size.height - least), onPick: onPick)
        }
        .frame(minHeight: least, idealHeight: least, maxHeight: least + most)
    }
}

/// Eine Seite der Straße.
private struct StayPage: View {
    @Environment(\.dynamicTypeSize) private var typeSize
    let calculator: PlanCalculator
    let range: DayRange
    let today: CivilDay
    let names: ParentNames
    let look: StreetLook
    let onPick: (CivilDay) -> Void

    private var large: Bool { typeSize.isAccessibilitySize }
    private var lit: Int? {
        LitNight.day(calculator, today: today).flatMap { range.contains($0) ? range.start.days(until: $0) : nil }
    }

    var body: some View {
        let labels = large ? CGFloat(54) : look.days
        ZStack(alignment: .top) {
            GroundLine().padding(.top, look.height)
            GeometryReader { proxy in content(width: proxy.size.width, labels: labels) }
                .padding(.horizontal, Style.gutter)
        }
        .frame(height: look.height + Style.ground + labels)
    }

    private func content(width: CGFloat, labels: CGFloat) -> some View {
        let layout = StreetLayout(runs: RangeBand.runs(calculator, range), width: width, look: look)
        let days = range.days
        return ZStack(alignment: .topLeading) {
            Street(layout: layout, look: look, names: names, lit: lit)
            Group {
                if large { single(layout, days: days, width: width) } else {
                    DayRow(days: days, layout: layout, strong: lit.map { [days[$0]] } ?? [], height: look.days, showsHomes: true)
                }
            }
            .padding(.top, look.height + Style.ground)
            ForEach(days.indices, id: \.self) { index in
                dayButton(days[index])
                    .frame(width: layout.night, height: look.height + Style.ground + labels)
                    .position(x: layout.centers[index], y: (look.height + Style.ground + labels) / 2)
            }
        }
    }

    /// „Di 9“ unter dem hellen Fenster, auf späteren Seiten der erste Tag.
    private func single(_ layout: StreetLayout, days: [CivilDay], width: CGFloat) -> some View {
        let index = lit ?? 0
        return Text(Fmt.weekdayShort(days[index]) + "\u{00A0}\(days[index].day)")
            .font(.system(size: 34, weight: .semibold))
            .foregroundStyle(Style.ink)
            .fixedSize()
            .position(x: min(max(layout.centers[index], 56), width - 56), y: 29)
            .frame(height: 54)
            .accessibilityHidden(true)
    }

    private func dayButton(_ day: CivilDay) -> some View {
        Button {
            Haptics.tick()
            onPick(day)
        } label: {
            Color.clear.contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .accessibilityLabel(spoken(day))
    }

    /// „Mittwoch, 10. März, heute, bei Jana, Übergabe um 16:30“
    private func spoken(_ day: CivilDay) -> String {
        var parts = [Fmt.dayLong(day)]
        if day == today { parts.append(T("today.word")) }
        if day >= calculator.firstDay {
            parts.append(calculator.caretaker(on: day) == .me ? T("at.you") : T("at.other", names.other))
        }
        if let change = calculator.changeovers(in: DayRange(day, day)).first {
            parts.append(T("plan.handover", Fmt.time(change.minutes)))
        }
        return parts.joined(separator: ", ")
    }
}

/// Wochentag und Zahl genau unter jeder Nacht. `strong` = fett (heute), `marked` = schwarzer Kreis (Termin), `asked` = gestrichelt
/// umrandet wie im Kalender (Tausch angefragt). `showsHomes` = ein Band in der Farbe des Hauses darüber fasst dessen Tage zusammen.
struct DayRow: View {
    static let height: CGFloat = 62
    /// Auf niedrigen Bildschirmen.
    static let lowHeight: CGFloat = 54
    let days: [CivilDay]
    let layout: StreetLayout
    var strong: [CivilDay] = []
    var marked: [CivilDay] = []
    var asked: [CivilDay] = []
    var height: CGFloat = DayRow.height
    var showsHomes = false

    /// Die Schrift ist 48 pt hoch und steht etwas näher am unteren Rand.
    private var middle: CGFloat { min(height / 2 + 4, height - 26) }

    var body: some View {
        ZStack(alignment: .topLeading) {
            Color.clear
            if showsHomes {
                ForEach(layout.houses) { house in
                    UnevenRoundedRectangle(bottomLeadingRadius: 10, bottomTrailingRadius: 10, style: .continuous)
                        .fill(Style.yard(house.role))
                        .frame(width: house.width, height: height)
                        .offset(x: house.x)
                }
            }
            ForEach(days.indices, id: \.self) { index in
                label(days[index])
                    .frame(width: layout.night + 4)
                    .position(x: layout.centers[index], y: middle)
            }
        }
        .frame(height: height)
        .dynamicTypeSize(...DynamicTypeSize.xLarge)
        .accessibilityHidden(true)
    }

    private func label(_ day: CivilDay) -> some View {
        let isMarked = marked.contains(day)
        let isAsked = asked.contains(day)
        let isStrong = isMarked || isAsked || strong.contains(day)
        return VStack(spacing: 0) {
            Text(Fmt.weekdayShort(day))
                .font(Style.text(.footnote, weight: isStrong ? .semibold : .regular))
                .foregroundStyle(isStrong ? Style.ink : Style.mute)
            Text(verbatim: "\(day.day)")
                .font(Style.number(.body, weight: isStrong ? .semibold : .regular))
                .foregroundStyle(isMarked ? Style.onInk : isStrong ? Style.ink : Style.mute)
                .frame(height: 30)
                .background { if isMarked { Circle().fill(Style.ink).frame(width: 30, height: 30) } }
                .overlay { if isAsked { AskedFrame().frame(width: 30, height: 30) } }
        }
        .lineLimit(1)
        .minimumScaleFactor(0.6)
    }
}

/// Gestrichelter Rahmen: Für diesen Tag ist ein Tausch angefragt.
struct AskedFrame: View {
    var color: Color = Style.ink
    var scale: CGFloat = 1

    var body: some View {
        RoundedRectangle(cornerRadius: 4, style: .continuous)
            .strokeBorder(color, style: StrokeStyle(lineWidth: 1.8 * scale, dash: [4 * scale, 3 * scale]))
            .accessibilityHidden(true)
    }
}

/// Das Haus eines Tages in voller Breite: bei wem, bis wann, und darunter ein Fenster für jede Nacht des Aufenthalts, wie im
/// Kalender. Licht brennt in der heutigen Nacht.
struct StayHouse: View {
    @Environment(DataStore.self) private var store
    @Environment(\.dynamicTypeSize) private var typeSize
    let calculator: PlanCalculator
    let day: CivilDay
    /// Nur eine Zeile mit kleinem Haus.
    var isRow = false

    private var isToday: Bool { day == store.today }
    private var role: ParentRole { calculator.caretaker(on: day) }
    private var next: Changeover? { calculator.nextChangeover(after: day, nowMinutes: isToday ? store.nowMinutes : nil) }

    private var title: String { isToday ? T("children.tonight", store.place(role)) : Fmt.capitalized(store.place(role)) }

    private var detail: String? {
        guard let next else { return nil }
        let time = Fmt.time(next.minutes)
        switch day.days(until: next.day) {
        case 0: return isToday ? T("plan.handover", time) : T("today.day.change", time, store.place(next.from))
        case 1 where isToday: return T("children.from.tomorrow", time, store.place(next.to))
        default: return T("children.from.day", Fmt.dayShort(next.day), time, store.place(next.to))
        }
    }

    var body: some View {
        if isRow {
            RowFace(text: title, detail: detail, mark: HouseMark(role), showsArrow: false)
                .rowRule()
                .accessibilityElement(children: .combine)
        } else {
            house
        }
    }

    private var house: some View {
        let large = typeSize.isAccessibilitySize
        return VStack(alignment: .leading, spacing: 0) {
            HouseBody(role: role, roof: 36)
                .frame(height: large ? 100 : 146)
                .overlay(alignment: .bottomLeading) {
                    VStack(alignment: .leading, spacing: 10) {
                        if !large { words.foregroundStyle(Style.onHome(role)) }
                        windows
                    }
                    .padding(.horizontal, 20)
                    .padding(.bottom, 14)
                }
            GroundLine().padding(.horizontal, -Style.gutter)
            if large { words.foregroundStyle(Style.ink).padding(.top, 14) }
        }
        .accessibilityElement(children: .ignore)
        .accessibilityLabel([title, detail].compactMap { $0 }.joined(separator: ", "))
    }

    private var words: some View {
        let large = typeSize.isAccessibilitySize
        return VStack(alignment: .leading, spacing: 2) {
            Text(title).font(Style.text(.body, weight: .semibold))
            if let detail { Text(detail).font(Style.text(.subheadline)) }
        }
        .lineLimit(large ? nil : 1)
        .minimumScaleFactor(large ? 1 : 0.7)
        .dynamicTypeSize(...(large ? Style.largestType : DynamicTypeSize.xLarge))
        .fixedSize(horizontal: false, vertical: large)
    }

    private var windows: some View {
        let stay = RangeBand.stay(calculator, around: day)
        let lit = LitNight.day(calculator, today: store.today)
        let width = Self.windowWidth(nights: stay.count)
        return HStack(spacing: width / 3) {
            ForEach(stay.days) { night in
                NightWindow(role: role, width: width, height: width * 1.3, isLit: night == lit, isPlain: true)
            }
        }
    }

    /// Bis acht Nächte 24 pt breit; bei langen Aufenthalten schmaler, damit jede Nacht ihr Fenster behält.
    nonisolated static func windowWidth(nights: Int, room: CGFloat = 270) -> CGFloat {
        min(24, room / CGFloat(max(nights, 1)) * 0.75)
    }
}

/// Zwei Häuser, zusammen volle Breite; jede Breite ist der Anteil (Euro oder Nächte). Ohne Anteile gestrichelt.
/// Bei Bedienungshilfen-Schrift stehen die Beträge als Zeilen darunter.
struct ShareHouses: View {
    struct Side {
        /// Maß für die Breite: Cent oder Nächte.
        var weight: Int
        /// „Dein Anteil“
        var label: String
        /// „101,95 €“
        var value: String
    }

    @Environment(\.dynamicTypeSize) private var typeSize
    let me: Side
    let other: Side
    var height: CGFloat = 150
    var roof: CGFloat = 46
    /// Größe der Beträge.
    var valueStyle = Font.TextStyle.title2
    /// Reicht der Gehweg über den Seitenrand hinaus?
    var isFullWidth = true

    static let gap: CGFloat = 12

    /// Breite des linken Hauses. Kein Haus wird schmaler als 96 pt, damit sein Betrag lesbar bleibt.
    nonisolated static func leftWidth(total: CGFloat, me: Int, other: Int, smallest: CGFloat = 96, gap: CGFloat = 12) -> CGFloat {
        let room = max(total - gap, 0)
        guard me + other > 0 else { return room / 2 }
        let share = room * CGFloat(max(me, 0)) / CGFloat(max(me, 0) + max(other, 0))
        let least = min(smallest, room / 2)
        return min(max(share, least), room - least)
    }

    private var isEmpty: Bool { me.weight + other.weight <= 0 }

    var body: some View {
        let large = typeSize.isAccessibilitySize
        VStack(alignment: .leading, spacing: 0) {
            GeometryReader { proxy in
                let left = Self.leftWidth(total: proxy.size.width, me: me.weight, other: other.weight)
                HStack(spacing: Self.gap) {
                    house(.me, me, showsText: !large).frame(width: left)
                    house(.other, other, showsText: !large)
                }
            }
            .frame(height: large ? height * 0.66 : height)
            GroundLine().padding(.horizontal, isFullWidth ? -Style.gutter : 0)
            if large {
                VStack(alignment: .leading, spacing: 10) {
                    row(.me, me)
                    row(.other, other)
                }
                .padding(.top, 14)
            }
        }
        .accessibilityElement(children: .ignore)
        .accessibilityLabel("\(me.label): \(me.value), \(other.label): \(other.value)")
    }

    private func house(_ role: ParentRole, _ side: Side, showsText: Bool) -> some View {
        HouseBody(role: role, roof: showsText ? roof : roof * 0.66, isPlanned: isEmpty)
            .overlay(alignment: .top) {
                if showsText { words(role, side) }
            }
    }

    private func words(_ role: ParentRole, _ side: Side) -> some View {
        VStack(spacing: 2) {
            Text(side.label).font(Style.text(.subheadline, weight: .medium))
            Text(side.value).font(Style.number(valueStyle, weight: .semibold))
        }
        .foregroundStyle(isEmpty ? Style.ink : Style.onHome(role))
        .lineLimit(1)
        .minimumScaleFactor(0.55)
        .dynamicTypeSize(...DynamicTypeSize.xLarge)
        .padding(.horizontal, 8)
        .frame(height: height - roof - 6)
        .padding(.top, roof)
    }

    private func row(_ role: ParentRole, _ side: Side) -> some View {
        HStack(alignment: .firstTextBaseline, spacing: 12) {
            HouseMark(role, isPlanned: isEmpty)
            VStack(alignment: .leading, spacing: 0) {
                Text(side.label).font(Style.text(.body))
                Text(side.value).font(Style.number(.body, weight: .semibold)).lineLimit(1).minimumScaleFactor(0.6)
            }
        }
        .foregroundStyle(Style.ink)
    }
}

extension ShareHouses {
    /// Nächte je Zuhause.
    init(share: CareShare, names: ParentNames, height: CGFloat = 92, roof: CGFloat = 28, isFullWidth: Bool = true) {
        self.init(me: Side(weight: share.me, label: names.me, value: TN("count.nights", share.me)),
                  other: Side(weight: share.other, label: names.other, value: TN("count.nights", share.other)),
                  height: height, roof: roof, isFullWidth: isFullWidth)
    }
}

/// Leere Seite: zwei gestrichelte Häuser ohne Licht, „Du“ und „?“ oder der schon bekannte Name.
struct EmptyHouses: View {
    var height: CGFloat = 230
    var otherName = "?"

    var body: some View {
        VStack(spacing: 0) {
            HStack(spacing: 12) {
                house(.me, T("bar.me"))
                house(.other, otherName)
            }
            .frame(height: height)
            .padding(.horizontal, Style.gutter)
            GroundLine()
        }
        .accessibilityHidden(true)
    }

    private func house(_ role: ParentRole, _ name: String) -> some View {
        let dash = StrokeStyle(lineWidth: 1.8, dash: [5, 4])
        return HouseBody(role: role, roof: height * 0.35, isPlanned: true)
            .overlay(alignment: .top) {
                VStack(spacing: 10) {
                    Text(name).font(.system(size: 20, weight: .semibold)).foregroundStyle(Style.ink)
                        .lineLimit(1).minimumScaleFactor(0.6).padding(.horizontal, 10)
                    RoundedRectangle(cornerRadius: 7, style: .continuous)
                        .stroke(Style.home(role), style: dash)
                        .frame(width: height * 0.19, height: height * 0.245)
                }
                .padding(.top, height * 0.44)
            }
    }
}

/// Beispielstraße für Begrüßung und Sperrbild. Ohne `lit` bleiben alle Fenster dunkel.
struct SampleStreet: View {
    var lit: Int?
    var names = ParentNames(me: "", other: "")
    var look = StreetLook.intro

    private static let runs = [RangeBand.Run(role: .me, count: 2), RangeBand.Run(role: .other, count: 2)]

    var body: some View {
        VStack(spacing: 0) {
            FittedStreet(runs: Self.runs, look: look, names: names, lit: lit)
                .padding(.horizontal, Style.gutter)
            GroundLine()
        }
        .accessibilityHidden(true)
    }
}
