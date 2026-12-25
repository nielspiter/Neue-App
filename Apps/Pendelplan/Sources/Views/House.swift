import SwiftUI
import PhotoCore

// Das Bild der App: Ein Haus ist ein Aufenthalt, seine Breite sind die Nächte (oder der Anteil in Euro).
// Das Licht zeigt, wo die Kinder gerade sind. Die Häuser tragen immer Information, nie nur Schmuck.

/// Umriss eines Hauses: Satteldach = du, Pultdach (steigt nach rechts) = die andere Person.
/// `inset` lässt links, rechts und oben Platz für den runden Strich; unten steht das Haus auf der Bodenlinie.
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

/// Hauskörper mit gerundeten Ecken. `isPlanned`: nur gestrichelt = noch nicht vereinbart, noch leer oder nicht nötig.
struct HouseBody: View {
    let role: ParentRole
    var roof: CGFloat
    /// Strichbreite, die die Ecken rundet (6 = Radius 3).
    var corner: CGFloat = 6
    var fill: Color?
    var isPlanned = false

    var body: some View {
        let color = fill ?? Style.home(role)
        if isPlanned {
            HouseShape(role: role, roof: roof, inset: 1)
                .stroke(color, style: StrokeStyle(lineWidth: 1.8, lineJoin: .round, dash: [5, 4]))
                .accessibilityHidden(true)
        } else {
            let shape = HouseShape(role: role, roof: roof, inset: corner / 2)
            shape.fill(color)
                .overlay(shape.stroke(color, style: StrokeStyle(lineWidth: corner, lineJoin: .round)))
                .clipped()
                .accessibilityHidden(true)
        }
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
        HouseBody(role: role, roof: side * 0.4, corner: 3, isPlanned: isPlanned)
            .frame(width: side, height: side)
    }
}

/// Fenster einer Nacht. Hell mit Fensterkreuz und Schein nur dort, wo die Kinder gerade sind.
struct NightWindow: View {
    let role: ParentRole
    let width: CGFloat
    var isLit = false

    var body: some View {
        let height = width * 1.3
        let bar = max(1.2, width * 0.075)
        RoundedRectangle(cornerRadius: width * 0.14, style: .continuous)
            .fill(isLit ? Style.light : Style.window)
            .overlay {
                if isLit {
                    ZStack {
                        Rectangle().frame(width: bar)
                        Rectangle().frame(height: bar).offset(y: -height * 0.08)
                    }
                    .foregroundStyle(Style.home(role))
                }
            }
            .frame(width: width, height: height)
            .background {
                if isLit { glow }
            }
            .accessibilityHidden(true)
    }

    /// Klingt innerhalb der eigenen Spalte aus (Fenster höchstens 46 % einer Nacht), nie abgeschnitten an der Hauskante.
    private var glow: some View {
        let stops = [Gradient.Stop(color: Style.light.opacity(0.7), location: 0.4),
                     Gradient.Stop(color: Style.light.opacity(0), location: 1)]
        return Circle()
            .fill(RadialGradient(gradient: Gradient(stops: stops), center: .center, startRadius: 0, endRadius: width))
            .frame(width: width * 2, height: width * 2)
    }
}

/// Bodenlinie, auf der die Häuser stehen.
struct GroundLine: View {
    var body: some View {
        Rectangle().fill(Style.ink).frame(height: Style.ground).accessibilityHidden(true)
    }
}

/// Aussehen einer Straße.
struct StreetLook {
    var height: CGFloat = 192
    var roof: CGFloat = 60
    var gap: CGFloat = 4
    var corner: CGFloat = 6
    /// Schriftgröße der Namen auf den Häusern.
    var nameSize: CGFloat = 18
    var showsNames = true
    var showsWindows = true
    /// Name links statt mittig: Auf der schiebbaren Straße ragt das nächste Haus über den Rand, sein Name bleibt so ganz.
    var leadsName = false
    /// Fensterbreite; nil = 46 % einer Nacht.
    var window: CGFloat?
    /// Mitte der Fenster als Anteil der Höhe.
    var windowCenter: CGFloat = 0.74

    /// „Heute“: volle Straße der Woche.
    static let week = StreetLook()

    /// Straße auf „Heute“ in anderer Höhe, gleiche Form.
    static func fitted(height: CGFloat) -> StreetLook { StreetLook(height: height, roof: (height * 0.3125).rounded()) }

    /// Höhe der Straße auf „Heute“: so viel, dass alles darunter noch auf den Bildschirm passt (`room` = sichtbare Höhe,
    /// `rest` = alles außer der Straße). Geht es auch flach nicht auf, rollt die Seite.
    static func weekHeight(room: CGFloat, rest: CGFloat) -> CGFloat {
        guard room > 0, rest > 0 else { return week.height }
        return min(max((room - rest).rounded(.down), 128), week.height)
    }

    /// „Heute“ bei größter Schrift.
    static let large = StreetLook(height: 150, roof: 46, nameSize: 28, leadsName: true, window: 34, windowCenter: 0.76)
    /// Vorschau im Assistenten.
    static let preview = StreetLook(height: 62, roof: 21, corner: 4, nameSize: 15, showsWindows: false)
    /// Zeile einer Vorlage im Assistenten.
    static let row = StreetLook(height: 22, roof: 8, gap: 2, corner: 2, showsNames: false, showsWindows: false)
    /// Straße der nächsten zwei Wochen auf „Ich“.
    static let fortnight = StreetLook(height: 74, roof: 25, gap: 3, corner: 4, showsNames: false, window: 11, windowCenter: 0.68)
}

/// Straße: ein Haus je Aufenthalt, so breit wie seine Nächte. Tage ohne Plan bleiben leer.
struct Street: View {
    let runs: [RangeBand.Run]
    /// Breite einer Nacht.
    let column: CGFloat
    var look = StreetLook.week
    var names = ParentNames(me: "", other: "")
    /// Nacht (Spalte), in der das Licht brennt.
    var lit: Int?

    private struct Stay: Identifiable {
        /// Erste Spalte des Aufenthalts.
        let id: Int
        let role: ParentRole
        let nights: Int
    }

    private var stays: [Stay] {
        var result: [Stay] = []
        var column = 0
        for run in runs {
            if let role = run.role { result.append(Stay(id: column, role: role, nights: run.count)) }
            column += run.count
        }
        return result
    }

    private var nights: Int { runs.reduce(0) { $0 + $1.count } }

    var body: some View {
        ZStack(alignment: .topLeading) {
            ForEach(stays) { stay in
                house(stay).offset(x: column * CGFloat(stay.id))
            }
        }
        .frame(width: column * CGFloat(nights), height: look.height, alignment: .topLeading)
        .accessibilityHidden(true)
    }

    private func house(_ stay: Stay) -> some View {
        let width = column * CGFloat(stay.nights)
        return HouseBody(role: stay.role, roof: look.roof, corner: look.corner)
            .padding(.horizontal, min(look.gap / 2, width / 4))
            .frame(width: width, height: look.height)
            .overlay(alignment: look.leadsName ? .topLeading : .top) {
                if look.showsNames { name(stay.role, width: width).padding(.leading, look.leadsName ? 16 : 0) }
            }
            .overlay(alignment: .topLeading) {
                if look.showsWindows { windows(stay) }
            }
    }

    private func name(_ role: ParentRole, width: CGFloat) -> some View {
        Text(Self.label(names(role), width: width, size: look.nameSize))
            .font(.system(size: look.nameSize, weight: .semibold))
            .foregroundStyle(Style.onHome(role))
            .lineLimit(1)
            .fixedSize()
            .padding(.top, look.roof - look.nameSize * 0.05)
    }

    private func windows(_ stay: Stay) -> some View {
        let width = look.window ?? column * 0.46
        return ZStack {
            ForEach(0..<stay.nights, id: \.self) { index in
                NightWindow(role: stay.role, width: width, isLit: stay.id + index == lit)
                    .position(x: column * (CGFloat(index) + 0.5), y: look.height * look.windowCenter)
            }
        }
        .frame(width: column * CGFloat(stay.nights), height: look.height)
    }

    /// Name auf dem Haus; passt er nicht, der Anfangsbuchstabe. „Du“ passt ab 40 pt, „Jana“ ab 58 pt.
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

    private var nights: Int { max(runs.reduce(0) { $0 + $1.count }, 1) }

    var body: some View {
        GeometryReader { proxy in
            Street(runs: runs, column: proxy.size.width / CGFloat(nights), look: look, names: names, lit: lit)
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
        var result: [Run] = []
        for day in range.days {
            let role: ParentRole? = day < calculator.firstDay ? nil : calculator.caretaker(on: day)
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

/// Wo Licht brennt: in der heutigen Nacht. Am Wechseltag bis zur Übergabe noch im vorigen Zuhause (Nacht von gestern), denn
/// dort sind die Kinder bis dahin; mit der Uhrzeit springt das Licht um. nil vor dem ersten Plan.
enum LitNight {
    static func day(_ calculator: PlanCalculator, today: CivilDay, nowMinutes: Int) -> CivilDay? {
        guard today >= calculator.firstDay else { return nil }
        let isStillThere = calculator.caretaker(on: today, minutes: nowMinutes) != calculator.caretaker(on: today)
        return isStillThere ? today.adding(days: -1) : today
    }
}

/// Straße der Woche auf „Heute“: sieben gleich breite Tage, Montag bis Sonntag. Seitlich wischen blättert wochenweise,
/// Antippen öffnet den Tag. Bei Bedienungshilfen-Schrift eine durchgehende Straße, die mit dem heutigen Haus beginnt.
struct WeekStreet: View {
    @Environment(\.dynamicTypeSize) private var typeSize
    let calculator: PlanCalculator
    let today: CivilDay
    let nowMinutes: Int
    let names: ParentNames
    /// Höhe der Häuser bei normaler Schrift.
    var height: CGFloat = StreetLook.week.height
    let onPick: (CivilDay) -> Void
    @State private var week: Int? = 0

    private static let weeks = 12
    private static let largeColumn: CGFloat = 88
    private static let largeDays = 35

    private var litDay: CivilDay? { LitNight.day(calculator, today: today, nowMinutes: nowMinutes) }

    /// Erster gezeigter Tag: der Montag dieser Woche. Wird an diesem Montag gewechselt, bis zur Übergabe schon der Sonntag,
    /// damit das Haus mit dem Licht zu sehen ist.
    nonisolated static func firstShown(_ calculator: PlanCalculator, today: CivilDay, lit: CivilDay?) -> CivilDay {
        let first = max(today, calculator.firstDay)
        let monday = first.adding(days: 1 - first.isoWeekday)
        return lit.map { min($0, monday) } ?? monday
    }

    var body: some View {
        if typeSize.isAccessibilitySize { large } else { paged }
    }

    private var paged: some View {
        let start = Self.firstShown(calculator, today: today, lit: litDay)
        return ScrollView(.horizontal) {
            HStack(alignment: .top, spacing: 0) {
                ForEach(0..<Self.weeks, id: \.self) { index in
                    page(start.adding(days: index * 7))
                        .containerRelativeFrame(.horizontal)
                        .accessibilityHidden(index != (week ?? 0))
                }
            }
            .scrollTargetLayout()
        }
        .scrollTargetBehavior(.paging)
        .scrollPosition(id: $week)
        .scrollIndicators(.hidden)
    }

    private func page(_ first: CivilDay) -> some View {
        let range = DayRange(first, first.adding(days: 6))
        return VStack(spacing: 0) {
            FittedStreet(runs: RangeBand.runs(calculator, range), look: .fitted(height: height), names: names, lit: lit(in: range))
                .padding(.horizontal, Style.gutter)
            GroundLine()
            HStack(alignment: .top, spacing: 0) {
                ForEach(range.days) { day in
                    DayLabel(day: day, isToday: day == today, change: change(day)).frame(maxWidth: .infinity)
                }
            }
            .padding(.horizontal, Style.gutter)
            .padding(.top, 10)
        }
        .overlay {
            HStack(spacing: 0) {
                ForEach(range.days) { day in dayButton(day) }
            }
            .padding(.horizontal, Style.gutter)
        }
    }

    private var large: some View {
        let first = Self.largeStart(calculator, today: litDay ?? today)
        let range = DayRange(first, first.adding(days: Self.largeDays - 1))
        let look = StreetLook.large
        return ScrollView(.horizontal) {
            HStack(alignment: .top, spacing: 0) {
                ForEach(range.days) { day in
                    DayLabel(day: day, isToday: day == today, change: change(day))
                        .padding(.top, look.height + Style.ground + 10)
                        .frame(width: Self.largeColumn)
                        .overlay { dayButton(day) }
                }
            }
            .background(alignment: .topLeading) {
                VStack(alignment: .leading, spacing: 0) {
                    Street(runs: RangeBand.runs(calculator, range), column: Self.largeColumn, look: look, names: names,
                           lit: lit(in: range))
                    GroundLine()
                }
            }
        }
        // Der Rollbalken blitzt einmal auf: Die Straße geht rechts weiter.
        .scrollIndicatorsFlash(onAppear: true)
        .contentMargins(.horizontal, Style.gutter, for: .scrollContent)
    }

    /// Erster Tag der großen Straße: wo das heutige Haus in dieser Woche beginnt, damit es links nicht angeschnitten ist.
    /// Liegt das mehr als zwei Tage zurück, wäre heute kaum noch auf dem ersten Bild; dann beginnt die Straße heute.
    nonisolated static func largeStart(_ calculator: PlanCalculator, today: CivilDay) -> CivilDay {
        guard today > calculator.firstDay else { return calculator.firstDay }
        let role = calculator.caretaker(on: today)
        let earliest = max(today.adding(days: 1 - today.isoWeekday), calculator.firstDay)
        var start = today
        while start > earliest, calculator.caretaker(on: start.adding(days: -1)) == role { start = start.adding(days: -1) }
        return start.days(until: today) <= 2 ? start : today
    }

    private func lit(in range: DayRange) -> Int? {
        guard let day = litDay, range.contains(day) else { return nil }
        return range.start.days(until: day)
    }

    private func change(_ day: CivilDay) -> Changeover? { calculator.changeovers(in: DayRange(day, day)).first }

    private func dayButton(_ day: CivilDay) -> some View {
        Button {
            Haptics.tick()
            onPick(day)
        } label: {
            Color.clear.contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .accessibilityLabel(spoken(day))
    }

    /// „Mittwoch, 10. März, heute, bei Jana, Übergabe 16:30“
    private func spoken(_ day: CivilDay) -> String {
        var parts = [Fmt.dayLong(day)]
        if day == today { parts.append(T("today.word")) }
        if day >= calculator.firstDay {
            let role = calculator.caretaker(on: day)
            parts.append(role == .me ? T("at.you") : T("at.other", names.other))
        }
        if let change = change(day) { parts.append(T("plan.handover", Fmt.time(change.minutes))) }
        return parts.joined(separator: ", ")
    }
}

/// Wochentag, Zahl (Ring = heute) und am Wechseltag die Uhrzeit.
private struct DayLabel: View {
    let day: CivilDay
    let isToday: Bool
    let change: Changeover?
    @ScaledMetric(relativeTo: .body) private var circle: CGFloat = 32

    var body: some View {
        VStack(spacing: 2) {
            Text(Fmt.weekdayShort(day))
                .font(Style.text(.footnote, weight: isToday ? .semibold : .regular))
                .foregroundStyle(isToday ? Style.ink : Style.mute)
            Text(verbatim: "\(day.day)")
                .font(Style.number(.body, weight: isToday ? .semibold : .regular))
                .foregroundStyle(Style.ink)
                .frame(width: min(circle, 64), height: min(circle, 64))
                .overlay {
                    if isToday { Circle().strokeBorder(Style.ink, lineWidth: 2) }
                }
            // Die Zeile steht auch an Tagen ohne Wechsel, damit die Straße beim Blättern nicht springt.
            Text(change.map { Fmt.time($0.minutes) } ?? " ")
                .font(Style.number(.footnote, weight: .semibold))
                .foregroundStyle(Style.ink)
        }
        .lineLimit(1)
        .minimumScaleFactor(0.6)
        .dynamicTypeSize(...DynamicTypeSize.accessibility2)
        .accessibilityHidden(true)
    }
}

/// Das Haus eines Tages in voller Breite: bei wem, bis wann, und darunter ein Fenster für jede Nacht des Aufenthalts, wie im
/// Kalender. Licht brennt, wenn die Kinder gerade hier sind.
struct StayHouse: View {
    @Environment(DataStore.self) private var store
    @Environment(\.dynamicTypeSize) private var typeSize
    let calculator: PlanCalculator
    let day: CivilDay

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
        let large = typeSize.isAccessibilitySize
        VStack(alignment: .leading, spacing: 0) {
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
        let lit = LitNight.day(calculator, today: store.today, nowMinutes: store.nowMinutes)
        let width = Self.windowWidth(nights: stay.count)
        return HStack(spacing: width / 3) {
            ForEach(stay.days) { night in
                NightWindow(role: role, width: width, isLit: night == lit)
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
    /// Reicht die Bodenlinie über den Seitenrand hinaus?
    var isFullWidth = true

    static let gap: CGFloat = 4
    static let smallest: CGFloat = 96

    /// Breite des linken Hauses. Kein Haus wird schmaler als 96 pt, damit sein Betrag lesbar bleibt.
    nonisolated static func leftWidth(total: CGFloat, me: Int, other: Int, smallest: CGFloat = 96, gap: CGFloat = 4) -> CGFloat {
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
            Text(side.value).font(Style.number(.title2, weight: .semibold))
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
            HStack(spacing: 6) {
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
    var look = StreetLook.week

    private static let runs = [RangeBand.Run(role: .me, count: 2), RangeBand.Run(role: .other, count: 5)]

    var body: some View {
        VStack(spacing: 0) {
            FittedStreet(runs: Self.runs, look: look, names: names, lit: lit)
                .padding(.horizontal, Style.gutter)
            GroundLine()
        }
        .accessibilityHidden(true)
    }
}
