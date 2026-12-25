import SwiftUI
import PhotoCore

// Das Bild der App: zwei Zuhause als zwei gleich hohe Häuser. Es trägt immer Information, nie nur Schmuck:
// die Breite eines Hauses sind die Nächte dort, jedes Fenster ist eine Nacht, im hellen Fenster sind die Kinder gerade.

/// Umriss eines Hauses: Satteldach = bei mir, Pultdach = beim anderen Elternteil. Gleiche Höhe, gleiches Gewicht.
struct HouseShape: Shape {
    let role: ParentRole
    var roof: CGFloat

    func path(in rect: CGRect) -> Path {
        let eave = rect.minY + min(roof, rect.height)
        var path = Path()
        path.move(to: CGPoint(x: rect.minX, y: rect.maxY))
        path.addLine(to: CGPoint(x: rect.minX, y: eave))
        switch role {
        case .me:
            path.addLine(to: CGPoint(x: rect.midX, y: rect.minY))
            path.addLine(to: CGPoint(x: rect.maxX, y: eave))
        case .other:
            path.addLine(to: CGPoint(x: rect.maxX, y: rect.minY))
        }
        path.addLine(to: CGPoint(x: rect.maxX, y: rect.maxY))
        path.closeSubpath()
        return path
    }
}

/// Hauskörper in der Farbe des Zuhause mit leicht gerundeten Ecken.
struct HouseBody: View {
    let role: ParentRole
    var roof: CGFloat

    var body: some View {
        let shape = HouseShape(role: role, roof: roof)
        shape.fill(Style.home(role))
            .overlay(shape.stroke(Style.home(role), style: StrokeStyle(lineWidth: roof > 0 ? 2.5 : 0, lineJoin: .round)))
            .accessibilityHidden(true)
    }
}

/// Kleines Haus für Zeilen und Legenden. `isPlanned`: nur gestrichelt, z. B. ein Wunsch ohne Antwort.
struct HouseMark: View {
    let role: ParentRole
    var isPlanned = false
    @ScaledMetric(relativeTo: .body) private var side: CGFloat = 18

    init(_ role: ParentRole, isPlanned: Bool = false) {
        self.role = role
        self.isPlanned = isPlanned
    }

    var body: some View {
        let shape = HouseShape(role: role, roof: side * 0.42)
        ZStack {
            if !isPlanned { shape.fill(Style.home(role)) }
            shape.stroke(Style.home(role), style: StrokeStyle(lineWidth: 1.6, lineJoin: .round, dash: isPlanned ? [2.6, 2.2] : []))
        }
        .frame(width: side, height: side)
        .accessibilityHidden(true)
    }
}

/// Fenster einer Nacht. Hell mit Fensterkreuz und Schein, wenn die Kinder gerade hier sind.
struct NightWindow: View {
    let role: ParentRole
    let width: CGFloat
    var isLit = false
    var isPicked = false

    var body: some View {
        let height = width * 1.35
        let shape = RoundedRectangle(cornerRadius: width * 0.16, style: .continuous)
        shape.fill(isLit ? Style.light : Style.window)
            .overlay {
                if isLit {
                    ZStack {
                        Rectangle().frame(width: max(width * 0.1, 1))
                        Rectangle().frame(height: max(width * 0.1, 1)).offset(y: -height * 0.06)
                    }
                    .foregroundStyle(Style.home(role))
                }
            }
            .overlay {
                if isPicked { shape.stroke(Style.ink, lineWidth: 2.5) }
            }
            .frame(width: width, height: height)
            .background {
                if isLit {
                    Circle()
                        .fill(RadialGradient(colors: [Style.light.opacity(0.75), Style.light.opacity(0)], center: .center,
                                             startRadius: 0, endRadius: width * 1.3))
                        .frame(width: width * 2.6, height: width * 2.6)
                }
            }
            .accessibilityHidden(true)
    }
}

/// Häuserzeile: ein Haus je Aufenthalt, so breit wie seine Nächte. Tage ohne Plan bleiben leer.
struct Street: View {
    let runs: [RangeBand.Run]
    /// Breite einer Nacht.
    let column: CGFloat
    let height: CGFloat
    var roof: CGFloat = 40
    /// Namen auf den Häusern; nil = ohne.
    var names: ParentNames?
    var showsWindows = false
    /// Nacht (Spalte), in der das Licht brennt.
    var lit: Int?
    var picked: Int?
    var gap: CGFloat = 5

    private struct Stay: Identifiable {
        let id: Int
        let role: ParentRole
        let nights: Int
    }

    /// Kennung = erste Spalte des Aufenthalts.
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
                house(stay)
                    .offset(x: column * CGFloat(stay.id))
            }
        }
        .frame(width: column * CGFloat(nights), height: height, alignment: .topLeading)
        .accessibilityHidden(true)
    }

    private func house(_ stay: Stay) -> some View {
        let width = column * CGFloat(stay.nights)
        return ZStack(alignment: .bottom) {
            HouseBody(role: stay.role, roof: roof)
                .padding(.horizontal, min(gap / 2, width / 4))
            if showsWindows {
                HStack(spacing: 0) {
                    ForEach(0..<stay.nights, id: \.self) { index in
                        NightWindow(role: stay.role, width: column * 0.5, isLit: stay.id + index == lit,
                                    isPicked: stay.id + index == picked)
                            .frame(width: column)
                    }
                }
                .padding(.bottom, height * 0.15)
            }
        }
        .frame(width: width, height: height)
        .overlay(alignment: .top) {
            if let names, width >= 30 {
                Text(label(stay.role, names: names, width: width))
                    .font(.system(size: 17, weight: .semibold))
                    .foregroundStyle(Style.onHome(stay.role))
                    .lineLimit(1)
                    .fixedSize()
                    .padding(.top, roof)
            }
        }
    }

    /// Name auf dem Haus; passt er nicht, der Anfangsbuchstabe.
    private func label(_ role: ParentRole, names: ParentNames, width: CGFloat) -> String {
        let name = names(role)
        if width >= CGFloat(name.count) * 10 + 14 { return name }
        return role == .me ? T("bar.me.initial") : String(name.prefix(1)).uppercased()
    }
}

/// Zeitraum als Häuserzeile über die ganze Breite. Sind die Tage zu schmal für Dächer (ganzes Jahr), wird sie zum Band.
struct RangeBand: View {
    let calculator: PlanCalculator
    let range: DayRange
    var height: CGFloat = 30
    var names: ParentNames?
    var showsWindows = false

    struct Run: Hashable {
        /// nil = Tage vor dem ersten Plan.
        let role: ParentRole?
        let count: Int
    }

    /// Zusammenhängende Tage beim selben Elternteil.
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

    var body: some View {
        let runs = Self.runs(calculator, range)
        VStack(spacing: 0) {
            GeometryReader { proxy in
                let column = proxy.size.width / CGFloat(max(range.count, 1))
                let narrow = column < 4
                Street(runs: runs, column: column, height: height, roof: narrow ? 0 : height * 0.36, names: names,
                       showsWindows: showsWindows, gap: narrow ? 0 : 4)
            }
            .frame(height: height)
            Rectangle().fill(Style.ink).frame(height: 2)
        }
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(T("report.band.a11y", Fmt.range(range)))
    }
}

/// Wo gerade Licht brennt: die Nacht, zu der der Aufenthalt der Kinder jetzt gehört. Am Übergabetag ist es bis zur Uhrzeit
/// noch die vorige Nacht. nil vor dem ersten Plan.
enum LitNight {
    static func day(_ calculator: PlanCalculator, today: CivilDay, nowMinutes: Int) -> CivilDay? {
        guard today >= calculator.firstDay else { return nil }
        let waiting = calculator.caretaker(on: today, minutes: nowMinutes) != calculator.caretaker(on: today)
        return waiting ? today.adding(days: -1) : today
    }

    /// Erster Tag der Häuserzeile: höchstens zwei Nächte vor dem Licht, damit das heutige Haus erkennbar bleibt.
    static func streetStart(_ calculator: PlanCalculator, today: CivilDay, nowMinutes: Int) -> CivilDay {
        guard var day = Self.day(calculator, today: today, nowMinutes: nowMinutes) else { return calculator.firstDay }
        let role = calculator.caretaker(on: day)
        for _ in 0..<2 {
            let before = day.adding(days: -1)
            guard before >= calculator.firstDay, calculator.caretaker(on: before) == role else { break }
            day = before
        }
        return day
    }
}

/// Häuserzeile auf „Heute“: seitlich schiebbar, darunter Wochentag und Datum. Antippen wählt einen Tag, die Überschrift der
/// Seite nennt dann diesen Tag.
struct TodayStreet: View {
    let calculator: PlanCalculator
    let start: CivilDay
    let today: CivilDay
    let lit: CivilDay?
    let otherName: String
    let sky: Color
    @Binding var selected: CivilDay
    @ScaledMetric(relativeTo: .footnote) private var scaledColumn: CGFloat = 36

    /// So viele Tage stehen in der Zeile.
    static let length = 42

    private var range: DayRange { DayRange(start, start.adding(days: Self.length - 1)) }
    private var column: CGFloat { min(max(scaledColumn, 36), 58) }

    var body: some View {
        ScrollView(.horizontal) {
            HStack(alignment: .top, spacing: 0) {
                ForEach(range.days) { day in
                    Button {
                        Haptics.tick()
                        selected = day
                    } label: {
                        dayLabel(day)
                            .padding(.top, Style.streetHeight + Style.ground + 10)
                            .frame(width: column)
                            .contentShape(Rectangle())
                    }
                    .buttonStyle(.plain)
                }
            }
            .background(alignment: .topLeading) {
                Street(runs: RangeBand.runs(calculator, range), column: column, height: Style.streetHeight,
                       names: ParentNames(me: T("bar.me"), other: otherName), showsWindows: true,
                       lit: lit.map { start.days(until: $0) },
                       picked: selected == today ? nil : start.days(until: selected))
            }
        }
        .scrollIndicators(.hidden)
        .contentMargins(.horizontal, Style.gutter, for: .scrollContent)
        .background(alignment: .top) {
            VStack(spacing: 0) {
                sky.frame(height: Style.streetHeight)
                Rectangle().fill(Style.ink).frame(height: Style.ground)
            }
        }
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(T("today.bar"))
        .accessibilityValue(accessibilityText)
        .accessibilityAdjustableAction { direction in
            let target = selected.adding(days: direction == .increment ? 1 : -1)
            if range.contains(target) { selected = target }
        }
    }

    private func dayLabel(_ day: CivilDay) -> some View {
        let strong = day == selected
        return VStack(spacing: 1) {
            Text(Fmt.weekdayShort(day)).font(.system(size: labelSize))
            Text(verbatim: "\(day.day)").font(.system(size: labelSize + 2, weight: strong ? .semibold : .regular, design: .rounded))
            Capsule()
                .fill(strong ? Style.ink : Color.clear)
                .frame(width: 18, height: 3)
                .padding(.top, 2)
        }
        .foregroundStyle(strong ? Style.ink : Style.mute)
        .lineLimit(1)
        .minimumScaleFactor(0.7)
    }

    /// Wächst mit der Spalte, damit Wochentag und Zahl nebeneinander nie zusammenstoßen.
    private var labelSize: CGFloat { column * 13 / 36 }

    private var accessibilityText: String {
        let near = calculator.changeovers(in: DayRange(max(today, start), max(today, start).adding(days: 13)))
        guard !near.isEmpty else { return T("today.bar.none") }
        return near.map { T("today.bar.change", Fmt.dayShort($0.day), Fmt.time($0.minutes)) }.joined(separator: ", ")
    }
}

/// Die zwei Zuhause nebeneinander, gleich groß: was jeder ausgelegt hat, dazwischen die Richtung des Ausgleichs.
/// Ist nichts offen, brennt in beiden Häusern Licht.
struct TwoHomes: View {
    struct Side {
        var name: String
        var amount: String
    }

    let me: Side
    let other: Side
    /// Wer ausgleicht; nil = niemand.
    var debtor: ParentRole?
    var caption: String?
    var height: CGFloat = 112
    @Environment(\.dynamicTypeSize) private var typeSize

    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            GeometryReader { proxy in
                let width = min(proxy.size.width * 0.37, 180)
                ZStack(alignment: .bottom) {
                    HStack(alignment: .bottom, spacing: 0) {
                        house(.me, me).frame(width: width)
                        Spacer(minLength: 0)
                        house(.other, other).frame(width: width)
                    }
                    if let debtor {
                        Image(systemName: debtor == .other ? "arrow.left" : "arrow.right")
                            .font(.system(size: 34, weight: .medium))
                            .foregroundStyle(Style.ink)
                            .padding(.bottom, 14)
                    }
                }
            }
            .frame(height: height)
            .padding(.horizontal, Style.gutter)
            Rectangle().fill(Style.ink).frame(height: Style.ground)
            // Bei sehr großer Schrift passen die Beträge nicht ins Haus: Dann stehen sie als Zeilen darunter.
            if typeSize.isAccessibilitySize {
                VStack(alignment: .leading, spacing: 8) {
                    row(.me, me)
                    row(.other, other)
                }
                .padding(.horizontal, Style.gutter)
                .padding(.top, 14)
                .frame(maxWidth: .infinity, alignment: .leading)
                .background(Style.background)
            }
        }
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(spoken(me) + ", " + spoken(other))
    }

    /// „Du 79,00 € ausgelegt“
    private func spoken(_ side: Side) -> String {
        let parts: [String] = [side.name, side.amount, caption ?? ""]
        return parts.filter { !$0.isEmpty }.joined(separator: " ")
    }

    private func house(_ role: ParentRole, _ side: Side) -> some View {
        HouseBody(role: role, roof: height * 0.33)
            .overlay(alignment: .bottom) {
                if debtor == nil {
                    HStack(spacing: 18) {
                        NightWindow(role: role, width: 22, isLit: true)
                        NightWindow(role: role, width: 22, isLit: true)
                    }
                    .padding(.bottom, 20)
                } else if !typeSize.isAccessibilitySize {
                    VStack(spacing: 1) {
                        Text(side.name).font(.system(size: 17, weight: .semibold))
                        Text(side.amount).font(.system(size: 17, design: .rounded)).monospacedDigit()
                        if let caption { Text(caption).font(.system(size: 13)) }
                    }
                    .foregroundStyle(Style.onHome(role))
                    .lineLimit(1)
                    .minimumScaleFactor(0.6)
                    .padding(.horizontal, 8)
                    .padding(.bottom, 10)
                }
            }
    }

    private func row(_ role: ParentRole, _ side: Side) -> some View {
        HStack(alignment: .firstTextBaseline, spacing: 10) {
            HouseMark(role)
            VStack(alignment: .leading, spacing: 0) {
                Text(side.name).font(Style.text(.body, weight: .semibold))
                Text(side.amount + (caption.map { " " + $0 } ?? "")).font(Style.text(.body))
            }
            .fixedSize(horizontal: false, vertical: true)
        }
        .foregroundStyle(Style.ink)
    }
}

/// Betreuungstage je Zuhause: zwei Häuser, so breit wie ihr Anteil.
struct ShareScale: View {
    let share: CareShare
    let names: ParentNames
    @Environment(\.dynamicTypeSize) private var typeSize

    /// Breite des linken Hauses. Begrenzt, damit in beiden Häusern Name und Zahl Platz haben; die Zahlen selbst stimmen immer.
    nonisolated static func leftShare(_ share: CareShare) -> Double {
        guard share.total > 0 else { return 0.5 }
        return min(max(Double(share.me) / Double(share.total), 0.3), 0.7)
    }

    var body: some View {
        let large = typeSize.isAccessibilitySize
        VStack(alignment: .leading, spacing: 0) {
            GeometryReader { proxy in
                let left = (proxy.size.width - 6) * CGFloat(Self.leftShare(share))
                HStack(spacing: 6) {
                    house(.me, showsText: !large).frame(width: left)
                    house(.other, showsText: !large)
                }
            }
            .frame(height: large ? 44 : 72)
            Rectangle().fill(Style.ink).frame(height: Style.ground)
            if large {
                VStack(alignment: .leading, spacing: 4) {
                    row(.me)
                    row(.other)
                }
                .padding(.top, 10)
            }
        }
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(T("scale.a11y", T("bar.me"), TN("count.days", share.me), "\(share.percentMe)",
                              names(.other), TN("count.days", share.other), "\(share.percentOther)"))
    }

    /// Welche Seite mehr Tage hat, von -1 (ich) bis 1 (anderer Elternteil).
    nonisolated static func tilt(_ share: CareShare) -> Double {
        guard share.total > 0 else { return 0 }
        return min(max(Double(share.other - share.me) / Double(share.total) * 20, -1), 1)
    }

    private func name(_ role: ParentRole) -> String { role == .me ? T("bar.me") : names(.other) }

    private func house(_ role: ParentRole, showsText: Bool) -> some View {
        HouseBody(role: role, roof: showsText ? 22 : 14)
            .overlay(alignment: .bottomLeading) {
                if showsText {
                    VStack(alignment: .leading, spacing: 0) {
                        Text(name(role)).font(.system(size: 15, weight: .semibold))
                        Text(TN("count.days", share.days(role))).font(.system(size: 15, design: .rounded)).monospacedDigit()
                    }
                    .foregroundStyle(Style.onHome(role))
                    .lineLimit(1)
                    .minimumScaleFactor(0.7)
                    .padding(.horizontal, 12)
                    .padding(.bottom, 8)
                }
            }
    }

    private func row(_ role: ParentRole) -> some View {
        HStack(alignment: .firstTextBaseline, spacing: 8) {
            HouseMark(role)
            Text(name(role) + ": " + TN("count.days", share.days(role))).font(Style.text(.body))
                .fixedSize(horizontal: false, vertical: true)
        }
        .foregroundStyle(Style.ink)
    }
}

/// Beispielzeile für Begrüßung und leere Seiten: fünf Nächte bei dir, fünf beim anderen Elternteil.
struct SampleStreet: View {
    /// Nacht mit Licht; nil = alle Fenster dunkel.
    var lit: Int? = 2
    var sky: Color = Style.homeTint(.me)
    var height: CGFloat = Style.streetHeight
    var names: ParentNames?

    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            GeometryReader { proxy in
                Street(runs: [RangeBand.Run(role: .me, count: 5), RangeBand.Run(role: .other, count: 5)],
                       column: (proxy.size.width - Style.gutter) / 8.3, height: height, roof: height * 0.3, names: names,
                       showsWindows: true, lit: lit)
                    .padding(.leading, Style.gutter)
            }
            .frame(height: height)
            .clipped()
            .background(sky)
            Rectangle().fill(Style.ink).frame(height: Style.ground)
        }
        .accessibilityHidden(true)
    }
}
