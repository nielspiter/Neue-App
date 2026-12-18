import SwiftUI
import PhotoCore

/// Pendel-Leiste: die nächsten Tage als durchgehendes Band in den zwei Zuhause-Farben. Jede Übergabe ist eine Kerbe
/// zur Übergabezeit (das Band wechselt mitten am Tag die Farbe), darüber die Uhrzeit, darunter die Tage.
/// Ohne Farbe lesbar: Jeder Abschnitt trägt den Namen (oder bei wenig Platz die Initiale), Zuhause B ist schraffiert.
struct PendelBar: View {
    let calculator: PlanCalculator
    let start: CivilDay
    var days = 14
    var showsNow = true
    /// Name des anderen Elternteils für die Beschriftung der Abschnitte.
    var otherName: String = ""
    @ScaledMetric(relativeTo: .footnote) private var timeRow: CGFloat = 18

    private var range: DayRange { DayRange(start, start.adding(days: days - 1)) }

    /// Anteil des Tages bis zu einer Uhrzeit (0 … 1).
    static func fraction(_ minutes: Int) -> CGFloat {
        CGFloat(min(max(minutes, 0), 24 * 60)) / CGFloat(24 * 60)
    }

    var body: some View {
        let list = range.days
        let changes = calculator.changeovers(in: range)
        let changeDays = Set(changes.map(\.day))
        let handover = Self.fraction(calculator.plan.handoverMinutes)
        VStack(alignment: .leading, spacing: 6) {
            GeometryReader { proxy in
                let width = proxy.size.width
                let column = width / CGFloat(max(days, 1))
                let bandTop = timeRow + Style.notchOverhang
                ZStack(alignment: .topLeading) {
                    HStack(spacing: 0) {
                        ForEach(list, id: \.self) { day in
                            dayCell(day, isChange: changeDays.contains(day), handover: handover, width: column)
                        }
                    }
                    .frame(width: width, height: Style.bandHeight)
                    .clipShape(Capsule())
                    .offset(y: bandTop)
                    segmentLabels(segments(list, changeDays: changeDays, handover: handover), column: column, centerY: bandTop + Style.bandHeight / 2)
                    ForEach(changes) { change in
                        let x = column * (CGFloat(start.days(until: change.day)) + handover)
                        Text(Fmt.time(change.minutes))
                            .font(Style.number(.footnote, weight: .bold))
                            .foregroundStyle(Style.ink)
                            .lineLimit(1)
                            .fixedSize()
                            .position(x: min(max(x, 22), max(width - 22, 22)), y: timeRow / 2)
                        Capsule()
                            .fill(Style.ink)
                            .frame(width: Style.notchWidth, height: Style.bandHeight + Style.notchOverhang)
                            .overlay(Capsule().stroke(Style.card, lineWidth: 1))
                            .position(x: x, y: timeRow + (Style.bandHeight + Style.notchOverhang) / 2)
                    }
                    if showsNow, start == CivilDay.today {
                        // „Jetzt“: Strich in Tinte mit hellem Rand, damit er sich von einer Kerbe abhebt.
                        Capsule()
                            .fill(Style.ink)
                            .frame(width: Style.notchWidth, height: Style.bandHeight)
                            .overlay(Capsule().stroke(Style.card, lineWidth: 1))
                            .position(x: column * Self.fraction(Self.nowMinutes), y: bandTop + Style.bandHeight / 2)
                    }
                }
            }
            .frame(height: timeRow + Style.notchOverhang + Style.bandHeight)
            dayLabels(list, changeDays: changeDays)
        }
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(accessibilityText(changes: changes))
    }

    /// Abschnitt der Leiste in Tagesspalten (mit Bruchteil bis zur Übergabezeit).
    private struct Segment {
        let role: ParentRole
        let start: CGFloat
        let end: CGFloat
    }

    private func segments(_ list: [CivilDay], changeDays: Set<CivilDay>, handover: CGFloat) -> [Segment] {
        var result: [Segment] = []
        for (index, day) in list.enumerated() {
            let role = calculator.caretaker(on: day)
            let begin = CGFloat(index) + (changeDays.contains(day) ? handover : 0)
            if let last = result.last, last.role == role {
                continue
            }
            if let last = result.last {
                result[result.count - 1] = Segment(role: last.role, start: last.start, end: begin)
            }
            result.append(Segment(role: role, start: begin, end: CGFloat(list.count)))
        }
        return result
    }

    /// Namen (oder Initialen) mitten in den Abschnitten der Leiste.
    private func segmentLabels(_ list: [Segment], column: CGFloat, centerY: CGFloat) -> some View {
        ForEach(Array(list.enumerated()), id: \.offset) { _, segment in
            let segmentWidth = column * (segment.end - segment.start)
            if segmentWidth >= 22 {
                Text(label(segment.role, width: segmentWidth))
                    .font(Style.text(.subheadline, weight: .semibold))
                    .foregroundStyle(Style.onHome)
                    .lineLimit(1)
                    .minimumScaleFactor(0.7)
                    .frame(width: max(segmentWidth - 8, 14))
                    .position(x: column * (segment.start + segment.end) / 2, y: centerY)
            }
        }
    }

    /// Name des Zuhause im Band; passt er nicht, die Initiale.
    private func label(_ role: ParentRole, width: CGFloat) -> String {
        let name = role == .me ? T("bar.me") : (otherName.isEmpty ? T("parent.other") : otherName)
        if width >= CGFloat(name.count) * 9 + 12 { return name }
        return role == .me ? T("bar.me.initial") : String(name.prefix(1)).uppercased()
    }

    static var nowMinutes: Int {
        let now = Calendar.current.dateComponents([.hour, .minute], from: Date())
        return (now.hour ?? 0) * 60 + (now.minute ?? 0)
    }

    @ViewBuilder
    private func dayCell(_ day: CivilDay, isChange: Bool, handover: CGFloat, width: CGFloat) -> some View {
        let role = calculator.caretaker(on: day)
        if isChange {
            // Bis zur Übergabezeit noch beim vorigen Zuhause.
            HStack(spacing: 0) {
                HomeFill(role: role.opposite).frame(width: width * handover)
                HomeFill(role: role)
            }
            .frame(width: width)
        } else {
            HomeFill(role: role).frame(width: width)
        }
    }

    /// Tage unter dem Band: Zahl, an Übergabetagen der Wochentag, heute unterstrichen.
    private func dayLabels(_ list: [CivilDay], changeDays: Set<CivilDay>) -> some View {
        HStack(spacing: 0) {
            ForEach(Array(list.enumerated()), id: \.element) { index, day in
                let isChange = changeDays.contains(day)
                let isToday = day == CivilDay.today
                let strong = isChange || isToday
                Text(isChange ? Fmt.weekdayShort(day) : "\(day.day)")
                    .font(Style.number(.footnote, weight: strong ? .bold : .regular))
                    .foregroundStyle(strong ? Style.ink : Style.mute)
                    .lineLimit(1)
                    .minimumScaleFactor(0.6)
                    .frame(maxWidth: .infinity)
                    .padding(.bottom, 3)
                    .overlay(alignment: .bottom) {
                        if isToday {
                            Rectangle().fill(Style.ink).frame(height: 2)
                        }
                    }
            }
        }
    }

    private func accessibilityText(changes: [Changeover]) -> String {
        guard !changes.isEmpty else { return T("today.bar.none") }
        return changes.map { T("today.bar.change", Fmt.dayShort($0.day), Fmt.time($0.minutes)) }.joined(separator: ", ")
    }
}

/// Anteils-Waage: links bei mir, rechts beim anderen Elternteil. Der Balken neigt sich zur Seite mit mehr Tagen.
struct ShareScale: View {
    let share: CareShare
    let names: ParentNames
    /// „bei dir“ statt „bei mir“ (Ansprache auf „Heute“).
    var addressesYou = false

    var body: some View {
        VStack(alignment: .leading, spacing: 4) {
            ViewThatFits(in: .horizontal) {
                HStack(alignment: .firstTextBaseline) {
                    side(.me)
                    Spacer(minLength: 8)
                    side(.other)
                }
                VStack(alignment: .leading, spacing: 2) {
                    side(.me)
                    side(.other)
                }
            }
            BalanceBeam(tilt: Self.tilt(share))
            HStack {
                Text(Fmt.percent(share.percentMe))
                Spacer()
                Text(Fmt.percent(share.percentOther))
            }
            .font(Style.number(.footnote, weight: .regular))
            .foregroundStyle(Style.mute)
        }
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(T("scale.a11y", label(.me), "\(share.me)", "\(share.percentMe)",
                              label(.other), "\(share.other)", "\(share.percentOther)"))
    }

    /// Neigung: positiv = rechts schwerer.
    static func tilt(_ share: CareShare) -> Double {
        guard share.total > 0 else { return 0 }
        return min(max(Double(share.other - share.me) / Double(share.total) * 20, -1), 1)
    }

    private func label(_ role: ParentRole) -> String {
        if role == .me && addressesYou { return T("at.you") }
        return T("at.\(role.rawValue)", names(role))
    }

    private func side(_ role: ParentRole) -> some View {
        HStack(alignment: .firstTextBaseline, spacing: 6) {
            HomeSwatch(role: role, size: 10)
            Text(T("scale.days", label(role), "\(share.days(role))"))
                .font(Style.text(.subheadline))
                .foregroundStyle(Style.ink)
        }
    }
}

/// Zeichnung einer Waage: Balken mit Drehpunkt, an den Enden Gewichte oder Schalen in den Zuhause-Farben.
struct BalanceBeam: View {
    /// -1 … 1: positiv = rechte Seite tiefer.
    let tilt: Double
    var pans = false

    var body: some View {
        ZStack {
            ScaleFrameShape(tilt: tilt, pans: pans)
                .stroke(Style.ink, style: StrokeStyle(lineWidth: 2, lineCap: .round, lineJoin: .round))
            ScaleWeightShape(tilt: tilt, pans: pans, right: false).fill(Style.homeA)
            ScaleWeightShape(tilt: tilt, pans: pans, right: true).fill(Style.homeB)
            // Ohne Farbe unterscheidbar: rechtes Gewicht (Zuhause B) schraffiert.
            HatchShape(spacing: 4)
                .stroke(Style.onHome.opacity(0.5), lineWidth: 1.2)
                .clipShape(ScaleWeightShape(tilt: tilt, pans: pans, right: true))
        }
        .frame(height: pans ? 76 : 34)
        .accessibilityHidden(true)
    }
}

/// Gemeinsame Maße der Waage (Balkenenden und Drehpunkt) für Rahmen und Gewichte.
struct ScaleGeometry {
    let left: CGPoint
    let right: CGPoint
    let pivot: CGPoint
    let bottom: CGFloat

    init(rect: CGRect, tilt: Double, pans: Bool) {
        let clamped = CGFloat(min(max(tilt, -1), 1))
        let inset: CGFloat = pans ? 30 : 20
        let pivotY = rect.minY + (pans ? 20 : 12)
        let drop = clamped * (pans ? 12 : 4)
        pivot = CGPoint(x: rect.midX, y: pivotY)
        left = CGPoint(x: rect.minX + inset, y: pivotY - drop)
        right = CGPoint(x: rect.maxX - inset, y: pivotY + drop)
        bottom = rect.maxY - 1
    }
}

struct ScaleFrameShape: Shape {
    var tilt: Double
    var pans: Bool

    func path(in rect: CGRect) -> Path {
        let geometry = ScaleGeometry(rect: rect, tilt: tilt, pans: pans)
        var path = Path()
        path.move(to: geometry.left)
        path.addLine(to: geometry.right)
        // Drehpunkt: Dreieck unter der Mitte.
        path.move(to: geometry.pivot)
        path.addLine(to: CGPoint(x: geometry.pivot.x - 10, y: geometry.bottom))
        path.addLine(to: CGPoint(x: geometry.pivot.x + 10, y: geometry.bottom))
        path.closeSubpath()
        if pans {
            for end in [geometry.left, geometry.right] {
                path.move(to: CGPoint(x: end.x - 18, y: end.y + 26))
                path.addLine(to: end)
                path.addLine(to: CGPoint(x: end.x + 18, y: end.y + 26))
            }
        }
        return path
    }
}

struct ScaleWeightShape: Shape {
    var tilt: Double
    var pans: Bool
    var right: Bool

    func path(in rect: CGRect) -> Path {
        let geometry = ScaleGeometry(rect: rect, tilt: tilt, pans: pans)
        let end = right ? geometry.right : geometry.left
        var path = Path()
        if pans {
            // Schale: Halbschale unter den Fäden.
            let y = end.y + 26
            path.move(to: CGPoint(x: end.x - 22, y: y))
            path.addQuadCurve(to: CGPoint(x: end.x + 22, y: y), control: CGPoint(x: end.x, y: y + 20))
            path.closeSubpath()
        } else {
            path.addRect(CGRect(x: end.x - 11, y: end.y - 11, width: 22, height: 10))
        }
        return path
    }
}

struct Triangle: Shape {
    func path(in rect: CGRect) -> Path {
        var path = Path()
        path.move(to: CGPoint(x: rect.midX, y: rect.minY))
        path.addLine(to: CGPoint(x: rect.maxX, y: rect.maxY))
        path.addLine(to: CGPoint(x: rect.minX, y: rect.maxY))
        path.closeSubpath()
        return path
    }
}

/// Hinweis auf Plus mit Knopf zur Plus-Seite (ehrlich: was fehlt, kostet was, sonst bleibt alles gratis).
struct PlusLock: View {
    let title: String
    let message: String
    @State private var showPlus = false

    var body: some View {
        VStack(alignment: .leading, spacing: 10) {
            FieldLabel(Brand.plusName)
            Text(title).font(Style.head(.title3)).foregroundStyle(Style.ink)
            Text(message).font(Style.text(.body)).foregroundStyle(Style.mute)
            Button(T("plus.open")) { showPlus = true }
                .buttonStyle(BlockButtonStyle.ink)
        }
        .ticket()
        .plusPage(isPresented: $showPlus)
    }
}

/// Öffnet die Plus-Seite der App (Gratis und Plus nebeneinander, Testwoche) als Vollbild.
struct PlusPagePresenter: ViewModifier {
    @Environment(CoreServices.self) private var core
    @Environment(DataStore.self) private var store
    @Binding var isPresented: Bool

    func body(content: Content) -> some View {
        content.fullScreenCover(isPresented: $isPresented) {
            PlusPage()
                .environment(core)
                .environment(store)
        }
    }
}

extension View {
    func plusPage(isPresented: Binding<Bool>) -> some View { modifier(PlusPagePresenter(isPresented: isPresented)) }
}

/// Eingabe einer Uhrzeit als Minuten nach Mitternacht.
struct MinutesPicker: View {
    let title: String
    @Binding var minutes: Int

    var body: some View {
        DatePicker(title, selection: Binding(
            get: { CivilDay(2000, 1, 1).date(minutes: minutes) },
            set: { date in
                let parts = Calendar.current.dateComponents([.hour, .minute], from: date)
                minutes = (parts.hour ?? 0) * 60 + (parts.minute ?? 0)
            }
        ), displayedComponents: .hourAndMinute)
    }
}

/// Eingabe eines Tages.
struct DayPicker: View {
    let title: String
    @Binding var day: CivilDay

    var body: some View {
        DatePicker(title, selection: Binding(
            get: { day.date(minutes: 12 * 60) },
            set: { day = CivilDay($0) }
        ), displayedComponents: .date)
    }
}

/// Schalter „ich / der andere Elternteil“.
struct ParentPicker: View {
    @Environment(DataStore.self) private var store
    let title: String
    @Binding var role: ParentRole

    var body: some View {
        Picker(title, selection: $role) {
            ForEach(ParentRole.allCases, id: \.self) { role in
                Text(store.name(role)).tag(role)
            }
        }
    }
}
